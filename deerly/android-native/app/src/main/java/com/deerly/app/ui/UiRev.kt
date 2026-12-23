package com.deerly.app.ui

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.setValue
import com.deerly.app.data.rev as dataRev
import com.deerly.app.ui.theme.syncDayMode

/**
 * Compose 刷新信号：Data.kt 里的 store 是普通全局对象，不是 State。
 * 每次 save() 落盘后由 Android 持久化层调用 syncRev()，让界面读到新的修订号并重组。
 */
var uiRev by mutableIntStateOf(0)
    private set

fun syncRev() {
    syncDayMode()
    uiRev = dataRev
}
