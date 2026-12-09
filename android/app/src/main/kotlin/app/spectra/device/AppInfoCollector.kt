package app.spectra.device

import android.content.Context
import android.os.Build

/** This app's own version, as the Sobre screen shows it. */
class AppInfoCollector(private val context: Context) {
    fun read(): Map<String, Any?> {
        @Suppress("DEPRECATION")
        val info = safe { context.packageManager.getPackageInfo(context.packageName, 0) }
        val code: Long? = info?.let {
            if (Build.VERSION.SDK_INT >= 28) {
                it.longVersionCode
            } else {
                @Suppress("DEPRECATION") it.versionCode.toLong()
            }
        }
        return mapOf(
            "versionName" to info?.versionName,
            "versionCode" to code,
        )
    }
}
