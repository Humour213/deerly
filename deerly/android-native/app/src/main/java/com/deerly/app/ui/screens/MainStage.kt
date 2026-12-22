package com.deerly.app.ui.screens

import androidx.activity.compose.BackHandler
import androidx.compose.animation.Crossfade
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.tween
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.statusBarsPadding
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
import com.deerly.app.data.Entry
import com.deerly.app.data.FREQUENCY_SOURCE
import com.deerly.app.data.FREQ_REF_SOURCE
import com.deerly.app.data.GATES
import com.deerly.app.data.SEATS
import com.deerly.app.data.db
import com.deerly.app.data.destFor
import com.deerly.app.data.encodeDb
import com.deerly.app.data.findEntryIndex
import com.deerly.app.data.flightDays
import com.deerly.app.data.hash
import com.deerly.app.data.infiniteDust
import com.deerly.app.data.pick
import com.deerly.app.data.save
import com.deerly.app.data.siteAppId
import com.deerly.app.data.siteAppName
import com.deerly.app.data.siteLabel
import com.deerly.app.data.skinById
import com.deerly.app.platform.AppLaunch
import com.deerly.app.platform.Clip
import com.deerly.app.platform.Imgs
import com.deerly.app.platform.LocalUi
import com.deerly.app.ui.AppState
import com.deerly.app.ui.components.Dock
import com.deerly.app.ui.components.SheetLayer
import com.deerly.app.ui.sheets.AchievementsSheet
import com.deerly.app.ui.sheets.AddSiteSheet
import com.deerly.app.ui.sheets.ChallengesSheet
import com.deerly.app.ui.sheets.DaySheet
import com.deerly.app.ui.sheets.DestinationsSheet
import com.deerly.app.ui.sheets.GallerySheet
import com.deerly.app.ui.sheets.GrowthSheet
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
import kotlin.math.max
import kotlin.math.min
import kotlin.math.roundToInt

private val EaseSlide = CubicBezierEasing(0.22f, 0.9f, 0.28f, 1f)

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

    // ---- 文本弹层状态（对应鸿蒙 tx*）----
    var txOpen by remember { mutableStateOf(false) }
    var txIn by remember { mutableStateOf(false) }
    var txToken by remember { mutableStateOf(0) }
    var txCfg by remember { mutableStateOf(TxConfig()) }
    var txAction by remember { mutableStateOf("none") }
    var txArg by remember { mutableStateOf("") }
    var passTmp by remember { mutableStateOf("") }

    // ---- 结果 / 日历 / 路线 / 网页状态 ----
    var resId by remember { mutableStateOf("") }
    var resMode by remember { mutableStateOf("new") }
    var resLit by remember { mutableStateOf(false) }
    var resDust by remember { mutableStateOf(0) }
    var dayKeyStr by remember { mutableStateOf("") }
    var addSiteOpen by remember { mutableStateOf(false) }
    var editSiteKey by remember { mutableStateOf("") }
    var webOpen by remember { mutableStateOf(false) }
    var webIn by remember { mutableStateOf(false) }
    var webUrl by remember { mutableStateOf("") }
    var webTitle by remember { mutableStateOf("") }
    var webSub by remember { mutableStateOf("") }
    var webSite by remember { mutableStateOf("") }
    var webAt by remember { mutableStateOf(0L) }
    var tripSite by remember { mutableStateOf("") }
    var tripMs by remember { mutableStateOf(0L) }
    var pendingJumpSite by remember { mutableStateOf("") }
    var pendingJumpAt by remember { mutableStateOf(0L) }

    fun closeOv() {
        if (ov.isEmpty()) return
        val t = ovToken
        ovIn = false
        scope.launch {
            delay(220)
            if (ovToken == t) {
                ov = ""
                recInitSite = ""
                recInitDur = 0
            }
        }
    }

    fun closeOvNow() {
        ovToken++
        ovIn = false
        ov = ""
        recInitSite = ""
        recInitDur = 0
    }

    fun openOv(name: String) {
        ovToken++
        if (name == "record") {
            recInitSite = ""
            recInitDur = 0
        }
        ov = name
        ovIn = false
        scope.launch {
            delay(16)
            ovIn = true
        }
    }

    fun closeTx() {
        if (!txOpen) return
        val t = txToken
        txIn = false
        scope.launch {
            delay(220)
            if (txToken == t) {
                txOpen = false
            }
        }
    }

    fun closeTxNow() {
        txToken++
        txIn = false
        txOpen = false
    }

    fun openTx(cfg: TxConfig, action: String = "none", arg: String = "") {
        txToken++
        txCfg = cfg
        txAction = action
        txArg = arg
        txOpen = true
        txIn = false
        scope.launch {
            delay(16)
            txIn = true
        }
    }

    fun openText(kicker: String, title: String, body: String, okLabel: String) {
        openTx(TxConfig(kicker = kicker, title = title, body = body, okLabel = okLabel))
    }

    fun openConfirm(title: String, msg: String, okLabel: String, action: String, arg: String) {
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

    fun openResult(id: String, mode: String, lit: Boolean, dust: Int) {
        resId = id
        resMode = mode
        resLit = lit
        resDust = dust
        openOv("result")
    }

    fun openWeb(url: String, title: String, sub: String) {
        webUrl = url
        webTitle = title
        webSub = sub
        webSite = url.replace(Regex("^https?://"), "").split("/")[0]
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
        AppState.skipRelock = true
        val ok = AppLaunch.launch(ctx, appId)
        if (ok) {
            pendingJumpSite = site
            pendingJumpAt = System.currentTimeMillis()
            ui.toast("先打开${siteAppName(site).ifEmpty { "跳转软件" }}，返回后继续打开网站")
        } else {
            AppState.skipRelock = false
            ui.toast("没有找到这个软件，直接打开网站")
            openWeb("https://$site", title, sub)
        }
    }

    fun launchSiteApp(site: String) {
        val appId = siteAppId(site)
        if (appId.isEmpty()) return
        AppState.skipRelock = true
        if (!AppLaunch.launch(ctx, appId)) {
            AppState.skipRelock = false
            ui.toast("没有找到这个软件")
        }
    }

    fun closeWeb() {
        if (!webOpen) return
        val site = webSite
        val ms = if (webAt > 0) maxOf(0L, System.currentTimeMillis() - webAt) else 0L
        webSite = ""
        webAt = 0
        webIn = false
        scope.launch {
            delay(200)
            webOpen = false
            webUrl = ""
            if (site.isNotEmpty()) {
                tripSite = site
                tripMs = ms
                openOv("trip")
            }
        }
    }

    fun quickRecordFromWeb() {
        if (!webOpen || webSite.isEmpty()) return
        val now = System.currentTimeMillis()
        val ms = if (webAt > 0) maxOf(0L, now - webAt) else 0L
        val site = webSite
        val before = flightDays()
        val dur = maxOf(1, minOf(60, (ms / 60000.0).roundToInt()))
        val entry = Entry(
            id = "e$now${(Math.random() * 1000).toInt()}",
            ts = now,
            dur = dur,
            mood = 4,
            tags = mutableListOf(),
            note = "",
            site = site,
            dest = destFor(site, webTitle.ifEmpty { site }),
            gate = pick(GATES),
            seat = pick(SEATS),
            hideTime = false,
            img = ""
        )
        db().entries.add(entry)
        val lit = flightDays() > before
        db().stardust += 10
        save()
        ui.vibrate(18)
        webSite = ""
        webAt = 0
        webIn = false
        val id = entry.id
        scope.launch {
            delay(200)
            webOpen = false
            webUrl = ""
            tripSite = ""
            openResult(id, "new", lit, 10)
            ui.toast("已快捷记录这次起飞")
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
                if (di >= 0) Imgs.drop(db().entries[di].img)
                if (di >= 0) db().entries.removeAt(di)
                save()
                closeTx()
                ui.toast("已删除")
            }
            "wipe" -> {
                for (i in db().entries.indices) Imgs.drop(db().entries[i].img)
                db().entries.clear()
                db().stardust = 0
                db().fortuneDate = ""
                db().fortuneIdx = -1
                save()
                closeTx()
                ui.toast("已清空")
            }
            "buy" -> {
                val s = skinById(arg)
                if (infiniteDust() || db().stardust >= s.price) {
                    if (!infiniteDust()) db().stardust -= s.price.toLong()
                    if (!db().owned.contains(s.id)) db().owned.add(s.id)
                    db().skin = s.id
                    save()
                    ui.toast(if (infiniteDust()) "已换上 ${s.name} · 无限星尘" else "已换上 ${s.name}")
                }
                closeTx()
            }
            "name" -> {
                db().profile.name = value.ifEmpty { "机长" }
                save()
                closeTx()
                ui.toast("已更新昵称")
            }
            "age" -> {
                if (value.isEmpty()) {
                    db().profile.age = 0
                    save()
                    closeTx()
                    ui.toast("已清除年龄")
                    return
                }
                val n = value.toIntOrNull()
                if (n == null || n < 18 || n > 99) {
                    ui.toast("请输入 18–99 的年龄")
                    return
                }
                db().profile.age = n
                save()
                closeTx()
                ui.toast("已更新年龄")
            }
            "gender" -> {
                if (value.isNotEmpty() && value !in listOf("男", "女", "其他", "保密")) {
                    ui.toast("可填：男 / 女 / 其他 / 保密")
                    return
                }
                db().profile.gender = value
                save()
                closeTx()
                ui.toast(if (value.isNotEmpty()) "已更新性别" else "已清除性别")
            }
            "passOld" -> {
                closeTxNow()
                if (hash(value) != db().profile.pass) {
                    ui.toast("当前口令不对")
                    return
                }
                scope.launch {
                    delay(140)
                    openInput("PASSCODE", "设一个新口令", "", "", true, 4, "passNew")
                }
            }
            "passNew" -> {
                closeTxNow()
                if (!Regex("^\\d{4}$").matches(value)) {
                    ui.toast("口令须为 4 位数字")
                    return
                }
                passTmp = value
                scope.launch {
                    delay(140)
                    openInput("PASSCODE", "再输一次", "", "", true, 4, "passAgain")
                }
            }
            "passAgain" -> {
                closeTx()
                if (value != passTmp) {
                    ui.toast("两次不一致")
                    return
                }
                db().profile.pass = hash(value)
                save()
                passTmp = ""
                ui.toast("口令已修改")
            }
            else -> closeTx()
        }
    }

    // 进入主界面后补一次待跳转；外部软件返回时由 ON_START 恢复流程。
    LaunchedEffect(Unit) {
        delay(16)
        enter.animateTo(1f, animationSpec = tween(360, easing = EaseSlide))
        delay(380)
        resumePendingJump()
    }
    DisposableEffect(lifecycleOwner) {
        val observer = LifecycleEventObserver { _, event ->
            if (event == Lifecycle.Event.ON_START) {
                AppState.skipRelock = false
                resumePendingJump()
            }
        }
        lifecycleOwner.lifecycle.addObserver(observer)
        onDispose { lifecycleOwner.lifecycle.removeObserver(observer) }
    }

    // 对应鸿蒙 onBackPress：web → addSite → tx → ov → 非 home 回首页。
    // WebLayer 内部另有 BackHandler 处理 WebView.goBack()，其注册更晚因而优先。
    BackHandler(
        enabled = webOpen || addSiteOpen || txOpen || ov.isNotEmpty() || tab != "home"
    ) {
        when {
            webOpen -> closeWeb()
            addSiteOpen -> {
                addSiteOpen = false
                editSiteKey = ""
            }
            txOpen -> closeTx()
            ov.isNotEmpty() -> closeOv()
            tab != "home" -> {
                tab = "home"
                ui.vibrate(10)
            }
        }
    }

    BoxWithConstraints(Modifier.fillMaxSize()) {
        val dockWidth = minOf(360.dp, maxWidth - 40.dp)

        Box(
            modifier = Modifier
                .fillMaxSize()
                .statusBarsPadding()
                .navigationBarsPadding()
                .imePadding()
                .graphicsLayer {
                    alpha = enter.value
                    val s = 0.985f + 0.015f * enter.value
                    scaleX = s
                    scaleY = s
                }
        ) {
            val pageModifier = Modifier.fillMaxSize().padding(bottom = 88.dp)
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

                    "log" -> Box(modifier = pageModifier) {
                        LogScreen(
                            onOpenPass = { id -> openResult(id, "review", false, 0) },
                            onOpenDay = { k ->
                                dayKeyStr = k
                                openOv("day")
                            },
                            onDelete = { id -> openConfirm("删除这条记录？", "", "删除", "del", id) },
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
                                addSiteOpen = true
                            },
                            onEditSite = { site ->
                                if (site.isNotEmpty()) {
                                    editSiteKey = site
                                    addSiteOpen = true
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
                            onChangePass = {
                                openInput("PASSCODE", "输入当前口令", "", "", true, 4, "passOld")
                            },
                            onExport = { openExport() },
                            onDisclaimer = {
                                openText("18+ · NOT MEDICAL", "免责声明", DISCLAIMER, "我知道了")
                            },
                            onWipe = { openConfirm("清空全部记录？", "", "全部清空", "wipe", "") },
                            onSkins = { openOv("skins") }
                        )
                    }
                }
            }

            Dock(
                tab = tab,
                onTab = { name ->
                    if (name != tab) {
                        tab = name
                        ui.vibrate(10)
                    }
                },
                width = dockWidth,
                modifier = Modifier
                    .align(Alignment.BottomCenter)
                    .padding(bottom = 20.dp)
            )
        }

        // ---- 主弹层（对应鸿蒙 sheetLayer，zIndex 40）----
        if (ov.isNotEmpty()) {
            SheetLayer(inAnim = ovIn, onDismiss = { closeOv() }, z = 40f) { maxH ->
                when (ov) {
                    "record" -> RecordSheet(
                        maxH = maxH,
                        initSite = recInitSite,
                        initDur = recInitDur,
                        onClose = { closeOv() },
                        onSaved = { idx, lit, dust ->
                            val list = db().entries
                            if (idx < 0 || idx >= list.size) {
                                closeOv()
                            } else {
                                openResult(list[idx].id, "new", lit, dust)
                            }
                        },
                        onAddSite = {
                            editSiteKey = ""
                            addSiteOpen = true
                        }
                    )

                    "trip" -> TripSheet(
                        maxH = maxH,
                        site = tripSite,
                        ms = tripMs,
                        onNo = {
                            tripSite = ""
                            closeOv()
                        },
                        onYes = {
                            val site = tripSite
                            val stay = tripMs
                            tripSite = ""
                            ovToken++
                            recInitSite = site
                            recInitDur = stay.toInt()
                            ov = "record"
                            ovIn = true
                        }
                    )

                    "trash" -> TrashSheet(maxH = maxH, onClose = { closeOv() })
                    "growth" -> GrowthSheet(maxH = maxH, onClose = { closeOv() })
                    "gallery" -> GallerySheet(
                        maxH = maxH,
                        onClose = { closeOv() },
                        onOpenEntry = { id ->
                            closeOvNow()
                            openResult(id, "review", false, 0)
                        }
                    )
                    "destinations" -> DestinationsSheet(
                        maxH = maxH,
                        onClose = { closeOv() },
                        onOpenEntry = { id ->
                            closeOvNow()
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
                onClose = {
                    addSiteOpen = false
                    editSiteKey = ""
                }
            )
        }
    }

    // ---- 应用内网页层（覆盖所有弹层，zIndex 55）----
    if (webOpen) {
        WebLayer(
            url = webUrl,
            title = webTitle,
            sub = webSub,
            inAnim = webIn,
            onClose = { closeWeb() },
            onQuick = { quickRecordFromWeb() }
        )
    }
}
