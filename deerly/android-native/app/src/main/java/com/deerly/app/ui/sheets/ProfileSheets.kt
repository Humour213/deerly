package com.deerly.app.ui.sheets

import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.deerly.app.data.AVATAR_PRESET_COUNT
import com.deerly.app.data.GENDER_OPTIONS
import com.deerly.app.data.avatarLevel
import com.deerly.app.data.avatarPresetId
import com.deerly.app.data.db
import com.deerly.app.data.isLocalAvatar
import com.deerly.app.data.save
import com.deerly.app.platform.Imgs
import com.deerly.app.platform.LocalUi
import com.deerly.app.ui.components.AmberBtn
import com.deerly.app.ui.components.DeerAvatar
import com.deerly.app.ui.components.DragBar
import com.deerly.app.ui.components.GhostBtn
import com.deerly.app.ui.components.SheetHead
import com.deerly.app.ui.components.SheetPanel
import com.deerly.app.ui.components.pressClickable
import com.deerly.app.ui.components.pressScale
import com.deerly.app.ui.components.pressTint
import com.deerly.app.ui.components.pressTintBg
import com.deerly.app.ui.theme.DeerColors
import com.deerly.app.ui.theme.accentColor
import com.deerly.app.ui.theme.accentInkColor
import com.deerly.app.ui.uiRev

/** 单选行（性别 / 头像等选项共用）：整行圆角底 + 按压变色，选中时描边并打勾。 */
@Composable
private fun OptionRow(label: String, selected: Boolean, onClick: () -> Unit) {
    val interaction = remember { MutableInteractionSource() }
    val pressed by interaction.collectIsPressedAsState()
    val base = if (selected) accentColor(0.14f) else DeerColors.overlay(0.06f)
    val bg = pressTint(pressed, if (selected) accentColor(0.22f) else DeerColors.overlay(0.12f), base)
    val shape = RoundedCornerShape(16.dp)
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .clip(shape)
            .pressTintBg(bg, 16.dp)
            .border(1.dp, if (selected) accentColor(0.5f) else DeerColors.overlay(0.06f), shape)
            .pressClickable(interactionSource = interaction, indication = null, onClick = onClick)
            .padding(horizontal = 16.dp, vertical = 15.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Text(
            text = label,
            color = DeerColors.White,
            fontSize = 16.sp,
            fontWeight = if (selected) FontWeight.Bold else FontWeight.Medium,
            modifier = Modifier.weight(1f)
        )
        Box(
            modifier = Modifier
                .size(20.dp)
                .clip(CircleShape)
                .background(if (selected) accentColor() else DeerColors.overlay(0.0f))
                .border(1.dp, if (selected) accentColor() else DeerColors.overlay(0.25f), CircleShape),
            contentAlignment = Alignment.Center
        ) {
            if (selected) {
                Text(text = "✓", color = DeerColors.White, fontSize = 11.sp, fontWeight = FontWeight.Bold)
            }
        }
    }
}

/** 性别选择半窗：固定四选一（男 / 女 / 武装直升机 / 沃尔玛购物袋），点一项即保存并关闭。 */
@Composable
fun GenderSheet(maxH: Dp, onClose: () -> Unit) {
    val ui = LocalUi.current
    @Suppress("UNUSED_VARIABLE")
    val rev = uiRev
    val cur = db().profile.gender

    fun pick(g: String) {
        val old = db().profile.gender
        db().profile.gender = g
        if (save()) {
            ui.haptic("success")
            ui.toast("已更新性别")
            onClose()
        } else {
            db().profile.gender = old
            ui.toast("保存失败，请重试")
        }
    }

    SheetPanel(maxH = maxH, fraction = 0.92f, header = {
        DragBar()
        SheetHead(kicker = "GENDER", onClose = onClose)
        Text(
            text = "性别",
            color = DeerColors.White,
            fontSize = 23.sp,
            fontWeight = FontWeight.ExtraBold,
            modifier = Modifier.padding(top = 4.dp)
        )
    }) {
        Column(
            modifier = Modifier.fillMaxWidth().padding(top = 4.dp),
            verticalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            for (g in GENDER_OPTIONS) {
                OptionRow(label = g, selected = cur == g) { pick(g) }
            }
        }
    }
}

@Composable
private fun AvatarCell(
    name: String,
    id: String,
    selected: Boolean,
    modifier: Modifier = Modifier,
    onClick: () -> Unit
) {
    val interaction = remember { MutableInteractionSource() }
    val pressed by interaction.collectIsPressedAsState()
    val scale = pressScale(pressed, small = true)
    Column(
        modifier = modifier
            .graphicsLayer {
                scaleX = scale.value
                scaleY = scale.value
            }
            .pressClickable(interactionSource = interaction, indication = null, onClick = onClick),
        horizontalAlignment = Alignment.CenterHorizontally
    ) {
        Box(contentAlignment = Alignment.Center) {
            DeerAvatar(name = name, avatar = id, sz = 56.dp, fs = 22.sp)
            if (selected) {
                Box(
                    Modifier
                        .size(56.dp)
                        .clip(CircleShape)
                        .border(2.dp, accentColor(), CircleShape)
                )
            }
        }
        Text(
            text = if (id.isEmpty()) "默认" else "Lv.${avatarLevel(id)}",
            color = if (selected) accentInkColor() else DeerColors.Txt2,
            fontSize = 11.sp,
            fontWeight = if (selected) FontWeight.SemiBold else FontWeight.Normal,
            modifier = Modifier.padding(top = 6.dp)
        )
    }
}

/** 头像选择半窗：内置鹿等级头像（lv01..lv11）+ 默认首字头像 + 从相册选图。 */
@Composable
fun AvatarSheet(maxH: Dp, onClose: () -> Unit) {
    val ui = LocalUi.current
    val ctx = LocalContext.current
    @Suppress("UNUSED_VARIABLE")
    val rev = uiRev
    val profile = db().profile
    val cur = profile.avatar
    val name = profile.name.ifEmpty { "机长" }

    fun applyAvatar(next: String, fromImport: Boolean = false) {
        val old = db().profile.avatar
        db().profile.avatar = next
        if (save()) {
            if (isLocalAvatar(old) && old != next) Imgs.drop(old)
            ui.haptic("success")
            ui.toast("已更换头像")
            onClose()
        } else {
            db().profile.avatar = old
            if (fromImport) Imgs.drop(next)
            ui.toast("保存失败，请重试")
        }
    }

    val pickPhoto = rememberLauncherForActivityResult(ActivityResultContracts.PickVisualMedia()) { uri ->
        if (uri == null) return@rememberLauncherForActivityResult
        val p = Imgs.importUri(ctx, uri)
        if (p == null) {
            ui.toast("选择图片失败")
        } else {
            applyAvatar(p, fromImport = true)
        }
    }

    SheetPanel(maxH = maxH, fraction = 0.92f, header = {
        DragBar()
        SheetHead(kicker = "AVATAR", onClose = onClose)
        Text(
            text = "头像",
            color = DeerColors.White,
            fontSize = 23.sp,
            fontWeight = FontWeight.ExtraBold,
            modifier = Modifier.padding(top = 4.dp)
        )
    }) {
        Column(modifier = Modifier.fillMaxWidth().padding(top = 4.dp)) {
            Text(
                text = "内置头像",
                color = DeerColors.Txt2,
                fontSize = 12.sp,
                fontWeight = FontWeight.Medium
            )
            val presets = remember {
                listOf("") + (1..AVATAR_PRESET_COUNT).map { avatarPresetId(it) }
            }
            Column(
                modifier = Modifier.fillMaxWidth().padding(top = 12.dp),
                verticalArrangement = Arrangement.spacedBy(14.dp)
            ) {
                for (row in presets.chunked(4)) {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.spacedBy(10.dp)
                    ) {
                        for (id in row) {
                            AvatarCell(
                                name = name,
                                id = id,
                                selected = cur == id,
                                modifier = Modifier.weight(1f)
                            ) { applyAvatar(id) }
                        }
                        repeat(4 - row.size) { Spacer(Modifier.weight(1f)) }
                    }
                }
            }
            Text(
                text = "也可以从相册选一张自己的图片",
                color = DeerColors.Txt2,
                fontSize = 12.sp,
                modifier = Modifier.padding(top = 18.dp)
            )
            AmberBtn(
                label = "从相册选择图片",
                modifier = Modifier.padding(top = 10.dp)
            ) {
                pickPhoto.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly))
            }
            if (cur.isNotEmpty()) {
                GhostBtn(
                    label = "恢复默认头像",
                    modifier = Modifier.padding(top = 10.dp)
                ) { applyAvatar("") }
            }
        }
    }
}
