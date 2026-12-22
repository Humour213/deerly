package com.deerly.app.data

import android.content.Context

/** Android 层持久化：把 Data.kt 的 JSON 写入 SharedPreferences（对应鸿蒙 Preferences('deerly')）。 */
object DeerStore {
    private const val PREFS = "deerly_native"
    private const val KEY_DB = "db"

    fun init(context: Context, onSaved: () -> Unit = {}) {
        val app = context.applicationContext
        val sp = app.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        initFromJson(sp.getString(KEY_DB, null))
        persist = { json ->
            sp.edit().putString(KEY_DB, json).apply()
            onSaved()
        }
    }
}
