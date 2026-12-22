package com.deerly.app.platform

import android.graphics.BitmapFactory
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.asImageBitmap
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import java.net.HttpURLConnection
import java.net.URL

/** 路线网站 favicon：内存缓存 + 简单 http 拉取（失败则回退首字母）。 */
object Favicons {
    private val cache = LinkedHashMap<String, ImageBitmap>()
    private val failed = HashSet<String>()

    fun cached(site: String): ImageBitmap? = synchronized(cache) { cache[site] }

    fun isFailed(site: String): Boolean = synchronized(failed) { failed.contains(site) }

    suspend fun load(site: String): ImageBitmap? = withContext(Dispatchers.IO) {
        if (site.isEmpty()) return@withContext null
        synchronized(cache) { cache[site] }?.let { return@withContext it }
        if (synchronized(failed) { failed.contains(site) }) return@withContext null
        val bmp = try {
            val url = URL("https://$site/favicon.ico")
            val conn = (url.openConnection() as HttpURLConnection).apply {
                connectTimeout = 4000
                readTimeout = 4000
                instanceFollowRedirects = true
                setRequestProperty("User-Agent", "Mozilla/5.0 Deerly/2.0")
            }
            try {
                if (conn.responseCode !in 200..299) {
                    null
                } else {
                    val bytes = conn.inputStream.use { input ->
                        val out = java.io.ByteArrayOutputStream()
                        val buf = ByteArray(8192)
                        var total = 0
                        while (true) {
                            val n = input.read(buf)
                            if (n <= 0) break
                            total += n
                            if (total > 400_000) break
                            out.write(buf, 0, n)
                        }
                        out.toByteArray()
                    }
                    val b = BitmapFactory.decodeByteArray(bytes, 0, bytes.size)
                    b?.asImageBitmap()
                }
            } finally {
                try {
                    conn.disconnect()
                } catch (_: Throwable) {
                }
            }
        } catch (_: Throwable) {
            null
        }
        if (bmp != null) {
            synchronized(cache) {
                if (cache.size > 160) {
                    val it = cache.keys.iterator()
                    if (it.hasNext()) {
                        it.next()
                        it.remove()
                    }
                }
                cache[site] = bmp
            }
        } else {
            synchronized(failed) { failed.add(site) }
        }
        bmp
    }
}
