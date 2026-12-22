package com.deerly.app.ui.components

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.TextUnit
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.deerly.app.data.palette
import com.deerly.app.ui.theme.DeerColors
import com.deerly.app.ui.theme.accentColor
import com.deerly.app.ui.theme.accentDeepColor
import com.deerly.app.ui.theme.accentInkColor
import com.deerly.app.ui.theme.accentSoftColor
import com.deerly.app.ui.theme.hexColor
import com.deerly.app.ui.theme.rgbaColor
import com.deerly.app.ui.uiRev

private val EaseOut = CubicBezierEasing(0.0f, 0.0f, 0.58f, 1.0f)
private val EaseSpring = CubicBezierEasing(0.3f, 1.4f, 0.5f, 1.0f)

// ---------- 鹿标（渐变圆角方块 + 「鹿」） ----------

@Composable
fun DeerMark(sz: Dp, radius: Dp, fs: TextUnit, bottom: Dp = 0.dp) {
    val rev = uiRev
    val p = remember(rev) { palette() }
    val shape = RoundedCornerShape(radius)
    Box(
        modifier = Modifier
            .padding(bottom = bottom)
            .size(sz)
            .shadow(
                16.dp, shape, clip = false,
                ambientColor = Color.Black.copy(alpha = 0.7f),
                spotColor = Color.Black.copy(alpha = 0.7f)
            )
            .clip(shape)
            .background(
                Brush.linearGradient(
                    0f to hexColor(p.l4),
                    0.34f to hexColor(p.l3),
                    0.68f to hexColor(p.l2),
                    1f to hexColor(p.l1),
                    start = Offset.Zero,
                    end = Offset.Infinite
                ),
                shape
            )
            .border(1.dp, Color.White.copy(alpha = 0.16f), shape),
        contentAlignment = Alignment.Center
    ) {
        Text("鹿", color = Color.White, fontSize = fs, fontWeight = FontWeight.ExtraBold)
    }
}

// ---------- 矢量图标（不依赖扩展图标包） ----------

@Composable
fun BackspaceIcon(color: Color, sz: Dp) {
    Canvas(Modifier.size(sz)) {
        val w = size.width
        val h = size.height
        val sw = (w * 0.085f).coerceAtLeast(1.4f)
        val p = Path().apply {
            moveTo(w * 0.32f, h * 0.14f)
            lineTo(w * 0.88f, h * 0.14f)
            quadraticTo(w * 0.96f, h * 0.14f, w * 0.96f, h * 0.25f)
            lineTo(w * 0.96f, h * 0.75f)
            quadraticTo(w * 0.96f, h * 0.86f, w * 0.88f, h * 0.86f)
            lineTo(w * 0.32f, h * 0.86f)
            lineTo(w * 0.06f, h * 0.5f)
            close()
        }
        drawPath(p, color, style = Stroke(width = sw, join = StrokeJoin.Round, cap = StrokeCap.Round))
        val x1 = w * 0.43f
        val x2 = w * 0.71f
        val y1 = h * 0.34f
        val y2 = h * 0.66f
        drawLine(color, Offset(x1, y1), Offset(x2, y2), strokeWidth = sw, cap = StrokeCap.Round)
        drawLine(color, Offset(x2, y1), Offset(x1, y2), strokeWidth = sw, cap = StrokeCap.Round)
    }
}

@Composable
fun FingerprintIcon(color: Color, sz: Dp) {
    Canvas(Modifier.size(sz)) {
        val w = size.width
        val h = size.height
        val sw = w * 0.072f
        val stroke = Stroke(width = sw, cap = StrokeCap.Round)
        val cx = w * 0.5f
        val cy = h * 0.52f
        fun arc(r: Float, start: Float, sweep: Float) {
            drawArc(
                color = color,
                startAngle = start,
                sweepAngle = sweep,
                useCenter = false,
                topLeft = Offset(cx - r, cy - r),
                size = Size(r * 2f, r * 2f),
                style = stroke
            )
        }
        arc(w * 0.40f, 188f, 164f)
        arc(w * 0.30f, 196f, 150f)
        arc(w * 0.20f, 205f, 130f)
        arc(w * 0.10f, 215f, 110f)
        // 底部两条指纹纹路
        drawArc(
            color = color,
            startAngle = 80f,
            sweepAngle = 70f,
            useCenter = false,
            topLeft = Offset(cx - w * 0.20f, cy - w * 0.20f + h * 0.10f),
            size = Size(w * 0.40f, w * 0.40f),
            style = stroke
        )
    }
}

// ---------- PIN 圆点 ----------

@Composable
fun PinDots(count: Int, error: Boolean, total: Int = 4) {
    val shake = remember { Animatable(0f) }
    LaunchedEffect(error) {
        if (!error) return@LaunchedEffect
        val ease = CubicBezierEasing(0.42f, 0f, 0.58f, 1f)
        shake.snapTo(0f)
        shake.animateTo(-7f, tween(90, easing = ease))
        shake.animateTo(7f, tween(180, easing = ease))
        shake.animateTo(0f, tween(90, easing = ease))
    }
    Row(
        modifier = Modifier
            .width(if (total == 4) 152.dp else (total * 13 + (total - 1) * 16).dp)
            .padding(top = 8.dp, bottom = 26.dp)
            .graphicsLayer { translationX = shake.value.dp.toPx() },
        horizontalArrangement = Arrangement.spacedBy(16.dp, Alignment.CenterHorizontally),
        verticalAlignment = Alignment.CenterVertically
    ) {
        for (i in 0 until total) {
            val on = i < count
            Box(
                Modifier
                    .size(13.dp)
                    .drawBehind {
                        val c = center
                        if (on) {
                            drawCircle(accentColor(0.14f), radius = 10.5.dp.toPx(), center = c)
                            drawCircle(accentColor(0.22f), radius = 8.5.dp.toPx(), center = c)
                        }
                        drawCircle(
                            if (on) accentColor() else Color.White.copy(alpha = 0.18f),
                            radius = 6.5.dp.toPx(),
                            center = c
                        )
                    }
            )
        }
    }
}

// ---------- 数字键盘键 ----------

@Composable
fun PadKey(k: String, ghost: Boolean = false, sz: Dp = 72.dp, onTap: (String) -> Unit) {
    val interaction = remember { MutableInteractionSource() }
    val pressed by interaction.collectIsPressedAsState()
    val scale by animateFloatAsState(
        targetValue = if (pressed) 0.93f else 1f,
        animationSpec = tween(90, easing = EaseOut),
        label = "padScale"
    )
    val bg = if (ghost) {
        Color.White.copy(alpha = if (pressed) 0.14f else 0.04f)
    } else {
        Color.White.copy(alpha = if (pressed) 0.24f else 0.10f)
    }
    val shape = CircleShape
    Box(
        modifier = Modifier
            .size(sz)
            .graphicsLayer {
                scaleX = scale
                scaleY = scale
            }
            .then(
                if (ghost) Modifier else Modifier.shadow(
                    14.dp, shape, clip = false,
                    ambientColor = Color.Black.copy(alpha = 0.42f),
                    spotColor = Color.Black.copy(alpha = 0.42f)
                )
            )
            .clip(shape)
            .background(bg, shape)
            .then(
                if (ghost) Modifier else Modifier.drawBehind {
                    val w = 1.dp.toPx()
                    drawRoundRect(
                        brush = Brush.verticalGradient(
                            listOf(
                                Color.White.copy(alpha = 0.22f),
                                Color.White.copy(alpha = 0.09f),
                                Color.White.copy(alpha = 0.07f)
                            )
                        ),
                        topLeft = Offset(w / 2f, w / 2f),
                        size = Size(size.width - w, size.height - w),
                        cornerRadius = CornerRadius(size.minDimension / 2f, size.minDimension / 2f),
                        style = Stroke(w)
                    )
                }
            )
            .clickable(interactionSource = interaction, indication = null) { onTap(k) },
        contentAlignment = Alignment.Center
    ) {
        if (ghost) {
            BackspaceIcon(DeerColors.Txt2, 18.dp)
        } else {
            Text(k, color = Color.White, fontSize = 27.sp, fontWeight = FontWeight.Medium)
        }
    }
}

private val PIN_ROWS: List<List<String>> = listOf(
    listOf("1", "2", "3"),
    listOf("4", "5", "6"),
    listOf("7", "8", "9"),
    listOf("", "0", "⌫")
)

@Composable
fun PinPad(padW: Dp, onKey: (String) -> Unit) {
    val ksValue = (((padW.value - 20f) / 3f) * 100f).toInt() / 100f
    val keySize = ksValue.dp
    Column(
        modifier = Modifier.width(padW),
        verticalArrangement = Arrangement.spacedBy(10.dp)
    ) {
        for (row in PIN_ROWS) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(10.dp)
            ) {
                for (k in row) {
                    if (k.isEmpty()) {
                        Box(Modifier.size(keySize))
                    } else {
                        PadKey(k = k, ghost = k == "⌫", sz = keySize, onTap = onKey)
                    }
                }
            }
        }
    }
}

// ---------- 主按钮 ----------

@Composable
fun AmberBtn(label: String, modifier: Modifier = Modifier, onTap: () -> Unit) {
    val interaction = remember { MutableInteractionSource() }
    val pressed by interaction.collectIsPressedAsState()
    val scale by animateFloatAsState(
        targetValue = if (pressed) 0.965f else 1f,
        animationSpec = tween(160, easing = EaseSpring),
        label = "amberScale"
    )
    val alpha by animateFloatAsState(
        targetValue = if (pressed) 0.94f else 1f,
        animationSpec = tween(160),
        label = "amberAlpha"
    )
    val shape = RoundedCornerShape(16.dp)
    Box(
        modifier = modifier
            .fillMaxWidth()
            .height(54.dp)
            .graphicsLayer {
                scaleX = scale
                scaleY = scale
                this.alpha = alpha
            }
            .shadow(
                if (pressed) 20.dp else 26.dp, shape, clip = false,
                ambientColor = accentColor(0.46f),
                spotColor = accentColor(0.46f)
            )
            .clip(shape)
            .background(
                Brush.linearGradient(
                    0f to accentSoftColor(),
                    0.62f to accentColor(),
                    1f to accentDeepColor(),
                    start = Offset.Zero,
                    end = Offset.Infinite
                ),
                shape
            )
            .clickable(interactionSource = interaction, indication = null, onClick = onTap),
        contentAlignment = Alignment.Center
    ) {
        Text(
            text = label,
            color = Color.White,
            fontSize = 15.5.sp,
            fontWeight = FontWeight.Bold,
            letterSpacing = 0.15.sp
        )
    }
}

// ---------- 计算器按键 ----------

@Composable
fun CalcKey(k: String, pill: Boolean = false, sz: Dp = 80.dp, kind: String = "num", onTap: () -> Unit) {
    val interaction = remember { MutableInteractionSource() }
    val pressed by interaction.collectIsPressedAsState()
    val scale by animateFloatAsState(
        targetValue = if (pressed) 0.92f else 1f,
        animationSpec = tween(90, easing = EaseOut),
        label = "calcScale"
    )
    val w = if (pill) sz * 2 + 12.dp else sz
    val shape = CircleShape
    val colors: List<Pair<Float, Color>> = when (kind) {
        "fn" -> listOf(0f to Color(0xFFA5A5AA), 1f to Color(0xFFA5A5AA))
        "eq" -> listOf(0f to Color(0xFFFFC04A), 1f to Color(0xFFFF9500))
        "op" -> listOf(0f to Color(0xFFFFB340), 1f to Color(0xFFFF9F0A))
        else -> listOf(0f to Color.White.copy(alpha = 0.11f), 1f to Color.White.copy(alpha = 0.11f))
    }
    val shadowColor: Color = when (kind) {
        "op" -> rgbaColor(255, 159, 10, 0.55f)
        "eq" -> rgbaColor(255, 159, 10, 0.70f)
        else -> Color.Black.copy(alpha = 0.55f)
    }
    val textColor = if (kind == "fn") Color(0xFF0A0A0A) else Color.White
    val textSize = when (kind) {
        "fn" -> 22.sp
        "op", "eq" -> 28.sp
        else -> 26.sp
    }
    val weight = if (kind == "op" || kind == "eq") FontWeight.Bold else FontWeight.Medium

    Box(
        modifier = Modifier
            .width(w)
            .height(sz)
            .graphicsLayer {
                scaleX = scale
                scaleY = scale
            }
            .shadow(10.dp, shape, clip = false, ambientColor = shadowColor, spotColor = shadowColor)
            .clip(shape)
            .background(
                Brush.linearGradient(
                    *colors.toTypedArray(),
                    start = Offset.Zero,
                    end = Offset.Infinite
                ),
                shape
            )
            .then(
                if (kind == "num") Modifier.border(1.dp, Color.White.copy(alpha = 0.07f), shape)
                else Modifier
            )
            .then(
                if (pressed && kind != "fn") Modifier.background(Color.White.copy(alpha = 0.12f), shape)
                else if (pressed) Modifier.background(Color.White.copy(alpha = 0.10f), shape)
                else Modifier
            )
            .clickable(interactionSource = interaction, indication = null, onClick = onTap),
        contentAlignment = if (pill) Alignment.CenterStart else Alignment.Center
    ) {
        val contentModifier = if (pill) Modifier.padding(start = 28.dp) else Modifier
        Box(contentModifier, contentAlignment = Alignment.Center) {
            if (k == "⌫") {
                BackspaceIcon(Color(0xFF0A0A0A), 27.dp)
            } else if (kind == "op" && k == "+") {
                Text("+", color = textColor, fontSize = 29.sp, fontWeight = FontWeight.Medium)
            } else if (kind == "op" && k == "−") {
                Text("−", color = textColor, fontSize = 29.sp, fontWeight = FontWeight.Medium)
            } else if (kind == "op" && k == "×") {
                Text("×", color = textColor, fontSize = 29.sp, fontWeight = FontWeight.Medium)
            } else if (kind == "eq") {
                Text("=", color = textColor, fontSize = 30.sp, fontWeight = FontWeight.Medium)
            } else {
                Text(k, color = textColor, fontSize = textSize, fontWeight = weight)
            }
        }
    }
}
