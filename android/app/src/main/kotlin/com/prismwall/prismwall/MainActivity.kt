package com.prismwall.prismwall

import android.Manifest
import android.app.WallpaperManager
import android.app.job.JobInfo
import android.app.job.JobScheduler
import android.content.ComponentName
import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import androidx.core.content.FileProvider
import io.flutter.FlutterInjector
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    companion object {
        private const val CHANNEL = "com.prismwall/wallpaper"
        private const val REQ_STORAGE_PERMISSION = 4091
        private const val ROTATE_JOB_ID = 7001
        private const val MAX_BITMAP_W = 2160
        private const val MAX_BITMAP_H = 3840
        private const val CUSTOM_DIR = "custom_photos"
        private const val SHARE_DIR = "shared"
    }

    private val ioExecutor = Executors.newSingleThreadExecutor()
    private var pendingSave: Triple<ByteArray, String, MethodChannel.Result>? = null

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
                        ioExecutor.execute {
                            handleSetWallpaper(bytes, homeBytes, assetPath, target, result)
                        }
                    }

                    "saveToGallery" -> {
                        val bytes = call.argument<ByteArray>("bytes")
                        val rawName = call.argument<String>("fileName")
                            ?: "prismwall_${System.currentTimeMillis()}.png"
                        val fileName = sanitizeFileName(rawName)
                        if (bytes == null || bytes.isEmpty()) {
                            result.error("INVALID_BYTES", "No image bytes provided.", null)
                            return@setMethodCallHandler
                        }

                        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q &&
                            ContextCompat.checkSelfPermission(
                                this,
                                Manifest.permission.WRITE_EXTERNAL_STORAGE
                            ) != PackageManager.PERMISSION_GRANTED
                        ) {
                            pendingSave = Triple(bytes, fileName, result)
                            ActivityCompat.requestPermissions(
                                this,
                                arrayOf(Manifest.permission.WRITE_EXTERNAL_STORAGE),
                                REQ_STORAGE_PERMISSION
                            )
                            return@setMethodCallHandler
                        }

                        dispatchSaveToGallery(bytes, fileName, result)
                    }

                    "shareImage" -> {
                        val bytes = call.argument<ByteArray>("bytes")
                        val rawName = call.argument<String>("fileName") ?: "prismwall_share.png"
                        val title = call.argument<String>("title") ?: "PrismWall Wallpaper"
                        if (bytes == null || bytes.isEmpty()) {
                            result.error("INVALID_BYTES", "No image bytes provided.", null)
                            return@setMethodCallHandler
                        }
                        ioExecutor.execute {
                            handleShareImage(bytes, sanitizeFileName(rawName), title, result)
                        }
                    }

                    "saveCustomFile" -> {
                        val bytes = call.argument<ByteArray>("bytes")
                        val rawName = call.argument<String>("fileName")
                        if (bytes == null || bytes.isEmpty() || rawName.isNullOrBlank()) {
                            result.error("INVALID_ARGS", "Missing bytes or filename.", null)
                            return@setMethodCallHandler
                        }
                        val safe = sanitizeFileName(rawName)
                        ioExecutor.execute {
                            try {
                                val dir = File(filesDir, CUSTOM_DIR).apply { mkdirs() }
                                val target = File(dir, safe)
                                target.writeBytes(bytes)
                                runOnUiThread { result.success(target.name) }
                            } catch (e: Exception) {
                                runOnUiThread { result.error("FILE_WRITE", e.message, null) }
                            }
                        }
                    }

                    "readCustomFile" -> {
                        val rawName = call.argument<String>("fileName")
                        if (rawName.isNullOrBlank()) {
                            result.success(null)
                            return@setMethodCallHandler
                        }
                        val safe = sanitizeFileName(rawName)
                        ioExecutor.execute {
                            try {
                                val file = File(File(filesDir, CUSTOM_DIR), safe)
                                val bytes = if (file.exists() && file.isFile) file.readBytes() else null
                                runOnUiThread { result.success(bytes) }
                            } catch (_: Exception) {
                                runOnUiThread { result.success(null) }
                            }
                        }
                    }

                    "deleteCustomFile" -> {
                        val rawName = call.argument<String>("fileName")
                        if (rawName.isNullOrBlank()) {
                            result.success(false)
                            return@setMethodCallHandler
                        }
                        val safe = sanitizeFileName(rawName)
                        ioExecutor.execute {
                            val file = File(File(filesDir, CUSTOM_DIR), safe)
                            val ok = if (file.exists()) file.delete() else false
                            runOnUiThread { result.success(ok) }
                        }
                    }

                    "scheduleAutoRotate" -> {
                        val frequency = call.argument<String>("frequency") ?: "off"
                        val target = call.argument<String>("target") ?: "both"
                        val assetPaths = call.argument<List<String>>("assetPaths") ?: emptyList()
                        val customFiles = call.argument<List<String>>("customFiles") ?: emptyList()
                        ioExecutor.execute {
                            handleScheduleAutoRotate(frequency, target, assetPaths, customFiles, result)
                        }
                    }

                    "rotateNow" -> {
                        ioExecutor.execute {
                            val appliedName = AutoRotateJobService.applyNextWallpaper(applicationContext)
                            runOnUiThread { result.success(appliedName != null) }
                        }
                    }

                    else -> result.notImplemented()
                }
            }
    }

    private fun handleSetWallpaper(
        bytes: ByteArray?,
        homeBytes: ByteArray?,
        assetPath: String?,
        target: String,
        result: MethodChannel.Result,
    ) {
        var lockBitmap: Bitmap? = null
        var homeBitmap: Bitmap? = null
        try {
            val manager = WallpaperManager.getInstance(applicationContext)
            lockBitmap = decodeBoundedBitmap(bytes, assetPath)
                ?: run {
                    runOnUiThread {
                        result.error("DECODE_FAILED", "Unable to decode wallpaper image.", null)
                    }
                    return
                }

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                when (target) {
                    "home" -> manager.setBitmap(lockBitmap, null, true, WallpaperManager.FLAG_SYSTEM)
                    "lock" -> manager.setBitmap(lockBitmap, null, true, WallpaperManager.FLAG_LOCK)
                    else -> {
                        if (homeBytes != null && homeBytes.isNotEmpty()) {
                            homeBitmap = decodeBoundedBytes(homeBytes)
                            manager.setBitmap(lockBitmap, null, true, WallpaperManager.FLAG_LOCK)
                            manager.setBitmap(
                                homeBitmap ?: lockBitmap,
                                null,
                                true,
                                WallpaperManager.FLAG_SYSTEM
                            )
                        } else {
                            manager.setBitmap(
                                lockBitmap,
                                null,
                                true,
                                WallpaperManager.FLAG_SYSTEM or WallpaperManager.FLAG_LOCK
                            )
                        }
                    }
                }
            } else {
                manager.setBitmap(lockBitmap)
            }

            runOnUiThread { result.success(true) }
        } catch (e: IOException) {
            runOnUiThread { result.error("WALLPAPER_IO", e.message, null) }
        } catch (e: SecurityException) {
            runOnUiThread { result.error("WALLPAPER_PERMISSION", e.message, null) }
        } catch (e: OutOfMemoryError) {
            runOnUiThread { result.error("OUT_OF_MEMORY", "Image too large to apply.", null) }
        } catch (e: Exception) {
            runOnUiThread { result.error("WALLPAPER_ERROR", e.message, null) }
        } finally {
            if (homeBitmap != null && homeBitmap !== lockBitmap) {
                homeBitmap.recycle()
            }
            lockBitmap?.recycle()
        }
    }

    private fun dispatchSaveToGallery(
        bytes: ByteArray,
        fileName: String,
        result: MethodChannel.Result,
    ) {
        ioExecutor.execute {
            try {
                val saved = saveImageToGallery(bytes, fileName)
                runOnUiThread { result.success(saved) }
            } catch (e: SecurityException) {
                runOnUiThread { result.error("PERMISSION_DENIED", "Storage permission denied.", null) }
            } catch (e: Exception) {
                runOnUiThread { result.error("SAVE_ERROR", e.message, null) }
            }
        }
    }

    private fun handleShareImage(
        bytes: ByteArray,
        fileName: String,
        title: String,
        result: MethodChannel.Result,
    ) {
        try {
            val dir = File(cacheDir, SHARE_DIR).apply { mkdirs() }
            // Clean old temp shares older than 1 hour
            val cutoff = System.currentTimeMillis() - 3_600_000L
            dir.listFiles()?.forEach { if (it.lastModified() < cutoff) it.delete() }

            val outFile = File(dir, fileName)
            outFile.writeBytes(bytes)
            val uri: Uri = FileProvider.getUriForFile(
                this,
                "${applicationContext.packageName}.fileprovider",
                outFile
            )
            val mime = if (fileName.endsWith(".jpg", true) || fileName.endsWith(".jpeg", true)) {
                "image/jpeg"
            } else {
                "image/png"
            }
            val intent = Intent(Intent.ACTION_SEND).apply {
                type = mime
                putExtra(Intent.EXTRA_STREAM, uri)
                putExtra(Intent.EXTRA_TEXT, "$title — PrismWall")
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }
            runOnUiThread {
                startActivity(Intent.createChooser(intent, "Share wallpaper"))
                result.success(true)
            }
        } catch (e: Exception) {
            runOnUiThread { result.error("SHARE_ERROR", e.message, null) }
        }
    }

    private fun handleScheduleAutoRotate(
        frequency: String,
        target: String,
        assetPaths: List<String>,
        customFiles: List<String>,
        result: MethodChannel.Result,
    ) {
        try {
            val scheduler = getSystemService(Context.JOB_SCHEDULER_SERVICE) as JobScheduler
            val rotDir = File(filesDir, AutoRotateJobService.ROTATION_DIR)
            if (frequency == "off") {
                scheduler.cancel(ROTATE_JOB_ID)
                runOnUiThread { result.success(true) }
                return
            }

            // Rebuild local rotation cache from assets & saved custom files
            if (rotDir.exists()) rotDir.deleteRecursively()
            rotDir.mkdirs()

            var idx = 0
            val loader = FlutterInjector.instance().flutterLoader()
            for (asset in assetPaths) {
                try {
                    val key = loader.getLookupKeyForAsset(asset)
                    val ext = if (asset.endsWith(".jpg", true)) "jpg" else "png"
                    val out = File(rotDir, "wall_${idx.toString().padStart(3, '0')}.$ext")
                    assets.open(key).use { input ->
                        out.outputStream().use { output -> input.copyTo(output) }
                    }
                    idx++
                } catch (_: Exception) {
                    // skip missing asset
                }
            }

            val customDir = File(filesDir, CUSTOM_DIR)
            for (raw in customFiles) {
                val src = File(customDir, sanitizeFileName(raw))
                if (src.exists() && src.isFile) {
                    val ext = if (src.name.endsWith(".jpg", true)) "jpg" else "png"
                    src.copyTo(
                        File(rotDir, "wall_${idx.toString().padStart(3, '0')}.$ext"),
                        overwrite = true
                    )
                    idx++
                }
            }

            val prefs = getSharedPreferences(AutoRotateJobService.PREFS_NAME, Context.MODE_PRIVATE)
            prefs.edit()
                .putString(AutoRotateJobService.KEY_ROTATION_TARGET, target)
                .putInt(AutoRotateJobService.KEY_ROTATION_INDEX, 0)
                .apply()

            if (idx == 0) {
                scheduler.cancel(ROTATE_JOB_ID)
                runOnUiThread { result.success(false) }
                return
            }

            val intervalMs = when (frequency) {
                "hourly" -> 60L * 60L * 1000L
                else -> 24L * 60L * 60L * 1000L
            }
            val component = ComponentName(this, AutoRotateJobService::class.java)
            val jobInfo = JobInfo.Builder(ROTATE_JOB_ID, component)
                .setPeriodic(intervalMs)
                .setPersisted(true)
                .build()
            scheduler.schedule(jobInfo)
            runOnUiThread { result.success(true) }
        } catch (e: Exception) {
            runOnUiThread { result.error("ROTATE_ERROR", e.message, null) }
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == REQ_STORAGE_PERMISSION) {
            val pending = pendingSave
            pendingSave = null
            if (pending != null) {
                val (bytes, fileName, result) = pending
                if (grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED) {
                    dispatchSaveToGallery(bytes, fileName, result)
                } else {
                    result.error(
                        "PERMISSION_DENIED",
                        "Storage permission is required to save wallpapers on Android 9 and earlier.",
                        null
                    )
                }
            }
        }
    }

    private fun decodeBoundedBytes(bytes: ByteArray): Bitmap? {
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeByteArray(bytes, 0, bytes.size, bounds)
        val sample = computeInSampleSize(bounds.outWidth, bounds.outHeight)
        val opts = BitmapFactory.Options().apply { inSampleSize = sample }
        return BitmapFactory.decodeByteArray(bytes, 0, bytes.size, opts)
    }

    private fun decodeBoundedBitmap(bytes: ByteArray?, assetPath: String?): Bitmap? {
        if (bytes != null && bytes.isNotEmpty()) {
            return decodeBoundedBytes(bytes)
        }
        if (assetPath != null) {
            val loader = FlutterInjector.instance().flutterLoader()
            val lookupKey = loader.getLookupKeyForAsset(assetPath)
            val raw = assets.open(lookupKey).use { it.readBytes() }
            return decodeBoundedBytes(raw)
        }
        return null
    }

    private fun computeInSampleSize(w: Int, h: Int): Int {
        var sample = 1
        while (w / sample > MAX_BITMAP_W || h / sample > MAX_BITMAP_H) {
            sample *= 2
        }
        return sample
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

        return try {
            val stream = resolver.openOutputStream(uri)
                ?: throw IOException("Unable to open gallery output stream.")
            stream.use { out ->
                out.write(bytes)
                out.flush()
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                values.clear()
                values.put(MediaStore.Images.Media.IS_PENDING, 0)
                resolver.update(uri, values, null, null)
            }
            true
        } catch (e: Exception) {
            resolver.delete(uri, null, null)
            throw e
        }
    }

    private fun sanitizeFileName(raw: String): String {
        val base = File(raw).name.replace(Regex("[^A-Za-z0-9._-]"), "_")
        return if (base.isBlank() || base == "." || base == "..") {
            "prismwall_${System.currentTimeMillis()}.png"
        } else {
            base
        }
    }

    override fun onDestroy() {
        ioExecutor.shutdownNow()
        super.onDestroy()
    }
}
