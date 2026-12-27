package com.deerly.app.ui.components

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.size
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.BlendMode
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import kotlin.math.cos
import kotlin.math.sin

// ---------- Dock 页签图标（24 网格，对应 Web 端 SVG 线条风格） ----------

@Composable
fun TabIcon(tab: String, on: Boolean, color: Color, sz: Dp = 21.dp) {
    Canvas(Modifier.size(sz)) {
        val u = size.minDimension / 24f
        val sw = (if (on) 2.0f else 1.7f) * u
        val stroke = Stroke(width = sw, cap = StrokeCap.Round, join = StrokeJoin.Round)
        when (tab) {
            "home" -> {
                val path = Path().apply {
                    moveTo(4.2f * u, 11.2f * u)
                    lineTo(12f * u, 4.2f * u)
                    lineTo(19.8f * u, 11.2f * u)
                    lineTo(19.8f * u, 19.6f * u)
                    lineTo(14.6f * u, 19.6f * u)
                    lineTo(14.6f * u, 14.2f * u)
                    lineTo(9.4f * u, 14.2f * u)
                    lineTo(9.4f * u, 19.6f * u)
                    lineTo(4.2f * u, 19.6f * u)
                    close()
                }
                if (on) drawPath(path, color) else drawPath(path, color, style = stroke)
            }

            "log" -> {
                val topLeft = Offset(5f * u, 3.5f * u)
                val rsize = Size(14f * u, 17f * u)
                val radius = CornerRadius(3f * u, 3f * u)
                if (on) {
                    drawRoundRect(color = color, topLeft = topLeft, size = rsize, cornerRadius = radius)
                    // 用 Clear 混合模式挖空横线，避免写死背景色。
                    val lw = 1.7f * u
                    drawLine(Color.Black, Offset(9f * u, 8.3f * u), Offset(15f * u, 8.3f * u), lw, StrokeCap.Round, blendMode = BlendMode.Clear)
                    drawLine(Color.Black, Offset(9f * u, 12.2f * u), Offset(15f * u, 12.2f * u), lw, StrokeCap.Round, blendMode = BlendMode.Clear)
                    drawLine(Color.Black, Offset(9f * u, 16.1f * u), Offset(12.5f * u, 16.1f * u), lw, StrokeCap.Round, blendMode = BlendMode.Clear)
                } else {
                    drawRoundRect(color = color, topLeft = topLeft, size = rsize, cornerRadius = radius, style = stroke)
                    drawLine(color, Offset(9f * u, 8.5f * u), Offset(15f * u, 8.5f * u), sw, StrokeCap.Round)
                    drawLine(color, Offset(9f * u, 12.5f * u), Offset(15f * u, 12.5f * u), sw, StrokeCap.Round)
                    drawLine(color, Offset(9f * u, 16.5f * u), Offset(13f * u, 16.5f * u), sw, StrokeCap.Round)
                }
            }

            "sites" -> {
                val c = Offset(12f * u, 12f * u)
                if (on) drawCircle(color.copy(alpha = 0.20f), radius = 9f * u, center = c)
                drawCircle(color, radius = 9f * u, center = c, style = stroke)
                drawLine(color, Offset(3f * u, 12f * u), Offset(21f * u, 12f * u), sw, StrokeCap.Round)
                val oval = Path().apply {
                    moveTo(12f * u, 3f * u)
                    cubicTo(14.7f * u, 5.7f * u, 16f * u, 8.7f * u, 16f * u, 12f * u)
                    cubicTo(16f * u, 15.3f * u, 14.7f * u, 18.3f * u, 12f * u, 21f * u)
                    cubicTo(9.3f * u, 18.3f * u, 8f * u, 15.3f * u, 8f * u, 12f * u)
                    cubicTo(8f * u, 8.7f * u, 9.3f * u, 5.7f * u, 12f * u, 3f * u)
                    close()
                }
                drawPath(oval, color, style = stroke)
            }

            else -> {
                val c = Offset(12f * u, 8.5f * u)
                val r = 3.6f * u
                val body = Path().apply {
                    moveTo(5f * u, 20f * u)
                    cubicTo(5.8f * u, 16.4f * u, 8.5f * u, 14.4f * u, 12f * u, 14.4f * u)
                    cubicTo(15.5f * u, 14.4f * u, 18.2f * u, 16.4f * u, 19f * u, 20f * u)
                }
                if (on) {
                    drawCircle(color, radius = r, center = c)
                    val filled = Path().apply {
                        addPath(body)
                        lineTo(5f * u, 20f * u)
                        close()
                    }
                    drawPath(filled, color)
                } else {
                    drawCircle(color, radius = r, center = c, style = stroke)
                    drawPath(body, color, style = stroke)
                }
            }
        }
    }
}

// ---------- 首页小图标（calendar / plane / star / leaf / picture / chevron / play） ----------

@Composable
fun MiniIcon(kind: String, color: Color, sz: Dp, modifier: Modifier = Modifier) {
    Canvas(modifier.size(sz)) {
        val u = size.minDimension / 24f
        val sw = 2.0f * u
        val stroke = Stroke(width = sw, cap = StrokeCap.Round, join = StrokeJoin.Round)
        when (kind) {
            "calendar" -> {
                val radius = CornerRadius(3f * u, 3f * u)
                drawRoundRect(
                    color = color,
                    topLeft = Offset(4f * u, 5.5f * u),
                    size = Size(16f * u, 14.5f * u),
                    cornerRadius = radius,
                    style = stroke
                )
                drawLine(color, Offset(8f * u, 3.4f * u), Offset(8f * u, 7.4f * u), sw, StrokeCap.Round)
                drawLine(color, Offset(16f * u, 3.4f * u), Offset(16f * u, 7.4f * u), sw, StrokeCap.Round)
                drawLine(color, Offset(4f * u, 10.2f * u), Offset(20f * u, 10.2f * u), sw, StrokeCap.Round)
                drawCircle(color, radius = 1.1f * u, center = Offset(8.5f * u, 14.6f * u))
                drawCircle(color, radius = 1.1f * u, center = Offset(12.5f * u, 14.6f * u))
                drawCircle(color, radius = 1.1f * u, center = Offset(16f * u, 14.6f * u))
            }

            "plane" -> {
                val p = Path().apply {
                    moveTo(12f * u, 2.5f * u)
                    cubicTo(12.75f * u, 2.5f * u, 13.2f * u, 3.05f * u, 13.2f * u, 3.8f * u)
                    lineTo(13.2f * u, 9.1f * u)
                    lineTo(21f * u, 13.5f * u)
                    lineTo(21f * u, 15.4f * u)
                    lineTo(13.2f * u, 12.8f * u)
                    lineTo(13.2f * u, 18f * u)
                    lineTo(15.7f * u, 19.7f * u)
                    lineTo(15.7f * u, 21.2f * u)
                    lineTo(12f * u, 20.2f * u)
                    lineTo(8.3f * u, 21.2f * u)
                    lineTo(8.3f * u, 19.7f * u)
                    lineTo(10.8f * u, 18f * u)
                    lineTo(10.8f * u, 12.8f * u)
                    lineTo(3f * u, 15.4f * u)
                    lineTo(3f * u, 13.5f * u)
                    lineTo(10.8f * u, 9.1f * u)
                    lineTo(10.8f * u, 3.8f * u)
                    cubicTo(10.8f * u, 3.05f * u, 11.25f * u, 2.5f * u, 12f * u, 2.5f * u)
                    close()
                }
                drawPath(p, color)
            }

            // 纸飞机：与右上角实心「plane」区分，用于网页打不开时的「飞机迷失方向」提示。
            "paperplane" -> {
                val p = Path().apply {
                    moveTo(3.2f * u, 11.2f * u)
                    lineTo(20.8f * u, 3.6f * u)
                    lineTo(14.2f * u, 20.6f * u)
                    lineTo(10.9f * u, 13.4f * u)
                    close()
                }
                drawPath(p, color, style = stroke)
                drawLine(color, Offset(10.9f * u, 13.4f * u), Offset(20.8f * u, 3.6f * u), sw, StrokeCap.Round)
                drawLine(color, Offset(10.9f * u, 13.4f * u), Offset(3.2f * u, 11.2f * u), sw, StrokeCap.Round)
            }

            "star" -> {
                val star = Path()
                val cx = 12f * u
                val cy = 12.4f * u
                for (i in 0 until 10) {
                    val r = (if (i % 2 == 0) 9f else 3.9f) * u
                    val ang = Math.toRadians((-90 + i * 36).toDouble())
                    val x = cx + (r * cos(ang)).toFloat()
                    val y = cy + (r * sin(ang)).toFloat()
                    if (i == 0) star.moveTo(x, y) else star.lineTo(x, y)
                }
                star.close()
                drawPath(star, color)
            }

            "leaf" -> {
                val leaf = Path().apply {
                    moveTo(5f * u, 19f * u)
                    cubicTo(5f * u, 11f * u, 10f * u, 5f * u, 19f * u, 5f * u)
                    cubicTo(19f * u, 13f * u, 13f * u, 19f * u, 5f * u, 19f * u)
                    close()
                }
                drawPath(leaf, color)
            }

            "picture" -> {
                val radius = CornerRadius(3f * u, 3f * u)
                drawRoundRect(
                    color = color,
                    topLeft = Offset(3.5f * u, 4.5f * u),
                    size = Size(17f * u, 15f * u),
                    cornerRadius = radius,
                    style = stroke
                )
                drawCircle(color, radius = 1.6f * u, center = Offset(8.6f * u, 9.7f * u))
                val mount = Path().apply {
                    moveTo(5f * u, 17.8f * u)
                    lineTo(9.8f * u, 12.2f * u)
                    lineTo(12.7f * u, 15.2f * u)
                    lineTo(15.2f * u, 12.6f * u)
                    lineTo(19.2f * u, 17.8f * u)
                }
                drawPath(mount, color, style = stroke)
            }

            "chevron" -> {
                val p = Path().apply {
                    moveTo(9f * u, 5.5f * u)
                    lineTo(15.5f * u, 12f * u)
                    lineTo(9f * u, 18.5f * u)
                }
                drawPath(p, color, style = stroke)
            }

            "play" -> {
                val p = Path().apply {
                    moveTo(8f * u, 5.5f * u)
                    lineTo(19f * u, 12f * u)
                    lineTo(8f * u, 18.5f * u)
                    close()
                }
                drawPath(p, color)
            }

            "chevronLeft" -> {
                val p = Path().apply {
                    moveTo(15f * u, 5.5f * u)
                    lineTo(8.5f * u, 12f * u)
                    lineTo(15f * u, 18.5f * u)
                }
                drawPath(p, color, style = stroke)
            }

            "clock" -> {
                drawCircle(color, radius = 8.4f * u, center = Offset(12f * u, 12f * u), style = stroke)
                val p = Path().apply {
                    moveTo(12f * u, 7.4f * u)
                    lineTo(12f * u, 12f * u)
                    lineTo(15.4f * u, 13.9f * u)
                }
                drawPath(p, color, style = stroke)
            }

            "xmark" -> {
                val sw2 = 2.2f * u
                drawLine(color, Offset(6.4f * u, 6.4f * u), Offset(17.6f * u, 17.6f * u), sw2, StrokeCap.Round)
                drawLine(color, Offset(17.6f * u, 6.4f * u), Offset(6.4f * u, 17.6f * u), sw2, StrokeCap.Round)
            }

            "search" -> {
                drawCircle(color, radius = 6.2f * u, center = Offset(10.5f * u, 10.5f * u), style = stroke)
                drawLine(color, Offset(15.2f * u, 15.2f * u), Offset(19.6f * u, 19.6f * u), 2.2f * u, StrokeCap.Round)
            }

            "trash" -> {
                drawLine(color, Offset(4.5f * u, 7f * u), Offset(19.5f * u, 7f * u), sw, StrokeCap.Round)
                val handle = Path().apply {
                    moveTo(9f * u, 7f * u)
                    lineTo(9f * u, 5f * u)
                    quadraticTo(9f * u, 4.4f * u, 9.6f * u, 4.4f * u)
                    lineTo(14.4f * u, 4.4f * u)
                    quadraticTo(15f * u, 4.4f * u, 15f * u, 5f * u)
                    lineTo(15f * u, 7f * u)
                }
                drawPath(handle, color, style = stroke)
                val body = Path().apply {
                    moveTo(6.4f * u, 7.2f * u)
                    lineTo(7.2f * u, 19f * u)
                    quadraticTo(7.3f * u, 19.8f * u, 8.1f * u, 19.8f * u)
                    lineTo(15.9f * u, 19.8f * u)
                    quadraticTo(16.7f * u, 19.8f * u, 16.8f * u, 19f * u)
                    lineTo(17.6f * u, 7.2f * u)
                }
                drawPath(body, color, style = stroke)
                drawLine(color, Offset(10f * u, 10.8f * u), Offset(10f * u, 16f * u), sw, StrokeCap.Round)
                drawLine(color, Offset(14f * u, 10.8f * u), Offset(14f * u, 16f * u), sw, StrokeCap.Round)
            }

            "edit" -> {
                // 铅笔：笔身 + 笔尖分界线
                val body = Path().apply {
                    moveTo(4.2f * u, 20.0f * u)
                    lineTo(5.0f * u, 16.0f * u)
                    lineTo(15.2f * u, 5.8f * u)
                    lineTo(18.4f * u, 9.0f * u)
                    lineTo(8.2f * u, 19.2f * u)
                    close()
                }
                drawPath(body, color, style = stroke)
                drawLine(color, Offset(12.8f * u, 8.2f * u), Offset(16.0f * u, 11.4f * u), sw, StrokeCap.Round)
                drawLine(color, Offset(5.0f * u, 16.0f * u), Offset(8.2f * u, 19.2f * u), sw, StrokeCap.Round)
            }

            "plus" -> {
                drawLine(color, Offset(12f * u, 5f * u), Offset(12f * u, 19f * u), 2.2f * u, StrokeCap.Round)
                drawLine(color, Offset(5f * u, 12f * u), Offset(19f * u, 12f * u), 2.2f * u, StrokeCap.Round)
            }

            "compass" -> {
                drawCircle(color, radius = 9f * u, center = Offset(12f * u, 12f * u), style = stroke)
                val needle = Path().apply {
                    moveTo(15.4f * u, 8.6f * u)
                    lineTo(13.2f * u, 13.2f * u)
                    lineTo(8.6f * u, 15.4f * u)
                    lineTo(10.8f * u, 10.8f * u)
                    close()
                }
                drawPath(needle, color)
            }

            "flame" -> {
                val p = Path().apply {
                    moveTo(12f * u, 3.2f * u)
                    cubicTo(12.8f * u, 6.2f * u, 16.2f * u, 8.2f * u, 16.2f * u, 13f * u)
                    cubicTo(16.2f * u, 16.6f * u, 14.4f * u, 19.6f * u, 12f * u, 19.6f * u)
                    cubicTo(9.6f * u, 19.6f * u, 7.8f * u, 16.6f * u, 7.8f * u, 13f * u)
                    cubicTo(7.8f * u, 10.8f * u, 8.8f * u, 9.4f * u, 9.8f * u, 8.2f * u)
                    cubicTo(9.9f * u, 9.9f * u, 10.6f * u, 10.8f * u, 11.2f * u, 11.2f * u)
                    cubicTo(11.1f * u, 8.4f * u, 11.5f * u, 5.4f * u, 12f * u, 3.2f * u)
                    close()
                }
                drawPath(p, color)
            }

            "sun" -> {
                drawCircle(color, radius = 4.2f * u, center = Offset(12f * u, 12f * u))
                val sw2 = 1.9f * u
                for (i in 0 until 8) {
                    val ang = Math.toRadians((i * 45).toDouble())
                    val c = Math.cos(ang).toFloat()
                    val s = Math.sin(ang).toFloat()
                    drawLine(
                        color,
                        Offset(12f * u + c * 6.6f * u, 12f * u + s * 6.6f * u),
                        Offset(12f * u + c * 9.2f * u, 12f * u + s * 9.2f * u),
                        sw2,
                        StrokeCap.Round
                    )
                }
            }

            "moon" -> {
                val p = Path().apply {
                    moveTo(15.5f * u, 3.8f * u)
                    cubicTo(10.4f * u, 4.2f * u, 7.2f * u, 8.2f * u, 7.6f * u, 12.6f * u)
                    cubicTo(8f * u, 16.8f * u, 11.4f * u, 19.8f * u, 15.6f * u, 20f * u)
                    cubicTo(17f * u, 20f * u, 18.3f * u, 19.6f * u, 19.4f * u, 18.8f * u)
                    cubicTo(14.4f * u, 18.2f * u, 11.4f * u, 14.2f * u, 12f * u, 9.6f * u)
                    cubicTo(12.4f * u, 6.8f * u, 13.6f * u, 4.8f * u, 15.5f * u, 3.8f * u)
                    close()
                }
                drawPath(p, color)
            }

            "note" -> {
                val radius = CornerRadius(3f * u, 3f * u)
                drawRoundRect(
                    color = color,
                    topLeft = Offset(5f * u, 3.5f * u),
                    size = Size(14f * u, 17f * u),
                    cornerRadius = radius,
                    style = stroke
                )
                drawLine(color, Offset(9f * u, 8.5f * u), Offset(15f * u, 8.5f * u), sw, StrokeCap.Round)
                drawLine(color, Offset(9f * u, 12.5f * u), Offset(15f * u, 12.5f * u), sw, StrokeCap.Round)
                drawLine(color, Offset(9f * u, 16.5f * u), Offset(13f * u, 16.5f * u), sw, StrokeCap.Round)
            }

            "download" -> {
                drawLine(color, Offset(12f * u, 4f * u), Offset(12f * u, 15f * u), 2f * u, StrokeCap.Round)
                val p = Path().apply {
                    moveTo(7.5f * u, 10.8f * u)
                    lineTo(12f * u, 15.2f * u)
                    lineTo(16.5f * u, 10.8f * u)
                }
                drawPath(p, color, style = stroke)
                val tray = Path().apply {
                    moveTo(4.8f * u, 15.5f * u)
                    lineTo(4.8f * u, 19.2f * u)
                    lineTo(19.2f * u, 19.2f * u)
                    lineTo(19.2f * u, 15.5f * u)
                }
                drawPath(tray, color, style = stroke)
            }

            "info" -> {
                drawCircle(color, radius = 8.8f * u, center = Offset(12f * u, 12f * u), style = stroke)
                drawCircle(color, radius = 1.2f * u, center = Offset(12f * u, 8.2f * u))
                drawLine(color, Offset(12f * u, 11f * u), Offset(12f * u, 16.4f * u), 2.2f * u, StrokeCap.Round)
            }

            "check" -> {
                val sw2 = 2.4f * u
                val p = Path().apply {
                    moveTo(5f * u, 12.5f * u)
                    lineTo(10f * u, 17.5f * u)
                    lineTo(19f * u, 7f * u)
                }
                drawPath(p, color, style = Stroke(width = sw2, cap = StrokeCap.Round, join = StrokeJoin.Round))
            }

            // 恢复 / 回滚：逆时针圆弧箭头
            "restore" -> {
                val arc = Path().apply {
                    addArc(
                        androidx.compose.ui.geometry.Rect(
                            4.6f * u, 4.6f * u, 19.4f * u, 19.4f * u
                        ),
                        startAngleDegrees = -40f,
                        sweepAngleDegrees = 270f
                    )
                }
                drawPath(arc, color, style = stroke)
                val head = Path().apply {
                    moveTo(4.2f * u, 7.4f * u)
                    lineTo(4.2f * u, 2.4f * u)
                    lineTo(9.2f * u, 4.6f * u)
                }
                drawPath(
                    head, color,
                    style = Stroke(width = 2f * u, cap = StrokeCap.Round, join = StrokeJoin.Round)
                )
            }
        }
    }
}
