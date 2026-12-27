package com.deerly.app.ui.sheets

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.deerly.app.ui.components.DragBar
import com.deerly.app.ui.components.MiniIcon
import com.deerly.app.ui.components.SheetHead
import com.deerly.app.ui.components.SheetPanel
import com.deerly.app.ui.components.pressScale
import com.deerly.app.ui.theme.DeerColors
import com.deerly.app.ui.theme.accentInkColor

/** 数据与备份二级菜单（对应鸿蒙 DataSheet.ets）：导出 / 恢复 / 清空收进独立半窗。 */
@Composable
fun DataSheet(
    maxH: Dp,
    onClose: () -> Unit,
    onExport: () -> Unit,
    onExportFile: () -> Unit,
    onImportFile: () -> Unit,
    onRestoreAuto: () -> Unit,
    onWipe: () -> Unit
) {
    SheetPanel(maxH = maxH, fraction = 0.86f) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(start = 18.dp, end = 18.dp, top = 12.dp, bottom = 26.dp)
        ) {
            DragBar()
            SheetHead(kicker = "DATA · 数据与备份", onClose = onClose)
            Text(
                text = "数据管理",
                color = DeerColors.White,
                fontSize = 22.sp,
                fontWeight = FontWeight.ExtraBold,
                modifier = Modifier.padding(top = 4.dp)
            )
            Text(
                text = "记录只保存在本机。换机或误删前，可以先导出一份备份；恢复会覆盖当前全部数据。",
                color = DeerColors.Txt3,
                fontSize = 12.sp,
                lineHeight = 18.sp,
                modifier = Modifier.padding(top = 4.dp, bottom = 14.dp)
            )
            val cardShape = RoundedCornerShape(20.dp)
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .clip(cardShape)
                    .background(DeerColors.Card, cardShape)
                    .border(1.dp, DeerColors.overlay(0.05f), cardShape)
                    .padding(horizontal = 16.dp)
            ) {
                DataRow("导出数据（复制 JSON）", "download", false, false, onTap = onExport)
                DataRow("导出到文件", "download", false, false, onTap = onExportFile)
                DataRow("从文件恢复", "restore", false, false, onTap = onImportFile)
                DataRow("恢复自动备份", "restore", false, false, onTap = onRestoreAuto)
                DataRow("清空全部航迹", "trash", true, true, onTap = onWipe)
            }
        }
    }
}

@Composable
private fun DataRow(
    label: String,
    icon: String,
    danger: Boolean,
    last: Boolean,
    onTap: () -> Unit
) {
    val color = if (danger) DeerColors.Danger else DeerColors.White
    val interaction = remember { MutableInteractionSource() }
    val pressed by interaction.collectIsPressedAsState()
    val scale = pressScale(pressed)
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .graphicsLayer {
                scaleX = scale
                scaleY = scale
            }
            .clickable(interactionSource = interaction, indication = null, onClick = onTap)
            .padding(vertical = 15.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        MiniIcon(icon, if (danger) DeerColors.Danger else accentInkColor(), 16.dp)
        Text(
            text = label,
            color = color,
            fontSize = 15.sp,
            fontWeight = FontWeight.Medium,
            modifier = Modifier.weight(1f).padding(start = 10.dp)
        )
        MiniIcon("chevron", DeerColors.Txt3, 15.dp)
    }
    if (!last) {
        Box(
            Modifier
                .fillMaxWidth()
                .height(1.dp)
                .background(DeerColors.Sep)
        )
    }
}
