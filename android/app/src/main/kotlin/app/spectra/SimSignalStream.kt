package app.spectra

import android.annotation.SuppressLint
import android.content.Context
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.telephony.SubscriptionManager
import android.telephony.TelephonyManager
import app.spectra.device.granted
import app.spectra.device.safe
import io.flutter.plugin.common.EventChannel

/**
 * The `app.spectra/sim` stream: a list with one `{slot, carrier, technology,
 * dbm, roaming, esim}` per active SIM, every 2 s while listened (a list
 * equal to the last one is not sent again). Needs `READ_PHONE_STATE`
 * (granted by Dart); without it the stream errors. See
 * `docs/native-contract.md`. Main thread only.
 */
class SimSignalStream(context: Context) : EventChannel.StreamHandler {
    private val app = context.applicationContext
    private val main = Handler(Looper.getMainLooper())

    private var sink: EventChannel.EventSink? = null
    private var last: List<Map<String, Any?>>? = null

    private val ticker = object : Runnable {
        override fun run() {
            val s = sink ?: return
            try {
                val sims = read()
                if (sims != last) {
                    last = sims
                    s.success(sims)
                }
            } catch (e: SecurityException) {
                release()
                s.error("permission", e.message, null)
                s.endOfStream()
                return
            }
            main.postDelayed(this, INTERVAL_MS)
        }
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        release()
        if (events == null) return
        if (!app.granted(android.Manifest.permission.READ_PHONE_STATE)) {
            events.error("permission", "READ_PHONE_STATE is not granted", null)
            events.endOfStream()
            return
        }
        sink = events
        main.post(ticker)
    }

    override fun onCancel(arguments: Any?) {
        release()
    }

    fun release() {
        main.removeCallbacks(ticker)
        sink = null
        last = null
    }

    @SuppressLint("MissingPermission")
    private fun read(): List<Map<String, Any?>> {
        val subscriptions = app.getSystemService(Context.TELEPHONY_SUBSCRIPTION_SERVICE)
            as? SubscriptionManager ?: return emptyList()
        val telephony = app.getSystemService(Context.TELEPHONY_SERVICE) as? TelephonyManager
            ?: return emptyList()
        return (subscriptions.activeSubscriptionInfoList ?: emptyList()).map { info ->
            val t = telephony.createForSubscriptionId(info.subscriptionId)
            mapOf(
                "slot" to info.simSlotIndex,
                "carrier" to (info.carrierName?.toString()?.takeIf { it.isNotEmpty() }
                    ?: t.networkOperatorName?.takeIf { it.isNotEmpty() }),
                "technology" to technology(t),
                "dbm" to dbm(t),
                "roaming" to safe { t.isNetworkRoaming },
                "esim" to if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) info.isEmbedded else null,
            )
        }
    }

    @SuppressLint("MissingPermission")
    @Suppress("DEPRECATION")
    private fun technology(t: TelephonyManager): String? = safe {
        when (t.dataNetworkType) {
            TelephonyManager.NETWORK_TYPE_GPRS, TelephonyManager.NETWORK_TYPE_EDGE,
            TelephonyManager.NETWORK_TYPE_CDMA, TelephonyManager.NETWORK_TYPE_1xRTT,
            TelephonyManager.NETWORK_TYPE_IDEN -> "2G"
            TelephonyManager.NETWORK_TYPE_UMTS, TelephonyManager.NETWORK_TYPE_EVDO_0,
            TelephonyManager.NETWORK_TYPE_EVDO_A, TelephonyManager.NETWORK_TYPE_HSDPA,
            TelephonyManager.NETWORK_TYPE_HSUPA, TelephonyManager.NETWORK_TYPE_HSPA,
            TelephonyManager.NETWORK_TYPE_EVDO_B, TelephonyManager.NETWORK_TYPE_EHRPD,
            TelephonyManager.NETWORK_TYPE_HSPAP, TelephonyManager.NETWORK_TYPE_TD_SCDMA -> "3G"
            TelephonyManager.NETWORK_TYPE_LTE, TelephonyManager.NETWORK_TYPE_IWLAN -> "4G"
            TelephonyManager.NETWORK_TYPE_NR -> "5G"
            else -> null
        }
    }

    /** The first cell's signal in dBm (API 29+); null when not reported. */
    private fun dbm(t: TelephonyManager): Int? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return null
        return safe {
            t.signalStrength?.cellSignalStrengths?.firstOrNull()?.dbm
                ?.takeIf { it != Int.MAX_VALUE && it < 0 }
        }
    }

    private companion object {
        const val INTERVAL_MS = 2000L
    }
}
