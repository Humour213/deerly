package com.deerly.app.ui.components

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.gestures.detectHorizontalDragGestures
import androidx.compose.foundation.interaction.MutableInteractionSource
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
import kotlinx.coroutines.launch

private val EaseOut = CubicBezierEasing(0f, 0f, 0.58f, 1f)

/**
 * 通用左右滑动卡片：左滑露出删除，再左滑直接删除；右滑直接编辑。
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
    var revealed by remember { mutableStateOf(false) }
    val targetDp = if (revealed) -76f else 0f
    val x = remember { Animatable(0f) }
    LaunchedEffect(targetDp) {
        x.animateTo(with(density) { targetDp.dp.toPx() }, tween(180, easing = EaseOut))
    }
    var dragX by remember { mutableStateOf<Float?>(null) }
    val baseX = remember { floatArrayOf(0f) }
    val armed = remember { booleanArrayOf(false) }
    val dragDelta = remember { floatArrayOf(0f) }
    val offset = dragX ?: x.value
    val noIndication = remember { MutableInteractionSource() }

    Box(modifier.fillMaxWidth().clip(RoundedCornerShape(20.dp))) {
        // 左侧露出：编辑
        Box(
            modifier = Modifier
                .align(Alignment.CenterStart)
                .padding(start = 12.dp)
                .size(52.dp)
                .clip(CircleShape)
                .background(Color(0xFFFF9F0A))
                .clickable(interactionSource = noIndication, indication = null) {
                    revealed = false
                    onEdit()
                },
            contentAlignment = Alignment.Center
        ) {
            Column(horizontalAlignment = Alignment.CenterHorizontally) {
                MiniIcon("edit", Color.White, 18.dp)
                Text(editLabel, color = Color.White, fontSize = 10.sp, fontWeight = FontWeight.Medium)
            }
        }

        // 右侧露出：删除
        Box(
            modifier = Modifier
                .align(Alignment.CenterEnd)
                .padding(end = 12.dp)
                .size(52.dp)
                .clip(CircleShape)
                .background(hexColor(C_DANGER))
                .clickable(interactionSource = noIndication, indication = null) {
                    revealed = false
                    onDelete()
                },
            contentAlignment = Alignment.Center
        ) {
            Column(horizontalAlignment = Alignment.CenterHorizontally) {
                MiniIcon("trash", Color.White, 18.dp)
                Text(deleteLabel, color = Color.White, fontSize = 10.sp, fontWeight = FontWeight.Medium)
            }
        }

        // 前景卡片
        Box(
            modifier = Modifier
                .fillMaxWidth()
                .graphicsLayer { translationX = offset }
                .pointerInput(Unit) {
                    detectHorizontalDragGestures(
                        onDragStart = {
                            baseX[0] = x.value
                            armed[0] = false
                            dragDelta[0] = 0f
                        },
                        onHorizontalDrag = { change, dragAmount ->
                            change.consume()
                            dragDelta[0] += dragAmount
                            if (baseX[0] < 0f && dragDelta[0] < -26.dp.toPx()) armed[0] = true
                            val lo = if (baseX[0] > 0f) 0f else -92.dp.toPx()
                            val hi = if (baseX[0] < 0f) 0f else 92.dp.toPx()
                            dragX = (baseX[0] + dragDelta[0]).coerceIn(lo, hi)
                        },
                        onDragEnd = {
                            val dx = dragX ?: 0f
                            val endArmed = armed[0]
                            armed[0] = false
                            dragDelta[0] = 0f
                            // 先把动画值对齐到手指位置，避免 dragX 置空后卡片回跳再前滑（双次滑动）。
                            scope.launch {
                                x.snapTo(dx)
                                dragX = null
                                when {
                                    endArmed -> {
                                        revealed = false
                                        onDelete()
                                    }
                                    dx <= -40.dp.toPx() -> revealed = true
                                    dx >= 40.dp.toPx() -> {
                                        revealed = false
                                        onEdit()
                                    }
                                    else -> revealed = false
                                }
                            }
                            ui.vibrate(8)
                        },
                        onDragCancel = {
                            val dx = dragX ?: x.value
                            dragDelta[0] = 0f
                            scope.launch {
                                x.snapTo(dx)
                                dragX = null
                            }
                        }
                    )
                }
        ) {
            content()
            // 露出删除按钮时，点击前景只复位，不触发卡片的打开动作。
            if (revealed || offset < -0.5f || offset > 0.5f) {
                Box(
                    Modifier
                        .matchParentSize()
                        .clickable(interactionSource = noIndication, indication = null) {
                            revealed = false
                        }
                )
            }
        }
    }
}
