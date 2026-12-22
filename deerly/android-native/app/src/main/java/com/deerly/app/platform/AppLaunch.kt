package com.deerly.app.platform

import android.content.Context
import android.content.Intent
import android.net.Uri

data class InstalledApp(val pkg: String, val label: String)

/** 路线「跳转软件」：拉起外部应用 / 枚举已安装的可启动应用。 */
object AppLaunch {
    private val SCHEME = Regex("^[a-z][a-z0-9+.\\-]*://", RegexOption.IGNORE_CASE)

    fun launch(context: Context, raw: String): Boolean {
        val v = raw.trim()
        if (v.isEmpty()) return false
        return try {
            val intent: Intent = (if (SCHEME.containsMatchIn(v)) {
                Intent(Intent.ACTION_VIEW, Uri.parse(v))
            } else {
                context.packageManager.getLaunchIntentForPackage(v)
            }) ?: return false
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            context.startActivity(intent)
            true
        } catch (_: Throwable) {
            false
        }
    }

    fun listLaunchable(context: Context): List<InstalledApp> {
        return try {
            val pm = context.packageManager
            val intent = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
            val list = pm.queryIntentActivities(intent, 0)
            val self = context.packageName
            val seen = HashSet<String>()
            val out = mutableListOf<InstalledApp>()
            for (ri in list) {
                val pkg = ri.activityInfo?.packageName ?: continue
                if (pkg == self || !seen.add(pkg)) continue
                val label = try {
                    ri.loadLabel(pm).toString()
                } catch (_: Throwable) {
                    pkg
                }
                out.add(InstalledApp(pkg, label))
            }
            out.sortedBy { it.label.lowercase() }
        } catch (_: Throwable) {
            emptyList()
        }
    }
}
