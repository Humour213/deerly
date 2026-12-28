@file:OptIn(androidx.compose.foundation.layout.ExperimentalLayoutApi::class)

package com.deerly.app.ui.screens

import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.deerly.app.data.Entry
import com.deerly.app.data.MOODS
import com.deerly.app.data.WD
import com.deerly.app.data.db
import com.deerly.app.data.dayKey
import com.deerly.app.data.fmtDur
import com.deerly.app.data.fmtHM
import com.deerly.app.data.fmtWhen
import com.deerly.app.data.logArtOf
import com.deerly.app.data.pad
import com.deerly.app.data.siteLabel
import com.deerly.app.data.todayKey
import com.deerly.app.data.weekInfo
import com.deerly.app.platform.Imgs
import com.deerly.app.platform.LocalUi
import com.deerly.app.ui.components.DeerInput
import com.deerly.app.ui.components.MiniIcon
import com.deerly.app.ui.components.SiteIcon
import com.deerly.app.ui.components.SwipeCard
import com.deerly.app.ui.components.navBarBottom
import com.deerly.app.ui.components.statusBarTop
import com.deerly.app.ui.theme.DeerColors
import com.deerly.app.ui.theme.dayMode
import com.deerly.app.ui.theme.accentColor
import com.deerly.app.ui.theme.accentInkColor
import com.deerly.app.ui.theme.hexColor
import com.deerly.app.ui.theme.rgbaColor
import com.deerly.app.ui.components.pressScale
import com.deerly.app.ui.uiRev
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId

private val EaseOut = CubicBezierEasing(0f, 0f, 0.58f, 1f)

private data class CalCell(
    val key: String,
    val day: Int,
    val blank: Boolean,
    val count: Int,
    val today: Boolean,
    val future: Boolean
)

internal fun matchesKw(e: Entry, kw: String): Boolean {
    val k = kw.trim().lowercase()
    if (k.isEmpty()) return true
    val hay = (
        e.note + " " + e.tags.joinToString(" ") + " " + e.dest + " " + e.site + " " + e.url + " " +
            (MOODS.getOrNull(e.mood) ?: "")
        ).lowercase()
    return hay.contains(k)
}

private fun calCells(offset: Int, entries: List<Entry>, kw: String): List<CalCell> {
    val cur = LocalDate.now().withDayOfMonth(1).plusMonths(offset.toLong())
    val y = cur.year
    val m = cur.monthValue
    val counts = HashMap<String, Int>()
    for (e in entries) {
        if (!matchesKw(e, kw)) continue
        val k = dayKey(e.ts)
        counts[k] = (counts[k] ?: 0) + 1
    }
    val lead = cur.dayOfWeek.value - 1
    val days = cur.lengthOfMonth()
    val todayK = todayKey()
    val today = LocalDate.now()
    val out = mutableListOf<CalCell>()
    repeat(lead) { out.add(CalCell("", 0, true, 0, false, false)) }
    for (d in 1..days) {
        val k = "$y-${pad(m)}-${pad(d)}"
        val c = counts[k] ?: 0
        val isToday = k == todayK
        val future = c == 0 && !isToday && LocalDate.of(y, m, d).isAfter(today)
        out.add(CalCell(k, d, false, c, isToday, future))
    }
    val cells = ((lead + days + 6) / 7) * 7
    while (out.size < cells) out.add(CalCell("", 0, true, 0, false, false))
    return out
}

private fun calInfo(offset: Int, entries: List<Entry>, kw: String): IntArray {
    val cur = LocalDate.now().withDayOfMonth(1).plusMonths(offset.toLong())
    val y = cur.year
    val m = cur.monthValue
    var total = 0
    val seen = HashSet<String>()
    for (e in entries) {
        if (!matchesKw(e, kw)) continue
        val d = Instant.ofEpochMilli(e.ts).atZone(ZoneId.systemDefault())
        if (d.year == y && d.monthValue == m) {
            total++
            seen.add(dayKey(e.ts))
        }
    }
    return intArrayOf(total, seen.size)
}

private fun cellBg(c: CalCell): Color {
    return when {
        c.count >= 3 -> if (dayMode) rgbaColor(255, 59, 48, 0.14f) else rgbaColor(255, 69, 58, 0.22f)
        c.count == 2 -> if (dayMode) rgbaColor(255, 149, 0, 0.18f) else rgbaColor(255, 159, 10, 0.20f)
        c.count == 1 -> if (dayMode) rgbaColor(52, 199, 89, 0.16f) else rgbaColor(48, 209, 88, 0.18f)
        else -> Color.Transparent
    }
}

private fun cellFg(c: CalCell): Color {
    return when {
        c.count >= 3 -> if (dayMode) Color(0xFFD70015) else Color(0xFFFF6961)
        c.count == 2 -> if (dayMode) Color(0xFFB25000) else Color(0xFFFFB340)
        c.count == 1 -> if (dayMode) Color(0xFF248A3D) else Color(0xFF5BE38C)
        c.future -> DeerColors.Txt3
        else -> DeerColors.Txt2
    }
}

internal fun logMeta(e: Entry): String {
    val d = Instant.ofEpochMilli(e.ts).atZone(ZoneId.systemDefault())
    return "${d.monthValue}.${pad(d.dayOfMonth)} ${WD[d.dayOfWeek.value % 7]} ${fmtHM(e.ts)} · " +
        (MOODS.getOrNull(e.mood) ?: "") + (if (e.dur != 0) " · ${fmtDur(e.dur)}" else "")
}

/** 日志列表项（日志页与某天弹层共用）。 */
@Composable
fun LogCard(
    e: Entry,
    showDelete: Boolean,
    onOpen: () -> Unit,
    onDelete: () -> Unit = {}
) {
    @Suppress("UNUSED_VARIABLE")
    val rev = uiRev
    val interaction = remember { MutableInteractionSource() }
    val pressed by interaction.collectIsPressedAsState()
    val bg by animateColorAsState(
        targetValue = if (pressed) DeerColors.CardDown else DeerColors.Card,
        animationSpec = tween(140, easing = EaseOut),
        label = "logCardBg"
    )
    val shape = RoundedCornerShape(20.dp)
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .clip(shape)
            .background(bg, shape)
            .border(1.dp, DeerColors.overlay(0.05f), shape)
            .clickable(interactionSource = interaction, indication = null, onClick = onOpen)
            .padding(12.dp),
        verticalAlignment = Alignment.Top
    ) {
        // 左侧缩略图
        val thumbShape = RoundedCornerShape(13.dp)
        when {
            e.img.isNotEmpty() -> {
                val bmp = remember(e.img) { Imgs.decode(e.img, 256) }
                Box(Modifier.size(52.dp).clip(thumbShape).background(DeerColors.Card2)) {
                    if (bmp != null) {
                        Image(
                            bitmap = bmp,
                            contentDescription = null,
                            modifier = Modifier.fillMaxSize(),
                            contentScale = ContentScale.Crop
                        )
                    }
                }
            }

            e.site.isNotEmpty() -> SiteIcon(site = e.site, label = siteLabel(e.site), sz = 52.dp)

            else -> {
                val art = logArtOf(e.dest)
                val stops = art.map { it.second.toFloat() to hexColor(it.first) }
                    .toTypedArray()
                Box(
                    modifier = Modifier
                        .size(52.dp)
                        .clip(thumbShape)
                        .background(
                            Brush.linearGradient(
                                *stops,
                                start = Offset.Zero,
                                end = Offset.Infinite
                            )
                        ),
                    contentAlignment = Alignment.Center
                ) {
                    Text(
                        text = (e.dest.ifEmpty { "鹿" }).take(1),
                        color = DeerColors.White,
                        fontSize = 23.sp,
                        fontWeight = FontWeight.ExtraBold
                    )
                }
            }
        }

        // 中间信息
        Column(
            modifier = Modifier
                .weight(1f)
                .padding(start = 12.dp, end = if (showDelete) 8.dp else 0.dp)
        ) {
            Text(
                text = logMeta(e),
                color = DeerColors.Txt2,
                fontSize = 9.5.sp,
                letterSpacing = 0.3.sp
            )
            if (e.note.isNotEmpty()) {
                Text(
                    text = e.note,
                    color = DeerColors.White,
                    fontSize = 14.5.sp,
                    fontWeight = FontWeight.Medium,
                    lineHeight = 22.sp,
                    modifier = Modifier.padding(top = 4.dp)
                )
            }
            FlowRow(
                modifier = Modifier.fillMaxWidth().padding(top = 6.dp),
                horizontalArrangement = Arrangement.spacedBy(6.dp),
                verticalArrangement = Arrangement.spacedBy(6.dp)
            ) {
                Box(
                    Modifier
                        .clip(RoundedCornerShape(999.dp))
                        .background(accentColor(0.13f))
                        .padding(horizontal = 9.dp, vertical = 2.dp)
                ) {
                    Text("→ ${e.dest}", color = accentInkColor(), fontSize = 10.5.sp)
                }
                if (e.site.isNotEmpty() || e.url.isNotEmpty()) {
                    Box(
                        Modifier
                            .clip(RoundedCornerShape(999.dp))
                            .background(if (dayMode) rgbaColor(0, 122, 255, 0.10f) else rgbaColor(10, 132, 255, 0.16f))
                            .padding(horizontal = 9.dp, vertical = 2.dp)
                    ) {
                        Text(
                            text = e.url.ifEmpty { e.site },
                            color = if (dayMode) Color(0xFF007AFF) else Color(0xFF64D2FF),
                            fontSize = 10.5.sp,
                            maxLines = 1,
                            overflow = TextOverflow.Ellipsis,
                            modifier = Modifier.widthIn(max = 220.dp)
                        )
                    }
                }
                for (t in e.tags) {
                    Box(
                        Modifier
                            .clip(RoundedCornerShape(999.dp))
                            .background(DeerColors.overlay(0.08f))
                            .padding(horizontal = 9.dp, vertical = 2.dp)
                    ) {
                        Text("#$t", color = DeerColors.Txt2, fontSize = 10.5.sp)
                    }
                }
            }
        }

        if (showDelete) {
            val delInter = remember { MutableInteractionSource() }
            val delPress = pressScale(delInter.collectIsPressedAsState().value, small = true)
            Box(
                modifier = Modifier
                    .size(26.dp)
                    .graphicsLayer {
                        scaleX = delPress
                        scaleY = delPress
                    }
                    .clip(CircleShape)
                    .background(DeerColors.overlay(0.07f))
                    .clickable(
                        interactionSource = delInter,
                        indication = null
                    ) { onDelete() },
                contentAlignment = Alignment.Center
            ) {
                MiniIcon("xmark", DeerColors.Txt3, 13.dp)
            }
        }
    }
}

/** 日志页（对应鸿蒙 LogView.ets，并补齐列表渲染）。 */
@Composable
fun LogScreen(
    onOpenPass: (String) -> Unit,
    onOpenDay: (String) -> Unit,
    onDelete: (String) -> Unit,
    onEditEntry: (String) -> Unit,
    onReport: () -> Unit
) {
    val ui = LocalUi.current
    @Suppress("UNUSED_VARIABLE")
    val rev = uiRev
    var calOffset by remember { mutableStateOf(0) }
    var kw by remember { mutableStateOf("") }
    val scroll = rememberScrollState()
    val navB = navBarBottom()
    val statB = statusBarTop()
    val entries = db().entries
    // 数据 / 搜索词不变时复用筛选结果，避免每次重组（输入、按压反馈等）都重扫全部记录。
    val list = remember(rev, kw) { entries.filter { matchesKw(it, kw) }.reversed() }
    val info = remember(rev) { weekInfo() }
    val calCur = LocalDate.now().withDayOfMonth(1).plusMonths(calOffset.toLong())

    Column(
        modifier = Modifier
            .fillMaxSize()
            .verticalScroll(scroll)
            .padding(start = 18.dp, end = 18.dp, top = 18.dp + statB, bottom = 100.dp + navB)
    ) {
        // 头部
        Row(
            modifier = Modifier.fillMaxWidth().padding(bottom = 16.dp),
            verticalAlignment = Alignment.Bottom
        ) {
            Column(modifier = Modifier.fillMaxWidth()) {
                Text(
                    text = "FLIGHT LOG",
                    color = accentInkColor(),
                    fontSize = 11.sp,
                    fontWeight = FontWeight.Bold,
                    letterSpacing = 1.1.sp
                )
                Text(
                    text = "起飞记录",
                    color = DeerColors.White,
                    fontSize = 33.sp,
                    fontWeight = FontWeight.ExtraBold,
                    modifier = Modifier.padding(top = 5.dp)
                )
            }
        }

        // 搜索框
        Box(
            modifier = Modifier
                .fillMaxWidth()
                .padding(bottom = 14.dp)
        ) {
            DeerInput(
                value = kw,
                onChange = { kw = it },
                modifier = Modifier.fillMaxWidth(),
                placeholder = "",
                maxLen = 60,
                boxH = 46.dp,
                fs = 14.5.sp,
                padH = 38.dp
            )
            MiniIcon(
                kind = "search",
                color = DeerColors.Txt.copy(alpha = 0.55f),
                sz = 16.dp,
                modifier = Modifier
                    .align(Alignment.CenterStart)
                    .padding(start = 13.dp)
            )
        }

        // 日历卡片
        val cardShape = RoundedCornerShape(24.dp)
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .clip(cardShape)
                .background(DeerColors.Card)
                .background(
                    Brush.verticalGradient(
                        0f to DeerColors.overlay(0.05f),
                        0.45f to Color.Transparent,
                        0.45f to DeerColors.Card,
                        1f to DeerColors.Card
                    )
                )
                .border(1.dp, DeerColors.overlay(0.05f), cardShape)
                .padding(start = 12.dp, end = 12.dp, top = 14.dp, bottom = 12.dp)
        ) {
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(start = 2.dp, end = 2.dp, bottom = 8.dp),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.SpaceBetween
            ) {
                CalendarNavBtn(left = true) {
                    calOffset--
                }
                Text(
                    text = "${calCur.year} 年 ${calCur.monthValue} 月",
                    color = DeerColors.White,
                    fontSize = 16.sp,
                    fontWeight = FontWeight.Bold
                )
                CalendarNavBtn(left = false) {
                    calOffset++
                }
            }
            Row(
                modifier = Modifier.fillMaxWidth().padding(bottom = 3.dp)
            ) {
                for (w in listOf("一", "二", "三", "四", "五", "六", "日")) {
                    Text(
                        text = w,
                        color = DeerColors.Txt3,
                        fontSize = 10.5.sp,
                        fontWeight = FontWeight.Medium,
                        modifier = Modifier.weight(1f),
                        textAlign = androidx.compose.ui.text.style.TextAlign.Center
                    )
                }
            }
            Column(Modifier.fillMaxWidth()) {
                val cells = remember(rev, calOffset, kw) { calCells(calOffset, entries, kw) }
                for (row in cells.chunked(7)) {
                    Row(Modifier.fillMaxWidth()) {
                        for (c in row) {
                            Box(
                                modifier = Modifier
                                    .weight(1f)
                                    .padding(2.5.dp)
                            ) {
                                if (!c.blank) {
                                    CalCellBox(c) {
                                        onOpenDay(c.key)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            val ci = calInfo(calOffset, entries, kw)
            if (ci[0] > 0) {
                Row(
                    modifier = Modifier.fillMaxWidth().padding(top = 10.dp),
                    horizontalArrangement = Arrangement.Center,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Row(
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(5.dp)
                    ) {
                        MiniIcon("plane", DeerColors.Txt2, 13.dp)
                        Text("${ci[0]}", color = DeerColors.Txt2, fontSize = 11.5.sp)
                    }
                    Spacer(Modifier.size(18.dp))
                    Row(
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(5.dp)
                    ) {
                        MiniIcon("calendar", DeerColors.Txt2, 13.dp)
                        Text("${ci[1]}", color = DeerColors.Txt2, fontSize = 11.5.sp)
                    }
                }
            }
        }

        // 本周航迹卡
        val weekShape = RoundedCornerShape(22.dp)
        val weekInteraction = remember { MutableInteractionSource() }
        val weekScale = pressScale(weekInteraction.collectIsPressedAsState().value)
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = 14.dp)
                .graphicsLayer {
                    scaleX = weekScale
                    scaleY = weekScale
                }
                .clip(weekShape)
                .background(DeerColors.Card)
                .background(
                    Brush.linearGradient(
                        listOf(accentColor(0.16f), accentColor(0.03f)),
                        start = Offset.Zero,
                        end = Offset.Infinite
                    )
                )
                .border(1.dp, DeerColors.overlay(0.07f), weekShape)
                .clickable(interactionSource = weekInteraction, indication = null) { onReport() }
                .padding(16.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Column(modifier = Modifier.weight(1f)) {
                Text("本周航迹", color = DeerColors.White, fontSize = 15.sp, fontWeight = FontWeight.Medium)
                Text(
                    text = "${fmtWhen(info.days[0].ts)} – ${fmtWhen(info.days[6].ts)}",
                    color = DeerColors.Txt2,
                    fontSize = 10.5.sp,
                    modifier = Modifier.padding(top = 2.dp)
                )
            }
            Column(horizontalAlignment = Alignment.End) {
                Text(
                    text = "${info.total}",
                    color = DeerColors.White,
                    fontSize = 24.sp,
                    fontWeight = FontWeight.Bold
                )
                Text("次起飞", color = DeerColors.Txt2, fontSize = 10.5.sp)
            }
            MiniIcon("chevron", DeerColors.Txt2, 13.dp, Modifier.padding(start = 10.dp))
        }

        // 列表
        if (list.isEmpty()) {
            Text(
                text = if (kw.trim().isEmpty()) "还没有起飞记录" else "没有找到相关记录",
                color = DeerColors.Txt2,
                fontSize = 12.5.sp,
                modifier = Modifier.padding(top = 28.dp, bottom = 12.dp).fillMaxWidth(),
                textAlign = androidx.compose.ui.text.style.TextAlign.Center
            )
        } else {
            Column(
                modifier = Modifier.fillMaxWidth().padding(top = 14.dp),
                verticalArrangement = Arrangement.spacedBy(10.dp)
            ) {
                for (e in list) {
                    SwipeCard(
                        onDelete = { onDelete(e.id) },
                        onEdit = { onEditEntry(e.id) }
                    ) {
                        LogCard(
                            e = e,
                            showDelete = false,
                            onOpen = { onOpenPass(e.id) }
                        )
                    }
                }
            }
        }
    }
}

@Composable
private fun CalendarNavBtn(left: Boolean, onTap: () -> Unit) {
    val interaction = remember { MutableInteractionSource() }
    val pressed by interaction.collectIsPressedAsState()
    val scale = pressScale(pressed, small = true)
    Box(
        modifier = Modifier
            .size(34.dp)
            .graphicsLayer {
                scaleX = scale
                scaleY = scale
            }
            .clip(CircleShape)
            .background(if (pressed) DeerColors.overlay(0.14f) else DeerColors.overlay(0.08f))
            .border(1.dp, DeerColors.overlay(0.07f), CircleShape)
            .clickable(interactionSource = interaction, indication = null, onClick = onTap),
        contentAlignment = Alignment.Center
    ) {
        MiniIcon(if (left) "chevronLeft" else "chevron", DeerColors.White, 18.dp)
    }
}

@Composable
private fun CalCellBox(c: CalCell, onTap: () -> Unit) {
    val interaction = remember { MutableInteractionSource() }
    val pressed by interaction.collectIsPressedAsState()
    val scale = pressScale(pressed, small = true)
    val fg = cellFg(c)
    val shape = RoundedCornerShape(14.dp)
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .height(42.dp)
            .graphicsLayer {
                scaleX = scale
                scaleY = scale
            }
            .clip(shape)
            .background(cellBg(c), shape)
            .then(
                if (c.today) Modifier.border(1.dp, DeerColors.overlay(0.45f), shape)
                else Modifier
            )
            .clickable(interactionSource = interaction, indication = null, onClick = onTap),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.Center
    ) {
        Text(
            text = "${c.day}",
            color = fg,
            fontSize = 13.sp,
            fontWeight = if (c.future) FontWeight.Normal else FontWeight.Medium
        )
        if (c.count > 0) {
            Box(
                Modifier
                    .padding(top = 2.dp)
                    .size(4.5.dp)
                    .clip(CircleShape)
                    .background(fg)
            )
        }
    }
}
