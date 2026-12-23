package app.spectra.device

import android.content.Context
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.net.wifi.WifiInfo
import android.net.wifi.WifiManager
import android.os.Build
import android.telephony.TelephonyManager

@Suppress("DEPRECATION")
class NetworkCollector(private val context: Context) {
    fun read(): Map<String, Any?> {
        val cm = context.getSystemService(Context.CONNECTIVITY_SERVICE) as? ConnectivityManager
        val caps = safe { cm?.getNetworkCapabilities(cm.activeNetwork) }
        val online = safe { caps?.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET) == true }
        return mapOf(
            "wifi" to wifi(cm),
            "cellular" to cellular(),
            "isOnline" to (online ?: false),
        )
    }

    private fun wifi(cm: ConnectivityManager?): Map<String, Any?> {
        val wm = context.applicationContext.getSystemService(Context.WIFI_SERVICE) as? WifiManager
        val info: WifiInfo? = safe { wm?.connectionInfo }
        val connected = info != null && info.networkId != -1 && info.rssi > -127
        val link = safe { cm?.getLinkProperties(cm.activeNetwork) }
        val onWifi = safe {
            cm?.getNetworkCapabilities(cm.activeNetwork)?.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) == true
        } == true
        val freq = if (connected) info?.frequency?.takeIf { it > 0 } else null
        return mapOf(
            "ssid" to safe {
                if (!connected) null else info?.ssid?.removeSurrounding("\"")
                    ?.takeIf { it.isNotBlank() && it != WifiManager.UNKNOWN_SSID }
            },
            "rssiDbm" to if (connected) info?.rssi else null,
            "linkSpeedMbps" to if (connected) info?.linkSpeed?.takeIf { it > 0 } else null,
            "frequencyMhz" to freq,
            "channel" to freq?.let { channel(it) },
            "standard" to if (connected) standard(info, freq) else null,
            "localIp" to safe {
                if (onWifi) link?.linkAddresses?.map { it.address }
                    ?.firstOrNull { it is java.net.Inet4Address }?.hostAddress else null
            },
            "ipv6" to safe {
                if (onWifi) link?.linkAddresses?.map { it.address }
                    ?.firstOrNull { it is java.net.Inet6Address && !it.isLoopbackAddress }
                    ?.hostAddress?.substringBefore('%') else null
            },
            "gateway" to safe {
                if (onWifi) link?.routes?.firstOrNull { it.isDefaultRoute && it.gateway is java.net.Inet4Address }
                    ?.gateway?.hostAddress else null
            },
            "dns" to safe { if (onWifi) link?.dnsServers?.firstOrNull()?.hostAddress else null },
        )
    }

    private fun channel(mhz: Int): Int? = when {
        mhz == 2484 -> 14
        mhz in 2412..2472 -> (mhz - 2407) / 5
        mhz in 5000..5895 -> (mhz - 5000) / 5
        mhz in 5955..7115 -> (mhz - 5950) / 5
        else -> null
    }

    private fun standard(info: WifiInfo?, freq: Int?): String? = safe {
        if (Build.VERSION.SDK_INT < 30 || info == null) return@safe null
        when (info.wifiStandard) {
            1 -> "legacy"
            4 -> "wifi4"
            5 -> "wifi5"
            6 -> if (freq != null && freq >= 5925) "wifi6e" else "wifi6"
            8 -> "wifi7"
            else -> null
        }
    }

    private fun cellular(): Map<String, Any?> {
        val tm = context.getSystemService(Context.TELEPHONY_SERVICE) as? TelephonyManager
        return mapOf(
            "carrier" to safe { tm?.networkOperatorName?.takeIf { it.isNotBlank() } },
            // dataNetworkType needs READ_PHONE_STATE on API 30+; null when denied.
            "technology" to safe {
                // API 30+ throws without READ_PHONE_STATE: say nothing instead.
                val allowed = Build.VERSION.SDK_INT < 30 ||
                    context.granted(android.Manifest.permission.READ_PHONE_STATE)
                when (if (allowed) tm?.dataNetworkType else null) {
                    TelephonyManager.NETWORK_TYPE_GPRS, TelephonyManager.NETWORK_TYPE_EDGE,
                    TelephonyManager.NETWORK_TYPE_CDMA, TelephonyManager.NETWORK_TYPE_1xRTT,
                    TelephonyManager.NETWORK_TYPE_IDEN -> "2g"
                    TelephonyManager.NETWORK_TYPE_UMTS, TelephonyManager.NETWORK_TYPE_EVDO_0,
                    TelephonyManager.NETWORK_TYPE_EVDO_A, TelephonyManager.NETWORK_TYPE_HSDPA,
                    TelephonyManager.NETWORK_TYPE_HSUPA, TelephonyManager.NETWORK_TYPE_HSPA,
                    TelephonyManager.NETWORK_TYPE_EVDO_B, TelephonyManager.NETWORK_TYPE_EHRPD,
                    TelephonyManager.NETWORK_TYPE_HSPAP, TelephonyManager.NETWORK_TYPE_TD_SCDMA -> "3g"
                    TelephonyManager.NETWORK_TYPE_LTE, TelephonyManager.NETWORK_TYPE_IWLAN -> "4g"
                    TelephonyManager.NETWORK_TYPE_NR -> "5g"
                    else -> null
                }
            },
            "signalDbm" to null,
        )
    }
}
