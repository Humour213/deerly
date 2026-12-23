package com.deerly.app.ui.screens

import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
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
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.rotate
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Shadow
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.deerly.app.data.WD
import com.deerly.app.data.C_CARD2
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
import com.deerly.app.data.weeklyChallenges
import com.deerly.app.data.weekInfo
import com.deerly.app.ui.components.MiniIcon
import com.deerly.app.ui.components.navBarBottom
import com.deerly.app.ui.components.statusBarTop
import com.deerly.app.ui.theme.DeerColors
import com.deerly.app.ui.theme.accentColor
import com.deerly.app.ui.theme.accentInkColor
import com.deerly.app.ui.theme.accentSoftColor
import com.deerly.app.ui.theme.hexColor
import com.deerly.app.ui.theme.rgbaColor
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
            .padding(start = 18.dp, end = 18.dp, top = 18.dp + statB, bottom = 96.dp + navB)
    ) {
        HomeHeader()
        HeroCard(onTap = onRecord)
        StatsRow()
        Text(
            text = "为你准备",
            color = DeerColors.White,
            fontSize = 21.sp,
            fontWeight = FontWeight.ExtraBold,
            modifier = Modifier.padding(top = 22.dp, bottom = 12.dp)
        )
        TilesRow(
            onGrowth = onGrowth,
            onGallery = onGallery,
            onDestinations = onDestinations,
            onChallenges = onChallenges
        )
        AchRow(onTap = onAch)
    }
}

@Composable
private fun HomeHeader() {
    val now = LocalDate.now()
    val name = db().profile.name.ifEmpty { "机长" }
    val kicker = "${WD[now.dayOfWeek.value % 7]} · ${now.monthValue}.${pad(now.dayOfMonth)}"
    @Suppress("UNUSED_VARIABLE")
    val rev = uiRev
    val p = remember(rev) { palette() }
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
        Box(
            modifier = Modifier
                .padding(bottom = 4.dp)
                .size(38.dp)
                .clip(CircleShape)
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
            Text(
                text = name.take(1).ifEmpty { "机" },
                color = DeerColors.White,
                fontSize = 15.sp,
                fontWeight = FontWeight.Bold
            )
        }
    }
}

@Composable
private fun HeroCard(onTap: () -> Unit) {
    @Suppress("UNUSED_VARIABLE")
    val rev = uiRev
    val p = remember(rev) { palette() }
    val interaction = remember { MutableInteractionSource() }
    val pressed by interaction.collectIsPressedAsState()
    val scale by animateFloatAsState(
        targetValue = if (pressed) 0.972f else 1f,
        animationSpec = tween(200, easing = SpringEase),
        label = "heroScale"
    )
    val shape = RoundedCornerShape(28.dp)
    val heroStops = p.hero.map { it.second.toFloat() to hexColor(it.first) }
        .let { stops -> if (stops.last().first < 1f) stops + (1f to stops.last().second) else stops }
        .toTypedArray()
    val titleShadow = Shadow(Color.Black.copy(alpha = 0.35f), Offset(0f, 2f), 7f)
    val deerShadow = Shadow(Color.Black.copy(alpha = 0.4f), Offset(0f, 14f), 20f)

    BoxWithConstraints(
        modifier = Modifier
            .fillMaxWidth()
            .height(312.dp)
            .graphicsLayer {
                scaleX = scale
                scaleY = scale
            }
            .shadow(
                24.dp, shape, clip = false,
                ambientColor = Color.Black.copy(alpha = 0.8f),
                spotColor = Color.Black.copy(alpha = 0.8f)
            )
            .clip(shape)
            .clickable(interactionSource = interaction, indication = null, onClick = onTap)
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
            blob(0.16f, 0.06f, 0.62f, p.l4)
            blob(0.90f, 0.16f, 0.58f, p.l3)
            blob(0.74f, 1.08f, 0.66f, p.l2)
            drawRect(
                brush = Brush.verticalGradient(
                    0f to Color.Black.copy(alpha = 0.05f),
                    0.34f to Color.Transparent,
                    1f to Color.Black.copy(alpha = 0.66f)
                )
            )
        }
        Text(
            text = "鹿",
            color = Color.White.copy(alpha = 0.95f),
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
                    color = Color.White.copy(alpha = 0.88f),
                    fontSize = 10.sp,
                    fontWeight = FontWeight.Medium,
                    letterSpacing = 2.sp
                )
                Spacer(Modifier.weight(1f))
                val pill = RoundedCornerShape(999.dp)
                Box(
                    modifier = Modifier
                        .clip(pill)
                        .background(Color.Black.copy(alpha = 0.30f))
                        .border(1.dp, Color.White.copy(alpha = 0.18f), pill)
                        .padding(horizontal = 11.dp, vertical = 4.dp)
                ) {
                    Text(
                        text = currentSkin().name,
                        color = Color.White,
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
                        color = Color.White,
                        fontSize = 27.sp,
                        fontWeight = FontWeight.ExtraBold,
                        letterSpacing = (-0.8).sp,
                        style = TextStyle(shadow = titleShadow)
                    )
                    Text(
                        text = "点一下，记录这次起飞",
                        color = Color.White.copy(alpha = 0.82f),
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
                            ambientColor = Color.Black.copy(alpha = 0.55f),
                            spotColor = Color.Black.copy(alpha = 0.55f)
                        )
                        .clip(playShape)
                        .background(Color.White.copy(alpha = 0.94f)),
                    contentAlignment = Alignment.Center
                ) {
                    MiniIcon("play", Color(0xFF101012), 23.dp)
                }
            }
        }
    }
}

@Composable
private fun StatsRow() {
    Row(
        modifier = Modifier.fillMaxWidth().padding(top = 18.dp),
        horizontalArrangement = Arrangement.spacedBy(9.dp)
    ) {
        StatPrimary(
            modifier = Modifier.weight(1.08f),
            value = flightDays().toString(),
            label = "起飞天数",
            icon = "calendar",
            tone = Color(0xFF7BE7B8),
            badge = rgbaColor(63, 201, 140, 0.20f)
        )
        Column(
            modifier = Modifier.weight(1f),
            verticalArrangement = Arrangement.spacedBy(9.dp)
        ) {
            StatCompact(
                value = dustText(),
                label = "星尘",
                icon = "star",
                tone = DeerColors.Gold,
                badge = rgbaColor(255, 210, 122, 0.18f)
            )
            StatCompact(
                value = weekInfo().total.toString(),
                label = "本周起飞",
                icon = "plane",
                tone = accentSoftColor(),
                badge = accentColor(0.18f)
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
                ambientColor = Color.Black.copy(alpha = 0.5f),
                spotColor = Color.Black.copy(alpha = 0.5f)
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
                ambientColor = Color.Black.copy(alpha = 0.5f),
                spotColor = Color.Black.copy(alpha = 0.5f)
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
    val scroll = rememberScrollState()
    val g = growthInfo()
    val challenges = weeklyChallenges()
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .height(184.dp)
            .horizontalScroll(scroll)
            .padding(end = 18.dp),
        horizontalArrangement = Arrangement.spacedBy(14.dp)
    ) {
        TileBox(
            key = "growth",
            title = "鹿角成长",
            sub = "${g.name} · Lv.${g.level}",
            onTap = onGrowth
        )
        TileBox(
            key = "gallery",
            title = "鹿相册",
            sub = "${entriesWithPhotos().size} 张照片",
            onTap = onGallery
        )
        TileBox(
            key = "destinations",
            title = "目的地收集",
            sub = "${destinationStats().size} 个目的地",
            onTap = onDestinations
        )
        TileBox(
            key = "challenges",
            title = "每周挑战",
            sub = "${challenges.count { it.done }} / ${challenges.size} 完成",
            onTap = onChallenges
        )
    }
}

@Composable
private fun TileBox(key: String, title: String, sub: String, onTap: () -> Unit) {
    val interaction = remember { MutableInteractionSource() }
    val pressed by interaction.collectIsPressedAsState()
    val scale by animateFloatAsState(
        targetValue = if (pressed) 0.95f else 1f,
        animationSpec = tween(160, easing = SpringEase),
        label = "tileScale"
    )
    Column(
        modifier = Modifier
            .width(138.dp)
            .graphicsLayer {
                scaleX = scale
                scaleY = scale
            }
            .clickable(interactionSource = interaction, indication = null, onClick = onTap)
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
    @Suppress("UNUSED_VARIABLE")
    val rev = uiRev
    val shape = RoundedCornerShape(22.dp)
    val stops: Array<Pair<Float, Color>> = when (key) {
        "growth" -> arrayOf(0f to Color(0xFF3FC98C), 0.58f to Color(0xFF0D6349), 1f to Color(0xFF052E23))
        "gallery" -> arrayOf(0f to accentColor(), 1f to Color(0xFF4B0D1B))
        "destinations" -> arrayOf(0f to Color(0xFF2C6BFF), 1f to Color(0xFF101C55))
        else -> arrayOf(0f to Color(0xFF6D3BD1), 1f to Color(0xFF24113F))
    }
    val blob: Color = when (key) {
        "growth" -> DeerColors.Gold
        "gallery" -> accentSoftColor()
        "destinations" -> Color(0xFF6FE0FF)
        else -> Color(0xFFB48CFF)
    }
    val icon: String = when (key) {
        "growth" -> "leaf"
        "gallery" -> "picture"
        "destinations" -> "plane"
        else -> "calendar"
    }
    val iconSize = if (key == "destinations") 64.dp else 66.dp
    Box(
        modifier = Modifier
            .size(138.dp)
            .shadow(
                18.dp, shape, clip = false,
                ambientColor = Color.Black.copy(alpha = 0.6f),
                spotColor = Color.Black.copy(alpha = 0.6f)
            )
            .clip(shape)
            .background(
                Brush.linearGradient(
                    *stops,
                    start = Offset.Zero,
                    end = Offset.Infinite
                )
            ),
        contentAlignment = Alignment.Center
    ) {
        Canvas(Modifier.matchParentSize()) {
            val w = size.width
            val h = size.height
            val center = Offset(0.18f * w, 0.08f * h)
            val r = 0.58f * w
            drawCircle(
                brush = Brush.radialGradient(
                    listOf(blob, blob.copy(alpha = 0f)),
                    center = center,
                    radius = r
                ),
                radius = r,
                center = center
            )
        }
        if (key == "growth") {
            AntlerEmblem(growthInfo().level)
        } else {
            MiniIcon(icon, Color.White, iconSize)
        }
    }
}

/** 鹿角徽章：主角随等级长出新枝（Lv.2 / 4 / 7 / 10 各长一对），与鸿蒙 HomeView.tileArtGrowth 对齐。 */
@Composable
private fun AntlerEmblem(level: Int) {
    val beam = Color(0xFFF2FFF9)
    val tine = Color(0xFFE4FFF4)
    Box(modifier = Modifier.size(138.dp)) {
        AntlerBar(52f, 37f, 8f, 58f, -26f, beam)
        AntlerBar(78f, 37f, 8f, 58f, 26f, beam)
        if (level >= 2) {
            AntlerBar(41f, 43f, 6f, 30f, -40f, tine)
            AntlerBar(91f, 43f, 6f, 30f, 40f, tine)
        }
        if (level >= 4) {
            AntlerBar(37.25f, 29f, 5.5f, 24f, -30f, tine)
            AntlerBar(95.25f, 29f, 5.5f, 24f, 30f, tine)
        }
        if (level >= 7) {
            AntlerBar(42.5f, 17f, 5f, 20f, -8f, tine)
            AntlerBar(90.5f, 17f, 5f, 20f, 8f, tine)
        }
        if (level >= 10) {
            AntlerBar(51.25f, 72f, 5.5f, 20f, -70f, tine)
            AntlerBar(81.25f, 72f, 5.5f, 20f, 70f, tine)
        }
        Box(
            modifier = Modifier
                .offset(56.dp, 95.dp)
                .size(26.dp, 17.dp)
                .clip(RoundedCornerShape(10.dp))
                .background(beam)
        )
    }
}

@Composable
private fun AntlerBar(x: Float, y: Float, w: Float, h: Float, deg: Float, color: Color) {
    Box(
        modifier = Modifier
            .offset(x.dp, y.dp)
            .size(w.dp, h.dp)
            .rotate(deg)
            .clip(RoundedCornerShape((w / 2f).dp))
            .background(color)
    )
}

@Composable
private fun AchRow(onTap: () -> Unit) {
    val list = achievements()
    val done = list.count { it.value >= it.target }
    val interaction = remember { MutableInteractionSource() }
    val pressed by interaction.collectIsPressedAsState()
    val bg by animateColorAsState(
        targetValue = if (pressed) DeerColors.overlay(0.10f) else DeerColors.overlay(0.055f),
        animationSpec = tween(110, easing = EaseOut),
        label = "achBg"
    )
    val shape = RoundedCornerShape(18.dp)
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .padding(top = 12.dp)
            .clip(shape)
            .background(bg)
            .border(1.dp, DeerColors.overlay(0.06f), shape)
            .clickable(interactionSource = interaction, indication = null, onClick = onTap)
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
