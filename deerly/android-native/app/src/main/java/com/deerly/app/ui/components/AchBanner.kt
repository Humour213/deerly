package com.deerly.app.ui.components

import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.zIndex
import com.deerly.app.data.Achievement
import com.deerly.app.data.save
import com.deerly.app.data.syncAchievements
import com.deerly.app.ui.theme.DeerColors
import com.deerly.app.ui.theme.accentColor
import com.deerly.app.ui.theme.accentInkColor
import com.deerly.app.ui.uiRev
import kotlinx.coroutines.delay

private val AchEase = CubicBezierEasing(0.22f, 0.9f, 0.28f, 1f)

private fun bannerIcon(icon: String): String = when (icon) {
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

/**
 * 成就达成顶部弹窗（对应鸿蒙 Index.ets 的 achLayer）：
 * 监听数据修订号，新解锁的成就排队从上滑入，展示 2.8 秒后自动收起。
 */
@Composable
fun AchBannerHost() {
    @Suppress("UNUSED_VARIABLE")
    val rev = uiRev
    val queue = remember { mutableStateListOf<Achievement>() }
    var current by remember { mutableStateOf<Achievement?>(null) }
    var last by remember { mutableStateOf<Achievement?>(null) }
    var visible by remember { mutableStateOf(false) }

    LaunchedEffect(rev) {
        val fresh = syncAchievements()
        if (fresh.isNotEmpty()) {
            save()
            queue.addAll(fresh)
        }
    }

    LaunchedEffect(Unit) {
        while (true) {
            val next = queue.removeFirstOrNull()
            if (next != null) {
                current = next
                last = next
                visible = true
                delay(2800)
                visible = false
                delay(340)
                current = null
            } else {
                delay(120)
            }
        }
    }

    val alpha by animateFloatAsState(
        targetValue = if (visible) 1f else 0f,
        animationSpec = tween(220, easing = CubicBezierEasing(0.2f, 0.8f, 0.2f, 1f)),
        label = "achAlpha"
    )
    val ty by animateFloatAsState(
        targetValue = if (visible) 0f else -150f,
        animationSpec = tween(340, easing = AchEase),
        label = "achY"
    )
    val sc by animateFloatAsState(
        targetValue = if (visible) 1f else 0.94f,
        animationSpec = tween(340, easing = AchEase),
        label = "achScale"
    )

    val c = current ?: last
    if (c != null && (current != null || alpha > 0.01f)) {
        val a = c
        BoxWithConstraints(
            modifier = Modifier
                .fillMaxSize()
                .zIndex(62f),
            contentAlignment = Alignment.TopCenter
        ) {
            val shape = RoundedCornerShape(22.dp)
            Row(
                modifier = Modifier
                    .padding(top = statusBarTop() + 8.dp, start = 22.dp, end = 22.dp)
                    .fillMaxWidth()
                    .graphicsLayer {
                        this.alpha = alpha
                        translationY = ty.dp.toPx()
                        scaleX = sc
                        scaleY = sc
                    }
                    .shadow(
                        22.dp, shape, clip = false,
                        ambientColor = Color.Black.copy(alpha = 0.5f),
                        spotColor = Color.Black.copy(alpha = 0.5f)
                    )
                    .clip(shape)
                    .background(DeerColors.Card, shape)
                    .background(
                        Brush.linearGradient(
                            listOf(accentColor(0.20f), accentColor(0.0f)),
                            start = Offset.Zero,
                            end = Offset.Infinite
                        )
                    )
                    .border(1.dp, accentColor(0.38f), shape)
                    .padding(start = 14.dp, end = 16.dp, top = 12.dp, bottom = 12.dp),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                val iconShape = RoundedCornerShape(14.dp)
                Box(
                    modifier = Modifier
                        .size(42.dp)
                        .clip(iconShape)
                        .background(accentColor(0.16f), iconShape)
                        .border(1.dp, accentColor(0.30f), iconShape),
                    contentAlignment = Alignment.Center
                ) {
                    MiniIcon(bannerIcon(a.icon), accentInkColor(), 20.dp)
                }
                Column(modifier = Modifier.weight(1f)) {
                    Text(
                        text = "ACHIEVEMENT UNLOCKED · 成就达成",
                        color = accentInkColor(),
                        fontSize = 9.5.sp,
                        fontWeight = FontWeight.Bold,
                        letterSpacing = 0.8.sp,
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis
                    )
                    Text(
                        text = a.name,
                        color = DeerColors.White,
                        fontSize = 15.sp,
                        fontWeight = FontWeight.Bold,
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis,
                        modifier = Modifier.padding(top = 2.dp)
                    )
                    Text(
                        text = a.condition,
                        color = DeerColors.Txt2,
                        fontSize = 11.sp,
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis,
                        modifier = Modifier.padding(top = 1.dp)
                    )
                }
            }
        }
    }
}
