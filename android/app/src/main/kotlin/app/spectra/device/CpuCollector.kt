package app.spectra.device

import android.os.Build
import java.io.File

class CpuCollector {
    /** A CPU use reading and where it came from: [SOURCE_STAT] or [SOURCE_FREQUENCY]. */
    data class Usage(val percent: Double, val source: String)

    /** A core's fixed cpufreq limits, read once. */
    private class CoreFreq(val index: Int, val minKhz: Long, val maxKhz: Long)

    private var lastTotal = 0L
    private var lastIdle = 0L

    /** False once /proc/stat proved unreadable (Android 8+ denies it); it never comes back. */
    private var statReadable = true

    /** Cores with plausible cpufreq limits; listed once, as they do not change. */
    private val freqCores: List<CoreFreq> by lazy {
        safe {
            File("/sys/devices/system/cpu").listFiles { f -> f.name.matches(Regex("cpu\\d+")) }
                ?.mapNotNull { dir ->
                    val i = dir.name.removePrefix("cpu").toIntOrNull() ?: return@mapNotNull null
                    val min = readLong("${dir.path}/cpufreq/cpuinfo_min_freq") ?: return@mapNotNull null
                    val max = readLong("${dir.path}/cpufreq/cpuinfo_max_freq") ?: return@mapNotNull null
                    // Emulators report tiny bogus limits (min 1, max 2 kHz): no estimate there.
                    if (max < MIN_PLAUSIBLE_MAX_KHZ || min < 0 || max <= min) return@mapNotNull null
                    CoreFreq(i, min, max)
                }
                ?.sortedBy { it.index }
        }.orEmpty()
    }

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
        val usage = usageReading()
        return mapOf(
            "chipset" to chipset(),
            "abis" to Build.SUPPORTED_ABIS.toList(),
            "is64Bit" to (Build.SUPPORTED_64_BIT_ABIS.isNotEmpty()),
            "governor" to cores.firstNotNullOfOrNull { it["governor"] as? String },
            "cores" to cores,
            "coreCount" to count,
            "usagePercent" to usage?.percent,
            "usageSource" to usage?.source,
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

    /** CPU use in percent (see [usageReading]); null when unavailable. */
    fun usage(): Double? = usageReading()?.percent

    /**
     * CPU use: from /proc/stat deltas since the previous call where the file is
     * readable (null on that first call), else a load estimate from the cores'
     * current frequencies; null when neither is available.
     */
    @Synchronized
    fun usageReading(): Usage? {
        if (statReadable) {
            val line = safe { File("/proc/stat").useLines { it.firstOrNull() } }
            if (line != null) return statUsage(line)?.let { Usage(it, SOURCE_STAT) }
            statReadable = false
        }
        return frequencyLoad()?.let { Usage(it, SOURCE_FREQUENCY) }
    }

    private fun statUsage(line: String): Double? = safe {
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

    /**
     * Mean over online cores of (cur - min) / (max - min) x 100: 0 when every
     * core idles at its lowest step, 100 when all run at their top step. An
     * estimate of load, not a measure of busy time.
     */
    private fun frequencyLoad(): Double? = safe {
        val loads = freqCores.mapNotNull { c ->
            val base = "/sys/devices/system/cpu/cpu${c.index}"
            if (c.index != 0 && readText("$base/online") == "0") return@mapNotNull null
            val cur = readLong("$base/cpufreq/scaling_cur_freq") ?: return@mapNotNull null
            ((cur - c.minKhz).toDouble() / (c.maxKhz - c.minKhz)).coerceIn(0.0, 1.0)
        }
        if (loads.isEmpty()) null else (loads.average() * 100).coerceIn(0.0, 100.0)
    }

    companion object {
        const val SOURCE_STAT = "stat"
        const val SOURCE_FREQUENCY = "frequency"

        /** A cpuinfo_max_freq below 100 MHz is not a real CPU limit. */
        private const val MIN_PLAUSIBLE_MAX_KHZ = 100_000L
    }
}
