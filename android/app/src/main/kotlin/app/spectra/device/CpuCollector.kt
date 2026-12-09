package app.spectra.device

import android.os.Build
import java.io.File

class CpuCollector {
    private var lastTotal = 0L
    private var lastIdle = 0L

    fun read(): Map<String, Any?> {
        val parts = cpuParts()
        val count = safe { Runtime.getRuntime().availableProcessors() }
        val cores = safe {
            val dirs = File("/sys/devices/system/cpu").listFiles { f ->
                f.name.matches(Regex("cpu\\d+"))
            }?.sortedBy { it.name.removePrefix("cpu").toInt() }.orEmpty()
            val n = maxOf(dirs.size, count ?: 0)
            (0 until n).map { i -> core(i, parts) }
        } ?: emptyList()
        return mapOf(
            "chipset" to chipset(),
            "abis" to Build.SUPPORTED_ABIS.toList(),
            "is64Bit" to (Build.SUPPORTED_64_BIT_ABIS.isNotEmpty()),
            "governor" to cores.firstNotNullOfOrNull { it["governor"] as? String },
            "cores" to cores,
            "coreCount" to count,
            "usagePercent" to usage(),
        )
    }

    private fun chipset(): String? = safe {
        if (Build.VERSION.SDK_INT >= 31) {
            val model = Build.SOC_MODEL
            val maker = Build.SOC_MANUFACTURER
            if (model.isNotBlank() && model != Build.UNKNOWN) {
                return@safe if (maker.isNotBlank() && maker != Build.UNKNOWN) "$maker $model" else model
            }
        }
        Build.HARDWARE.takeIf { it.isNotBlank() }
    }

    private fun core(i: Int, parts: Map<Int, String>): Map<String, Any?> {
        val base = "/sys/devices/system/cpu/cpu$i"
        val online = if (i == 0) true else readText("$base/online")?.let { it == "1" }
            ?: File("$base/cpufreq").exists()
        return mapOf(
            "index" to i,
            "online" to online,
            "minKhz" to readLong("$base/cpufreq/cpuinfo_min_freq"),
            "maxKhz" to readLong("$base/cpufreq/cpuinfo_max_freq"),
            "curKhz" to readLong("$base/cpufreq/scaling_cur_freq"),
            "governor" to readText("$base/cpufreq/scaling_governor"),
            "part" to parts[i],
        )
    }

    /** Maps processor index to the "CPU part" hex from /proc/cpuinfo. */
    private fun cpuParts(): Map<Int, String> = safe {
        val result = HashMap<Int, String>()
        var index = -1
        File("/proc/cpuinfo").forEachLine { line ->
            val kv = line.split(":", limit = 2)
            if (kv.size < 2) return@forEachLine
            val key = kv[0].trim()
            val value = kv[1].trim()
            when (key) {
                "processor" -> index = value.toIntOrNull() ?: -1
                "CPU part" -> if (index >= 0) result[index] = value
            }
        }
        result
    } ?: emptyMap()

    /** CPU use in percent since the previous call; null on the first call. */
    @Synchronized
    fun usage(): Double? = safe {
        val line = File("/proc/stat").useLines { it.firstOrNull() } ?: return@safe null
        val f = line.trim().split(Regex("\\s+")).drop(1).mapNotNull { it.toLongOrNull() }
        if (f.size < 4) return@safe null
        val idle = f[3] + f.getOrElse(4) { 0L }
        val total = f.take(8).sum()
        val dTotal = total - lastTotal
        val dIdle = idle - lastIdle
        val first = lastTotal == 0L
        lastTotal = total
        lastIdle = idle
        if (first || dTotal <= 0) null else (100.0 * (dTotal - dIdle) / dTotal).coerceIn(0.0, 100.0)
    }
}
