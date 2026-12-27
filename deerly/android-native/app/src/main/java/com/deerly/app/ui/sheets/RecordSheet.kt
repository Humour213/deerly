@file:OptIn(androidx.compose.foundation.layout.ExperimentalLayoutApi::class)

package com.deerly.app.ui.sheets

import android.app.DatePickerDialog
import android.app.TimePickerDialog
import android.os.Handler
import android.os.Looper
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.PathEffect
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.deerly.app.data.DEST
import com.deerly.app.data.DURS
import com.deerly.app.data.Entry
import com.deerly.app.data.GATES
import com.deerly.app.data.MOODS
import com.deerly.app.data.SEATS
import com.deerly.app.data.TAGS
import com.deerly.app.data.WD
import com.deerly.app.data.db
import com.deerly.app.data.destFor
import com.deerly.app.data.findEntryIndex
import com.deerly.app.data.flightDays
import com.deerly.app.data.flightNum
import com.deerly.app.data.normSite
import com.deerly.app.data.pad
import com.deerly.app.data.pick
import com.deerly.app.data.quickSites
import com.deerly.app.data.save
import com.deerly.app.data.siteLabel
import com.deerly.app.platform.Clip
import com.deerly.app.platform.Imgs
import com.deerly.app.platform.LocalUi
import com.deerly.app.ui.AppState
import com.deerly.app.ui.components.AmberBtn
import com.deerly.app.ui.components.Chip
import com.deerly.app.ui.components.DeerInput
import com.deerly.app.ui.components.FieldLabel
import com.deerly.app.ui.components.MiniIcon
import com.deerly.app.ui.components.SheetHead
import com.deerly.app.ui.components.SheetPanel
import com.deerly.app.ui.theme.DeerColors
import com.deerly.app.ui.theme.accentColor
import com.deerly.app.ui.theme.accentInkColor
import com.deerly.app.ui.uiRev
import java.time.Instant
import java.time.ZoneId
import java.util.Calendar
import kotlin.math.abs
import kotlin.math.roundToInt

private fun fmtTimeText(ts: Long): String {
    val d = Instant.ofEpochMilli(ts).atZone(ZoneId.systemDefault())
    return "${d.monthValue}.${pad(d.dayOfMonth)} ${WD[d.dayOfWeek.value % 7]} · ${pad(d.hour)}:${pad(d.minute)}"
}

private fun durLabel(d: Int): String = if (d >= 60) "1 小时+" else "$d 分钟"

/** 记录面板（对应鸿蒙 RecordSheet.ets）。 */
@Composable
fun RecordSheet(
    maxH: Dp,
    initSite: String,
    initDur: Int,
    initUrl: String = "",
    fixedDur: Boolean = false,
    editEntryId: String = "",
    onClose: () -> Unit,
    onSaved: (idx: Int, lit: Boolean, dust: Int) -> Unit,
    onAddSite: () -> Unit
) {
    val ui = LocalUi.current
    val ctx = androidx.compose.ui.platform.LocalContext.current
    @Suppress("UNUSED_VARIABLE")
    val rev = uiRev
    val isEdit = editEntryId.isNotEmpty()
    val origin = remember(editEntryId) {
        if (isEdit) {
            val i = findEntryIndex(editEntryId)
            if (i >= 0) db().entries[i] else null
        } else null
    }
    // 网页快捷起飞 / 退出网页后记一笔：路线锁定为当时的具体页面网址，时长按停留时长固定不可改。
    val lockRoute = origin == null && initUrl.isNotEmpty()
    val lockDur = origin == null && fixedDur
    val noText = remember(editEntryId, origin?.id) {
        val idx = if (origin != null) findEntryIndex(origin.id) + 1 else db().entries.size + 1
        "NO." + flightNum(idx)
    }
    val now0 = remember { System.currentTimeMillis() }

    var dur by remember(editEntryId, origin?.id) {
        mutableStateOf(
            when {
                origin != null -> origin.dur
                lockDur -> maxOf(1, (initDur / 60000.0).roundToInt())
                initDur > 0 -> {
                    val mins = maxOf(1, (initDur / 60000.0).roundToInt())
                    DURS.minByOrNull { abs(it - mins) } ?: 30
                }
                else -> 30
            }
        )
    }
    var mood by remember(editEntryId, origin?.id) { mutableStateOf(origin?.mood ?: 4) }
    var tags by remember(editEntryId, origin?.id) { mutableStateOf(origin?.tags?.toList() ?: emptyList()) }
    var note by remember(editEntryId, origin?.id) { mutableStateOf(origin?.note ?: "") }
    var site by remember(editEntryId, origin?.id) {
        mutableStateOf(
            origin?.site ?: initSite.ifEmpty { if (initUrl.isNotEmpty()) normSite(initUrl) else "" }
        )
    }
    // 具体页面网址（网页快捷起飞时记录，如某个视频页）；手动修改路线时清空，避免旧网址挂在别的站点上。
    var url by remember(editEntryId, origin?.id) { mutableStateOf(origin?.url ?: initUrl) }
    var timeTs by remember(editEntryId, origin?.id) { mutableStateOf(origin?.ts ?: now0) }
    var timeText by remember(editEntryId, origin?.id) { mutableStateOf(fmtTimeText(origin?.ts ?: now0)) }
    val origImg = remember(editEntryId, origin?.id) { origin?.img ?: "" }
    var imgPath by remember(editEntryId, origin?.id) { mutableStateOf(origImg) }
    val pendingDrops = remember(editEntryId, origin?.id) { mutableStateListOf<String>() }

    val savedRef = remember { mutableStateOf(false) }
    val curImg = rememberUpdatedState(imgPath)
    DisposableEffect(Unit) {
        onDispose {
            // 未保存时只清理本次新导入的图片；原记录图片和被移除的旧图片都不能删。
            val cur = curImg.value
            if (!savedRef.value && cur.isNotEmpty() && cur != origImg) Imgs.drop(cur)
        }
    }

    val pickPhoto = rememberLauncherForActivityResult(ActivityResultContracts.PickVisualMedia()) { uri ->
        AppState.clearSkipRelock()
        if (uri == null) return@rememberLauncherForActivityResult
        val old = imgPath
        val p = Imgs.importUri(ctx, uri)
        if (p == null) {
            ui.toast("选择图片失败")
        } else {
            imgPath = p
            if (old.isNotEmpty() && old != p) {
                if (old == origImg) pendingDrops.add(old) else Imgs.drop(old)
            }
            ui.vibrate(10)
        }
    }

    fun openTimePick() {
        val cur = Calendar.getInstance().apply { timeInMillis = timeTs }
        val dlg = DatePickerDialog(
            ctx,
            { _, y, mo, da ->
                val baseH = cur.get(Calendar.HOUR_OF_DAY)
                val baseM = cur.get(Calendar.MINUTE)
                Handler(Looper.getMainLooper()).postDelayed({
                    TimePickerDialog(
                        ctx,
                        { _, h, mi ->
                            val cal = Calendar.getInstance().apply {
                                set(Calendar.YEAR, y)
                                set(Calendar.MONTH, mo)
                                set(Calendar.DAY_OF_MONTH, da)
                                set(Calendar.HOUR_OF_DAY, h)
                                set(Calendar.MINUTE, mi)
                                set(Calendar.SECOND, 0)
                                set(Calendar.MILLISECOND, 0)
                            }
                            val ts = cal.timeInMillis
                            if (ts > System.currentTimeMillis() + 60000) {
                                ui.toast("不能选未来的时间")
                            } else {
                                timeTs = ts
                                timeText = fmtTimeText(ts)
                                ui.vibrate(10)
                            }
                        },
                        baseH,
                        baseM,
                        true
                    ).show()
                }, 80)
            },
            cur.get(Calendar.YEAR),
            cur.get(Calendar.MONTH),
            cur.get(Calendar.DAY_OF_MONTH)
        )
        dlg.datePicker.maxDate = System.currentTimeMillis()
        val minCal = Calendar.getInstance().apply {
            set(2020, Calendar.JANUARY, 1, 0, 0, 0)
            set(Calendar.MILLISECOND, 0)
        }
        dlg.datePicker.minDate = minCal.timeInMillis
        dlg.show()
    }

    fun pasteSite() {
        val value = Clip.get(ctx).trim()
        if (value.isEmpty()) {
            ui.toast("剪贴板是空的")
        } else {
            site = value.take(60)
            ui.vibrate(10)
        }
    }

    fun toggleTag(t: String) {
        tags = if (tags.contains(t)) tags - t else tags + t
        ui.vibrate(8)
    }

    fun onSave() {
        val now = System.currentTimeMillis()
        val n = note.trim().take(120)
        val cleanSite = normSite(site.ifEmpty { url })
        val cleanUrl = url.trim().take(240)
        val idx: Int
        val lit: Boolean
        val dust: Int
        if (origin != null) {
            // 编辑已有记录：更新原对象，不新增记录、不重复发放星尘。
            val i = findEntryIndex(origin.id)
            if (i < 0) {
                ui.toast("记录不存在")
                onClose()
                return
            }
            val e = db().entries[i]
            e.ts = if (timeTs > 0) timeTs else now
            e.dur = dur
            e.mood = mood
            e.tags = tags.toMutableList()
            e.note = n
            e.site = cleanSite
            e.url = cleanUrl
            if (e.dest.isEmpty()) e.dest = destFor(cleanSite, pick(DEST))
            e.img = imgPath
            if (!save()) {
                e.ts = origin.ts
                e.dur = origin.dur
                e.mood = origin.mood
                e.tags = origin.tags.toMutableList()
                e.note = origin.note
                e.site = origin.site
                e.url = origin.url
                e.dest = origin.dest
                e.img = origin.img
                ui.toast("保存失败，请重试")
                return
            }
            savedRef.value = true
            pendingDrops.forEach { Imgs.drop(it) }
            idx = i
            lit = false
            dust = 0
        } else {
            val before = flightDays()
            val entry = Entry(
                id = "e" + now + (Math.random() * 1000).toInt(),
                ts = if (timeTs > 0) timeTs else now,
                dur = dur,
                mood = mood,
                tags = tags.toMutableList(),
                note = n,
                site = cleanSite,
                url = cleanUrl,
                dest = destFor(cleanSite.ifEmpty { site }, pick(DEST)),
                gate = pick(GATES),
                seat = pick(SEATS),
                hideTime = false,
                img = imgPath
            )
            db().entries.add(entry)
            val litNew = flightDays() > before
            val dustNew = 10 + if (n.isNotEmpty()) 5 else 0
            db().stardust += dustNew
            if (!save()) {
                db().entries.removeAt(db().entries.size - 1)
                db().stardust -= dustNew
                ui.toast("保存失败，请重试")
                return
            }
            savedRef.value = true
            idx = db().entries.size - 1
            lit = litNew
            dust = dustNew
        }
        onSaved(idx, lit, dust)
    }

    val focusNone = remember { MutableInteractionSource() }

    SheetPanel(maxH = maxH, fraction = 0.94f) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(start = 18.dp, end = 18.dp, top = 12.dp, bottom = 8.dp)
        ) {
            SheetHead(kicker = "FLIGHT LOG · $noText", onClose = onClose)
            Text(
                text = if (isEdit) "修改这次记录" else "记录这次起飞",
                color = DeerColors.White,
                fontSize = 22.sp,
                fontWeight = FontWeight.ExtraBold,
                modifier = Modifier.padding(top = 2.dp)
            )
            // 时间行
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(top = 1.dp, bottom = 3.dp)
                    .clip(RoundedCornerShape(10.dp))
                    .clickable(interactionSource = focusNone, indication = null) {
                        ui.vibrate(8)
                        openTimePick()
                    }
                    .padding(vertical = 5.dp),
                verticalAlignment = Alignment.CenterVertically
            ) {
                MiniIcon("clock", DeerColors.Txt2, 13.dp)
                Text(
                    text = timeText,
                    color = DeerColors.Txt2,
                    fontSize = 12.sp,
                    modifier = Modifier.padding(start = 5.dp)
                )
                Box(
                    modifier = Modifier
                        .padding(start = 6.dp)
                        .clip(RoundedCornerShape(999.dp))
                        .background(accentColor(0.14f))
                        .padding(horizontal = 7.dp, vertical = 2.dp)
                ) {
                    Text(text = "修改", color = accentInkColor(), fontSize = 10.5.sp, fontWeight = FontWeight.Bold)
                }
            }

            // 飞了多久
            Column(Modifier.fillMaxWidth().padding(bottom = 9.dp)) {
                if (lockDur) {
                    // 网页快捷起飞 / 退出网页后记一笔：时长由停留时长决定，不可自行选择。
                    FieldLabel("飞了多久", "按网页停留时长固定")
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clip(RoundedCornerShape(14.dp))
                            .background(accentColor(0.10f))
                            .border(1.dp, accentColor(0.32f), RoundedCornerShape(14.dp))
                            .padding(horizontal = 14.dp, vertical = 11.dp),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        MiniIcon("clock", accentInkColor(), 15.dp)
                        Text(
                            text = "停留 ${durLabel(dur)}",
                            color = accentInkColor(),
                            fontSize = 13.5.sp,
                            fontWeight = FontWeight.Bold,
                            modifier = Modifier.padding(start = 7.dp).weight(1f)
                        )
                        Text(text = "已固定", color = accentInkColor().copy(alpha = 0.72f), fontSize = 11.sp)
                    }
                } else {
                    FieldLabel("飞了多久")
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.spacedBy(7.dp)
                    ) {
                        for (d in DURS) {
                            Chip(
                                label = durLabel(d),
                                on = dur == d,
                                fontSize = 12.sp,
                                padH = 2.dp,
                                padV = 9.dp,
                                full = true,
                                modifier = Modifier.weight(1f)
                            ) {
                                dur = if (dur == d) 0 else d
                                ui.vibrate(10)
                            }
                        }
                    }
                }
            }

            // 之后的感觉
            Column(
                modifier = Modifier.fillMaxWidth().padding(bottom = 9.dp),
                horizontalAlignment = Alignment.CenterHorizontally
            ) {
                FieldLabel("之后的感觉")
                Row(
                    modifier = Modifier.fillMaxWidth().padding(horizontal = 8.dp),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    for (m in 1..5) {
                        val sel = mood == m
                        val dotShape = CircleShape
                        Box(
                            modifier = Modifier
                                .size(35.dp)
                                .clip(CircleShape)
                                .background(if (sel) accentColor(0.16f) else Color.Transparent)
                                .clickable(
                                    interactionSource = remember { MutableInteractionSource() },
                                    indication = null
                                ) {
                                    mood = m
                                    ui.vibrate(10)
                                },
                            contentAlignment = Alignment.Center
                        ) {
                            Box(
                                modifier = Modifier
                                    .size(27.dp)
                                    .then(
                                        if (sel) Modifier.shadow(
                                            9.dp, dotShape, clip = false,
                                            ambientColor = accentColor(0.6f),
                                            spotColor = accentColor(0.6f)
                                        ) else Modifier
                                    )
                                    .clip(dotShape)
                                    .background(
                                        Brush.linearGradient(
                                            if (sel) listOf(Color(0xFFFF9CAD), accentColor())
                                            else listOf(DeerColors.overlay(0.13f), DeerColors.overlay(0.13f)),
                                            start = Offset.Zero,
                                            end = Offset.Infinite
                                        )
                                    )
                                    .border(
                                        1.dp,
                                        if (sel) Color.Transparent else DeerColors.overlay(0.07f),
                                        dotShape
                                    )
                            )
                        }
                    }
                }
                Text(
                    text = MOODS[mood],
                    color = accentInkColor(),
                    fontSize = 12.5.sp,
                    fontWeight = FontWeight.Bold,
                    letterSpacing = 1.8.sp,
                    modifier = Modifier.padding(top = 5.dp)
                )
            }

            // 起飞的路线
            Column(Modifier.fillMaxWidth().padding(bottom = 9.dp)) {
                if (lockRoute) {
                    // 网页快捷起飞：记录当下看到的具体页面网址，而不是手动编辑的路线。
                    FieldLabel("起飞的路线", "当前页面网址")
                    Column(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clip(RoundedCornerShape(14.dp))
                            .background(DeerColors.InputBg)
                            .padding(horizontal = 14.dp, vertical = 11.dp)
                    ) {
                        Text(
                            text = url,
                            color = DeerColors.White,
                            fontSize = 12.5.sp,
                            lineHeight = 18.sp,
                            maxLines = 2,
                            overflow = TextOverflow.Ellipsis
                        )
                        Text(
                            text = "当前页面 · ${siteLabel(site)}",
                            color = accentInkColor(),
                            fontSize = 11.sp,
                            fontWeight = FontWeight.Medium,
                            modifier = Modifier.padding(top = 4.dp)
                        )
                    }
                } else {
                    FieldLabel("起飞的路线")
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .height(42.dp)
                            .clip(RoundedCornerShape(14.dp))
                            .background(DeerColors.InputBg),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        DeerInput(
                            value = site,
                            onChange = {
                                site = it
                                // 手动改了路线，旧的页面网址不再适用。
                                url = ""
                            },
                            modifier = Modifier.weight(1f),
                            maxLen = 60,
                            boxH = 42.dp,
                            fs = 14.5.sp,
                            padH = 14.dp,
                            bg = Color.Transparent,
                            focusBorder = false
                        )
                        Box(
                            modifier = Modifier
                                .padding(end = 4.dp)
                                .height(40.dp)
                                .clip(RoundedCornerShape(999.dp))
                                .background(DeerColors.Card2)
                                .clickable(
                                    interactionSource = remember { MutableInteractionSource() },
                                    indication = null
                                ) { pasteSite() }
                                .padding(horizontal = 12.dp),
                            contentAlignment = Alignment.Center
                        ) {
                            Text(text = "粘贴", color = DeerColors.White, fontSize = 14.sp)
                        }
                    }
                    if (url.isNotEmpty() && isEdit) {
                        Text(
                            text = "当前网址：$url",
                            color = DeerColors.Txt2,
                            fontSize = 11.sp,
                            maxLines = 1,
                            overflow = TextOverflow.Ellipsis,
                            modifier = Modifier.padding(top = 5.dp)
                        )
                    }
                    FlowRow(
                        modifier = Modifier.fillMaxWidth().padding(top = 5.dp),
                        horizontalArrangement = Arrangement.spacedBy(7.dp),
                        verticalArrangement = Arrangement.spacedBy(5.dp)
                    ) {
                        val quick = remember(rev) { quickSites().take(3) }
                        for (s in quick) {
                            val on = normSite(site) == s
                            Chip(
                                label = siteLabel(s),
                                on = on,
                                fontSize = 12.sp,
                                padH = 12.dp,
                                padV = 6.dp
                            ) {
                                site = if (on) "" else s
                                url = ""
                                ui.vibrate(8)
                            }
                        }
                        Box(
                            modifier = Modifier
                                .clip(RoundedCornerShape(999.dp))
                                .background(accentColor(0.12f))
                                .drawBehind {
                                    drawRoundRect(
                                        color = accentColor(0.38f),
                                        style = Stroke(
                                            width = 1.dp.toPx(),
                                            pathEffect = PathEffect.dashPathEffect(
                                                floatArrayOf(4.dp.toPx(), 3.dp.toPx())
                                            )
                                        ),
                                        cornerRadius = CornerRadius(999.dp.toPx(), 999.dp.toPx())
                                    )
                                }
                                .clickable(
                                    interactionSource = remember { MutableInteractionSource() },
                                    indication = null
                                ) {
                                    ui.vibrate(8)
                                    onAddSite()
                                }
                                .padding(horizontal = 12.dp, vertical = 6.dp)
                        ) {
                            Text(
                                text = "＋ 添加路线",
                                color = accentInkColor(),
                                fontSize = 12.sp,
                                fontWeight = FontWeight.Medium
                            )
                        }
                    }
                }
            }

            // 图片
            Column(Modifier.fillMaxWidth().padding(bottom = 16.dp)) {
                FieldLabel("图片")
                if (imgPath.isNotEmpty()) {
                    Box(Modifier.size(64.dp)) {
                        val bmp = remember(imgPath) { Imgs.decode(imgPath, 512) }
                        if (bmp != null) {
                            Image(
                                bitmap = bmp,
                                contentDescription = null,
                                modifier = Modifier
                                    .fillMaxSize()
                                    .clip(RoundedCornerShape(16.dp))
                                    .background(DeerColors.InputBg),
                                contentScale = ContentScale.Crop
                            )
                        } else {
                            Box(
                                Modifier
                                    .fillMaxSize()
                                    .clip(RoundedCornerShape(16.dp))
                                    .background(DeerColors.InputBg)
                            )
                        }
                        Box(
                            modifier = Modifier
                                .align(Alignment.TopEnd)
                                .padding(6.dp)
                                .size(24.dp)
                                .clip(CircleShape)
                                .background(Color.Black.copy(alpha = 0.62f))
                                .clickable(
                                    interactionSource = remember { MutableInteractionSource() },
                                    indication = null
                                ) {
                                    val old = imgPath
                                    imgPath = ""
                                    if (old == origImg) {
                                        if (old.isNotEmpty()) pendingDrops.add(old)
                                    } else if (old.isNotEmpty()) {
                                        Imgs.drop(old)
                                    }
                                    ui.vibrate(8)
                                },
                            contentAlignment = Alignment.Center
                        ) {
                            MiniIcon("xmark", Color.White, 11.dp)
                        }
                    }
                } else {
                    Box(
                        modifier = Modifier
                            .size(64.dp)
                            .clip(RoundedCornerShape(16.dp))
                            .background(DeerColors.InputBg)
                            .drawBehind {
                                drawRoundRect(
                                    color = DeerColors.Txt3,
                                    style = Stroke(
                                        width = 1.dp.toPx(),
                                        pathEffect = PathEffect.dashPathEffect(
                                            floatArrayOf(4.dp.toPx(), 3.dp.toPx())
                                        )
                                    ),
                                    cornerRadius = CornerRadius(16.dp.toPx(), 16.dp.toPx())
                                )
                            }
                            .clickable(
                                interactionSource = remember { MutableInteractionSource() },
                                indication = null
                            ) {
                                AppState.suppressRelock()
                                pickPhoto.launch(
                                    PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly)
                                )
                            },
                        contentAlignment = Alignment.Center
                    ) {
                        MiniIcon("picture", DeerColors.White, 28.dp)
                    }
                }
            }

            // 写一句
            Column(Modifier.fillMaxWidth().padding(bottom = 9.dp)) {
                FieldLabel("写一句")
                DeerInput(
                    value = note,
                    onChange = { note = it },
                    modifier = Modifier.fillMaxWidth(),
                    placeholder = "",
                    maxLen = 120,
                    singleLine = false,
                    boxH = 54.dp,
                    fs = 14.5.sp,
                    padH = 14.dp,
                    padV = 9.dp,
                    lineHeight = 20.sp
                )
            }

            // 标签
            Column(
                modifier = Modifier.fillMaxWidth().padding(bottom = 4.dp),
                verticalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                for (row in TAGS.chunked(3)) {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.spacedBy(8.dp)
                    ) {
                        for (t in row) {
                            Chip(
                                label = "#$t",
                                on = tags.contains(t),
                                fontSize = 13.sp,
                                padH = 4.dp,
                                padV = 9.dp,
                                full = true,
                                modifier = Modifier.weight(1f)
                            ) { toggleTag(t) }
                        }
                        repeat(3 - row.size) { Spacer(Modifier.weight(1f)) }
                    }
                }
            }
        }
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(start = 18.dp, end = 18.dp, top = 6.dp, bottom = 12.dp)
        ) {
            AmberBtn(
                label = if (isEdit) "保存修改" else "保存这次记录",
                modifier = Modifier.weight(1f),
                onTap = { onSave() }
            )
        }
    }
}
