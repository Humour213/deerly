package com.deerly.app.ui.components

import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.Indication
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.gestures.detectTapGestures
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.PressInteraction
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
import androidx.compose.runtime.State
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.draw.drawWithCache
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.onClick
import androidx.compose.ui.semantics.role
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.graphics.nativeCanvas
import androidx.compose.ui.graphics.toArgb
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.TextUnit
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.deerly.app.R
import com.deerly.app.data.palette
import com.deerly.app.ui.theme.DeerColors
import com.deerly.app.ui.theme.accentColor
import com.deerly.app.ui.theme.accentDeepColor
import com.deerly.app.ui.theme.accentSoftColor
import com.deerly.app.ui.theme.dayMode
import com.deerly.app.ui.theme.rgbaColor
import com.deerly.app.ui.uiRev
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.delay

private val EaseOut = CubicBezierEasing(0.0f, 0.0f, 0.58f, 1.0f)
private val EaseSpring = CubicBezierEasing(0.3f, 1.4f, 0.5f, 1.0f)

/**
 * 统一按压反馈：按下后极短缓出放大到位（70ms EaseOut，前段很快，60ms 的短按也能看到放大过程，
 * 又不会像 snapTo 那样硬跳一下）；松手后先弹到更大一点并短暂停留，再带一点欠阻尼回落，
 * 即使点击后马上打开半窗 / 切页也看得到「弹起」。小控件幅度略大，视觉增量接近（对应鸿蒙 pressScale / pressCurve）。
 *
 * 返回 State 而不是 Float：调用方在 graphicsLayer { scaleX = s.value } 里读，
 * 动画每一帧只更新绘制层属性（对应鸿蒙 .scale(pressScale(...)).animation(curve) 的声明式动画），
 * 不触发组合 / 重组 / 重新布局——这是安卓端按压与弹窗动画不再掉帧的关键。
 */
@Composable
fun pressScale(pressed: Boolean, small: Boolean = false, bounce: Boolean = true): State<Float> {
    val k = if (small) 1.08f else 1.05f
    // 松手瞬间的峰值：比按下更大一点，形成「弹起」的点击感。bounce=false 时不做过冲（首页瓷砖：过冲会超出画布）。
    val pop = if (small) 1.15f else 1.095f
    val s = remember { Animatable(1f) }
    val wasDown = remember { BooleanArray(1) }
    LaunchedEffect(pressed, bounce) {
        if (pressed) {
            wasDown[0] = true
            // 极短缓出放大：按下即开始，短按也能在按下时看到连续的放大过程。
            s.animateTo(k, tween(70, easing = EaseOut))
        } else if (wasDown[0]) {
            wasDown[0] = false
            if (bounce) {
                // 松手弹起：60ms 内冲到峰值，停留一段时间保证可见，再带一点回弹回落。
                s.animateTo(pop, tween(60, easing = EaseOut))
                delay(90)
                s.animateTo(1f, spring(dampingRatio = 0.42f, stiffness = 430f))
            } else {
                // 不过冲：直接从按下尺寸弹簧回落（被滚动取消时也不会突然变大超出画布）。
                s.animateTo(1f, spring(dampingRatio = 0.55f, stiffness = 430f))
            }
        }
    }
    return remember { s.asState() }
}

/**
 * 按压变色反馈（信息行 / 日志卡片等只变色不缩放的控件）：
 * 按下很快变到按压色；松手后先保留一小段按压色再缓慢淡出，短按也有明显的按压痕迹、不会一闪而过。
 * 返回 State<Color>：配合 pressTintBg 在绘制阶段读取，变色动画不触发重组。
 */
@Composable
fun pressTint(pressed: Boolean, on: Color, off: Color): State<Color> {
    var held by remember { mutableStateOf(false) }
    val wasDown = remember { BooleanArray(1) }
    LaunchedEffect(pressed) {
        if (pressed) {
            wasDown[0] = true
            held = true
        } else if (wasDown[0]) {
            wasDown[0] = false
            delay(110)
            held = false
        }
    }
    return animateColorAsState(
        targetValue = if (pressed || held) on else off,
        animationSpec = tween(if (pressed) 35 else 180, easing = EaseOut),
        label = "pressTint"
    )
}

/**
 * 圆角背景色直接跟 State<Color> 走：在 drawBehind（绘制阶段）里读 .value，
 * 配合 pressTint / animateColorAsState 让按压变色只重绘、不重组整行内容。
 */
fun Modifier.pressTintBg(color: State<Color>, radius: Dp): Modifier = drawBehind {
    drawRoundRect(color = color.value, cornerRadius = CornerRadius(radius.toPx(), radius.toPx()))
}


/**
 * 带即时按压反馈的点按（行为对齐路线页右下角 ＋ 与鸿蒙 onTouch）：
 * - Compose 的 clickable 在可滚动容器里（首页 / 日志 / 我的 / 半窗内容等）会把 PressInteraction 延迟
 *   getTapIndicationDelay()（约 100ms）才发出，导致短按按钮时缩放 / 变色还没出现就松手直接打开了；
 * - 这里直接用 detectTapGestures：手指按下的瞬间就发 PressInteraction（pressScale / pressTint 立刻生效），
 *   抬手时发 Release，被滚动 / 拖动取消时发 Cancel；点击回调与无障碍语义（role / onClick）自己补上，
 *   因此不受可滚动容器影响，和不在滚动容器里的 ＋ 按钮完全一致。
 */
@Composable
fun Modifier.pressClickable(
    interactionSource: MutableInteractionSource,
    indication: Indication? = null,
    enabled: Boolean = true,
    onClickLabel: String? = null,
    role: Role? = null,
    onClick: () -> Unit
): Modifier {
    val latestEnabled by rememberUpdatedState(enabled)
    val latestOnClick by rememberUpdatedState(onClick)
    return this
        .semantics {
            if (enabled) {
                onClick(label = onClickLabel ?: "", action = { latestOnClick(); true })
                if (role != null) this.role = role
            }
        }
        .pointerInput(enabled, interactionSource) {
            if (!enabled) return@pointerInput
            detectTapGestures(
                onPress = { offset ->
                    val press = PressInteraction.Press(offset)
                    interactionSource.tryEmit(press)
                    val released = try {
                        tryAwaitRelease()
                    } catch (e: CancellationException) {
                        interactionSource.tryEmit(PressInteraction.Cancel(press))
                        throw e
                    }
                    interactionSource.tryEmit(
                        if (released) PressInteraction.Release(press) else PressInteraction.Cancel(press)
                    )
                },
                onTap = {
                    if (latestEnabled) latestOnClick()
                }
            )
        }
}

// ---------- 成就图标映射（成就弹层与成就横幅共用） ----------

fun achIcon(icon: String): String = when (icon) {
    "plane" -> "plane"
    "flame" -> "flame"
    "sun" -> "sun"
    "moon" -> "moon"
    "note" -> "note"
    "compass" -> "compass"
    "pic" -> "picture"
    "clock" -> "clock"
    "star" -> "star"
    "trash" -> "trash"
    "leaf" -> "leaf"
    else -> "calendar"
}

// ---------- 鹿标（新应用图标：米白圆角底 + 居中鹿头） ----------

@Composable
fun DeerMark(sz: Dp, radius: Dp, fs: TextUnit, bottom: Dp = 0.dp) {
    val shape = RoundedCornerShape(radius)
    Image(
        // 用独立的 drawable 资源：R.mipmap.ic_launcher 在 API 26+ 会解析成自适应图标 XML，painterResource 无法加载。
        painter = painterResource(R.drawable.deer_mark),
        contentDescription = null,
        modifier = Modifier
            .padding(bottom = bottom)
            .size(sz)
            .shadow(
                16.dp, shape, clip = false,
                ambientColor = DeerColors.shadow(0.7f),
                spotColor = DeerColors.shadow(0.7f)
            )
            .clip(shape)
    )
}

/**
 * 等级鹿头插画（透明底，lv01..lv11 越界自动夹取）：
 * 白天用深墨鹿（d），黑夜用米白鹿（n），叠在主题 art 渐变上。
 */
private val LEVEL_ART_DAY = intArrayOf(
    R.drawable.lv01d, R.drawable.lv02d, R.drawable.lv03d, R.drawable.lv04d,
    R.drawable.lv05d, R.drawable.lv06d, R.drawable.lv07d, R.drawable.lv08d,
    R.drawable.lv09d, R.drawable.lv10d, R.drawable.lv11d
)

private val LEVEL_ART_NIGHT = intArrayOf(
    R.drawable.lv01n, R.drawable.lv02n, R.drawable.lv03n, R.drawable.lv04n,
    R.drawable.lv05n, R.drawable.lv06n, R.drawable.lv07n, R.drawable.lv08n,
    R.drawable.lv09n, R.drawable.lv10n, R.drawable.lv11n
)

fun levelArtRes(level: Int, day: Boolean): Int {
    val arr = if (day) LEVEL_ART_DAY else LEVEL_ART_NIGHT
    return arr[(level - 1).coerceIn(0, arr.size - 1)]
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

/**
 * 手绘柔和按键投影：Modifier.shadow 走 RenderNode 阴影，圆 / 胶囊轮廓会被多边形近似，
 * 而口令键与计算器键的键面是低透明度玻璃底，阴影的多边形轮廓会透出来在键面中央露出八边形暗块。
 * 这里改用 Skia BlurMaskFilter 直接画模糊圆角矩形，轮廓连续，也不会在键面内出现折线色块。
 */
private fun Modifier.glassKeyShadow(color: Color, radius: Dp, blur: Dp, offsetY: Dp): Modifier =
    drawWithCache {
        val paint = android.graphics.Paint(android.graphics.Paint.ANTI_ALIAS_FLAG).apply {
            this.color = color.toArgb()
            maskFilter = android.graphics.BlurMaskFilter(blur.toPx(), android.graphics.BlurMaskFilter.Blur.NORMAL)
        }
        val r = radius.toPx()
        val dy = offsetY.toPx()
        onDrawBehind {
            drawContext.canvas.nativeCanvas.drawRoundRect(
                0f, dy, size.width, size.height + dy, r, r, paint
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
            val pop = animateFloatAsState(
                targetValue = if (on) 1f else 0f,
                animationSpec = tween(180, easing = EaseOut),
                label = "pinDotPop"
            )
            Box(
                Modifier
                    .size(13.dp)
                    .drawBehind {
                        val c = center
                        val k = pop.value
                        if (k > 0.001f) {
                            drawCircle(accentColor(0.14f * k), radius = (6.5f + 4f * k).dp.toPx(), center = c)
                            drawCircle(accentColor(0.22f * k), radius = (6.5f + 2f * k).dp.toPx(), center = c)
                        }
                        drawCircle(
                            if (on) accentColor() else DeerColors.overlay(0.18f),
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
    val scale = pressScale(pressed)
    val bg = if (ghost) {
        DeerColors.overlay(if (pressed) 0.14f else 0.04f)
    } else {
        DeerColors.overlay(if (pressed) 0.24f else 0.10f)
    }
    val shape = CircleShape
    Box(
        modifier = Modifier
            .size(sz)
            .graphicsLayer {
                scaleX = scale.value
                scaleY = scale.value
            }
            .then(
                if (ghost) Modifier else Modifier.glassKeyShadow(
                    color = DeerColors.shadow(0.42f),
                    radius = sz / 2,
                    blur = 12.dp,
                    offsetY = 3.dp
                )
            )
            .clip(shape)
            .background(bg, shape)
            .then(
                if (ghost) Modifier else Modifier.drawBehind {
                    // 沿正圆描一圈上亮下暗的细边：用 drawCircle + 半径减半个描边宽度，
                    // 圆角半径不会超出路径尺寸（旧实现 drawRoundRect 的圆角半径取整键一半，
                    // 与内缩后的尺寸不匹配，浅色下会露出多边形描边块）。
                    val w = 1.dp.toPx()
                    drawCircle(
                        brush = Brush.verticalGradient(
                            colors = listOf(
                                DeerColors.overlay(0.22f),
                                DeerColors.overlay(0.09f),
                                DeerColors.overlay(0.07f)
                            ),
                            startY = 0f,
                            endY = size.height
                        ),
                        radius = size.minDimension / 2f - w / 2f,
                        center = center,
                        style = Stroke(w)
                    )
                }
            )
            .pressClickable(interactionSource = interaction, indication = null) { onTap(k) },
        contentAlignment = Alignment.Center
    ) {
        if (ghost) {
            BackspaceIcon(DeerColors.Txt2, 18.dp)
        } else {
            Text(k, color = DeerColors.White, fontSize = 27.sp, fontWeight = FontWeight.Medium)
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
    val scale = pressScale(pressed)
    val shape = RoundedCornerShape(16.dp)
    Box(
        modifier = modifier
            .fillMaxWidth()
            .height(54.dp)
            .graphicsLayer {
                scaleX = scale.value
                scaleY = scale.value
            }
            .shadow(
                if (pressed) 34.dp else 26.dp, shape, clip = false,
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
            .pressClickable(interactionSource = interaction, indication = null, onClick = onTap),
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
    val scale = pressScale(pressed)
    val w = if (pill) sz * 2 + 12.dp else sz
    val shape = CircleShape
    val colors: List<Pair<Float, Color>> = when (kind) {
        "fn" -> listOf(0f to Color(0xFFA5A5AA), 1f to Color(0xFFA5A5AA))
        "eq" -> listOf(0f to Color(0xFFFFC04A), 1f to Color(0xFFFF9500))
        "op" -> listOf(0f to Color(0xFFFFB340), 1f to Color(0xFFFF9F0A))
        else -> listOf(0f to DeerColors.overlay(0.11f), 1f to DeerColors.overlay(0.11f))
    }
    val shadowColor: Color = when (kind) {
        "op" -> rgbaColor(255, 159, 10, 0.55f)
        "eq" -> rgbaColor(255, 159, 10, 0.70f)
        else -> DeerColors.shadow(0.55f)
    }
    val textColor = if (kind == "fn") Color(0xFF0A0A0A) else DeerColors.White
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
                scaleX = scale.value
                scaleY = scale.value
            }
            .glassKeyShadow(color = shadowColor, radius = sz / 2, blur = 10.dp, offsetY = 2.dp)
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
                if (kind == "num") Modifier.border(1.dp, DeerColors.overlay(0.07f), shape)
                else Modifier
            )
            .then(
                if (pressed && kind != "fn") Modifier.background(DeerColors.overlay(0.12f), shape)
                else if (pressed) Modifier.background(DeerColors.overlay(0.10f), shape)
                else Modifier
            )
            .pressClickable(interactionSource = interaction, indication = null, onClick = onTap),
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
