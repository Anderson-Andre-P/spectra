package app.spectra

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Build
import app.spectra.device.safe
import io.flutter.plugin.common.EventChannel

/**
 * The `app.spectra/power` stream: `'screenOff'` and `'screenOn'` as the
 * screen turns off and on (the power button, or the screen timeout), while
 * listened. See `docs/native-contract.md`. Main thread only.
 */
class PowerButtonStream(context: Context) : EventChannel.StreamHandler {
    private val app = context.applicationContext
    private var receiver: BroadcastReceiver? = null

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        release()
        val sink = events ?: return
        val r = object : BroadcastReceiver() {
            override fun onReceive(context: Context?, intent: Intent?) {
                when (intent?.action) {
                    Intent.ACTION_SCREEN_OFF -> sink.success("screenOff")
                    Intent.ACTION_SCREEN_ON -> sink.success("screenOn")
                }
            }
        }
        val filter = IntentFilter().apply {
            addAction(Intent.ACTION_SCREEN_OFF)
            addAction(Intent.ACTION_SCREEN_ON)
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            app.registerReceiver(r, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            @Suppress("UnspecifiedRegisterReceiverFlag")
            app.registerReceiver(r, filter)
        }
        receiver = r
    }

    override fun onCancel(arguments: Any?) {
        release()
    }

    fun release() {
        receiver?.let { r -> safe { app.unregisterReceiver(r) } }
        receiver = null
    }
}
