@file:OptIn(androidx.compose.foundation.layout.ExperimentalLayoutApi::class)

package com.deerly.app.ui.sheets

import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.animate
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.gestures.awaitEachGesture
import androidx.compose.foundation.gestures.awaitFirstDown
import androidx.compose.foundation.gestures.detectVerticalDragGestures
import androidx.compose.foundation.gestures.drag
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.clipToBounds
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.PathEffect
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.layout.onSizeChanged
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.IntOffset
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.deerly.app.data.DEST
import com.deerly.app.data.Entry
import com.deerly.app.data.GATES
import com.deerly.app.data.MOOD_LABELS
import com.deerly.app.data.SEATS
import com.deerly.app.data.TAGS
import com.deerly.app.data.db
import com.deerly.app.data.destFor
import com.deerly.app.data.findEntryIndex
import com.deerly.app.data.flightDays
import com.deerly.app.data.flightNum
import com.deerly.app.data.normSite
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
import com.deerly.app.ui.components.PickSlider
import com.deerly.app.ui.components.SheetHead
import com.deerly.app.ui.components.SheetPanel
import com.deerly.app.ui.components.pressScale
import com.deerly.app.ui.theme.DeerColors
import com.deerly.app.ui.theme.accentColor
import com.deerly.app.ui.theme.accentInkColor
import com.deerly.app.ui.uiRev
import kotlinx.coroutines.launch
import kotlin.math.abs
import kotlin.math.roundToInt

private fun modIdx(v: Int, n: Int): Int {
    val r = v % n
    return if (r < 0) r + n else r
}

@Composable
private fun WheelColumn(
    count: Int,
    selected: Int,
    onSelected: (Int) -> Unit,
    modifier: Modifier = Modifier
) {
    val ui = LocalUi.current
    val density = LocalDensity.current
    val spacingPx = with(density) { 40.dp.toPx() }
    var pos by remember { mutableFloatStateOf(selected.toFloat()) }
    val scope = rememberCoroutineScope()

    Box(
        modifier = modifier
            .clipToBounds()
            .pointerInput(count, spacingPx) {
                var lastTickAt = 0L
                fun settle() {
                    val target = pos.roundToInt()
                    scope.launch {
                        animate(
                            pos,
                            target.toFloat(),
                            animationSpec = tween(240, easing = CubicBezierEasing(0.22f, 1f, 0.36f, 1f))
                        ) { v, _ -> pos = v }
                    }
                    onSelected(modIdx(target, count))
                }
                detectVerticalDragGestures(
                    onVerticalDrag = { change, dragAmount ->
                        change.consume()
                        val before = pos.roundToInt()
                        pos -= dragAmount / spacingPx
                        if (pos.roundToInt() != before) {
                            val now = System.currentTimeMillis()
                            if (now - lastTickAt > 45L) {
                                lastTickAt = now
                                ui.haptic("select")
                            }
                        }
                    },
                    onDragEnd = { settle() },
                    onDragCancel = { settle() }
                )
            },
        contentAlignment = Alignment.Center
    ) {
        val center = pos.roundToInt()
        val frac = pos - center
        for (k in -2..2) {
            val dist = abs(k - frac)
            val w = (1f - dist).coerceAtLeast(0f)
            val size = 20f + 28f * w
            val shiftPx = with(density) { (size * 0.06f).sp.toPx() }
            Text(
                text = modIdx(center + k, count).toString(),
                color = DeerColors.Txt.copy(alpha = 0.40f + 0.60f * w),
                fontSize = size.sp,
                fontWeight = FontWeight.Medium,
                modifier = Modifier.graphicsLayer {
                    translationY = (k - frac) * spacingPx + shiftPx
                }
            )
        }
    }
}

@Composable
private fun TimeWheelCard(
    hour: Int,
    minute: Int,
    onHour: (Int) -> Unit,
    onMinute: (Int) -> Unit,
    modifier: Modifier = Modifier
) {
    val shape = RoundedCornerShape(24.dp)
    Box(
        modifier = modifier
            .fillMaxWidth()
            .height(152.dp)
            .clip(shape)
            .background(DeerColors.Raised)
            .border(1.dp, DeerColors.overlay(0.055f), shape)
    ) {
        Column(
            modifier = Modifier.fillMaxSize().padding(horizontal = 26.dp),
            verticalArrangement = Arrangement.Center
        ) {
            Box(Modifier.fillMaxWidth().height(136.dp)) {
                Box(
                    Modifier
                        .align(Alignment.Center)
                        .fillMaxWidth()
                        .height(62.dp)
                        .clip(RoundedCornerShape(16.dp))
                        .background(DeerColors.overlay(0.07f))
                )
                Row(Modifier.fillMaxSize(), verticalAlignment = Alignment.CenterVertically) {
                    WheelColumn(24, hour, onHour, Modifier.weight(1f).fillMaxHeight())
                    Box(Modifier.width(46.dp).fillMaxHeight(), contentAlignment = Alignment.Center) {
                        Text(
                            text = ":",
                            color = DeerColors.Txt.copy(alpha = 0.42f),
                            fontSize = 40.sp,
                            fontWeight = FontWeight.Medium,
                            modifier = Modifier.graphicsLayer { translationY = (-2).dp.toPx() }
                        )
                    }
                    WheelColumn(60, minute, onMinute, Modifier.weight(1f).fillMaxHeight())
                }
            }
        }
    }
}

@Composable
private fun FixedTimeCard(mm: String, ss: String, modifier: Modifier = Modifier) {
    val shape = RoundedCornerShape(24.dp)
    Row(
        modifier = modifier
            .fillMaxWidth()
            .height(152.dp)
            .clip(shape)
            .background(DeerColors.Raised)
            .border(1.dp, DeerColors.overlay(0.055f), shape),
        horizontalArrangement = Arrangement.Center,
        verticalAlignment = Alignment.CenterVertically
    ) {
        Text(
            text = mm,
            color = DeerColors.Txt,
            fontSize = 70.sp,
            fontWeight = FontWeight.Medium,
            modifier = Modifier.graphicsLayer { translationY = 4.dp.toPx() }
        )
        Text(
            text = ":",
            color = DeerColors.Txt.copy(alpha = 0.42f),
            fontSize = 48.sp,
            fontWeight = FontWeight.Medium,
            modifier = Modifier
                .padding(horizontal = 16.dp)
                .graphicsLayer { translationY = (-1).dp.toPx() }
        )
        Text(
            text = ss,
            color = DeerColors.Txt,
            fontSize = 70.sp,
            fontWeight = FontWeight.Medium,
            modifier = Modifier.graphicsLayer { translationY = 4.dp.toPx() }
        )
    }
}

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
    val ctx = LocalContext.current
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
    val initMins = remember(editEntryId, origin?.id) {
        when {
            origin != null -> origin.dur
            fixedDur -> 0
            initDur > 0 -> maxOf(0, (initDur / 60000.0).roundToInt())
            else -> 30
        }.coerceIn(0, 23 * 60 + 59)
    }
    var hour by remember(editEntryId, origin?.id) { mutableIntStateOf(initMins / 60) }
    var minute by remember(editEntryId, origin?.id) { mutableIntStateOf(initMins % 60) }
    var mood by remember(editEntryId, origin?.id) {
        mutableIntStateOf((origin?.mood ?: 4).coerceIn(1, 5))
    }
    var note by remember(editEntryId, origin?.id) { mutableStateOf(origin?.note ?: "") }
    var tags by remember(editEntryId, origin?.id) {
        mutableStateOf(origin?.tags?.toList() ?: emptyList())
    }
    var site by remember(editEntryId, origin?.id) {
        mutableStateOf(
            origin?.site ?: initSite.ifEmpty { if (initUrl.isNotEmpty()) normSite(initUrl) else "" }
        )
    }
    // 具体页面网址（网页快捷起飞时记录，如某个视频页）；手动修改路线时清空，避免旧网址挂在别的站点上。
    var url by remember(editEntryId, origin?.id) { mutableStateOf(origin?.url ?: initUrl) }
    val origImg = remember(editEntryId, origin?.id) { origin?.img ?: "" }
    var imgPath by remember(editEntryId, origin?.id) { mutableStateOf(origImg) }
    val pendingDrops = remember(editEntryId, origin?.id) { mutableStateListOf<String>() }
    val savedRef = remember { mutableStateOf(false) }
    val curImg = rememberUpdatedState(imgPath)
    val origImgRef = rememberUpdatedState(origImg)
    DisposableEffect(Unit) {
        onDispose {
            // 未保存时只清理本次新导入的图片；原记录图片与被移除的旧图片都不能删。
            val cur = curImg.value
            if (!savedRef.value && cur.isNotEmpty() && cur != origImgRef.value) Imgs.drop(cur)
        }
    }
    val fixedSec = remember(editEntryId, origin?.id) {
        if (lockDur) maxOf(1, (initDur / 1000.0).roundToInt()) else 0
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
        }
    }

    fun pasteSite() {
        val value = Clip.get(ctx).trim()
        if (value.isEmpty()) {
            ui.toast("剪贴板是空的")
        } else {
            site = value.take(60)
            url = ""
        }
    }

    fun toggleTag(t: String) {
        tags = if (tags.contains(t)) tags - t else tags + t
    }

    fun onSave() {
        val now = System.currentTimeMillis()
        val n = note.trim().take(120)
        val cleanSite = normSite(site.ifEmpty { url })
        val cleanUrl = url.trim().take(240)
        val durNow = if (lockDur) maxOf(1, (initDur / 60000.0).roundToInt()) else hour * 60 + minute
        val idx: Int
        val lit: Boolean
        val dust: Int
        if (origin != null) {
            val i = findEntryIndex(origin.id)
            if (i < 0) {
                ui.toast("记录不存在")
                onClose()
                return
            }
            val e = db().entries[i]
            val prevDur = e.dur
            val prevMood = e.mood
            val prevNote = e.note
            val prevSite = e.site
            val prevUrl = e.url
            val prevDest = e.dest
            val prevTags = e.tags.toList()
            val prevImg = e.img
            e.dur = durNow
            e.mood = mood
            e.note = n
            e.tags = tags.toMutableList()
            e.site = cleanSite
            e.url = cleanUrl
            if (e.dest.isEmpty()) e.dest = destFor(cleanSite, pick(DEST))
            e.img = imgPath
            if (!save()) {
                e.dur = prevDur
                e.mood = prevMood
                e.note = prevNote
                e.tags = prevTags.toMutableList()
                e.site = prevSite
                e.url = prevUrl
                e.dest = prevDest
                e.img = prevImg
                ui.toast("保存失败，请重试")
                return
            }
            savedRef.value = true
            ui.haptic("success")
            pendingDrops.forEach { Imgs.drop(it) }
            idx = i
            lit = false
            dust = 0
        } else {
            val before = flightDays()
            val entry = Entry(
                id = "e" + now + (Math.random() * 1000).toInt(),
                ts = now,
                dur = durNow,
                mood = mood,
                tags = tags.toMutableList(),
                note = n,
                site = cleanSite,
                url = cleanUrl,
                dest = destFor(cleanSite, pick(DEST)),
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
            ui.haptic("success")
            idx = db().entries.size - 1
            lit = litNew
            dust = dustNew
        }
        onSaved(idx, lit, dust)
    }

    SheetPanel(maxH = maxH, fraction = 0.94f) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(start = 18.dp, end = 18.dp, top = 12.dp, bottom = 8.dp)
        ) {
            SheetHead(kicker = "FLIGHT LOG · $noText", onClose = onClose)
            Text(
                text = "记录起飞",
                color = DeerColors.White,
                fontSize = 23.sp,
                fontWeight = FontWeight.ExtraBold,
                modifier = Modifier.padding(top = 6.dp)
            )
            if (lockDur) {
                val mm = (fixedSec / 60).toString().padStart(2, '0')
                val ss = (fixedSec % 60).toString().padStart(2, '0')
                FixedTimeCard(mm, ss, Modifier.padding(top = 12.dp))
            } else {
                TimeWheelCard(
                    hour = hour,
                    minute = minute,
                    onHour = { hour = it },
                    onMinute = { minute = it },
                    modifier = Modifier.padding(top = 12.dp)
                )
            }
            DeerInput(
                value = note,
                onChange = { note = it },
                modifier = Modifier.fillMaxWidth().padding(top = 20.dp),
                placeholder = "写点什么…",
                maxLen = 120,
                singleLine = false,
                boxH = 86.dp,
                fs = 14.5.sp,
                padH = 13.dp,
                padV = 11.dp,
                radius = 16.dp,
                lineHeight = 20.sp
            )
            PickSlider(
                labels = MOOD_LABELS,
                value = mood - 1,
                hintLeft = "空虚",
                hintRight = "尽兴",
                modifier = Modifier.padding(top = 18.dp),
                onPick = { mood = it + 1 }
            )

            // 起飞的路线
            Column(Modifier.fillMaxWidth().padding(top = 18.dp)) {
                if (lockRoute) {
                    FieldLabel("起飞路线", "当前页面网址")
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
                    FieldLabel("起飞路线")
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
                            placeholder = "例如 example.com",
                            maxLen = 60,
                            boxH = 42.dp,
                            fs = 14.5.sp,
                            padH = 14.dp,
                            bg = Color.Transparent,
                            focusBorder = false
                        )
                        Chip(
                            label = "粘贴",
                            fontSize = 12.5.sp,
                            padH = 12.dp,
                            padV = 6.dp,
                            modifier = Modifier.padding(end = 5.dp)
                        ) { pasteSite() }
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
                        modifier = Modifier.fillMaxWidth().padding(top = 6.dp),
                        horizontalArrangement = Arrangement.spacedBy(7.dp),
                        verticalArrangement = Arrangement.spacedBy(6.dp)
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
                            }
                        }
                        DashedChip(label = "＋ 添加路线") { onAddSite() }
                    }
                }
            }

            // 标签
            Column(Modifier.fillMaxWidth().padding(top = 16.dp)) {
                FieldLabel("标签")
                Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    for (row in TAGS.chunked(3)) {
                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalArrangement = Arrangement.spacedBy(8.dp)
                        ) {
                            for (t in row) {
                                Chip(
                                    label = "#$t",
                                    on = tags.contains(t),
                                    fontSize = 12.5.sp,
                                    padH = 4.dp,
                                    padV = 8.dp,
                                    full = true,
                                    modifier = Modifier.weight(1f)
                                ) { toggleTag(t) }
                            }
                            repeat(3 - row.size) { Spacer(Modifier.weight(1f)) }
                        }
                    }
                }
            }

            // 图片
            Column(Modifier.fillMaxWidth().padding(top = 16.dp)) {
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

/** 虚线「添加路线」胶囊（对应鸿蒙记录页的 ＋ 添加路线），带按下放大反馈。 */
@Composable
private fun DashedChip(label: String, onTap: () -> Unit) {
    val interaction = remember { MutableInteractionSource() }
    val pressed by interaction.collectIsPressedAsState()
    val scale = pressScale(pressed, small = true)
    Box(
        modifier = Modifier
            .graphicsLayer {
                scaleX = scale
                scaleY = scale
            }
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
            .clickable(interactionSource = interaction, indication = null, onClick = onTap)
            .padding(horizontal = 12.dp, vertical = 6.dp)
    ) {
        Text(text = label, color = accentInkColor(), fontSize = 12.sp, fontWeight = FontWeight.Medium)
    }
}
