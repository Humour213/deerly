package com.deerly.app.ui.sheets

import android.Manifest
import android.content.pm.PackageManager
import android.os.Build
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.Image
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
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawWithContent
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.asAndroidBitmap
import androidx.compose.ui.graphics.layer.drawLayer
import androidx.compose.ui.graphics.rememberGraphicsLayer
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextDecoration
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.core.content.ContextCompat
import com.deerly.app.data.DEST
import com.deerly.app.data.GATES
import com.deerly.app.data.MOODS
import com.deerly.app.data.WD
import com.deerly.app.data.db
import com.deerly.app.data.destFor
import com.deerly.app.data.findEntryIndex
import com.deerly.app.data.flightNum
import com.deerly.app.data.fmtDur
import com.deerly.app.data.fmtHM
import com.deerly.app.data.fmtWhen
import com.deerly.app.data.frequencyText
import com.deerly.app.data.pick
import com.deerly.app.data.save
import com.deerly.app.platform.Imgs
import com.deerly.app.platform.LocalUi
import com.deerly.app.ui.components.AmberBtn
import com.deerly.app.ui.components.Chip
import com.deerly.app.ui.components.DragBar
import com.deerly.app.ui.components.GhostBtn
import com.deerly.app.ui.components.MiniIcon
import com.deerly.app.ui.components.SheetHead
import com.deerly.app.ui.components.SheetPanel
import com.deerly.app.ui.theme.DeerColors
import com.deerly.app.ui.uiRev
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import java.time.Instant
import java.time.ZoneId

private val Cream = Color(0xFFF7F1E1)
private val Ink = Color(0xFF1A2A21)
private val Muted = Color(0xFF6C7B6A)
private val Terra = Color(0xFFB5522A)

private fun makeBars(id: String, dest: String, num: Int): List<Int> {
    var seed = 0L
    for (c in id + dest + num.toString()) {
        seed = (seed * 31 + c.code) and 0xFFFFFFFFL
    }
    val out = mutableListOf<Int>()
    while (out.size < 28) {
        seed = (seed * 1103515245L + 12345L) and 0xFFFFFFFFL
        out.add(2 + (seed % 4).toInt())
    }
    return out
}

private fun wdOf(ts: Long): String {
    val d = Instant.ofEpochMilli(ts).atZone(ZoneId.systemDefault())
    return WD[d.dayOfWeek.value % 7]
}

@Composable
private fun MetaCol(label: String, value: String, modifier: Modifier = Modifier) {
    Column(modifier) {
        Text(
            text = label,
            color = Muted,
            fontSize = 6.5.sp,
            fontWeight = FontWeight.Medium,
            letterSpacing = 0.2.sp
        )
        Text(
            text = value,
            color = Ink,
            fontSize = 12.5.sp,
            fontWeight = FontWeight.ExtraBold,
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
            modifier = Modifier.padding(top = 3.dp)
        )
    }
}

@Composable
private fun DetailCol(label: String, value: String, modifier: Modifier = Modifier) {
    Column(modifier) {
        Text(text = label, color = DeerColors.Txt3, fontSize = 10.sp, letterSpacing = 0.4.sp)
        Text(
            text = value,
            color = Color.White,
            fontSize = 12.sp,
            fontWeight = FontWeight.Medium,
            maxLines = 1,
            overflow = TextOverflow.Ellipsis
        )
    }
}

/** 登机牌面板（对应鸿蒙 ResultSheet.ets）。 */
@Composable
fun ResultSheet(
    maxH: Dp,
    entryId: String,
    mode: String,
    lit: Boolean,
    dust: Int,
    onClose: () -> Unit,
    onSource: () -> Unit
) {
    val ui = LocalUi.current
    val ctx = LocalContext.current
    @Suppress("UNUSED_VARIABLE")
    val rev = uiRev
    val idx = findEntryIndex(entryId)
    if (idx < 0) {
        LaunchedEffect(Unit) { onClose() }
        return
    }
    val e = db().entries[idx]
    val num = flightNum(idx)

    var hideTime by remember(entryId) { mutableStateOf(e.hideTime) }
    var dest by remember(entryId) { mutableStateOf(e.dest) }
    var gate by remember(entryId) { mutableStateOf(e.gate) }
    var bars by remember(entryId) { mutableStateOf(makeBars(e.id, e.dest, num)) }

    val rerollLabel = if (e.site.isNotEmpty()) "换个登机口" else "换个目的地"
    val beatLine = frequencyText()
    val passLayer = rememberGraphicsLayer()
    val scope = rememberCoroutineScope()
    var saving by remember { mutableStateOf(false) }

    LaunchedEffect(entryId, mode) {
        if (mode != "review") {
            ui.beep(if (lit) "star" else "ding")
            if (lit) {
                ui.vibrate(18)
                delay(58)
                ui.vibrate(24)
            } else {
                ui.vibrate(18)
            }
        }
    }

    fun toggleTime() {
        val i = findEntryIndex(entryId)
        if (i < 0) return
        val en = db().entries[i]
        en.hideTime = !en.hideTime
        hideTime = en.hideTime
        save()
        ui.vibrate(12)
    }

    fun reroll() {
        val i = findEntryIndex(entryId)
        if (i < 0) return
        val en = db().entries[i]
        val old = en.dest
        if (en.site.isNotEmpty()) {
            en.dest = destFor(en.site, old)
        } else {
            var nd = pick(DEST)
            var guard = 0
            while (nd == old && guard++ < 30) nd = pick(DEST)
            en.dest = nd
        }
        en.gate = pick(GATES)
        dest = en.dest
        gate = en.gate
        bars = makeBars(en.id, en.dest, num)
        save()
        ui.vibrate(12)
    }

    fun doSave() {
        if (saving) return
        saving = true
        scope.launch {
            try {
                val bmp = passLayer.toImageBitmap().asAndroidBitmap()
                val ok = Imgs.saveToGallery(ctx, bmp)
                ui.toast(if (ok) "已保存到相册" else "保存失败")
            } catch (_: Throwable) {
                ui.toast("保存失败")
            } finally {
                saving = false
            }
        }
    }

    val permLauncher = rememberLauncherForActivityResult(ActivityResultContracts.RequestPermission()) { granted ->
        if (granted) doSave() else ui.toast("未授予存储权限，无法保存")
    }

    fun requestSave() {
        if (Build.VERSION.SDK_INT < 29 &&
            ContextCompat.checkSelfPermission(ctx, Manifest.permission.WRITE_EXTERNAL_STORAGE) != PackageManager.PERMISSION_GRANTED
        ) {
            permLauncher.launch(Manifest.permission.WRITE_EXTERNAL_STORAGE)
        } else {
            doSave()
        }
    }

    val p = db().profile
    val nameText = p.name.ifEmpty { "机长" }
    val genderText = p.gender.ifEmpty { "未填" }
    val ageText = if (p.age > 0) "${p.age} 岁" else "未填"
    val moodText = MOODS.getOrNull(e.mood)?.ifEmpty { "" }?.ifEmpty { "—" } ?: "—"
    val durText = fmtDur(e.dur).ifEmpty { "—" }
    val noteText = e.note
    val siteText = e.site.ifEmpty { "—" }
    val tagText = if (e.tags.isNotEmpty()) e.tags.joinToString(" · ") else "—"
    val hasImg = e.img.isNotEmpty()
    val imgBmp = if (hasImg) remember(e.img) { Imgs.decode(e.img, 800) } else null

    val titleText: String
    val starText: String
    val dustStr: String
    if (mode == "review") {
        titleText = "登机牌"
        starText = "DEER-$num · ${fmtWhen(e.ts)} ${wdOf(e.ts)}"
        dustStr = ""
    } else {
        titleText = "登机牌已生成"
        starText = if (lit) "✓ 今日首飞" else "✓ 已记录"
        dustStr = if (dust > 0) "✦ +$dust" else ""
    }

    SheetPanel(maxH = maxH, fraction = 0.92f) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .verticalScroll(rememberScrollState())
                .padding(start = 18.dp, end = 18.dp, top = 12.dp, bottom = 26.dp)
        ) {
            DragBar()
            SheetHead(kicker = "BOARDING PASS", onClose = onClose)
            Text(
                text = titleText,
                color = Color.White,
                fontSize = 23.sp,
                fontWeight = FontWeight.ExtraBold,
                modifier = Modifier.padding(top = 4.dp, bottom = 12.dp)
            )

            // 登机牌卡（可被截图保存）
            val passShape = RoundedCornerShape(18.dp)
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .shadow(
                        24.dp, passShape, clip = false,
                        ambientColor = Color.Black.copy(alpha = 0.55f),
                        spotColor = Color.Black.copy(alpha = 0.55f)
                    )
                    .drawWithContent {
                        passLayer.record { this@drawWithContent.drawContent() }
                        drawLayer(passLayer)
                    }
                    .clip(passShape)
                    .background(Cream, passShape)
                    .padding(start = 16.dp, end = 16.dp, top = 14.dp, bottom = 12.dp)
            ) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text(
                        text = "DEERLY AIR",
                        color = Ink,
                        fontSize = 12.sp,
                        fontWeight = FontWeight.ExtraBold,
                        letterSpacing = 0.5.sp
                    )
                    Spacer(Modifier.weight(1f))
                    val pill = RoundedCornerShape(999.dp)
                    Box(
                        modifier = Modifier
                            .clip(pill)
                            .border(1.dp, Ink.copy(alpha = 0.5f), pill)
                            .padding(horizontal = 9.dp, vertical = 4.dp)
                    ) {
                        Text(
                            text = "ECONOMY · 经济舱",
                            color = Muted,
                            fontSize = 7.5.sp,
                            fontWeight = FontWeight.Medium
                        )
                    }
                }
                Row(
                    modifier = Modifier.fillMaxWidth().padding(top = 12.dp),
                    verticalAlignment = Alignment.Bottom
                ) {
                    Column {
                        Text("FROM · 起点", color = Muted, fontSize = 6.5.sp, fontWeight = FontWeight.Medium)
                        Text(
                            text = "此刻",
                            color = Ink,
                            fontSize = 28.sp,
                            fontWeight = FontWeight.ExtraBold,
                            modifier = Modifier.padding(top = 2.dp)
                        )
                    }
                    Text(
                        text = "→",
                        color = Terra,
                        fontSize = 20.sp,
                        fontWeight = FontWeight.Bold,
                        modifier = Modifier.padding(start = 8.dp, end = 8.dp, bottom = 4.dp)
                    )
                    Column(
                        modifier = Modifier.weight(1f),
                        horizontalAlignment = Alignment.End
                    ) {
                        Text("TO · 目的地", color = Muted, fontSize = 6.5.sp, fontWeight = FontWeight.Medium)
                        Text(
                            text = dest,
                            color = Terra,
                            fontSize = 28.sp,
                            fontWeight = FontWeight.ExtraBold,
                            maxLines = 1,
                            overflow = TextOverflow.Ellipsis,
                            modifier = Modifier.padding(top = 2.dp)
                        )
                    }
                }
                // 虚线分隔
                androidx.compose.foundation.Canvas(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(top = 12.dp)
                        .height(1.5.dp)
                ) {
                    drawLine(
                        color = Ink.copy(alpha = 0.4f),
                        start = androidx.compose.ui.geometry.Offset(0f, size.height / 2f),
                        end = androidx.compose.ui.geometry.Offset(size.width, size.height / 2f),
                        strokeWidth = size.height,
                        pathEffect = androidx.compose.ui.graphics.PathEffect.dashPathEffect(
                            floatArrayOf(5.dp.toPx(), 4.dp.toPx())
                        )
                    )
                }
                Row(
                    modifier = Modifier.fillMaxWidth().padding(top = 10.dp),
                    horizontalArrangement = Arrangement.spacedBy(10.dp),
                    verticalAlignment = Alignment.Top
                ) {
                    MetaCol("航班 FLIGHT", "DEER-$num", Modifier.weight(1f))
                    MetaCol("登机 BOARDING", if (hideTime) "--:--" else fmtHM(e.ts), Modifier.weight(1f))
                }
                Row(
                    modifier = Modifier.fillMaxWidth().padding(top = 8.dp),
                    horizontalArrangement = Arrangement.spacedBy(10.dp),
                    verticalAlignment = Alignment.Top
                ) {
                    MetaCol("登机口 GATE", gate, Modifier.weight(1f))
                    MetaCol("座位 SEAT", e.seat, Modifier.weight(1f))
                }
                if (hasImg && imgBmp != null) {
                    Image(
                        bitmap = imgBmp,
                        contentDescription = null,
                        modifier = Modifier
                            .fillMaxWidth()
                            .padding(top = 10.dp)
                            .height(84.dp)
                            .clip(RoundedCornerShape(10.dp))
                            .background(Color(0xFFEDE4D0)),
                        contentScale = ContentScale.Crop
                    )
                }
                Row(
                    modifier = Modifier.fillMaxWidth().padding(top = 10.dp),
                    verticalAlignment = Alignment.Bottom
                ) {
                    Row(
                        modifier = Modifier
                            .fillMaxWidth(0.46f)
                            .height(22.dp)
                            .clip(RoundedCornerShape(1.dp)),
                        horizontalArrangement = Arrangement.spacedBy(1.5.dp),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        for (w in bars) {
                            Box(
                                Modifier
                                    .width(w.dp)
                                    .height(22.dp)
                                    .background(Ink)
                            )
                        }
                    }
                    Spacer(Modifier.weight(1f))
                    Column(horizontalAlignment = Alignment.End) {
                        Text("登机牌 NO.", color = Muted, fontSize = 6.5.sp, fontWeight = FontWeight.Medium)
                        Text(
                            text = "$num",
                            color = Ink,
                            fontSize = 14.sp,
                            fontWeight = FontWeight.ExtraBold,
                            modifier = Modifier.padding(top = 1.dp)
                        )
                    }
                }
            }

            // 详情
            val detailShape = RoundedCornerShape(18.dp)
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(top = 12.dp)
                    .clip(detailShape)
                    .background(Color.White.copy(alpha = 0.055f), detailShape)
                    .border(1.dp, Color.White.copy(alpha = 0.07f), detailShape)
                    .padding(12.dp),
                horizontalArrangement = Arrangement.spacedBy(12.dp),
                verticalAlignment = Alignment.Top
            ) {
                if (hasImg && imgBmp != null) {
                    Image(
                        bitmap = imgBmp,
                        contentDescription = null,
                        modifier = Modifier
                            .size(74.dp)
                            .clip(RoundedCornerShape(14.dp))
                            .background(Color(0xFF2C2C2E)),
                        contentScale = ContentScale.Crop
                    )
                }
                Column(
                    modifier = Modifier.weight(1f),
                    verticalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.spacedBy(10.dp)
                    ) {
                        DetailCol("机长", nameText, Modifier.weight(1f))
                        DetailCol("性别", genderText, Modifier.weight(1f))
                        DetailCol("年龄", ageText, Modifier.weight(1f))
                        DetailCol("心情", moodText, Modifier.weight(1f))
                    }
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.spacedBy(10.dp)
                    ) {
                        DetailCol("目的地", dest, Modifier.weight(1f))
                        DetailCol("时长", durText, Modifier.weight(1f))
                        DetailCol("路线", siteText, Modifier.weight(1f))
                        DetailCol("标签", tagText, Modifier.weight(1f))
                    }
                    if (noteText.isNotEmpty()) {
                        Column(Modifier.fillMaxWidth().padding(top = 6.dp)) {
                            Box(
                                Modifier
                                    .fillMaxWidth()
                                    .height(1.dp)
                                    .background(Color.White.copy(alpha = 0.09f))
                            )
                            Column(Modifier.padding(top = 6.dp)) {
                                Text("心得", color = DeerColors.Txt3, fontSize = 10.sp, letterSpacing = 0.4.sp)
                                Text(
                                    text = noteText,
                                    color = Color.White,
                                    fontSize = 12.sp,
                                    fontWeight = FontWeight.Medium,
                                    maxLines = 2,
                                    overflow = TextOverflow.Ellipsis
                                )
                            }
                        }
                    }
                }
            }

            Row(
                modifier = Modifier.fillMaxWidth().padding(top = 12.dp),
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(text = starText, color = DeerColors.Txt2, fontSize = 12.sp)
                Spacer(Modifier.weight(1f))
                if (dustStr.isNotEmpty()) {
                    Text(
                        text = dustStr,
                        color = Color(0xFFFFD27A),
                        fontSize = 12.5.sp,
                        fontWeight = FontWeight.Bold
                    )
                }
            }

            // 金色胶囊
            val goldShape = RoundedCornerShape(16.dp)
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(top = 10.dp)
                    .clip(goldShape)
                    .background(Color(255, 210, 122, 26), goldShape)
                    .border(1.dp, Color(255, 210, 122, 56), goldShape)
                    .clickable(
                        interactionSource = remember { MutableInteractionSource() },
                        indication = null
                    ) { onSource() }
                    .padding(vertical = 10.dp),
                horizontalArrangement = Arrangement.Center,
                verticalAlignment = Alignment.CenterVertically
            ) {
                MiniIcon("star", Color(0xFFFFD27A), 13.dp)
                Text(
                    text = beatLine,
                    color = Color(0xFFFFD27A),
                    fontSize = 12.5.sp,
                    fontWeight = FontWeight.Bold,
                    modifier = Modifier.padding(start = 6.dp)
                )
            }

            Text(
                text = "参考依据",
                color = DeerColors.Txt2,
                fontSize = 11.sp,
                textDecoration = TextDecoration.Underline,
                modifier = Modifier
                    .padding(top = 7.dp)
                    .clickable(
                        interactionSource = remember { MutableInteractionSource() },
                        indication = null
                    ) { onSource() }
            )

            Row(
                modifier = Modifier.fillMaxWidth().padding(top = 12.dp),
                horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                Chip(
                    label = if (hideTime) "显示时间" else "隐藏时间",
                    on = hideTime,
                    fontSize = 12.5.sp,
                    padH = 14.dp,
                    padV = 7.dp
                ) { toggleTime() }
                Chip(
                    label = rerollLabel,
                    on = false,
                    fontSize = 12.5.sp,
                    padH = 14.dp,
                    padV = 7.dp
                ) { reroll() }
            }

            Row(
                modifier = Modifier.fillMaxWidth().padding(top = 16.dp),
                horizontalArrangement = Arrangement.spacedBy(10.dp),
                verticalAlignment = Alignment.CenterVertically
            ) {
                AmberBtn(label = "保存登机牌", modifier = Modifier.weight(1f)) {
                    ui.vibrate(20)
                    requestSave()
                }
                GhostBtn(label = "完成", modifier = Modifier.weight(1f)) { onClose() }
            }
        }
    }
}
