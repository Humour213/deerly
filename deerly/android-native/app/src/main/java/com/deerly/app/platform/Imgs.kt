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
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.asImageBitmap
import java.io.File
import java.io.FileOutputStream

/** 本地记录图片：导入到 filesDir/imgs、删除、按需采样解码。 */
object Imgs {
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
        try {
            File(path).delete()
        } catch (_: Throwable) {
        }
    }

    fun decode(path: String?, reqSize: Int = 1024): ImageBitmap? {
        if (path.isNullOrEmpty()) return null
        return try {
            if (!File(path).exists()) return null
            val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
            BitmapFactory.decodeFile(path, bounds)
            var sample = 1
            val maxDim = maxOf(bounds.outWidth, bounds.outHeight)
            while (reqSize > 0 && maxDim / sample > reqSize) sample *= 2
            val opts = BitmapFactory.Options().apply { inSampleSize = sample }
            BitmapFactory.decodeFile(path, opts)?.asImageBitmap()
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
