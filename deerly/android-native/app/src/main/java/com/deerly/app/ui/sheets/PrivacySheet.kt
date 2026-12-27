package com.deerly.app.ui.sheets

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.deerly.app.data.db
import com.deerly.app.data.save
import com.deerly.app.platform.LocalUi
import com.deerly.app.ui.components.AppSwitch
import com.deerly.app.ui.components.DragBar
import com.deerly.app.ui.components.MiniIcon
import com.deerly.app.ui.components.SheetHead
import com.deerly.app.ui.components.SheetPanel
import com.deerly.app.ui.theme.DeerColors
import com.deerly.app.ui.theme.accentInkColor
import com.deerly.app.ui.uiRev

/** 隐私二级菜单（对应鸿蒙 PrivacySheet.ets）：口令开关 / 修改口令 / 计算器外壳 / 提示音与震动。 */
@Composable
fun PrivacySheet(
    maxH: Dp,
    onClose: () -> Unit,
    onChangePass: () -> Unit,
    onEnablePass: () -> Unit
) {
    val ui = LocalUi.current
    @Suppress("UNUSED_VARIABLE")
    val rev = uiRev
    val profile = db().profile
    val hasPass = profile.pass.isNotEmpty()
    val passOn = profile.passOn && hasPass

    SheetPanel(maxH = maxH, fraction = 0.86f) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(start = 18.dp, end = 18.dp, top = 12.dp, bottom = 26.dp)
        ) {
            DragBar()
            SheetHead(kicker = "PRIVACY · 隐私", onClose = onClose)
            Text(
                text = "隐私",
                color = DeerColors.White,
                fontSize = 22.sp,
                fontWeight = FontWeight.ExtraBold,
                modifier = Modifier.padding(top = 4.dp)
            )
            Text(
                text = "口令、计算器外壳与提示音都收在这里，设置只保存在本机。",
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
                PrivacySwitchRow(
                    title = "解锁口令",
                    sub = if (passOn) "已开启 · 打开应用时需输入 4 位口令" else "已关闭 · 打开应用不再验证口令",
                    on = passOn,
                    last = false
                ) { v ->
                    if (v && !hasPass) {
                        // 还没设过口令：先走设置口令流程，设置成功后由外层顺带打开。
                        onEnablePass()
                    } else {
                        db().profile.passOn = v
                        save()
                        ui.haptic("select")
                    }
                }
                PrivacyLinkRow(
                    title = if (hasPass) "修改口令" else "设置口令",
                    sub = if (hasPass) "重设 4 位数字口令" else "还没有设置口令",
                    last = false
                ) {
                    ui.haptic("tap")
                    onChangePass()
                }
                PrivacySwitchRow(
                    title = "启动计算器外壳",
                    sub = "开启后打开应用先看到计算器，输入口令再按 = 解锁",
                    on = profile.shell,
                    last = false
                ) { v ->
                    db().profile.shell = v
                    save()
                    ui.haptic("select")
                }
                PrivacySwitchRow(
                    title = "提示音与震动",
                    sub = "按键提示音与删除、保存等操作震动都跟随这个开关",
                    on = profile.sound,
                    last = true
                ) { v ->
                    db().profile.sound = v
                    save()
                    if (v) {
                        ui.beep("ding")
                        ui.haptic("success")
                    }
                }
            }
        }
    }
}

@Composable
private fun PrivacySwitchRow(
    title: String,
    sub: String,
    on: Boolean,
    last: Boolean,
    change: (Boolean) -> Unit
) {
    Row(
        modifier = Modifier.fillMaxWidth().padding(vertical = 13.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Column(modifier = Modifier.weight(1f).padding(end = 12.dp)) {
            Text(title, color = DeerColors.White, fontSize = 15.sp, fontWeight = FontWeight.Medium)
            Text(
                text = sub,
                color = DeerColors.Txt2,
                fontSize = 11.5.sp,
                lineHeight = 16.sp,
                modifier = Modifier.padding(top = 3.dp)
            )
        }
        AppSwitch(checked = on, onChange = change)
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

@Composable
private fun PrivacyLinkRow(title: String, sub: String, last: Boolean, onTap: () -> Unit) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .clickable(
                interactionSource = remember { MutableInteractionSource() },
                indication = null,
                onClick = onTap
            )
            .padding(vertical = 13.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Column(modifier = Modifier.weight(1f)) {
            Text(title, color = DeerColors.White, fontSize = 15.sp, fontWeight = FontWeight.Medium)
            Text(
                text = sub,
                color = DeerColors.Txt2,
                fontSize = 11.5.sp,
                modifier = Modifier.padding(top = 3.dp)
            )
        }
        MiniIcon("chevron", accentInkColor(), 16.dp)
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
