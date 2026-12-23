package app.spectra

import android.annotation.SuppressLint
import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothClass
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothManager
import android.bluetooth.le.ScanCallback
import android.bluetooth.le.ScanResult
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Build
import android.os.Handler
import android.os.Looper
import app.spectra.device.granted
import app.spectra.device.safe
import io.flutter.plugin.common.EventChannel

/**
 * The `app.spectra/bluetooth` stream: while listened it runs a Bluetooth LE
 * scan and a classic discovery together and sends the devices seen as a
 * list of `{name, address, rssi, kind}`, strongest first, on each change
 * (at most every [EMIT_MS]). The scan ends after [SCAN_MS]: the list is sent
 * once more and the stream closes. See `docs/native-contract.md`. Main
 * thread only.
 *
 * Android 12+ needs `BLUETOOTH_SCAN` (declared `neverForLocation`); before
 * it the scan needs `ACCESS_FINE_LOCATION` and `BLUETOOTH_ADMIN`. Every call
 * is guarded by `checkSelfPermission`; without it the stream errors with
 * `permission`. The address leaves this class masked (only its last three
 * bytes), the device name comes from the advertisement or the discovery
 * broadcast, so `BLUETOOTH_CONNECT` is not needed.
 */
class BluetoothScanner(context: Context) : EventChannel.StreamHandler {
    private val app = context.applicationContext
    private val adapter: BluetoothAdapter? =
        (app.getSystemService(Context.BLUETOOTH_SERVICE) as? BluetoothManager)?.adapter
    private val main = Handler(Looper.getMainLooper())

    private class Found(val address: String) {
        var name: String? = null
        var rssi: Int? = null
        var kind: String = "other"
    }

    private var sink: EventChannel.EventSink? = null
    private val found = LinkedHashMap<String, Found>()
    private var receiver: BroadcastReceiver? = null
    private var leCallback: ScanCallback? = null
    private var emitPending = false

    private val emitRunnable = Runnable {
        emitPending = false
        emit()
    }
    private val finishRunnable = Runnable { finish() }

    /** The permission the scan needs on this Android version. */
    private fun permitted(): Boolean =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            app.granted(android.Manifest.permission.BLUETOOTH_SCAN)
        } else {
            app.granted(android.Manifest.permission.ACCESS_FINE_LOCATION)
        }

    @SuppressLint("MissingPermission")
    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        release()
        if (events == null) return
        val bt = adapter
        if (bt == null) {
            events.error("unavailable", "No Bluetooth adapter", null)
            events.endOfStream()
            return
        }
        if (!permitted()) {
            events.error("permission", "The Bluetooth scan permission is not granted", null)
            events.endOfStream()
            return
        }
        if (!safe { bt.isEnabled }.orFalse()) {
            events.error("unavailable", "Bluetooth is off", null)
            events.endOfStream()
            return
        }
        sink = events
        try {
            register()
            startLe(bt)
            // A discovery refused (one already runs) still leaves the LE scan.
            safe { bt.startDiscovery() }
            main.postDelayed(finishRunnable, SCAN_MS)
        } catch (e: SecurityException) {
            release()
            events.error("permission", e.message, null)
            events.endOfStream()
        }
    }

    override fun onCancel(arguments: Any?) {
        release()
    }

    /** Stops both scans and forgets the devices; never throws. */
    @SuppressLint("MissingPermission")
    fun release() {
        main.removeCallbacks(emitRunnable)
        main.removeCallbacks(finishRunnable)
        emitPending = false
        sink = null
        found.clear()
        receiver?.let { r -> safe { app.unregisterReceiver(r) } }
        receiver = null
        val bt = adapter
        if (bt != null && permitted()) {
            leCallback?.let { cb -> safe { bt.bluetoothLeScanner?.stopScan(cb) } }
            safe { if (bt.isDiscovering) bt.cancelDiscovery() }
        }
        leCallback = null
    }

    private fun finish() {
        val s = sink ?: return
        emit()
        release()
        s.endOfStream()
    }

    @SuppressLint("MissingPermission")
    private fun startLe(bt: BluetoothAdapter) {
        val scanner = bt.bluetoothLeScanner ?: return
        val cb = object : ScanCallback() {
            override fun onScanResult(callbackType: Int, result: ScanResult) {
                val device = result.device ?: return
                note(device.address, result.scanRecord?.deviceName, result.rssi, "lowEnergy")
            }

            override fun onBatchScanResults(results: MutableList<ScanResult>) {
                results.forEach { onScanResult(ScanSettingsCallbackType, it) }
            }
        }
        leCallback = cb
        scanner.startScan(cb)
    }

    private fun register() {
        val r = object : BroadcastReceiver() {
            override fun onReceive(context: Context?, intent: Intent?) {
                if (intent?.action != BluetoothDevice.ACTION_FOUND) return
                val device = deviceOf(intent) ?: return
                val rssi = intent.getShortExtra(BluetoothDevice.EXTRA_RSSI, Short.MIN_VALUE)
                val cls = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    intent.getParcelableExtra(BluetoothDevice.EXTRA_CLASS, BluetoothClass::class.java)
                } else {
                    @Suppress("DEPRECATION")
                    intent.getParcelableExtra(BluetoothDevice.EXTRA_CLASS)
                }
                note(
                    device.address,
                    intent.getStringExtra(BluetoothDevice.EXTRA_NAME),
                    if (rssi == Short.MIN_VALUE) null else rssi.toInt(),
                    kindOf(cls),
                )
            }
        }
        receiver = r
        val filter = IntentFilter(BluetoothDevice.ACTION_FOUND)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            app.registerReceiver(r, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            @Suppress("UnspecifiedRegisterReceiverFlag")
            app.registerReceiver(r, filter)
        }
    }

    private fun deviceOf(intent: Intent): BluetoothDevice? =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE, BluetoothDevice::class.java)
        } else {
            @Suppress("DEPRECATION")
            intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE)
        }

    /** Merges one sighting into [found]; a class of device beats "lowEnergy". */
    private fun note(address: String?, name: String?, rssi: Int?, kind: String) {
        if (address == null || sink == null) return
        val entry = found.getOrPut(address) { Found(address) }
        if (!name.isNullOrEmpty()) entry.name = name
        if (rssi != null) entry.rssi = rssi
        if (entry.kind == "other" || entry.kind == "lowEnergy" && kind != "other") entry.kind = kind
        if (!emitPending) {
            emitPending = true
            main.postDelayed(emitRunnable, EMIT_MS)
        }
    }

    private fun emit() {
        val s = sink ?: return
        val list = found.values
            .sortedByDescending { it.rssi ?: Int.MIN_VALUE }
            .map { f ->
                mapOf(
                    "name" to f.name,
                    "address" to mask(f.address),
                    "rssi" to f.rssi,
                    "kind" to f.kind,
                )
            }
        s.success(list)
    }

    private fun kindOf(cls: BluetoothClass?): String = when (cls?.majorDeviceClass) {
        BluetoothClass.Device.Major.AUDIO_VIDEO -> when (cls.deviceClass) {
            BluetoothClass.Device.AUDIO_VIDEO_LOUDSPEAKER,
            BluetoothClass.Device.AUDIO_VIDEO_PORTABLE_AUDIO,
            BluetoothClass.Device.AUDIO_VIDEO_HIFI_AUDIO,
            BluetoothClass.Device.AUDIO_VIDEO_CAR_AUDIO -> "speaker"
            else -> "audio"
        }
        BluetoothClass.Device.Major.WEARABLE -> "wearable"
        BluetoothClass.Device.Major.PHONE -> "phone"
        BluetoothClass.Device.Major.COMPUTER -> "computer"
        BluetoothClass.Device.Major.PERIPHERAL -> "peripheral"
        BluetoothClass.Device.Major.HEALTH -> "health"
        else -> "other"
    }

    /** `AA:BB:CC:DD:EE:FF` as `••:••:••:DD:EE:FF`: only the last three bytes leave. */
    private fun mask(address: String): String {
        val parts = address.split(":")
        return if (parts.size == 6) "••:••:••:" + parts.drop(3).joinToString(":") else "••:••:••:••:••:••"
    }

    private fun Boolean?.orFalse() = this ?: false

    private companion object {
        const val SCAN_MS = 12_000L
        const val EMIT_MS = 400L

        /** `ScanSettings.CALLBACK_TYPE_ALL_MATCHES`, for the batch results. */
        const val ScanSettingsCallbackType = 1
    }
}
