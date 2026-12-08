package app.spectra.device

import android.content.Context
import android.os.Build
import android.os.SystemClock
import android.provider.Settings
import android.webkit.WebView
import java.io.File
import java.util.Locale
import java.util.TimeZone

class DeviceInfoCollector(private val context: Context) {
    @Suppress("HardwareIds")
    fun read(): Map<String, Any?> = mapOf(
        "model" to Build.MODEL,
        "manufacturer" to Build.MANUFACTURER,
        "brand" to Build.BRAND,
        "codename" to Build.DEVICE,
        "board" to Build.BOARD,
        "hardware" to Build.HARDWARE,
        "buildType" to Build.TYPE,
        "abis" to Build.SUPPORTED_ABIS.toList(),
        "androidId" to safe { Settings.Secure.getString(context.contentResolver, Settings.Secure.ANDROID_ID) },
        "language" to safe { Locale.getDefault().toLanguageTag() },
        "timeZone" to safe { TimeZone.getDefault().id },
        "product" to Build.PRODUCT,
    )
}

class SystemCollector(private val context: Context) {
    fun read(): Map<String, Any?> = mapOf(
        "androidVersion" to Build.VERSION.RELEASE,
        "apiLevel" to Build.VERSION.SDK_INT,
        "securityPatch" to safe { Build.VERSION.SECURITY_PATCH.takeIf { it.isNotBlank() } },
        "kernel" to safe { System.getProperty("os.version") },
        "buildId" to Build.ID,
        "bootloader" to bootloader(),
        "isRooted" to isRooted(),
        "selinux" to selinux(),
        "playServicesVersion" to safe {
            @Suppress("DEPRECATION")
            context.packageManager.getPackageInfo("com.google.android.gms", 0).versionName
        },
        "webViewVersion" to safe {
            if (Build.VERSION.SDK_INT >= 26) WebView.getCurrentWebViewPackage()?.versionName else null
        },
        "uptimeMs" to SystemClock.elapsedRealtime(),
    )

    private fun bootloader(): String? {
        when (systemProperty("ro.boot.verifiedbootstate")) {
            "green", "yellow", "red" -> return "locked"
            "orange" -> return "unlocked"
        }
        return when (systemProperty("ro.boot.flash.locked")) {
            "1" -> "locked"
            "0" -> "unlocked"
            else -> null
        }
    }

    private fun isRooted(): Boolean? = safe {
        val paths = listOf(
            "/system/bin/su", "/system/xbin/su", "/sbin/su", "/system/sbin/su",
            "/vendor/bin/su", "/su/bin/su", "/data/local/xbin/su", "/data/local/bin/su",
            "/system/app/Superuser.apk",
        )
        paths.any { File(it).exists() } || (Build.TAGS?.contains("test-keys") == true)
    }

    private fun selinux(): String? = when (readText("/sys/fs/selinux/enforce")) {
        "1" -> "enforcing"
        "0" -> "permissive"
        else -> null
    }
}
