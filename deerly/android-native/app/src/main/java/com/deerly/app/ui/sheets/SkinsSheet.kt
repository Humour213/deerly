package com.deerly.app.ui.sheets

import com.deerly.app.ui.theme.DeerColors

import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.rotate
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.deerly.app.data.SKINS
import com.deerly.app.data.SkinDef
import com.deerly.app.data.db
import com.deerly.app.data.dustText
import com.deerly.app.data.infiniteDust
import com.deerly.app.data.paletteById
import com.deerly.app.data.save
import com.deerly.app.platform.LocalUi
import com.deerly.app.ui.components.DragBar
import com.deerly.app.ui.components.MiniIcon
import com.deerly.app.ui.components.SheetHead
import com.deerly.app.ui.components.SheetPanel
import com.deerly.app.ui.theme.accentColor
import com.deerly.app.ui.theme.dayMode
import com.deerly.app.ui.theme.hexColor
import com.deerly.app.ui.uiRev

private val SpringEase = CubicBezierEasing(0.3f, 1.3f, 0.5f, 1f)

/** 涂装 / 星尘兑换（对应鸿蒙 SkinsSheet.ets）。 */
@Composable
fun SkinsSheet(
    maxH: Dp,
    onClose: () -> Unit,
    onBuy: (id: String, name: String, price: Int) -> Unit
) {
    val ui = LocalUi.current
    @Suppress("UNUSED_VARIABLE")
    val rev = uiRev
    val ownedList = db().owned
    val current = db().skin

    val dayNow = db().day

    fun setDay(v: Boolean) {
        if (db().day == v) return
        ui.haptic("select")
        db().day = v
        save()
        ui.beep("ding")
        ui.toast(if (v) "已切换到白天模式" else "已切换到黑夜模式")
    }

    fun tapSkin(s: SkinDef) {
        ui.haptic("select")
        if (ownedList.contains(s.id)) {
            if (current != s.id) {
                db().skin = s.id
                save()
                ui.beep("ding")
                ui.toast("已换上 ${s.name}")
            }
            return
        }
        if (infiniteDust() || db().stardust >= s.price) {
            onBuy(s.id, s.name, s.price)
        } else {
            ui.toast("星尘不足，还差 ${s.price - db().stardust} ✦")
        }
    }

    SheetPanel(maxH = maxH, fraction = 0.92f) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(start = 18.dp, end = 18.dp, top = 12.dp, bottom = 26.dp)
        ) {
            DragBar()
            SheetHead(kicker = "THEMES · 星尘兑换", onClose = onClose)
            Text(
                text = "涂装",
                color = DeerColors.White,
                fontSize = 23.sp,
                fontWeight = FontWeight.ExtraBold,
                modifier = Modifier.padding(top = 4.dp)
            )
            Row(Modifier.fillMaxWidth().padding(top = 4.dp, bottom = 16.dp)) {
                Text(
                    text = "✦ ${dustText()}",
                    color = DeerColors.Gold,
                    fontSize = 12.5.sp,
                    fontWeight = FontWeight.Bold
                )
            }
            // 白天 / 黑夜模式切换
            val modeShape = RoundedCornerShape(20.dp)
            val segShape = RoundedCornerShape(999.dp)
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(bottom = 16.dp)
                    .clip(modeShape)
                    .background(DeerColors.Card, modeShape)
                    .border(1.dp, DeerColors.overlay(0.08f), modeShape)
                    .padding(start = 16.dp, end = 12.dp, top = 12.dp, bottom = 12.dp),
                verticalAlignment = Alignment.CenterVertically
            ) {
                Column(Modifier.weight(1f)) {
                    Text(
                        text = "显示模式",
                        color = DeerColors.White,
                        fontSize = 14.5.sp,
                        fontWeight = FontWeight.Medium
                    )
                    Text(
                        text = if (dayNow) "白天模式 · 明亮清爽" else "黑夜模式 · 沉浸护眼",
                        color = DeerColors.Txt2,
                        fontSize = 11.5.sp,
                        modifier = Modifier.padding(top = 2.dp)
                    )
                }
                Row(
                    modifier = Modifier
                        .clip(segShape)
                        .background(DeerColors.overlay(0.08f), segShape)
                        .border(1.dp, DeerColors.overlay(0.06f), segShape)
                        .padding(3.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    ModeOption("黑夜", !dayNow) { setDay(false) }
                    ModeOption("白天", dayNow) { setDay(true) }
                }
            }
            for (row in SKINS.chunked(2)) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(14.dp)
                ) {
                    for (s in row) {
                        SkinCard(
                            s = s,
                            isOwned = ownedList.contains(s.id),
                            isCurrent = current == s.id,
                            modifier = Modifier.weight(1f),
                            onTap = { tapSkin(s) }
                        )
                    }
                    if (row.size < 2) Spacer(Modifier.weight(1f))
                }
            }
        }
    }
}

@Composable
private fun ModeOption(label: String, on: Boolean, onTap: () -> Unit) {
    val shape = RoundedCornerShape(999.dp)
    Text(
        text = label,
        color = if (on) Color.White else DeerColors.Txt2,
        fontSize = 12.5.sp,
        fontWeight = FontWeight.Bold,
        textAlign = TextAlign.Center,
        modifier = Modifier
            .clip(shape)
            .background(if (on) accentColor() else Color.Transparent, shape)
            .clickable(
                interactionSource = remember { MutableInteractionSource() },
                indication = null,
                onClick = onTap
            )
            .padding(horizontal = 16.dp, vertical = 7.dp)
    )
}

@Composable
private fun SkinCard(
    s: SkinDef,
    isOwned: Boolean,
    isCurrent: Boolean,
    modifier: Modifier,
    onTap: () -> Unit
) {
    val interaction = remember { MutableInteractionSource() }
    val pressed by interaction.collectIsPressedAsState()
    val scale by animateFloatAsState(
        targetValue = if (pressed) 0.95f else 1f,
        animationSpec = tween(160, easing = SpringEase),
        label = "skinScale"
    )
    val shape = RoundedCornerShape(20.dp)
    val pal = paletteById(s.id)
    val stops = (pal?.art ?: emptyList()).map { it.second.toFloat() to hexColor(it.first) }
        .let { l -> if (l.isEmpty()) arrayOf(0f to Color(0xFF23945A), 1f to Color(0xFF0F2A1D)) else l.toTypedArray() }
    Column(
        modifier = modifier
            .padding(bottom = 16.dp)
            .graphicsLayer {
                scaleX = scale
                scaleY = scale
            }
            .clickable(interactionSource = interaction, indication = null, onClick = onTap),
        horizontalAlignment = Alignment.Start
    ) {
        Box(
            modifier = Modifier
                .fillMaxWidth()
                .aspectRatio(1f)
                .clip(shape)
                .background(
                    Brush.linearGradient(
                        *stops,
                        start = Offset.Zero,
                        end = Offset.Infinite
                    ),
                    shape
                )
                .then(
                    if (isCurrent) Modifier.border(2.5.dp, accentColor(), shape) else Modifier
                )
        ) {
            Canvas(Modifier.matchParentSize()) {
                val w = size.width
                val h = size.height
                fun glow(cx: Float, cy: Float, r: Float, color: Color) {
                    val c = Offset(w * cx, h * cy)
                    val radius = w * r
                    drawCircle(
                        brush = Brush.radialGradient(listOf(color, color.copy(alpha = 0f)), center = c, radius = radius),
                        radius = radius,
                        center = c
                    )
                }
                when (s.id) {
                    "moss" -> glow(0.16f, 0.08f, 0.9f, hexColor(pal?.l4 ?: "#FFD60A"))
                    "aurora" -> {
                        glow(0.84f, 0.12f, 0.9f, hexColor(pal?.l4 ?: "#BF5AF2"))
                        glow(0.14f, 0.86f, 0.85f, hexColor(pal?.l3 ?: "#64D2FF"))
                    }
                    "tangyuan" -> glow(0.20f, 0.12f, 0.9f, hexColor(pal?.l4 ?: "#FFE3BC"))
                    else -> glow(0.82f, 0.84f, 0.9f, hexColor(pal?.l4 ?: "#FF7AA8"))
                }
                glow(0.80f, 0.88f, 0.72f, DeerColors.overlay(0.28f))
            }
            Box(
                modifier = Modifier
                    .offset(x = 14.dp, y = 12.dp)
                    .size(width = 56.dp, height = 26.dp)
                    .rotate(-24f)
                    .clip(RoundedCornerShape(26.dp))
                    .background(DeerColors.overlay(0.55f))
            )
            val pill = RoundedCornerShape(999.dp)
            if (isCurrent) {
                Box(
                    modifier = Modifier
                        .align(Alignment.TopEnd)
                        .padding(top = 10.dp, end = 10.dp)
                        .clip(pill)
                        .background(DeerColors.overlay(0.95f))
                        .padding(horizontal = 7.dp, vertical = 4.dp)
                ) {
                    MiniIcon("check", Color(0xFF111111), 12.dp)
                }
            } else if (!isOwned) {
                Box(
                    modifier = Modifier
                        .align(Alignment.TopEnd)
                        .padding(top = 10.dp, end = 10.dp)
                        .clip(pill)
                        .background(if (dayMode) Color.White.copy(alpha = 0.78f) else Color.Black.copy(alpha = 0.42f))
                        .border(1.dp, if (dayMode) DeerColors.overlay(0.10f) else DeerColors.overlay(0.18f), pill)
                        .padding(horizontal = 9.dp, vertical = 4.dp)
                ) {
                    Text(
                        text = "✦ ${s.price}",
                        color = DeerColors.OnArt,
                        fontSize = 10.5.sp,
                        fontWeight = FontWeight.Medium
                    )
                }
            }
        }
        Text(
            text = s.name,
            color = DeerColors.White,
            fontSize = 14.5.sp,
            fontWeight = FontWeight.Medium,
            modifier = Modifier.padding(top = 8.dp)
        )
    }
}
