package com.deerly.app.ui.components

import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.TweenSpec
import androidx.compose.animation.core.tween

/**
 * 全应用统一的弹窗 / 半窗滑动曲率（对齐 iOS 半窗的 cubic-bezier(0.32, 0.72, 0, 1)）：
 * 起步轻盈、快速滑入后缓缓停稳，收回时同一条曲线更短更快。
 * 底部半窗、确认 / 输入弹层、添加路线半窗、应用内网页层与成就顶部弹窗全部共用这里。
 */
val SheetSlideCurve = CubicBezierEasing(0.32f, 0.72f, 0f, 1f)

/** 弹窗进入时长（毫秒）。 */
const val SHEET_IN_MS = 360

/** 弹窗收回时长（毫秒）。 */
const val SHEET_OUT_MS = 240

/** 统一的弹窗进入动画规格（滑动 / 淡入 / 缩放共用）。 */
fun <T> sheetInSpec(): TweenSpec<T> = tween(SHEET_IN_MS, easing = SheetSlideCurve)

/** 统一的弹窗收回动画规格。 */
fun <T> sheetOutSpec(): TweenSpec<T> = tween(SHEET_OUT_MS, easing = SheetSlideCurve)
