package com.deerly.app.ui.components

import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.VectorConverter
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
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
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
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

/** 选中滑块在 tab 间滑动时的弹簧：低阻尼带来一点过冲，形成果冻回弹的 q 弹手感。 */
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
    val idx = DOCK_TABS.indexOfFirst { it.first == tab }.coerceAtLeast(0)
    // 4 个等宽 tab：容器内宽 = width - 左右 padding - 3 个间距。
    val tabW = (width - (DOCK_PAD_DP * 2).dp - (DOCK_GAP_DP * (DOCK_TABS.size - 1)).dp) / DOCK_TABS.size
    val step = tabW + DOCK_GAP_DP.dp
    // 共享选中滑块：位置由弹簧驱动，切换 tab 时从旧位置滑到新位置并轻微过冲回弹。
    val sliderX = remember { Animatable(step * idx, Dp.VectorConverter) }
    LaunchedEffect(idx, step) {
        sliderX.animateTo(
            targetValue = step * idx,
            animationSpec = spring(
                dampingRatio = DOCK_SLIDER_DAMPING,
                stiffness = DOCK_SLIDER_STIFFNESS
            )
        )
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
    Box(
        modifier = modifier
            .width(width)
            .height(62.dp)
            .then(shadow)
            .clip(DOCK_SHAPE)
            .background(dockBg)
            .border(1.dp, DeerColors.overlay(0.14f), DOCK_SHAPE)
            .padding(DOCK_PAD_DP.dp)
    ) {
        // 选中滑块（位于图标与文字下方，带一点柔和的果冻缩放）
        Box(
            modifier = Modifier
                .width(tabW)
                .fillMaxHeight()
                .graphicsLayer {
                    translationX = sliderX.value.toPx()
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
}

@Composable
private fun DockTab(key: String, label: String, on: Boolean, modifier: Modifier, onTab: (String) -> Unit) {
    @Suppress("UNUSED_VARIABLE")
    val rev = uiRev
    val interaction = remember { MutableInteractionSource() }
    val pressed by interaction.collectIsPressedAsState()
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
            .clip(DOCK_TAB_SHAPE)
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
