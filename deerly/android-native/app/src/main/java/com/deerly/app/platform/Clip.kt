package com.deerly.app.platform

import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context

/** 系统剪贴板读写（对应鸿蒙 pasteboard）。 */
object Clip {
    fun get(context: Context): String {
        return try {
            val cm = context.getSystemService(Context.CLIPBOARD_SERVICE) as? ClipboardManager ?: return ""
            val clip = cm.primaryClip ?: return ""
            if (clip.itemCount == 0) return ""
            clip.getItemAt(0).coerceToText(context)?.toString() ?: ""
        } catch (_: Throwable) {
            ""
        }
    }

    fun set(context: Context, text: String): Boolean {
        return try {
            val cm = context.getSystemService(Context.CLIPBOARD_SERVICE) as? ClipboardManager ?: return false
            cm.setPrimaryClip(ClipData.newPlainText("deerly", text))
            true
        } catch (_: Throwable) {
            false
        }
    }
}
