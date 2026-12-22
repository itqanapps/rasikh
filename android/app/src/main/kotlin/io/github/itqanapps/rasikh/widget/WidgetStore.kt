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
    private const val CHART = "chartStyle_"

    /** Chart styles of the Progress widget. */
    const val CHART_RING = "ring"
    const val CHART_BAR = "bar"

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

    /** The Progress widget [id]'s chart: [CHART_RING] (default) or [CHART_BAR]. */
    fun chartStyle(context: Context, id: Int): String =
        if (prefs(context).getString(CHART + id, null) == CHART_BAR) CHART_BAR else CHART_RING

    fun setChartStyle(context: Context, id: Int, style: String) {
        prefs(context).edit().putString(CHART + id, style).apply()
    }

    /** Drops the settings of removed widgets. */
    fun forget(context: Context, ids: IntArray) {
        val edit = prefs(context).edit()
        for (id in ids) {
            edit.remove(COLORS + id)
            edit.remove(CHART + id)
        }
        edit.apply()
    }

    /** Moves settings to the new ids after a backup is restored. */
    fun move(context: Context, oldIds: IntArray, newIds: IntArray) {
        val prefs = prefs(context)
        val colors = oldIds.map { prefs.getBoolean(COLORS + it, false) }
        val charts = oldIds.map { prefs.getString(CHART + it, null) }
        val edit = prefs.edit()
        for (id in oldIds) {
            edit.remove(COLORS + id)
            edit.remove(CHART + id)
        }
        newIds.forEachIndexed { i, id ->
            if (colors.getOrElse(i) { false }) edit.putBoolean(COLORS + id, true)
            charts.getOrNull(i)?.let { edit.putString(CHART + id, it) }
        }
        edit.apply()
    }

    private fun prefs(context: Context) = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    private fun ids(context: Context, provider: Class<*>): IntArray =
        AppWidgetManager.getInstance(context).getAppWidgetIds(ComponentName(context, provider))

    /** Redraws every placed widget (Today and Progress) from the stored snapshot. */
    fun updateAll(context: Context) {
        val manager = AppWidgetManager.getInstance(context)
        val today = ids(context, TodayWidgetProvider::class.java)
        if (today.isNotEmpty()) TodayWidgetProvider.render(context, manager, today)
        val progress = ids(context, ProgressWidgetProvider::class.java)
        if (progress.isNotEmpty()) ProgressWidgetProvider.render(context, manager, progress)
    }

    /** Whether widget [id] is a Progress widget. */
    fun isProgress(context: Context, id: Int): Boolean =
        AppWidgetManager.getInstance(context).getAppWidgetInfo(id)?.provider?.className ==
            ProgressWidgetProvider::class.java.name

    /** Redraws widget [id], whichever kind it is. */
    fun render(context: Context, id: Int) {
        val manager = AppWidgetManager.getInstance(context)
        if (isProgress(context, id)) {
            ProgressWidgetProvider.render(context, manager, intArrayOf(id))
        } else {
            TodayWidgetProvider.render(context, manager, intArrayOf(id))
        }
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
