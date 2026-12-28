package com.deerly.app.ui.sheets

import androidx.compose.animation.core.Animatable
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.ime
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.zIndex
import com.deerly.app.data.addSite
import com.deerly.app.data.editSite
import com.deerly.app.data.normSite
import com.deerly.app.data.save
import com.deerly.app.data.setSiteApp
import com.deerly.app.data.siteAppId
import com.deerly.app.data.siteAppName
import com.deerly.app.data.siteName
import com.deerly.app.platform.AppLaunch
import com.deerly.app.platform.Clip
import com.deerly.app.platform.LocalUi
import com.deerly.app.ui.components.AmberBtn
import com.deerly.app.ui.components.DeerInput
import com.deerly.app.ui.components.SheetHead
import com.deerly.app.ui.components.sheetInSpec
import com.deerly.app.ui.components.sheetOutSpec
import com.deerly.app.ui.theme.DeerColors
import com.deerly.app.ui.theme.accentColor
import com.deerly.app.ui.theme.accentInkColor
import com.deerly.app.ui.uiRev
import androidx.compose.foundation.interaction.collectIsPressedAsState
import com.deerly.app.ui.components.pressClickable
import com.deerly.app.ui.components.pressScale

/** 添加 / 编辑起飞路线（对应鸿蒙 AddSiteSheet.ets）。inAnim 由 MainStage 统一驱动，× / 遮罩 / 保存 / 返回键都走同一套收回动画。 */
@Composable
fun AddSiteSheet(
    editSite: String,
    inAnim: Boolean,
    onClose: () -> Unit,
    onSaved: (site: String, name: String) -> Unit = { _, _ -> }
) {
    val ui = LocalUi.current
    val ctx = LocalContext.current
    @Suppress("UNUSED_VARIABLE")
    val rev = uiRev
    val editKey = remember(editSite) { if (editSite.isNotEmpty()) normSite(editSite) else "" }
    var draftSite by remember(editSite) { mutableStateOf(if (editKey.isNotEmpty()) editKey else "") }
    var draftName by remember(editSite) { mutableStateOf(if (editKey.isNotEmpty()) siteName(editKey) else "") }
    var draftApp by remember(editSite) { mutableStateOf(if (editKey.isNotEmpty()) siteAppId(editKey) else "") }
    var draftAppName by remember(editSite) { mutableStateOf(if (editKey.isNotEmpty()) siteAppName(editKey) else "") }
    var siteFocus by remember { mutableStateOf(false) }
    var showAppPick by remember { mutableStateOf(false) }

    val p = remember { Animatable(0f) }
    LaunchedEffect(inAnim) {
        if (inAnim) {
            p.animateTo(1f, sheetInSpec())
        } else {
            p.animateTo(0f, sheetOutSpec())
        }
    }

    fun paste() {
        val value = Clip.get(ctx).trim()
        if (value.isEmpty()) {
            ui.toast("剪贴板是空的")
        } else {
            draftSite = value.take(60)
        }
    }

    fun submit() {
        val v = normSite(draftSite)
        if (v.isEmpty()) {
            ui.toast("路线格式不对")
            return
        }
        val nm = draftName.trim().take(16)
        if (editKey.isNotEmpty()) {
            if (!editSite(editKey, v, nm)) {
                ui.toast("这条路线已经存在")
                return
            }
            setSiteApp(v, draftApp, draftAppName)
            if (!save()) {
                ui.toast("保存失败，请重试")
                return
            }
            ui.haptic("success")
            ui.toast("已保存")
            onSaved(v, nm)
            onClose()
            return
        }
        addSite(v, nm)
        setSiteApp(v, draftApp, draftAppName)
        if (!save()) {
            ui.toast("保存失败，请重试")
            return
        }
        ui.haptic("success")
        ui.toast(if (nm.isNotEmpty()) "已添加「$nm」" else "已添加")
        onSaved(v, nm)
        onClose()
    }

    Box(Modifier.fillMaxSize().zIndex(55f)) {
        Box(
            modifier = Modifier
                .fillMaxSize()
                .graphicsLayer { alpha = p.value }
                .background(Color.Black.copy(alpha = 0.55f))
                .clickable(
                    interactionSource = remember { MutableInteractionSource() },
                    indication = null
                ) { onClose() }
        )
        Box(
            modifier = Modifier
                .fillMaxSize()
                .statusBarsPadding(),
            contentAlignment = Alignment.BottomCenter
        ) {
            BoxWithConstraints(Modifier.fillMaxSize(), contentAlignment = Alignment.BottomCenter) {
                val density = LocalDensity.current
                val navPx = WindowInsets.navigationBars.getBottom(density)
                val imePx = WindowInsets.ime.getBottom(density)
                val bottomInset = with(density) { maxOf(navPx, imePx).toDp() }
                val avail = (maxHeight - bottomInset).coerceAtLeast(0.dp)
                Column(
                    modifier = Modifier
                        .fillMaxWidth()
                        // 内容区上限按可用高度 * 0.92，底部另有 bottomInset 的纯背景留白（导航栏 / 键盘）。
                        .heightIn(max = avail * 0.92f + bottomInset)
                        .graphicsLayer {
                            translationY = (1f - p.value) * 40.dp.toPx()
                            alpha = p.value
                        }
                        .clip(RoundedCornerShape(topStart = 28.dp, topEnd = 28.dp))
                        .background(DeerColors.Sheet)
                        .padding(bottom = bottomInset)
                ) {
                    // 表头固定，仅下方表单滚动。
                    Box(Modifier.fillMaxWidth().padding(start = 20.dp, end = 20.dp, top = 22.dp)) {
                        SheetHead(
                            kicker = if (editKey.isNotEmpty()) "EDIT ROUTE" else "NEW DESTINATION",
                            onClose = onClose
                        )
                    }
                    Column(
                        modifier = Modifier
                            .fillMaxWidth()
                            .weight(1f, fill = false)
                            .verticalScroll(rememberScrollState())
                            .padding(start = 20.dp, end = 20.dp, bottom = 26.dp)
                    ) {
                        Text(
                            text = if (editKey.isNotEmpty()) "编辑起飞路线" else "添加起飞路线",
                            color = DeerColors.White,
                            fontSize = 22.sp,
                            fontWeight = FontWeight.ExtraBold,
                            modifier = Modifier.padding(top = 4.dp)
                        )
                        Text(
                            text = if (editKey.isNotEmpty()) "修改名称或路线地址，历史记录会跟着更新。" else "保存后会自动读取网站图标，名称可以留空。",
                            color = DeerColors.Txt3,
                            fontSize = 12.sp,
                            modifier = Modifier.padding(top = 4.dp, bottom = 12.dp)
                        )
                        DeerInput(
                            value = draftName,
                            onChange = { draftName = it },
                            modifier = Modifier.fillMaxWidth(),
                            placeholder = "名称（可选）",
                            maxLen = 16,
                            boxH = 46.dp,
                            fs = 15.sp,
                            padH = 14.dp
                        )
                        val siteShape = RoundedCornerShape(14.dp)
                        Row(
                            modifier = Modifier
                                .fillMaxWidth()
                                .padding(top = 10.dp)
                                .height(46.dp)
                                .clip(siteShape)
                                .background(DeerColors.InputBg, siteShape)
                                .border(
                                    1.dp,
                                    if (siteFocus) accentColor(0.65f) else Color.Transparent,
                                    siteShape
                                )
                                .padding(horizontal = 4.dp),
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            DeerInput(
                                value = draftSite,
                                onChange = { draftSite = it },
                                onFocus = { siteFocus = it },
                                modifier = Modifier.weight(1f),
                                placeholder = "example.com",
                                maxLen = 60,
                                boxH = 46.dp,
                                fs = 15.sp,
                                padH = 10.dp,
                                bg = Color.Transparent,
                                focusBorder = false
                            )
                            val pasteInteraction = remember { MutableInteractionSource() }
                            val pasteScale = pressScale(pasteInteraction.collectIsPressedAsState().value, small = true)
                            Box(
                                modifier = Modifier
                                    .height(40.dp)
                                    .graphicsLayer {
                                        scaleX = pasteScale.value
                                        scaleY = pasteScale.value
                                    }
                                    .clip(RoundedCornerShape(999.dp))
                                    .background(DeerColors.Card2)
                                    .pressClickable(interactionSource = pasteInteraction, indication = null) { paste() }
                                    .padding(horizontal = 12.dp),
                                contentAlignment = Alignment.Center
                            ) {
                                Text("粘贴", color = DeerColors.White, fontSize = 14.sp)
                            }
                        }

                        // 跳转软件区块
                        val appShape = RoundedCornerShape(14.dp)
                        Column(
                            modifier = Modifier
                                .fillMaxWidth()
                                .padding(top = 12.dp)
                                .clip(appShape)
                                .background(DeerColors.InputBg, appShape)
                                .padding(start = 12.dp, end = 12.dp, top = 10.dp, bottom = 12.dp)
                        ) {
                            Row(
                                modifier = Modifier.fillMaxWidth().padding(bottom = 8.dp),
                                verticalAlignment = Alignment.CenterVertically
                            ) {
                                Column(modifier = Modifier.weight(1f)) {
                                    Text("跳转软件（可选）", color = DeerColors.Txt3, fontSize = 12.sp)
                                    Text(
                                        text = if (draftApp.isNotEmpty()) {
                                            draftAppName.ifEmpty { draftApp }
                                        } else {
                                            "未设置"
                                        },
                                        color = if (draftApp.isNotEmpty()) DeerColors.White else DeerColors.Txt3,
                                        fontSize = 14.sp,
                                        maxLines = 1,
                                        overflow = TextOverflow.Ellipsis,
                                        modifier = Modifier.padding(top = 3.dp)
                                    )
                                }
                                if (draftApp.isNotEmpty()) {
                                    val clrInteraction = remember { MutableInteractionSource() }
                                    val clrScale = pressScale(clrInteraction.collectIsPressedAsState().value, small = true)
                                    Text(
                                        text = "清除",
                                        color = DeerColors.Txt3,
                                        fontSize = 12.sp,
                                        modifier = Modifier
                                            .graphicsLayer {
                                                scaleX = clrScale.value
                                                scaleY = clrScale.value
                                            }
                                            .pressClickable(
                                                interactionSource = clrInteraction,
                                                indication = null
                                            ) {
                                                draftApp = ""
                                                draftAppName = ""
                                            }
                                            .padding(start = 8.dp, end = 2.dp, top = 4.dp, bottom = 4.dp)
                                    )
                                }
                            }
                            DeerInput(
                                value = draftApp,
                                onChange = { draftApp = it },
                                modifier = Modifier.fillMaxWidth(),
                                placeholder = "应用包名 / 标识，如 com.example.vpn",
                                maxLen = 120,
                                boxH = 44.dp,
                                fs = 14.sp,
                                padH = 12.dp,
                                radius = 12.dp,
                                bg = Color.Transparent,
                                idleBorder = DeerColors.overlay(0.08f)
                            )
                            DeerInput(
                                value = draftAppName,
                                onChange = { draftAppName = it },
                                modifier = Modifier.fillMaxWidth().padding(top = 8.dp),
                                placeholder = "显示名称（可选）",
                                maxLen = 16,
                                boxH = 44.dp,
                                fs = 14.sp,
                                padH = 12.dp,
                                radius = 12.dp,
                                bg = Color.Transparent,
                                idleBorder = DeerColors.overlay(0.08f)
                            )
                            Text(
                                text = "打开路线时会先跳转到这里设置的软件，返回后再打开网站；Android 可填包名 / 链接，也可从已安装应用里选择。",
                                color = DeerColors.Txt3,
                                fontSize = 11.sp,
                                lineHeight = 16.sp,
                                modifier = Modifier.padding(top = 8.dp)
                            )
                            val pickInteraction = remember { MutableInteractionSource() }
                            val pickScale = pressScale(pickInteraction.collectIsPressedAsState().value, small = true)
                            Text(
                                text = "从已安装应用选择",
                                color = accentInkColor(),
                                fontSize = 12.sp,
                                fontWeight = FontWeight.Medium,
                                modifier = Modifier
                                    .graphicsLayer {
                                        scaleX = pickScale.value
                                        scaleY = pickScale.value
                                    }
                                    .padding(top = 8.dp)
                                    .pressClickable(interactionSource = pickInteraction, indication = null) { showAppPick = true }
                            )
                        }

                        AmberBtn(
                            label = if (editKey.isNotEmpty()) "保存" else "添加",
                            modifier = Modifier.padding(top = 16.dp)
                        ) { submit() }
                    }
                }
            }
        }
    }

    if (showAppPick) {
        val apps = remember { AppLaunch.listLaunchable(ctx) }
        var appKw by remember { mutableStateOf("") }
        val filtered = apps.filter {
            appKw.isBlank() || it.label.contains(appKw, true) || it.pkg.contains(appKw, true)
        }
        AlertDialog(
            onDismissRequest = { showAppPick = false },
            title = { Text("选择要跳转的软件", color = DeerColors.White) },
            text = {
                Column {
                    DeerInput(
                        value = appKw,
                        onChange = { appKw = it },
                        modifier = Modifier.fillMaxWidth(),
                        placeholder = "搜索软件名称或包名",
                        boxH = 40.dp
                    )
                    if (filtered.isEmpty()) {
                        Text(
                            text = if (apps.isEmpty()) "没有可选择的软件，请手动填写包名" else "没有匹配的软件",
                            color = DeerColors.Txt2,
                            fontSize = 12.5.sp,
                            modifier = Modifier.padding(top = 12.dp)
                        )
                    } else {
                        LazyColumn(Modifier.heightIn(max = 320.dp)) {
                            items(filtered) { app ->
                                Column(
                                    modifier = Modifier
                                        .fillMaxWidth()
                                        .clickable(
                                            interactionSource = remember { MutableInteractionSource() },
                                            indication = null
                                        ) {
                                            draftApp = app.pkg
                                            draftAppName = app.label.take(16)
                                            showAppPick = false
                                        }
                                        .padding(vertical = 9.dp)
                                ) {
                                    Text(app.label, color = DeerColors.White, fontSize = 14.sp, fontWeight = FontWeight.Medium)
                                    Text(app.pkg, color = DeerColors.Txt3, fontSize = 11.sp, maxLines = 1)
                                }
                            }
                        }
                    }
                }
            },
            confirmButton = {
                TextButton(onClick = { showAppPick = false }) {
                    Text("关闭", color = accentInkColor())
                }
            },
            containerColor = DeerColors.Card
        )
    }
}
