package com.deerly.app.ui.components

import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.derivedStateOf
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.zIndex
import com.deerly.app.ui.ToastHost
import com.deerly.app.ui.theme.rgbaColor
import kotlinx.coroutines.delay

private val ToastEase = CubicBezierEasing(0.3f, 1.3f, 0.5f, 1f)

/** 底部轻提示（对应鸿蒙 Index.ets 的 toastLayer）。 */
@Composable
fun ToastLayer(toast: ToastHost) {
    val msg = toast.msg
    val seq = toast.seq
    var last by remember { mutableStateOf("") }

    LaunchedEffect(seq) {
        val m = toast.msg ?: return@LaunchedEffect
        last = m
        delay(1800)
        if (toast.seq == seq) toast.clear()
    }

    val visible = msg != null
    // 动画值持有 State 对象、在 graphicsLayer / derivedStateOf 里读取，淡入淡出每一帧不重组轻提示内容。
    val alphaState = animateFloatAsState(
        targetValue = if (visible) 1f else 0f,
        animationSpec = tween(200, easing = CubicBezierEasing(0.2f, 0.8f, 0.2f, 1f)),
        label = "toastAlpha"
    )
    val tyState = animateFloatAsState(
        targetValue = if (visible) 0f else 14f,
        animationSpec = tween(240, easing = ToastEase),
        label = "toastY"
    )
    val scState = animateFloatAsState(
        targetValue = if (visible) 1f else 0.96f,
        animationSpec = tween(240, easing = ToastEase),
        label = "toastScale"
    )

    val text = msg ?: last
    val show by remember { derivedStateOf { toast.msg != null || alphaState.value > 0.01f } }
    if (show) {
        BoxWithConstraints(
            modifier = Modifier
                .fillMaxSize()
                .zIndex(60f),
            contentAlignment = Alignment.BottomCenter
        ) {
            val pill = RoundedCornerShape(999.dp)
            Box(
                modifier = Modifier
                    .padding(bottom = 88.dp)
                    .navigationBarsPadding()
                    .graphicsLayer {
                        this.alpha = alphaState.value
                        translationY = tyState.value.dp.toPx()
                        scaleX = scState.value
                        scaleY = scState.value
                    }
                    .widthIn(max = maxWidth * 0.84f)
                    .clip(pill)
                    .background(rgbaColor(44, 44, 46, 0.94f))
                    .border(1.dp, Color.White.copy(alpha = 0.14f), pill)
                    .padding(horizontal = 20.dp, vertical = 11.dp)
            ) {
                Text(
                    text = text,
                    color = Color.White,
                    fontSize = 12.5.sp,
                    maxLines = 2,
                    overflow = TextOverflow.Ellipsis,
                    textAlign = TextAlign.Center
                )
            }
        }
    }
}
