package com.deerly.app.ui.screens

import androidx.compose.animation.Crossfade
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.tween
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.deerly.app.platform.LocalUi
import com.deerly.app.ui.components.Dock
import com.deerly.app.ui.theme.DeerColors
import com.deerly.app.ui.uiRev
import kotlinx.coroutines.delay

private val EaseSlide = CubicBezierEasing(0.22f, 0.9f, 0.28f, 1f)

/** 主框架：四页签 + 底部悬浮 Dock，对应鸿蒙 Index.ets 的 mainUi()。 */
@Composable
fun MainStage() {
    val ui = LocalUi.current
    @Suppress("UNUSED_VARIABLE")
    val rev = uiRev
    var tab by remember { mutableStateOf("home") }
    val enter = remember { Animatable(0f) }

    LaunchedEffect(Unit) {
        delay(16)
        enter.animateTo(1f, animationSpec = tween(360, easing = EaseSlide))
    }

    BoxWithConstraints(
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
                            ui.toast("记录面板下一步接入")
                        },
                        onGrowth = { ui.toast("鹿角成长下一步接入") },
                        onGallery = { ui.toast("鹿相册下一步接入") },
                        onDestinations = { ui.toast("目的地收集下一步接入") },
                        onChallenges = { ui.toast("每周挑战下一步接入") },
                        onAch = { ui.toast("成就下一步接入") }
                    )
                }

                "log" -> StagePlaceholder("日志", "下一步实现：日历、搜索与周报", pageModifier)
                "sites" -> StagePlaceholder("路线", "下一步实现：排行、编辑与回收站", pageModifier)
                else -> StagePlaceholder("我的", "下一步实现：资料、涂装与设置", pageModifier)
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
            width = minOf(360.dp, maxWidth - 40.dp),
            modifier = Modifier
                .align(Alignment.BottomCenter)
                .padding(bottom = 20.dp)
        )
    }
}

@Composable
private fun StagePlaceholder(title: String, sub: String, modifier: Modifier) {
    Box(modifier = modifier, contentAlignment = Alignment.Center) {
        Column(horizontalAlignment = Alignment.CenterHorizontally) {
            Text(
                text = title,
                color = androidx.compose.ui.graphics.Color.White,
                fontSize = 22.sp,
                fontWeight = FontWeight.ExtraBold,
                letterSpacing = (-0.5).sp
            )
            Text(
                text = sub,
                color = DeerColors.Txt2,
                fontSize = 12.5.sp,
                textAlign = TextAlign.Center,
                modifier = Modifier.padding(top = 8.dp, start = 24.dp, end = 24.dp)
            )
        }
    }
}
