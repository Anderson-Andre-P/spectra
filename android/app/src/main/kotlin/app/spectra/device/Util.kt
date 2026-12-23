package app.spectra.device

import android.content.Context
import android.content.pm.PackageManager
import java.io.File

/** Whether the runtime permission [name] is granted (false when it cannot be read). */
fun Context.granted(name: String): Boolean =
    safe { checkSelfPermission(name) == PackageManager.PERMISSION_GRANTED } ?: false

/** Runs [block] and returns null on any failure. */
inline fun <T> safe(block: () -> T?): T? = try {
    block()
} catch (_: Throwable) {
    null
}

/** Reads a small text file, trimmed; null when missing or unreadable. */
fun readText(path: String): String? = safe {
    File(path).readText().trim().takeIf { it.isNotEmpty() }
}

fun readLong(path: String): Long? = readText(path)?.toLongOrNull()

/** Reads an Android system property via reflection. */
fun systemProperty(key: String): String? = safe {
    val cls = Class.forName("android.os.SystemProperties")
    (cls.getMethod("get", String::class.java).invoke(null, key) as? String)
        ?.takeIf { it.isNotEmpty() }
}
