package io.github.itqanapps.rasikh

import android.content.Context
import android.os.Build
import android.util.Log
import org.json.JSONObject
import java.io.File
import java.io.FileOutputStream
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.TimeZone

/**
 * Writes uncaught JVM exceptions (e.g. in a plugin's or SDK's activity) to
 * the app's error log, so they can be attached to a problem report.
 *
 * Uses the file and line format of the Dart error log
 * (`error_log.jsonl` in the app support directory, one JSON object per
 * line). The Dart side trims and rotates the log on its next write.
 */
object CrashLog {
    private const val MAX_ERROR = 2000
    private const val MAX_STACK = 6000

    fun install(context: Context) {
        val app = context.applicationContext
        val file = File(app.filesDir, "error_log.jsonl")
        val appVersion = appVersion(app)
        val previous = Thread.getDefaultUncaughtExceptionHandler()
        Thread.setDefaultUncaughtExceptionHandler { thread, error ->
            try {
                append(file, entry(error, appVersion))
            } catch (ignored: Throwable) {
                // Logging must never hide the original crash.
            }
            previous?.uncaughtException(thread, error)
        }
    }

    private fun entry(error: Throwable, appVersion: String): JSONObject {
        val time = SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", Locale.US)
            .apply { timeZone = TimeZone.getTimeZone("UTC") }
            .format(Date())
        return JSONObject()
            .put("time", time)
            .put("error", cut(error.toString(), MAX_ERROR))
            .put("stack", cut(Log.getStackTraceString(error), MAX_STACK))
            .put("source", "android")
            .put("appVersion", appVersion)
            .put("os", "Android ${Build.VERSION.RELEASE} (API ${Build.VERSION.SDK_INT})")
    }

    private fun append(file: File, entry: JSONObject) {
        file.parentFile?.mkdirs()
        FileOutputStream(file, true).use { out ->
            out.write("$entry\n".toByteArray(Charsets.UTF_8))
            out.fd.sync()
        }
    }

    /** Version and build, e.g. «0.1.0+4», like `appRelease` in Dart. */
    @Suppress("DEPRECATION")
    private fun appVersion(context: Context): String = try {
        val info = context.packageManager.getPackageInfo(context.packageName, 0)
        val build = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            info.longVersionCode
        } else {
            info.versionCode.toLong()
        }
        "${info.versionName}+$build"
    } catch (e: Exception) {
        "unknown"
    }

    private fun cut(text: String, max: Int) =
        if (text.length <= max) text else text.substring(0, max) + "…"
}
