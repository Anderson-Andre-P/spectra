package app.spectra

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.hardware.camera2.CameraCharacteristics
import android.hardware.camera2.CameraManager
import android.provider.MediaStore
import app.spectra.device.safe
import io.flutter.plugin.common.MethodChannel

/**
 * The `captureImage {facing}` call of `app.spectra/signals`: opens the
 * system camera app with `ACTION_IMAGE_CAPTURE` (no picture is stored, so
 * no camera permission is needed) and answers `'ok'`, `'cancelled'` or
 * `'unavailable'` when it closes. [MainActivity] forwards
 * `onActivityResult` to [onActivityResult]. See `docs/native-contract.md`.
 * Main thread only.
 */
class CameraCapture(private val activity: Activity) {
    private var pending: MethodChannel.Result? = null

    fun capture(facing: String, result: MethodChannel.Result) {
        cancel()
        val front = when (facing) {
            "front" -> true
            "rear" -> false
            else -> return result.error("unavailable", "capture needs facing front|rear", null)
        }
        if (!hasCamera(front)) return result.success("unavailable")
        val intent = Intent(MediaStore.ACTION_IMAGE_CAPTURE).apply {
            // The hints camera apps read; the first two are the common ones.
            putExtra("android.intent.extras.CAMERA_FACING", if (front) 1 else 0)
            putExtra("android.intent.extras.LENS_FACING_FRONT", if (front) 1 else 0)
            putExtra("android.intent.extra.USE_FRONT_CAMERA", front)
        }
        if (intent.resolveActivity(activity.packageManager) == null) {
            return result.success("unavailable")
        }
        pending = result
        try {
            @Suppress("DEPRECATION")
            activity.startActivityForResult(intent, REQUEST_CODE)
        } catch (e: Throwable) {
            pending = null
            result.success("unavailable")
        }
    }

    /** From `MainActivity.onActivityResult`; true when the result was ours. */
    fun onActivityResult(requestCode: Int, resultCode: Int): Boolean {
        if (requestCode != REQUEST_CODE) return false
        val result = pending ?: return true
        pending = null
        result.success(if (resultCode == Activity.RESULT_OK) "ok" else "cancelled")
        return true
    }

    /** Answers a pending capture `cancelled` (a new call, engine teardown). */
    fun cancel() {
        val result = pending ?: return
        pending = null
        result.success("cancelled")
    }

    private fun hasCamera(front: Boolean): Boolean {
        val manager = activity.getSystemService(Context.CAMERA_SERVICE) as? CameraManager
            ?: return false
        val wanted = if (front) {
            CameraCharacteristics.LENS_FACING_FRONT
        } else {
            CameraCharacteristics.LENS_FACING_BACK
        }
        return safe {
            manager.cameraIdList.any {
                manager.getCameraCharacteristics(it).get(CameraCharacteristics.LENS_FACING) == wanted
            }
        } == true
    }

    private companion object {
        const val REQUEST_CODE = 7421
    }
}
