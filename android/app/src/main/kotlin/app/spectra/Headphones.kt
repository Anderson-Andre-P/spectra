package app.spectra

import android.annotation.SuppressLint
import android.content.Context
import android.media.AudioDeviceCallback
import android.media.AudioDeviceInfo
import android.media.AudioManager
import android.os.Handler
import android.os.Looper
import app.spectra.device.safe
import io.flutter.plugin.common.EventChannel

/**
 * The `app.spectra/headphones` stream: `true` while a headphone-like output
 * is connected (wired headset or headphones, USB headset, Bluetooth A2DP,
 * SCO or LE audio, hearing aid), else `false`. Listening emits the current
 * value, then each change. See `docs/native-contract.md`.
 *
 * Main thread only: the channel and the device callback (registered on the
 * main looper) both arrive there.
 */
class Headphones(context: Context) : EventChannel.StreamHandler {
    private val audio = context.applicationContext
        .getSystemService(Context.AUDIO_SERVICE) as AudioManager
    private val main = Handler(Looper.getMainLooper())

    private var sink: EventChannel.EventSink? = null
    private var registered = false

    /** The last value sent, so an unrelated device change sends nothing. */
    private var last: Boolean? = null

    private val callback = object : AudioDeviceCallback() {
        override fun onAudioDevicesAdded(addedDevices: Array<out AudioDeviceInfo>?) = update()

        override fun onAudioDevicesRemoved(removedDevices: Array<out AudioDeviceInfo>?) = update()
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        release()
        sink = events
        // Registering also reports the devices already there (onAudioDevicesAdded).
        registered = safe { audio.registerAudioDeviceCallback(callback, main) } != null
        update()
    }

    override fun onCancel(arguments: Any?) {
        release()
    }

    /** Stops watching the outputs; never throws. */
    fun release() {
        sink = null
        last = null
        if (!registered) return
        registered = false
        safe { audio.unregisterAudioDeviceCallback(callback) }
    }

    private fun update() {
        val events = sink ?: return
        val connected = connected()
        if (connected == last) return
        last = connected
        safe { events.success(connected) }
    }

    private fun connected(): Boolean = safe {
        audio.getDevices(AudioManager.GET_DEVICES_OUTPUTS).any { it.type in TYPES }
    } ?: false

    private companion object {
        /**
         * Inlined ints, so the newer ones (USB 26, LE audio 31) are safe on
         * older phones, which simply never report them (hearing aid is 28).
         */
        @SuppressLint("InlinedApi")
        val TYPES = setOf(
            AudioDeviceInfo.TYPE_WIRED_HEADSET,
            AudioDeviceInfo.TYPE_WIRED_HEADPHONES,
            AudioDeviceInfo.TYPE_USB_HEADSET,
            AudioDeviceInfo.TYPE_BLUETOOTH_A2DP,
            AudioDeviceInfo.TYPE_BLUETOOTH_SCO,
            AudioDeviceInfo.TYPE_BLE_HEADSET,
            AudioDeviceInfo.TYPE_BLE_SPEAKER,
            AudioDeviceInfo.TYPE_HEARING_AID,
        )
    }
}
