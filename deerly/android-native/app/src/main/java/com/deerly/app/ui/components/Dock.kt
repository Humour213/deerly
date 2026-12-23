package com.deerly.app.ui.components

import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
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

private val EaseOut = CubicBezierEasing(0f, 0f, 0.58f, 1f)

private val DOCK_SHAPE = RoundedCornerShape(31.dp)
private val DOCK_TAB_SHAPE = RoundedCornerShape(26.dp)

private val DOCK_TABS: List<Pair<String, String>> = listOf(
    "home" to "首页",
    "log" to "日志",
    "sites" to "路线",
    "me" to "我的"
)

/** 底部悬浮胶囊 Dock（对应 Web .tabbar 与鸿蒙 HdsTabs 悬浮栏）。 */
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
    Row(
        modifier = modifier
            .width(width)
            .height(62.dp)
            .then(shadow)
            .clip(DOCK_SHAPE)
            .background(dockBg)
            .border(1.dp, DeerColors.overlay(0.14f), DOCK_SHAPE)
            .padding(6.dp),
        horizontalArrangement = Arrangement.spacedBy(2.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        for ((key, label) in DOCK_TABS) {
            DockTab(
                key = key,
                label = label,
                on = tab == key,
                modifier = Modifier.weight(1f),
                onTab = onTab
            )
        }
    }
}

@Composable
private fun DockTab(key: String, label: String, on: Boolean, modifier: Modifier, onTab: (String) -> Unit) {
    @Suppress("UNUSED_VARIABLE")
    val rev = uiRev
    val interaction = remember { MutableInteractionSource() }
    val pressed by interaction.collectIsPressedAsState()
    val scale by animateFloatAsState(
        targetValue = if (pressed) 0.93f else 1f,
        animationSpec = tween(140, easing = EaseOut),
        label = "dockTabScale"
    )
    val tabShape = DOCK_TAB_SHAPE
    val day = dayMode
    val color = when {
        !on -> DeerColors.Txt2
        day -> accentInkColor()
        else -> accentColor()
    }
    val tabBg = when {
        !on -> Color.Transparent
        day -> accentColor(0.13f)
        else -> DeerColors.overlay(0.09f)
    }
    val tabBorder = when {
        !on -> Color.Transparent
        day -> accentColor(0.24f)
        else -> DeerColors.overlay(0.10f)
    }
    Column(
        modifier = modifier
            .fillMaxHeight()
            .graphicsLayer {
                scaleX = scale
                scaleY = scale
            }
            .clip(tabShape)
            .background(tabBg, tabShape)
            .border(1.dp, tabBorder, tabShape)
            .clickable(interactionSource = interaction, indication = null) { onTab(key) },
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
