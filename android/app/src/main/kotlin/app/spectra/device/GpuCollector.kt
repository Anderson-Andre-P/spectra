package app.spectra.device

import android.content.Context
import android.content.pm.PackageManager
import android.opengl.EGL14
import android.opengl.GLES20
import java.io.File

class GpuCollector(private val context: Context) {
    private class Gl(
        val renderer: String?, val vendor: String?, val version: String?, val extCount: Int?,
    )

    fun read(): Map<String, Any?> {
        val gl = queryGl()
        val vk = safe {
            context.packageManager.systemAvailableFeatures
                .firstOrNull { it.name == PackageManager.FEATURE_VULKAN_HARDWARE_VERSION }
                ?.version
        }
        val freq = frequency()
        return mapOf(
            "renderer" to gl?.renderer,
            "vendor" to gl?.vendor,
            "glEsVersion" to gl?.version,
            "glExtensionCount" to gl?.extCount,
            "vulkanVersionInt" to vk,
            "usagePercent" to usage(),
            "frequencyMhz" to freq?.first,
            "maxFrequencyMhz" to freq?.second,
        )
    }

    /** Creates a 1x1 pbuffer context, reads GL strings, then tears it down. */
    private fun queryGl(): Gl? = safe {
        val display = EGL14.eglGetDisplay(EGL14.EGL_DEFAULT_DISPLAY)
        if (display == EGL14.EGL_NO_DISPLAY) return@safe null
        val ver = IntArray(2)
        if (!EGL14.eglInitialize(display, ver, 0, ver, 1)) return@safe null
        var surface = EGL14.EGL_NO_SURFACE
        var ctx = EGL14.EGL_NO_CONTEXT
        try {
            val cfgAttr = intArrayOf(
                EGL14.EGL_RENDERABLE_TYPE, EGL14.EGL_OPENGL_ES2_BIT,
                EGL14.EGL_SURFACE_TYPE, EGL14.EGL_PBUFFER_BIT,
                EGL14.EGL_NONE,
            )
            val configs = arrayOfNulls<android.opengl.EGLConfig>(1)
            val num = IntArray(1)
            EGL14.eglChooseConfig(display, cfgAttr, 0, configs, 0, 1, num, 0)
            val config = configs[0] ?: return@safe null
            ctx = EGL14.eglCreateContext(
                display, config, EGL14.EGL_NO_CONTEXT,
                intArrayOf(EGL14.EGL_CONTEXT_CLIENT_VERSION, 2, EGL14.EGL_NONE), 0,
            )
            surface = EGL14.eglCreatePbufferSurface(
                display, config,
                intArrayOf(EGL14.EGL_WIDTH, 1, EGL14.EGL_HEIGHT, 1, EGL14.EGL_NONE), 0,
            )
            if (!EGL14.eglMakeCurrent(display, surface, surface, ctx)) return@safe null
            val extensions = GLES20.glGetString(GLES20.GL_EXTENSIONS)
            val versionStr = GLES20.glGetString(GLES20.GL_VERSION)
            Gl(
                renderer = GLES20.glGetString(GLES20.GL_RENDERER),
                vendor = GLES20.glGetString(GLES20.GL_VENDOR),
                version = Regex("OpenGL ES (\\d+\\.\\d+)").find(versionStr ?: "")?.groupValues?.get(1),
                extCount = extensions?.split(" ")?.count { it.isNotBlank() },
            )
        } finally {
            EGL14.eglMakeCurrent(display, EGL14.EGL_NO_SURFACE, EGL14.EGL_NO_SURFACE, EGL14.EGL_NO_CONTEXT)
            if (surface != EGL14.EGL_NO_SURFACE) EGL14.eglDestroySurface(display, surface)
            if (ctx != EGL14.EGL_NO_CONTEXT) EGL14.eglDestroyContext(display, ctx)
            EGL14.eglTerminate(display)
        }
    }

    /** GPU use in percent from kgsl; null where the kernel does not expose it. */
    fun usage(): Double? = safe {
        val raw = readText("/sys/class/kgsl/kgsl-3d0/gpu_busy_percentage")
            ?: readText("/sys/class/kgsl/kgsl-3d0/devfreq/gpu_load")
        raw?.filter { it.isDigit() || it == '.' }?.toDoubleOrNull()
    }

    /** Returns (current MHz, max MHz) from kgsl or a GPU devfreq node. */
    private fun frequency(): Pair<Double, Double>? = safe {
        val kgsl = "/sys/class/kgsl/kgsl-3d0"
        val curHz = readLong("$kgsl/gpuclk") ?: readLong("$kgsl/devfreq/cur_freq")
        val maxHz = readLong("$kgsl/max_gpuclk") ?: readLong("$kgsl/devfreq/max_freq")
        if (curHz != null && maxHz != null) return@safe curHz / 1e6 to maxHz / 1e6
        val node = File("/sys/class/devfreq").listFiles()?.firstOrNull {
            val n = it.name.lowercase()
            n.contains("gpu") || n.contains("mali") || n.contains("kgsl")
        } ?: return@safe null
        val cur = readLong("${node.path}/cur_freq") ?: return@safe null
        val max = readLong("${node.path}/max_freq") ?: return@safe null
        cur / 1e6 to max / 1e6
    }
}
