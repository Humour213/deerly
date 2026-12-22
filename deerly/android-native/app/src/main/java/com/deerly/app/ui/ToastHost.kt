package com.deerly.app.ui

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue

/** 全局轻提示状态：UiFeedback.toast 写入，ToastLayer 负责展示与自动消失。 */
class ToastHost {
    var msg by mutableStateOf<String?>(null)
        private set
    var seq by mutableIntStateOf(0)
        private set

    fun show(m: String) {
        msg = m
        seq++
    }

    fun clear() {
        msg = null
    }
}
