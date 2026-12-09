package app.spectra

import android.annotation.SuppressLint
import android.annotation.TargetApi
import android.app.Activity
import android.content.Context
import android.content.pm.PackageManager
import android.hardware.biometrics.BiometricManager
import android.hardware.biometrics.BiometricPrompt
import android.hardware.fingerprint.FingerprintManager
import android.os.Build
import android.os.CancellationSignal
import app.spectra.device.safe
import io.flutter.plugin.common.MethodChannel

/**
 * The fingerprint test behind `authenticate`: the framework [BiometricPrompt]
 * (API 28+, no dependency). See `docs/native-contract.md`.
 *
 * Replies exactly once with `success`, `failed`, `canceled`, `noneEnrolled`,
 * `unavailable` or `lockout`. A failed match does not reply: the prompt lets
 * the person try again. Everything runs on the main thread (calls arrive
 * there and the prompt calls back on the main executor).
 *
 * Fingerprint, not "any biometric": the phone must report
 * `FEATURE_FINGERPRINT`, an empty fingerprint list is `noneEnrolled` even when
 * a face is enrolled, and on API 30+ the prompt only allows
 * `BIOMETRIC_STRONG` (a weak face unlock cannot answer it).
 */
class FingerprintPrompt(private val activity: Activity) {
    /** The prompt on screen, or null. */
    private var showing: Session? = null

    private inner class Session(private val result: MethodChannel.Result) {
        val signal = CancellationSignal()
        private var replied = false

        fun reply(code: String) {
            if (replied) return
            replied = true
            if (showing === this) showing = null
            safe { result.success(code) }
        }
    }

    fun authenticate(
        title: String,
        subtitle: String,
        cancel: String,
        result: MethodChannel.Result,
    ) {
        // A second call replaces the first one.
        cancel()
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.P || activity.isFinishing) {
            result.success(UNAVAILABLE)
            return
        }
        val blocked = precheck()
        if (blocked != null) {
            result.success(blocked)
            return
        }
        val session = Session(result)
        showing = session
        try {
            show(session, title, subtitle, cancel)
        } catch (_: Throwable) {
            safe { session.signal.cancel() }
            session.reply(UNAVAILABLE)
        }
    }

    /**
     * Closes a prompt that is showing and answers its call with `canceled`;
     * never throws. Called when the Activity pauses or is destroyed and when
     * the engine detaches.
     */
    fun cancel() {
        val session = showing ?: return
        showing = null
        session.reply(CANCELED)
        safe { session.signal.cancel() }
    }

    /**
     * Why the prompt cannot be shown, or null when it can: no fingerprint
     * hardware → `unavailable`, no fingerprint enrolled → `noneEnrolled`.
     */
    @SuppressLint("MissingPermission")
    @Suppress("DEPRECATION")
    private fun precheck(): String? {
        val pm = activity.packageManager
        if (!pm.hasSystemFeature(PackageManager.FEATURE_FINGERPRINT)) return UNAVAILABLE
        // Fingerprint-specific; USE_BIOMETRIC is enough on API 28+. Null when
        // the manager is missing or refuses, then BiometricManager decides.
        val fingerprints = safe {
            (activity.getSystemService(Context.FINGERPRINT_SERVICE) as? FingerprintManager)
                ?.let { it.isHardwareDetected to it.hasEnrolledFingerprints() }
        }
        if (fingerprints != null) {
            val (detected, enrolled) = fingerprints
            if (!detected) return UNAVAILABLE
            if (!enrolled) return NONE_ENROLLED
        }
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return null
        val bm = safe { activity.getSystemService(BiometricManager::class.java) } ?: return null
        val status = safe {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                bm.canAuthenticate(BiometricManager.Authenticators.BIOMETRIC_STRONG)
            } else {
                bm.canAuthenticate()
            }
        } ?: return null
        return when (status) {
            BiometricManager.BIOMETRIC_ERROR_NONE_ENROLLED -> NONE_ENROLLED
            BiometricManager.BIOMETRIC_ERROR_NO_HARDWARE,
            BiometricManager.BIOMETRIC_ERROR_HW_UNAVAILABLE,
            -> UNAVAILABLE
            // SECURITY_UPDATE_REQUIRED and unknown codes: let the prompt say.
            else -> null
        }
    }

    @TargetApi(Build.VERSION_CODES.P)
    private fun show(session: Session, title: String, subtitle: String, cancel: String) {
        val executor = activity.mainExecutor
        val builder = BiometricPrompt.Builder(activity)
            .setTitle(title)
            .setSubtitle(subtitle)
            .setNegativeButton(cancel, executor) { _, _ -> session.reply(CANCELED) }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            builder.setAllowedAuthenticators(BiometricManager.Authenticators.BIOMETRIC_STRONG)
        }
        builder.build().authenticate(
            session.signal,
            executor,
            object : BiometricPrompt.AuthenticationCallback() {
                override fun onAuthenticationSucceeded(
                    result: BiometricPrompt.AuthenticationResult?,
                ) {
                    session.reply(SUCCESS)
                }

                override fun onAuthenticationError(errorCode: Int, errString: CharSequence?) {
                    session.reply(codeFor(errorCode))
                }

                // onAuthenticationFailed: no reply, the person may try again.
            },
        )
    }

    private fun codeFor(error: Int): String = when (error) {
        BiometricPrompt.BIOMETRIC_ERROR_USER_CANCELED,
        BiometricPrompt.BIOMETRIC_ERROR_CANCELED,
        BiometricPrompt.BIOMETRIC_ERROR_NEGATIVE_BUTTON,
        -> CANCELED
        BiometricPrompt.BIOMETRIC_ERROR_NO_BIOMETRICS -> NONE_ENROLLED
        BiometricPrompt.BIOMETRIC_ERROR_HW_UNAVAILABLE,
        BiometricPrompt.BIOMETRIC_ERROR_HW_NOT_PRESENT,
        -> UNAVAILABLE
        BiometricPrompt.BIOMETRIC_ERROR_LOCKOUT,
        BiometricPrompt.BIOMETRIC_ERROR_LOCKOUT_PERMANENT,
        -> LOCKOUT
        else -> FAILED
    }

    private companion object {
        const val SUCCESS = "success"
        const val FAILED = "failed"
        const val CANCELED = "canceled"
        const val NONE_ENROLLED = "noneEnrolled"
        const val UNAVAILABLE = "unavailable"
        const val LOCKOUT = "lockout"
    }
}
