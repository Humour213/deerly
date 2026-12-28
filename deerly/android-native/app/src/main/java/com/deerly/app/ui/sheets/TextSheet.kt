package com.deerly.app.ui.sheets

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.border
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.selection.SelectionContainer
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextDecoration
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.deerly.app.data.SiteStat
import com.deerly.app.platform.AppLaunch
import com.deerly.app.platform.LocalUi
import com.deerly.app.data.fmtHM
import com.deerly.app.data.fmtWhen
import com.deerly.app.ui.components.AmberBtn
import com.deerly.app.ui.components.DeerInput
import com.deerly.app.ui.components.DragBar
import com.deerly.app.ui.components.GhostBtn
import com.deerly.app.ui.components.RankBadge
import com.deerly.app.ui.components.SheetHead
import com.deerly.app.ui.components.SheetPanel
import com.deerly.app.ui.theme.DeerColors
import com.deerly.app.ui.theme.accentInkColor
import com.deerly.app.ui.uiRev

/** 文本 / 确认 / 输入 / 导出通用弹层的配置（对应 Index.ets 的 tx* 状态）。 */
data class TxConfig(
    val kicker: String = "INFO",
    val title: String = "",
    val body: String = "",
    val note: String = "",
    val exportJson: String = "",
    val sites: List<SiteStat> = emptyList(),
    val hasInput: Boolean = false,
    val inputValue: String = "",
    val numeric: Boolean = false,
    val maxLen: Int = 8,
    val okLabel: String = "知道了",
    val showCancel: Boolean = false,
    val cancelLabel: String = "再想想",
    val link: String = ""
)

/** 通用文本弹层（对应鸿蒙 TextSheet.ets）。 */
@Composable
fun TextSheet(
    maxH: Dp,
    cfg: TxConfig,
    onOk: (String) -> Unit,
    onClose: () -> Unit
) {
    @Suppress("UNUSED_VARIABLE")
    val rev = uiRev
    var valText by remember(cfg) { mutableStateOf(cfg.inputValue) }
    SheetPanel(maxH = maxH, fraction = 0.92f, header = {
        DragBar()
        SheetHead(kicker = cfg.kicker)
        Text(
            text = cfg.title,
            color = DeerColors.White,
            fontSize = 23.sp,
            fontWeight = FontWeight.ExtraBold,
            modifier = Modifier.padding(top = 4.dp)
        )
    }) {
        if (cfg.sites.isNotEmpty()) {
            Column(
                modifier = Modifier.fillMaxWidth().padding(top = 10.dp),
                verticalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                for ((i, x) in cfg.sites.withIndex()) {
                    val shape = RoundedCornerShape(16.dp)
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clip(shape)
                            .background(DeerColors.overlay(0.06f), shape)
                            .border(1.dp, DeerColors.overlay(0.06f), shape)
                            .padding(start = 13.dp, end = 13.dp, top = 11.dp, bottom = 11.dp),
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(12.dp)
                    ) {
                        RankBadge(i + 1)
                        Column(modifier = Modifier.weight(1f)) {
                            Text(
                                text = x.site,
                                color = DeerColors.White,
                                fontSize = 14.sp,
                                fontWeight = FontWeight.Medium,
                                maxLines = 1,
                                overflow = TextOverflow.Ellipsis
                            )
                            Text(
                                text = "${x.count} 次 · 最近 ${fmtWhen(x.last)} ${fmtHM(x.last)}",
                                color = DeerColors.Txt2,
                                fontSize = 11.sp,
                                modifier = Modifier.padding(top = 2.dp)
                            )
                        }
                    }
                }
            }
            if (cfg.body.isNotEmpty()) {
                Text(
                    text = cfg.body,
                    color = DeerColors.Txt2,
                    fontSize = 12.5.sp,
                    lineHeight = 21.sp,
                    modifier = Modifier.padding(top = 12.dp)
                )
            }
        } else if (cfg.exportJson.isNotEmpty()) {
            if (cfg.note.isNotEmpty()) {
                Text(
                    text = cfg.note,
                    color = DeerColors.Txt2,
                    fontSize = 12.sp,
                    lineHeight = 20.sp,
                    modifier = Modifier.padding(top = 8.dp, bottom = 10.dp)
                )
            }
            val boxShape = RoundedCornerShape(14.dp)
            SelectionContainer {
                Text(
                    text = cfg.exportJson,
                    color = DeerColors.overlay(0.78f),
                    fontSize = 11.5.sp,
                    fontFamily = FontFamily.Monospace,
                    lineHeight = 18.sp,
                    modifier = Modifier
                        .fillMaxWidth()
                        .clip(boxShape)
                        .background(DeerColors.overlay(0.06f), boxShape)
                        .border(1.dp, DeerColors.overlay(0.07f), boxShape)
                        .padding(12.dp)
                )
            }
        } else {
            if (cfg.hasInput) {
                DeerInput(
                    value = valText,
                    onChange = { valText = it },
                    modifier = Modifier.fillMaxWidth().padding(top = 12.dp),
                    placeholder = "",
                    maxLen = cfg.maxLen,
                    numeric = cfg.numeric,
                    // 数字 / 口令类保持单行；其余输入框随内容自适应增高。
                    singleLine = cfg.numeric,
                    boxH = 48.dp,
                    fs = 16.sp,
                    padH = 14.dp
                )
                if (cfg.note.isNotEmpty()) {
                    Text(
                        text = cfg.note,
                        color = DeerColors.Txt2,
                        fontSize = 12.sp,
                        modifier = Modifier.padding(top = 8.dp)
                    )
                }
            } else if (cfg.body.isNotEmpty()) {
                Text(
                    text = cfg.body,
                    color = DeerColors.overlay(0.80f),
                    fontSize = 14.sp,
                    lineHeight = 25.sp,
                    modifier = Modifier.padding(top = 8.dp)
                )
                if (cfg.link.isNotEmpty()) {
                    // 外部链接（如开源仓库）：下划线强调色，点击用系统浏览器打开。
                    val ctx = LocalContext.current
                    val ui = LocalUi.current
                    Text(
                        text = cfg.link.replace("https://", ""),
                        color = accentInkColor(),
                        fontSize = 13.sp,
                        fontWeight = FontWeight.Medium,
                        textDecoration = TextDecoration.Underline,
                        modifier = Modifier
                            .padding(top = 10.dp)
                            .clickable(
                                interactionSource = remember { MutableInteractionSource() },
                                indication = null
                            ) {
                                if (!AppLaunch.launch(ctx, cfg.link)) ui.toast("无法打开浏览器")
                            }
                    )
                }
            }
        }

        Row(
            modifier = Modifier.fillMaxWidth().padding(top = 18.dp),
            horizontalArrangement = Arrangement.spacedBy(10.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            if (cfg.showCancel) {
                GhostBtn(label = cfg.cancelLabel, modifier = Modifier.weight(1f)) { onClose() }
            }
            AmberBtn(label = cfg.okLabel, modifier = Modifier.weight(1f)) { onOk(valText) }
        }
    }
}
