package com.deerly.app

import android.graphics.Color as AndroidColor
import android.os.Bundle
import androidx.activity.SystemBarStyle
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.LifecycleEventObserver
import androidx.lifecycle.compose.LocalLifecycleOwner
import com.deerly.app.ui.AppState
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.fragment.app.FragmentActivity
import com.deerly.app.data.DeerStore
import com.deerly.app.data.db
import com.deerly.app.platform.LocalUi
import com.deerly.app.platform.UiFeedback
import com.deerly.app.ui.ToastHost
import com.deerly.app.ui.components.DeerBg
import com.deerly.app.ui.components.DeerMark
import com.deerly.app.ui.components.ToastLayer
import com.deerly.app.ui.screens.LockScreen
import com.deerly.app.ui.screens.OnboardScreen
import com.deerly.app.ui.syncRev
import com.deerly.app.ui.theme.DeerColors
import com.deerly.app.ui.uiRev

class MainActivity : FragmentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge(
            statusBarStyle = SystemBarStyle.dark(AndroidColor.TRANSPARENT),
            navigationBarStyle = SystemBarStyle.dark(AndroidColor.TRANSPARENT)
        )
        // 启动时恢复本地数据；每次 save() 落盘后同步 Compose 修订号
        DeerStore.init(this) { syncRev() }
        val toast = ToastHost()
        val ui = UiFeedback(this) { msg -> toast.show(msg) }
        setContent {
            CompositionLocalProvider(LocalUi provides ui) {
                DeerlyApp(toast)
            }
        }
    }
}

@Composable
fun DeerlyApp(toast: ToastHost) {
    @Suppress("UNUSED_VARIABLE")
    val rev = uiRev // 订阅数据修订号
    var stage by remember { mutableStateOf(if (db().onboarded) "lock" else "onboard") }

    // 退到后台再回来时重新上锁（对齐鸿蒙 Index.ets onPageHide 的行为）
    val lifecycleOwner = LocalLifecycleOwner.current
    DisposableEffect(lifecycleOwner) {
        val observer = LifecycleEventObserver { _, event ->
            if (event == Lifecycle.Event.ON_STOP && stage == "main" && !AppState.skipRelock) {
                stage = "lock"
            }
        }
        lifecycleOwner.lifecycle.addObserver(observer)
        onDispose { lifecycleOwner.lifecycle.removeObserver(observer) }
    }

    DeerBg {
        when (stage) {
            "onboard" -> OnboardScreen(onDone = { stage = "main" })
            "lock" -> LockScreen(onUnlock = { stage = "main" })
            else -> MainPlaceholder()
        }
        ToastLayer(toast)
    }
}

/** 主框架占位：下一阶段替换为 Dock + 首页 / 日志 / 路线 / 我的。 */
@Composable
private fun MainPlaceholder() {
    Column(
        modifier = Modifier
            .fillMaxSize()
            .navigationBarsPadding()
            .padding(24.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.Center
    ) {
        DeerMark(sz = 62.dp, radius = 18.dp, fs = 34.sp)
        Text(
            text = "今天，鹿了吗？",
            color = Color.White,
            fontSize = 26.sp,
            fontWeight = FontWeight.ExtraBold,
            letterSpacing = (-0.65).sp,
            textAlign = TextAlign.Center,
            modifier = Modifier.padding(top = 18.dp)
        )
        Text(
            text = "主界面 · 下一步实现",
            color = DeerColors.Txt2,
            fontSize = 12.5.sp,
            modifier = Modifier.padding(top = 8.dp)
        )
    }
}
