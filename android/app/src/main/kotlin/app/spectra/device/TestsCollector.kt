package app.spectra.device

import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.hardware.Sensor
import android.hardware.SensorManager
import android.hardware.biometrics.BiometricManager
import android.media.AudioDeviceInfo
import android.media.AudioManager
import android.os.BatteryManager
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
            "fingerprint" to fingerprint(),
            "volumeButtons" to null,
            "earpiece" to earpiece(),
            "accelerometer" to safe { sm?.getDefaultSensor(Sensor.TYPE_ACCELEROMETER) != null },
            "bluetooth" to has(PackageManager.FEATURE_BLUETOOTH),
            "compass" to safe {
                sm?.getDefaultSensor(Sensor.TYPE_MAGNETIC_FIELD) != null &&
                    sm.getDefaultSensor(Sensor.TYPE_ACCELEROMETER) != null
            },
            "gyroscope" to safe { sm?.getDefaultSensor(Sensor.TYPE_GYROSCOPE) != null },
            "wifi" to has(PackageManager.FEATURE_WIFI),
            "gps" to has(PackageManager.FEATURE_LOCATION_GPS),
            "sim" to has(PackageManager.FEATURE_TELEPHONY),
            "powerButton" to null,
            "rearCamera" to has(PackageManager.FEATURE_CAMERA),
            "frontCamera" to has(PackageManager.FEATURE_CAMERA_FRONT),
            "haptics" to safe {
                (context.getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator)?.hasAmplitudeControl()
            },
            "battery" to battery(),
        )
    }

    /** True when the phone lists a built-in earpiece among its audio outputs. */
    private fun earpiece(): Boolean? = safe {
        val am = context.getSystemService(Context.AUDIO_SERVICE) as? AudioManager
        am?.getDevices(AudioManager.GET_DEVICES_OUTPUTS)
            ?.any { it.type == AudioDeviceInfo.TYPE_BUILTIN_EARPIECE }
    }

    /** `EXTRA_PRESENT` of the sticky battery broadcast; null when it is missing. */
    private fun battery(): Boolean? = safe {
        val intent = context.registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
        intent?.takeIf { it.hasExtra(BatteryManager.EXTRA_PRESENT) }
            ?.getBooleanExtra(BatteryManager.EXTRA_PRESENT, false)
    }

    /**
     * API 29+: `BiometricManager.canAuthenticate()` is not NO_HARDWARE or
     * HW_UNAVAILABLE. API 28: `FEATURE_FINGERPRINT`. Below 28: false (the
     * framework `BiometricPrompt` needs API 28).
     */
    @Suppress("DEPRECATION")
    private fun fingerprint(): Boolean? = when {
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q -> safe {
            val bm = context.getSystemService(BiometricManager::class.java)
            bm?.canAuthenticate()?.let {
                it != BiometricManager.BIOMETRIC_ERROR_NO_HARDWARE &&
                    it != BiometricManager.BIOMETRIC_ERROR_HW_UNAVAILABLE
            }
        }
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.P -> has(PackageManager.FEATURE_FINGERPRINT)
        else -> false
    }
}
