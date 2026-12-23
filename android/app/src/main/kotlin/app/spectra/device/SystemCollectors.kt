package app.spectra.device

import android.app.ActivityManager
import android.app.admin.DevicePolicyManager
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
        "fingerprint" to Build.FINGERPRINT,
        "socModel" to safe {
            if (Build.VERSION.SDK_INT >= 31) Build.SOC_MODEL.takeIf { it.isNotBlank() && it != Build.UNKNOWN } else null
        },
        "ramBytes" to safe {
            val am = context.getSystemService(Context.ACTIVITY_SERVICE) as? ActivityManager
            ActivityManager.MemoryInfo().also { am?.getMemoryInfo(it) }.totalMem.takeIf { it > 0 }
        },
        "screenWidthPx" to safe { context.resources.displayMetrics.widthPixels },
        "screenHeightPx" to safe { context.resources.displayMetrics.heightPixels },
        "densityDpi" to safe { context.resources.displayMetrics.densityDpi },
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
        "verifiedBoot" to verifiedBoot(),
        "encryption" to encryption(),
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

    private fun verifiedBoot(): String? = when (systemProperty("ro.boot.verifiedbootstate")) {
        "green", "yellow", "orange", "red" -> systemProperty("ro.boot.verifiedbootstate")
        else -> null
    }

    /** `file`, `block`, `none` or null: `ro.crypto.type`, else the policy manager's status. */
    private fun encryption(): String? {
        when (systemProperty("ro.crypto.type")) {
            "file" -> return "file"
            "block" -> return "block"
        }
        return safe {
            val dpm = context.getSystemService(Context.DEVICE_POLICY_SERVICE) as? DevicePolicyManager
            when (dpm?.storageEncryptionStatus) {
                DevicePolicyManager.ENCRYPTION_STATUS_ACTIVE_PER_USER -> "file"
                DevicePolicyManager.ENCRYPTION_STATUS_ACTIVE,
                DevicePolicyManager.ENCRYPTION_STATUS_ACTIVE_DEFAULT_KEY -> "block"
                DevicePolicyManager.ENCRYPTION_STATUS_INACTIVE -> "none"
                else -> null
            }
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

    /**
     * The kernel file is hidden from apps on Android 10+, so the answer comes from
     * `android.os.SELinux.isSELinuxEnforced`, reached by reflection because the
     * class is not in the public SDK; a blocked call leaves it null.
     */
    private fun selinux(): String? {
        when (readText("/sys/fs/selinux/enforce")) {
            "1" -> return "enforcing"
            "0" -> return "permissive"
        }
        val enforced = safe {
            Class.forName("android.os.SELinux").getMethod("isSELinuxEnforced").invoke(null) as? Boolean
        }
        return when (enforced) {
            true -> "enforcing"
            false -> "permissive"
            null -> null
        }
    }
}
