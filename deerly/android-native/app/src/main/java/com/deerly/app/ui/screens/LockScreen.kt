package com.deerly.app.ui.screens

import android.content.Context
import android.content.ContextWrapper
import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.fragment.app.FragmentActivity
import com.deerly.app.data.db
import com.deerly.app.data.hash
import com.deerly.app.platform.Bio
import com.deerly.app.platform.LocalUi
import com.deerly.app.ui.components.CalcKey
import com.deerly.app.ui.components.DeerMark
import com.deerly.app.ui.components.FingerprintIcon
import com.deerly.app.ui.components.PinDots
import com.deerly.app.ui.components.PinPad
import com.deerly.app.ui.theme.DeerColors
import com.deerly.app.ui.theme.accentColor
import com.deerly.app.ui.uiRev
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlin.math.abs
import kotlin.math.floor

private val EaseSlide = CubicBezierEasing(0.22f, 0.9f, 0.28f, 1f)

private val CALC_ROWS: List<List<String>> = listOf(
    listOf("C", "⌫", "%", "÷"),
    listOf("7", "8", "9", "×"),
    listOf("4", "5", "6", "−"),
    listOf("1", "2", "3", "+")
)

private fun calcKind(k: String): String = when {
    k == "C" || k == "⌫" || k == "%" -> "fn"
    k == "=" -> "eq"
    k == "÷" || k == "×" || k == "−" || k == "+" -> "op"
    else -> "num"
}

private tailrec fun Context.findFragmentActivity(): FragmentActivity? = when (this) {
    is FragmentActivity -> this
    is ContextWrapper -> baseContext.findFragmentActivity()
    else -> null
}

/** 递归下降求值，与鸿蒙 LockView.ets / Web 版的计算器保持一致。 */
private fun compute(src: String): Double {
    val s = src
    var i = 0
    fun num(): Double {
        val st = i
        var dot = false
        while (i < s.length) {
            val c = s[i]
            if (c in '0'..'9') {
                i++
            } else if (c == '.' && !dot) {
                dot = true
                i++
            } else {
                break
            }
        }
        return if (i > st) s.substring(st, i).toDoubleOrNull() ?: Double.NaN else Double.NaN
    }
    fun factor(): Double {
        var sign = 1.0
        while (i < s.length && (s[i] == '+' || s[i] == '−')) {
            if (s[i] == '−') sign = -sign
            i++
        }
        var v = num()
        if (v.isNaN()) return Double.NaN
        if (i < s.length && s[i] == '%') {
            i++
            v /= 100.0
        }
        return sign * v
    }
    fun term(): Double {
        var v = factor()
        while (i < s.length && (s[i] == '×' || s[i] == '÷')) {
            val o = s[i]
            i++
            val r = factor()
            v = if (o == '×') v * r else v / r
        }
        return v
    }
    fun expr(): Double {
        var v = term()
        while (i < s.length && (s[i] == '+' || s[i] == '−')) {
            val o = s[i]
            i++
            val r = term()
            v = if (o == '+') v + r else v - r
        }
        return v
    }
    val out = expr()
    return if (i == s.length) out else Double.NaN
}

private fun fmtNum(v: Double): String {
    if (v == 0.0) return "0"
    if (v.isFinite() && abs(v) < 1e15 && v == floor(v)) return v.toLong().toString()
    return v.toString()
}

@Composable
fun LockScreen(onUnlock: () -> Unit) {
    val ui = LocalUi.current
    val ctx = LocalContext.current
    val activity = remember(ctx) { ctx.findFragmentActivity() }
    @Suppress("UNUSED_VARIABLE")
    val rev = uiRev // 订阅数据修订号，save() 后重组
    val scope = rememberCoroutineScope()
    val bioAvailable = remember { Bio.available(ctx) }

    var mode by remember {
        mutableStateOf(
            when {
                db().profile.bio && bioAvailable -> "bio"
                db().profile.shell -> "calc"
                else -> "pin"
            }
        )
    }
    var expr by remember { mutableStateOf("") }
    var pin by remember { mutableStateOf("") }
    var pinError by remember { mutableStateOf(false) }
    var unlocking by remember { mutableStateOf(false) }
    var bioHint by remember { mutableStateOf("轻触验证指纹或人脸") }
    var bioBusy by remember { mutableStateOf(false) }
    var justEq by remember { mutableStateOf(false) }
    var fails by remember { mutableIntStateOf(0) }

    fun finishUnlock() {
        if (unlocking) return
        unlocking = true
    }

    fun toPass() {
        bioBusy = false
        expr = ""
        pin = ""
        pinError = false
        mode = if (db().profile.shell) "calc" else "pin"
    }

    fun startBio() {
        if (bioBusy || unlocking) return
        bioBusy = true
        bioHint = "正在等待验证…"
        val act = activity
        if (act == null) {
            bioBusy = false
            bioHint = "验证未通过，轻触重试或使用口令解锁"
            return
        }
        Bio.authenticate(act) { ok, reason ->
            bioBusy = false
            if (ok) {
                ui.beep("star")
                ui.vibrate(12)
                finishUnlock()
                return@authenticate
            }
            when (reason) {
                "cancel" -> bioHint = "轻触重试，或使用口令解锁"
                "unavailable" -> {
                    ui.toast("当前设备未录入指纹或人脸")
                    toPass()
                }
                "locked" -> {
                    bioHint = "尝试次数过多，请稍后再试或使用口令"
                    ui.toast("指纹/人脸已暂时锁定")
                }
                else -> bioHint = "验证未通过，轻触重试或使用口令解锁"
            }
        }
    }

    fun submit() {
        var e = expr.trim()
        if (e.isEmpty() || e == "错误") return
        e = e.replace(Regex("[÷×−+.]+$"), "")
        if (e.isEmpty() || e == "−") {
            expr = ""
            justEq = false
            return
        }
        if (Regex("^\\d{4}$").matches(e) && db().profile.pass.isNotEmpty()) {
            if (hash(e) == db().profile.pass) {
                expr = ""
                justEq = false
                fails = 0
                ui.beep("star")
                finishUnlock()
                return
            }
            fails++
            if (fails >= 5) {
                fails = 0
                ui.toast("口令不对")
            }
        }
        if (!Regex("^[0-9+−×÷.%\\s]+$").matches(e)) {
            expr = "错误"
            justEq = false
            return
        }
        var v = compute(e)
        if (!v.isFinite()) {
            expr = "错误"
            justEq = false
            return
        }
        v = Math.round(v * 1e8) / 1e8
        expr = fmtNum(v)
        justEq = true
    }

    fun press(k: String) {
        val ops = "÷×−+"
        if (k == "C") {
            expr = ""
            justEq = false
            ui.vibrate(12)
            return
        }
        if (k == "⌫") {
            expr = if (expr == "错误") "" else expr.dropLast(1)
            justEq = false
            ui.vibrate(12)
            return
        }
        if (k == "=") {
            ui.vibrate(18)
            submit()
            return
        }
        if (expr == "错误") {
            expr = ""
            justEq = false
        }
        if (justEq) {
            justEq = false
            if (!ops.contains(k)) expr = ""
        }
        val last = expr.lastOrNull()?.toString() ?: ""
        if (ops.contains(k)) {
            if (expr.isEmpty()) {
                if (k == "−") {
                    expr = "−"
                    ui.vibrate(10)
                } else {
                    ui.vibrate(6)
                }
                return
            }
            if (ops.contains(last)) {
                expr = expr.dropLast(1) + k
                ui.vibrate(10)
                return
            }
            if (last == ".") expr = expr.dropLast(1)
            expr += k
            ui.vibrate(10)
            return
        }
        if (k == "%") {
            if (expr.isEmpty() || ops.contains(last) || last == "%" || last == ".") {
                ui.vibrate(6)
                return
            }
            expr += "%"
            ui.vibrate(10)
            return
        }
        val tail = expr.split(Regex("[÷×−+]")).last()
        if (k == ".") {
            if (last == "%" || tail.contains('.')) {
                ui.vibrate(6)
                return
            }
            expr += if (tail.isEmpty()) "0." else "."
            ui.vibrate(10)
            return
        }
        if (last == "%") {
            ui.vibrate(6)
            return
        }
        if (tail == "0" && expr.length >= 4) {
            expr = expr.dropLast(1) + k
        } else if (expr.length < 24) {
            expr += k
        }
        ui.vibrate(10)
    }

    fun pinKey(k: String) {
        if (pinError) {
            pinError = false
            pin = ""
        }
        if (k == "⌫") {
            pin = pin.dropLast(1)
            return
        }
        if (pin.length >= 4) return
        pin += k
        ui.vibrate(12)
        if (pin.length == 4) {
            val v = pin
            if (hash(v) == db().profile.pass) {
                scope.launch {
                    delay(120)
                    finishUnlock()
                }
                ui.beep("star")
            } else {
                ui.vibrate(70)
                ui.toast("口令不对")
                pinError = true
                scope.launch {
                    delay(380)
                    if (pinError) {
                        pinError = false
                        pin = ""
                    }
                }
            }
        }
    }

    LaunchedEffect(Unit) {
        if (mode == "bio") {
            delay(320)
            if (mode == "bio" && !unlocking) startBio()
        }
    }

    LaunchedEffect(unlocking) {
        if (unlocking) {
            delay(300)
            onUnlock()
        }
    }

    val lockAlpha by animateFloatAsState(
        targetValue = if (unlocking) 0f else 1f,
        animationSpec = tween(300, easing = EaseSlide),
        label = "lockAlpha"
    )
    val lockScale by animateFloatAsState(
        targetValue = if (unlocking) 0.96f else 1f,
        animationSpec = tween(300, easing = EaseSlide),
        label = "lockScale"
    )

    Box(
        modifier = Modifier
            .fillMaxSize()
            .statusBarsPadding()
            .navigationBarsPadding()
            .imePadding()
            .graphicsLayer {
                alpha = lockAlpha
                scaleX = lockScale
                scaleY = lockScale
            }
    ) {
        when (mode) {
            "bio" -> BioMode(
                name = db().profile.name,
                bioHint = bioHint,
                onBioTap = { startBio() },
                onPassTap = { toPass() }
            )

            "calc" -> CalcMode(expr = expr, onKey = { press(it) })
            else -> PinMode(
                name = db().profile.name,
                pin = pin,
                pinError = pinError,
                onKey = { pinKey(it) }
            )
        }
    }
}

@Composable
private fun CalcMode(expr: String, onKey: (String) -> Unit) {
    Box(modifier = Modifier.fillMaxSize(), contentAlignment = Alignment.TopCenter) {
        Column(
            modifier = Modifier
                .fillMaxHeight()
                .widthIn(max = 480.dp)
                .fillMaxWidth()
                .padding(start = 14.dp, end = 14.dp, top = 14.dp, bottom = 12.dp)
        ) {
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .weight(1f)
                    .padding(start = 14.dp, end = 14.dp, bottom = 16.dp),
                verticalArrangement = Arrangement.Bottom,
                horizontalAlignment = Alignment.End
            ) {
                Text(
                    text = expr.ifEmpty { "0" },
                    color = Color.White,
                    fontSize = 62.sp,
                    fontWeight = FontWeight.Light,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis,
                    textAlign = TextAlign.End,
                    letterSpacing = (-1).sp,
                    modifier = Modifier.fillMaxWidth()
                )
                Text(
                    text = "DEC-4A · 计算器",
                    color = DeerColors.Txt3,
                    fontSize = 9.sp,
                    letterSpacing = 1.8.sp,
                    modifier = Modifier.padding(top = 14.dp)
                )
            }
            BoxWithConstraints(modifier = Modifier.fillMaxWidth()) {
                val ks = (maxWidth - 36.dp) / 4
                Column(
                    modifier = Modifier.fillMaxWidth(),
                    verticalArrangement = Arrangement.spacedBy(12.dp)
                ) {
                    for (row in CALC_ROWS) {
                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalArrangement = Arrangement.spacedBy(12.dp)
                        ) {
                            for (k in row) {
                                CalcKey(k = k, sz = ks, kind = calcKind(k), onTap = { onKey(k) })
                            }
                        }
                    }
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.spacedBy(12.dp)
                    ) {
                        CalcKey(k = "0", pill = true, sz = ks, kind = "num", onTap = { onKey("0") })
                        CalcKey(k = ".", sz = ks, kind = "num", onTap = { onKey(".") })
                        CalcKey(k = "=", sz = ks, kind = "eq", onTap = { onKey("=") })
                    }
                }
            }
        }
    }
}

@Composable
private fun BioMode(name: String, bioHint: String, onBioTap: () -> Unit, onPassTap: () -> Unit) {
    Box(modifier = Modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
        Column(
            modifier = Modifier
                .fillMaxHeight()
                .widthIn(max = 480.dp)
                .fillMaxWidth()
                .padding(start = 26.dp, end = 26.dp, top = 30.dp, bottom = 30.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.Center
        ) {
            DeerMark(sz = 62.dp, radius = 18.dp, fs = 34.sp, bottom = 16.dp)
            Text(
                text = "欢迎回来，${name.ifEmpty { "机长" }}",
                fontSize = 12.5.sp,
                color = DeerColors.Txt2,
                letterSpacing = 0.25.sp,
                modifier = Modifier.padding(bottom = 4.dp)
            )
            Text(
                text = "今天，鹿了吗？",
                fontSize = 30.sp,
                fontWeight = FontWeight.ExtraBold,
                color = Color.White,
                letterSpacing = (-0.9).sp,
                modifier = Modifier.padding(bottom = 30.dp)
            )
            val circle = CircleShape
            Box(
                modifier = Modifier
                    .size(92.dp)
                    .shadow(
                        26.dp, circle, clip = false,
                        ambientColor = accentColor(0.55f),
                        spotColor = accentColor(0.55f)
                    )
                    .clip(circle)
                    .background(
                        Brush.linearGradient(
                            listOf(accentColor(0.42f), accentColor(0.14f)),
                            start = Offset.Zero,
                            end = Offset.Infinite
                        ),
                        circle
                    )
                    .border(1.dp, accentColor(0.55f), circle)
                    .clickable(
                        interactionSource = remember { MutableInteractionSource() },
                        indication = null,
                        onClick = onBioTap
                    ),
                contentAlignment = Alignment.Center
            ) {
                FingerprintIcon(Color.White, 46.dp)
            }
            Text(
                text = bioHint,
                fontSize = 12.5.sp,
                color = DeerColors.Txt2,
                textAlign = TextAlign.Center,
                modifier = Modifier.padding(top = 20.dp)
            )
            val pill = RoundedCornerShape(999.dp)
            Box(
                modifier = Modifier
                    .padding(top = 22.dp)
                    .clip(pill)
                    .background(Color.White.copy(alpha = 0.07f))
                    .border(1.dp, Color.White.copy(alpha = 0.10f), pill)
                    .clickable(
                        interactionSource = remember { MutableInteractionSource() },
                        indication = null,
                        onClick = onPassTap
                    )
                    .padding(horizontal = 22.dp, vertical = 11.dp)
            ) {
                Text(
                    text = "使用口令解锁",
                    fontSize = 13.sp,
                    fontWeight = FontWeight.Medium,
                    color = DeerColors.Txt2
                )
            }
        }
    }
}

@Composable
private fun PinMode(name: String, pin: String, pinError: Boolean, onKey: (String) -> Unit) {
    Box(modifier = Modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
        Column(
            modifier = Modifier
                .fillMaxHeight()
                .widthIn(max = 480.dp)
                .fillMaxWidth()
                .padding(start = 26.dp, end = 26.dp, top = 30.dp, bottom = 30.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.Center
        ) {
            DeerMark(sz = 62.dp, radius = 18.dp, fs = 34.sp, bottom = 16.dp)
            Text(
                text = "欢迎回来，${name.ifEmpty { "机长" }}",
                fontSize = 12.5.sp,
                color = DeerColors.Txt2,
                letterSpacing = 0.25.sp,
                modifier = Modifier.padding(bottom = 4.dp)
            )
            Text(
                text = "今天，鹿了吗？",
                fontSize = 30.sp,
                fontWeight = FontWeight.ExtraBold,
                color = Color.White,
                letterSpacing = (-0.9).sp,
                modifier = Modifier.padding(bottom = 22.dp)
            )
            PinDots(count = pin.length, error = pinError)
            BoxWithConstraints(modifier = Modifier.fillMaxWidth(), contentAlignment = Alignment.Center) {
                val padW = maxWidth.coerceIn(200.dp, 252.dp)
                PinPad(padW = padW, onKey = onKey)
            }
        }
    }
}
