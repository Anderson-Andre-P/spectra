package app.spectra.device

import android.bluetooth.BluetoothManager
import android.bluetooth.BluetoothStatusCodes
import android.content.Context
import android.content.pm.PackageManager
import android.hardware.ConsumerIrManager
import android.location.LocationManager
import android.net.wifi.ScanResult
import android.net.wifi.WifiManager
import android.nfc.NfcAdapter
import android.os.Build
import android.telephony.TelephonyManager
import android.telephony.euicc.EuiccManager

class WirelessCollector(private val context: Context) {
    private val pm: PackageManager = context.packageManager

    private fun has(feature: String): Boolean = safe { pm.hasSystemFeature(feature) } ?: false

    fun read(): Map<String, Any?> {
        val tm = context.getSystemService(Context.TELEPHONY_SERVICE) as? TelephonyManager
        val gps = has(PackageManager.FEATURE_LOCATION_GPS)
        return mapOf(
            "bluetooth" to bluetooth(),
            "nfc" to nfc(),
            "wifi" to wifi(),
            "locationEnabled" to safe {
                val lm = context.getSystemService(Context.LOCATION_SERVICE) as? LocationManager
                if (Build.VERSION.SDK_INT >= 28) lm?.isLocationEnabled else null
            },
            "uwb" to has("android.hardware.uwb"),
            "wifiDirect" to has(PackageManager.FEATURE_WIFI_DIRECT),
            // The IR service only exists on a phone with the emitter, so no service is a "no".
            "infrared" to safe {
                (context.getSystemService(Context.CONSUMER_IR_SERVICE) as? ConsumerIrManager)?.hasIrEmitter() ?: false
            },
            "usb" to mapOf(
                "host" to has(PackageManager.FEATURE_USB_HOST),
                "accessory" to has(PackageManager.FEATURE_USB_ACCESSORY),
            ),
            "simSlots" to safe {
                if (Build.VERSION.SDK_INT >= 30) tm?.activeModemCount
                else @Suppress("DEPRECATION") tm?.phoneCount
            },
            "hasEsim" to safe {
                if (Build.VERSION.SDK_INT >= 28) {
                    (context.getSystemService(Context.EUICC_SERVICE) as? EuiccManager)?.isEnabled
                } else null
            },
            "gnss" to if (gps) listOf("GPS") else emptyList<String>(),
            "visibleSatellites" to null,
            "usedSatellites" to null,
        )
    }

    private fun bluetooth(): Map<String, Any?> {
        val supported = has(PackageManager.FEATURE_BLUETOOTH)
        val le = has(PackageManager.FEATURE_BLUETOOTH_LE)
        val adapter = safe { (context.getSystemService(Context.BLUETOOTH_SERVICE) as? BluetoothManager)?.adapter }
        return mapOf(
            "supported" to supported,
            "enabled" to safe { adapter?.isEnabled },
            "le" to le,
            // Best effort: LE 2M PHY implies Bluetooth 5; plain LE implies 4.x.
            "leAudio" to safe {
                if (Build.VERSION.SDK_INT >= 33) adapter?.isLeAudioSupported == BluetoothStatusCodes.FEATURE_SUPPORTED else null
            },
            "version" to safe {
                when {
                    !le -> null
                    Build.VERSION.SDK_INT >= 26 && adapter?.isLe2MPhySupported == true -> "5.0"
                    else -> "4.0"
                }
            },
        )
    }

    private fun wifi(): Map<String, Any?> = mapOf(
        "supported" to has(PackageManager.FEATURE_WIFI),
        "enabled" to safe {
            @Suppress("DEPRECATION")
            (context.applicationContext.getSystemService(Context.WIFI_SERVICE) as? WifiManager)?.isWifiEnabled
        },
        "maxStandard" to safe { maxStandard() },
    )

    /** The newest 802.11 generation the radio supports (API 30+), else null. */
    private fun maxStandard(): String? {
        if (Build.VERSION.SDK_INT < 30) return null
        val wm = context.applicationContext.getSystemService(Context.WIFI_SERVICE) as? WifiManager ?: return null
        return when {
            Build.VERSION.SDK_INT >= 33 && wm.isWifiStandardSupported(ScanResult.WIFI_STANDARD_11BE) -> "wifi7"
            wm.isWifiStandardSupported(ScanResult.WIFI_STANDARD_11AX) ->
                if (Build.VERSION.SDK_INT >= 30 && wm.is6GHzBandSupported) "wifi6e" else "wifi6"
            wm.isWifiStandardSupported(ScanResult.WIFI_STANDARD_11AC) -> "wifi5"
            wm.isWifiStandardSupported(ScanResult.WIFI_STANDARD_11N) -> "wifi4"
            else -> "legacy"
        }
    }

    private fun nfc(): Map<String, Any?> = mapOf(
        "supported" to has(PackageManager.FEATURE_NFC),
        "enabled" to safe { NfcAdapter.getDefaultAdapter(context)?.isEnabled },
        "hce" to has(PackageManager.FEATURE_NFC_HOST_CARD_EMULATION),
    )
}
