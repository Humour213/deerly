package com.deerly.app.ui.components

import androidx.compose.animation.core.animate
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.spring
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.gestures.awaitEachGesture
import androidx.compose.foundation.gestures.awaitFirstDown
import androidx.compose.foundation.gestures.drag
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.onSizeChanged
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.IntOffset
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.deerly.app.platform.LocalUi
import com.deerly.app.ui.theme.DeerColors
import com.deerly.app.ui.theme.accentColor
import com.deerly.app.ui.theme.accentInkColor
import kotlin.math.roundToInt
import kotlinx.coroutines.launch

/**
 * 档位滑条：按住滑钮放大、拖动带阻尼、松手弹簧吸附到档位。
 * 对应鸿蒙 Bits.ets 的 PickSlider；记录半窗的心情档位与涂装页的显示模式共用。
 */
@Composable
fun PickSlider(
    labels: List<String>,
    value: Int,
    modifier: Modifier = Modifier,
    pillW: Dp = 54.dp,
    showStops: Boolean = false,
    hintLeft: String = "",
    hintRight: String = "",
    onPick: (Int) -> Unit = {}
) {
    val n = labels.size.coerceAtLeast(2)
    val span = (n - 1).toFloat()
    val density = LocalDensity.current
    val trackY = with(density) { 18.dp.toPx() }
    val knobY = with(density) { 11.dp.toPx() }
    val pillWPx = with(density) { pillW.toPx() }
    val tickInset = with(density) { 3.dp.toPx() }
    val knobWPx = with(density) { 38.dp.toPx() }
    val labelWPx = with(density) { 56.dp.toPx() }
    var boxW by remember { mutableIntStateOf(0) }
    val first = value.coerceIn(0, n - 1)
    var posF by remember { mutableFloatStateOf(first / span) }
    var cur by remember { mutableIntStateOf(first) }
    var pressed by remember { mutableStateOf(false) }
    val scope = rememberCoroutineScope()
    val ui = LocalUi.current
    val curPick by rememberUpdatedState(onPick)
    val knobScale = animateFloatAsState(
        targetValue = if (pressed) 1.18f else 1f,
        animationSpec = spring(dampingRatio = 0.34f, stiffness = 520f),
        label = "pickKnob"
    )
    // 统一以「中心线」布局：滑钮、上方文字胶囊与下方档位标签共用同一组中心坐标，
    // 左右两端不再各自贴边裁切（旧实现滑钮按 19dp 内缩、胶囊 / 标签按自身半宽裁切，首尾两档会互相错位）。
    val sidePadPx = maxOf(pillWPx, labelWPx) / 2f
    val trackPx = (boxW - sidePadPx * 2).coerceAtLeast(0f)
    fun centerAt(f: Float): Float = sidePadPx + f * trackPx
    // 顶部文字胶囊 / 滑钮 / 进度条的逐帧位置全部放到布局 / 绘制阶段读取 posF（offset / graphicsLayer / drawBehind），
    // 拖动与松手弹簧过程中不再每帧重组整个滑条（只有跨过档位、文字变化时才重组）。
    fun pillLeftAt(f: Float): Float = (centerAt(f) - pillWPx / 2f).coerceIn(0f, (boxW - pillWPx).coerceAtLeast(0f))

    // 外部改了档位（例如数据刷新后）时，滑钮弹簧跟到新档位。
    LaunchedEffect(value) {
        if (pressed) return@LaunchedEffect
        val v = value.coerceIn(0, n - 1)
        if (v != cur) {
            cur = v
            animate(posF, v / span, animationSpec = spring(dampingRatio = 0.46f, stiffness = 420f)) { f, _ -> posF = f }
        }
    }

    Column(modifier.fillMaxWidth()) {
        Box(Modifier.fillMaxWidth().height(22.dp)) {
            Box(
                modifier = Modifier
                    .offset { IntOffset(pillLeftAt(posF).roundToInt(), 0) }
                    .width(pillW)
                    .height(22.dp)
                    .clip(RoundedCornerShape(999.dp))
                    .background(accentColor(0.16f))
                    .border(1.dp, accentColor(0.30f), RoundedCornerShape(999.dp)),
                contentAlignment = Alignment.Center
            ) {
                Text(
                    text = labels.getOrElse(cur) { "" },
                    color = accentInkColor(),
                    fontSize = 11.sp,
                    fontWeight = FontWeight.Bold,
                    letterSpacing = 0.8.sp,
                    maxLines = 1
                )
            }
        }
        Spacer(Modifier.height(16.dp))
        Box(
            modifier = Modifier
                .fillMaxWidth()
                .height(44.dp)
                .onSizeChanged { boxW = it.width }
                .pointerInput(trackPx, n) {
                    awaitEachGesture {
                        val down = awaitFirstDown(requireUnconsumed = false)
                        pressed = true
                        var last = cur
                        fun feed(x: Float) {
                            if (trackPx <= 0f) return
                            val target = ((x - sidePadPx) / trackPx).coerceIn(0f, 1f)
                            posF += (target - posF) * 0.38f
                            val i = (target * span).roundToInt().coerceIn(0, n - 1)
                            if (i != last) {
                                last = i
                                cur = i
                                ui.haptic("select")
                                curPick(i)
                            }
                        }
                        feed(down.position.x)
                        drag(down.id) { change ->
                            change.consume()
                            feed(change.position.x)
                        }
                        pressed = false
                        val targetF = last / span
                        scope.launch {
                            animate(
                                posF,
                                targetF,
                                animationSpec = spring(dampingRatio = 0.44f, stiffness = 420f)
                            ) { v, _ -> posF = v }
                        }
                    }
                }
        ) {
            Box(
                Modifier
                    .offset { IntOffset(sidePadPx.roundToInt(), trackY.roundToInt()) }
                    .width(with(density) { trackPx.toDp() })
                    .height(8.dp)
                    .clip(RoundedCornerShape(999.dp))
                    .background(DeerColors.overlay(0.10f))
            )
            // 进度条固定占满轨道宽度，实际填充长度在 drawBehind 里按 posF 画：
            // 拖动 / 回弹只重绘，不触发重新测量布局。
            Box(
                Modifier
                    .offset { IntOffset(sidePadPx.roundToInt(), trackY.roundToInt()) }
                    .width(with(density) { trackPx.toDp() })
                    .height(8.dp)
                    .drawBehind {
                        val w = trackPx * posF
                        if (w > 0.5f) {
                            drawRoundRect(
                                brush = Brush.horizontalGradient(
                                    colors = listOf(accentColor(0.28f), accentColor()),
                                    startX = 0f,
                                    endX = trackPx.coerceAtLeast(1f)
                                ),
                                size = Size(w.coerceAtMost(size.width), size.height),
                                cornerRadius = CornerRadius(size.height / 2f)
                            )
                        }
                    }
            )
            for (i in 0 until n) {
                val cx = when (i) {
                    0 -> tickInset
                    n - 1 -> trackPx - tickInset
                    else -> trackPx * i / span
                }
                Box(
                    Modifier
                        .offset {
                            IntOffset(
                                (sidePadPx + cx).roundToInt() - 2.dp.roundToPx(),
                                trackY.roundToInt() + 2.dp.roundToPx()
                            )
                        }
                        .size(4.dp)
                        .background(Color.Black.copy(alpha = 0.28f), CircleShape)
                )
            }
            Box(
                Modifier
                    .offset { IntOffset((centerAt(posF) - knobWPx / 2f).roundToInt(), knobY.roundToInt()) }
                    .width(38.dp)
                    .height(22.dp)
                    .graphicsLayer {
                        scaleX = knobScale.value
                        scaleY = knobScale.value
                    }
                    .shadow(
                        14.dp, RoundedCornerShape(999.dp), clip = false,
                        ambientColor = accentColor(0.45f),
                        spotColor = accentColor(0.45f)
                    )
                    .clip(RoundedCornerShape(999.dp))
                    .background(Color.White)
            )
        }
        if (showStops) {
            Box(Modifier.fillMaxWidth().padding(top = 8.dp).height(18.dp)) {
                val labelW = 56.dp
                for (i in 0 until n) {
                    val cx = centerAt(i / span)
                    val left = (cx - labelWPx / 2f).coerceIn(0f, (boxW - labelWPx).coerceAtLeast(0f))
                    Text(
                        text = labels.getOrElse(i) { "" },
                        color = if (i == cur) accentInkColor() else DeerColors.Txt2,
                        fontSize = 12.sp,
                        letterSpacing = 0.4.sp,
                        textAlign = TextAlign.Center,
                        maxLines = 1,
                        modifier = Modifier
                            .offset { IntOffset(left.roundToInt(), 0) }
                            .width(labelW)
                    )
                }
            }
        } else if (hintLeft.isNotEmpty() || hintRight.isNotEmpty()) {
            Row(Modifier.fillMaxWidth().padding(top = 8.dp, start = 2.dp, end = 2.dp)) {
                Text(text = hintLeft, color = DeerColors.Txt2, fontSize = 12.sp, letterSpacing = 0.7.sp)
                Spacer(Modifier.weight(1f))
                Text(text = hintRight, color = accentInkColor(), fontSize = 12.sp, letterSpacing = 0.7.sp)
            }
        }
    }
}
