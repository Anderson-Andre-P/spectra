package app.spectra

import android.annotation.SuppressLint
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.net.wifi.ScanResult
import android.net.wifi.WifiManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import app.spectra.device.granted
import app.spectra.device.safe
import io.flutter.plugin.common.MethodChannel

/**
 * The `wifiScan` call of `app.spectra/signals`: asks the system for a scan
 * and answers with the networks seen, strongest first. See
 * `docs/native-contract.md`. Main thread only.
 *
 * The system throttles scans (four per two minutes in the foreground); then
 * the scan is refused and the last results are answered instead.
 */
class WifiScanner(context: Context) {
    private val app = context.applicationContext
    private val wifi = app.getSystemService(Context.WIFI_SERVICE) as? WifiManager
    private val main = Handler(Looper.getMainLooper())

    private var pending: MethodChannel.Result? = null
    private var receiver: BroadcastReceiver? = null
    private val timeout = Runnable { finish() }

    fun scan(result: MethodChannel.Result) {
        cancel()
        // Scan results are location data: without the permission (or with the
        // location services off on API 28+) the system hands back nothing.
        if (!app.granted(android.Manifest.permission.ACCESS_FINE_LOCATION)) {
            return result.error("permission", "ACCESS_FINE_LOCATION is not granted", null)
        }
        val manager = wifi
        if (manager == null || !manager.isWifiEnabled) {
            return result.error("unavailable", "Wi-Fi is off", null)
        }
        pending = result
        val r = object : BroadcastReceiver() {
            override fun onReceive(context: Context?, intent: Intent?) = finish()
        }
        receiver = r
        val filter = IntentFilter(WifiManager.SCAN_RESULTS_AVAILABLE_ACTION)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            app.registerReceiver(r, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            @Suppress("UnspecifiedRegisterReceiverFlag")
            app.registerReceiver(r, filter)
        }
        @Suppress("DEPRECATION")
        val started = try {
            manager.startScan()
        } catch (e: SecurityException) {
            fail("permission", e.message)
            return
        }
        // A refused scan (throttled) has no broadcast coming: use the cache.
        if (!started) finish() else main.postDelayed(timeout, TIMEOUT_MS)
    }

    /** Answers a pending scan with an error (engine teardown, a new scan). */
    fun cancel() {
        val result = pending ?: return
        stop()
        result.error("unavailable", "Scan cancelled", null)
    }

    private fun stop() {
        main.removeCallbacks(timeout)
        receiver?.let { r -> safe { app.unregisterReceiver(r) } }
        receiver = null
        pending = null
    }

    private fun fail(code: String, message: String?) {
        val result = pending ?: return
        stop()
        result.error(code, message, null)
    }

    @SuppressLint("MissingPermission")
    private fun finish() {
        val result = pending ?: return
        stop()
        try {
            result.success(read())
        } catch (e: SecurityException) {
            result.error("permission", e.message, null)
        }
    }

    @Suppress("DEPRECATION")
    private fun read(): List<Map<String, Any?>> {
        val manager = wifi ?: return emptyList()
        val connected = safe { manager.connectionInfo?.bssid }
        return manager.scanResults
            .sortedByDescending { it.level }
            .map { r ->
                mapOf(
                    "ssid" to ssidOf(r),
                    "rssi" to r.level,
                    "frequencyMhz" to r.frequency,
                    "secured" to securedOf(r),
                    "connected" to (connected != null && connected == r.BSSID),
                )
            }
    }

    @Suppress("DEPRECATION")
    private fun ssidOf(r: ScanResult): String? = r.SSID?.takeIf { it.isNotEmpty() }

    private fun securedOf(r: ScanResult): Boolean? {
        @Suppress("DEPRECATION")
        val caps = r.capabilities ?: return null
        return SECURE.any { caps.contains(it) }
    }

    private companion object {
        const val TIMEOUT_MS = 8000L
        val SECURE = listOf("WPA", "WEP", "SAE", "EAP", "OWE")
    }
}
