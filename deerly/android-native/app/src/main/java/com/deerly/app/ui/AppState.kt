package com.deerly.app.ui

/** 跨界面共享的轻量运行态标记。 */
object AppState {
    /**
     * 应用内主动拉起外部软件 / 系统选择器 / 选图期间置位，避免 Activity onStop 把界面切回锁屏。
     * 用带有效期的标记兜底：某些跳转会先回 ON_START 再触发 ON_STOP，
     * 仅在 ON_START 里清布尔会让这次跳转被误判成「退到后台」。
     */
    var skipRelock: Boolean = false
    var skipRelockUntil: Long = 0L

    fun suppressRelock(durationMs: Long = 15_000L) {
        skipRelock = true
        skipRelockUntil = System.currentTimeMillis() + durationMs
    }

    fun shouldSkipRelock(): Boolean =
        skipRelock || System.currentTimeMillis() < skipRelockUntil

    fun clearSkipRelock() {
        skipRelock = false
        // 保留时间窗，避免跳转过程中 ON_START / ON_STOP 乱序导致误锁。
    }
}
