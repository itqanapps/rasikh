package io.github.itqanapps.rasikh.widget

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import java.util.Calendar

/**
 * Where the snapshot and each widget's own settings are kept, and
 * redrawing the placed widgets.
 */
object WidgetStore {
    private const val PREFS = "rasikh_widget"
    private const val KEY = "snapshot"
    private const val COLORS = "dynamicColors_"

    /** Sent by the midnight alarm to move the widgets to the new day. */
    const val ACTION_MIDNIGHT = "io.github.itqanapps.rasikh.widget.MIDNIGHT"

    fun save(context: Context, json: String) {
        prefs(context).edit().putString(KEY, json).apply()
        updateAll(context)
    }

    fun load(context: Context): WidgetSnapshot? = WidgetSnapshot.parse(
        prefs(context).getString(KEY, null),
    )

    /** Whether widget [id] takes the wallpaper colors. Off (teal) by default. */
    fun dynamicColors(context: Context, id: Int): Boolean =
        prefs(context).getBoolean(COLORS + id, false)

    fun setDynamicColors(context: Context, id: Int, on: Boolean) {
        prefs(context).edit().putBoolean(COLORS + id, on).apply()
    }

    /** Drops the settings of removed widgets. */
    fun forget(context: Context, ids: IntArray) {
        val edit = prefs(context).edit()
        for (id in ids) edit.remove(COLORS + id)
        edit.apply()
    }

    /** Moves settings to the new ids after a backup is restored. */
    fun move(context: Context, oldIds: IntArray, newIds: IntArray) {
        val prefs = prefs(context)
        val values = oldIds.map { prefs.getBoolean(COLORS + it, false) }
        val edit = prefs.edit()
        for (id in oldIds) edit.remove(COLORS + id)
        newIds.forEachIndexed { i, id -> if (values.getOrElse(i) { false }) edit.putBoolean(COLORS + id, true) }
        edit.apply()
    }

    private fun prefs(context: Context) = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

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
