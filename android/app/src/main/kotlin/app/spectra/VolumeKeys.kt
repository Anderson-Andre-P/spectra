package app.spectra

import android.view.KeyEvent
import app.spectra.device.safe
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel

/**
 * The `app.spectra/keys` stream: while Dart listens, [MainActivity] hands its
 * volume key events here, they are consumed (the volume does not change) and
 * each press emits `'up'` or `'down'` once. With no listener the keys pass
 * through and the volume works normally. See `docs/native-contract.md`.
 *
 * Main thread only: the channel and the key events both arrive there.
 */
class VolumeKeys : EventChannel.StreamHandler {
    private var sink: EventChannel.EventSink? = null
    private var channel: EventChannel? = null

    fun register(engine: FlutterEngine) {
        channel = EventChannel(engine.dartExecutor.binaryMessenger, CHANNEL).also {
            it.setStreamHandler(this)
        }
    }

    /** Engine teardown: releases the keys and detaches the handler. */
    fun unregister() {
        release()
        channel?.setStreamHandler(null)
        channel = null
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        sink = events
    }

    override fun onCancel(arguments: Any?) {
        sink = null
    }

    /**
     * Stops consuming the keys (Activity pause or destroy, engine detach).
     * The stream stays open but silent; Dart listens again to capture again.
     */
    fun release() {
        sink = null
    }

    /** From `onKeyDown`: true when the key was consumed. */
    fun onKeyDown(keyCode: Int, event: KeyEvent): Boolean {
        val events = sink ?: return false
        val name = nameOf(keyCode) ?: return false
        // Holding the key repeats it; the press counts once.
        if (event.repeatCount == 0) safe { events.success(name) }
        return true
    }

    /** From `onKeyUp`: consumed while listened, so the volume stays put. */
    fun onKeyUp(keyCode: Int): Boolean = sink != null && nameOf(keyCode) != null

    private fun nameOf(keyCode: Int): String? = when (keyCode) {
        KeyEvent.KEYCODE_VOLUME_UP -> "up"
        KeyEvent.KEYCODE_VOLUME_DOWN -> "down"
        else -> null
    }

    private companion object {
        const val CHANNEL = "app.spectra/keys"
    }
}
