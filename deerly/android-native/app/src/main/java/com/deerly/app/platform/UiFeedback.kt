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
        // 与提示音开关联动：关闭「提示音与震动」后不再震动。
        if (!store.profile.sound) return
        buzz(ms.coerceIn(5, 120).toLong(), 0)
    }

    /**
     * 带语义的触感反馈（与提示音共用「提示音与震动」开关）：
     * tap 轻点 / select 选中 / armed 二次滑动到位 / success 保存成功 / warn 需要确认 / error 口令错误 / delete 删除 / achieve 成就达成（三连重震）。
     */
    fun haptic(kind: String = "tap") {
        if (!store.profile.sound) return
        when (kind) {
            "select" -> buzz(8L, 0)
            "armed" -> buzz(15L, 0)
            "success" -> {
                buzz(16L, 0)
                buzz(24L, 55L)
            }
            "warn" -> {
                buzz(24L, 0)
                buzz(24L, 48L)
            }
            "error" -> {
                buzz(60L, 0)
                buzz(60L, 55L)
            }
            "delete" -> {
                buzz(22L, 0)
                buzz(36L, 42L)
            }
            "achieve" -> {
                // 成就达成：三连重震，存在感最强的一档（与鸿蒙 haptic('achieve') 对齐）。
                buzz(45L, 0)
                buzz(70L, 70L)
                buzz(110L, 160L)
            }
            else -> buzz(10L, 0)
        }
    }

    private fun buzz(ms: Long, delayMs: Long) {
        try {
            val v: Vibrator? = if (Build.VERSION.SDK_INT >= 31) {
                appContext.getSystemService(VibratorManager::class.java)?.defaultVibrator
            } else {
                @Suppress("DEPRECATION")
                appContext.getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator
            }
            if (v == null || !v.hasVibrator()) return
            val run = {
                try {
                    if (Build.VERSION.SDK_INT >= 26) {
                        v.vibrate(VibrationEffect.createOneShot(ms, VibrationEffect.DEFAULT_AMPLITUDE))
                    } else {
                        @Suppress("DEPRECATION")
                        v.vibrate(ms)
                    }
                } catch (_: Throwable) {
                }
            }
            if (delayMs <= 0L) {
                run()
            } else {
                android.os.Handler(android.os.Looper.getMainLooper()).postDelayed(run, delayMs)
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
