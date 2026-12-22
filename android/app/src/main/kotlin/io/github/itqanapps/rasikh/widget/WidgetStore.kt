package io.github.itqanapps.rasikh.widget

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import java.util.Calendar

/** Where the snapshot is kept, and redrawing the placed widgets. */
object WidgetStore {
    private const val PREFS = "rasikh_widget"
    private const val KEY = "snapshot"

    /** Sent by the midnight alarm to move the widgets to the new day. */
    const val ACTION_MIDNIGHT = "io.github.itqanapps.rasikh.widget.MIDNIGHT"

    fun save(context: Context, json: String) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit().putString(KEY, json).apply()
        updateAll(context)
    }

    fun load(context: Context): WidgetSnapshot? = WidgetSnapshot.parse(
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString(KEY, null),
    )

    fun ids(context: Context): IntArray = AppWidgetManager.getInstance(context)
        .getAppWidgetIds(ComponentName(context, TodayWidgetProvider::class.java))

    /** Redraws every placed widget from the stored snapshot. */
    fun updateAll(context: Context) {
        val ids = ids(context)
        if (ids.isEmpty()) return
        TodayWidgetProvider.render(context, AppWidgetManager.getInstance(context), ids)
    }

    /**
     * Wakes the widget shortly after the next local midnight. Inexact: a
     * few minutes late is fine, and no exact-alarm permission is needed.
     */
    fun scheduleMidnight(context: Context) {
        val next = Calendar.getInstance().apply {
            add(Calendar.DAY_OF_YEAR, 1)
            set(Calendar.HOUR_OF_DAY, 0)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 30)
            set(Calendar.MILLISECOND, 0)
        }
        val alarms = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        alarms.set(AlarmManager.RTC, next.timeInMillis, midnightIntent(context))
    }

    fun cancelMidnight(context: Context) {
        val alarms = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        alarms.cancel(midnightIntent(context))
    }

    private fun midnightIntent(context: Context): PendingIntent = PendingIntent.getBroadcast(
        context,
        0,
        Intent(context, TodayWidgetProvider::class.java).setAction(ACTION_MIDNIGHT),
        PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
    )
}
