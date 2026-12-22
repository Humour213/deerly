package com.deerly.app.platform

import android.content.Context
import android.media.AudioManager
import android.media.ToneGenerator
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import androidx.compose.runtime.staticCompositionLocalOf
import com.deerly.app.data.store

/** 全局轻提示 / 震动 / 提示音（对应鸿蒙 Data.ets 的 toast / vibrate / beep）。 */
class UiFeedback(
    private val appContext: Context,
    private val onToast: (String) -> Unit
) {
    private var tone: ToneGenerator? = null

    fun toast(msg: String) {
        onToast(msg)
    }

    fun vibrate(ms: Int = 12) {
        try {
            val v: Vibrator? = if (Build.VERSION.SDK_INT >= 31) {
                appContext.getSystemService(VibratorManager::class.java)?.defaultVibrator
            } else {
                @Suppress("DEPRECATION")
                appContext.getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator
            }
            if (v != null && v.hasVibrator()) {
                val dur = ms.coerceIn(5, 120).toLong()
                if (Build.VERSION.SDK_INT >= 26) {
                    v.vibrate(VibrationEffect.createOneShot(dur, VibrationEffect.DEFAULT_AMPLITUDE))
                } else {
                    @Suppress("DEPRECATION")
                    v.vibrate(dur)
                }
            }
        } catch (_: Throwable) {
        }
    }

    fun beep(kind: String) {
        try {
            if (!store.profile.sound) return
            if (tone == null) tone = ToneGenerator(AudioManager.STREAM_MUSIC, 60)
            val t = if (kind == "star") ToneGenerator.TONE_PROP_ACK else ToneGenerator.TONE_PROP_BEEP
            tone?.startTone(t, 80)
        } catch (_: Throwable) {
        }
    }
}

val LocalUi = staticCompositionLocalOf<UiFeedback> {
    error("UiFeedback not provided")
}
