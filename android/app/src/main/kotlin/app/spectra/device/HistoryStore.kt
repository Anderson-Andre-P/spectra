package app.spectra.device

import android.content.Context
import java.io.File

/**
 * The readings history on disk: an app-private text file, one point per
 * line (`at,cpu,gpu,ram,battery,cpuTemp,batteryTemp`, an empty field is
 * `null`), trimmed to the last [KEEP_MS] on every write.
 */
class HistoryStore(context: Context) {
    private val file = File(context.applicationContext.filesDir, FILE_NAME)

    /** Adds [point] and drops the points older than [KEEP_MS]. */
    fun append(point: HistoryPoint) {
        synchronized(lock) {
            safe {
                val cutoff = point.at - KEEP_MS
                val kept = lines().filter { line ->
                    val at = line.substringBefore(',').toLongOrNull()
                    at != null && at >= cutoff
                }
                val tmp = File(file.path + ".tmp")
                tmp.writeText((kept + point.toLine()).joinToString("\n", postfix = "\n"))
                if (!tmp.renameTo(file)) {
                    file.writeText(tmp.readText())
                    tmp.delete()
                }
            }
        }
    }

    /** The points taken at or after [sinceMillis], oldest first, as channel maps. */
    fun since(sinceMillis: Long): List<Map<String, Any?>> = synchronized(lock) {
        safe {
            lines().mapNotNull { HistoryPoint.parse(it) }
                .filter { it.at >= sinceMillis }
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
