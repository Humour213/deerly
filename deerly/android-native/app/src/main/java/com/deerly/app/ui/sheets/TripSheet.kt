package com.deerly.app.ui.sheets

import com.deerly.app.ui.theme.DeerColors

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.deerly.app.data.C_SHEET
import com.deerly.app.data.siteLabel
import com.deerly.app.data.tripDurationText
import com.deerly.app.ui.components.AmberBtn
import com.deerly.app.ui.components.DragBar
import com.deerly.app.ui.components.GhostBtn
import com.deerly.app.ui.components.SheetHead
import com.deerly.app.ui.components.SheetPanel
import com.deerly.app.ui.theme.hexColor

/** 从网站返回后的「鹿了没？」弹层（对应鸿蒙 TripSheet.ets）。 */
@Composable
fun TripSheet(maxH: Dp, site: String, ms: Long, onYes: () -> Unit, onNo: () -> Unit) {
    SheetPanel(maxH = maxH, fraction = 0.92f) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(start = 18.dp, end = 18.dp, top = 12.dp, bottom = 26.dp),
            horizontalAlignment = Alignment.Start
        ) {
            DragBar()
            SheetHead(kicker = "WELCOME BACK")
            Text(
                text = "鹿了没？",
                color = DeerColors.White,
                fontSize = 23.sp,
                fontWeight = FontWeight.ExtraBold,
                modifier = Modifier.padding(top = 4.dp)
            )
            Text(
                text = "刚从 ${siteLabel(site)} 回来 · 待了 ${tripDurationText(ms)}",
                color = DeerColors.overlay(0.78f),
                fontSize = 13.sp,
                modifier = Modifier.padding(top = 6.dp)
            )
            AmberBtn(label = "鹿了 · 记一笔", modifier = Modifier.padding(top = 14.dp)) { onYes() }
            GhostBtn(label = "还没鹿", modifier = Modifier.padding(top = 10.dp)) { onNo() }
        }
    }
}
