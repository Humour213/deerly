package com.deerly.app.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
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
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.deerly.app.data.APP_VERSION
import com.deerly.app.data.currentSkin
import com.deerly.app.data.db
import com.deerly.app.data.palette
import com.deerly.app.ui.components.DeerAvatar
import com.deerly.app.ui.components.MiniIcon
import com.deerly.app.ui.components.navBarBottom
import com.deerly.app.ui.components.pressClickable
import com.deerly.app.ui.components.pressScale
import com.deerly.app.ui.components.pressTint
import com.deerly.app.ui.components.pressTintBg
import com.deerly.app.ui.components.statusBarTop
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
    onEditAvatar: () -> Unit,
    onData: () -> Unit,
    onDisclaimer: () -> Unit,
    onSkins: () -> Unit,
    onPrivacy: () -> Unit
) {
    @Suppress("UNUSED_VARIABLE")
    val rev = uiRev
    val p = palette()
    val navB = navBarBottom()
    val statB = statusBarTop()
    val profile = db().profile
    val name = profile.name.ifEmpty { "机长" }
    val ageText = if (profile.age > 0) "${profile.age} 岁" else "未填"
    val genderText = profile.gender.ifEmpty { "未填" }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState())
            .padding(start = 18.dp, end = 18.dp, top = 18.dp + statB, bottom = 100.dp + navB)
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
                color = DeerColors.White,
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
                .background(DeerColors.Card, cardShape)
                .border(1.dp, DeerColors.overlay(0.05f), cardShape)
                .padding(16.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            // 点头像即可更换（内置鹿等级头像 / 从相册选图）。
            val avInteraction = remember { MutableInteractionSource() }
            val avPressed by avInteraction.collectIsPressedAsState()
            val avScale = pressScale(avPressed, small = true)
            DeerAvatar(
                name = name,
                avatar = profile.avatar,
                sz = 58.dp,
                fs = 23.sp,
                modifier = Modifier
                    .graphicsLayer {
                        scaleX = avScale.value
                        scaleY = avScale.value
                    }
                    .pressClickable(
                        interactionSource = avInteraction,
                        indication = null,
                        onClick = onEditAvatar
                    )
            )
            Column(modifier = Modifier.weight(1f).padding(start = 14.dp)) {
                Text(name, color = DeerColors.White, fontSize = 18.sp, fontWeight = FontWeight.Bold)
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
                .background(DeerColors.Card, setShape)
                .border(1.dp, DeerColors.overlay(0.05f), setShape)
                .padding(horizontal = 6.dp)
        ) {
            InfoRow("昵称", name, false) { onEditName() }
            InfoRow("年龄", ageText, false) { onEditAge() }
            InfoRow("性别", genderText, false) { onEditGender() }
            InfoRow("涂装", currentSkin().name, false) { onSkins() }
            InfoRow("隐私", "", true) { onPrivacy() }
        }

        // 功能卡
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = 14.dp)
                .clip(setShape)
                .background(DeerColors.Card, setShape)
                .border(1.dp, DeerColors.overlay(0.05f), setShape)
                .padding(horizontal = 16.dp)
        ) {
            MeBtn("数据管理", "download", false, false) { onData() }
            MeBtn("免责声明", "info", false, true) { onDisclaimer() }
        }

        Text(
            text = "鹿了吗 v$APP_VERSION",
            color = DeerColors.Txt3,
            fontSize = 11.sp,
            textAlign = TextAlign.Center,
            modifier = Modifier.fillMaxWidth().padding(top = 16.dp)
        )
    }
}

@Composable
private fun InfoRow(title: String, sub: String, last: Boolean, onTap: () -> Unit) {
    val interaction = remember { MutableInteractionSource() }
    val pressed by interaction.collectIsPressedAsState()
    // 信息行只做背景变色反馈（同日志行），不做放大缩放，避免整行文字跟着抖动。
    // 起止色都用 CardDown（仅 alpha 不同）：透明色的 RGB 是纯黑，若用 Color.Transparent 插值中间帧会先发暗「闪一下」。
    val bg = pressTint(pressed, DeerColors.CardDown, DeerColors.CardDown.copy(alpha = 0f))
    Column(Modifier.fillMaxWidth()) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 10.dp)
                .clip(RoundedCornerShape(14.dp))
                .pressTintBg(bg, 14.dp)
                .pressClickable(
                    interactionSource = interaction,
                    indication = null,
                    onClick = onTap
                )
                .padding(vertical = 15.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Column(modifier = Modifier.weight(1f)) {
                Text(title, color = DeerColors.White, fontSize = 15.sp, fontWeight = FontWeight.Medium)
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
            Box(Modifier.fillMaxWidth().padding(horizontal = 10.dp)) {
                Box(
                    Modifier
                        .fillMaxWidth()
                        .height(1.dp)
                        .background(DeerColors.Sep)
                )
            }
        }
    }
}

@Composable
private fun MeBtn(label: String, icon: String, danger: Boolean, last: Boolean, onTap: () -> Unit) {
    val color = if (danger) DeerColors.Danger else DeerColors.White
    val interaction = remember { MutableInteractionSource() }
    val pressed by interaction.collectIsPressedAsState()
    val scale = pressScale(pressed)
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .graphicsLayer {
                scaleX = scale.value
                scaleY = scale.value
            }
            .pressClickable(
                interactionSource = interaction,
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
