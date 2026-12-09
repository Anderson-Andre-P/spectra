package app.spectra

import android.view.KeyEvent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var hardwareTests: HardwareTestChannel? = null
    private var volumeKeys: VolumeKeys? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        DeviceChannel(this).register(flutterEngine)
        hardwareTests = HardwareTestChannel(this).also { it.register(flutterEngine) }
        volumeKeys = VolumeKeys().also { it.register(flutterEngine) }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        hardwareTests?.unregister()
        hardwareTests = null
        volumeKeys?.unregister()
        volumeKeys = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    /** Volume keys go to the test while it listens; otherwise they set the volume. */
    override fun onKeyDown(keyCode: Int, event: KeyEvent): Boolean =
        volumeKeys?.onKeyDown(keyCode, event) == true || super.onKeyDown(keyCode, event)

    override fun onKeyUp(keyCode: Int, event: KeyEvent): Boolean =
        volumeKeys?.onKeyUp(keyCode) == true || super.onKeyUp(keyCode, event)

    /** Never leave the torch on, a tone playing or the volume keys captured. */
    override fun onPause() {
        hardwareTests?.release()
        volumeKeys?.release()
        super.onPause()
    }

    override fun onDestroy() {
        hardwareTests?.release()
        volumeKeys?.release()
        super.onDestroy()
    }
}
