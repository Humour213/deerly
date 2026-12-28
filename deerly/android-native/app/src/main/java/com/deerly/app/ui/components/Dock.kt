package com.deerly.app.ui.components

import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.gestures.awaitEachGesture
import androidx.compose.foundation.gestures.awaitFirstDown
import androidx.compose.foundation.gestures.drag
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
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
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.deerly.app.ui.theme.DeerColors
import com.deerly.app.ui.theme.accentColor
import com.deerly.app.ui.theme.accentInkColor
import com.deerly.app.ui.theme.dayMode
import com.deerly.app.ui.theme.rgbaColor
import com.deerly.app.ui.uiRev
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlin.math.abs
import kotlin.math.roundToInt

private val EaseOut = CubicBezierEasing(0f, 0f, 0.58f, 1f)

private val DOCK_SHAPE = RoundedCornerShape(31.dp)
private val DOCK_TAB_SHAPE = RoundedCornerShape(26.dp)

/** 选中滑块在 tab 间滑动 / 松手归位时的弹簧：低阻尼带来一点过冲，形成果冻回弹的 q 弹手感。 */
private const val DOCK_SLIDER_DAMPING = 0.48f
private const val DOCK_SLIDER_STIFFNESS = 360f

private const val DOCK_PAD_DP = 6
private const val DOCK_GAP_DP = 2

private val DOCK_TABS: List<Pair<String, String>> = listOf(
    "home" to "首页",
    "log" to "日志",
    "sites" to "路线",
    "me" to "我的"
)

/**
 * 底部悬浮胶囊 Dock（对应 Web .tabbar 与鸿蒙 HdsTabs 悬浮栏）。
 * 支持点按切换，也支持按住后左右拖动：滑块光标实时跟随手指，松手回弹吸附到最近的 tab 并切换页面。
 */
@Composable
fun Dock(tab: String, onTab: (String) -> Unit, width: Dp, modifier: Modifier = Modifier) {
    val day = dayMode
    // 日间：暖白磨砂胶囊 + 淡墨描边，去掉底部投影保持轻盈；夜间保持原来的深色玻璃胶囊与投影。
    val dockBg = if (day) rgbaColor(255, 253, 248, 0.92f) else rgbaColor(44, 44, 48, 0.88f)
    val shadow = if (day) {
        Modifier
    } else {
        val shadowColor = DeerColors.shadow(0.72f)
        Modifier.shadow(
            22.dp, DOCK_SHAPE, clip = false,
            ambientColor = shadowColor,
            spotColor = shadowColor
        )
    }
    val idx = DOCK_TABS.indexOfFirst { it.first == tab }.coerceAtLeast(0)
    // 4 个等宽 tab：容器内宽 = width - 左右 padding - 3 个间距。
    val tabW = (width - (DOCK_PAD_DP * 2).dp - (DOCK_GAP_DP * (DOCK_TABS.size - 1)).dp) / DOCK_TABS.size
    val step = tabW + DOCK_GAP_DP.dp
    val density = LocalDensity.current
    val stepPx = with(density) { step.toPx() }
    val tabPx = with(density) { tabW.toPx() }
    val padPx = with(density) { DOCK_PAD_DP.dp.toPx() }
    val maxX = stepPx * (DOCK_TABS.size - 1)

    // 滑块位置（相对内容区左缘的 px）：静止时由弹簧 Animatable 驱动，拖动时直接由手指位置 dragX 驱动。
    val sliderX = remember { Animatable(stepPx * idx) }
    var dragging by remember { mutableStateOf(false) }
    var dragX by remember { mutableFloatStateOf(0f) }
    var hoverIdx by remember { mutableIntStateOf(-1) }
    // 按下但还没拖动时的落点 tab：用于按压反馈与「点按」判定，此时不移动滑块。
    var downIdx by remember { mutableIntStateOf(-1) }
    val scope = rememberCoroutineScope()
    val latestTab by rememberUpdatedState(tab)
    val latestOnTab by rememberUpdatedState(onTab)

    // 松手或外部切换 tab 后，滑块用弹簧滑到（或弹回）当前选中槽位；拖动过程中不参与，避免和手指抢位置。
    LaunchedEffect(idx, stepPx, dragging) {
        if (!dragging) {
            sliderX.animateTo(
                targetValue = stepPx * idx,
                animationSpec = spring(
                    dampingRatio = DOCK_SLIDER_DAMPING,
                    stiffness = DOCK_SLIDER_STIFFNESS
                )
            )
        }
    }

    val sliderBg by animateColorAsState(
        targetValue = if (day) accentColor(0.13f) else DeerColors.overlay(0.09f),
        animationSpec = tween(220, easing = EaseOut),
        label = "dockSliderBg"
    )
    val sliderBorder by animateColorAsState(
        targetValue = if (day) accentColor(0.24f) else DeerColors.overlay(0.10f),
        animationSpec = tween(220, easing = EaseOut),
        label = "dockSliderBorder"
    )
    // 拖动时滑块微微放大，松手回弹还原。
    val dragScale by animateFloatAsState(
        targetValue = if (dragging) 1.05f else 1f,
        animationSpec = spring(dampingRatio = 0.4f, stiffness = 420f),
        label = "dockDragScale"
    )
    Box(
        modifier = modifier
            .width(width)
            .height(62.dp)
            .then(shadow)
            .clip(DOCK_SHAPE)
            .background(dockBg)
            .border(1.dp, DeerColors.overlay(0.14f), DOCK_SHAPE)
            .pointerInput(stepPx, tabPx, padPx) {
                fun idxAt(px: Float): Int {
                    val x = (px - padPx - tabPx / 2f).coerceIn(0f, maxX)
                    return (x / stepPx).roundToInt().coerceIn(0, DOCK_TABS.size - 1)
                }
                fun sliderAt(px: Float): Float = (px - padPx - tabPx / 2f).coerceIn(0f, maxX)
                awaitEachGesture {
                    val down = awaitFirstDown(requireUnconsumed = false)
                    // 先只记录按下落点，不动滑块：松手前没超过滑动阈值就算点按。
                    downIdx = idxAt(down.position.x)
                    drag(down.id) { change ->
                        change.consume()
                        if (!dragging) {
                            // 超过触摸阈值才进入拖动，滑块才开始跟手；点按不会瞬移。
                            if (abs(change.position.x - down.position.x) > viewConfiguration.touchSlop) {
                                dragging = true
                                dragX = sliderAt(change.position.x)
                                hoverIdx = idxAt(change.position.x)
                            }
                        } else {
                            dragX = sliderAt(change.position.x)
                            val i = idxAt(change.position.x)
                            if (i != hoverIdx) {
                                hoverIdx = i
                            }
                        }
                    }
                    val wasDrag = dragging
                    val target = if (wasDrag) hoverIdx else downIdx
                    val dx = dragX
                    scope.launch {
                        if (wasDrag) {
                            // 拖动松手：滑块先在手指当前位置，再由弹簧吸附到最近 tab 的槽位。
                            sliderX.snapTo(dx)
                            dragging = false
                        }
                        hoverIdx = -1
                        downIdx = -1
                        if (target >= 0) {
                            val key = DOCK_TABS[target].first
                            if (key != latestTab) {
                                // 点按：先让按压缩放的弹起播出来再切页（与其它按钮「先反馈再动作」一致）；拖动松手直接吸附切换。
                                if (!wasDrag) delay(PRESS_TAP_DELAY_MS)
                                latestOnTab(key)
                            }
                        }
                    }
                }
            }
            .padding(DOCK_PAD_DP.dp)
    ) {
        // 选中滑块（位于图标与文字下方，拖动时跟随手指，静止时停在选中槽位）
        Box(
            modifier = Modifier
                .width(tabW)
                .fillMaxHeight()
                .graphicsLayer {
                    translationX = if (dragging) dragX else sliderX.value
                    scaleX = dragScale
                    scaleY = dragScale
                }
                .clip(DOCK_TAB_SHAPE)
                .background(sliderBg, DOCK_TAB_SHAPE)
                .border(1.dp, sliderBorder, DOCK_TAB_SHAPE)
        )
        Row(
            modifier = Modifier.fillMaxSize(),
            horizontalArrangement = Arrangement.spacedBy(DOCK_GAP_DP.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            for ((key, label) in DOCK_TABS) {
                val hovered = dragging && hoverIdx in DOCK_TABS.indices && DOCK_TABS[hoverIdx].first == key
                val downHere = downIdx in DOCK_TABS.indices && DOCK_TABS[downIdx].first == key
                DockTab(
                    key = key,
                    label = label,
                    on = tab == key || hovered,
                    pressed = if (dragging) hovered else downHere,
                    modifier = Modifier.weight(1f)
                )
            }
        }
    }
}

@Composable
private fun DockTab(key: String, label: String, on: Boolean, pressed: Boolean, modifier: Modifier) {
    @Suppress("UNUSED_VARIABLE")
    val rev = uiRev
    // 按压回弹（小控件幅度）+ 选中时图标轻轻弹起。
    val pScale = pressScale(pressed, small = true)
    val selScale by animateFloatAsState(
        targetValue = if (on) 1f else 0.92f,
        animationSpec = spring(dampingRatio = 0.34f, stiffness = 420f),
        label = "dockTabSel"
    )
    val day = dayMode
    val color by animateColorAsState(
        targetValue = when {
            !on -> DeerColors.Txt2
            day -> accentInkColor()
            else -> accentColor()
        },
        animationSpec = tween(200, easing = EaseOut),
        label = "dockTabColor"
    )
    Column(
        modifier = modifier
            .fillMaxHeight()
            .graphicsLayer {
                scaleX = pScale * selScale
                scaleY = pScale * selScale
            }
            .clip(DOCK_TAB_SHAPE),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.Center
    ) {
        TabIcon(tab = key, on = on, color = color, sz = 21.dp)
        Text(
            text = label,
            color = color,
            fontSize = 10.sp,
            fontWeight = if (on) FontWeight.Bold else FontWeight.Medium,
            letterSpacing = 0.2.sp,
            modifier = Modifier.padding(top = 3.dp)
        )
    }
}
