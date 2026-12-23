package app.spectra.device

import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.BatteryManager
import android.os.Build
import android.os.PowerManager
import java.io.File

class ThermalCollector(private val context: Context) {
    fun read(): Map<String, Any?> {
        val code = safe {
            if (Build.VERSION.SDK_INT >= 29) {
                (context.getSystemService(Context.POWER_SERVICE) as? PowerManager)?.currentThermalStatus
            } else null
        }
        val zones = zones()
        return mapOf(
            "status" to code?.let { statusName(it) },
            "isThrottling" to code?.let { it >= 2 },
            "batteryTemperatureC" to safe {
                context.registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
                    ?.getIntExtra(BatteryManager.EXTRA_TEMPERATURE, Int.MIN_VALUE)
                    ?.takeIf { it != Int.MIN_VALUE }?.let { it / 10.0 }
            },
            "headroom" to headroom(),
            "zones" to zones,
            "zoneCount" to zones.size,
        )
    }

    /**
     * `PowerManager.getThermalHeadroom(0)` (API 30+): how close the device is to
     * severe throttling, 0 cold to 1 at the limit (it can pass 1). NaN while the
     * platform has no estimate or when asked too often; both are null here.
     */
    private fun headroom(): Double? = safe {
        if (Build.VERSION.SDK_INT < 30) return@safe null
        val pm = context.getSystemService(Context.POWER_SERVICE) as? PowerManager
        pm?.getThermalHeadroom(0)?.takeIf { it.isFinite() && it >= 0f }?.toDouble()
    }

    private fun statusName(code: Int) = when (code) {
        0 -> "none"
        1 -> "light"
        2 -> "moderate"
        3 -> "severe"
        4 -> "critical"
        5 -> "emergency"
        6 -> "shutdown"
        else -> null
    }

    private fun zones(): List<Map<String, Any?>> = safe {
        File("/sys/class/thermal").listFiles { f -> f.name.startsWith("thermal_zone") }
            ?.sortedBy { it.name.removePrefix("thermal_zone").toIntOrNull() ?: 0 }
            ?.mapNotNull { z ->
                val raw = readLong("${z.path}/temp") ?: return@mapNotNull null
                // Most kernels report millidegrees; a few report whole degrees.
                val c = if (Math.abs(raw) >= 1000) raw / 1000.0 else raw.toDouble()
                mapOf("name" to (readText("${z.path}/type") ?: z.name), "temperatureC" to c)
            }
    } ?: emptyList()
}
