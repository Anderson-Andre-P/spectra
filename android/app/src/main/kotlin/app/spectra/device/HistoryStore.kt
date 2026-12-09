package app.spectra.device

import android.content.Context
import java.io.File

/**
 * The readings history on disk: an app-private text file, one point per
 * line (`at,cpu,gpu,ram,battery,cpuTemp,batteryTemp`, an empty field is
 * `null`). Each point is appended; the file is rewritten without old points
 * only every [TRIM_EVERY] appends (and after the clock went back), and
 * [since] ignores points older than [KEEP_MS] in between.
 */
class HistoryStore(context: Context) {
    private val file = File(context.applicationContext.filesDir, FILE_NAME)

    /** Adds [point]; trims the file every [TRIM_EVERY] appends or after a clock jump back. */
    fun append(point: HistoryPoint) {
        synchronized(lock) {
            safe {
                // The first append in a process trims (appends == 0), which also sets lastAt.
                val clockWentBack = lastAt > point.at + FUTURE_SLACK_MS
                if (appends % TRIM_EVERY == 0 || clockWentBack) {
                    rewrite(point)
                } else {
                    file.appendText(point.toLine() + "\n")
                    lastAt = maxOf(lastAt, point.at)
                }
                appends++
            }
        }
    }

    /**
     * Rewrites the file with the points in
     * `[point.at - KEEP_MS, point.at + FUTURE_SLACK_MS]` plus [point]: drops
     * old points and points from before a clock jump back.
     */
    private fun rewrite(point: HistoryPoint) {
        val cutoff = point.at - KEEP_MS
        val ceiling = point.at + FUTURE_SLACK_MS
        val kept = lines().filter { line ->
            val at = line.substringBefore(',').toLongOrNull()
            at != null && at in cutoff..ceiling
        }
        val tmp = File(file.path + ".tmp")
        tmp.writeText((kept + point.toLine()).joinToString("\n", postfix = "\n"))
        if (!tmp.renameTo(file)) {
            file.writeText(tmp.readText())
            tmp.delete()
        }
        lastAt = kept.maxOfOrNull { it.substringBefore(',').toLong() }
            ?.let { maxOf(it, point.at) } ?: point.at
    }

    /** The points taken at or after [sinceMillis] (and within [KEEP_MS]), oldest first, as channel maps. */
    fun since(sinceMillis: Long): List<Map<String, Any?>> = synchronized(lock) {
        safe {
            val from = maxOf(sinceMillis, System.currentTimeMillis() - KEEP_MS)
            lines().mapNotNull { HistoryPoint.parse(it) }
                .filter { it.at >= from }
                .sortedBy { it.at }
                .map { it.toMap() }
        } ?: emptyList()
    }

    private fun lines(): List<String> =
        if (file.exists()) file.readLines().filter { it.isNotBlank() } else emptyList()

    companion object {
        /** 60 minutes of charts plus a 10-minute margin. */
        const val KEEP_MS = 70L * 60 * 1000
        private const val FILE_NAME = "history.csv"

        /** Rewrite (trim) the file once every 30 appends: every 5 min at 10 s. */
        const val TRIM_EVERY = 30

        /** A stored point this far after a new one means the clock went back. */
        const val FUTURE_SLACK_MS = 60_000L

        // Process-wide, guarded by [lock], like the file itself.
        private var appends = 0
        private var lastAt = Long.MIN_VALUE

        /** Shared by every instance: the service and the channel run on different threads. */
        private val lock = Any()
    }
}

/** One sample of the overview readings; `null` is a reading the phone does not give. */
data class HistoryPoint(
    val at: Long,
    val cpu: Double?,
    val gpu: Double?,
    val ram: Double?,
    val battery: Double?,
    val cpuTemp: Double?,
    val batteryTemp: Double?,
) {
    fun toMap(): Map<String, Any?> = mapOf(
        "at" to at,
        "cpu" to cpu,
        "gpu" to gpu,
        "ram" to ram,
        "battery" to battery,
        "cpuTemp" to cpuTemp,
        "batteryTemp" to batteryTemp,
    )

    fun toLine(): String = listOf(at.toString(), field(cpu), field(gpu), field(ram), field(battery),
        field(cpuTemp), field(batteryTemp)).joinToString(",")

    private fun field(v: Double?): String = v?.takeIf { it.isFinite() }?.toString() ?: ""

    companion object {
        fun parse(line: String): HistoryPoint? {
            val f = line.split(',')
            if (f.size != 7) return null
            val at = f[0].toLongOrNull() ?: return null
            fun d(i: Int) = f[i].toDoubleOrNull()?.takeIf { it.isFinite() }
            return HistoryPoint(at, d(1), d(2), d(3), d(4), d(5), d(6))
        }
    }
}
