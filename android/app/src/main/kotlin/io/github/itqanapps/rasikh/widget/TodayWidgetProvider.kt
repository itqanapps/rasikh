package io.github.itqanapps.rasikh.widget

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.util.SizeF
import android.widget.RemoteViews
import java.util.Calendar

/**
 * The Today home-screen widget. Draws the stored snapshot's entry for the
 * current date; redraws on widget updates, at midnight (inexact alarm),
 * when the time, date or time zone changes, after a reboot and after an
 * app update.
 */
class TodayWidgetProvider : AppWidgetProvider() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            WidgetStore.ACTION_MIDNIGHT,
            Intent.ACTION_DATE_CHANGED,
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED,
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_MY_PACKAGE_REPLACED,
            -> WidgetStore.updateAll(context)
            else -> super.onReceive(context, intent)
        }
    }

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        render(context, manager, ids)
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        manager: AppWidgetManager,
        id: Int,
        options: Bundle,
    ) {
        // Below Android 12 the layout is picked from the size here.
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) render(context, manager, intArrayOf(id))
    }

    override fun onDeleted(context: Context, ids: IntArray) {
        WidgetStore.forget(context, ids)
    }

    override fun onRestored(context: Context, oldIds: IntArray, newIds: IntArray) {
        WidgetStore.move(context, oldIds, newIds)
    }

    override fun onDisabled(context: Context) {
        WidgetStore.cancelMidnight(context)
    }

    companion object {
        fun render(context: Context, manager: AppWidgetManager, ids: IntArray) {
            val snapshot = WidgetStore.load(context)
            val today = isoToday()
            val day = snapshot?.day(today)
            for (id in ids) {
                manager.updateAppWidget(id, views(context, manager, id, snapshot, day))
            }
            WidgetStore.scheduleMidnight(context)
        }

        private fun views(
            context: Context,
            manager: AppWidgetManager,
            id: Int,
            snapshot: WidgetSnapshot?,
            day: WidgetDay?,
        ): RemoteViews {
            val colors = WidgetStore.dynamicColors(context, id)
            fun build(size: WidgetSize) = TodayWidgetViews(context, snapshot, size, colors).build(day)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                return RemoteViews(
                    mapOf(
                        SizeF(110f, 110f) to build(WidgetSize.SMALL),
                        SizeF(MEDIUM_MIN_WIDTH, 110f) to build(WidgetSize.MEDIUM),
                        SizeF(MEDIUM_MIN_WIDTH, LARGE_MIN_HEIGHT) to build(WidgetSize.LARGE),
                    ),
                )
            }
            val options = manager.getAppWidgetOptions(id)
            val width = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 250)
            val height = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 110)
            val size = when {
                width < MEDIUM_MIN_WIDTH.toInt() -> WidgetSize.SMALL
                height >= LARGE_MIN_HEIGHT.toInt() -> WidgetSize.LARGE
                else -> WidgetSize.MEDIUM
            }
            return build(size)
        }

        private const val MEDIUM_MIN_WIDTH = 200f
        private const val LARGE_MIN_HEIGHT = 220f

        private fun isoToday(): String {
            val c = Calendar.getInstance()
            return "%04d-%02d-%02d".format(
                java.util.Locale.ROOT,
                c.get(Calendar.YEAR),
                c.get(Calendar.MONTH) + 1,
                c.get(Calendar.DAY_OF_MONTH),
            )
        }
    }
}
