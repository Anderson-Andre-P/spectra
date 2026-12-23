package app.spectra

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.hardware.camera2.CameraCharacteristics
import android.hardware.camera2.CameraManager
import android.media.AudioAttributes
import android.media.AudioDeviceInfo
import android.media.AudioFormat
import android.media.AudioManager
import android.media.AudioTrack
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import android.provider.Settings
import app.spectra.device.safe
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import kotlin.math.PI
import kotlin.math.sin

/**
 * Registers the `app.spectra/tests` method channel: the output side of the
 * hardware tests (torch, tone, vibration, Bluetooth settings, playback of the
 * microphone test, the fingerprint prompt), the `app.spectra/recording`
 * stream ([MicRecorder]) and the `app.spectra/headphones` stream
 * ([Headphones]). See `docs/native-contract.md`. Calls arrive and
 * answer on the main thread.
 *
 * Whatever is started here is stopped by [release], which [MainActivity]
 * calls when it pauses or is destroyed and when the engine is cleaned up, so
 * the phone is never left with the torch on, a tone playing, vibrating,
 * recording or playing back. A fingerprint prompt is closed by
 * [cancelPrompt] when the Activity stops instead: showing the prompt may
 * pause the Activity on some phones.
 */
class HardwareTestChannel(private val activity: Activity) : MethodChannel.MethodCallHandler {
    private val app = activity.applicationContext
    private val audio = app.getSystemService(Context.AUDIO_SERVICE) as AudioManager
    private val cameras = app.getSystemService(Context.CAMERA_SERVICE) as CameraManager

    /** The camera whose torch was turned on, or null when it is off. */
    private var torchCamera: String? = null
    private var tone: AudioTrack? = null

    /** Whether [vibrate] ran since the last [release]. */
    private var vibrating = false

    /** The audio mode before an earpiece tone, restored by [stopTone]. */
    private var previousMode: Int? = null

    private val mic = MicRecorder(app)
    private val fingerprint = FingerprintPrompt(activity)
    private val headphones = Headphones(app)

    private var channel: MethodChannel? = null
    private var recording: EventChannel? = null
    private var headphonesChannel: EventChannel? = null

    fun register(engine: FlutterEngine) {
        val messenger = engine.dartExecutor.binaryMessenger
        channel = MethodChannel(messenger, CHANNEL).also {
            it.setMethodCallHandler(this)
        }
        recording = EventChannel(messenger, RECORDING_CHANNEL).also {
            it.setStreamHandler(mic)
        }
        headphonesChannel = EventChannel(messenger, HEADPHONES_CHANNEL).also {
            it.setStreamHandler(headphones)
        }
    }

    /** Engine teardown: stops everything and detaches the handler. */
    fun unregister() {
        cancelPrompt()
        release()
        mic.dispose()
        channel?.setMethodCallHandler(null)
        channel = null
        recording?.setStreamHandler(null)
        recording = null
        headphones.release()
        headphonesChannel?.setStreamHandler(null)
        headphonesChannel = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "setTorch" -> {
                    val on = call.argument<Boolean>("on")
                        ?: return unavailable(result, "setTorch needs {on: bool}")
                    setTorch(on)
                    result.success(null)
                }
                "playTone" -> {
                    val earpiece = when (call.argument<String>("output")) {
                        "speaker" -> false
                        "earpiece" -> true
                        else -> return unavailable(result, "playTone needs output speaker|earpiece")
                    }
                    playTone(earpiece)
                    result.success(null)
                }
                "stopTone" -> {
                    stopTone()
                    result.success(null)
                }
                "vibrate" -> {
                    vibrate()
                    result.success(null)
                }
                "haptic" -> {
                    val effect = call.argument<String>("effect")
                        ?: return unavailable(result, "haptic needs {effect}")
                    haptic(effect)
                    result.success(null)
                }
                // Replies when playback ends, from MicRecorder.
                "playRecording" -> mic.play(result)
                "discardRecording" -> {
                    mic.discard()
                    result.success(null)
                }
                // Replies when the prompt closes, from FingerprintPrompt.
                "authenticate" -> {
                    val title = call.argument<String>("title")
                    val subtitle = call.argument<String>("subtitle")
                    val cancel = call.argument<String>("cancel")
                    if (title.isNullOrEmpty() || subtitle == null || cancel.isNullOrEmpty()) {
                        return unavailable(result, "authenticate needs {title, subtitle, cancel}")
                    }
                    fingerprint.authenticate(title, subtitle, cancel, result)
                }
                "openBluetoothSettings" -> {
                    activity.startActivity(Intent(Settings.ACTION_BLUETOOTH_SETTINGS))
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        } catch (e: Throwable) {
            unavailable(result, e.message ?: call.method)
        }
    }

    /**
     * Closes a fingerprint prompt that is showing (its call answers
     * `canceled`); never throws.
     */
    fun cancelPrompt() {
        safe { fingerprint.cancel() }
    }

    /**
     * Stops the tone, the vibration, the recording and the playback and turns
     * the torch off; never throws.
     */
    fun release() {
        safe { mic.release() }
        safe { stopTone() }
        safe { setTorch(false) }
        if (vibrating) {
            vibrating = false
            safe { vibrator().cancel() }
        }
    }

    private fun unavailable(result: MethodChannel.Result, message: String) {
        result.error("unavailable", message, null)
    }

    // Torch -----------------------------------------------------------------

    private fun setTorch(on: Boolean) {
        if (!on) {
            val id = torchCamera ?: return
            torchCamera = null
            cameras.setTorchMode(id, false)
            return
        }
        val id = torchCamera ?: cameras.cameraIdList.firstOrNull { camera ->
            safe {
                cameras.getCameraCharacteristics(camera)
                    .get(CameraCharacteristics.FLASH_INFO_AVAILABLE)
            } == true
        } ?: throw IllegalStateException("No camera with a flash")
        cameras.setTorchMode(id, true)
        torchCamera = id
    }

    // Tone ------------------------------------------------------------------

    private fun playTone(earpiece: Boolean) {
        stopTone()
        try {
            if (earpiece) routeToEarpiece()
            val usage = if (earpiece) {
                AudioAttributes.USAGE_VOICE_COMMUNICATION
            } else {
                AudioAttributes.USAGE_MEDIA
            }
            val contentType = if (earpiece) {
                AudioAttributes.CONTENT_TYPE_SPEECH
            } else {
                AudioAttributes.CONTENT_TYPE_MUSIC
            }
            val samples = sineLoop()
            val track = AudioTrack.Builder()
                .setAudioAttributes(
                    AudioAttributes.Builder().setUsage(usage).setContentType(contentType).build(),
                )
                .setAudioFormat(
                    AudioFormat.Builder()
                        .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                        .setSampleRate(SAMPLE_RATE)
                        .setChannelMask(AudioFormat.CHANNEL_OUT_MONO)
                        .build(),
                )
                .setTransferMode(AudioTrack.MODE_STATIC)
                .setBufferSizeInBytes(samples.size * 2)
                .build()
            tone = track
            // A static track is STATE_NO_STATIC_DATA until written.
            check(track.state != AudioTrack.STATE_UNINITIALIZED) { "AudioTrack not initialized" }
            val written = track.write(samples, 0, samples.size)
            check(written == samples.size) { "AudioTrack write failed: $written" }
            check(track.state == AudioTrack.STATE_INITIALIZED) { "AudioTrack has no data" }
            check(track.setLoopPoints(0, samples.size, -1) == AudioTrack.SUCCESS) {
                "AudioTrack loop failed"
            }
            track.play()
        } catch (e: Throwable) {
            stopTone()
            throw e
        }
    }

    /** Stops and releases the tone, then restores the audio routing. */
    private fun stopTone() {
        tone?.let { track ->
            tone = null
            safe { track.stop() }
            safe { track.release() }
        }
        val mode = previousMode ?: return
        previousMode = null
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            safe { audio.clearCommunicationDevice() }
        }
        safe { audio.mode = mode }
    }

    /**
     * Communication mode on the built-in earpiece; throws when there is none.
     * [previousMode] is set first, so the caller's [stopTone] restores it.
     */
    @Suppress("DEPRECATION")
    private fun routeToEarpiece() {
        previousMode = audio.mode
        audio.mode = AudioManager.MODE_IN_COMMUNICATION
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val earpiece = audio.availableCommunicationDevices
                .firstOrNull { it.type == AudioDeviceInfo.TYPE_BUILTIN_EARPIECE }
            check(earpiece != null && audio.setCommunicationDevice(earpiece)) { "No earpiece" }
        } else {
            audio.isSpeakerphoneOn = false
        }
    }

    /** 100 ms of a 1 kHz sine (a whole number of periods, so it loops cleanly). */
    private fun sineLoop(): ShortArray {
        val frames = SAMPLE_RATE / 10
        return ShortArray(frames) { i ->
            (sin(2 * PI * TONE_HZ * i / SAMPLE_RATE) * AMPLITUDE).toInt().toShort()
        }
    }

    // Vibration -------------------------------------------------------------

    @Suppress("DEPRECATION")
    private fun vibrator(): Vibrator =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            (app.getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as VibratorManager)
                .defaultVibrator
        } else {
            app.getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
        }

    @Suppress("DEPRECATION")
    private fun vibrate() {
        val vibrator = vibrator()
        check(vibrator.hasVibrator()) { "No vibrator" }
        vibrating = true
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            vibrator.vibrate(VibrationEffect.createWaveform(PATTERN, -1))
        } else {
            vibrator.vibrate(PATTERN, -1)
        }
    }

    /**
     * One haptic effect: `tick`, `light`, `medium`, `strong` or `double`.
     * The predefined effects (API 29+) are the ones the phone's maker tuned;
     * older phones, and `light`, get a short one-shot at an amplitude.
     */
    @Suppress("DEPRECATION")
    private fun haptic(effect: String) {
        val vibrator = vibrator()
        check(vibrator.hasVibrator()) { "No vibrator" }
        vibrating = true
        val predefined = when (effect) {
            "tick" -> VibrationEffect.EFFECT_TICK
            "medium" -> VibrationEffect.EFFECT_CLICK
            "strong" -> VibrationEffect.EFFECT_HEAVY_CLICK
            "double" -> VibrationEffect.EFFECT_DOUBLE_CLICK
            "light" -> null
            else -> throw IllegalArgumentException("Unknown haptic effect: $effect")
        }
        if (predefined != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            vibrator.vibrate(VibrationEffect.createPredefined(predefined))
            return
        }
        val millis = when (effect) {
            "tick" -> 10L
            "light" -> 20L
            "medium" -> 40L
            else -> 80L
        }
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
            if (effect == "double") vibrator.vibrate(longArrayOf(0, 30, 60, 30), -1) else vibrator.vibrate(millis)
            return
        }
        val amplitude = if (vibrator.hasAmplitudeControl()) {
            when (effect) {
                "tick", "light" -> 70
                "medium" -> 150
                else -> 255
            }
        } else {
            VibrationEffect.DEFAULT_AMPLITUDE
        }
        vibrator.vibrate(
            if (effect == "double") {
                VibrationEffect.createWaveform(longArrayOf(0, 30, 60, 30), -1)
            } else {
                VibrationEffect.createOneShot(millis, amplitude)
            },
        )
    }

    private companion object {
        const val CHANNEL = "app.spectra/tests"
        const val RECORDING_CHANNEL = "app.spectra/recording"
        const val HEADPHONES_CHANNEL = "app.spectra/headphones"
        const val SAMPLE_RATE = 44100
        const val TONE_HZ = 1000.0
        const val AMPLITUDE = 0.8 * Short.MAX_VALUE

        /** Off, on, off, on, off, on (ms): short · long · short. */
        val PATTERN = longArrayOf(0, 150, 100, 600, 100, 150)
    }
}
