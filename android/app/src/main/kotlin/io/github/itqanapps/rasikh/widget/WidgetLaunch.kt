package io.github.itqanapps.rasikh.widget

import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.net.Uri
import io.github.itqanapps.rasikh.MainActivity

/**
 * Taps on the widget open the app with a `rasikh-widget://open/<route>`
 * intent (route `today`, optionally with a date, `setup`, `progress` or
 * `mark-memorized`). The app asks
 * for it over the widget channel when it starts or resumes.
 */
object WidgetLaunch {
    private const val SCHEME = "rasikh-widget"

    fun today(context: Context, date: String? = null): PendingIntent =
        open(context, "today", date)

    fun setup(context: Context): PendingIntent = open(context, "setup", null)

    /** The Progress tab (the map). */
    fun progress(context: Context): PendingIntent = open(context, "progress", null)

    /** The page that marks material as memorized. */
    fun markMemorized(context: Context): PendingIntent = open(context, "mark-memorized", null)

    private fun open(context: Context, route: String, date: String?): PendingIntent {
        val uri = Uri.Builder().scheme(SCHEME).authority("open").path(route)
            .apply { if (date != null) appendQueryParameter("date", date) }
            .build()
        val intent = Intent(context, MainActivity::class.java)
            .setAction(Intent.ACTION_VIEW)
            .setData(uri)
            .addFlags(
                Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP or
                    Intent.FLAG_ACTIVITY_CLEAR_TOP,
            )
        return PendingIntent.getActivity(
            context,
            0,
            intent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
    }

    /** The route and date of a widget [intent], or null for other intents. */
    fun parse(intent: Intent?): Map<String, String>? {
        val uri = intent?.data ?: return null
        if (uri.scheme != SCHEME) return null
        val route = uri.path?.trim('/') ?: return null
        return buildMap {
            put("route", route)
            uri.getQueryParameter("date")?.let { put("date", it) }
        }
    }
}
