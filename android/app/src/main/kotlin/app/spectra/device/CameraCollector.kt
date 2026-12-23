package app.spectra.device

import android.content.Context
import android.graphics.ImageFormat
import android.hardware.camera2.CameraCharacteristics
import android.hardware.camera2.CameraManager
import android.media.MediaRecorder
import android.os.Build

class CameraCollector(private val context: Context) {
    fun read(): Map<String, Any?> {
        val mgr = context.getSystemService(Context.CAMERA_SERVICE) as? CameraManager
        val ids = safe { mgr?.cameraIdList?.toList() } ?: emptyList()
        val seen = LinkedHashSet<String>(ids)
        // Physical cameras behind logical multi-camera devices.
        if (Build.VERSION.SDK_INT >= 28) {
            ids.forEach { id ->
                safe { mgr?.getCameraCharacteristics(id)?.physicalCameraIds }?.let { seen.addAll(it) }
            }
        }
        val cameras = seen.mapNotNull { id -> safe { describe(mgr!!, id) } }
        return mapOf("cameras" to cameras)
    }

    private fun describe(mgr: CameraManager, id: String): Map<String, Any?> {
        val c = mgr.getCameraCharacteristics(id)
        val size = safe { c.get(CameraCharacteristics.SENSOR_INFO_PIXEL_ARRAY_SIZE) }
        val caps = safe { c.get(CameraCharacteristics.REQUEST_AVAILABLE_CAPABILITIES)?.toList() }
        val focal = safe { c.get(CameraCharacteristics.LENS_INFO_AVAILABLE_FOCAL_LENGTHS)?.firstOrNull()?.toDouble() }
        // Diagonal of the sensor in mm, from its physical size.
        val diagonal = safe {
            c.get(CameraCharacteristics.SENSOR_INFO_PHYSICAL_SIZE)?.let { Math.hypot(it.width.toDouble(), it.height.toDouble()) }
        }?.takeIf { it > 0 }
        return mapOf(
            "id" to id,
            "facing" to when (safe { c.get(CameraCharacteristics.LENS_FACING) }) {
                CameraCharacteristics.LENS_FACING_BACK -> "back"
                CameraCharacteristics.LENS_FACING_FRONT -> "front"
                CameraCharacteristics.LENS_FACING_EXTERNAL -> "external"
                else -> null
            },
            "megapixels" to size?.let { Math.round(it.width * it.height / 100_000.0) / 10.0 },
            "aperture" to safe { c.get(CameraCharacteristics.LENS_INFO_AVAILABLE_APERTURES)?.minOrNull()?.toDouble() },
            "focalLengthMm" to focal,
            // 35 mm equivalent focal length (a full-frame diagonal is 43.27 mm) and the
            // diagonal field of view, both from the focal length and the sensor size.
            "focalLength35Mm" to if (focal != null && diagonal != null) focal * 43.27 / diagonal else null,
            "fieldOfViewDeg" to if (focal != null && diagonal != null && focal > 0) {
                Math.toDegrees(2 * Math.atan(diagonal / (2 * focal)))
            } else null,
            "hasAutofocus" to safe {
                c.get(CameraCharacteristics.CONTROL_AF_AVAILABLE_MODES)?.any {
                    it != CameraCharacteristics.CONTROL_AF_MODE_OFF
                }
            },
            "hasManualSensor" to caps?.contains(CameraCharacteristics.REQUEST_AVAILABLE_CAPABILITIES_MANUAL_SENSOR),
            "hasBurst" to caps?.contains(CameraCharacteristics.REQUEST_AVAILABLE_CAPABILITIES_BURST_CAPTURE),
            "hasHdr" to if (Build.VERSION.SDK_INT >= 33) {
                caps?.contains(CameraCharacteristics.REQUEST_AVAILABLE_CAPABILITIES_DYNAMIC_RANGE_TEN_BIT)
            } else null,
            "hasOis" to safe {
                (c.get(CameraCharacteristics.LENS_INFO_AVAILABLE_OPTICAL_STABILIZATION)?.any {
                    it == CameraCharacteristics.LENS_OPTICAL_STABILIZATION_MODE_ON
                }) ?: false
            },
            "hasFlash" to safe { c.get(CameraCharacteristics.FLASH_INFO_AVAILABLE) },
            "maxVideo" to maxVideo(c),
            "hasRaw" to caps?.contains(CameraCharacteristics.REQUEST_AVAILABLE_CAPABILITIES_RAW),
            "hardwareLevel" to when (safe { c.get(CameraCharacteristics.INFO_SUPPORTED_HARDWARE_LEVEL) }) {
                CameraCharacteristics.INFO_SUPPORTED_HARDWARE_LEVEL_LEGACY -> "legacy"
                CameraCharacteristics.INFO_SUPPORTED_HARDWARE_LEVEL_LIMITED -> "limited"
                CameraCharacteristics.INFO_SUPPORTED_HARDWARE_LEVEL_FULL -> "full"
                CameraCharacteristics.INFO_SUPPORTED_HARDWARE_LEVEL_3 -> "level_3"
                CameraCharacteristics.INFO_SUPPORTED_HARDWARE_LEVEL_EXTERNAL -> "external"
                else -> null
            },
        )
    }

    /** Largest video size (and its max fps) from the stream configuration map. */
    private fun maxVideo(c: CameraCharacteristics): String? = safe {
        val map = c.get(CameraCharacteristics.SCALER_STREAM_CONFIGURATION_MAP) ?: return@safe null
        val size = map.getOutputSizes(MediaRecorder::class.java)
            ?.maxByOrNull { it.width.toLong() * it.height } ?: return@safe null
        val fps = safe {
            map.getHighSpeedVideoFpsRangesFor(size)?.maxOfOrNull { it.upper }
        }
        val frameNs = safe { map.getOutputMinFrameDuration(ImageFormat.YUV_420_888, size) } ?: 0L
        val normalFps = if (frameNs > 0) (1e9 / frameNs).toInt().coerceAtMost(240) else 30
        val best = maxOf(normalFps, fps ?: 0).let { if (it >= 55) (it / 30) * 30 else it }
        val pixels = size.width.toLong() * size.height
        val label = when {
            pixels >= 7680L * 4320 * 0.9 -> "8K"
            pixels >= 3840L * 2160 * 0.9 -> "4K"
            pixels >= 1920L * 1080 * 0.9 -> "1080p"
            pixels >= 1280L * 720 * 0.9 -> "720p"
            else -> "${size.width}x${size.height}"
        }
        "$label at $best fps"
    }
}
