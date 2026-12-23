package app.spectra.device

import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.BatteryManager
import android.os.Build

class BatteryCollector(private val context: Context) {
    fun read(): Map<String, Any?> {
        val i = safe { context.registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED)) }
        val bm = context.getSystemService(Context.BATTERY_SERVICE) as? BatteryManager
        val level = i?.getIntExtra(BatteryManager.EXTRA_LEVEL, -1) ?: -1
        val scale = i?.getIntExtra(BatteryManager.EXTRA_SCALE, -1) ?: -1
        val voltage = i?.getIntExtra(BatteryManager.EXTRA_VOLTAGE, -1)?.takeIf { it > 0 }
        val temp = i?.getIntExtra(BatteryManager.EXTRA_TEMPERATURE, Int.MIN_VALUE)
            ?.takeIf { it != Int.MIN_VALUE }
        return mapOf(
            "levelPercent" to (if (level >= 0 && scale > 0) level * 100.0 / scale else
                safe { bm?.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY)?.takeIf { it > 0 }?.toDouble() }),
            "status" to status(i?.getIntExtra(BatteryManager.EXTRA_STATUS, -1)),
            "plugged" to plugged(i?.getIntExtra(BatteryManager.EXTRA_PLUGGED, 0) ?: 0),
            "health" to health(i?.getIntExtra(BatteryManager.EXTRA_HEALTH, -1)),
            "voltageMv" to voltage,
            "currentUa" to safe {
                bm?.getIntProperty(BatteryManager.BATTERY_PROPERTY_CURRENT_NOW)
                    ?.takeIf { it != Int.MIN_VALUE && it != 0 }
            },
            "temperatureC" to temp?.let { it / 10.0 },
            "technology" to i?.getStringExtra(BatteryManager.EXTRA_TECHNOLOGY)?.takeIf { it.isNotBlank() },
            "chargeCounterUah" to safe {
                bm?.getIntProperty(BatteryManager.BATTERY_PROPERTY_CHARGE_COUNTER)?.takeIf { it > 0 }
            },
            "designCapacityMah" to designCapacity(),
            "cycleCount" to safe {
                if (Build.VERSION.SDK_INT >= 34) {
                    i?.getIntExtra(BatteryManager.EXTRA_CYCLE_COUNT, -1)?.takeIf { it >= 0 }
                } else null
            },
            "chargeFullUah" to (readLong("/sys/class/power_supply/battery/charge_full")?.takeIf { it > 0 }
                ?: estimatedFullCharge(bm, level, scale)),
            "stateOfHealthPercent" to safe {
                if (Build.VERSION.SDK_INT >= 34) {
                    bm?.getIntProperty(BatteryManager.BATTERY_PROPERTY_STATE_OF_HEALTH)
                        ?.takeIf { it in 1..100 }
                } else null
            },
            "chargeTimeRemainingMs" to safe {
                if (Build.VERSION.SDK_INT >= 28) bm?.computeChargeTimeRemaining()?.takeIf { it > 0 } else null
            },
        )
    }

    /**
     * The charge the battery holds when full, in µAh, from the charge counter and
     * the level (counter / level). Used when the kernel does not let an app read
     * `charge_full`; below 20% the level is too coarse for the estimate to mean
     * anything, so it is null there.
     */
    private fun estimatedFullCharge(bm: BatteryManager?, level: Int, scale: Int): Long? = safe {
        if (level < 20 || scale <= 0) return@safe null
        val counter = bm?.getIntProperty(BatteryManager.BATTERY_PROPERTY_CHARGE_COUNTER)?.takeIf { it > 0 }
            ?: return@safe null
        (counter.toLong() * scale / level).takeIf { it > 0 }
    }

    private fun status(v: Int?) = when (v) {
        BatteryManager.BATTERY_STATUS_CHARGING -> "charging"
        BatteryManager.BATTERY_STATUS_DISCHARGING -> "discharging"
        BatteryManager.BATTERY_STATUS_FULL -> "full"
        BatteryManager.BATTERY_STATUS_NOT_CHARGING -> "not_charging"
        else -> "unknown"
    }

    private fun plugged(v: Int) = when {
        v and BatteryManager.BATTERY_PLUGGED_AC != 0 -> "ac"
        v and BatteryManager.BATTERY_PLUGGED_USB != 0 -> "usb"
        v and BatteryManager.BATTERY_PLUGGED_WIRELESS != 0 -> "wireless"
        else -> "none"
    }

    private fun health(v: Int?) = when (v) {
        BatteryManager.BATTERY_HEALTH_GOOD -> "good"
        BatteryManager.BATTERY_HEALTH_OVERHEAT -> "overheat"
        BatteryManager.BATTERY_HEALTH_DEAD -> "dead"
        BatteryManager.BATTERY_HEALTH_OVER_VOLTAGE -> "over_voltage"
        BatteryManager.BATTERY_HEALTH_UNSPECIFIED_FAILURE -> "failure"
        BatteryManager.BATTERY_HEALTH_COLD -> "cold"
        else -> "unknown"
    }

    /** Reads `battery.capacity` from the hidden PowerProfile class. */
    private fun designCapacity(): Double? = safe {
        val cls = Class.forName("com.android.internal.os.PowerProfile")
        val profile = cls.getConstructor(Context::class.java).newInstance(context)
        (cls.getMethod("getBatteryCapacity").invoke(profile) as? Double)?.takeIf { it > 0 }
    }
}
