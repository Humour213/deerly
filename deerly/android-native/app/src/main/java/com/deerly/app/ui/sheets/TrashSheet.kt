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
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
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
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.deerly.app.data.clearTrash
import com.deerly.app.data.db
import com.deerly.app.data.restoreSage
import com.deerly.app.data.restoreSite
import com.deerly.app.data.save
import com.deerly.app.data.siteLabel
import com.deerly.app.data.siteName
import com.deerly.app.platform.LocalUi
import com.deerly.app.ui.components.AmberBtn
import com.deerly.app.ui.components.DeerInput
import com.deerly.app.ui.components.DragBar
import com.deerly.app.ui.components.GhostBtn
import com.deerly.app.ui.components.MiniIcon
import com.deerly.app.ui.components.SheetHead
import com.deerly.app.ui.components.SheetPanel
import com.deerly.app.ui.components.SiteIcon
import com.deerly.app.ui.theme.DeerColors
import com.deerly.app.ui.theme.accentColor
import com.deerly.app.ui.theme.accentInkColor
import com.deerly.app.ui.uiRev
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.foundation.interaction.collectIsPressedAsState
import com.deerly.app.ui.components.pressScale

private fun normalized(v: String): String =
    v.replace(Regex("\\s+"), "").replace(Regex("[,，]"), "，")

/** 回收站 / 反贤者模式（对应鸿蒙 TrashSheet.ets）。 */
@Composable
fun TrashSheet(maxH: Dp, onClose: () -> Unit) {
    val ui = LocalUi.current
    @Suppress("UNUSED_VARIABLE")
    val rev = uiRev
    var sage by remember { mutableStateOf(false) }
    var sageInput by remember { mutableStateOf("") }
    val trashList = db().trash.toList()
    val sageList = db().sage.toList()

    fun clearAndHide() {
        val n = clearTrash()
        if (n <= 0) {
            ui.toast("回收站是空的")
            return
        }
        if (!save()) {
            ui.toast("清空失败，请重试")
            return
        }
        ui.haptic("delete")
        ui.toast("已清空 $n 个路线 · 仍可用反贤者模式找回")
    }

    fun restoreOne(site: String) {
        restoreSite(site)
        if (!save()) {
            ui.toast("恢复失败，请重试")
            return
        }
        ui.haptic("success")
        ui.toast("已恢复 ${siteLabel(site)}")
    }

    fun openSage() {
        if (sageList.isEmpty()) {
            ui.toast("没有可找回的路线")
            return
        }
        sageInput = ""
        sage = true
    }

    fun confess() {
        val phrase = "我错了，我不该删掉路线"
        if (normalized(sageInput) != phrase) {
            ui.toast("还没忏悔到位，请手打：$phrase")
            ui.haptic("error")
            return
        }
        val n = restoreSage()
        if (!save()) {
            ui.toast("恢复失败，请重试")
            return
        }
        ui.haptic("success")
        ui.toast(if (n > 0) "已忏悔 · $n 个路线都回来了" else "已忏悔 · 路线都回来了")
        sage = false
        sageInput = ""
        onClose()
    }

    SheetPanel(maxH = maxH, fraction = 0.86f) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(start = 18.dp, end = 18.dp, top = 12.dp, bottom = 26.dp)
        ) {
            DragBar()
            SheetHead(
                kicker = if (sage) "ANTI-SAGE MODE · 反贤者模式" else "TRASH · 回收站",
                onClose = onClose
            )
            if (sage) {
                // 反贤者模式
                Text(
                    text = "真心忏悔，路线就还给你",
                    color = DeerColors.White,
                    fontSize = 22.sp,
                    fontWeight = FontWeight.ExtraBold,
                    modifier = Modifier.padding(top = 4.dp)
                )
                Text(
                    text = "被你清空的 ${sageList.size} 个路线其实还留在本地，没有真的删掉。\n它们也曾陪你度过一些时刻。请手打下面这句话，悔过之后，路线会全部回到列表。",
                    color = DeerColors.overlay(0.78f),
                    fontSize = 13.sp,
                    lineHeight = 23.sp,
                    modifier = Modifier.padding(top = 8.dp)
                )
                val quoteShape = RoundedCornerShape(16.dp)
                Box(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(top = 12.dp, bottom = 10.dp)
                        .clip(quoteShape)
                        .background(
                            Brush.linearGradient(
                                listOf(accentColor(0.18f), Color(96, 70, 220, 46)),
                                start = Offset.Zero,
                                end = Offset.Infinite
                            )
                        )
                        .border(1.dp, DeerColors.overlay(0.10f), quoteShape)
                        .padding(horizontal = 14.dp, vertical = 12.dp),
                    contentAlignment = Alignment.Center
                ) {
                    Text(
                        text = "我错了，我不该删掉路线",
                        color = DeerColors.White,
                        fontSize = 16.sp,
                        fontWeight = FontWeight.Bold,
                        textAlign = TextAlign.Center
                    )
                }
                DeerInput(
                    value = sageInput,
                    onChange = { sageInput = it },
                    modifier = Modifier.fillMaxWidth(),
                    placeholder = "请手打上面的忏悔语",
                    maxLen = 40,
                    boxH = 48.dp,
                    fs = 15.sp,
                    padH = 14.dp
                )
                AmberBtn(
                    label = "诚心忏悔 · 把路线还回来",
                    modifier = Modifier.padding(top = 14.dp)
                ) { confess() }
                GhostBtn(
                    label = "再想想",
                    modifier = Modifier.padding(top = 10.dp)
                ) {
                    sage = false
                    sageInput = ""
                }
            } else {
                // 回收站
                Text(
                    text = "回收站",
                    color = DeerColors.White,
                    fontSize = 23.sp,
                    fontWeight = FontWeight.ExtraBold,
                    modifier = Modifier.padding(top = 4.dp)
                )
                Text(
                    text = "左滑删掉的路线会先躺在这里，随时可以恢复；清空后只是隐藏，仍可用反贤者模式找回。",
                    color = DeerColors.Txt2,
                    fontSize = 12.sp,
                    modifier = Modifier.padding(top = 4.dp, bottom = 12.dp)
                )
                if (trashList.isEmpty()) {
                    Column(
                        modifier = Modifier.fillMaxWidth().padding(top = 48.dp, bottom = 48.dp),
                        horizontalAlignment = Alignment.CenterHorizontally
                    ) {
                        MiniIcon("compass", DeerColors.Txt3, 38.dp)
                        Text(
                            text = "回收站是空的",
                            color = DeerColors.White,
                            fontSize = 15.sp,
                            fontWeight = FontWeight.Medium,
                            modifier = Modifier.padding(top = 12.dp)
                        )
                        Text(
                            text = if (sageList.isNotEmpty()) {
                                "清空的 ${sageList.size} 个路线还留在本地，可用反贤者模式找回"
                            } else {
                                "左滑路线可以把它暂时丢进来"
                            },
                            color = DeerColors.Txt2,
                            fontSize = 12.sp,
                            modifier = Modifier.padding(top = 3.dp)
                        )
                    }
                } else {
                    Column(
                        modifier = Modifier.fillMaxWidth(),
                        verticalArrangement = Arrangement.spacedBy(8.dp)
                    ) {
                        for (site in trashList) {
                            val shape = RoundedCornerShape(16.dp)
                            Row(
                                modifier = Modifier
                                    .fillMaxWidth()
                                    .clip(shape)
                                    .background(DeerColors.overlay(0.06f), shape)
                                    .border(1.dp, DeerColors.overlay(0.06f), shape)
                                    .padding(start = 11.dp, end = 11.dp, top = 9.dp, bottom = 9.dp),
                                verticalAlignment = Alignment.CenterVertically,
                                horizontalArrangement = Arrangement.spacedBy(10.dp)
                            ) {
                                SiteIcon(site = site, label = siteLabel(site), sz = 34.dp)
                                Column(modifier = Modifier.weight(1f)) {
                                    Text(
                                        text = siteLabel(site),
                                        color = DeerColors.White,
                                        fontSize = 14.sp,
                                        fontWeight = FontWeight.Medium,
                                        maxLines = 1,
                                        overflow = TextOverflow.Ellipsis
                                    )
                                    Text(
                                        text = if (siteName(site).isNotEmpty()) site else "已删路线",
                                        color = DeerColors.Txt2,
                                        fontSize = 11.5.sp,
                                        maxLines = 1,
                                        overflow = TextOverflow.Ellipsis,
                                        modifier = Modifier.padding(top = 2.dp)
                                    )
                                }
                                val pill = RoundedCornerShape(999.dp)
                                val pillInteraction = remember { MutableInteractionSource() }
                                val pillScale = pressScale(pillInteraction.collectIsPressedAsState().value, small = true)
                                Box(
                                    modifier = Modifier
                                        .graphicsLayer {
                                            scaleX = pillScale
                                            scaleY = pillScale
                                        }
                                        .clip(pill)
                                        .background(accentColor(0.16f), pill)
                                        .border(1.dp, accentColor(0.45f), pill)
                                        .clickable(interactionSource = pillInteraction, indication = null) { restoreOne(site) }
                                        .padding(horizontal = 13.dp, vertical = 7.dp)
                                ) {
                                    Text(
                                        text = "恢复",
                                        color = accentInkColor(),
                                        fontSize = 12.sp,
                                        fontWeight = FontWeight.SemiBold
                                    )
                                }
                            }
                        }
                    }
                }
                if (trashList.isNotEmpty()) {
                    AmberBtn(label = "清空回收站", modifier = Modifier.padding(top = 16.dp)) { clearAndHide() }
                }
                if (sageList.isNotEmpty()) {
                    AmberBtn(
                        label = "反贤者模式",
                        modifier = Modifier.padding(top = if (trashList.isNotEmpty()) 10.dp else 16.dp)
                    ) { openSage() }
                }
            }
        }
    }
}
