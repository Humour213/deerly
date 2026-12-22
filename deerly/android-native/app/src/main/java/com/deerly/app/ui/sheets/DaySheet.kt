package com.deerly.app.ui.sheets

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.deerly.app.data.WD
import com.deerly.app.data.db
import com.deerly.app.data.dayKey
import com.deerly.app.platform.LocalUi
import com.deerly.app.ui.components.DragBar
import com.deerly.app.ui.components.MiniIcon
import com.deerly.app.ui.components.SheetHead
import com.deerly.app.ui.components.SheetPanel
import com.deerly.app.ui.screens.LogCard
import com.deerly.app.ui.theme.DeerColors
import com.deerly.app.ui.uiRev
import java.time.LocalDate

/** 某天记录列表弹层（对应鸿蒙 DaySheet.ets）。 */
@Composable
fun DaySheet(
    maxH: Dp,
    dayKeyStr: String,
    onClose: () -> Unit,
    onOpenEntry: (String) -> Unit
) {
    val ui = LocalUi.current
    @Suppress("UNUSED_VARIABLE")
    val rev = uiRev
    val list = db().entries.filter { dayKey(it.ts) == dayKeyStr }
    val kicker = if (list.isNotEmpty()) "DAY LOG · ${list.size} 次" else "DAY LOG"
    val title = remember(dayKeyStr) {
        val p = dayKeyStr.split("-")
        if (p.size < 3) {
            "当天记录"
        } else {
            try {
                val dt = LocalDate.of(p[0].toInt(), p[1].toInt(), p[2].toInt())
                "${p[1].toInt()} 月 ${p[2].toInt()} 日 · ${WD[dt.dayOfWeek.value % 7]}"
            } catch (_: Throwable) {
                "当天记录"
            }
        }
    }
    SheetPanel(maxH = maxH, fraction = 0.92f) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .verticalScroll(rememberScrollState())
                .padding(start = 18.dp, end = 18.dp, top = 12.dp, bottom = 26.dp)
        ) {
            DragBar()
            SheetHead(kicker = kicker, onClose = onClose)
            Text(
                text = title,
                color = Color.White,
                fontSize = 23.sp,
                fontWeight = FontWeight.ExtraBold,
                modifier = Modifier.padding(top = 4.dp, bottom = 12.dp)
            )
            if (list.isEmpty()) {
                Box(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(top = 48.dp, bottom = 48.dp),
                    contentAlignment = Alignment.Center
                ) {
                    MiniIcon("note", DeerColors.Txt3, 34.dp)
                }
            } else {
                Column(
                    modifier = Modifier.fillMaxWidth(),
                    verticalArrangement = Arrangement.spacedBy(10.dp)
                ) {
                    for (e in list) {
                        LogCard(
                            e = e,
                            showDelete = false,
                            onOpen = {
                                ui.vibrate(10)
                                onOpenEntry(e.id)
                            }
                        )
                    }
                }
            }
        }
    }
}
