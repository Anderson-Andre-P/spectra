package app.spectra.device

import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.Drawable
import android.os.Build
import java.io.ByteArrayOutputStream
import java.io.File

class AppsCollector(private val context: Context) {
    private val pm = context.packageManager

    fun read(): Map<String, Any?> {
        val intent = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
        val resolved = safe {
            if (Build.VERSION.SDK_INT >= 33) {
                pm.queryIntentActivities(intent, android.content.pm.PackageManager.ResolveInfoFlags.of(0))
            } else {
                @Suppress("DEPRECATION") pm.queryIntentActivities(intent, 0)
            }
        } ?: emptyList()
        val apps = resolved
            .mapNotNull { it.activityInfo?.packageName }
            .distinct()
            .mapNotNull { pkg -> safe { describe(pkg) } }
            .sortedBy { (it["name"] as? String)?.lowercase() ?: "" }
        return mapOf("apps" to apps)
    }

    private fun describe(pkg: String): Map<String, Any?> {
        @Suppress("DEPRECATION")
        val info = pm.getPackageInfo(pkg, 0)
        val app = info.applicationInfo
        return mapOf(
            "name" to (safe { app?.loadLabel(pm)?.toString() } ?: pkg),
            "packageName" to pkg,
            "versionName" to info.versionName,
            "targetSdk" to app?.targetSdkVersion,
            "sizeBytes" to safe { app?.sourceDir?.let { File(it).length() } },
            "iconPng" to safe { app?.loadIcon(pm)?.let { png(it) } },
        )
    }

    private fun png(d: Drawable, size: Int = 96): ByteArray {
        val bmp = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
        d.setBounds(0, 0, size, size)
        d.draw(Canvas(bmp))
        return ByteArrayOutputStream().also {
            bmp.compress(Bitmap.CompressFormat.PNG, 100, it)
            bmp.recycle()
        }.toByteArray()
    }
}
