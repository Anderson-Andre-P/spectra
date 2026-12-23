package app.spectra

import android.app.Activity
import android.os.Build
import app.spectra.device.safe
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Registers the channels of the radio and screen tests: the
 * `app.spectra/signals` method channel (`wifiScan`, `captureImage`,
 * `bluetoothNeedsLocation`) and the
 * `app.spectra/gps`, `app.spectra/sim`, `app.spectra/bluetooth` and
 * `app.spectra/power` streams. See
 * `docs/native-contract.md`. Calls arrive and answer on the main thread.
 *
 * [release] (Activity destroy, engine detach) stops the streams and answers
 * any scan or camera call still waiting. An Activity pause releases nothing:
 * the camera app and the screen turning off both pause the Activity while
 * the tests still wait for them. Dart cancels the streams when a test is
 * left.
 */
class SignalChannels(private val activity: Activity) : MethodChannel.MethodCallHandler {
    private val wifi = WifiScanner(activity)
    private val camera = CameraCapture(activity)
    private val gps = GpsStream(activity)
    private val sim = SimSignalStream(activity)
    private val bluetooth = BluetoothScanner(activity)
    private val power = PowerButtonStream(activity)

    private var channel: MethodChannel? = null
    private val streams = mutableListOf<EventChannel>()

    fun register(engine: FlutterEngine) {
        val messenger = engine.dartExecutor.binaryMessenger
        channel = MethodChannel(messenger, CHANNEL).also { it.setMethodCallHandler(this) }
        streams += EventChannel(messenger, GPS_CHANNEL).also { it.setStreamHandler(gps) }
        streams += EventChannel(messenger, SIM_CHANNEL).also { it.setStreamHandler(sim) }
        streams += EventChannel(messenger, BLUETOOTH_CHANNEL).also { it.setStreamHandler(bluetooth) }
        streams += EventChannel(messenger, POWER_CHANNEL).also { it.setStreamHandler(power) }
    }

    /** Engine teardown: stops everything and detaches the handlers. */
    fun unregister() {
        release()
        channel?.setMethodCallHandler(null)
        channel = null
        streams.forEach { it.setStreamHandler(null) }
        streams.clear()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                // Reply when the scan or the camera ends.
                "wifiScan" -> wifi.scan(result)
                "captureImage" -> {
                    val facing = call.argument<String>("facing")
                        ?: return result.error("unavailable", "captureImage needs {facing}", null)
                    camera.capture(facing, result)
                }
                // Before Android 12 a Bluetooth scan is a location permission.
                "bluetoothNeedsLocation" ->
                    result.success(Build.VERSION.SDK_INT < Build.VERSION_CODES.S)
                else -> result.notImplemented()
            }
        } catch (e: Throwable) {
            result.error("unavailable", e.message ?: call.method, null)
        }
    }

    /** From `MainActivity.onActivityResult`; true when the result was ours. */
    fun onActivityResult(requestCode: Int, resultCode: Int): Boolean =
        camera.onActivityResult(requestCode, resultCode)

    /** Stops the streams and answers what is waiting; never throws. */
    fun release() {
        safe { wifi.cancel() }
        safe { camera.cancel() }
        safe { gps.release() }
        safe { sim.release() }
        safe { bluetooth.release() }
        safe { power.release() }
    }

    private companion object {
        const val CHANNEL = "app.spectra/signals"
        const val GPS_CHANNEL = "app.spectra/gps"
        const val SIM_CHANNEL = "app.spectra/sim"
        const val BLUETOOTH_CHANNEL = "app.spectra/bluetooth"
        const val POWER_CHANNEL = "app.spectra/power"
    }
}
