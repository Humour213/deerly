package com.deerly.app.ui.screens

import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.clipToBounds
import androidx.compose.ui.draw.drawWithContent
import androidx.compose.ui.draw.rotate
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.drawscope.clipRect
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Rect
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.ColorFilter
import androidx.compose.foundation.shape.GenericShape
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.Shadow
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.deerly.app.R
import com.deerly.app.data.WD
import com.deerly.app.data.achievements
import com.deerly.app.data.currentSkin
import com.deerly.app.data.db
import com.deerly.app.data.destinationStats
import com.deerly.app.data.dustText
import com.deerly.app.data.entriesWithPhotos
import com.deerly.app.data.flightDays
import com.deerly.app.data.greeting
import com.deerly.app.data.growthInfo
import com.deerly.app.data.pad
import com.deerly.app.data.palette
import com.deerly.app.data.weekInfo
import com.deerly.app.data.weeklyChallenges
import com.deerly.app.ui.components.DeerAvatar
import com.deerly.app.ui.components.MiniIcon
import com.deerly.app.ui.components.levelArtRes
import com.deerly.app.ui.components.navBarBottom
import com.deerly.app.ui.components.pressClickable
import com.deerly.app.ui.components.pressScale
import com.deerly.app.ui.components.pressTintBg
import com.deerly.app.ui.components.statusBarTop
import com.deerly.app.ui.theme.DeerColors
import com.deerly.app.ui.theme.accentColor
import com.deerly.app.ui.theme.accentInkColor
import com.deerly.app.ui.theme.accentSoftColor
import com.deerly.app.ui.theme.dayMode
import com.deerly.app.ui.theme.hexColor
import com.deerly.app.ui.theme.rgbaColor
import com.deerly.app.ui.theme.tileArtStops
import com.deerly.app.ui.theme.tileInkColor
import com.deerly.app.ui.uiRev
import java.time.LocalDate

private val SpringEase = CubicBezierEasing(0.3f, 1.3f, 0.5f, 1f)
private val EaseOut = CubicBezierEasing(0f, 0f, 0.58f, 1f)

/** 首页（对应鸿蒙 HomeView.ets）。 */
@Composable
fun HomeScreen(
    onRecord: () -> Unit,
    onGrowth: () -> Unit,
    onGallery: () -> Unit,
    onDestinations: () -> Unit,
    onChallenges: () -> Unit,
    onAch: () -> Unit
) {
    @Suppress("UNUSED_VARIABLE")
    val rev = uiRev
    val scroll = rememberScrollState()
    val navB = navBarBottom()
    val statB = statusBarTop()
    Column(
        modifier = Modifier
            .fillMaxSize()
            .verticalScroll(scroll)
            .padding(top = 18.dp + statB, bottom = 96.dp + navB)
    ) {
        Column(Modifier.fillMaxWidth().padding(horizontal = 18.dp)) {
            HomeHeader()
            HeroCard(onTap = onRecord)
            StatsRow()
            Text(
                text = "为你准备",
                color = DeerColors.White,
                fontSize = 21.sp,
                fontWeight = FontWeight.ExtraBold,
                modifier = Modifier.padding(top = 22.dp, bottom = 6.dp)
            )
        }
        // 瓷砖横滑区（外层 18dp 安全区与按压时临时取消裁剪在 TilesRow 内处理）。
        TilesRow(
            onGrowth = onGrowth,
            onGallery = onGallery,
            onDestinations = onDestinations,
            onChallenges = onChallenges
        )
        Column(Modifier.fillMaxWidth().padding(horizontal = 18.dp)) {
            AchRow(onTap = onAch)
        }
    }
}

@Composable
private fun HomeHeader() {
    val now = LocalDate.now()
    val name = db().profile.name.ifEmpty { "机长" }
    val kicker = "${WD[now.dayOfWeek.value % 7]} · ${now.monthValue}.${pad(now.dayOfMonth)}"
    @Suppress("UNUSED_VARIABLE")
    val rev = uiRev
    val p = remember(rev, dayMode) { palette() }
    Row(
        modifier = Modifier.fillMaxWidth().padding(bottom = 16.dp),
        verticalAlignment = Alignment.Bottom
    ) {
        Column(modifier = Modifier.weight(1f)) {
            Text(
                text = kicker,
                color = accentInkColor(),
                fontSize = 11.sp,
                fontWeight = FontWeight.Bold,
                letterSpacing = 1.1.sp
            )
            Text(
                text = "${greeting()}，$name",
                color = DeerColors.White,
                fontSize = 33.sp,
                fontWeight = FontWeight.ExtraBold,
                modifier = Modifier.padding(top = 5.dp)
            )
        }
        DeerAvatar(
            name = name,
            avatar = db().profile.avatar,
            sz = 38.dp,
            fs = 15.sp,
            modifier = Modifier.padding(bottom = 4.dp)
        )
    }
}

@Composable
private fun HeroCard(onTap: () -> Unit) {
    @Suppress("UNUSED_VARIABLE")
    val rev = uiRev
    val day = dayMode
    val p = remember(rev, day) { palette() }
    val interaction = remember { MutableInteractionSource() }
    val pressed by interaction.collectIsPressedAsState()
    val scale = pressScale(pressed)
    val shape = RoundedCornerShape(28.dp)
    val heroStops = p.hero.map { it.second.toFloat() to hexColor(it.first) }
        .let { stops -> if (stops.last().first < 1f) stops + (1f to stops.last().second) else stops }
        .toTypedArray()
    val titleShadow: Shadow? = if (day) null else Shadow(Color.Black.copy(alpha = 0.35f), Offset(0f, 2f), 7f)
    val deerShadow: Shadow? = if (day) null else Shadow(Color.Black.copy(alpha = 0.4f), Offset(0f, 14f), 20f)
    val scrim = if (day) {
        Brush.verticalGradient(
            0f to Color.Transparent,
            0.4f to Color.Transparent,
            1f to Color.White.copy(alpha = 0.42f)
        )
    } else {
        Brush.verticalGradient(
            0f to Color.Black.copy(alpha = 0.05f),
            0.34f to Color.Transparent,
            1f to Color.Black.copy(alpha = 0.66f)
        )
    }

    BoxWithConstraints(
        modifier = Modifier
            .fillMaxWidth()
            .height(312.dp)
            .graphicsLayer {
                scaleX = scale.value
                scaleY = scale.value
            }
            .shadow(
                24.dp, shape, clip = false,
                ambientColor = DeerColors.shadow(0.8f),
                spotColor = DeerColors.shadow(0.8f)
            )
            .clip(shape)
            .border(1.dp, DeerColors.overlay(0.07f), shape)
            .pressClickable(interactionSource = interaction, indication = null, onClick = onTap)
    ) {
        val cardW = maxWidth
        Canvas(Modifier.matchParentSize()) {
            val w = size.width
            val h = size.height
            drawRect(
                brush = Brush.linearGradient(
                    *heroStops,
                    start = Offset(w * 0.12f, 0f),
                    end = Offset(w * 0.88f, h)
                )
            )
            fun blob(cx: Float, cy: Float, radius: Float, hex: String) {
                val c = hexColor(hex)
                val center = Offset(cx * w, cy * h)
                val r = radius * w
                drawCircle(
                    brush = Brush.radialGradient(
                        listOf(c, hexColor(hex, 0f)),
                        center = center,
                        radius = r
                    ),
                    radius = r,
                    center = center
                )
            }
            blob(0.16f, 0.06f, 0.62f, if (day) p.hero[0].first else p.l4)
            blob(0.90f, 0.16f, 0.58f, if (day) p.hero[1].first else p.l3)
            blob(0.74f, 1.08f, 0.66f, if (day) p.hero[2].first else p.l2)
            drawRect(brush = scrim)
        }
        Text(
            text = "鹿",
            color = if (day) Color(28, 28, 30, 26) else Color.White.copy(alpha = 0.95f),
            fontSize = 182.sp,
            fontWeight = FontWeight.ExtraBold,
            letterSpacing = (-4).sp,
            style = TextStyle(shadow = deerShadow),
            modifier = Modifier
                .offset(x = cardW * 0.5f, y = 14.dp)
                .rotate(-5f)
        )
        Column(modifier = Modifier.fillMaxSize().padding(18.dp)) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(
                    text = "DEERLY AIR",
                    color = DeerColors.OnArt2,
                    fontSize = 10.sp,
                    fontWeight = FontWeight.Medium,
                    letterSpacing = 2.sp
                )
                Spacer(Modifier.weight(1f))
                val pill = RoundedCornerShape(999.dp)
                Box(
                    modifier = Modifier
                        .clip(pill)
                        .background(if (day) Color.White.copy(alpha = 0.72f) else Color.Black.copy(alpha = 0.28f))
                        .border(1.dp, if (day) Color(28, 28, 30, 20) else Color.White.copy(alpha = 0.16f), pill)
                        .padding(horizontal = 11.dp, vertical = 4.dp)
                ) {
                    Text(
                        text = currentSkin().name,
                        color = DeerColors.OnArt,
                        fontSize = 11.5.sp,
                        fontWeight = FontWeight.Medium
                    )
                }
            }
            Spacer(Modifier.weight(1f))
            Row(
                modifier = Modifier.fillMaxWidth(),
                verticalAlignment = Alignment.Bottom
            ) {
                Column(modifier = Modifier.weight(1f)) {
                    Text(
                        text = "今天，鹿了吗？",
                        color = DeerColors.OnArt,
                        fontSize = 27.sp,
                        fontWeight = FontWeight.ExtraBold,
                        letterSpacing = (-0.8).sp,
                        style = TextStyle(shadow = titleShadow)
                    )
                    Text(
                        text = "点一下，记录这次起飞",
                        color = DeerColors.OnArt2,
                        fontSize = 12.5.sp,
                        fontWeight = FontWeight.Medium,
                        modifier = Modifier.padding(top = 4.dp)
                    )
                }
                val playShape = CircleShape
                Box(
                    modifier = Modifier
                        .size(54.dp)
                        .shadow(
                            13.dp, playShape, clip = false,
                            ambientColor = DeerColors.shadow(0.55f),
                            spotColor = DeerColors.shadow(0.55f)
                        )
                        .clip(playShape)
                        .background(if (day) Color(0xFF1C1C1E) else Color.White.copy(alpha = 0.94f)),
                    contentAlignment = Alignment.Center
                ) {
                    MiniIcon("play", if (day) Color.White else Color(0xFF1C1C1E), 23.dp)
                }
            }
        }
    }
}

@Composable
private fun StatsRow() {
    val rev = uiRev
    val litText = remember(rev) { flightDays().toString() }
    val dustLabel = remember(rev) { dustText() }
    val weekText = remember(rev) { weekInfo().total.toString() }
    Row(
        modifier = Modifier.fillMaxWidth().padding(top = 18.dp),
        horizontalArrangement = Arrangement.spacedBy(9.dp)
    ) {
        StatPrimary(
            modifier = Modifier.weight(1.08f),
            value = litText,
            label = "起飞天数",
            icon = "calendar",
            tone = if (dayMode) Color(0xFF248A3D) else Color(0xFF30D158),
            badge = if (dayMode) rgbaColor(36, 138, 61, 0.12f) else rgbaColor(48, 209, 88, 0.18f)
        )
        Column(
            modifier = Modifier.weight(1f),
            verticalArrangement = Arrangement.spacedBy(9.dp)
        ) {
            StatCompact(
                value = dustLabel,
                label = "星尘",
                icon = "star",
                tone = if (dayMode) Color(0xFFB25E00) else DeerColors.Gold,
                badge = if (dayMode) rgbaColor(178, 94, 0, 0.12f) else rgbaColor(255, 214, 10, 0.16f)
            )
            StatCompact(
                value = weekText,
                label = "本周起飞",
                icon = "plane",
                tone = if (dayMode) accentColor() else accentSoftColor(),
                badge = accentColor(0.16f)
            )
        }
    }
}

@Composable
private fun StatBadge(icon: String, tone: Color, badge: Color) {
    Box(
        modifier = Modifier
            .size(29.dp)
            .clip(RoundedCornerShape(10.dp))
            .background(badge),
        contentAlignment = Alignment.Center
    ) {
        MiniIcon(icon, tone, 16.dp)
    }
}

@Composable
private fun StatPrimary(
    modifier: Modifier,
    value: String,
    label: String,
    icon: String,
    tone: Color,
    badge: Color
) {
    val shape = RoundedCornerShape(22.dp)
    Column(
        modifier = modifier
            .height(121.dp)
            .shadow(
                18.dp, shape, clip = false,
                ambientColor = DeerColors.shadow(0.5f),
                spotColor = DeerColors.shadow(0.5f)
            )
            .clip(shape)
            .background(DeerColors.Card2)
            .border(1.dp, DeerColors.overlay(0.09f), shape)
            .padding(start = 14.dp, end = 12.dp, top = 13.dp, bottom = 14.dp),
        verticalArrangement = Arrangement.SpaceBetween,
        horizontalAlignment = Alignment.Start
    ) {
        StatBadge(icon, tone, badge)
        Column {
            Text(
                text = value,
                color = DeerColors.White,
                fontSize = 31.sp,
                fontWeight = FontWeight.ExtraBold,
                letterSpacing = (-1.2).sp
            )
            Text(
                text = label,
                color = DeerColors.Txt2,
                fontSize = 11.sp,
                fontWeight = FontWeight.Medium,
                modifier = Modifier.padding(top = 6.dp)
            )
        }
    }
}

@Composable
private fun StatCompact(value: String, label: String, icon: String, tone: Color, badge: Color) {
    val shape = RoundedCornerShape(22.dp)
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .height(56.dp)
            .shadow(
                18.dp, shape, clip = false,
                ambientColor = DeerColors.shadow(0.5f),
                spotColor = DeerColors.shadow(0.5f)
            )
            .clip(shape)
            .background(DeerColors.Card2)
            .border(1.dp, DeerColors.overlay(0.09f), shape)
            .padding(horizontal = 12.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(10.dp)
    ) {
        StatBadge(icon, tone, badge)
        Column(modifier = Modifier.weight(1f)) {
            Text(
                text = value,
                color = DeerColors.White,
                fontSize = 24.sp,
                fontWeight = FontWeight.ExtraBold,
                letterSpacing = (-0.8).sp
            )
            Text(
                text = label,
                color = DeerColors.Txt2,
                fontSize = 11.sp,
                fontWeight = FontWeight.Medium,
                modifier = Modifier.padding(top = 2.dp)
            )
        }
    }
}

@Composable
private fun TilesRow(
    onGrowth: () -> Unit,
    onGallery: () -> Unit,
    onDestinations: () -> Unit,
    onChallenges: () -> Unit
) {
    val rev = uiRev
    val scroll = rememberScrollState()
    // 当前被按住的瓷砖 key 及其索引；非空时只放开这块瓷砖所贴侧的裁剪（松手后等回弹动画结束再恢复，避免回弹途中被硬裁一下闪动）。
    var pressedTile by remember { mutableStateOf<String?>(null) }
    val pressScope = rememberCoroutineScope()
    fun pressOf(key: String): (Boolean) -> Unit = { down ->
        if (down) {
            pressedTile = key
        } else {
            pressScope.launch {
                delay(360)
                if (pressedTile == key) pressedTile = null
            }
        }
    }
    // 数据修订号不变时复用派生统计，避免每次重组都重新扫描全部记录。
    val g = remember(rev) { growthInfo() }
    val challenges = remember(rev) { weeklyChallenges() }
    val photoCount = remember(rev) { entriesWithPhotos().size }
    val destCount = remember(rev) { destinationStats().size }
    // 在绘制阶段用矩形裁剪（不重建图层、不重组）：未触碰时裁到 18dp 竖线；
    // 按住贴边瓷砖时只抛开该块外溢所需的那一小段，另一侧与其它瓷砖仍裁在 18dp 上。
    Box(
        Modifier
            .fillMaxWidth()
            .drawWithContent {
                val g = 18.dp.toPx()
                val tw = 138.dp.toPx()
                val gap = 14.dp.toPx()
                val over = 10.dp.toPx()
                var l = g
                var r = size.width - g
                val key = pressedTile
                if (key != null) {
                    val idx = when (key) {
                        "growth" -> 0
                        "gallery" -> 1
                        "destinations" -> 2
                        else -> 3
                    }
                    val x = g + idx * (tw + gap) - scroll.value
                    if (x - over < g) l = maxOf(0f, x - over)
                    if (x + tw + over > size.width - g) r = minOf(size.width, x + tw + over)
                }
                clipRect(l, 0f, r, size.height) { this@drawWithContent.drawContent() }
            }
    ) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                // 上下各留 6dp 给按压缩放（瓷砖 138dp × 1.05 约多出 3.5dp）；左右 18dp（裁剪关闭时即安全区）。
                .height(196.dp)
                .horizontalScroll(scroll)
                .padding(start = 18.dp, end = 18.dp, top = 6.dp, bottom = 6.dp),
            horizontalArrangement = Arrangement.spacedBy(14.dp)
        ) {
        TileBox(
            key = "growth",
            title = "鹿角成长",
            sub = "${g.name} · Lv.${g.level}",
            onPress = pressOf("growth"),
            onTap = onGrowth
        )
        TileBox(
            key = "gallery",
            title = "鹿相册",
            sub = "$photoCount 张照片",
            onPress = pressOf("gallery"),
            onTap = onGallery
        )
        TileBox(
            key = "destinations",
            title = "目的地收集",
            sub = "$destCount 个目的地",
            onPress = pressOf("destinations"),
            onTap = onDestinations
        )
        TileBox(
            key = "challenges",
            title = "每周挑战",
            sub = "${challenges.count { it.done }} / ${challenges.size} 完成",
            onPress = pressOf("challenges"),
            onTap = onChallenges
        )
    }
    }
}

@Composable
private fun TileBox(
    key: String,
    title: String,
    sub: String,
    onTap: () -> Unit,
    onPress: (Boolean) -> Unit = {}
) {
    val interaction = remember { MutableInteractionSource() }
    val pressed by interaction.collectIsPressedAsState()
    // 瓷砖不用松手过冲（1.095 会超出 196dp 画布 / 18dp 安全区），最大只到按下尺寸 1.05。
    val scale = pressScale(pressed, bounce = false)
    // 按下 / 松手时通知横滑区取消 / 恢复裁剪（只在状态翻转时回调，不跟随动画帧）。
    LaunchedEffect(pressed) { onPress(pressed) }
    Column(
        modifier = Modifier
            .width(138.dp)
            .graphicsLayer {
                scaleX = scale.value
                scaleY = scale.value
            }
            .pressClickable(interactionSource = interaction, indication = null, onClick = onTap)
    ) {
        TileArt(key)
        Text(
            text = title,
            color = DeerColors.White,
            fontSize = 13.5.sp,
            fontWeight = FontWeight.Medium,
            maxLines = 1,
            modifier = Modifier.padding(top = 8.dp)
        )
        if (sub.isNotEmpty()) {
            Text(
                text = sub,
                color = DeerColors.Txt2,
                fontSize = 11.5.sp,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
                modifier = Modifier.padding(top = 1.dp)
            )
        }
    }
}

@Composable
private fun TileArt(key: String) {
    // 读取 rev / dayMode：涂装与日夜切换时刷新底部渐变、线条颜色与当前等级鹿头
    val rev = uiRev
    val day = dayMode
    val level = remember(rev) { if (rev >= -1) growthInfo().level else 1 }
    val stops = tileArtStops()
    val ink = tileInkColor()
    val shape = RoundedCornerShape(22.dp)
    Box(
        modifier = Modifier
            .size(138.dp)
            .shadow(
                18.dp, shape, clip = false,
                ambientColor = DeerColors.shadow(0.6f),
                spotColor = DeerColors.shadow(0.6f)
            )
            .clip(shape)
            .background(
                Brush.linearGradient(
                    colorStops = *stops.toTypedArray(),
                    start = Offset.Zero,
                    end = Offset.Infinite
                )
            ),
        contentAlignment = Alignment.Center
    ) {
        if (key == "growth") {
            Image(
                painter = painterResource(levelArtRes(level, day)),
                contentDescription = null,
                modifier = Modifier.size(112.dp),
                contentScale = ContentScale.Fit
            )
        } else {
            Image(
                painter = painterResource(
                    when (key) {
                        "gallery" -> R.drawable.ill_album
                        "destinations" -> R.drawable.ill_pin
                        else -> R.drawable.ill_checklist
                    }
                ),
                contentDescription = null,
                modifier = Modifier.size(102.dp),
                contentScale = ContentScale.Fit,
                colorFilter = ColorFilter.tint(ink)
            )
        }
    }
}

@Composable
private fun AchRow(onTap: () -> Unit) {
    val rev = uiRev
    val list = remember(rev) { achievements() }
    val done = list.count { it.value >= it.target }
    val interaction = remember { MutableInteractionSource() }
    val pressed by interaction.collectIsPressedAsState()
    val bg = animateColorAsState(
        targetValue = if (pressed) DeerColors.overlay(0.10f) else DeerColors.overlay(0.055f),
        animationSpec = tween(110, easing = EaseOut),
        label = "achBg"
    )
    val shape = RoundedCornerShape(18.dp)
    val scale = pressScale(pressed)
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .padding(top = 6.dp)
            .graphicsLayer {
                scaleX = scale.value
                scaleY = scale.value
            }
            .clip(shape)
            .pressTintBg(bg, 18.dp)
            .border(1.dp, DeerColors.overlay(0.06f), shape)
            .pressClickable(interactionSource = interaction, indication = null, onClick = onTap)
            .padding(horizontal = 17.dp, vertical = 15.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Text(text = "查看成就", color = DeerColors.White, fontSize = 14.sp, fontWeight = FontWeight.Bold)
        Spacer(Modifier.weight(1f))
        Text(
            text = "$done / ${list.size}",
            color = DeerColors.Txt2,
            fontSize = 12.sp,
            fontWeight = FontWeight.Medium,
            modifier = Modifier.padding(end = 6.dp)
        )
        MiniIcon("chevron", DeerColors.Txt2, 15.dp)
    }
}
