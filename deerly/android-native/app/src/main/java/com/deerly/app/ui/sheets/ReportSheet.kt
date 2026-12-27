package com.deerly.app.ui.sheets

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextDecoration
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.deerly.app.data.WeekDay
import com.deerly.app.data.beatText
import com.deerly.app.data.fmtWhen
import com.deerly.app.data.weekInfo
import com.deerly.app.ui.components.AmberBtn
import com.deerly.app.ui.components.DragBar
import com.deerly.app.ui.components.SheetHead
import com.deerly.app.ui.components.SheetPanel
import com.deerly.app.ui.theme.DeerColors
import com.deerly.app.ui.theme.accentColor
import com.deerly.app.ui.theme.accentInkColor
import com.deerly.app.ui.theme.rgbaColor
import com.deerly.app.ui.uiRev
import kotlin.math.max
import kotlin.math.roundToInt
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.foundation.interaction.collectIsPressedAsState
import com.deerly.app.ui.components.pressScale

/** 本周航迹周报（对应鸿蒙 ReportSheet.ets）。 */
@Composable
fun ReportSheet(
    maxH: Dp,
    onClose: () -> Unit,
    onSource: () -> Unit
) {
    @Suppress("UNUSED_VARIABLE")
    val rev = uiRev
    val info = weekInfo()
    val maxCount = info.days.maxOfOrNull { it.count } ?: 0
    val range = "${fmtWhen(info.days[0].ts)} – ${fmtWhen(info.days[6].ts)}"

    fun barH(d: WeekDay): Dp {
        if (d.count <= 0) return 4.dp
        return max(10, (d.count.toDouble() / (if (maxCount > 0) maxCount else 1) * 100).roundToInt()).dp
    }

    fun isPeak(d: WeekDay): Boolean = d.count > 0 && d.count == maxCount

    SheetPanel(maxH = maxH, fraction = 0.92f) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(start = 18.dp, end = 18.dp, top = 12.dp, bottom = 26.dp)
        ) {
            DragBar()
            SheetHead(kicker = "WEEKLY · $range")
            Text(
                text = "本周航迹",
                color = DeerColors.White,
                fontSize = 23.sp,
                fontWeight = FontWeight.ExtraBold,
                modifier = Modifier.padding(top = 4.dp)
            )

            // 柱状图
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(top = 10.dp)
                    .height(134.dp)
                    .clip(RoundedCornerShape(24.dp))
                    .background(DeerColors.CardDown)
                    .padding(start = 14.dp, end = 14.dp, top = 12.dp, bottom = 10.dp),
                verticalAlignment = Alignment.Bottom,
                horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                for (d in info.days) {
                    Column(
                        modifier = Modifier.weight(1f).height(134.dp),
                        horizontalAlignment = Alignment.CenterHorizontally,
                        verticalArrangement = Arrangement.Bottom
                    ) {
                        Box(
                            modifier = Modifier
                                .size(width = 18.dp, height = barH(d))
                                .clip(
                                    RoundedCornerShape(
                                        topStart = 7.dp,
                                        topEnd = 7.dp,
                                        bottomStart = 3.dp,
                                        bottomEnd = 3.dp
                                    )
                                )
                                .background(
                                    Brush.verticalGradient(
                                        if (isPeak(d)) {
                                            listOf(accentInkColor(), accentColor(0.8f))
                                        } else {
                                            listOf(DeerColors.overlay(0.50f), DeerColors.overlay(0.20f))
                                        }
                                    )
                                )
                        )
                        Text(
                            text = d.label,
                            color = if (d.today) DeerColors.White else DeerColors.Txt2,
                            fontSize = 10.sp,
                            fontWeight = if (d.today) FontWeight.Bold else FontWeight.Normal,
                            modifier = Modifier.padding(top = 6.dp)
                        )
                    }
                }
            }

            // 三个统计块
            Row(
                modifier = Modifier.fillMaxWidth().padding(top = 10.dp),
                horizontalArrangement = Arrangement.spacedBy(9.dp),
                verticalAlignment = Alignment.Top
            ) {
                StatBox("${info.total}", "次", "本周起飞", Modifier.weight(1f))
                StatBox(info.topPeriod.ifEmpty { "—" }, "", "最常时段", Modifier.weight(1f))
                StatBox(info.topMood.ifEmpty { "—" }, "", "最常心情", Modifier.weight(1f))
            }

            // 同龄参考
            val beatShape = RoundedCornerShape(20.dp)
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(top = 10.dp)
                    .clip(beatShape)
                    .background(DeerColors.Card)
                    .background(
                        Brush.linearGradient(
                            listOf(accentColor(0.16f), rgbaColor(96, 70, 220, 0.18f)),
                            start = Offset.Zero,
                            end = Offset.Infinite
                        )
                    )
                    .border(1.dp, DeerColors.overlay(0.07f), beatShape)
                    .padding(horizontal = 15.dp, vertical = 13.dp),
                verticalAlignment = Alignment.Top
            ) {
                Box(
                    modifier = Modifier
                        .size(26.dp)
                        .clip(RoundedCornerShape(9.dp))
                        .background(DeerColors.overlay(0.13f)),
                    contentAlignment = Alignment.Center
                ) {
                    Text("✦", color = DeerColors.White, fontSize = 12.sp)
                }
                Text(
                    text = beatText(),
                    color = DeerColors.White,
                    fontSize = 14.sp,
                    fontWeight = FontWeight.Bold,
                    modifier = Modifier.weight(1f).padding(start = 10.dp)
                )
            }

            val linkInteraction = remember { MutableInteractionSource() }
            val linkScale = pressScale(linkInteraction.collectIsPressedAsState().value, small = true)
            Text(
                text = "参考依据",
                color = DeerColors.Txt2,
                fontSize = 11.sp,
                textDecoration = TextDecoration.Underline,
                modifier = Modifier
                    .graphicsLayer {
                        scaleX = linkScale
                        scaleY = linkScale
                    }
                    .padding(top = 7.dp)
                    .clickable(interactionSource = linkInteraction, indication = null) { onSource() }
            )

            AmberBtn(label = "知道了", modifier = Modifier.padding(top = 14.dp)) { onClose() }
        }
    }
}

@Composable
private fun StatBox(value: String, unit: String, label: String, modifier: Modifier = Modifier) {
    Column(
        modifier = modifier
            .clip(RoundedCornerShape(20.dp))
            .background(DeerColors.Card)
            .border(1.dp, DeerColors.overlay(0.05f), RoundedCornerShape(20.dp))
            .padding(horizontal = 12.dp, vertical = 11.dp),
        horizontalAlignment = Alignment.Start
    ) {
        Row(verticalAlignment = Alignment.Bottom) {
            Text(text = value, color = DeerColors.White, fontSize = 18.sp, fontWeight = FontWeight.Bold)
            if (unit.isNotEmpty()) {
                Text(
                    text = unit,
                    color = DeerColors.Txt2,
                    fontSize = 10.sp,
                    modifier = Modifier.padding(start = 3.dp)
                )
            }
        }
        Text(
            text = label,
            color = DeerColors.Txt2,
            fontSize = 10.5.sp,
            modifier = Modifier.padding(top = 2.dp)
        )
    }
}
