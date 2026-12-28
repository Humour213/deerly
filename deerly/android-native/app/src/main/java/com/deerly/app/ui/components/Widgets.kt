package com.deerly.app.ui.components

import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBars
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material3.Switch
import androidx.compose.material3.SwitchDefaults
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.scale
import androidx.compose.ui.focus.FocusRequester
import androidx.compose.ui.focus.focusRequester
import androidx.compose.ui.focus.onFocusChanged
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.TextUnit
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.deerly.app.data.avatarLevel
import com.deerly.app.data.db
import com.deerly.app.data.palette
import com.deerly.app.platform.Favicons
import com.deerly.app.platform.Imgs
import com.deerly.app.ui.theme.AppFont
import com.deerly.app.ui.theme.DeerColors
import com.deerly.app.ui.theme.dayMode
import com.deerly.app.ui.theme.accentColor
import com.deerly.app.ui.theme.accentInkColor
import com.deerly.app.ui.theme.accentSoftColor
import com.deerly.app.ui.theme.hexColor
import com.deerly.app.ui.theme.rgbaColor
import com.deerly.app.ui.uiRev

private val EaseOut = CubicBezierEasing(0f, 0f, 0.58f, 1f)

/**
 * 底部导航栏（手势条 / 三键）高度。
 * 主页面滚动区域铺到屏幕底边后，内容底部内边距与悬浮按钮用它来避开 Dock 与系统导航栏。
 */
@Composable
fun navBarBottom(): Dp {
    val density = LocalDensity.current
    return with(density) { WindowInsets.navigationBars.getBottom(density).toDp() }
}

/**
 * 顶部状态栏高度。主页面滚动区域铺到屏幕顶边后，内容顶部内边距用它来避开状态栏。
 */
@Composable
fun statusBarTop(): Dp {
    val density = LocalDensity.current
    return with(density) { WindowInsets.statusBars.getTop(density).toDp() }
}

/** 次级按钮（对应鸿蒙 GhostBtn）。 */
@Composable
fun GhostBtn(label: String, modifier: Modifier = Modifier, onTap: () -> Unit) {
    val interaction = remember { MutableInteractionSource() }
    val pressed by interaction.collectIsPressedAsState()
    val scale = pressScale(pressed)
    val shape = RoundedCornerShape(16.dp)
    Box(
        modifier = modifier
            .fillMaxWidth()
            .height(52.dp)
            .graphicsLayer {
                scaleX = scale.value
                scaleY = scale.value
            }
            .clip(shape)
            .background(if (pressed) DeerColors.overlay(0.15f) else DeerColors.overlay(0.09f), shape)
            .border(1.dp, DeerColors.overlay(0.10f), shape)
            .pressClickable(interactionSource = interaction, indication = null, onClick = onTap),
        contentAlignment = Alignment.Center
    ) {
        Text(label, color = DeerColors.White, fontSize = 15.sp, fontWeight = FontWeight.Medium)
    }
}

/** 胶囊选项（对应鸿蒙 Chip）。 */
@Composable
fun Chip(
    label: String,
    on: Boolean = false,
    fontSize: TextUnit = 12.5.sp,
    padH: Dp = 13.dp,
    padV: Dp = 9.dp,
    full: Boolean = false,
    modifier: Modifier = Modifier,
    onTap: () -> Unit
) {
    @Suppress("UNUSED_VARIABLE")
    val rev = uiRev
    val interaction = remember { MutableInteractionSource() }
    val pressed by interaction.collectIsPressedAsState()
    val scale = pressScale(pressed, small = true)
    val shape = RoundedCornerShape(999.dp)
    val bg = when {
        on -> accentColor(0.20f)
        pressed -> rgbaColor(118, 118, 128, 0.38f)
        else -> rgbaColor(118, 118, 128, 0.24f)
    }
    val bc = if (on) accentColor(0.65f) else DeerColors.overlay(0.07f)
    Box(
        modifier = modifier
            .then(if (full) Modifier.fillMaxWidth() else Modifier)
            .graphicsLayer {
                scaleX = scale.value
                scaleY = scale.value
            }
            .clip(shape)
            .background(bg, shape)
            .border(1.dp, bc, shape)
            .pressClickable(interactionSource = interaction, indication = null, onClick = onTap),
        contentAlignment = Alignment.Center
    ) {
        Text(
            text = label,
            color = if (on) accentInkColor() else DeerColors.Txt.copy(alpha = 0.70f),
            fontSize = fontSize,
            fontWeight = FontWeight.Medium,
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
            textAlign = TextAlign.Center,
            modifier = Modifier
                .then(if (full) Modifier.fillMaxWidth() else Modifier)
                .padding(horizontal = padH, vertical = padV)
        )
    }
}

/** 弹层面板头部：kicker + 可选帮助钮 + 关闭圆钮（对应鸿蒙 SheetHead）。 */
@Composable
fun SheetHead(kicker: String, onClose: (() -> Unit)? = null, onHelp: (() -> Unit)? = null) {
    val interaction = remember { MutableInteractionSource() }
    val pressed by interaction.collectIsPressedAsState()
    val scale = pressScale(pressed, small = true)
    Row(
        modifier = Modifier.fillMaxWidth(),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Text(
            text = kicker,
            color = accentInkColor(),
            fontSize = 11.sp,
            fontWeight = FontWeight.Bold,
            letterSpacing = 1.1.sp,
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
            modifier = Modifier.weight(1f)
        )
        if (onHelp != null) {
            val helpInteraction = remember { MutableInteractionSource() }
            val helpPressed by helpInteraction.collectIsPressedAsState()
            val helpScale = pressScale(helpPressed, small = true)
            Box(
                modifier = Modifier
                    .padding(end = 8.dp)
                    .size(32.dp)
                    .graphicsLayer {
                        scaleX = helpScale.value
                        scaleY = helpScale.value
                    }
                    .clip(CircleShape)
                    .background(DeerColors.overlay(0.10f))
                    .border(1.dp, DeerColors.overlay(0.07f), CircleShape)
                    .pressClickable(interactionSource = helpInteraction, indication = null, onClick = onHelp),
                contentAlignment = Alignment.Center
            ) {
                MiniIcon("info", DeerColors.Txt2, 16.dp)
            }
        }
        if (onClose != null) {
            Box(
                modifier = Modifier
                    .size(32.dp)
                    .graphicsLayer {
                        scaleX = scale.value
                        scaleY = scale.value
                    }
                    .clip(CircleShape)
                    .background(DeerColors.overlay(0.10f))
                    .border(1.dp, DeerColors.overlay(0.07f), CircleShape)
                    .pressClickable(interactionSource = interaction, indication = null, onClick = onClose),
                contentAlignment = Alignment.Center
            ) {
                MiniIcon("xmark", DeerColors.Txt2, 15.dp)
            }
        }
    }
}

/** 底部弹层顶部的小拖条。 */
@Composable
fun DragBar() {
    Box(
        modifier = Modifier
            .fillMaxWidth()
            .padding(bottom = 12.dp),
        contentAlignment = Alignment.Center
    ) {
        Box(
            Modifier
                .width(40.dp)
                .height(5.dp)
                .clip(RoundedCornerShape(999.dp))
                .background(DeerColors.overlay(0.24f))
        )
    }
}

/** 网站图标（favicon 失败时回退首字母）。 */
@Composable
fun SiteIcon(site: String, label: String, sz: Dp = 34.dp) {
    var bmp by remember(site) { mutableStateOf(Favicons.cached(site)) }
    var failed by remember(site) { mutableStateOf(site.isEmpty() || Favicons.isFailed(site)) }
    LaunchedEffect(site) {
        if (site.isNotEmpty() && bmp == null && !failed) {
            val b = Favicons.load(site)
            if (b != null) bmp = b else failed = true
        }
    }
    val shape = RoundedCornerShape(sz * 0.3f)
    Box(
        modifier = Modifier
            .size(sz)
            .clip(shape)
            .background(DeerColors.overlay(0.09f))
            .border(1.dp, DeerColors.overlay(0.07f), shape),
        contentAlignment = Alignment.Center
    ) {
        val b = bmp
        if (b != null) {
            Image(
                bitmap = b,
                contentDescription = null,
                modifier = Modifier
                    .size(sz * 0.64f)
                    .clip(RoundedCornerShape(4.dp)),
                contentScale = ContentScale.Fit
            )
        } else {
            Text(
                text = (if (label.isNotEmpty()) label else site).take(1).uppercase().ifEmpty { "?" },
                color = DeerColors.White,
                fontSize = (sz.value * 0.4f).sp,
                fontWeight = FontWeight.Bold
            )
        }
    }
}

/** 名次圆标（统一使用第一名的主题渐变）。 */
@Composable
fun RankBadge(rank: Int, modifier: Modifier = Modifier) {
    val shape = CircleShape
    Box(
        modifier = modifier
            .size(24.dp)
            .clip(shape)
            .background(
                Brush.linearGradient(
                    listOf(accentSoftColor(), accentColor()),
                    start = Offset.Zero,
                    end = Offset.Infinite
                ),
                shape
            ),
        contentAlignment = Alignment.Center
    ) {
        Text(
            text = "$rank",
            color = DeerColors.White,
            fontSize = 11.sp,
            fontWeight = FontWeight.Bold
        )
    }
}

/**
 * 全应用统一的输入框（BasicTextField 包装）：高度随内容行数自适应增高，不再写死单行高度。
 * - boxH 是「最小高度」：一行文字时保持原设计高度，换行后随行数自然长高；
 * - maxLen = 0 表示不设上限（如「感想」）；> 0 时按字符数截断；
 * - 所有页面 / 半窗都走这一个组件，接口一致。
 */
@Composable
fun DeerInput(
    value: String,
    onChange: (String) -> Unit,
    modifier: Modifier = Modifier,
    placeholder: String = "",
    maxLen: Int = 0,
    numeric: Boolean = false,
    singleLine: Boolean = false,
    boxH: Dp = 46.dp,
    fs: TextUnit = 14.5.sp,
    padH: Dp = 14.dp,
    padV: Dp = 12.dp,
    radius: Dp = 14.dp,
    bg: Color = DeerColors.InputBg,
    idleBorder: Color = Color.Transparent,
    focusBorder: Boolean = true,
    lineHeight: TextUnit = TextUnit.Unspecified,
    focusRequester: FocusRequester? = null,
    onDone: (() -> Unit)? = null,
    onFocus: (Boolean) -> Unit = {}
) {
    var focused by remember { mutableStateOf(false) }
    val shape = RoundedCornerShape(radius)
    val bc = if (focused && focusBorder) accentColor(0.65f) else idleBorder
    val base = if (focusRequester != null) modifier.focusRequester(focusRequester) else modifier
    BasicTextField(
        value = value,
        onValueChange = { v ->
            // 数字输入（年龄 / 口令等）不需要换行符，避免回车在框里多出一行。
            var t = if (numeric) v.replace("\n", "") else v
            if (maxLen > 0 && t.length > maxLen) t = t.take(maxLen)
            onChange(t)
        },
        modifier = base
            .heightIn(min = boxH)
            .onFocusChanged {
                val f = it.isFocused
                if (f != focused) {
                    focused = f
                    onFocus(f)
                }
            },
        textStyle = TextStyle(
            color = DeerColors.White,
            fontSize = fs,
            fontWeight = FontWeight.Normal,
            fontFamily = AppFont,
            lineHeight = lineHeight
        ),
        singleLine = singleLine,
        cursorBrush = SolidColor(accentColor()),
        keyboardOptions = KeyboardOptions(
            keyboardType = if (numeric) KeyboardType.Number else KeyboardType.Text,
            imeAction = if (onDone != null) ImeAction.Done else ImeAction.Default
        ),
        keyboardActions = KeyboardActions(onDone = { onDone?.invoke() }),
        decorationBox = { inner ->
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .clip(shape)
                    .background(bg, shape)
                    .border(1.dp, bc, shape)
                    .padding(horizontal = padH, vertical = padV),
                contentAlignment = Alignment.CenterStart
            ) {
                if (value.isEmpty() && placeholder.isNotEmpty()) {
                    Text(
                        text = placeholder,
                        color = DeerColors.Txt3,
                        fontSize = fs,
                        maxLines = if (singleLine) 1 else 3,
                        overflow = TextOverflow.Ellipsis
                    )
                }
                inner()
            }
        }
    )
}

/**
 * 头像（首页右上角 / 我的页资料卡 / 头像选择半窗共用）：
 * 空 = 昵称首字 + 主题渐变；lv01..lv11 = 内置鹿等级插画（随白天 / 黑夜切换）；其余 = 相册导入的本地图片。
 */
@Composable
fun DeerAvatar(
    name: String,
    avatar: String,
    sz: Dp,
    fs: TextUnit,
    modifier: Modifier = Modifier
) {
    @Suppress("UNUSED_VARIABLE")
    val rev = uiRev
    val day = dayMode
    val p = remember(rev, day) { palette() }
    val shape = CircleShape
    val level = avatarLevel(avatar)
    val bmp = remember(avatar) { if (avatar.isNotEmpty() && level == 0) Imgs.decode(avatar, 256) else null }
    Box(
        modifier = modifier
            .size(sz)
            .clip(shape)
            .background(
                Brush.linearGradient(
                    0f to hexColor(p.l4),
                    0.42f to hexColor(p.l3),
                    1f to hexColor(p.l2),
                    start = Offset.Zero,
                    end = Offset.Infinite
                )
            ),
        contentAlignment = Alignment.Center
    ) {
        when {
            level > 0 -> Image(
                painter = painterResource(levelArtRes(level, day)),
                contentDescription = null,
                modifier = Modifier.fillMaxSize().padding(sz * 0.08f),
                contentScale = ContentScale.Fit
            )
            bmp != null -> Image(
                bitmap = bmp,
                contentDescription = null,
                modifier = Modifier.fillMaxSize(),
                contentScale = ContentScale.Crop
            )
            else -> Text(
                text = name.take(1).ifEmpty { "机" },
                color = DeerColors.OnArt,
                fontSize = fs,
                fontWeight = FontWeight.Bold
            )
        }
    }
}

/** 字段标题行。 */
@Composable
fun FieldLabel(label: String, small: String = "") {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .padding(bottom = 5.dp),
        verticalAlignment = Alignment.Bottom
    ) {
        Text(
            text = label,
            color = DeerColors.Txt.copy(alpha = 0.86f),
            fontSize = 12.5.sp,
            fontWeight = FontWeight.Medium
        )
        if (small.isNotEmpty()) {
            Spacer(Modifier.weight(1f))
            Text(text = small, color = DeerColors.Txt3, fontSize = 11.sp)
        }
    }
}

/** 设置页用的主题色开关：轨道 / 圆点随白天 / 黑夜模式切换，避免浅底上仍是黑轨道。 */
@Composable
fun AppSwitch(checked: Boolean, onChange: (Boolean) -> Unit) {
    val day = dayMode
    @Suppress("UNUSED_VARIABLE")
    val rev = uiRev
    val trackOn = if (day) accentSoftColor() else accentColor()
    val trackOff = if (day) DeerColors.overlay(0.28f) else Color(0xFF39393D)
    val thumbOff = if (day) Color.White else Color(0xFFE5E5EA)
    Switch(
        checked = checked,
        onCheckedChange = onChange,
        modifier = Modifier.scale(0.9f),
        colors = SwitchDefaults.colors(
            checkedThumbColor = Color.White,
            checkedTrackColor = trackOn,
            checkedBorderColor = Color.Transparent,
            uncheckedThumbColor = thumbOff,
            uncheckedTrackColor = trackOff,
            uncheckedBorderColor = Color.Transparent
        )
    )
}
