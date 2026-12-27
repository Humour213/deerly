package com.deerly.app.platform

import android.content.ContentValues
import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.media.MediaScannerConnection
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import android.util.LruCache
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.asImageBitmap
import java.io.File
import java.io.FileOutputStream

/** 本地记录图片：导入到 filesDir/imgs、删除、按需采样解码。 */
object Imgs {
    /** 已解码图片的内存缓存：同一张图在日志 / 相册 / 登机牌间复用，避免重复同步解码。 */
    private val cache = LruCache<String, ImageBitmap>(16)

    fun importUri(context: Context, uri: Uri): String? {
        return try {
            val dir = File(context.filesDir, "imgs").apply { if (!exists()) mkdirs() }
            val dest = File(dir, "img_${System.currentTimeMillis()}.jpg")
            val input = context.contentResolver.openInputStream(uri) ?: return null
            input.use { i -> dest.outputStream().use { o -> i.copyTo(o) } }
            dest.absolutePath
        } catch (_: Throwable) {
            null
        }
    }

    fun drop(path: String?) {
        if (path.isNullOrEmpty()) return
        val prefix = "$path@"
        for (key in cache.snapshot().keys) {
            if (key.startsWith(prefix)) cache.remove(key)
        }
        try {
            File(path).delete()
        } catch (_: Throwable) {
        }
    }

    fun decode(path: String?, reqSize: Int = 1024): ImageBitmap? {
        if (path.isNullOrEmpty()) return null
        val key = "$path@$reqSize"
        cache.get(key)?.let { return it }
        return try {
            if (!File(path).exists()) return null
            val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
            BitmapFactory.decodeFile(path, bounds)
            var sample = 1
            val maxDim = maxOf(bounds.outWidth, bounds.outHeight)
            while (reqSize > 0 && maxDim / sample > reqSize) sample *= 2
            val opts = BitmapFactory.Options().apply { inSampleSize = sample }
            val bmp = BitmapFactory.decodeFile(path, opts)?.asImageBitmap() ?: return null
            cache.put(key, bmp)
            bmp
        } catch (_: Throwable) {
            null
        }
    }

    /** 把登机牌 PNG 保存到系统相册（API 29+ 免权限；API 26–28 需 WRITE_EXTERNAL_STORAGE）。 */
    fun saveToGallery(context: Context, bitmap: Bitmap): Boolean {
        return try {
            val name = "deerly-${System.currentTimeMillis()}.png"
            if (Build.VERSION.SDK_INT >= 29) {
                val values = ContentValues().apply {
                    put(MediaStore.Images.Media.DISPLAY_NAME, name)
                    put(MediaStore.Images.Media.MIME_TYPE, "image/png")
                    put(MediaStore.Images.Media.RELATIVE_PATH, Environment.DIRECTORY_PICTURES + "/Deerly")
                    put(MediaStore.Images.Media.IS_PENDING, 1)
                }
                val resolver = context.contentResolver
                val uri = resolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, values) ?: return false
                try {
                    val ok = resolver.openOutputStream(uri)?.use { out ->
                        bitmap.compress(Bitmap.CompressFormat.PNG, 100, out)
                    } ?: false
                    if (!ok) {
                        resolver.delete(uri, null, null)
                        return false
                    }
                    values.clear()
                    values.put(MediaStore.Images.Media.IS_PENDING, 0)
                    resolver.update(uri, values, null, null)
                    true
                } catch (_: Throwable) {
                    try {
                        resolver.delete(uri, null, null)
                    } catch (_: Throwable) {
                    }
                    false
                }
            } else {
                @Suppress("DEPRECATION")
                val dir = File(
                    Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_PICTURES),
                    "Deerly"
                )
                if (!dir.exists() && !dir.mkdirs()) return false
                val file = File(dir, name)
                FileOutputStream(file).use { out ->
                    if (!bitmap.compress(Bitmap.CompressFormat.PNG, 100, out)) return false
                }
                try {
                    MediaScannerConnection.scanFile(context, arrayOf(file.absolutePath), arrayOf("image/png"), null)
                } catch (_: Throwable) {
                }
                true
            }
        } catch (_: Throwable) {
            false
        }
    }
}
