package com.deerly.app.ui.screens

import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Lock
import androidx.compose.material.icons.filled.Person
import androidx.compose.material.icons.filled.Star
import androidx.compose.material3.Icon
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
import androidx.compose.ui.focus.FocusRequester
import androidx.compose.ui.focus.focusRequester
import androidx.compose.ui.focus.onFocusChanged
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.deerly.app.data.db
import com.deerly.app.data.hash
import com.deerly.app.data.save
import com.deerly.app.platform.LocalUi
import com.deerly.app.ui.components.AmberBtn
import com.deerly.app.ui.components.DeerMark
import com.deerly.app.ui.components.PinDots
import com.deerly.app.ui.components.PinPad
import com.deerly.app.ui.theme.AppFont
import com.deerly.app.ui.theme.DeerColors
import com.deerly.app.ui.theme.accentColor
import com.deerly.app.ui.theme.accentInkColor
import com.deerly.app.ui.theme.rgbaColor
import com.deerly.app.ui.uiRev
import kotlinx.coroutines.coroutineScope
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch

private val EaseSoft = CubicBezierEasing(0.2f, 0.8f, 0.2f, 1f)
private val EaseBorder = CubicBezierEasing(0f, 0f, 0.58f, 1f)

@Composable
fun OnboardScreen(onDone: () -> Unit) {
    val ui = LocalUi.current
    val scope = rememberCoroutineScope()
    @Suppress("UNUSED_VARIABLE")
    val rev = uiRev // 订阅数据修订号，save() 后重组
    var step by remember { mutableIntStateOf(1) }
    var buf by remember { mutableStateOf("") }
    var first by remember { mutableStateOf("") }
    var name by remember { mutableStateOf("") }
    var pinError by remember { mutableStateOf(false) }
    var showRepeat by remember { mutableStateOf(false) }
    var nameFocus by remember { mutableStateOf(false) }
    val nameFocusRequester = remember { FocusRequester() }
    val scroll = rememberScrollState()

    fun goStep(n: Int) {
        pinError = false
        showRepeat = false
        step = n
    }

    fun finish() {
        val nm = name.trim().take(8)
        db().profile.name = if (nm.isEmpty()) "机长" else nm
        db().onboarded = true
        save()
        ui.beep("star")
        ui.haptic("success")
        onDone()
    }

    fun onKey(k: String) {
        if (k == "⌫") {
            buf = buf.dropLast(1)
            return
        }
        if (buf.length >= 4) return
        buf += k
        ui.vibrate(12)
        if (buf.length == 4) {
            val v = buf
            if (first.isEmpty()) {
                first = v
                scope.launch {
                    delay(180)
                    buf = ""
                    showRepeat = true
                }
            } else if (v == first) {
                db().profile.pass = hash(first)
                save()
                scope.launch {
                    delay(180)
                    buf = ""
                    first = ""
                    goStep(3)
                }
            } else {
                ui.haptic("error")
                pinError = true
                scope.launch {
                    delay(380)
                    first = ""
                    buf = ""
                    pinError = false
                    showRepeat = false
                    ui.toast("两次不一样")
                }
            }
        }
    }

    LaunchedEffect(step) {
        if (step == 3) {
            delay(150)
            try {
                nameFocusRequester.requestFocus()
            } catch (_: Throwable) {
            }
        }
    }

    Box(
        modifier = Modifier
            .fillMaxSize()
            .statusBarsPadding()
            .navigationBarsPadding()
            .imePadding()
    ) {
        Column(
            modifier = Modifier
                .fillMaxSize()
                .verticalScroll(scroll)
                .padding(top = 42.dp, bottom = 30.dp),
            horizontalAlignment = Alignment.CenterHorizontally
        ) {
            val alpha = remember(step) { Animatable(0f) }
            val ty = remember(step) { Animatable(12f) }
            LaunchedEffect(step) {
                delay(if (step == 1) 50L else 30L)
                coroutineScope {
                    launch { alpha.animateTo(1f, animationSpec = tween(450, easing = EaseSoft)) }
                    launch { ty.animateTo(0f, animationSpec = tween(450, easing = EaseSoft)) }
                }
            }
            Column(
                modifier = Modifier
                    .widthIn(max = 480.dp)
                    .fillMaxWidth()
                    .padding(start = 24.dp, end = 24.dp)
                    .graphicsLayer {
                        this.alpha = alpha.value
                        translationY = ty.value.dp.toPx()
                    }
            ) {
                when (step) {
                    1 -> StepOne(onNext = {
                        ui.vibrate(14)
                        goStep(2)
                    })

                    2 -> StepTwo(buf = buf, pinError = pinError, showRepeat = showRepeat, onKey = { onKey(it) })
                    else -> StepThree(
                        name = name,
                        onName = { name = it.take(8) },
                        nameFocus = nameFocus,
                        onFocus = { nameFocus = it },
                        focusRequester = nameFocusRequester,
                        onStart = { finish() }
                    )
                }
            }
        }
    }
}

@Composable
private fun StepOne(onNext: () -> Unit) {
    Column(modifier = Modifier.fillMaxWidth(), horizontalAlignment = Alignment.Start) {
        DeerMark(sz = 74.dp, radius = 20.dp, fs = 40.sp)
        Row(modifier = Modifier.fillMaxWidth().padding(top = 26.dp)) {
            Text(
                text = "鹿了吗",
                fontSize = 60.sp,
                fontWeight = FontWeight.ExtraBold,
                color = DeerColors.White,
                letterSpacing = (-2.7).sp
            )
            Text(
                text = "。",
                fontSize = 60.sp,
                fontWeight = FontWeight.ExtraBold,
                color = accentColor()
            )
        }
        Text(
            text = "DEERLY · PRIVATE FLIGHT LOG",
            fontSize = 10.sp,
            color = DeerColors.Txt2,
            letterSpacing = 2.6.sp,
            modifier = Modifier.padding(bottom = 22.dp)
        )
        Column(
            modifier = Modifier.fillMaxWidth(),
            verticalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            InfoCard("只存本机", Icons.Filled.Lock)
            InfoCard("仅供娱乐", Icons.Filled.Star)
            InfoCard("18 岁以上", Icons.Filled.Person)
        }
        AmberBtn(
            label = "我已满 18 岁，开始使用",
            modifier = Modifier.padding(top = 26.dp),
            onTap = onNext
        )
    }
}

@Composable
private fun InfoCard(text: String, icon: ImageVector) {
    val shape = RoundedCornerShape(20.dp)
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .clip(shape)
            .background(rgbaColor(28, 28, 30, 0.72f))
            .border(1.dp, DeerColors.overlay(0.07f), shape)
            .padding(horizontal = 16.dp, vertical = 14.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(12.dp)
    ) {
        Icon(
            imageVector = icon,
            contentDescription = null,
            tint = accentInkColor(),
            modifier = Modifier.size(18.dp)
        )
        Text(text = text, color = DeerColors.White, fontSize = 14.5.sp, fontWeight = FontWeight.Medium)
    }
}

@Composable
private fun StepTwo(buf: String, pinError: Boolean, showRepeat: Boolean, onKey: (String) -> Unit) {
    Column(modifier = Modifier.fillMaxWidth(), horizontalAlignment = Alignment.CenterHorizontally) {
        DeerMark(sz = 62.dp, radius = 18.dp, fs = 34.sp, bottom = 16.dp)
        Text(
            text = if (showRepeat) "再输一次" else "设一个 4 位口令",
            fontSize = 26.sp,
            fontWeight = FontWeight.ExtraBold,
            color = DeerColors.White,
            letterSpacing = (-0.65).sp,
            textAlign = TextAlign.Center,
            modifier = Modifier.padding(bottom = 8.dp)
        )
        PinDots(count = buf.length, error = pinError)
        BoxWithConstraints(modifier = Modifier.fillMaxWidth(), contentAlignment = Alignment.Center) {
            val padW = maxWidth.coerceIn(200.dp, 252.dp)
            PinPad(padW = padW, onKey = onKey)
        }
    }
}

@Composable
private fun StepThree(
    name: String,
    onName: (String) -> Unit,
    nameFocus: Boolean,
    onFocus: (Boolean) -> Unit,
    focusRequester: FocusRequester,
    onStart: () -> Unit
) {
    val borderColor by animateColorAsState(
        targetValue = if (nameFocus) accentColor(0.65f) else Color.Transparent,
        animationSpec = tween(180, easing = EaseBorder),
        label = "obBorder"
    )
    Column(modifier = Modifier.fillMaxWidth(), horizontalAlignment = Alignment.CenterHorizontally) {
        DeerMark(sz = 62.dp, radius = 18.dp, fs = 34.sp, bottom = 16.dp)
        Text(
            text = "怎么称呼你？",
            fontSize = 26.sp,
            fontWeight = FontWeight.ExtraBold,
            color = DeerColors.White,
            letterSpacing = (-0.65).sp,
            textAlign = TextAlign.Center
        )
        BasicTextField(
            value = name,
            onValueChange = { onName(it) },
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = 24.dp)
                .height(50.dp)
                .focusRequester(focusRequester)
                .onFocusChanged { onFocus(it.isFocused) },
            singleLine = true,
            textStyle = TextStyle(color = DeerColors.White, fontSize = 15.sp, fontFamily = AppFont),
            cursorBrush = SolidColor(accentInkColor()),
            keyboardOptions = KeyboardOptions(imeAction = ImeAction.Done),
            keyboardActions = KeyboardActions(onDone = { onStart() }),
            decorationBox = { inner ->
                Box(
                    modifier = Modifier
                        .fillMaxSize()
                        .clip(RoundedCornerShape(14.dp))
                        .background(DeerColors.InputBg)
                        .border(1.dp, borderColor, RoundedCornerShape(14.dp))
                        .padding(horizontal = 16.dp),
                    contentAlignment = Alignment.CenterStart
                ) {
                    if (name.isEmpty()) {
                        Text(text = "机长", color = DeerColors.Txt3, fontSize = 15.sp)
                    }
                    inner()
                }
            }
        )
        AmberBtn(
            label = "开始使用",
            modifier = Modifier.padding(top = 24.dp),
            onTap = onStart
        )
    }
}
