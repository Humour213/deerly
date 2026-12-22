package com.deerly.app.platform

import android.content.Context
import android.os.Build
import androidx.biometric.BiometricManager
import androidx.biometric.BiometricPrompt
import androidx.core.content.ContextCompat
import androidx.fragment.app.FragmentActivity

/** 指纹 / 人脸解锁（安卓原生，对应鸿蒙 userAuth 封装）。 */
object Bio {
    fun available(context: Context): Boolean {
        if (Build.VERSION.SDK_INT < 28) return false
        return try {
            val bm = BiometricManager.from(context)
            bm.canAuthenticate(BiometricManager.Authenticators.BIOMETRIC_WEAK) == BiometricManager.BIOMETRIC_SUCCESS
        } catch (_: Throwable) {
            false
        }
    }

    fun authenticate(activity: FragmentActivity, onResult: (ok: Boolean, reason: String) -> Unit) {
        if (Build.VERSION.SDK_INT < 28) {
            onResult(false, "unavailable")
            return
        }
        try {
            val executor = ContextCompat.getMainExecutor(activity)
            val callback = object : BiometricPrompt.AuthenticationCallback() {
                override fun onAuthenticationSucceeded(result: BiometricPrompt.AuthenticationResult) {
                    onResult(true, "ok")
                }

                override fun onAuthenticationError(errorCode: Int, errString: CharSequence) {
                    val reason = when (errorCode) {
                        BiometricPrompt.ERROR_NEGATIVE_BUTTON,
                        BiometricPrompt.ERROR_USER_CANCELED,
                        BiometricPrompt.ERROR_CANCELED -> "cancel"
                        BiometricPrompt.ERROR_NO_BIOMETRICS,
                        BiometricPrompt.ERROR_HW_NOT_PRESENT,
                        BiometricPrompt.ERROR_HW_UNAVAILABLE -> "unavailable"
                        BiometricPrompt.ERROR_LOCKOUT,
                        BiometricPrompt.ERROR_LOCKOUT_PERMANENT -> "locked"
                        else -> "error"
                    }
                    onResult(false, reason)
                }

                override fun onAuthenticationFailed() {
                    // 识别失败时系统弹窗保持打开，用户可继续重试
                }
            }
            val prompt = BiometricPrompt(activity, executor, callback)
            val info = BiometricPrompt.PromptInfo.Builder()
                .setTitle("解锁鹿了吗")
                .setSubtitle("使用指纹或人脸验证")
                .setNegativeButtonText("使用口令")
                .setConfirmationRequired(false)
                .build()
            prompt.authenticate(info)
        } catch (_: Throwable) {
            onResult(false, "error")
        }
    }
}
