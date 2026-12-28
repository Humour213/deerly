package com.deerly.app.ui.screens

import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.gestures.detectHorizontalDragGestures
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.deerly.app.data.C_DANGER
import com.deerly.app.data.SiteStat
import com.deerly.app.data.db
import com.deerly.app.data.deleteSite
import com.deerly.app.data.fmtHM
import com.deerly.app.data.fmtWhen
import com.deerly.app.data.save
import com.deerly.app.data.siteAppId
import com.deerly.app.data.siteAppName
import com.deerly.app.data.siteStats
import com.deerly.app.platform.LocalUi
import com.deerly.app.ui.components.MiniIcon
import com.deerly.app.ui.components.RankBadge
import com.deerly.app.ui.components.SiteIcon
import com.deerly.app.ui.components.navBarBottom
import com.deerly.app.ui.components.pressClickable
import com.deerly.app.ui.components.pressScale
import com.deerly.app.ui.components.pressTint
import com.deerly.app.ui.components.pressTintBg
import com.deerly.app.ui.components.statusBarTop
import com.deerly.app.ui.theme.DeerColors
import com.deerly.app.ui.theme.accentColor
import com.deerly.app.ui.theme.accentInkColor
import com.deerly.app.ui.theme.accentSoftColor
import com.deerly.app.ui.theme.hexColor
import com.deerly.app.ui.uiRev
import kotlin.math.abs
import kotlin.math.min
import kotlinx.coroutines.launch

private val EaseOut = CubicBezierEasing(0f, 0f, 0.58f, 1f)

/** 路线页（对应鸿蒙 SitesView.ets）。 */
@Composable
fun SitesScreen(
    onOpenSite: (site: String, title: String, sub: String) -> Unit,
    onLaunchApp: (site: String) -> Unit,
    onOpenTrash: () -> Unit,
    onAddSite: () -> Unit,
    onEditSite: (site: String) -> Unit
) {
    val ui = LocalUi.current
    @Suppress("UNUSED_VARIABLE")
    val rev = uiRev
    var openSiteKey by remember { mutableStateOf("") }
    var openEditKey by remember { mutableStateOf("") }
    val list = remember(rev) { siteStats() }
    val trashCount = db().trash.size
    val navB = navBarBottom()
    val statB = statusBarTop()

    fun deleteOne(site: String) {
        deleteSite(site)
        if (!save()) {
            ui.toast("删除失败，请重试")
            return
        }
        openSiteKey = ""
        openEditKey = ""
        ui.haptic("delete")
        ui.toast("已移到回收站")
    }

    fun editOne(site: String) {
        openSiteKey = ""
        openEditKey = ""
        onEditSite(site)
    }

    fun closeRow() {
        openSiteKey = ""
        openEditKey = ""
    }

    Box(Modifier.fillMaxSize()) {
        Column(
            modifier = Modifier
                .fillMaxSize()
                .verticalScroll(rememberScrollState())
                .padding(start = 18.dp, end = 18.dp, top = 18.dp + statB, bottom = 110.dp + navB)
        ) {
            Row(
                modifier = Modifier.fillMaxWidth().padding(bottom = 18.dp),
                verticalAlignment = Alignment.Bottom
            ) {
                Column(modifier = Modifier.weight(1f)) {
                    Text(
                        text = "DESTINATIONS · ${list.size} 个",
                        color = accentInkColor(),
                        fontSize = 11.sp,
                        fontWeight = FontWeight.Bold,
                        letterSpacing = 1.1.sp
                    )
                    Text(
                        text = "起飞路线",
                        color = DeerColors.White,
                        fontSize = 33.sp,
                        fontWeight = FontWeight.ExtraBold,
                        modifier = Modifier.padding(top = 5.dp)
                    )
                }
                val trashShape = RoundedCornerShape(999.dp)
                val trashInteraction = remember { MutableInteractionSource() }
                val trashScale = pressScale(trashInteraction.collectIsPressedAsState().value, small = true)
                Row(
                    modifier = Modifier
                        .padding(bottom = 4.dp)
                        .graphicsLayer {
                            scaleX = trashScale.value
                            scaleY = trashScale.value
                        }
                        .clip(trashShape)
                        .background(DeerColors.overlay(0.08f), trashShape)
                        .border(1.dp, DeerColors.overlay(0.07f), trashShape)
                        .pressClickable(interactionSource = trashInteraction, indication = null) { onOpenTrash() }
                        .padding(horizontal = 10.dp, vertical = 6.dp),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(4.dp)
                ) {
                    MiniIcon("trash", DeerColors.Txt2, 13.dp)
                    Text("回收站", color = DeerColors.Txt2, fontSize = 11.5.sp, fontWeight = FontWeight.Medium)
                    Box(
                        modifier = Modifier
                            .clip(RoundedCornerShape(999.dp))
                            .background(if (trashCount > 0) accentColor(0.55f) else DeerColors.overlay(0.14f))
                            .padding(horizontal = 5.dp, vertical = 1.dp)
                    ) {
                        Text(
                            text = "$trashCount",
                            color = if (trashCount > 0) Color.White else DeerColors.Txt2,
                            fontSize = 10.5.sp,
                            fontWeight = FontWeight.Bold
                        )
                    }
                }
            }

            if (list.isEmpty()) {
                Column(
                    modifier = Modifier.fillMaxWidth().padding(top = 70.dp, bottom = 70.dp),
                    horizontalAlignment = Alignment.CenterHorizontally
                ) {
                    MiniIcon("compass", DeerColors.Txt3, 38.dp)
                    Text(
                        text = "还没有起飞路线",
                        color = DeerColors.White,
                        fontSize = 16.sp,
                        modifier = Modifier.padding(top = 14.dp)
                    )
                    Text(
                        text = "点右下角 ＋ 收藏一个网站",
                        color = DeerColors.Txt2,
                        fontSize = 12.5.sp,
                        modifier = Modifier.padding(top = 4.dp)
                    )
                }
            } else {
                Column(
                    modifier = Modifier.fillMaxWidth(),
                    verticalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    for ((index, item) in list.withIndex()) {
                        val appId = siteAppId(item.site)
                        val appName = siteAppName(item.site)
                        SiteRow(
                            item = item,
                            index = index,
                            appId = appId,
                            appName = appName,
                            openSite = openSiteKey == item.site,
                            openEdit = openEditKey == item.site,
                            onOpenRow = {
                                openEditKey = ""
                                openSiteKey = item.site
                            },
                            onOpenEditRow = {
                                openSiteKey = ""
                                openEditKey = item.site
                            },
                            onCloseRow = { closeRow() },
                            onOpenSite = {
                                onOpenSite(item.site, if (item.name.isNotEmpty()) item.name else item.site, item.site)
                            },
                            onLaunchApp = {
                                onLaunchApp(item.site)
                            },
                            onDelete = { deleteOne(item.site) },
                            onEdit = { editOne(item.site) }
                        )
                    }
                }
            }
        }

        // 右下角添加按钮
        val interaction = remember { MutableInteractionSource() }
        val pressed by interaction.collectIsPressedAsState()
        val fabScale = pressScale(pressed, small = true)
        Box(
            modifier = Modifier
                .align(Alignment.BottomEnd)
                .padding(end = 20.dp, bottom = 94.dp + navB)
                .size(56.dp)
                .graphicsLayer {
                    scaleX = fabScale.value
                    scaleY = fabScale.value
                }
                .shadow(
                    22.dp, CircleShape, clip = false,
                    ambientColor = accentColor(0.5f),
                    spotColor = accentColor(0.5f)
                )
                .clip(CircleShape)
                .background(
                    Brush.linearGradient(
                        listOf(accentSoftColor(), accentColor()),
                        start = Offset.Zero,
                        end = Offset.Infinite
                    )
                )
                .pressClickable(interactionSource = interaction, indication = null) {
                    onAddSite()
                },
            contentAlignment = Alignment.Center
        ) {
            MiniIcon("plus", Color.White, 25.dp)
        }
    }
}

@Composable
private fun SiteRow(
    item: SiteStat,
    index: Int,
    appId: String,
    appName: String,
    openSite: Boolean,
    openEdit: Boolean,
    onOpenRow: () -> Unit,
    onOpenEditRow: () -> Unit,
    onCloseRow: () -> Unit,
    onOpenSite: () -> Unit,
    onLaunchApp: () -> Unit,
    onDelete: () -> Unit,
    onEdit: () -> Unit
) {
    val ui = LocalUi.current
    val density = LocalDensity.current
    val scope = rememberCoroutineScope()
    val targetDp = if (openSite) -76f else if (openEdit) 76f else 0f
    val targetPx = with(density) { targetDp.dp.toPx() }
    val openPx = with(density) { 76.dp.toPx() }
    val overPx = with(density) { 18.dp.toPx() }
    val x = remember { Animatable(0f) }
    // pointerInput(item.site) 的手势协程只创建一次，闭包里直接读 openSite / openEdit 会一直是首次组合时的 false；
    // 用 rememberUpdatedState 读最新展开状态，二次滑动（armed）与松手判定才会生效。
    val openSiteNow by rememberUpdatedState(openSite)
    val openEditNow by rememberUpdatedState(openEdit)
    // 已展开后再次滑到位（armed）：按钮放大 + 图标摆动，给出「再滑一下就删/改」的反馈。
    var armedUi by remember { mutableStateOf(0) }
    val editShake = remember { Animatable(0f) }
    val delShake = remember { Animatable(0f) }
    val editScale = animateFloatAsState(
        targetValue = if (armedUi > 0) 1.14f else 1f,
        animationSpec = spring(dampingRatio = 0.42f, stiffness = Spring.StiffnessMediumLow),
        label = "siteEditScale"
    )
    val delScale = animateFloatAsState(
        targetValue = if (armedUi < 0) 1.14f else 1f,
        animationSpec = spring(dampingRatio = 0.42f, stiffness = Spring.StiffnessMediumLow),
        label = "siteDelScale"
    )
    // 露出的编辑 / 删除圆钮也带点按回弹反馈（与二次滑动的 armed 放大叠加）。
    val editInter = remember { MutableInteractionSource() }
    val delInter = remember { MutableInteractionSource() }
    val editPress = pressScale(editInter.collectIsPressedAsState().value, small = true)
    val delPress = pressScale(delInter.collectIsPressedAsState().value, small = true)
    LaunchedEffect(armedUi) {
        val a = if (armedUi > 0) editShake else if (armedUi < 0) delShake else null
        if (a != null) {
            a.snapTo(0f)
            repeat(2) {
                a.animateTo(-12f, tween(65))
                a.animateTo(12f, tween(65))
            }
            a.animateTo(0f, tween(80))
        }
    }
    LaunchedEffect(targetDp) {
        armedUi = 0
        x.animateTo(targetPx, tween(200, easing = EaseOut))
    }
    var dragX by remember { mutableStateOf<Float?>(null) }
    val baseX = remember { floatArrayOf(0f) }
    val armedDir = remember { intArrayOf(0) }
    val dragDelta = remember { floatArrayOf(0f) }

    // 超过展开位置后越拉越沉，最多再拉出 18dp。
    fun rubber(raw: Float): Float = when {
        raw < -openPx -> -openPx - min(overPx, (-openPx - raw) * 0.28f)
        raw > openPx -> openPx + min(overPx, (raw - openPx) * 0.28f)
        else -> raw
    }

    val title = if (item.name.isNotEmpty()) item.name else item.site
    val sub = if (item.count == 0) "已添加" else "${item.count} 次 · 最近 ${fmtWhen(item.last)} ${fmtHM(item.last)}"
    val line = if (item.name.isNotEmpty()) "${item.site} · $sub" else sub
    // 卡片按下变色（同日志卡片）：按压标题区 / 应用胶囊时背景加深。
    val fgInteraction = remember { MutableInteractionSource() }
    val fgPressed by fgInteraction.collectIsPressedAsState()
    val fgBg = pressTint(fgPressed, DeerColors.CardDown, DeerColors.Card)

    Box(
        modifier = Modifier
            .fillMaxWidth()
            .height(62.dp)
            .clip(RoundedCornerShape(16.dp))
    ) {
        // 左侧「编辑」
        Box(
            modifier = Modifier
                .align(Alignment.CenterStart)
                .padding(start = 12.dp)
                .size(52.dp)
                .graphicsLayer {
                    scaleX = editScale.value * editPress.value
                    scaleY = editScale.value * editPress.value
                }
                .clip(CircleShape)
                .background(Color(0xFFFF9F0A))
                .pressClickable(
                    interactionSource = editInter,
                    indication = null
                ) { onEdit() },
            contentAlignment = Alignment.Center
        ) {
            Column(horizontalAlignment = Alignment.CenterHorizontally) {
                Box(Modifier.graphicsLayer { rotationZ = editShake.value }) {
                    MiniIcon("edit", Color.White, 18.dp)
                }
                Text("编辑", color = Color.White, fontSize = 10.sp, fontWeight = FontWeight.Medium)
            }
        }
        // 右侧「删除」
        Box(
            modifier = Modifier
                .align(Alignment.CenterEnd)
                .padding(end = 12.dp)
                .size(52.dp)
                .graphicsLayer {
                    scaleX = delScale.value * delPress.value
                    scaleY = delScale.value * delPress.value
                }
                .clip(CircleShape)
                .background(hexColor(C_DANGER))
                .pressClickable(
                    interactionSource = delInter,
                    indication = null
                ) { onDelete() },
            contentAlignment = Alignment.Center
        ) {
            Column(horizontalAlignment = Alignment.CenterHorizontally) {
                Box(Modifier.graphicsLayer { rotationZ = delShake.value }) {
                    MiniIcon("trash", Color.White, 18.dp)
                }
                Text("删除", color = Color.White, fontSize = 10.sp, fontWeight = FontWeight.Medium)
            }
        }

        // 前景卡片
        val fgShape = RoundedCornerShape(16.dp)
        Row(
            modifier = Modifier
                .fillMaxSize()
                .graphicsLayer { translationX = dragX ?: x.value }
                .clip(fgShape)
                .pressTintBg(fgBg, 16.dp)
                .border(1.dp, DeerColors.overlay(0.06f), fgShape)
                .pointerInput(item.site) {
                    detectHorizontalDragGestures(
                        onDragStart = {
                            baseX[0] = x.value
                            armedDir[0] = 0
                            armedUi = 0
                            dragDelta[0] = 0f
                        },
                        onHorizontalDrag = { change, dragAmount ->
                            change.consume()
                            dragDelta[0] += dragAmount
                            val armedNow = when {
                                openSiteNow && dragDelta[0] < -26.dp.toPx() -> -1
                                openEditNow && dragDelta[0] > 26.dp.toPx() -> 1
                                else -> 0
                            }
                            if (armedNow != armedDir[0]) {
                                armedUi = armedNow
                                if (armedNow != 0) ui.haptic("armed")
                            }
                            armedDir[0] = armedNow
                            var v = rubber(baseX[0] + dragDelta[0])
                            if (baseX[0] < -1f) v = min(0f, v) else if (baseX[0] > 1f) v = maxOf(0f, v)
                            dragX = v
                        },
                        onDragEnd = {
                            val dx = dragX ?: 0f
                            val endArmed = armedDir[0]
                            armedDir[0] = 0
                            armedUi = 0
                            dragDelta[0] = 0f
                            // 先对齐动画值再放手，避免卡片回跳再前滑（双次滑动）。
                            scope.launch {
                                x.snapTo(dx)
                                dragX = null
                                if (endArmed != 0) {
                                    if (openSiteNow || openEditNow) {
                                        onCloseRow()
                                    } else {
                                        x.animateTo(0f, tween(200, easing = EaseOut))
                                    }
                                    if (endArmed < 0) onDelete() else onEdit()
                                } else {
                                    when {
                                        dx <= -40.dp.toPx() -> {
                                            if (openSiteNow) {
                                                x.animateTo(-openPx, tween(200, easing = EaseOut))
                                            } else {
                                                onOpenRow()
                                            }
                                        }
                                        dx >= 40.dp.toPx() -> {
                                            if (openEditNow) {
                                                x.animateTo(openPx, tween(200, easing = EaseOut))
                                            } else {
                                                onOpenEditRow()
                                            }
                                        }
                                        else -> {
                                            if (openSiteNow || openEditNow) {
                                                onCloseRow()
                                            } else {
                                                // 未过阈值且原本就是收起状态：显式回弹，避免卡在半路。
                                                x.animateTo(0f, tween(200, easing = EaseOut))
                                            }
                                        }
                                    }
                                }
                            }
                        },
                        onDragCancel = {
                            val dx = dragX ?: x.value
                            armedDir[0] = 0
                            armedUi = 0
                            dragDelta[0] = 0f
                            scope.launch {
                                x.snapTo(dx)
                                dragX = null
                                x.animateTo(
                                    if (openSiteNow) -openPx else if (openEditNow) openPx else 0f,
                                    tween(200, easing = EaseOut)
                                )
                            }
                        }
                    )
                }
                .padding(horizontal = 12.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Row(
                modifier = Modifier
                    .weight(1f)
                    .fillMaxHeight()
                    .pressClickable(
                        interactionSource = fgInteraction,
                        indication = null
                    ) {
                        if (openSite || openEdit || abs(dragX ?: x.value) > 0.5f) {
                            onCloseRow()
                        } else {
                            onOpenSite()
                        }
                    },
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(10.dp)
            ) {
                RankBadge(index + 1)
                SiteIcon(site = item.site, label = title, sz = 34.dp)
                Column(modifier = Modifier.weight(1f)) {
                    Text(
                        text = title,
                        color = DeerColors.White,
                        fontSize = 14.sp,
                        fontWeight = FontWeight.Medium,
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis
                    )
                    Text(
                        text = line,
                        color = DeerColors.Txt2,
                        fontSize = 11.5.sp,
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis,
                        modifier = Modifier.padding(top = 2.dp)
                    )
                }
            }
            if (appId.isNotEmpty()) {
                val pillShape = RoundedCornerShape(999.dp)
                val pillInteraction = remember { MutableInteractionSource() }
                val pillPressed = pillInteraction.collectIsPressedAsState().value
                val pillScale = pressScale(pillPressed, small = true)
                val pillBg = animateColorAsState(
                    targetValue = if (pillPressed) accentColor(0.30f) else accentColor(0.16f),
                    animationSpec = tween(140, easing = EaseOut),
                    label = "sitePillBg"
                )
                Row(
                    modifier = Modifier
                        .padding(start = 6.dp)
                        .graphicsLayer {
                            scaleX = pillScale.value
                            scaleY = pillScale.value
                        }
                        .clip(pillShape)
                        .pressTintBg(pillBg, 999.dp)
                        .border(1.dp, accentColor(0.4f), pillShape)
                        .pressClickable(interactionSource = pillInteraction, indication = null) { onLaunchApp() }
                        .padding(horizontal = 8.dp, vertical = 6.dp),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(3.dp)
                ) {
                    MiniIcon("plane", accentInkColor(), 11.dp)
                    Text(
                        text = appName.ifEmpty { appId },
                        color = accentInkColor(),
                        fontSize = 10.5.sp,
                        fontWeight = FontWeight.Medium,
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis,
                        modifier = Modifier.widthIn(max = 54.dp)
                    )
                }
            }
        }
    }
}
