package com.deerly.app.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.deerly.app.data.APP_VERSION
import com.deerly.app.data.C_CARD
import com.deerly.app.data.currentSkin
import com.deerly.app.data.db
import com.deerly.app.data.palette
import com.deerly.app.data.save
import com.deerly.app.platform.LocalUi
import com.deerly.app.ui.components.AppSwitch
import com.deerly.app.ui.components.MiniIcon
import com.deerly.app.ui.components.navBarBottom
import com.deerly.app.ui.theme.DeerColors
import com.deerly.app.ui.theme.accentColor
import com.deerly.app.ui.theme.accentInkColor
import com.deerly.app.ui.theme.hexColor
import com.deerly.app.ui.uiRev

/** 我的页（对应鸿蒙 MeView.ets）。 */
@Composable
fun MeScreen(
    onEditName: () -> Unit,
    onEditAge: () -> Unit,
    onEditGender: () -> Unit,
    onChangePass: () -> Unit,
    onExport: () -> Unit,
    onExportFile: () -> Unit,
    onImportFile: () -> Unit,
    onRestoreAuto: () -> Unit,
    onDisclaimer: () -> Unit,
    onWipe: () -> Unit,
    onSkins: () -> Unit
) {
    val ui = LocalUi.current
    @Suppress("UNUSED_VARIABLE")
    val rev = uiRev
    val p = palette()
    val navB = navBarBottom()
    val profile = db().profile
    val name = profile.name.ifEmpty { "机长" }
    val avatar = name.take(1).ifEmpty { "机" }
    val ageText = if (profile.age > 0) "${profile.age} 岁" else "未填"
    val genderText = profile.gender.ifEmpty { "未填" }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState())
            .padding(start = 18.dp, end = 18.dp, top = 18.dp, bottom = 100.dp + navB)
    ) {
        Column(Modifier.fillMaxWidth().padding(bottom = 16.dp)) {
            Text(
                text = "ME",
                color = accentInkColor(),
                fontSize = 11.sp,
                fontWeight = FontWeight.Bold,
                letterSpacing = 1.1.sp
            )
            Text(
                text = "我的",
                color = Color.White,
                fontSize = 33.sp,
                fontWeight = FontWeight.ExtraBold,
                modifier = Modifier.padding(top = 5.dp)
            )
        }

        // 资料卡
        val cardShape = RoundedCornerShape(24.dp)
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(bottom = 14.dp)
                .clip(cardShape)
                .background(hexColor(C_CARD), cardShape)
                .border(1.dp, Color.White.copy(alpha = 0.05f), cardShape)
                .padding(16.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Box(
                modifier = Modifier
                    .size(58.dp)
                    .clip(CircleShape)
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
                Text(avatar, color = Color.White, fontSize = 23.sp, fontWeight = FontWeight.Bold)
            }
            Column(modifier = Modifier.weight(1f).padding(start = 14.dp)) {
                Text(name, color = Color.White, fontSize = 18.sp, fontWeight = FontWeight.Bold)
                Text(
                    text = "DEERLY AIR",
                    color = DeerColors.Txt2,
                    fontSize = 12.sp,
                    modifier = Modifier.padding(top = 2.dp)
                )
            }
            val badgeShape = RoundedCornerShape(8.dp)
            Box(
                modifier = Modifier
                    .clip(badgeShape)
                    .border(1.dp, accentColor(0.45f), badgeShape)
                    .padding(horizontal = 8.dp, vertical = 3.dp)
            ) {
                Text(
                    text = "18+",
                    color = accentInkColor(),
                    fontSize = 10.5.sp,
                    fontWeight = FontWeight.Bold
                )
            }
        }

        // 设置卡
        val setShape = RoundedCornerShape(22.dp)
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .clip(setShape)
                .background(hexColor(C_CARD), setShape)
                .border(1.dp, Color.White.copy(alpha = 0.05f), setShape)
                .padding(horizontal = 16.dp)
        ) {
            InfoRow("昵称", name, false) { onEditName() }
            InfoRow("年龄", ageText, false) { onEditAge() }
            InfoRow("性别", genderText, false) { onEditGender() }
            InfoRow("解锁口令", "", false) { onChangePass() }
            InfoRow("涂装", currentSkin().name, false) { onSkins() }
            SwitchRow("启动计算器外壳", profile.shell, false) { v ->
                db().profile.shell = v
                save()
            }
            SwitchRow("提示音", profile.sound, true) { v ->
                db().profile.sound = v
                save()
                if (v) ui.beep("ding")
            }
        }

        // 功能卡
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = 14.dp)
                .clip(setShape)
                .background(hexColor(C_CARD), setShape)
                .border(1.dp, Color.White.copy(alpha = 0.05f), setShape)
                .padding(horizontal = 16.dp)
        ) {
            MeBtn("导出数据（JSON）", "download", false, false) { onExport() }
            MeBtn("导出到文件", "download", false, false) { onExportFile() }
            MeBtn("从文件恢复", "restore", false, false) { onImportFile() }
            MeBtn("恢复自动备份", "restore", false, false) { onRestoreAuto() }
            MeBtn("免责声明", "info", false, false) { onDisclaimer() }
            MeBtn("清空全部航迹", "trash", true, true) { onWipe() }
        }

        Text(
            text = "鹿了吗 v$APP_VERSION",
            color = Color(235, 235, 245, 87),
            fontSize = 11.sp,
            textAlign = TextAlign.Center,
            modifier = Modifier.fillMaxWidth().padding(top = 16.dp)
        )
    }
}

@Composable
private fun InfoRow(title: String, sub: String, last: Boolean, onTap: () -> Unit) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .clickable(
                interactionSource = androidx.compose.runtime.remember { MutableInteractionSource() },
                indication = null,
                onClick = onTap
            )
            .padding(vertical = 15.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Column(modifier = Modifier.weight(1f)) {
            Text(title, color = Color.White, fontSize = 15.sp, fontWeight = FontWeight.Medium)
            if (sub.isNotEmpty()) {
                Text(
                    text = sub,
                    color = DeerColors.Txt2,
                    fontSize = 12.sp,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis,
                    modifier = Modifier.padding(top = 2.dp)
                )
            }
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

@Composable
private fun SwitchRow(title: String, on: Boolean, last: Boolean, change: (Boolean) -> Unit) {
    Row(
        modifier = Modifier.fillMaxWidth().padding(vertical = 15.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Text(
            text = title,
            color = Color.White,
            fontSize = 15.sp,
            fontWeight = FontWeight.Medium,
            modifier = Modifier.weight(1f)
        )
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
private fun MeBtn(label: String, icon: String, danger: Boolean, last: Boolean, onTap: () -> Unit) {
    val color = if (danger) DeerColors.Danger else Color.White
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .clickable(
                interactionSource = androidx.compose.runtime.remember { MutableInteractionSource() },
                indication = null,
                onClick = onTap
            )
            .padding(vertical = 15.dp),
        horizontalArrangement = Arrangement.Center,
        verticalAlignment = Alignment.CenterVertically
    ) {
        MiniIcon(icon, color, 16.dp)
        Text(
            text = label,
            color = color,
            fontSize = 15.sp,
            fontWeight = FontWeight.Medium,
            modifier = Modifier.padding(start = 8.dp)
        )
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
