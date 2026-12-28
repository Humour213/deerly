package com.deerly.app.ui.components

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.gestures.detectHorizontalDragGestures
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.derivedStateOf
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.deerly.app.data.C_DANGER
import com.deerly.app.platform.LocalUi
import com.deerly.app.ui.theme.hexColor
import kotlin.math.abs
import kotlin.math.min
import kotlinx.coroutines.launch

private val EaseOut = CubicBezierEasing(0f, 0f, 0.58f, 1f)

/**
 * 通用左右滑动卡片：左滑第一次露出删除、再左滑一次（或点按钮）才删除；
 * 右滑第一次露出编辑、再右滑一次（或点按钮）才编辑。
 * 与起飞路线 SiteRow 的手势语义保持一致。
 */
@Composable
fun SwipeCard(
    modifier: Modifier = Modifier,
    onDelete: () -> Unit,
    onEdit: () -> Unit,
    editLabel: String = "编辑",
    deleteLabel: String = "删除",
    content: @Composable () -> Unit
) {
    val ui = LocalUi.current
    val density = LocalDensity.current
    val scope = rememberCoroutineScope()
    // -1：左滑露出删除；0：收起；1：右滑露出编辑
    var revealed by remember { mutableStateOf(0) }
    // 已展开后再次滑到位（armed）：按钮放大 + 图标摆动，给出「再滑一下就删/改」的反馈。
    var armedUi by remember { mutableStateOf(0) }
    val editShake = remember { Animatable(0f) }
    val delShake = remember { Animatable(0f) }
    val editScale = animateFloatAsState(
        targetValue = if (armedUi > 0) 1.14f else 1f,
        animationSpec = spring(dampingRatio = 0.42f, stiffness = Spring.StiffnessMediumLow),
        label = "swipeEditScale"
    )
    val delScale = animateFloatAsState(
        targetValue = if (armedUi < 0) 1.14f else 1f,
        animationSpec = spring(dampingRatio = 0.42f, stiffness = Spring.StiffnessMediumLow),
        label = "swipeDelScale"
    )
    LaunchedEffect(armedUi) {
        val a = if (armedUi > 0) editShake else if (armedUi < 0) delShake else null
        if (a != null) {
            a.snapTo(0f)
            repeat(2) {
                a.animateTo(-12f, tween(65))
                a.animateTo(12f, tween(65))
            }
            a.animateTo(0f, tween(80))
        }
    }
    val openPx = with(density) { 76.dp.toPx() }
    val overPx = with(density) { 18.dp.toPx() }
    val x = remember { Animatable(0f) }
    LaunchedEffect(revealed) {
        armedUi = 0
        x.animateTo(revealed * openPx, tween(200, easing = EaseOut))
    }
    var dragX by remember { mutableStateOf<Float?>(null) }
    val baseX = remember { floatArrayOf(0f) }
    val armedDir = remember { intArrayOf(0) }
    val dragDelta = remember { floatArrayOf(0f) }
    // 只关心「卡片是否离开原位」这个布尔结果：derivedStateOf 把逐帧的拖动 / 回弹位移收敛成一次状态翻转，
    // 拖动与松手动画期间不再每帧重组卡片内容。
    val openOverlay by remember {
        derivedStateOf { revealed != 0 || abs(dragX ?: x.value) > 0.5f }
    }
    val noIndication = remember { MutableInteractionSource() }
    // 露出的编辑 / 删除圆钮点按也有回弹反馈（与 armed 放大相乘叠加）。
    val editInter = remember { MutableInteractionSource() }
    val delInter = remember { MutableInteractionSource() }
    val editPress = pressScale(editInter.collectIsPressedAsState().value, small = true)
    val delPress = pressScale(delInter.collectIsPressedAsState().value, small = true)

    // 超过展开位置后越拉越沉，最多再拉出 18dp，避免「撞墙」的生硬阻尼。
    fun rubber(raw: Float): Float = when {
        raw < -openPx -> -openPx - min(overPx, (-openPx - raw) * 0.28f)
        raw > openPx -> openPx + min(overPx, (raw - openPx) * 0.28f)
        else -> raw
    }

    Box(modifier.fillMaxWidth().clip(RoundedCornerShape(20.dp))) {
        // 左侧露出：编辑
        Box(
            modifier = Modifier
                .align(Alignment.CenterStart)
                .padding(start = 12.dp)
                .size(52.dp)
                .graphicsLayer {
                    scaleX = editScale.value * editPress.value
                    scaleY = editScale.value * editPress.value
                }
                .clip(CircleShape)
                .background(Color(0xFFFF9F0A))
                .pressClickable(interactionSource = editInter, indication = null) {
                    revealed = 0
                    onEdit()
                },
            contentAlignment = Alignment.Center
        ) {
            Column(horizontalAlignment = Alignment.CenterHorizontally) {
                Box(Modifier.graphicsLayer { rotationZ = editShake.value }) {
                    MiniIcon("edit", Color.White, 18.dp)
                }
                Text(editLabel, color = Color.White, fontSize = 10.sp, fontWeight = FontWeight.Medium)
            }
        }

        // 右侧露出：删除
        Box(
            modifier = Modifier
                .align(Alignment.CenterEnd)
                .padding(end = 12.dp)
                .size(52.dp)
                .graphicsLayer {
                    scaleX = delScale.value * delPress.value
                    scaleY = delScale.value * delPress.value
                }
                .clip(CircleShape)
                .background(hexColor(C_DANGER))
                .pressClickable(interactionSource = delInter, indication = null) {
                    revealed = 0
                    onDelete()
                },
            contentAlignment = Alignment.Center
        ) {
            Column(horizontalAlignment = Alignment.CenterHorizontally) {
                Box(Modifier.graphicsLayer { rotationZ = delShake.value }) {
                    MiniIcon("trash", Color.White, 18.dp)
                }
                Text(deleteLabel, color = Color.White, fontSize = 10.sp, fontWeight = FontWeight.Medium)
            }
        }

        // 前景卡片
        Box(
            modifier = Modifier
                .fillMaxWidth()
                .graphicsLayer { translationX = dragX ?: x.value }
                .pointerInput(Unit) {
                    detectHorizontalDragGestures(
                        onDragStart = {
                            baseX[0] = x.value
                            armedDir[0] = 0
                            dragDelta[0] = 0f
                            armedUi = 0
                        },
                        onHorizontalDrag = { change, dragAmount ->
                            change.consume()
                            dragDelta[0] += dragAmount
                            val armedNow = when {
                                revealed < 0 && dragDelta[0] < -26.dp.toPx() -> -1
                                revealed > 0 && dragDelta[0] > 26.dp.toPx() -> 1
                                else -> 0
                            }
                            if (armedNow != armedDir[0]) {
                                armedUi = armedNow
                                if (armedNow != 0) ui.haptic("armed")
                            }
                            armedDir[0] = armedNow
                            var v = rubber(baseX[0] + dragDelta[0])
                            if (baseX[0] < -1f) v = min(0f, v) else if (baseX[0] > 1f) v = maxOf(0f, v)
                            dragX = v
                        },
                        onDragEnd = {
                            val dx = dragX ?: 0f
                            val endArmed = armedDir[0]
                            armedDir[0] = 0
                            armedUi = 0
                            dragDelta[0] = 0f
                            // 先把动画值对齐到手指位置，避免 dragX 置空后卡片回跳再前滑（双次滑动）。
                            scope.launch {
                                x.snapTo(dx)
                                dragX = null
                                if (endArmed != 0) {
                                    if (revealed != 0) {
                                        revealed = 0
                                    } else {
                                        x.animateTo(0f, tween(200, easing = EaseOut))
                                    }
                                    if (endArmed < 0) onDelete() else onEdit()
                                } else {
                                    val newState = when {
                                        dx <= -40.dp.toPx() -> -1
                                        dx >= 40.dp.toPx() -> 1
                                        else -> 0
                                    }
                                    if (newState != revealed) {
                                        revealed = newState
                                    } else {
                                        // revealed 没变化时 LaunchedEffect 不会触发，需要显式回弹，避免卡片停在半路。
                                        x.animateTo(newState * openPx, tween(200, easing = EaseOut))
                                    }
                                }
                            }
                        },
                        onDragCancel = {
                            val dx = dragX ?: x.value
                            armedDir[0] = 0
                            armedUi = 0
                            dragDelta[0] = 0f
                            scope.launch {
                                x.snapTo(dx)
                                dragX = null
                                x.animateTo(revealed * openPx, tween(200, easing = EaseOut))
                            }
                        }
                    )
                }
        ) {
            content()
            // 卡片滑开时，点击前景只复位，不触发卡片的打开动作。
            if (openOverlay) {
                Box(
                    Modifier
                        .matchParentSize()
                        .clickable(interactionSource = noIndication, indication = null) {
                            revealed = 0
                        }
                )
            }
        }
    }
}
