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
