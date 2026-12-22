package com.deerly.app.platform

import android.content.Context
import android.net.Uri
import java.io.File

/**
 * 数据备份：自动备份（每次落盘后写本机一份）+ 导出到文件 / 从文件恢复。
 * 对应鸿蒙 Data.ets 的 writeAutoBackup / readAutoBackup 与 DocumentViewPicker 流程。
 */
object Backup {
    private const val AUTO = "deerly_auto_backup.json"
    private const val AUTO_PREV = "deerly_auto_backup_prev.json"

    /** 每次成功落盘后自动写一份，并保留上一份（两代滚动）。 */
    fun writeAutoBackup(context: Context, json: String) {
        try {
            val dir = context.applicationContext.filesDir
            val cur = File(dir, AUTO)
            val prev = File(dir, AUTO_PREV)
            if (cur.exists()) cur.copyTo(prev, overwrite = true)
            cur.writeText(json)
        } catch (_: Throwable) {
        }
    }

    /** 读取最近一次自动备份；不存在或为空时返回 null。 */
    fun readAutoBackup(context: Context): String? {
        return try {
            val f = File(context.applicationContext.filesDir, AUTO)
            if (f.exists() && f.length() > 0) f.readText() else null
        } catch (_: Throwable) {
            null
        }
    }

    /** 读取上一份自动备份（最新一份损坏时的兜底）。 */
    fun readAutoBackupPrev(context: Context): String? {
        return try {
            val f = File(context.applicationContext.filesDir, AUTO_PREV)
            if (f.exists() && f.length() > 0) f.readText() else null
        } catch (_: Throwable) {
            null
        }
    }

    /** 把 JSON 写到用户选择的文档（SAF uri）。 */
    fun writeToUri(context: Context, uri: Uri, text: String): Boolean {
        return try {
            context.contentResolver.openOutputStream(uri, "wt")?.use { out ->
                out.write(text.toByteArray(Charsets.UTF_8))
                out.flush()
            } ?: return false
            true
        } catch (_: Throwable) {
            false
        }
    }

    /** 从用户选择的文档读回 JSON。 */
    fun readFromUri(context: Context, uri: Uri): String? {
        return try {
            context.contentResolver.openInputStream(uri)?.use { it.readBytes().toString(Charsets.UTF_8) }
        } catch (_: Throwable) {
            null
        }
    }
}
