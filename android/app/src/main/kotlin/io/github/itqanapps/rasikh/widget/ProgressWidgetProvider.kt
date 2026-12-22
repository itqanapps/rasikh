package io.github.itqanapps.rasikh.widget

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Bundle

/**
 * The Progress home-screen widget: the memorized share of the mushaf per
 * state, from the stored snapshot. Drawn for each widget's own size (the
 * chart is a bitmap), so it is redrawn when resized; light/dark needs no
 * redraw (both bitmaps are in the views). Also redrawn after a reboot and
 * an app update, and whenever the app saves a new snapshot.
 */
class ProgressWidgetProvider : AppWidgetProvider() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_MY_PACKAGE_REPLACED,
            -> {
                val manager = AppWidgetManager.getInstance(context)
                render(context, manager, manager.getAppWidgetIds(ComponentName(context, javaClass)))
            }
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
        render(context, manager, intArrayOf(id))
    }

    override fun onDeleted(context: Context, ids: IntArray) {
        WidgetStore.forget(context, ids)
    }

    override fun onRestored(context: Context, oldIds: IntArray, newIds: IntArray) {
        WidgetStore.move(context, oldIds, newIds)
    }

    companion object {
        fun render(context: Context, manager: AppWidgetManager, ids: IntArray) {
            val snapshot = WidgetStore.load(context)
            for (id in ids) {
                // Portrait size: the width is the smallest, the height the largest.
                val options = manager.getAppWidgetOptions(id)
                val width = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 0)
                val height = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 0)
                val views = ProgressWidgetViews(
                    context,
                    snapshot,
                    widthDp = (if (width > 0) width else DEFAULT_WIDTH).toFloat(),
                    heightDp = (if (height > 0) height else DEFAULT_HEIGHT).toFloat(),
                    dynamicColors = WidgetStore.dynamicColors(context, id),
                    chartStyle = WidgetStore.chartStyle(context, id),
                ).build()
                manager.updateAppWidget(id, views)
            }
        }

        private const val DEFAULT_WIDTH = 250
        private const val DEFAULT_HEIGHT = 110
    }
}
