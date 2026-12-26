package com.prismwall.prismwall

import android.app.WallpaperManager
import android.content.ContentValues
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import io.flutter.FlutterInjector
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayInputStream
import java.io.IOException

class MainActivity : FlutterActivity() {
    companion object {
        private const val CHANNEL = "com.prismwall/wallpaper"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "setWallpaper" -> {
                        val bytes = call.argument<ByteArray>("bytes")
                        val homeBytes = call.argument<ByteArray>("homeBytes")
                        val assetPath = call.argument<String>("assetPath")
                        val target = call.argument<String>("target") ?: "both"

                        Thread {
                            try {
                                val manager = WallpaperManager.getInstance(applicationContext)
                                val bitmap = decodeBitmap(bytes, assetPath)
                                    ?: run {
                                        runOnUiThread {
                                            result.error(
                                                "DECODE_FAILED",
                                                "Unable to decode wallpaper image.",
                                                null
                                            )
                                        }
                                        return@Thread
                                    }

                                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                                    when (target) {
                                        "home" -> {
                                            manager.setBitmap(
                                                bitmap,
                                                null,
                                                true,
                                                WallpaperManager.FLAG_SYSTEM
                                            )
                                        }
                                        "lock" -> {
                                            manager.setBitmap(
                                                bitmap,
                                                null,
                                                true,
                                                WallpaperManager.FLAG_LOCK
                                            )
                                        }
                                        else -> {
                                            if (homeBytes != null) {
                                                // Pair mode: sharp on lock, paired blurred/dimmed on home
                                                val homeBitmap = BitmapFactory.decodeByteArray(
                                                    homeBytes,
                                                    0,
                                                    homeBytes.size
                                                ) ?: bitmap
                                                manager.setBitmap(
                                                    bitmap,
                                                    null,
                                                    true,
                                                    WallpaperManager.FLAG_LOCK
                                                )
                                                manager.setBitmap(
                                                    homeBitmap,
                                                    null,
                                                    true,
                                                    WallpaperManager.FLAG_SYSTEM
                                                )
                                                if (homeBitmap !== bitmap) {
                                                    homeBitmap.recycle()
                                                }
                                            } else {
                                                manager.setBitmap(
                                                    bitmap,
                                                    null,
                                                    true,
                                                    WallpaperManager.FLAG_SYSTEM or WallpaperManager.FLAG_LOCK
                                                )
                                            }
                                        }
                                    }
                                } else {
                                    manager.setBitmap(bitmap)
                                }

                                bitmap.recycle()
                                runOnUiThread { result.success(true) }
                            } catch (e: IOException) {
                                runOnUiThread {
                                    result.error("WALLPAPER_IO", e.message, null)
                                }
                            } catch (e: SecurityException) {
                                runOnUiThread {
                                    result.error("WALLPAPER_PERMISSION", e.message, null)
                                }
                            } catch (e: Exception) {
                                runOnUiThread {
                                    result.error("WALLPAPER_ERROR", e.message, null)
                                }
                            }
                        }.start()
                    }

                    "saveToGallery" -> {
                        val bytes = call.argument<ByteArray>("bytes")
                        val fileName = call.argument<String>("fileName") ?: "prismwall_${System.currentTimeMillis()}.png"
                        if (bytes == null || bytes.isEmpty()) {
                            result.error("INVALID_BYTES", "No image bytes provided.", null)
                            return@setMethodCallHandler
                        }

                        Thread {
                            try {
                                val saved = saveImageToGallery(bytes, fileName)
                                runOnUiThread { result.success(saved) }
                            } catch (e: Exception) {
                                runOnUiThread {
                                    result.error("SAVE_ERROR", e.message, null)
                                }
                            }
                        }.start()
                    }

                    else -> result.notImplemented()
                }
            }
    }

    private fun decodeBitmap(bytes: ByteArray?, assetPath: String?): Bitmap? {
        if (bytes != null && bytes.isNotEmpty()) {
            return BitmapFactory.decodeStream(ByteArrayInputStream(bytes))
        }
        if (assetPath != null) {
            val loader = FlutterInjector.instance().flutterLoader()
            val lookupKey = loader.getLookupKeyForAsset(assetPath)
            assets.open(lookupKey).use { stream ->
                return BitmapFactory.decodeStream(stream)
            }
        }
        return null
    }

    private fun saveImageToGallery(bytes: ByteArray, fileName: String): Boolean {
        val mime = if (fileName.endsWith(".jpg", ignoreCase = true) ||
            fileName.endsWith(".jpeg", ignoreCase = true)
        ) {
            "image/jpeg"
        } else {
            "image/png"
        }

        val values = ContentValues().apply {
            put(MediaStore.Images.Media.DISPLAY_NAME, fileName)
            put(MediaStore.Images.Media.MIME_TYPE, mime)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                put(MediaStore.Images.Media.RELATIVE_PATH, "${Environment.DIRECTORY_PICTURES}/PrismWall")
                put(MediaStore.Images.Media.IS_PENDING, 1)
            }
        }

        val resolver = applicationContext.contentResolver
        val uri = resolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, values)
            ?: return false

        resolver.openOutputStream(uri)?.use { out ->
            out.write(bytes)
            out.flush()
        } ?: return false

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            values.clear()
            values.put(MediaStore.Images.Media.IS_PENDING, 0)
            resolver.update(uri, values, null, null)
        }
        return true
    }
}
