package com.deerly.app.ui

/** 跨界面共享的轻量运行态标记。 */
object AppState {
    /**
     * 拉起外部软件 / 系统选择器期间置 true，避免 Activity onStop 把界面切回锁屏；
     * 返回应用后恢复原界面继续流程。
     */
    var skipRelock: Boolean = false
}
