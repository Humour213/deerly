package com.deerly.app.data

import android.content.Context
import com.deerly.app.platform.Backup

/** Android 层持久化：把 Data.kt 的 JSON 写入 SharedPreferences（对应鸿蒙 Preferences('deerly')）。 */
object DeerStore {
    private const val PREFS = "deerly_native"
    private const val KEY_DB = "db"

    fun init(context: Context, onSaved: () -> Unit = {}) {
        val app = context.applicationContext
        val sp = app.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        initFromJson(sp.getString(KEY_DB, null))
        // 读档后先同步一次界面状态（白天/黑夜模式镜像 dayMode 等），
        // 否则冷启动时 store.day 已是白天、dayMode 仍是默认的 false，卡片等令牌会停在夜间深色。
        onSaved()
        persist = { json ->
            // commit() 同步落盘，返回真实写入结果；失败时不能提示保存成功。
            val ok = sp.edit().putString(KEY_DB, json).commit()
            if (ok) {
                // 落盘成功后自动写一份本机备份（滚动两代），换机/误删时可从文件或自动备份恢复。
                Backup.writeAutoBackup(app, json)
            }
            onSaved()
            ok
        }
    }
}
