package app.spectra

import android.content.Context
import android.content.Intent
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import app.spectra.device.AppInfoCollector
import app.spectra.device.AppsCollector
import app.spectra.device.BatteryCollector
import app.spectra.device.CameraCollector
import app.spectra.device.CpuCollector
import app.spectra.device.DeviceInfoCollector
import app.spectra.device.DisplayCollector
import app.spectra.device.GpuCollector
import app.spectra.device.HistoryService
import app.spectra.device.HistoryStore
import app.spectra.device.MemoryCollector
import app.spectra.device.NetworkCollector
import app.spectra.device.SensorsCollector
import app.spectra.device.StorageCollector
import app.spectra.device.SystemCollector
import app.spectra.device.TestsCollector
import app.spectra.device.ThermalCollector
import app.spectra.device.WirelessCollector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import app.spectra.device.safe
import java.util.concurrent.Executors

/** Registers the `app.spectra/device` method channel and `app.spectra/sensors` stream. */
class DeviceChannel(context: Context) : MethodChannel.MethodCallHandler {
    private val app = context.applicationContext
    private val main = Handler(Looper.getMainLooper())
    private val worker = Executors.newSingleThreadExecutor()
    private val heavyWorker = Executors.newSingleThreadExecutor()

    private val readers: Map<String, () -> Map<String, Any?>> = run {
        val cpu = CpuCollector()
        mapOf(
            "cpu" to { cpu.read() },
            "gpu" to { GpuCollector(app).read() },
            "memory" to { MemoryCollector(app).read() },
            "storage" to { StorageCollector(app).read() },
            "battery" to { BatteryCollector(app).read() },
            "display" to { DisplayCollector(app).read() },
            "camera" to { CameraCollector(app).read() },
            "thermal" to { ThermalCollector(app).read() },
            "sensors" to { SensorsCollector(app).read() },
            "device" to { DeviceInfoCollector(app).read() },
            "system" to { SystemCollector(app).read() },
            "network" to { NetworkCollector(app).read() },
            "wireless" to { WirelessCollector(app).read() },
            "apps" to { AppsCollector(app).read() },
            "tests" to { TestsCollector(app).read() },
            "app" to { AppInfoCollector(app).read() },
        )
    }
    private val heavy = setOf("gpu", "camera", "apps")

    fun register(engine: FlutterEngine) {
        val messenger = engine.dartExecutor.binaryMessenger
        MethodChannel(messenger, "app.spectra/device").setMethodCallHandler(this)
        EventChannel(messenger, "app.spectra/sensors").setStreamHandler(SensorStream(app))
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "openLocationSettings" -> return openLocationSettings(result)
            "history" -> return history(call, result)
            "startHistory" -> return onWorker(result) { safe { HistoryService.start(app) } ?: false }
            "stopHistory" -> return onWorker(result) { safe { HistoryService.stop(app) } ?: false }
            "historyEnabled" -> return onWorker(result) { safe { HistoryService.isEnabled(app) } ?: true }
            "setHistoryEnabled" -> return setHistoryEnabled(call, result)
        }
        if (call.method != "read") {
            result.notImplemented()
            return
        }
        val section = call.argument<String>("section")
        val reader = section?.let { readers[it] }
        if (reader == null) {
            result.error("unknown_section", "Unknown section: $section", null)
            return
        }
        val executor = if (section in heavy) heavyWorker else worker
        executor.execute {
            val data: Map<String, Any?> = try {
                reader()
            } catch (_: Throwable) {
                emptyMap()
            }
            main.post { result.success(data) }
        }
    }

    /** Stored history points with `at >= since` (epoch ms), oldest first. */
    private fun history(call: MethodCall, result: MethodChannel.Result) {
        val since = safe { (call.argument<Any>("since") as? Number)?.toLong() } ?: 0L
        worker.execute {
            val points = safe { HistoryStore(app).since(since) } ?: emptyList()
            main.post { result.success(points) }
        }
    }

    /** Stores the flag; turning it off also stops the service. */
    private fun setHistoryEnabled(call: MethodCall, result: MethodChannel.Result) {
        val on = safe { call.argument<Boolean>("on") }
        if (on == null) {
            result.success(false)
            return
        }
        onWorker(result) {
            safe {
                HistoryService.setEnabled(app, on)
                if (!on) HistoryService.stop(app)
            }
            true
        }
    }

    /**
     * Runs [block] on the single worker (prefs and file I/O stay off the main
     * thread, and history calls keep their order), then answers on main.
     */
    private fun onWorker(result: MethodChannel.Result, block: () -> Any?) {
        worker.execute {
            val value = try {
                block()
            } catch (_: Throwable) {
                null
            }
            main.post { result.success(value) }
        }
    }

    private fun openLocationSettings(result: MethodChannel.Result) {
        try {
            app.startActivity(
                Intent(Settings.ACTION_LOCATION_SOURCE_SETTINGS)
                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            )
            result.success(true)
        } catch (_: Throwable) {
            result.success(false)
        }
    }
}
