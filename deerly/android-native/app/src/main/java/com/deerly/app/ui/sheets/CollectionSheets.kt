package com.deerly.app.ui.sheets

import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.deerly.app.data.C_CARD
import com.deerly.app.data.DestinationStat
import com.deerly.app.data.Entry
import com.deerly.app.data.GROWTH_LEVELS
import com.deerly.app.data.GrowthLevel
import com.deerly.app.data.destinationStats
import com.deerly.app.data.entriesWithPhotos
import com.deerly.app.data.flightDays
import com.deerly.app.data.fmtWhen
import com.deerly.app.data.growthInfo
import com.deerly.app.data.palette
import com.deerly.app.data.weeklyChallenges
import com.deerly.app.data.db
import com.deerly.app.platform.Imgs
import com.deerly.app.ui.components.AmberBtn
import com.deerly.app.ui.components.MiniIcon
import com.deerly.app.ui.components.SheetHead
import com.deerly.app.ui.components.SheetPanel
import com.deerly.app.ui.theme.DeerColors
import com.deerly.app.ui.theme.accentColor
import com.deerly.app.ui.theme.accentInkColor
import com.deerly.app.ui.theme.hexColor
import com.deerly.app.ui.theme.rgbaColor
import com.deerly.app.ui.uiRev
import kotlin.math.roundToInt

private val DEST_COLORS: List<Pair<String, String>> = listOf(
    "#0D6349" to "#052E23",
    "#2736C9" to "#0D1040",
    "#D94A64" to "#4F1F2E",
    "#4B1FD6" to "#13023F"
)

@Composable
private fun SheetScroll(
    maxH: Dp,
    fraction: Float = 0.92f,
    content: @Composable androidx.compose.foundation.layout.ColumnScope.() -> Unit
) {
    SheetPanel(maxH = maxH, fraction = fraction) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(start = 18.dp, end = 18.dp, top = 12.dp, bottom = 26.dp),
            content = content
        )
    }
}

/** 鹿角成长（对应鸿蒙 GrowthSheet.ets）。 */
@Composable
fun GrowthSheet(maxH: Dp, onClose: () -> Unit) {
    @Suppress("UNUSED_VARIABLE")
    val rev = uiRev
    val g = growthInfo()
    val p = palette()
    val days = g.days
    val total = db().entries.size
    val hours = (db().entries.sumOf { it.dur } / 60.0).roundToInt()
    var showLevels by remember { mutableStateOf(false) }

    SheetScroll(maxH) {
        if (showLevels) {
            SheetHead(kicker = "LEVEL GUIDE · ${g.level} / ${GROWTH_LEVELS.size}", onClose = { showLevels = false })
            Text(
                text = "等级总览",
                color = DeerColors.White,
                fontSize = 23.sp,
                fontWeight = FontWeight.Bold,
                modifier = Modifier.padding(top = 4.dp)
            )
            Text(
                text = "按累计起飞天数晋升，每一阶都有属于自己的台词",
                color = DeerColors.Txt2,
                fontSize = 12.sp,
                modifier = Modifier.padding(top = 4.dp, bottom = 14.dp)
            )
            for (l in GROWTH_LEVELS) {
                LevelRow(l = l, curLevel = g.level, days = days)
            }
            AmberBtn(label = "返回", modifier = Modifier.padding(top = 6.dp)) { showLevels = false }
        } else {
            SheetHead(kicker = "ANTLER GROWTH", onClose = onClose, onHelp = { showLevels = true })
            Text(
                text = "鹿角成长",
                color = DeerColors.White,
                fontSize = 23.sp,
                fontWeight = FontWeight.Bold,
                modifier = Modifier.padding(top = 4.dp, bottom = 14.dp)
            )
            // 英雄卡
            val heroShape = RoundedCornerShape(22.dp)
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .clip(heroShape)
                    .background(DeerColors.Card)
                    .background(
                        Brush.linearGradient(
                            listOf(rgbaColor(63, 201, 140, 0.20f), rgbaColor(255, 210, 122, 0.10f)),
                            start = Offset.Zero,
                            end = Offset.Infinite
                        )
                    )
                    .border(1.dp, DeerColors.overlay(0.08f), heroShape)
                    .padding(18.dp),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(16.dp)
            ) {
                Box(
                    modifier = Modifier
                        .size(62.dp)
                        .clip(RoundedCornerShape(18.dp))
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
                    Text("鹿", color = Color.White, fontSize = 32.sp, fontWeight = FontWeight.ExtraBold)
                }
                Column(modifier = Modifier.weight(1f)) {
                    Text(
                        text = "LV.${g.level} · 共 ${GROWTH_LEVELS.size} 阶",
                        color = accentInkColor(),
                        fontSize = 10.sp,
                        fontWeight = FontWeight.Bold,
                        letterSpacing = 1.2.sp
                    )
                    Text(
                        text = g.name,
                        color = DeerColors.White,
                        fontSize = 25.sp,
                        fontWeight = FontWeight.Bold,
                        modifier = Modifier.padding(top = 2.dp)
                    )
                    Text(
                        text = "“${g.quote}”",
                        color = accentInkColor(),
                        fontSize = 12.sp,
                        lineHeight = 18.sp,
                        modifier = Modifier.padding(top = 6.dp)
                    )
                    Text(
                        text = if (g.nextAt > days) "再起飞 ${g.nextAt - days} 天，晋升${g.nextName}" else "已登临鹿帝",
                        color = DeerColors.Txt2,
                        fontSize = 12.sp,
                        modifier = Modifier.padding(top = 6.dp)
                    )
                }
            }
            // 统计条
            val statShape = RoundedCornerShape(22.dp)
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(top = 14.dp)
                    .clip(statShape)
                    .background(DeerColors.Card, statShape)
                    .border(1.dp, DeerColors.overlay(0.06f), statShape)
                    .padding(top = 16.dp, bottom = 16.dp)
            ) {
                GrowthStat("$days", "起飞天数", Modifier.weight(1f))
                GrowthStat("$hours", "累计小时", Modifier.weight(1f))
                GrowthStat("$total", "总记录", Modifier.weight(1f))
            }
            // 进度卡
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(top = 14.dp)
                    .clip(RoundedCornerShape(20.dp))
                    .background(DeerColors.Card)
                    .padding(16.dp)
            ) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text("成长进度", color = DeerColors.White, fontSize = 14.sp, fontWeight = FontWeight.Medium)
                    Spacer(Modifier.weight(1f))
                    Text("${g.pct}%", color = DeerColors.Txt2, fontSize = 12.sp)
                }
                ProgressBar(
                    pct = g.pct,
                    trackHeight = 7.dp,
                    fillBrush = Brush.horizontalGradient(listOf(accentColor(), accentInkColor())),
                    modifier = Modifier.padding(top = 12.dp)
                )
            }
            // 等级总览入口
            val helpShape = RoundedCornerShape(16.dp)
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(top = 12.dp)
                    .clip(helpShape)
                    .background(accentColor(0.08f), helpShape)
                    .border(1.dp, accentColor(0.18f), helpShape)
                    .clickable { showLevels = true }
                    .padding(horizontal = 14.dp, vertical = 13.dp),
                verticalAlignment = Alignment.CenterVertically
            ) {
                MiniIcon("info", accentInkColor(), 15.dp)
                Text(
                    text = "查看全部 ${GROWTH_LEVELS.size} 阶称号与条件",
                    color = accentInkColor(),
                    fontSize = 12.5.sp,
                    modifier = Modifier.padding(start = 7.dp).weight(1f)
                )
                MiniIcon("chevron", DeerColors.Txt3, 14.dp)
            }
            AmberBtn(label = "完成", modifier = Modifier.padding(top = 14.dp)) { onClose() }
        }
    }
}

@Composable
private fun LevelRow(l: GrowthLevel, curLevel: Int, days: Int) {
    val unlocked = l.at <= days
    val isCur = l.level == curLevel
    val shape = RoundedCornerShape(16.dp)
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .padding(bottom = 8.dp)
            .alpha(if (unlocked) 1f else 0.62f)
            .clip(shape)
            .background(if (isCur) accentColor(0.10f) else DeerColors.Card, shape)
            .border(1.dp, if (isCur) accentColor(0.35f) else DeerColors.overlay(0.05f), shape)
            .padding(12.dp),
        verticalAlignment = Alignment.Top
    ) {
        Box(
            modifier = Modifier
                .size(30.dp)
                .clip(CircleShape)
                .background(if (unlocked) accentColor(0.16f) else DeerColors.overlay(0.06f)),
            contentAlignment = Alignment.Center
        ) {
            Text(
                text = "${l.level}",
                color = if (unlocked) accentInkColor() else DeerColors.Txt3,
                fontSize = 13.sp,
                fontWeight = FontWeight.Bold
            )
        }
        Column(modifier = Modifier.weight(1f).padding(start = 10.dp)) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Text(
                    text = l.name,
                    color = if (unlocked) DeerColors.White else DeerColors.Txt3,
                    fontSize = 15.sp,
                    fontWeight = FontWeight.Bold
                )
                if (isCur) {
                    Text(
                        text = "当前",
                        color = accentInkColor(),
                        fontSize = 9.5.sp,
                        fontWeight = FontWeight.Bold,
                        modifier = Modifier
                            .padding(start = 6.dp)
                            .clip(RoundedCornerShape(999.dp))
                            .background(accentColor(0.16f))
                            .padding(horizontal = 6.dp, vertical = 2.dp)
                    )
                }
                Spacer(Modifier.weight(1f))
                Text(
                    text = if (unlocked) "${l.at} 天" else "需 ${l.at} 天",
                    color = if (unlocked) DeerColors.Txt2 else DeerColors.Txt3,
                    fontSize = 11.sp
                )
            }
            Text(
                text = "“${l.quote}”",
                color = if (unlocked) DeerColors.Txt2 else DeerColors.Txt3,
                fontSize = 11.5.sp,
                lineHeight = 17.sp,
                modifier = Modifier.padding(top = 4.dp)
            )
        }
    }
}

@Composable
private fun GrowthStat(value: String, label: String, modifier: Modifier = Modifier) {
    Column(modifier = modifier, horizontalAlignment = Alignment.CenterHorizontally) {
        Text(value, color = DeerColors.White, fontSize = 27.sp, fontWeight = FontWeight.Bold)
        Text(
            label,
            color = DeerColors.Txt2,
            fontSize = 11.5.sp,
            modifier = Modifier.padding(top = 3.dp)
        )
    }
}

@Composable
private fun ProgressBar(pct: Int, trackHeight: Dp, fillBrush: Brush, modifier: Modifier = Modifier) {
    val shape = RoundedCornerShape(999.dp)
    Box(
        modifier = modifier
            .fillMaxWidth()
            .height(trackHeight)
            .clip(shape)
            .background(DeerColors.overlay(0.10f))
    ) {
        Box(
            modifier = Modifier
                .fillMaxWidth((pct / 100f).coerceIn(0f, 1f))
                .height(trackHeight)
                .clip(shape)
                .background(fillBrush)
        )
    }
}

/** 鹿相册（对应鸿蒙 GallerySheet.ets）。 */
@Composable
fun GallerySheet(maxH: Dp, onClose: () -> Unit, onOpenEntry: (String) -> Unit) {
    @Suppress("UNUSED_VARIABLE")
    val rev = uiRev
    val items = entriesWithPhotos()
    SheetScroll(maxH) {
        SheetHead(kicker = "PHOTO MEMORIES")
        Text(
            text = "鹿相册",
            color = DeerColors.White,
            fontSize = 23.sp,
            fontWeight = FontWeight.Bold,
            modifier = Modifier.padding(top = 4.dp, bottom = 14.dp)
        )
        if (items.isEmpty()) {
            Box(
                modifier = Modifier.fillMaxWidth().padding(top = 56.dp, bottom = 56.dp),
                contentAlignment = Alignment.Center
            ) {
                MiniIcon("picture", DeerColors.Txt3, 40.dp)
            }
        } else {
            for (row in items.chunked(2)) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(10.dp)
                ) {
                    for (e in row) {
                        GalleryItem(e, Modifier.weight(1f)) { onOpenEntry(e.id) }
                    }
                    if (row.size < 2) Spacer(Modifier.weight(1f))
                }
            }
        }
        AmberBtn(label = "完成", modifier = Modifier.padding(top = 4.dp)) { onClose() }
    }
}

@Composable
private fun GalleryItem(e: Entry, modifier: Modifier, onTap: () -> Unit) {
    val shape = RoundedCornerShape(18.dp)
    val bmp = remember(e.img) { Imgs.decode(e.img, 640) }
    Box(
        modifier = modifier
            .padding(bottom = 10.dp)
            .fillMaxWidth()
            .aspectRatio(1f)
            .clip(shape)
            .border(1.dp, DeerColors.overlay(0.07f), shape)
            .clickable(
                interactionSource = remember { MutableInteractionSource() },
                indication = null,
                onClick = onTap
            )
    ) {
        if (bmp != null) {
            Image(
                bitmap = bmp,
                contentDescription = null,
                modifier = Modifier.fillMaxSize().background(DeerColors.Card),
                contentScale = ContentScale.Crop
            )
        } else {
            Box(Modifier.fillMaxSize().background(DeerColors.Card))
        }
        Box(
            modifier = Modifier
                .align(Alignment.BottomStart)
                .padding(start = 8.dp, bottom = 8.dp)
                .clip(RoundedCornerShape(999.dp))
                .background(Color.Black.copy(alpha = 0.55f))
                .padding(horizontal = 8.dp, vertical = 3.dp)
        ) {
            Text(fmtWhen(e.ts), color = Color.White, fontSize = 10.sp)
        }
    }
}

/** 目的地收集（对应鸿蒙 DestinationsSheet.ets）。 */
@Composable
fun DestinationsSheet(maxH: Dp, onClose: () -> Unit, onOpenEntry: (String) -> Unit) {
    @Suppress("UNUSED_VARIABLE")
    val rev = uiRev
    val items = destinationStats()
    SheetScroll(maxH) {
        SheetHead(kicker = "DESTINATION COLLECTION")
        Text(
            text = "目的地收集",
            color = DeerColors.White,
            fontSize = 23.sp,
            fontWeight = FontWeight.Bold,
            modifier = Modifier.padding(top = 4.dp, bottom = 14.dp)
        )
        if (items.isEmpty()) {
            Box(
                modifier = Modifier.fillMaxWidth().padding(top = 56.dp, bottom = 56.dp),
                contentAlignment = Alignment.Center
            ) {
                MiniIcon("plane", DeerColors.Txt3, 40.dp)
            }
        } else {
            for (row in items.withIndex().chunked(2)) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(10.dp)
                ) {
                    for ((i, d) in row) {
                        DestCard(d, i, Modifier.weight(1f)) { onOpenEntry(d.id) }
                    }
                    if (row.size < 2) Spacer(Modifier.weight(1f))
                }
            }
        }
        AmberBtn(label = "完成", modifier = Modifier.padding(top = 4.dp)) { onClose() }
    }
}

@Composable
private fun DestCard(d: DestinationStat, index: Int, modifier: Modifier, onTap: () -> Unit) {
    val pair = DEST_COLORS[index % DEST_COLORS.size]
    val shape = RoundedCornerShape(18.dp)
    Column(
        modifier = modifier
            .padding(bottom = 10.dp)
            .height(112.dp)
            .clip(shape)
            .background(
                Brush.linearGradient(
                    listOf(hexColor(pair.first), hexColor(pair.second)),
                    start = Offset.Zero,
                    end = Offset.Infinite
                ),
                shape
            )
            .border(1.dp, DeerColors.overlay(0.08f), shape)
            .clickable(
                interactionSource = remember { MutableInteractionSource() },
                indication = null,
                onClick = onTap
            )
            .padding(14.dp),
        verticalArrangement = Arrangement.Bottom,
        horizontalAlignment = Alignment.Start
    ) {
        Text("→", color = DeerColors.overlay(0.60f), fontSize = 20.sp)
        Text(
            text = d.name,
            color = DeerColors.White,
            fontSize = 16.sp,
            fontWeight = FontWeight.Bold,
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
            modifier = Modifier.padding(top = 5.dp)
        )
        Text(
            text = "${d.count} 次",
            color = DeerColors.overlay(0.62f),
            fontSize = 11.sp,
            modifier = Modifier.padding(top = 2.dp)
        )
    }
}

/** 每周挑战（对应鸿蒙 ChallengesSheet.ets）。 */
@Composable
fun ChallengesSheet(maxH: Dp, onClose: () -> Unit) {
    @Suppress("UNUSED_VARIABLE")
    val rev = uiRev
    val items = weeklyChallenges()
    SheetScroll(maxH) {
        SheetHead(kicker = "WEEKLY CHALLENGES")
        Text(
            text = "每周挑战",
            color = DeerColors.White,
            fontSize = 23.sp,
            fontWeight = FontWeight.Bold,
            modifier = Modifier.padding(top = 4.dp, bottom = 14.dp)
        )
        Column(
            modifier = Modifier.fillMaxWidth().padding(top = 12.dp),
            verticalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            for (c in items) {
                val shape = RoundedCornerShape(18.dp)
                Column(
                    modifier = Modifier
                        .fillMaxWidth()
                        .clip(shape)
                        .background(
                            if (c.done) rgbaColor(63, 201, 140, 0.09f) else DeerColors.Card,
                            shape
                        )
                        .border(
                            1.dp,
                            if (c.done) rgbaColor(63, 201, 140, 0.28f) else DeerColors.overlay(0.06f),
                            shape
                        )
                        .padding(14.dp)
                ) {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Text(
                            text = c.name,
                            color = DeerColors.White,
                            fontSize = 14.sp,
                            fontWeight = FontWeight.Medium
                        )
                        Spacer(Modifier.weight(1f))
                        Text("${c.value} / ${c.target}", color = DeerColors.Txt2, fontSize = 12.sp)
                    }
                    ProgressBar(
                        pct = c.pct,
                        trackHeight = 7.dp,
                        fillBrush = Brush.horizontalGradient(
                            if (c.done) listOf(Color(0xFF3FC98C), Color(0xFF7BE7B8))
                            else listOf(accentColor(), accentInkColor())
                        ),
                        modifier = Modifier.padding(top = 10.dp)
                    )
                }
            }
        }
        AmberBtn(label = "完成", modifier = Modifier.padding(top = 14.dp)) { onClose() }
    }
}
