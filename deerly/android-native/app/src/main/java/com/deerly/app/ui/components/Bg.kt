package com.deerly.app.ui.components

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxScope
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import com.deerly.app.data.palette
import com.deerly.app.ui.theme.dayMode
import com.deerly.app.ui.theme.hexColor
import com.deerly.app.ui.uiRev

/** 随涂装变化的整屏渐变背景 + 四颗环境色块（对应鸿蒙 Bg.ets）。 */
@Composable
fun DeerBg(modifier: Modifier = Modifier, content: @Composable BoxScope.() -> Unit = {}) {
    val rev = uiRev // 订阅数据修订号：换涂装 / 启动读档后立即重绘背景
    val day = dayMode // 订阅白天 / 黑夜状态：切换后立即重绘背景与色块
    val p = remember(rev, day) { palette() }
    val bg1 = hexColor(p.bg1)
    val bg2 = hexColor(p.bg2)
    val bgEnd = if (day) hexColor(p.bg1) else hexColor(p.l1)
    Box(
        modifier = modifier
            .fillMaxSize()
            .background(Brush.verticalGradient(listOf(bg2, bg1, bgEnd)))
    ) {
        Canvas(Modifier.fillMaxSize()) {
            val w = size.width
            val h = size.height
            fun blob(cx: Float, cy: Float, radius: Float, color: Color, alpha: Float) {
                drawCircle(
                    brush = Brush.radialGradient(
                        colors = listOf(color.copy(alpha = alpha), Color.Transparent),
                        center = Offset(cx * w, cy * h),
                        radius = radius * w
                    ),
                    radius = radius * w,
                    center = Offset(cx * w, cy * h)
                )
            }
            val k = if (day) 0.68f else 1f
            blob(0.08f, 0.10f, 0.74f, hexColor(p.am1), 0.46f * k)
            blob(0.96f, 0.24f, 0.68f, hexColor(p.am3), 0.42f * k)
            blob(0.50f, 0.78f, 0.82f, hexColor(p.am4), 0.38f * k)
            blob(0.05f, 0.94f, 0.64f, hexColor(if (day) p.am1 else p.l2), 0.44f * k)
        }
        content()
    }
}
