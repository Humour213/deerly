package com.deerly.app

import android.graphics.Color as AndroidColor
import android.os.Bundle
import androidx.activity.SystemBarStyle
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.material3.LocalTextStyle
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.fragment.app.FragmentActivity
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.LifecycleEventObserver
import androidx.lifecycle.compose.LocalLifecycleOwner
import com.deerly.app.data.DeerStore
import com.deerly.app.data.db
import com.deerly.app.data.lockEnabled
import com.deerly.app.data.setSystemDark
import com.deerly.app.platform.LocalUi
import com.deerly.app.platform.UiFeedback
import com.deerly.app.ui.AppState
import com.deerly.app.ui.ToastHost
import com.deerly.app.ui.components.AchBannerHost
import com.deerly.app.ui.components.DeerBg
import com.deerly.app.ui.components.ToastLayer
import com.deerly.app.ui.screens.LockScreen
import com.deerly.app.ui.screens.MainStage
import com.deerly.app.ui.screens.OnboardScreen
import com.deerly.app.ui.syncRev
import com.deerly.app.ui.theme.AppFont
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
            CompositionLocalProvider(
                LocalUi provides ui,
                LocalTextStyle provides LocalTextStyle.current.copy(fontFamily = AppFont)
            ) {
                DeerlyApp(toast)
            }
        }
    }
}

@Composable
fun DeerlyApp(toast: ToastHost) {
    @Suppress("UNUSED_VARIABLE")
    val rev = uiRev // 订阅数据修订号
    var stage by remember { mutableStateOf(if (db().onboarded) (if (lockEnabled()) "lock" else "main") else "onboard") }

    // 跟随系统显示模式：把系统深浅色同步进数据层，auto 模式下据此切换白天 / 黑夜。
    val sysDark = isSystemInDarkTheme()
    LaunchedEffect(sysDark) { setSystemDark(sysDark) }

    // 退到后台再回来时重新上锁（对齐鸿蒙 Index.ets onPageHide 的行为）；关闭口令后不再上锁。
    val lifecycleOwner = LocalLifecycleOwner.current
    DisposableEffect(lifecycleOwner) {
        val observer = LifecycleEventObserver { _, event ->
            if (event == Lifecycle.Event.ON_STOP && stage == "main" && !AppState.shouldSkipRelock() && lockEnabled()) {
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
            else -> MainStage()
        }
        ToastLayer(toast)
        AchBannerHost()
    }
}
