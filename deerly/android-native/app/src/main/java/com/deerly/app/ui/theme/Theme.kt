package com.deerly.app.ui.theme

import androidx.compose.ui.graphics.Color
import com.deerly.app.data.palette

fun hexColor(hex: String, alpha: Float = 1f): Color {
    val h = hex.trim().removePrefix("#")
    val v = h.toLongOrNull(16) ?: 0xFFFFFF
    val r = ((v shr 16) and 0xFF) / 255f
    val g = ((v shr 8) and 0xFF) / 255f
    val b = (v and 0xFF) / 255f
    return Color(r, g, b, alpha)
}

fun rgbaColor(r: Int, g: Int, b: Int, a: Float): Color = Color(r / 255f, g / 255f, b / 255f, a)

fun accentColor(alpha: Float = 1f): Color {
    val parts = palette().accentRgb.split(",")
    val r = (parts.getOrNull(0)?.trim()?.toFloatOrNull() ?: 250f) / 255f
    val g = (parts.getOrNull(1)?.trim()?.toFloatOrNull() ?: 45f) / 255f
    val b = (parts.getOrNull(2)?.trim()?.toFloatOrNull() ?: 72f) / 255f
    return Color(r, g, b, alpha)
}

fun accentInkColor(): Color = hexColor(palette().accentInk)
fun accentSoftColor(): Color = hexColor(palette().accentSoft)
fun accentDeepColor(): Color = hexColor(palette().accentDeep)

/** 基础色板（对应鸿蒙 Data.ets 的 C_* 常量）。 */
object DeerColors {
    val Txt2 = Color(235, 235, 245, 158)
    val Txt3 = Color(235, 235, 245, 87)
    val Sep = Color(255, 255, 255, 23)
    val InputBg = Color(118, 118, 128, 61)
    val Card = Color(28, 28, 30)
    val Sheet = Color(21, 21, 23)
    val Danger = Color(0xFFFF453A)
    val White = Color.White
}
