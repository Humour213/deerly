@file:OptIn(androidx.compose.foundation.layout.ExperimentalLayoutApi::class)

package com.deerly.app.ui.sheets

import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.animate
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.gestures.awaitEachGesture
import androidx.compose.foundation.gestures.awaitFirstDown
import androidx.compose.foundation.gestures.detectVerticalDragGestures
import androidx.compose.foundation.gestures.drag
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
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
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.clipToBounds
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.onSizeChanged
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.IntOffset
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.deerly.app.data.DEST
import com.deerly.app.data.Entry
import com.deerly.app.data.GATES
import com.deerly.app.data.MOODS
import com.deerly.app.data.SEATS
import com.deerly.app.data.db
import com.deerly.app.data.destFor
import com.deerly.app.data.findEntryIndex
import com.deerly.app.data.flightDays
import com.deerly.app.data.flightNum
import com.deerly.app.data.normSite
import com.deerly.app.data.pick
import com.deerly.app.data.save
import com.deerly.app.platform.LocalUi
import com.deerly.app.ui.components.AmberBtn
import com.deerly.app.ui.components.DeerInput
import com.deerly.app.ui.components.SheetHead
import com.deerly.app.ui.components.SheetPanel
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
private fun MoodSlider(
    mood: Int,
    onChange: (Int) -> Unit,
    modifier: Modifier = Modifier
) {
    val density = LocalDensity.current
    val insetPx = with(density) { 19.dp.toPx() }
    val trackY = with(density) { 18.dp.toPx() }
    val knobY = with(density) { 11.dp.toPx() }
    val pillWPx = with(density) { 54.dp.toPx() }
    val tickInset = with(density) { 3.dp.toPx() }
    var boxW by remember { mutableIntStateOf(0) }
    var posF by remember { mutableFloatStateOf((mood.coerceIn(1, 5) - 1) / 4f) }
    var pressed by remember { mutableStateOf(false) }
    val scope = rememberCoroutineScope()
    val curMood by rememberUpdatedState(mood)
    val knobScale by animateFloatAsState(
        targetValue = if (pressed) 1.18f else 1f,
        animationSpec = spring(dampingRatio = 0.34f, stiffness = 520f),
        label = "moodKnob"
    )
    val trackPx = (boxW - insetPx * 2).coerceAtLeast(0f)
    val pillLeft = (insetPx + posF * trackPx - pillWPx / 2f)
        .coerceIn(0f, (boxW - pillWPx).coerceAtLeast(0f))

    Column(modifier.fillMaxWidth()) {
        Box(Modifier.fillMaxWidth().height(22.dp)) {
            Box(
                modifier = Modifier
                    .offset { IntOffset(pillLeft.roundToInt(), 0) }
                    .width(54.dp)
                    .height(22.dp)
                    .clip(RoundedCornerShape(999.dp))
                    .background(accentColor(0.16f))
                    .border(1.dp, accentColor(0.30f), RoundedCornerShape(999.dp)),
                contentAlignment = Alignment.Center
            ) {
                Text(
                    text = MOODS[mood],
                    color = accentInkColor(),
                    fontSize = 11.sp,
                    fontWeight = FontWeight.Bold,
                    letterSpacing = 0.8.sp
                )
            }
        }
        Spacer(Modifier.height(16.dp))
        Box(
            modifier = Modifier
                .fillMaxWidth()
                .height(44.dp)
                .onSizeChanged { boxW = it.width }
                .pointerInput(trackPx) {
                    awaitEachGesture {
                        val down = awaitFirstDown(requireUnconsumed = false)
                        pressed = true
                        var lastM = curMood
                        fun feed(x: Float) {
                            if (trackPx <= 0f) return
                            val target = ((x - insetPx) / trackPx).coerceIn(0f, 1f)
                            posF += (target - posF) * 0.38f
                            val m = (target * 4f).roundToInt() + 1
                            if (m != lastM) {
                                lastM = m
                                onChange(m)
                            }
                        }
                        feed(down.position.x)
                        drag(down.id) { change ->
                            change.consume()
                            feed(change.position.x)
                        }
                        pressed = false
                        val targetF = (lastM.coerceIn(1, 5) - 1) / 4f
                        scope.launch {
                            animate(
                                posF,
                                targetF,
                                animationSpec = spring(dampingRatio = 0.44f, stiffness = 420f)
                            ) { v, _ -> posF = v }
                        }
                    }
                }
        ) {
            Box(
                Modifier
                    .offset { IntOffset(insetPx.roundToInt(), trackY.roundToInt()) }
                    .width(with(density) { trackPx.toDp() })
                    .height(8.dp)
                    .clip(RoundedCornerShape(999.dp))
                    .background(DeerColors.overlay(0.10f))
            )
            Box(
                Modifier
                    .offset { IntOffset(insetPx.roundToInt(), trackY.roundToInt()) }
                    .width(with(density) { (trackPx * posF).toDp() })
                    .height(8.dp)
                    .clip(RoundedCornerShape(999.dp))
                    .background(Brush.horizontalGradient(listOf(accentColor(0.28f), accentColor())))
            )
            for (i in 0..4) {
                val cx = when (i) {
                    0 -> tickInset
                    4 -> trackPx - tickInset
                    else -> trackPx * i / 4f
                }
                Box(
                    Modifier
                        .offset {
                            IntOffset(
                                (insetPx + cx).roundToInt() - 2.dp.roundToPx(),
                                trackY.roundToInt() + 2.dp.roundToPx()
                            )
                        }
                        .size(4.dp)
                        .background(Color.Black.copy(alpha = 0.28f), CircleShape)
                )
            }
            Box(
                Modifier
                    .offset { IntOffset((posF * trackPx).roundToInt(), knobY.roundToInt()) }
                    .width(38.dp)
                    .height(22.dp)
                    .graphicsLayer {
                        scaleX = knobScale
                        scaleY = knobScale
                    }
                    .shadow(
                        14.dp, RoundedCornerShape(999.dp), clip = false,
                        ambientColor = accentColor(0.45f),
                        spotColor = accentColor(0.45f)
                    )
                    .clip(RoundedCornerShape(999.dp))
                    .background(Color.White)
            )
        }
        Row(Modifier.fillMaxWidth().padding(top = 8.dp, start = 2.dp, end = 2.dp)) {
            Text(text = "空虚", color = DeerColors.Txt2, fontSize = 12.sp, letterSpacing = 0.7.sp)
            Spacer(Modifier.weight(1f))
            Text(text = "尽兴", color = accentInkColor(), fontSize = 12.sp, letterSpacing = 0.7.sp)
        }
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
    onSaved: (idx: Int, lit: Boolean, dust: Int) -> Unit
) {
    val ui = LocalUi.current
    @Suppress("UNUSED_VARIABLE")
    val rev = uiRev
    val isEdit = editEntryId.isNotEmpty()
    val origin = remember(editEntryId) {
        if (isEdit) {
            val i = findEntryIndex(editEntryId)
            if (i >= 0) db().entries[i] else null
        } else null
    }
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
    val site = remember(editEntryId, origin?.id) {
        origin?.site ?: initSite.ifEmpty { if (initUrl.isNotEmpty()) normSite(initUrl) else "" }
    }
    val url = remember(editEntryId, origin?.id) { origin?.url ?: initUrl }
    val fixedSec = remember(editEntryId, origin?.id) {
        if (lockDur) maxOf(1, (initDur / 1000.0).roundToInt()) else 0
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
            e.dur = durNow
            e.mood = mood
            e.note = n
            e.site = cleanSite
            e.url = cleanUrl
            if (e.dest.isEmpty()) e.dest = destFor(cleanSite, pick(DEST))
            if (!save()) {
                e.dur = prevDur
                e.mood = prevMood
                e.note = prevNote
                e.site = prevSite
                e.url = prevUrl
                e.dest = prevDest
                ui.toast("保存失败，请重试")
                return
            }
            ui.haptic("success")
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
                tags = mutableListOf(),
                note = n,
                site = cleanSite,
                url = cleanUrl,
                dest = destFor(cleanSite, pick(DEST)),
                gate = pick(GATES),
                seat = pick(SEATS),
                hideTime = false,
                img = ""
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
            MoodSlider(
                mood = mood,
                onChange = { m ->
                    mood = m
                    ui.haptic("select")
                },
                modifier = Modifier.padding(top = 18.dp)
            )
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
