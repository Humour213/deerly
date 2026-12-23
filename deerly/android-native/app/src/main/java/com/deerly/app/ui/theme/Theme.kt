package com.deerly.app.ui.theme

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontFamily
import com.deerly.app.data.db
import com.deerly.app.data.palette

/**
 * 全局字体：沿用远古 WebView 版的 --serif（宋体 / Noto Serif）风格，
 * 比默认无衬线更苍劲有力；白天与黑夜统一使用，不随模式切换。
 */
val AppFont: FontFamily = FontFamily.Serif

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

/** 品牌徽标 / 头像底色渐变：白天止于 l2 让深墨字保持可读，黑夜保留 l1 深色收尾。 */
fun markArt(): List<Pair<Float, Color>> {
    val p = palette()
    return if (dayMode) listOf(
        0f to hexColor(p.l4),
        0.42f to hexColor(p.l3),
        1f to hexColor(p.l2)
    ) else listOf(
        0f to hexColor(p.l4),
        0.34f to hexColor(p.l3),
        0.68f to hexColor(p.l2),
        1f to hexColor(p.l1)
    )
}

/** 日夜模式状态：Data 层是普通全局对象，这里用 Compose State 镜像一份，读取这些颜色的组件会自动重组。 */
var dayMode by mutableStateOf(false)

fun syncDayMode() {
    dayMode = db().day
}

/**
 * 基础色板（对应鸿蒙 Data.ets 的 c*() 令牌）。
 * 全部用动态 getter：白天模式下自动换成浅色卡片 / 深色文字，黑夜模式保持原样。
 */
object DeerColors {
    val Txt: Color get() = if (dayMode) Color(0xFF171A16) else Color.White
    val Txt2: Color get() = if (dayMode) Color(23, 26, 22, 164) else Color(235, 235, 245, 158)
    val Txt3: Color get() = if (dayMode) Color(23, 26, 22, 102) else Color(235, 235, 245, 87)
    val Sep: Color get() = if (dayMode) Color(23, 26, 22, 23) else Color(255, 255, 255, 23)
    val InputBg: Color get() = if (dayMode) Color(118, 118, 128, 33) else Color(118, 118, 128, 61)
    val Card: Color get() = if (dayMode) Color.White else Color(28, 28, 30)
    val Card2: Color get() = if (dayMode) Color(0xFFF1EFE8) else Color(0xFF2C2C2E)
    val CardDown: Color get() = if (dayMode) Color(0xFFEDEBE3) else Color(0xFF242426)
    val Sheet: Color get() = if (dayMode) Color(0xFFF8F6F0) else Color(21, 21, 23)
    val Gold: Color get() = if (dayMode) Color(0xFFA8690A) else Color(0xFFFFD27A)
    val Danger = Color(0xFFFF453A)

    /** 主文字色：黑夜为白，白天为近黑。原 Color.White 文本统一换到这里。 */
    val White: Color get() = Txt

    /** 叠在装饰渐变（hero / art / 头像 / 瓷砖）上的文字与图标色：白天深墨，黑夜纯白。 */
    val OnArt: Color get() = if (dayMode) Color(0xFF14261F) else Color.White

    /** 叠在装饰渐变上的次级文字色。 */
    val OnArt2: Color get() = if (dayMode) Color(20, 38, 31, 174) else Color(255, 255, 255, 209)

    /** 装饰卡片的投影色：白天很淡，黑夜保持原浓度。 */
    fun shadow(alpha: Float): Color =
        if (dayMode) Color(23, 40, 32, (alpha * 0.24f * 255f).toInt().coerceIn(0, 255))
        else Color.Black.copy(alpha = alpha)

    /** 中性半透明白色覆盖层（描边 / 轨道 / 药丸底）：白天自动换成黑色低透明。 */
    fun overlay(alpha: Float): Color =
        if (dayMode) Color(23, 26, 22, (alpha * 0.9f * 255f).toInt().coerceIn(0, 255))
        else Color(255, 255, 255, (alpha * 255f).toInt().coerceIn(0, 255))
}
