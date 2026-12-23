package app.spectra.device

import android.content.Context
import android.hardware.display.DisplayManager
import android.os.Build
import android.provider.Settings
import android.util.DisplayMetrics
import android.view.Display

@Suppress("DEPRECATION")
class DisplayCollector(private val context: Context) {
    fun read(): Map<String, Any?> {
        val dm = context.getSystemService(Context.DISPLAY_SERVICE) as? DisplayManager
        val d = safe { dm?.getDisplay(Display.DEFAULT_DISPLAY) }
        val m = safe { DisplayMetrics().also { d?.getRealMetrics(it) } }
        val resolver = context.contentResolver
        val brightness = safe { Settings.System.getInt(resolver, Settings.System.SCREEN_BRIGHTNESS) }
        return mapOf(
            "widthPx" to m?.widthPixels,
            "heightPx" to m?.heightPixels,
            "densityDpi" to m?.densityDpi,
            "xdpi" to m?.xdpi?.toDouble(),
            "ydpi" to m?.ydpi?.toDouble(),
            "refreshRateHz" to d?.refreshRate?.toDouble(),
            "supportedRefreshRatesHz" to safe {
                d?.supportedModes?.map { it.refreshRate.toDouble() }?.distinct()?.sorted()
            },
            "hdrTypes" to hdrTypes(d),
            "isWideColorGamut" to safe { if (Build.VERSION.SDK_INT >= 26) d?.isWideColorGamut else null },
            "brightnessPercent" to brightness?.let { (it * 100.0 / 255).coerceIn(0.0, 100.0) },
            "adaptiveBrightness" to safe {
                Settings.System.getInt(resolver, Settings.System.SCREEN_BRIGHTNESS_MODE) ==
                    Settings.System.SCREEN_BRIGHTNESS_MODE_AUTOMATIC
            },
            "peakLuminanceNits" to peakLuminance(d),
            "screenTimeoutMs" to safe { Settings.System.getInt(resolver, Settings.System.SCREEN_OFF_TIMEOUT) },
        )
    }

    private fun hdrTypes(d: Display?): List<String>? = safe {
        if (Build.VERSION.SDK_INT < 24 || d == null) return@safe null
        d.hdrCapabilities?.supportedHdrTypes?.toList()?.mapNotNull {
            when (it) {
                Display.HdrCapabilities.HDR_TYPE_DOLBY_VISION -> "dolby_vision"
                Display.HdrCapabilities.HDR_TYPE_HDR10 -> "hdr10"
                Display.HdrCapabilities.HDR_TYPE_HLG -> "hlg"
                Display.HdrCapabilities.HDR_TYPE_HDR10_PLUS -> "hdr10_plus"
                else -> null
            }
        }
    }

    /** `desiredMaxLuminance` of the HDR capabilities: the panel's peak in nits, null when not stated. */
    private fun peakLuminance(d: Display?): Double? = safe {
        if (Build.VERSION.SDK_INT < 24 || d == null) return@safe null
        d.hdrCapabilities?.desiredMaxLuminance?.takeIf { it > 0f && it.isFinite() }?.toDouble()
    }
}
