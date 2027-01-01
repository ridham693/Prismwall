package com.prismwall.prismwall

import android.app.WallpaperManager
import android.app.job.JobParameters
import android.app.job.JobService
import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.os.Build
import java.io.File
import java.util.concurrent.Executors

/**
 * Lightweight zero-dependency JobService that rotates the user's Android wallpaper
 * through queued files stored in filesDir/rotation/ on Hourly or Daily schedules.
 */
class AutoRotateJobService : JobService() {
    private val executor = Executors.newSingleThreadExecutor()

    override fun onStartJob(params: JobParameters?): Boolean {
        executor.execute {
            try {
                applyNextWallpaper(applicationContext)
            } finally {
                jobFinished(params, false)
            }
        }
        return true
    }

    override fun onStopJob(params: JobParameters?): Boolean {
        return false
    }

    override fun onDestroy() {
        executor.shutdownNow()
        super.onDestroy()
    }

    companion object {
        const val PREFS_NAME = "prismwall_native"
        const val KEY_ROTATION_INDEX = "rotation_index"
        const val KEY_ROTATION_TARGET = "rotation_target"
        const val ROTATION_DIR = "rotation"

        fun applyNextWallpaper(context: Context): String? {
            val dir = File(context.filesDir, ROTATION_DIR)
            if (!dir.exists()) return null
            val files = dir.listFiles { f ->
                f.isFile && (f.name.endsWith(".jpg", true) || f.name.endsWith(".png", true))
            }?.sortedBy { it.name } ?: return null
            if (files.isEmpty()) return null

            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val currentIdx = prefs.getInt(KEY_ROTATION_INDEX, 0)
            val nextIdx = (currentIdx % files.size + files.size) % files.size
            val chosen = files[nextIdx]
            val target = prefs.getString(KEY_ROTATION_TARGET, "both") ?: "both"

            var bitmap: Bitmap? = null
            return try {
                bitmap = decodeBounded(chosen.absolutePath, 2160, 3840)
                if (bitmap == null) return null
                val manager = WallpaperManager.getInstance(context)
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                    val flags = when (target) {
                        "home" -> WallpaperManager.FLAG_SYSTEM
                        "lock" -> WallpaperManager.FLAG_LOCK
                        else -> WallpaperManager.FLAG_SYSTEM or WallpaperManager.FLAG_LOCK
                    }
                    manager.setBitmap(bitmap, null, true, flags)
                } else {
                    manager.setBitmap(bitmap)
                }
                prefs.edit().putInt(KEY_ROTATION_INDEX, (nextIdx + 1) % files.size).apply()
                chosen.name
            } catch (_: Exception) {
                null
            } finally {
                bitmap?.recycle()
            }
        }

        private fun decodeBounded(path: String, maxW: Int, maxH: Int): Bitmap? {
            val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
            BitmapFactory.decodeFile(path, bounds)
            var sample = 1
            while (bounds.outWidth / sample > maxW || bounds.outHeight / sample > maxH) {
                sample *= 2
            }
            val opts = BitmapFactory.Options().apply { inSampleSize = sample }
            return BitmapFactory.decodeFile(path, opts)
        }
    }
}
