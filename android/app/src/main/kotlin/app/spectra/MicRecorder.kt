package app.spectra

import android.Manifest
import android.annotation.SuppressLint
import android.content.Context
import android.content.pm.PackageManager
import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioRecord
import android.media.AudioTrack
import android.media.MediaRecorder
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import app.spectra.device.safe
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.atomic.AtomicBoolean
import kotlin.math.abs

/**
 * The microphone test: the `app.spectra/recording` stream handler plus the
 * playback behind `playRecording` / `discardRecording`. See
 * `docs/native-contract.md`.
 *
 * Listening records 3 s of 16 kHz mono PCM16 from the microphone on a worker
 * thread and emits `{level, elapsedMs}` every 100 ms (level = peak absolute
 * sample of the window / 32767), then ends the stream. The samples stay in
 * memory only. Playback runs on a worker thread too. Every field below is
 * read and written on the main thread only; workers talk back through
 * [main], and a job that is no longer the current one is ignored.
 */
class MicRecorder(context: Context) : EventChannel.StreamHandler {
    private val app = context.applicationContext
    private val main = Handler(Looper.getMainLooper())

    private var sink: EventChannel.EventSink? = null

    /** The recording in progress, or null. */
    private var capture: Job? = null

    /** The last complete recording, kept until [discard] or a new one. */
    private var recording: ShortArray? = null

    /** The playback in progress and the call waiting for it, or null. */
    private var playback: Job? = null
    private var pendingPlay: MethodChannel.Result? = null

    private class Job {
        val cancelled = AtomicBoolean(false)
    }

    // Recording -------------------------------------------------------------

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        sink = events
        stopCapture()
        stopPlayback()
        recording = null
        val granted = app.checkSelfPermission(Manifest.permission.RECORD_AUDIO) ==
            PackageManager.PERMISSION_GRANTED
        if (!granted) {
            safe { events?.error("permission", "RECORD_AUDIO is not granted", null) }
            return
        }
        val job = Job()
        capture = job
        Thread({ record(job) }, "spectra-mic-record").start()
    }

    /**
     * Stops a recording in progress and discards it. A recording that already
     * ended is kept: Dart cancels after the end of the stream too, and the
     * recording must survive that until [discard].
     */
    override fun onCancel(arguments: Any?) {
        sink = null
        stopCapture()
    }

    /** Worker thread: records, posts the levels, then hands the samples over. */
    @SuppressLint("MissingPermission") // Checked in onListen.
    private fun record(job: Job) {
        var record: AudioRecord? = null
        try {
            val minBytes = AudioRecord.getMinBufferSize(
                SAMPLE_RATE,
                AudioFormat.CHANNEL_IN_MONO,
                AudioFormat.ENCODING_PCM_16BIT,
            )
            check(minBytes > 0) { "AudioRecord buffer size failed: $minBytes" }
            val recorder = AudioRecord(
                MediaRecorder.AudioSource.MIC,
                SAMPLE_RATE,
                AudioFormat.CHANNEL_IN_MONO,
                AudioFormat.ENCODING_PCM_16BIT,
                maxOf(minBytes, WINDOW_SAMPLES * 2 * 2),
            )
            record = recorder
            check(recorder.state == AudioRecord.STATE_INITIALIZED) { "AudioRecord not initialized" }
            recorder.startRecording()
            check(recorder.recordingState == AudioRecord.RECORDSTATE_RECORDING) {
                "Microphone is busy"
            }
            val samples = ShortArray(WINDOW_SAMPLES * WINDOWS)
            val deadline = SystemClock.uptimeMillis() + DURATION_MS + SLACK_MS
            var offset = 0
            for (window in 1..WINDOWS) {
                val end = offset + WINDOW_SAMPLES
                while (offset < end) {
                    if (job.cancelled.get()) return
                    check(SystemClock.uptimeMillis() < deadline) { "AudioRecord stalled" }
                    val read = recorder.read(samples, offset, end - offset)
                    check(read >= 0) { "AudioRecord read failed: $read" }
                    offset += read
                }
                var peak = 0
                for (i in end - WINDOW_SAMPLES until end) {
                    peak = maxOf(peak, abs(samples[i].toInt()))
                }
                val level = minOf(1.0, peak / Short.MAX_VALUE.toDouble())
                val event = hashMapOf<String, Any>(
                    "level" to level,
                    "elapsedMs" to window * WINDOW_MS,
                )
                if (window < WINDOWS) {
                    main.post { if (capture === job) safe { sink?.success(event) } }
                } else {
                    // Keep the samples before the last level, so a cancel that
                    // follows the last event never drops a whole recording.
                    main.post {
                        if (capture !== job) return@post
                        capture = null
                        recording = samples
                        safe { sink?.success(event) }
                        safe { sink?.endOfStream() }
                    }
                }
            }
        } catch (e: Throwable) {
            val message = e.message ?: "Recording failed"
            main.post {
                if (capture !== job) return@post
                capture = null
                safe { sink?.error("unavailable", message, null) }
            }
        } finally {
            record?.let { r ->
                safe { r.stop() }
                safe { r.release() }
            }
        }
    }

    /** Main thread: tells the worker to stop; its samples are dropped. */
    private fun stopCapture(): Boolean {
        val job = capture ?: return false
        capture = null
        job.cancelled.set(true)
        return true
    }

    // Playback --------------------------------------------------------------

    /** Plays [recording]; [result] gets true at the end, false if stopped. */
    fun play(result: MethodChannel.Result) {
        val samples = recording
        if (samples == null || capture != null) {
            result.error("unavailable", "No recording to play", null)
            return
        }
        stopPlayback()
        val job = Job()
        playback = job
        pendingPlay = result
        Thread({ playOn(job, samples) }, "spectra-mic-play").start()
    }

    /** Worker thread: plays [samples] once and waits for the end. */
    private fun playOn(job: Job, samples: ShortArray) {
        var track: AudioTrack? = null
        var failure: String? = null
        try {
            val t = AudioTrack.Builder()
                .setAudioAttributes(
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_MEDIA)
                        .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
                        .build(),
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
            track = t
            // A static track is STATE_NO_STATIC_DATA until written.
            check(t.state != AudioTrack.STATE_UNINITIALIZED) { "AudioTrack not initialized" }
            val written = t.write(samples, 0, samples.size)
            check(written == samples.size) { "AudioTrack write failed: $written" }
            check(t.state == AudioTrack.STATE_INITIALIZED) { "AudioTrack has no data" }
            t.play()
            // The head can stop a few frames short on some phones: the
            // deadline ends the wait once the whole clip has had its time.
            val deadline = SystemClock.uptimeMillis() + DURATION_MS + SLACK_MS
            while (!job.cancelled.get() &&
                t.playbackHeadPosition < samples.size &&
                SystemClock.uptimeMillis() < deadline
            ) {
                Thread.sleep(POLL_MS)
            }
        } catch (e: Throwable) {
            failure = e.message ?: "Playback failed"
        } finally {
            track?.let { used ->
                safe { used.stop() }
                safe { used.release() }
            }
        }
        val error = failure
        main.post {
            if (playback !== job) return@post
            playback = null
            val result = pendingPlay ?: return@post
            pendingPlay = null
            safe {
                if (error != null) {
                    result.error("unavailable", error, null)
                } else {
                    result.success(true)
                }
            }
        }
    }

    /** Main thread: stops playback; a waiting `playRecording` gets false. */
    private fun stopPlayback() {
        playback?.cancelled?.set(true)
        playback = null
        val result = pendingPlay ?: return
        pendingPlay = null
        safe { result.success(false) }
    }

    // Lifecycle -------------------------------------------------------------

    /** `discardRecording`: stops everything and drops the samples. */
    fun discard() {
        if (stopCapture()) {
            safe { sink?.error("interrupted", "Recording discarded", null) }
        }
        stopPlayback()
        recording = null
    }

    /**
     * Activity pause or destroy: stops a recording in progress (its stream
     * gets an `interrupted` error, so Dart never waits for an end that will
     * not come) and any playback. A finished recording is kept.
     */
    fun release() {
        if (stopCapture()) {
            safe { sink?.error("interrupted", "Recording stopped by the system", null) }
        }
        stopPlayback()
    }

    /** Engine detach: [release], then forget the samples and the stream. */
    fun dispose() {
        release()
        recording = null
        sink = null
    }

    private companion object {
        const val SAMPLE_RATE = 16000
        const val WINDOW_MS = 100
        const val WINDOW_SAMPLES = SAMPLE_RATE * WINDOW_MS / 1000
        const val WINDOWS = 30
        const val DURATION_MS = WINDOW_MS * WINDOWS
        const val SLACK_MS = 2000
        const val POLL_MS = 20L
    }
}
