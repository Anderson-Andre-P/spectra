package app.spectra

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var hardwareTests: HardwareTestChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        DeviceChannel(this).register(flutterEngine)
        hardwareTests = HardwareTestChannel(this).also { it.register(flutterEngine) }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        hardwareTests?.unregister()
        hardwareTests = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    /** Never leave the torch on or a tone playing behind the app. */
    override fun onPause() {
        hardwareTests?.release()
        super.onPause()
    }

    override fun onDestroy() {
        hardwareTests?.release()
        super.onDestroy()
    }
}
