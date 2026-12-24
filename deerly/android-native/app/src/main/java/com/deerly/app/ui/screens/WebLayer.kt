package com.deerly.app.ui.screens

import com.deerly.app.ui.theme.DeerColors

import android.content.Intent
import android.graphics.Color as AndroidColor
import android.net.Uri
import android.webkit.WebResourceRequest
import android.webkit.WebView
import android.webkit.WebViewClient
import androidx.activity.compose.BackHandler
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.viewinterop.AndroidView
import androidx.compose.ui.zIndex
import com.deerly.app.ui.AppState
import com.deerly.app.ui.components.DeerBg
import com.deerly.app.ui.components.MiniIcon
import com.deerly.app.ui.theme.accentColor
import com.deerly.app.ui.theme.accentSoftColor

private val EaseSlide = CubicBezierEasing(0.22f, 0.9f, 0.28f, 1f)
private val EaseIn = CubicBezierEasing(0.42f, 0f, 1f, 1f)
private val EaseOut = CubicBezierEasing(0.0f, 0.0f, 0.58f, 1.0f)

/** 应用内网页层（对应鸿蒙 Index.ets webLayer）。 */
@Composable
fun WebLayer(
    url: String,
    title: String,
    sub: String,
    inAnim: Boolean,
    onClose: () -> Unit,
    onQuick: () -> Unit,
    backEnabled: Boolean = true
) {
    val p = remember { Animatable(0f) }
    LaunchedEffect(inAnim) {
        if (inAnim) {
            p.animateTo(1f, tween(260, easing = EaseSlide))
        } else {
            p.animateTo(0f, tween(200, easing = EaseIn))
        }
    }
    var web by remember { mutableStateOf<WebView?>(null) }
    DisposableEffect(Unit) {
        onDispose {
            try {
                web?.destroy()
            } catch (_: Throwable) {
            }
            web = null
        }
    }
    // 半窗叠在网页上时把返回键让给上层弹层。
    BackHandler(enabled = backEnabled) {
        val w = web
        if (w != null && w.canGoBack()) w.goBack() else onClose()
    }

    DeerBg(
        modifier = Modifier
            .zIndex(55f)
            .graphicsLayer {
                alpha = p.value
                translationY = (1f - p.value) * 30.dp.toPx()
            }
    ) {
        Column(
            modifier = Modifier
                .fillMaxSize()
                .statusBarsPadding()
                .navigationBarsPadding()
        ) {
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .height(54.dp)
                    .padding(horizontal = 14.dp),
                verticalAlignment = Alignment.CenterVertically
            ) {
                val closeShape = CircleShape
                val closeInteraction = remember { MutableInteractionSource() }
                val closePressed by closeInteraction.collectIsPressedAsState()
                val closeScale by animateFloatAsState(
                    targetValue = if (closePressed) 0.88f else 1f,
                    animationSpec = tween(120, easing = EaseOut),
                    label = "webCloseScale"
                )
                Box(
                    modifier = Modifier
                        .size(34.dp)
                        .graphicsLayer {
                            scaleX = closeScale
                            scaleY = closeScale
                        }
                        .clip(closeShape)
                        .background(DeerColors.overlay(0.12f), closeShape)
                        .border(1.dp, DeerColors.overlay(0.10f), closeShape)
                        .clickable(
                            interactionSource = closeInteraction,
                            indication = null
                        ) { onClose() },
                    contentAlignment = Alignment.Center
                ) {
                    MiniIcon("xmark", DeerColors.White, 16.dp)
                }
                Column(
                    modifier = Modifier
                        .weight(1f)
                        .padding(horizontal = 10.dp)
                ) {
                    Text(
                        text = title,
                        color = DeerColors.White,
                        fontSize = 14.sp,
                        fontWeight = FontWeight.Medium,
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis
                    )
                    if (sub.isNotEmpty() && sub != title) {
                        Text(
                            text = sub,
                            color = DeerColors.overlay(0.66f),
                            fontSize = 10.5.sp,
                            maxLines = 1,
                            overflow = TextOverflow.Ellipsis,
                            modifier = Modifier.padding(top = 1.dp)
                        )
                    }
                }
                val quickInteraction = remember { MutableInteractionSource() }
                val quickPressed by quickInteraction.collectIsPressedAsState()
                val quickScale by animateFloatAsState(
                    targetValue = if (quickPressed) 0.92f else 1f,
                    animationSpec = tween(120, easing = EaseOut),
                    label = "webQuickScale"
                )
                Box(
                    modifier = Modifier
                        .size(36.dp)
                        .graphicsLayer {
                            scaleX = quickScale
                            scaleY = quickScale
                        }
                        .shadow(
                            14.dp, CircleShape, clip = false,
                            ambientColor = accentColor(0.5f),
                            spotColor = accentColor(0.5f)
                        )
                        .clip(CircleShape)
                        .background(
                            Brush.linearGradient(listOf(accentSoftColor(), accentColor()))
                        )
                        .clickable(
                            interactionSource = quickInteraction,
                            indication = null
                        ) { onQuick() },
                    contentAlignment = Alignment.Center
                ) {
                    MiniIcon("plane", Color.White, 17.dp)
                }
            }
            AndroidView(
                factory = { ctx ->
                    WebView(ctx).apply {
                        settings.javaScriptEnabled = true
                        settings.domStorageEnabled = true
                        setBackgroundColor(AndroidColor.BLACK)
                        webViewClient = object : WebViewClient() {
                            override fun shouldOverrideUrlLoading(
                                view: WebView?,
                                request: WebResourceRequest?
                            ): Boolean {
                                val raw = request?.url?.toString() ?: return false
                                // 应用内网页里点开 VPN / 外部软件的 scheme 链接时，
                                // 属于应用内主动跳转，返回时不应重新验证口令。
                                if (raw.startsWith("http://", true) ||
                                    raw.startsWith("https://", true)
                                ) return false
                                AppState.suppressRelock()
                                return try {
                                    val intent = Intent(Intent.ACTION_VIEW, Uri.parse(raw))
                                        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                                    ctx.startActivity(intent)
                                    true
                                } catch (_: Throwable) {
                                    AppState.clearSkipRelock()
                                    false
                                }
                            }
                        }
                        loadUrl(url)
                        web = this
                    }
                },
                modifier = Modifier
                    .weight(1f)
                    .fillMaxWidth()
                    .clip(RoundedCornerShape(topStart = 18.dp, topEnd = 18.dp))
                    .background(Color.Black)
            )
        }
    }
}
