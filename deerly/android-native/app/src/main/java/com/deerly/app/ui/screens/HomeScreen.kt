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
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Shadow
import androidx.compose.ui.graphics.drawscope.Stroke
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
import com.deerly.app.ui.theme.dayMode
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
                color = DeerColors.OnArt,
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
    val day = dayMode
    val p = remember(rev, day) { palette() }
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
                scaleX = scale
                scaleY = scale
            }
            .shadow(
                24.dp, shape, clip = false,
                ambientColor = DeerColors.shadow(0.8f),
                spotColor = DeerColors.shadow(0.8f)
            )
            .clip(shape)
            .border(1.dp, DeerColors.overlay(0.07f), shape)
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
            blob(0.16f, 0.06f, 0.62f, if (day) p.hero[0].first else p.l4)
            blob(0.90f, 0.16f, 0.58f, if (day) p.hero[1].first else p.l3)
            blob(0.74f, 1.08f, 0.66f, if (day) p.hero[2].first else p.l2)
            drawRect(brush = scrim)
        }
        Text(
            text = "鹿",
            color = if (day) Color(16, 46, 35, 214) else Color.White.copy(alpha = 0.95f),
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
                        .background(if (day) Color.White.copy(alpha = 0.72f) else Color.Black.copy(alpha = 0.30f))
                        .border(1.dp, if (day) Color(20, 38, 31, 26) else Color.White.copy(alpha = 0.18f), pill)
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
                        .background(if (day) Color(0xFF14261F) else Color.White.copy(alpha = 0.94f)),
                    contentAlignment = Alignment.Center
                ) {
                    MiniIcon("play", if (day) Color(0xFFF4FFFA) else Color(0xFF101012), 23.dp)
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
            tone = if (dayMode) Color(0xFF0FA36B) else Color(0xFF7BE7B8),
            badge = if (dayMode) rgbaColor(15, 163, 107, 0.16f) else rgbaColor(63, 201, 140, 0.20f)
        )
        Column(
            modifier = Modifier.weight(1f),
            verticalArrangement = Arrangement.spacedBy(9.dp)
        ) {
            StatCompact(
                value = dustText(),
                label = "星尘",
                icon = "star",
                tone = if (dayMode) Color(0xFFE08A0B) else DeerColors.Gold,
                badge = if (dayMode) rgbaColor(224, 138, 11, 0.16f) else rgbaColor(255, 210, 122, 0.18f)
            )
            StatCompact(
                value = weekInfo().total.toString(),
                label = "本周起飞",
                icon = "plane",
                tone = accentSoftColor(),
                badge = if (dayMode) accentColor(0.16f) else accentColor(0.18f)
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
            .background(if (dayMode) DeerColors.Card else DeerColors.Card2)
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
            .background(if (dayMode) DeerColors.Card else DeerColors.Card2)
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
    val day = dayMode
    val shape = RoundedCornerShape(22.dp)
    val stops: Array<Pair<Float, Color>> = when (key) {
        "growth" -> if (day) arrayOf(0f to Color(0xFFB9ECCF), 0.58f to Color(0xFF7FD8AF), 1f to Color(0xFF4FBE93))
        else arrayOf(0f to Color(0xFF3FC98C), 0.58f to Color(0xFF0D6349), 1f to Color(0xFF052E23))
        "gallery" -> if (day) arrayOf(0f to Color(0xFFFFC97A), 1f to Color(0xFFF0954A))
        else arrayOf(0f to accentColor(), 1f to Color(0xFF4B0D1B))
        "destinations" -> if (day) arrayOf(0f to Color(0xFFA9CCFF), 1f to Color(0xFF6E9BF0))
        else arrayOf(0f to Color(0xFF2C6BFF), 1f to Color(0xFF101C55))
        else -> if (day) arrayOf(0f to Color(0xFFD4BDFF), 1f to Color(0xFF9B7AE8))
        else arrayOf(0f to Color(0xFF6D3BD1), 1f to Color(0xFF24113F))
    }
    val blob: Color = when (key) {
        "growth" -> if (day) Color(0xFFFFF3C4) else DeerColors.Gold
        "gallery" -> if (day) Color(0xFFFFE6C4) else accentSoftColor()
        "destinations" -> if (day) Color(0xFFD6E8FF) else Color(0xFF6FE0FF)
        else -> if (day) Color(0xFFEDE3FF) else Color(0xFFB48CFF)
    }
    val icon: String = when (key) {
        "growth" -> "leaf"
        "gallery" -> "picture"
        "destinations" -> "plane"
        else -> "calendar"
    }
    val iconColor: Color = when {
        !day -> Color.White
        key == "gallery" -> Color(0xFF5A2C05)
        key == "destinations" -> Color(0xFF17356F)
        else -> Color(0xFF3A1D78)
    }
    val iconSize = if (key == "destinations") 64.dp else 66.dp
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
            MiniIcon(icon, iconColor, iconSize)
        }
    }
}

/**
 * 鹿角徽章（重绘版）：浅色圆形徽章底 + 细环，中央为实心鹿头剪影与左右对称鹿角；
 * 随等级在 Lv.2 / 4 / 7 各长出一支向上弯的角枝，Lv.10 顶部点亮四角星芒。
 * 与鸿蒙 HomeView.drawAntler 同一套 138×138 坐标。
 */
@Composable
private fun AntlerEmblem(level: Int) {
    val day = dayMode
    val ink = if (day) Color(0xFF0B5A41) else Color(0xFFF4FFFA)
    Canvas(modifier = Modifier.size(138.dp)) {
        val s = size.width / 138f
        fun stroke(w: Float, build: Path.() -> Unit) {
            drawPath(
                path = Path().apply(build),
                color = ink,
                style = Stroke(width = w * s, cap = StrokeCap.Round, join = StrokeJoin.Round)
            )
        }
        // 圆形徽章底 + 细描边
        drawCircle(
            color = if (day) Color(255, 255, 255, 150) else Color.White.copy(alpha = 0.12f),
            radius = 52f * s,
            center = Offset(69f * s, 74f * s)
        )
        drawCircle(
            color = if (day) Color(11, 90, 65, 52) else Color.White.copy(alpha = 0.18f),
            radius = 52f * s,
            center = Offset(69f * s, 74f * s),
            style = Stroke(width = 1.4f * s)
        )
        // 左右鹿角主梁
        stroke(8f) {
            moveTo(62f * s, 86f * s)
            cubicTo(60f * s, 76f * s, 52f * s, 72f * s, 50f * s, 60f * s)
            cubicTo(49f * s, 50f * s, 50f * s, 42f * s, 46f * s, 30f * s)
        }
        stroke(8f) {
            moveTo(76f * s, 86f * s)
            cubicTo(78f * s, 76f * s, 86f * s, 72f * s, 88f * s, 60f * s)
            cubicTo(89f * s, 50f * s, 88f * s, 42f * s, 92f * s, 30f * s)
        }
        if (level >= 2) {
            stroke(6.5f) {
                moveTo(53f * s, 68f * s)
                quadraticTo(42f * s, 65f * s, 33f * s, 49f * s)
            }
            stroke(6.5f) {
                moveTo(85f * s, 68f * s)
                quadraticTo(96f * s, 65f * s, 105f * s, 49f * s)
            }
        }
        if (level >= 4) {
            stroke(6.5f) {
                moveTo(50f * s, 52f * s)
                quadraticTo(41f * s, 46f * s, 34f * s, 34f * s)
            }
            stroke(6.5f) {
                moveTo(88f * s, 52f * s)
                quadraticTo(97f * s, 46f * s, 104f * s, 34f * s)
            }
        }
        if (level >= 7) {
            stroke(6.5f) {
                moveTo(48f * s, 40f * s)
                quadraticTo(42f * s, 34f * s, 39f * s, 26f * s)
            }
            stroke(6.5f) {
                moveTo(90f * s, 40f * s)
                quadraticTo(96f * s, 34f * s, 99f * s, 26f * s)
            }
        }
        // 鹿头剪影（双耳 + 收窄吻部）
        val head = Path().apply {
            moveTo(69f * s, 83f * s)
            cubicTo(65f * s, 83f * s, 62f * s, 84f * s, 59f * s, 86f * s)
            lineTo(41f * s, 78f * s)
            cubicTo(38f * s, 77f * s, 37f * s, 80f * s, 40f * s, 83f * s)
            lineTo(52f * s, 92f * s)
            cubicTo(51f * s, 101f * s, 58f * s, 112f * s, 69f * s, 112f * s)
            cubicTo(80f * s, 112f * s, 87f * s, 101f * s, 86f * s, 92f * s)
            lineTo(98f * s, 83f * s)
            cubicTo(101f * s, 80f * s, 100f * s, 77f * s, 97f * s, 78f * s)
            lineTo(79f * s, 86f * s)
            cubicTo(76f * s, 84f * s, 73f * s, 83f * s, 69f * s, 83f * s)
            close()
        }
        drawPath(head, ink)
        // 镂空眼睛：白天白色亮点，黑夜深绿眼窝
        val eye = if (day) Color(255, 255, 255, 219) else Color(0xFF0A3E2E)
        drawCircle(color = eye, radius = 2.4f * s, center = Offset(62.5f * s, 94f * s))
        drawCircle(color = eye, radius = 2.4f * s, center = Offset(75.5f * s, 94f * s))
        // Lv.10 顶部星芒
        if (level >= 10) {
            val star = Path().apply {
                moveTo(69f * s, 14f * s)
                quadraticTo(71f * s, 20f * s, 77f * s, 22f * s)
                quadraticTo(71f * s, 24f * s, 69f * s, 30f * s)
                quadraticTo(67f * s, 24f * s, 61f * s, 22f * s)
                quadraticTo(67f * s, 20f * s, 69f * s, 14f * s)
                close()
            }
            drawPath(star, ink)
        }
    }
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
