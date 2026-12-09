package app.spectra.device

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.graphics.drawable.Icon
import android.os.Build
import android.os.Handler
import android.os.HandlerThread
import android.os.IBinder
import app.spectra.R

/**
 * Foreground service that samples the overview readings every
 * [INTERVAL_MS] into [HistoryStore], so the dashboard can show the time the
 * app spent closed. It runs only while the "background history" flag is on.
 */
class HistoryService : Service() {
    private var thread: HandlerThread? = null
    private var handler: Handler? = null
    private var running = false

    private lateinit var store: HistoryStore
    private lateinit var cpu: CpuCollector
    private lateinit var gpu: GpuCollector
    private lateinit var memory: MemoryCollector
    private lateinit var battery: BatteryCollector
    private lateinit var thermal: ThermalCollector

    private val sample = object : Runnable {
        override fun run() {
            safe { store.append(read()) }
            handler?.postDelayed(this, INTERVAL_MS)
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        requested = true // also after a sticky restart in a new process
        store = HistoryStore(this)
        cpu = CpuCollector()
        gpu = GpuCollector(this)
        memory = MemoryCollector(this)
        battery = BatteryCollector(this)
        thermal = ThermalCollector(this)
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val action = intent?.action
        if (action == ACTION_STOP || action == ACTION_HALT) {
            // Delivered with startService, never fgRequired. Any earlier
            // startForegroundService was handled first (start commands are
            // delivered in order), so it already called startForeground.
            // "Parar" also turns the switch off; a halt from Dart does not.
            if (action == ACTION_STOP) setEnabled(this, false)
            stopSelf()
            return START_NOT_STICKY
        }
        // Started with startForegroundService (or restarted by the system):
        // startForeground must come first, even when we are about to stop.
        if (!goForeground()) {
            stopSelf()
            return START_NOT_STICKY
        }
        if (!running) {
            running = true
            val t = HandlerThread("spectra-history").also { it.start() }
            thread = t
            handler = Handler(t.looper).also { h ->
                h.post {
                    // The flag is read here, off the main thread.
                    if (!isEnabled(this)) {
                        stopSelf()
                        return@post
                    }
                    // The first CPU read only primes the delta; the first point comes one interval later.
                    safe { cpu.usage() }
                    h.postDelayed(sample, INTERVAL_MS)
                }
            }
        }
        return START_STICKY
    }

    override fun onDestroy() {
        requested = false
        handler?.removeCallbacksAndMessages(null)
        thread?.quitSafely()
        handler = null
        thread = null
        running = false
        super.onDestroy()
    }

    private fun goForeground(): Boolean = try {
        val notification = notification()
        if (Build.VERSION.SDK_INT >= 34) {
            startForeground(NOTIFICATION_ID, notification, ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE)
        } else {
            startForeground(NOTIFICATION_ID, notification)
        }
        true
    } catch (_: Throwable) {
        // e.g. ForegroundServiceStartNotAllowedException (API 31+) on a background restart.
        false
    }

    private fun read(): HistoryPoint {
        val mem = safe { memory.read() }
        val total = (mem?.get("totalBytes") as? Number)?.toDouble()
        val available = (mem?.get("availableBytes") as? Number)?.toDouble()
        val ram = if (total != null && available != null && total > 0) {
            ((total - available) / total * 100).coerceIn(0.0, 100.0)
        } else null
        val bat = safe { battery.read() }
        val therm = safe { thermal.read() }
        return HistoryPoint(
            at = System.currentTimeMillis(),
            cpu = safe { cpu.usage() },
            gpu = safe { gpu.usage() },
            ram = ram,
            battery = (bat?.get("levelPercent") as? Number)?.toDouble(),
            cpuTemp = cpuTemperature(therm?.get("zones")),
            batteryTemp = (bat?.get("temperatureC") as? Number)?.toDouble()
                ?: (therm?.get("batteryTemperatureC") as? Number)?.toDouble(),
        )
    }

    /** Same rule as Dart's `ThermalInfo.cpuTemperatureC`: a cpu/soc/tsens zone, else the hottest zone. */
    private fun cpuTemperature(zones: Any?): Double? {
        val temps = (zones as? List<*>).orEmpty().mapNotNull { z ->
            val m = z as? Map<*, *> ?: return@mapNotNull null
            val c = (m["temperatureC"] as? Number)?.toDouble() ?: return@mapNotNull null
            (m["name"] as? String).orEmpty().lowercase() to c
        }
        val hints = listOf("cpu", "soc", "tsens")
        return temps.filter { (name, _) -> hints.any { name.contains(it) } }.maxOfOrNull { it.second }
            ?: temps.maxOfOrNull { it.second }
    }

    private fun notification(): Notification {
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val builder = if (Build.VERSION.SDK_INT >= 26) {
            manager.createNotificationChannel(
                NotificationChannel(
                    CHANNEL_ID,
                    getString(R.string.history_channel_name),
                    NotificationManager.IMPORTANCE_LOW,
                ).apply { setShowBadge(false) },
            )
            Notification.Builder(this, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this).setPriority(Notification.PRIORITY_LOW)
        }
        val open = packageManager.getLaunchIntentForPackage(packageName)?.let {
            PendingIntent.getActivity(this, 0, it, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
        }
        val stop = PendingIntent.getService(
            this,
            1,
            Intent(this, HistoryService::class.java).setAction(ACTION_STOP),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        val icon = Icon.createWithResource(this, R.drawable.ic_stat_history)
        return builder
            .setSmallIcon(icon)
            .setColor(getColor(R.color.ic_launcher_background))
            .setContentTitle(getString(R.string.history_notification_title))
            .setContentText(getString(R.string.history_notification_text))
            .setContentIntent(open)
            .addAction(Notification.Action.Builder(icon, getString(R.string.history_notification_stop), stop).build())
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setCategory(Notification.CATEGORY_SERVICE)
            .build()
    }

    companion object {
        const val INTERVAL_MS = 10_000L
        private const val NOTIFICATION_ID = 4101
        private const val CHANNEL_ID = "history"
        private const val ACTION_STOP = "app.spectra.history.STOP"
        private const val ACTION_HALT = "app.spectra.history.HALT"
        private const val PREFS = "spectra_history"
        private const val KEY_ENABLED = "enabled"

        /** True from [start] until the service is destroyed: a start may still be pending. */
        @Volatile
        private var requested = false

        /** Reads the flag; call it off the main thread (first read loads the prefs file). */
        fun isEnabled(context: Context): Boolean = safe {
            context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getBoolean(KEY_ENABLED, true)
        } ?: true

        fun setEnabled(context: Context, on: Boolean) {
            safe {
                context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
                    .edit().putBoolean(KEY_ENABLED, on).apply()
            }
        }

        /** Starts the service when the flag is on; false when off or the system refuses. */
        fun start(context: Context): Boolean {
            if (!isEnabled(context)) return false
            return try {
                val intent = Intent(context, HistoryService::class.java)
                requested = true // before the call: a stop right after must halt it
                if (Build.VERSION.SDK_INT >= 26) {
                    context.startForegroundService(intent)
                } else {
                    context.startService(intent)
                }
                true
            } catch (_: Throwable) {
                false
            }
        }

        /**
         * Stops the service. A plain stopService between startForegroundService
         * and onStartCommand would crash the app (the service never called
         * startForeground), so a running or pending service is sent a halt
         * command instead, handled after any pending start.
         */
        fun stop(context: Context): Boolean {
            if (!requested) return false
            return try {
                context.startService(Intent(context, HistoryService::class.java).setAction(ACTION_HALT))
                true
            } catch (_: Throwable) {
                // startService refused (app in background on API 26+): only
                // Dart calls this, from a visible screen, so this is a last resort.
                safe { context.stopService(Intent(context, HistoryService::class.java)) } ?: false
            }
        }
    }
}
