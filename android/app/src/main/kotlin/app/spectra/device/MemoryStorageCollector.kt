package app.spectra.device

import android.app.ActivityManager
import android.content.Context
import android.os.Environment
import android.os.StatFs
import android.os.storage.StorageManager
import java.io.File

class MemoryCollector(private val context: Context) {
    fun read(): Map<String, Any?> {
        val am = context.getSystemService(Context.ACTIVITY_SERVICE) as? ActivityManager
        val info = safe { ActivityManager.MemoryInfo().also { am?.getMemoryInfo(it) } }
        val meminfo = meminfo()
        fun kb(key: String): Long? = meminfo[key]?.let { it * 1024 }
        return mapOf(
            "totalBytes" to (info?.totalMem?.takeIf { it > 0 } ?: kb("MemTotal")),
            "availableBytes" to (info?.availMem ?: kb("MemAvailable")),
            "cachedBytes" to kb("Cached"),
            "swapTotalBytes" to kb("SwapTotal"),
            "swapFreeBytes" to kb("SwapFree"),
            "perAppLimitMb" to safe { am?.memoryClass },
            "largeHeapMb" to safe { am?.largeMemoryClass },
            "type" to null,
            "speedMhz" to null,
        )
    }

    private fun meminfo(): Map<String, Long> = safe {
        File("/proc/meminfo").readLines().mapNotNull { line ->
            val kv = line.split(":", limit = 2)
            val v = kv.getOrNull(1)?.trim()?.split(" ")?.firstOrNull()?.toLongOrNull()
            if (v == null) null else kv[0].trim() to v
        }.toMap()
    } ?: emptyMap()
}

class StorageCollector(private val context: Context) {
    fun read(): Map<String, Any?> {
        val stat = safe { StatFs(Environment.getDataDirectory().path) }
        val sd = safe { StatFs(removableVolumePath() ?: return@safe null) }
        return mapOf(
            "totalBytes" to safe { stat?.totalBytes },
            "freeBytes" to safe { stat?.availableBytes },
            "fileSystem" to fileSystem(),
            "encryption" to encryption(),
            "hasSdCard" to hasSdCard(),
            "sdTotalBytes" to safe { sd?.totalBytes },
            "sdFreeBytes" to safe { sd?.availableBytes },
            "type" to type(),
        )
    }

    private fun fileSystem(): String? = safe {
        File("/proc/mounts").readLines()
            .map { it.split(" ") }
            .firstOrNull { it.size > 2 && it[1] == "/data" }
            ?.get(2)
    }

    private fun encryption(): String? = safe {
        val sm = context.getSystemService(Context.STORAGE_SERVICE) as? StorageManager
        when (systemProperty("ro.crypto.type")) {
            "file" -> "FBE"
            "block" -> "FDE"
            else -> if (android.os.Build.VERSION.SDK_INT >= 24 && sm?.isEncrypted(Environment.getDataDirectory()) == true) "FBE" else null
        }
    }

    /**
     * Path of the mounted removable volume, or null. API 30+ asks the
     * StorageManager; before that the app-specific dir on the SD card sits on
     * the same volume, so StatFs on it reports the card.
     */
    private fun removableVolumePath(): String? = safe {
        if (android.os.Build.VERSION.SDK_INT >= 30) {
            val sm = context.getSystemService(Context.STORAGE_SERVICE) as? StorageManager
            sm?.storageVolumes
                ?.firstOrNull { it.isRemovable && it.state == Environment.MEDIA_MOUNTED }
                ?.directory?.path
        } else {
            context.getExternalFilesDirs(null)
                .firstOrNull { it != null && Environment.isExternalStorageRemovable(it) }
                ?.path
        }
    }

    private fun hasSdCard(): Boolean? = safe { removableVolumePath() != null }

    private fun type(): String? = safe {
        val ufs = File("/sys/class/ufs").exists() || File("/sys/devices/platform/soc").walkTopDown()
            .maxDepth(2).any { it.name.contains("ufshc") }
        if (ufs) return@safe "UFS"
        if (File("/sys/block/mmcblk0").exists() && File("/sys/class/mmc_host").exists()) "eMMC" else null
    }
}
