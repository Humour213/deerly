package com.deerly.app.ui.components

import com.deerly.app.ui.theme.DeerColors

import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.animateContentSize
import androidx.compose.animation.SizeTransform
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.slideInVertically
import androidx.compose.animation.slideOutVertically
import androidx.compose.animation.togetherWith
import androidx.compose.animation.core.Animatable
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.ScrollState
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.verticalScroll
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.ime
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.zIndex

/**
 * 半窗底部需要让出的系统高度：导航栏（手势条 / 三键）与输入法取较高者。
 * 半窗背景一直铺到屏幕底边（沉浸导航栏），只有内容按这个高度内缩。
 */
@Composable
fun sheetBottomInset(): Dp {
    val density = LocalDensity.current
    val navPx = WindowInsets.navigationBars.getBottom(density)
    val imePx = WindowInsets.ime.getBottom(density)
    return with(density) { maxOf(navPx, imePx).toDp() }
}

/**
 * 弹层容器：半透明遮罩 + 底部面板上滑淡入（对应鸿蒙 Index.ets sheetLayer）。
 * content 参数 maxH 为可用最大高度（已扣除状态栏与导航栏 / 键盘）。
 * 面板本身不再套 navigationBarsPadding：背景延伸到导航栏下方，避免面板悬空、底部露出遮罩条。
 */
@Composable
fun SheetLayer(
    inAnim: Boolean,
    onDismiss: () -> Unit,
    z: Float = 40f,
    content: @Composable (maxH: Dp) -> Unit
) {
    val p = remember { Animatable(0f) }
    LaunchedEffect(inAnim) {
        if (inAnim) {
            p.animateTo(1f, sheetInSpec())
        } else {
            p.animateTo(0f, sheetOutSpec())
        }
    }
    Box(Modifier.fillMaxSize().zIndex(z)) {
        Box(
            modifier = Modifier
                .fillMaxSize()
                .graphicsLayer { alpha = p.value }
                .background(Color.Black.copy(alpha = 0.55f))
                .clickable(
                    interactionSource = remember { MutableInteractionSource() },
                    indication = null
                ) { onDismiss() }
        )
        BoxWithConstraints(
            modifier = Modifier
                .fillMaxSize()
                .statusBarsPadding(),
            contentAlignment = Alignment.BottomCenter
        ) {
            val bottomInset = sheetBottomInset()
            val maxH = (maxHeight - bottomInset).coerceAtLeast(0.dp)
            Box(
                modifier = Modifier.graphicsLayer {
                    translationY = (1f - p.value) * 36.dp.toPx()
                    alpha = p.value
                }
            ) {
                content(maxH)
            }
        }
    }
}

/**
 * 底部圆角面板本体：高度随内容自适应，超出上限时固定表头（[header]），只让下方 body 滚动（真实半窗）。
 * 背景铺到屏幕底边。表头承载 DragBar / SheetHead（含关闭钮）/ 大标题，始终停在半窗上部。
 */
@Composable
fun SheetPanel(
    maxH: Dp,
    fraction: Float = 0.92f,
    radius: Dp = 32.dp,
    modifier: Modifier = Modifier,
    state: ScrollState = rememberScrollState(),
    header: @Composable ColumnScope.() -> Unit = {},
    content: @Composable ColumnScope.() -> Unit
) {
    val shape = RoundedCornerShape(topStart = radius, topEnd = radius)
    val bottomInset = sheetBottomInset()
    Column(
        modifier = modifier
            .fillMaxWidth()
            // 内容区上限按 maxH * fraction，底部另有 bottomInset 的纯背景留白（导航栏 / 键盘）。
            .heightIn(max = maxH * fraction + bottomInset)
            // 半窗内增删内容（如回收站删掉 / 恢复一条路线、清空）导致高度变化时，平滑过渡而不是瞬跳。
            .animateContentSize(animationSpec = sheetInSpec())
            .clip(shape)
            .background(DeerColors.Sheet)
            .padding(bottom = bottomInset)
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(start = 18.dp, end = 18.dp, top = 12.dp, bottom = 18.dp),
            content = header
        )
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .weight(1f, fill = false)
                .verticalScroll(state, enabled = state.maxValue > 0)
                .padding(start = 18.dp, end = 18.dp, bottom = 26.dp),
            content = content
        )
    }
}

/**
 * 半窗衔接动画（可复用）：半窗已存在时切换到另一个半窗，或半窗内部切换视图（如鹿角成长 → 等级大图）时，
 * 旧内容淡出并微微上移，新内容自下淡入，两者同时进行，避免直接替换导致动画消失。
 */
@Composable
fun <T> SheetSwap(
    targetState: T,
    modifier: Modifier = Modifier,
    content: @Composable (T) -> Unit
) {
    AnimatedContent(
        targetState = targetState,
        modifier = modifier,
        transitionSpec = {
            (fadeIn(sheetInSpec()) + slideInVertically(sheetInSpec()) { it / 14 }) togetherWith
                (fadeOut(sheetOutSpec()) + slideOutVertically(sheetOutSpec()) { -it / 18 }) using
                // 高度变化沿用同一条滑动曲线（不用默认弹簧），半窗换场更顺滑、不晃动。
                SizeTransform(clip = false) { _, _ -> sheetInSpec() }
        },
        contentAlignment = Alignment.BottomCenter,
        label = "sheetSwap"
    ) { state -> content(state) }
}
