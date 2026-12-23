package com.deerly.app.ui.sheets

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.deerly.app.data.Achievement
import com.deerly.app.data.C_CARD
import com.deerly.app.data.achievements
import com.deerly.app.ui.components.AmberBtn
import com.deerly.app.ui.components.DragBar
import com.deerly.app.ui.components.MiniIcon
import com.deerly.app.ui.components.SheetHead
import com.deerly.app.ui.components.SheetPanel
import com.deerly.app.ui.theme.DeerColors
import com.deerly.app.ui.theme.accentColor
import com.deerly.app.ui.theme.accentInkColor
import com.deerly.app.ui.theme.hexColor
import com.deerly.app.ui.uiRev

private fun achIcon(icon: String): String = when (icon) {
    "plane" -> "plane"
    "flame" -> "flame"
    "sun" -> "sun"
    "moon" -> "moon"
    "note" -> "note"
    "compass" -> "compass"
    "pic" -> "picture"
    "clock" -> "clock"
    "star" -> "star"
    "trash" -> "trash"
    "leaf" -> "leaf"
    else -> "calendar"
}

/** 成就弹层（对应鸿蒙 AchievementsSheet.ets）。 */
@Composable
fun AchievementsSheet(maxH: Dp, onClose: () -> Unit) {
    @Suppress("UNUSED_VARIABLE")
    val rev = uiRev
    val list = achievements()
    val done = list.count { it.value >= it.target }

    SheetPanel(maxH = maxH, fraction = 0.92f) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(start = 18.dp, end = 18.dp, top = 12.dp, bottom = 26.dp)
        ) {
            DragBar()
            SheetHead(kicker = "ACHIEVEMENTS · $done / ${list.size}")
            Text(
                text = "成就",
                color = DeerColors.White,
                fontSize = 23.sp,
                fontWeight = FontWeight.ExtraBold,
                modifier = Modifier.padding(top = 4.dp)
            )
            for (row in list.chunked(2)) {
                Row(
                    modifier = Modifier.fillMaxWidth().padding(top = 12.dp),
                    horizontalArrangement = Arrangement.spacedBy(9.dp)
                ) {
                    for (a in row) {
                        AchCard(a = a, modifier = Modifier.weight(1f))
                    }
                    if (row.size < 2) Spacer(Modifier.weight(1f))
                }
            }
            AmberBtn(label = "完成", modifier = Modifier.padding(top = 5.dp)) { onClose() }
        }
    }
}

@Composable
private fun AchCard(a: Achievement, modifier: Modifier = Modifier) {
    val done = a.value >= a.target
    val masked = a.hidden && !done
    val shape = RoundedCornerShape(18.dp)
    val pct = if (masked) 0f else (a.value.toFloat() / a.target).coerceIn(0f, 1f)
    Column(
        modifier = modifier
            .clip(shape)
            .background(if (done) accentColor(0.10f) else DeerColors.Card, shape)
            .border(
                1.dp,
                if (done) accentColor(0.22f) else DeerColors.overlay(0.05f),
                shape
            )
            .padding(12.dp),
        horizontalAlignment = Alignment.Start
    ) {
        val iconShape = RoundedCornerShape(12.dp)
        Box(
            modifier = Modifier
                .size(38.dp)
                .clip(iconShape)
                .background(if (done) accentColor(0.14f) else DeerColors.overlay(0.06f), iconShape),
            contentAlignment = Alignment.Center
        ) {
            if (masked) {
                Text(
                    text = "?",
                    color = DeerColors.Txt3,
                    fontSize = 18.sp,
                    fontWeight = FontWeight.Bold
                )
            } else {
                MiniIcon(achIcon(a.icon), if (done) accentInkColor() else DeerColors.Txt3, 20.dp)
            }
        }
        Text(
            text = if (masked) "？？？" else a.name,
            color = DeerColors.White,
            fontSize = 13.sp,
            fontWeight = FontWeight.Medium,
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
            modifier = Modifier.fillMaxWidth().padding(top = 8.dp)
        )
        Text(
            text = if (masked) "隐藏成就 · 达成后揭晓" else a.condition,
            color = DeerColors.Txt2,
            fontSize = 10.5.sp,
            lineHeight = 15.5.sp,
            maxLines = 2,
            overflow = TextOverflow.Ellipsis,
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = 5.dp)
                .heightIn(min = 32.dp)
        )
        Text(
            text = if (masked) "???" else "${a.value} / ${a.target}",
            color = DeerColors.Txt2,
            fontSize = 10.5.sp,
            modifier = Modifier.padding(top = 5.dp)
        )
        val trackShape = RoundedCornerShape(2.dp)
        Box(
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = 8.dp)
                .height(3.dp)
                .clip(trackShape)
                .background(DeerColors.overlay(0.08f))
        ) {
            Box(
                modifier = Modifier
                    .fillMaxWidth(pct)
                    .height(3.dp)
                    .clip(trackShape)
                    .background(if (done) accentInkColor() else accentColor(0.55f))
            )
        }
    }
}
