package app.spectra

import android.content.Intent
import android.view.KeyEvent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var hardwareTests: HardwareTestChannel? = null
    private var volumeKeys: VolumeKeys? = null
    private var signals: SignalChannels? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        DeviceChannel(this).register(flutterEngine)
        hardwareTests = HardwareTestChannel(this).also { it.register(flutterEngine) }
        volumeKeys = VolumeKeys().also { it.register(flutterEngine) }
        signals = SignalChannels(this).also { it.register(flutterEngine) }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        hardwareTests?.unregister()
        hardwareTests = null
        volumeKeys?.unregister()
        volumeKeys = null
        signals?.unregister()
        signals = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    /**
     * Volume keys go to the test while it listens, before Flutter's key
     * handling; otherwise they set the volume.
     */
    override fun dispatchKeyEvent(event: KeyEvent): Boolean =
        volumeKeys?.dispatch(event) == true || super.dispatchKeyEvent(event)

    /** Never leave the torch on, a tone playing or the volume keys captured. */
    override fun onPause() {
        hardwareTests?.release()
        volumeKeys?.release()
        super.onPause()
    }

    /**
     * The fingerprint prompt closes on stop, not on pause: showing it may
     * pause the Activity on some phones.
     */
    override fun onStop() {
        hardwareTests?.cancelPrompt()
        super.onStop()
    }

    /** The system camera of the camera tests answers here. */
    @Suppress("DEPRECATION")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (signals?.onActivityResult(requestCode, resultCode) == true) return
        super.onActivityResult(requestCode, resultCode, data)
    }

    override fun onDestroy() {
        signals?.release()
        hardwareTests?.cancelPrompt()
        hardwareTests?.release()
        volumeKeys?.release()
        super.onDestroy()
    }
}
