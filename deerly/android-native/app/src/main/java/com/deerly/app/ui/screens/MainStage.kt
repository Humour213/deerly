package com.deerly.app.ui.screens

import androidx.activity.compose.BackHandler
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.animation.Crossfade
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.tween
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.unit.dp
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.LifecycleEventObserver
import androidx.lifecycle.compose.LocalLifecycleOwner
import com.deerly.app.data.DISCLAIMER
import com.deerly.app.data.FREQUENCY_SOURCE
import com.deerly.app.data.FREQ_REF_SOURCE
import com.deerly.app.data.db
import com.deerly.app.data.encodeDb
import com.deerly.app.data.findEntryIndex
import com.deerly.app.data.hash
import com.deerly.app.data.infiniteDust
import com.deerly.app.data.importDb
import com.deerly.app.data.parseDb
import com.deerly.app.data.save
import com.deerly.app.data.siteAppId
import com.deerly.app.data.siteAppName
import com.deerly.app.data.siteLabel
import com.deerly.app.data.skinById
import com.deerly.app.platform.AppLaunch
import com.deerly.app.platform.Backup
import com.deerly.app.platform.Clip
import com.deerly.app.platform.Imgs
import com.deerly.app.platform.LocalUi
import com.deerly.app.ui.AppState
import com.deerly.app.ui.components.Dock
import com.deerly.app.ui.components.SHEET_IN_MS
import com.deerly.app.ui.components.SHEET_OUT_MS
import com.deerly.app.ui.components.SheetLayer
import com.deerly.app.ui.components.sheetInSpec
import com.deerly.app.ui.sheets.AchievementsSheet
import com.deerly.app.ui.sheets.AddSiteSheet
import com.deerly.app.ui.sheets.ChallengesSheet
import com.deerly.app.ui.sheets.DataSheet
import com.deerly.app.ui.sheets.DaySheet
import com.deerly.app.ui.sheets.DestinationsSheet
import com.deerly.app.ui.sheets.GallerySheet
import com.deerly.app.ui.sheets.GrowthSheet
import com.deerly.app.ui.sheets.PrivacySheet
import com.deerly.app.ui.sheets.RecordSheet
import com.deerly.app.ui.sheets.ReportSheet
import com.deerly.app.ui.sheets.ResultSheet
import com.deerly.app.ui.sheets.SkinsSheet
import com.deerly.app.ui.sheets.TextSheet
import com.deerly.app.ui.sheets.TrashSheet
import com.deerly.app.ui.sheets.TripSheet
import com.deerly.app.ui.sheets.TxConfig
import com.deerly.app.ui.uiRev
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch

/**
 * 主框架：四页签 + 底部悬浮 Dock + 全部弹层状态机。
 * 对应鸿蒙 Index.ets 的 mainUi()/sheetLayer()/textLayer()/webLayer()/onBackPress()。
 */
@Composable
fun MainStage() {
    val ui = LocalUi.current
    val ctx = LocalContext.current
    val scope = rememberCoroutineScope()
    val lifecycleOwner = LocalLifecycleOwner.current
    @Suppress("UNUSED_VARIABLE")
    val rev = uiRev

    var tab by remember { mutableStateOf("home") }
    val enter = remember { Animatable(0f) }

    // ---- 弹层状态（对应鸿蒙 ov/ovIn）----
    var ov by remember { mutableStateOf("") }
    var ovIn by remember { mutableStateOf(false) }
    var ovToken by remember { mutableStateOf(0) }
    var recInitSite by remember { mutableStateOf("") }
    var recInitDur by remember { mutableStateOf(0) }
    var recEditId by remember { mutableStateOf("") }
    // 网页快捷起飞 / 退出网页后记一笔：记录具体页面网址，时长按停留时长固定，不可改。
    var recInitUrl by remember { mutableStateOf("") }
    var recFixedDur by remember { mutableStateOf(false) }
    var recFromWeb by remember { mutableStateOf(false) }

    // ---- 文本弹层状态（对应鸿蒙 tx*）----
    var txOpen by remember { mutableStateOf(false) }
    var txIn by remember { mutableStateOf(false) }
    var txToken by remember { mutableStateOf(0) }
    var txCfg by remember { mutableStateOf(TxConfig()) }
    var txAction by remember { mutableStateOf("none") }
    var txArg by remember { mutableStateOf("") }
    var passTmp by remember { mutableStateOf("") }
    // 从隐私页打开「开启口令」时置位：新口令设好后顺带打开 passOn。
    var passAfterEnable by remember { mutableStateOf(false) }

    // ---- 结果 / 日历 / 路线 / 网页状态 ----
    var resId by remember { mutableStateOf("") }
    var resMode by remember { mutableStateOf("new") }
    var resLit by remember { mutableStateOf(false) }
    var resDust by remember { mutableStateOf(0) }
    var dayKeyStr by remember { mutableStateOf("") }
    var addSiteOpen by remember { mutableStateOf(false) }
    var addSiteIn by remember { mutableStateOf(false) }
    var addSiteToken by remember { mutableStateOf(0) }
    var editSiteKey by remember { mutableStateOf("") }
    var webOpen by remember { mutableStateOf(false) }
    var webIn by remember { mutableStateOf(false) }
    var webUrl by remember { mutableStateOf("") }
    var webTitle by remember { mutableStateOf("") }
    var webSub by remember { mutableStateOf("") }
    var webSite by remember { mutableStateOf("") }
    var webAt by remember { mutableStateOf(0L) }
    var webCurUrl by remember { mutableStateOf("") }
    var webLoaded by remember { mutableStateOf(false) }
    // 本次网页会话内已经通过快捷起飞记过一笔：退出网页时不再问「鹿了没」。
    var webRecorded by remember { mutableStateOf(false) }
    var tripSite by remember { mutableStateOf("") }
    var tripUrl by remember { mutableStateOf("") }
    var tripMs by remember { mutableStateOf(0L) }
    var pendingJumpSite by remember { mutableStateOf("") }
    var pendingJumpAt by remember { mutableStateOf(0L) }

    fun closeOv() {
        if (ov.isEmpty()) return
        val t = ovToken
        ovIn = false
        scope.launch {
            // 比 SheetLayer 退场动画（SHEET_OUT_MS）略长，保证收回动画播完再卸载。
            delay(SHEET_OUT_MS + 20L)
            if (ovToken == t) {
                ov = ""
                recInitSite = ""
                recInitDur = 0
                recEditId = ""
                recInitUrl = ""
                recFixedDur = false
                recFromWeb = false
                tripSite = ""
                tripUrl = ""
            }
        }
    }

    /**
     * 切换到指定半窗。若当前已有半窗，先让它完整收回（SHEET_OUT_MS），再弹出新半窗（SHEET_IN_MS），
     * 避免像「记录保存 → 登机牌」「相册 → 登机牌」这样直接换内容时新旧半窗都没有动画。
     * before 里的状态写入放在旧半窗收回之后，防止旧半窗在退场过程中内容闪变。
     */
    fun swapOv(name: String, before: () -> Unit = {}) {
        ovToken++
        val t = ovToken
        if (ov.isEmpty()) {
            before()
            ov = name
            ovIn = false
            scope.launch {
                delay(16)
                if (ovToken == t) ovIn = true
            }
            return
        }
        ovIn = false
        scope.launch {
            delay(SHEET_OUT_MS + 20L)
            if (ovToken != t) return@launch
            before()
            ov = name
            ovIn = false
            delay(16)
            if (ovToken == t) ovIn = true
        }
    }

    fun openOv(name: String) {
        swapOv(name) {
            if (name == "record") {
                recInitSite = ""
                recInitDur = 0
                recEditId = ""
                recInitUrl = ""
                recFixedDur = false
                recFromWeb = false
            }
        }
    }

    fun openAddSite() {
        addSiteToken++
        val t = addSiteToken
        addSiteOpen = true
        addSiteIn = false
        scope.launch {
            delay(16)
            if (addSiteToken == t) addSiteIn = true
        }
    }

    fun closeAddSite() {
        if (!addSiteOpen) return
        addSiteToken++
        val t = addSiteToken
        addSiteIn = false
        scope.launch {
            // 与 AddSiteSheet 退场动画（SHEET_OUT_MS）对齐，播完再卸载。
            delay(SHEET_OUT_MS + 20L)
            if (addSiteToken == t) {
                addSiteOpen = false
                editSiteKey = ""
            }
        }
    }

    fun closeTx() {
        if (!txOpen) return
        val t = txToken
        txIn = false
        scope.launch {
            delay(SHEET_OUT_MS + 20L)
            if (txToken == t) {
                txOpen = false
            }
        }
    }

    fun openTx(cfg: TxConfig, action: String = "none", arg: String = "") {
        txToken++
        val t = txToken
        txCfg = cfg
        txAction = action
        txArg = arg
        txOpen = true
        txIn = false
        scope.launch {
            delay(16)
            if (txToken == t) txIn = true
        }
    }

    fun openText(kicker: String, title: String, body: String, okLabel: String) {
        openTx(TxConfig(kicker = kicker, title = title, body = body, okLabel = okLabel))
    }

    fun openConfirm(title: String, msg: String, okLabel: String, action: String, arg: String) {
        ui.haptic("warn")
        openTx(
            TxConfig(
                kicker = "CONFIRM", title = title, body = msg, okLabel = okLabel,
                showCancel = true, cancelLabel = "再想想"
            ),
            action, arg
        )
    }

    fun openInput(
        kicker: String, title: String, note: String, value: String,
        numeric: Boolean, max: Int, action: String
    ) {
        openTx(
            TxConfig(
                kicker = kicker, title = title, note = note, hasInput = true,
                inputValue = value, numeric = numeric, maxLen = max,
                okLabel = "保存", showCancel = true, cancelLabel = "取消"
            ),
            action
        )
    }

    fun openExport() {
        openTx(
            TxConfig(
                kicker = "EXPORT", title = "导出数据", exportJson = encodeDb(),
                okLabel = "复制全部", showCancel = true, cancelLabel = "关闭"
            ),
            "copy"
        )
    }

    // ---- 备份 / 恢复：SAF 选文件 + 本机自动备份 ----
    var pendingImportRaw by remember { mutableStateOf("") }
    val exportFileLauncher = rememberLauncherForActivityResult(
        ActivityResultContracts.CreateDocument("application/json")
    ) { uri ->
        if (uri == null) return@rememberLauncherForActivityResult
        val ok = Backup.writeToUri(ctx, uri, encodeDb())
        ui.toast(if (ok) "已导出到文件" else "导出失败，请重试")
    }
    val importFileLauncher = rememberLauncherForActivityResult(
        ActivityResultContracts.OpenDocument()
    ) { uri ->
        if (uri == null) return@rememberLauncherForActivityResult
        val raw = Backup.readFromUri(ctx, uri)
        if (raw == null) {
            ui.toast("读取文件失败")
            return@rememberLauncherForActivityResult
        }
        if (parseDb(raw) == null) {
            ui.toast("备份文件无效")
            return@rememberLauncherForActivityResult
        }
        pendingImportRaw = raw
        openConfirm(
            "从文件恢复？",
            "将覆盖当前全部记录、路线与设置，此操作不可撤销。",
            "恢复并覆盖",
            "import",
            ""
        )
    }

    fun exportToFile() {
        val ts = java.text.SimpleDateFormat("yyyyMMdd-HHmm", java.util.Locale.getDefault())
            .format(java.util.Date())
        exportFileLauncher.launch("deerly-backup-$ts.json")
    }

    fun importFromFile() {
        importFileLauncher.launch(arrayOf("application/json", "text/plain", "application/octet-stream", "*/*"))
    }

    fun restoreAutoBackup() {
        val raw = Backup.readAutoBackup(ctx)
            ?: Backup.readAutoBackupPrev(ctx)
        if (raw == null) {
            ui.toast("本机还没有自动备份")
            return
        }
        if (parseDb(raw) == null) {
            ui.toast("自动备份已损坏")
            return
        }
        pendingImportRaw = raw
        openConfirm(
            "恢复自动备份？",
            "将覆盖当前全部数据，使用最近一次保存时的自动备份。",
            "恢复并覆盖",
            "import",
            ""
        )
    }

    fun openRecEdit(id: String) {
        if (findEntryIndex(id) < 0) {
            ui.toast("记录不存在")
            return
        }
        swapOv("record") {
            recInitSite = ""
            recInitDur = 0
            recEditId = id
            recInitUrl = ""
            recFixedDur = false
            recFromWeb = false
        }
    }

    fun openResult(id: String, mode: String, lit: Boolean, dust: Int) {
        swapOv("result") {
            resId = id
            resMode = mode
            resLit = lit
            resDust = dust
        }
    }

    fun openWeb(url: String, title: String, sub: String) {
        webUrl = url
        webTitle = title
        webSub = sub
        webSite = url.replace(Regex("^https?://"), "").split("/")[0]
        webCurUrl = url
        webLoaded = false
        webRecorded = false
        webAt = System.currentTimeMillis()
        webIn = false
        webOpen = true
        scope.launch {
            delay(16)
            webIn = true
        }
    }

    fun resumePendingJump() {
        val site = pendingJumpSite
        if (site.isEmpty()) return
        pendingJumpSite = ""
        if (System.currentTimeMillis() - pendingJumpAt > 10 * 60 * 1000L) return
        scope.launch {
            delay(280)
            openWeb("https://$site", siteLabel(site), site)
        }
    }

    fun openSiteWithApp(site: String, title: String, sub: String) {
        val appId = siteAppId(site)
        if (appId.isEmpty()) {
            openWeb("https://$site", title, sub)
            return
        }
        AppState.suppressRelock()
        val ok = AppLaunch.launch(ctx, appId)
        if (ok) {
            pendingJumpSite = site
            pendingJumpAt = System.currentTimeMillis()
            ui.toast("先打开${siteAppName(site).ifEmpty { "跳转软件" }}，返回后继续打开网站")
        } else {
            AppState.clearSkipRelock()
            ui.toast("没有找到这个软件，直接打开网站")
            openWeb("https://$site", title, sub)
        }
    }

    fun launchSiteApp(site: String) {
        val appId = siteAppId(site)
        if (appId.isEmpty()) return
        AppState.suppressRelock()
        if (!AppLaunch.launch(ctx, appId)) {
            AppState.clearSkipRelock()
            ui.toast("没有找到这个软件")
        }
    }

    fun closeWeb() {
        if (!webOpen) return
        val site = webSite
        val pageUrl = webCurUrl.ifEmpty { webUrl }
        val ms = if (webAt > 0) maxOf(0L, System.currentTimeMillis() - webAt) else 0L
        // 网页根本没加载出来，或本次已经用快捷起飞记过一笔：退出时不再问「鹿了没」。
        val askTrip = site.isNotEmpty() && webLoaded && !webRecorded
        webSite = ""
        webAt = 0
        webCurUrl = ""
        webLoaded = false
        webRecorded = false
        webIn = false
        scope.launch {
            // 比 WebLayer 退场动画（SHEET_OUT_MS）略长，保证播完再卸载。
            delay(SHEET_OUT_MS + 20L)
            webOpen = false
            webUrl = ""
            if (askTrip) {
                tripSite = site
                tripUrl = pageUrl
                tripMs = ms
                openOv("trip")
            }
        }
    }

    // 网页右上角飞机：在网页上方直接弹出记录面板并预填当前页面网址与停留时长（时长固定不可改），不关闭网页。
    fun quickRecordFromWeb() {
        if (!webOpen || webSite.isEmpty()) return
        val site = webSite
        val pageUrl = webCurUrl.ifEmpty { webUrl }
        val ms = if (webAt > 0) maxOf(0L, System.currentTimeMillis() - webAt) else 0L
        swapOv("record") {
            recInitSite = site
            recInitUrl = pageUrl
            recInitDur = ms.toInt()
            recEditId = ""
            recFixedDur = true
            recFromWeb = true
        }
    }

    fun onTxOk(v: String) {
        val act = txAction
        val arg = txArg
        val value = v.trim()
        when (act) {
            "none" -> closeTx()
            "copy" -> {
                ui.toast(if (Clip.set(ctx, txCfg.exportJson)) "已复制" else "复制失败，请长按全选复制")
                closeTx()
            }
            "del" -> {
                val di = findEntryIndex(arg)
                if (di < 0) {
                    closeTx()
                    ui.toast("记录已不存在")
                } else {
                    val removed = db().entries.removeAt(di)
                    if (!save()) {
                        db().entries.add(di, removed)
                        closeTx()
                        ui.toast("删除失败，请重试")
                    } else {
                        Imgs.drop(removed.img)
                        ui.haptic("delete")
                        closeTx()
                        ui.toast("已删除")
                    }
                }
            }
            "wipe" -> {
                val backup = db().entries.toMutableList()
                val dust = db().stardust
                val fDate = db().fortuneDate
                val fIdx = db().fortuneIdx
                db().entries.clear()
                db().stardust = 0
                db().fortuneDate = ""
                db().fortuneIdx = -1
                if (!save()) {
                    db().entries.addAll(backup)
                    db().stardust = dust
                    db().fortuneDate = fDate
                    db().fortuneIdx = fIdx
                    closeTx()
                    ui.toast("清空失败，请重试")
                } else {
                    for (e in backup) Imgs.drop(e.img)
                    ui.haptic("delete")
                    closeTx()
                    closeOv()
                    ui.toast("已清空")
                }
            }
            "import" -> {
                val raw = pendingImportRaw
                pendingImportRaw = ""
                if (raw.isEmpty()) {
                    closeTx()
                    ui.toast("没有可恢复的内容")
                } else if (importDb(raw)) {
                    closeTx()
                    closeOv()
                    ui.toast("已恢复备份")
                } else {
                    closeTx()
                    ui.toast("恢复失败，数据未改动")
                }
            }
            "buy" -> {
                val s = skinById(arg)
                if (infiniteDust() || db().stardust >= s.price) {
                    val dust = db().stardust
                    val owned = db().owned.contains(s.id)
                    val skin = db().skin
                    if (!infiniteDust()) db().stardust -= s.price.toLong()
                    if (!db().owned.contains(s.id)) db().owned.add(s.id)
                    db().skin = s.id
                    if (save()) {
                        ui.toast(if (infiniteDust()) "已换上 ${s.name} · 无限星尘" else "已换上 ${s.name}")
                    } else {
                        db().stardust = dust
                        if (!owned) db().owned.remove(s.id)
                        db().skin = skin
                        ui.toast("保存失败，请重试")
                    }
                }
                closeTx()
            }
            "name" -> {
                val old = db().profile.name
                db().profile.name = value.ifEmpty { "机长" }
                if (save()) {
                    closeTx()
                    ui.toast("已更新昵称")
                } else {
                    db().profile.name = old
                    ui.toast("保存失败，请重试")
                }
            }
            "age" -> {
                if (value.isEmpty()) {
                    val old = db().profile.age
                    db().profile.age = 0
                    if (save()) {
                        closeTx()
                        ui.toast("已清除年龄")
                    } else {
                        db().profile.age = old
                        ui.toast("保存失败，请重试")
                    }
                    return
                }
                val n = value.toIntOrNull()
                if (n == null || n < 18 || n > 99) {
                    ui.toast("请输入 18–99 的年龄")
                    return
                }
                val old = db().profile.age
                db().profile.age = n
                if (save()) {
                    closeTx()
                    ui.toast("已更新年龄")
                } else {
                    db().profile.age = old
                    ui.toast("保存失败，请重试")
                }
            }
            "gender" -> {
                if (value.isNotEmpty() && value !in listOf("男", "女", "其他", "保密")) {
                    ui.toast("可填：男 / 女 / 其他 / 保密")
                    return
                }
                val old = db().profile.gender
                db().profile.gender = value
                if (save()) {
                    closeTx()
                    ui.toast(if (value.isNotEmpty()) "已更新性别" else "已清除性别")
                } else {
                    db().profile.gender = old
                    ui.toast("保存失败，请重试")
                }
            }
            "passOld" -> {
                closeTx()
                if (hash(value) != db().profile.pass) {
                    ui.toast("当前口令不对")
                    return
                }
                scope.launch {
                    delay(SHEET_OUT_MS + 60L)
                    openInput("PASSCODE", "设一个新口令", "", "", true, 4, "passNew")
                }
            }
            "passNew" -> {
                closeTx()
                if (!Regex("^\\d{4}$").matches(value)) {
                    ui.toast("口令须为 4 位数字")
                    return
                }
                passTmp = value
                scope.launch {
                    delay(SHEET_OUT_MS + 60L)
                    openInput("PASSCODE", "再输一次", "", "", true, 4, "passAgain")
                }
            }
            "passAgain" -> {
                closeTx()
                if (value != passTmp) {
                    ui.toast("两次不一致")
                    return
                }
                val old = db().profile.pass
                val oldOn = db().profile.passOn
                val enable = passAfterEnable
                db().profile.pass = hash(value)
                if (enable) db().profile.passOn = true
                if (save()) {
                    passTmp = ""
                    passAfterEnable = false
                    ui.haptic("success")
                    ui.toast(if (enable) "口令已开启" else "口令已修改")
                } else {
                    db().profile.pass = old
                    db().profile.passOn = oldOn
                    ui.toast("保存失败，请重试")
                }
            }
            else -> closeTx()
        }
    }

    // 进入主界面后补一次待跳转；外部软件返回时由 ON_START 恢复流程。
    LaunchedEffect(Unit) {
        delay(16)
        enter.animateTo(1f, animationSpec = sheetInSpec())
        delay(SHEET_IN_MS + 20L)
        resumePendingJump()
    }
    DisposableEffect(lifecycleOwner) {
        val observer = LifecycleEventObserver { _, event ->
            if (event == Lifecycle.Event.ON_START) {
                AppState.clearSkipRelock()
                resumePendingJump()
            }
        }
        lifecycleOwner.lifecycle.addObserver(observer)
        onDispose { lifecycleOwner.lifecycle.removeObserver(observer) }
    }

    // 对应鸿蒙 onBackPress：弹层 → addSite → tx → web → 非 home 回首页。
    // 网页上叠着记录半窗时，返回键先关半窗，再处理网页历史。
    BackHandler(
        enabled = webOpen || addSiteOpen || txOpen || ov.isNotEmpty() || tab != "home"
    ) {
        when {
            ov.isNotEmpty() -> closeOv()
            addSiteOpen -> closeAddSite()
            txOpen -> closeTx()
            webOpen -> closeWeb()
            tab != "home" -> {
                tab = "home"
            }
        }
    }

    BoxWithConstraints(Modifier.fillMaxSize()) {
        val dockWidth = minOf(360.dp, maxWidth - 40.dp)

        // 主界面容器不再整体 imePadding：键盘弹出时 Dock 留在屏幕底部（被输入法覆盖），不跟着上移。
        // 需要避让键盘的页面（日志页搜索框）自行加 imePadding；弹层/网页由各自内部处理 IME insets。
        Box(
            modifier = Modifier
                .fillMaxSize()
                .graphicsLayer {
                    alpha = enter.value
                    val s = 0.985f + 0.015f * enter.value
                    scaleX = s
                    scaleY = s
                }
        ) {
            // 内容画布铺到屏幕顶边与底边（Dock 悬浮在其上），各页自己按 statusBarTop() / navBarBottom() 留出空间。
            val pageModifier = Modifier.fillMaxSize()
            // 只有无弹层/网页遮挡时日志页才随键盘收底，避免弹层输入时背景页面在遮罩下跳动。
            val logImeClear = ov.isEmpty() && !txOpen && !addSiteOpen && !webOpen
            Crossfade(targetState = tab, animationSpec = tween(220), label = "tabPage") { current ->
                when (current) {
                    "home" -> Box(modifier = pageModifier) {
                        HomeScreen(
                            onRecord = {
                                ui.vibrate(14)
                                openOv("record")
                            },
                            onGrowth = { openOv("growth") },
                            onGallery = { openOv("gallery") },
                            onDestinations = { openOv("destinations") },
                            onChallenges = { openOv("challenges") },
                            onAch = { openOv("achievements") }
                        )
                    }

                    "log" -> Box(modifier = if (logImeClear) pageModifier.imePadding() else pageModifier) {
                        LogScreen(
                            onOpenPass = { id -> openResult(id, "review", false, 0) },
                            onOpenDay = { k ->
                                dayKeyStr = k
                                openOv("day")
                            },
                            onDelete = { id -> openConfirm("删除这条记录？", "", "删除", "del", id) },
                            onEditEntry = { id -> openRecEdit(id) },
                            onReport = { openOv("report") }
                        )
                    }

                    "sites" -> Box(modifier = pageModifier) {
                        SitesScreen(
                            onOpenSite = { site, title, sub -> openSiteWithApp(site, title, sub) },
                            onLaunchApp = { site -> launchSiteApp(site) },
                            onOpenTrash = { openOv("trash") },
                            onAddSite = {
                                editSiteKey = ""
                                openAddSite()
                            },
                            onEditSite = { site ->
                                if (site.isNotEmpty()) {
                                    editSiteKey = site
                                    openAddSite()
                                }
                            }
                        )
                    }

                    else -> Box(modifier = pageModifier) {
                        MeScreen(
                            onEditName = {
                                openInput(
                                    "CALLSIGN", "怎么称呼你？", "", db().profile.name,
                                    false, 8, "name"
                                )
                            },
                            onEditAge = {
                                val a = db().profile.age
                                openInput(
                                    "AGE", "年龄", "", if (a > 0) a.toString() else "",
                                    true, 3, "age"
                                )
                            },
                            onEditGender = {
                                openInput(
                                    "GENDER", "性别", "男 / 女 / 其他 / 保密", db().profile.gender,
                                    false, 6, "gender"
                                )
                            },
                            onData = { openOv("data") },
                            onDisclaimer = {
                                openText("18+ · NOT MEDICAL", "免责声明", DISCLAIMER, "我知道了")
                            },
                            onSkins = { openOv("skins") },
                            onPrivacy = { openOv("privacy") }
                        )
                    }
                }
            }

            Dock(
                tab = tab,
                onTab = { name ->
                    if (name != tab) {
                        tab = name
                    }
                },
                width = dockWidth,
                modifier = Modifier
                    .align(Alignment.BottomCenter)
                    .navigationBarsPadding()
                    .padding(bottom = 20.dp)
            )
        }

        // ---- 主弹层（网页打开时叠在网页上方，否则 zIndex 40）----
        if (ov.isNotEmpty()) {
            SheetLayer(inAnim = ovIn, onDismiss = { closeOv() }, z = if (webOpen) 60f else 40f) { maxH ->
                when (ov) {
                    "record" -> RecordSheet(
                        maxH = maxH,
                        initSite = recInitSite,
                        initDur = recInitDur,
                        initUrl = recInitUrl,
                        fixedDur = recFixedDur,
                        editEntryId = recEditId,
                        onClose = { closeOv() },
                        onSaved = { idx, lit, dust ->
                            // 网页快捷起飞保存成功后，退出网页时不再询问「鹿了没」。
                            if (recFromWeb) webRecorded = true
                            if (recEditId.isNotEmpty()) {
                                closeOv()
                                ui.haptic("success")
                                ui.toast("已保存")
                            } else {
                                val list = db().entries
                                if (idx < 0 || idx >= list.size) {
                                    closeOv()
                                } else {
                                    openResult(list[idx].id, "new", lit, dust)
                                }
                            }
                        },
                        onAddSite = {
                            editSiteKey = ""
                            openAddSite()
                        }
                    )

                    "trip" -> TripSheet(
                        maxH = maxH,
                        site = tripSite,
                        ms = tripMs,
                        onNo = {
                            closeOv()
                        },
                        onYes = {
                            val site = tripSite
                            val pageUrl = tripUrl
                            val stay = tripMs
                            swapOv("record") {
                                tripSite = ""
                                tripUrl = ""
                                recInitSite = site
                                recInitUrl = pageUrl
                                recInitDur = stay.toInt()
                                recEditId = ""
                                recFixedDur = true
                                recFromWeb = false
                            }
                        }
                    )

                    "trash" -> TrashSheet(maxH = maxH, onClose = { closeOv() })
                    "growth" -> GrowthSheet(maxH = maxH, onClose = { closeOv() })
                    "gallery" -> GallerySheet(
                        maxH = maxH,
                        onClose = { closeOv() },
                        onOpenEntry = { id ->
                            openResult(id, "review", false, 0)
                        }
                    )
                    "destinations" -> DestinationsSheet(
                        maxH = maxH,
                        onClose = { closeOv() },
                        onOpenEntry = { id ->
                            openResult(id, "review", false, 0)
                        }
                    )
                    "challenges" -> ChallengesSheet(maxH = maxH, onClose = { closeOv() })
                    "result" -> ResultSheet(
                        maxH = maxH,
                        entryId = resId,
                        mode = resMode,
                        lit = resLit,
                        dust = resDust,
                        onClose = { closeOv() },
                        onSource = {
                            openText("REFERENCE · 娱乐参考", "每周频率参考依据", FREQ_REF_SOURCE, "知道了")
                        }
                    )
                    "day" -> DaySheet(
                        maxH = maxH,
                        dayKeyStr = dayKeyStr,
                        onClose = { closeOv() },
                        onOpenEntry = { id ->
                            if (findEntryIndex(id) >= 0) openResult(id, "review", false, 0)
                        }
                    )
                    "skins" -> SkinsSheet(
                        maxH = maxH,
                        onClose = { closeOv() },
                        onBuy = { id, name, _ -> openConfirm("换上 $name？", "", "兑换并换上", "buy", id) }
                    )
                    "data" -> DataSheet(
                        maxH = maxH,
                        onClose = { closeOv() },
                        onExport = { openExport() },
                        onExportFile = { exportToFile() },
                        onImportFile = { importFromFile() },
                        onRestoreAuto = { restoreAutoBackup() },
                        onWipe = { openConfirm("清空全部记录？", "", "全部清空", "wipe", "") }
                    )
                    "privacy" -> PrivacySheet(
                        maxH = maxH,
                        onClose = { closeOv() },
                        onChangePass = {
                            passAfterEnable = false
                            if (db().profile.pass.isEmpty()) {
                                openInput("PASSCODE", "设一个口令", "4 位数字", "", true, 4, "passNew")
                            } else {
                                openInput("PASSCODE", "输入当前口令", "", "", true, 4, "passOld")
                            }
                        },
                        onEnablePass = {
                            passAfterEnable = true
                            openInput("PASSCODE", "设一个口令", "开启后每次打开都要验证", "", true, 4, "passNew")
                        }
                    )
                    "achievements" -> AchievementsSheet(maxH = maxH, onClose = { closeOv() })
                    "report" -> ReportSheet(
                        maxH = maxH,
                        onClose = { closeOv() },
                        onSource = {
                            openText("REFERENCE · 娱乐估算", "每周同龄参考依据", FREQUENCY_SOURCE, "知道了")
                        }
                    )
                }
            }
        }

        // ---- 文本 / 确认 / 输入 / 导出弹层（对应鸿蒙 textLayer，zIndex 50）----
        if (txOpen) {
            SheetLayer(inAnim = txIn, onDismiss = { closeTx() }, z = 50f) { maxH ->
                TextSheet(maxH = maxH, cfg = txCfg, onOk = { v -> onTxOk(v) }, onClose = { closeTx() })
            }
        }

        // ---- 添加 / 编辑路线（自带 zIndex 55）----
        if (addSiteOpen) {
            AddSiteSheet(
                editSite = editSiteKey,
                inAnim = addSiteIn,
                onClose = { closeAddSite() },
                onSaved = { site, _ ->
                    if (editSiteKey.isNotEmpty() && site != editSiteKey) {
                        // 编辑后网址变化时，待预填的路线引用同步到新地址。
                        if (recInitSite == editSiteKey) recInitSite = site
                        if (tripSite == editSiteKey) tripSite = site
                    }
                }
            )
        }

        // ---- 应用内网页层（zIndex 55，记录半窗可叠在其上）----
        if (webOpen) {
            WebLayer(
                url = webUrl,
                title = webTitle,
                sub = webSub,
                inAnim = webIn,
                onClose = { closeWeb() },
                onQuick = { pageUrl ->
                    if (pageUrl.isNotEmpty()) webCurUrl = pageUrl
                    quickRecordFromWeb()
                },
                onUrl = { u -> webCurUrl = u },
                onLoaded = { webLoaded = true },
                backEnabled = ov.isEmpty() && !txOpen && !addSiteOpen
            )
        }
    }
}
