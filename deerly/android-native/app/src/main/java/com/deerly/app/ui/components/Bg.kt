package com.deerly.app.ui.components

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxScope
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import com.deerly.app.data.palette
import com.deerly.app.ui.theme.hexColor

/** 随涂装变化的整屏渐变背景 + 四颗环境色块（对应鸿蒙 Bg.ets）。 */
@Composable
fun DeerBg(modifier: Modifier = Modifier, content: @Composable BoxScope.() -> Unit = {}) {
    val p = palette()
    val bg1 = hexColor(p.bg1)
    val bg2 = hexColor(p.bg2)
    Box(
        modifier = modifier
            .fillMaxSize()
            .background(Brush.verticalGradient(listOf(bg2, bg1)))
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
            blob(0.08f, 0.10f, 0.72f, hexColor(p.am1), 0.28f)
            blob(0.96f, 0.24f, 0.66f, hexColor(p.am3), 0.24f)
            blob(0.50f, 0.78f, 0.80f, hexColor(p.am4), 0.20f)
            blob(0.05f, 0.94f, 0.62f, hexColor(p.l2), 0.30f)
        }
        content()
    }
}
