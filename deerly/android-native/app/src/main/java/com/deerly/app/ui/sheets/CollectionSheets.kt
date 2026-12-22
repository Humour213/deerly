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
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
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
                .verticalScroll(rememberScrollState())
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
    val days = flightDays()
    val total = db().entries.size
    val hours = (db().entries.sumOf { it.dur } / 60.0).roundToInt()

    SheetScroll(maxH) {
        SheetHead(kicker = "ANTLER GROWTH", onClose = onClose)
        Text(
            text = "鹿角成长",
            color = Color.White,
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
                .background(hexColor(C_CARD))
                .background(
                    Brush.linearGradient(
                        listOf(rgbaColor(63, 201, 140, 0.20f), rgbaColor(255, 210, 122, 0.10f)),
                        start = Offset.Zero,
                        end = Offset.Infinite
                    )
                )
                .border(1.dp, Color.White.copy(alpha = 0.08f), heroShape)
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
            Column {
                Text(
                    text = "LV.${g.level}",
                    color = accentInkColor(),
                    fontSize = 10.sp,
                    fontWeight = FontWeight.Bold,
                    letterSpacing = 1.2.sp
                )
                Text(
                    text = g.name,
                    color = Color.White,
                    fontSize = 25.sp,
                    fontWeight = FontWeight.Bold,
                    modifier = Modifier.padding(top = 2.dp)
                )
                Text(
                    text = if (g.nextAt > days) "再起飞 ${g.nextAt - days} 天，长成${g.nextName}" else "已长成鹿王",
                    color = DeerColors.Txt2,
                    fontSize = 12.sp,
                    modifier = Modifier.padding(top = 2.dp)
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
                .background(hexColor(C_CARD), statShape)
                .border(1.dp, Color.White.copy(alpha = 0.06f), statShape)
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
                .background(hexColor(C_CARD))
                .padding(16.dp)
        ) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text("成长进度", color = Color.White, fontSize = 14.sp, fontWeight = FontWeight.Medium)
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
        AmberBtn(label = "完成", modifier = Modifier.padding(top = 14.dp)) { onClose() }
    }
}

@Composable
private fun GrowthStat(value: String, label: String, modifier: Modifier = Modifier) {
    Column(modifier = modifier, horizontalAlignment = Alignment.CenterHorizontally) {
        Text(value, color = Color.White, fontSize = 27.sp, fontWeight = FontWeight.Bold)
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
            .background(Color.White.copy(alpha = 0.10f))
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
        SheetHead(kicker = "PHOTO MEMORIES", onClose = onClose)
        Text(
            text = "鹿相册",
            color = Color.White,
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
            .border(1.dp, Color.White.copy(alpha = 0.07f), shape)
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
                modifier = Modifier.fillMaxSize().background(hexColor(C_CARD)),
                contentScale = ContentScale.Crop
            )
        } else {
            Box(Modifier.fillMaxSize().background(hexColor(C_CARD)))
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
        SheetHead(kicker = "DESTINATION COLLECTION", onClose = onClose)
        Text(
            text = "目的地收集",
            color = Color.White,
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
            .border(1.dp, Color.White.copy(alpha = 0.08f), shape)
            .clickable(
                interactionSource = remember { MutableInteractionSource() },
                indication = null,
                onClick = onTap
            )
            .padding(14.dp),
        verticalArrangement = Arrangement.Bottom,
        horizontalAlignment = Alignment.Start
    ) {
        Text("→", color = Color.White.copy(alpha = 0.60f), fontSize = 20.sp)
        Text(
            text = d.name,
            color = Color.White,
            fontSize = 16.sp,
            fontWeight = FontWeight.Bold,
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
            modifier = Modifier.padding(top = 5.dp)
        )
        Text(
            text = "${d.count} 次",
            color = Color.White.copy(alpha = 0.62f),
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
        SheetHead(kicker = "WEEKLY CHALLENGES", onClose = onClose)
        Text(
            text = "每周挑战",
            color = Color.White,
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
                            if (c.done) rgbaColor(63, 201, 140, 0.09f) else hexColor(C_CARD),
                            shape
                        )
                        .border(
                            1.dp,
                            if (c.done) rgbaColor(63, 201, 140, 0.28f) else Color.White.copy(alpha = 0.06f),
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
                            color = Color.White,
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
