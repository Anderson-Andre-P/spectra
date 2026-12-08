package app.spectra.device

import android.content.Context
import android.content.pm.PackageManager
import android.hardware.Sensor
import android.hardware.SensorManager
import android.os.Build
import android.os.Vibrator

class TestsCollector(private val context: Context) {
    private val pm: PackageManager = context.packageManager

    private fun has(feature: String): Boolean = safe { pm.hasSystemFeature(feature) } ?: false

    @Suppress("DEPRECATION")
    fun read(): Map<String, Any?> {
        val sm = context.getSystemService(Context.SENSOR_SERVICE) as? SensorManager
        return mapOf(
            "display" to true,
            "multitouchPoints" to when {
                has(PackageManager.FEATURE_TOUCHSCREEN_MULTITOUCH_JAZZHAND) -> 5
                has(PackageManager.FEATURE_TOUCHSCREEN_MULTITOUCH_DISTINCT) -> 2
                has(PackageManager.FEATURE_TOUCHSCREEN_MULTITOUCH) -> 2
                has(PackageManager.FEATURE_TOUCHSCREEN) -> 1
                else -> null
            },
            "flashlight" to has(PackageManager.FEATURE_CAMERA_FLASH),
            "loudspeaker" to has(PackageManager.FEATURE_AUDIO_OUTPUT),
            "microphone" to has(PackageManager.FEATURE_MICROPHONE),
            "proximity" to safe { sm?.getDefaultSensor(Sensor.TYPE_PROXIMITY) != null },
            "lightSensor" to safe { sm?.getDefaultSensor(Sensor.TYPE_LIGHT) != null },
            "vibration" to safe { (context.getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator)?.hasVibrator() },
            "fingerprint" to has(PackageManager.FEATURE_FINGERPRINT),
            "volumeButtons" to null,
        )
    }
}
