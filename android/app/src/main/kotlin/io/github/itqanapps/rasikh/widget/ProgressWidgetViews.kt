package io.github.itqanapps.rasikh.widget

import android.content.Context
import android.graphics.Bitmap
import android.util.TypedValue
import android.view.View
import android.widget.RemoteViews
import io.github.itqanapps.rasikh.R
import kotlin.math.min
import kotlin.math.roundToInt

/**
 * Lays out the Progress widget at a size in dp: two cells wide, the ring
 * (with the empty note when nothing is memorized); wider, the ring and the
 * legend, or the bar style. The chart is drawn as a bitmap in both themes;
 * texts stay TextViews.
 */
class ProgressWidgetViews(
    private val context: Context,
    private val snapshot: WidgetSnapshot?,
    private val widthDp: Float,
    private val heightDp: Float,
    dynamicColors: Boolean,
    private val chartStyle: String,
) {
    private val pkg = context.packageName
    private val palette = WidgetPalette(dynamicColors)
    private val density = context.resources.displayMetrics.density
    private val rtl = snapshot?.rtl != false
    private val small = widthDp < SMALL_MAX_WIDTH

    // Content area: the widget less its padding, the header and the gap under it.
    private val contentWidth = widthDp - 32
    private val contentHeight = heightDp - 28 - HEADER_DP - 6

    fun build(): RemoteViews {
        val progress = snapshot?.progress
        val bar = !small && progress != null && !progress.empty && chartStyle == WidgetStore.CHART_BAR
        val layout = when {
            small -> R.layout.widget_progress_small
            bar -> R.layout.widget_progress_bar
            else -> R.layout.widget_progress_ring
        }
        val root = RemoteViews(pkg, layout)
        frame(root, progress)
        when {
            progress == null -> missing(root)
            bar -> bar(root, progress)
            else -> ring(root, progress)
        }
        return root
    }

    /** What every layout sets: direction, colors and the tap. */
    private fun frame(root: RemoteViews, progress: WidgetProgress?) {
        root.setInt(
            android.R.id.background,
            "setLayoutDirection",
            if (rtl) View.LAYOUT_DIRECTION_RTL else View.LAYOUT_DIRECTION_LTR,
        )
        palette.background(root, android.R.id.background, R.drawable.widget_bg, R.drawable.widget_bg_dynamic)
        palette.text(root, R.id.progress_title, Role.INK)
        palette.text(root, R.id.progress_pages, Role.MUTED)
        palette.text(root, R.id.progress_percent, Role.PRIMARY)
        palette.text(root, R.id.progress_share, Role.MUTED)
        palette.image(root, R.id.progress_mark, Role.MARK)
        root.setTextViewText(
            R.id.progress_title,
            progress?.title ?: context.getString(R.string.widget_progress_label),
        )
        val open = if (progress?.empty == true) {
            WidgetLaunch.markMemorized(context)
        } else {
            WidgetLaunch.progress(context)
        }
        root.setOnClickPendingIntent(android.R.id.background, open)
    }

    /** No snapshot from the app yet: ask to open it. */
    private fun missing(root: RemoteViews) {
        header(root, pages = null)
        if (small) {
            root.setViewVisibility(R.id.progress_chart_area, View.GONE)
        } else {
            root.setViewVisibility(R.id.progress_ring, View.GONE)
            root.setViewVisibility(R.id.progress_legend, View.GONE)
        }
        empty(root, context.getString(R.string.widget_progress_open), action = null)
    }

    private fun ring(root: RemoteViews, progress: WidgetProgress) {
        if (small && progress.empty) {
            header(root, pages = null)
            root.setViewVisibility(R.id.progress_chart_area, View.GONE)
            empty(root, progress.emptyShort, progress.action)
            return
        }
        header(root, pages = if (small || progress.empty) null else progress.pages)
        if (small) root.setViewVisibility(R.id.progress_chart_area, View.VISIBLE)
        root.setViewVisibility(R.id.progress_ring, View.VISIBLE)

        val diameter = (if (small) min(contentWidth, contentHeight) else min(contentHeight, contentWidth * 0.42f))
            .coerceIn(MIN_RING_DP, MAX_RING_DP)
        val states = if (progress.empty) emptyList() else progress.states
        chart(root, progress.description) { it.ring(states, px(diameter)) }.forEach { (id, bitmap) ->
            // Shown at [diameter] dp even when capped in px.
            bitmap.density = (context.resources.displayMetrics.densityDpi * bitmap.width / (diameter * density))
                .roundToInt()
            root.setImageViewBitmap(id, bitmap)
        }
        root.setTextViewText(R.id.progress_percent, progress.percent)
        root.setTextViewTextSize(
            R.id.progress_percent,
            TypedValue.COMPLEX_UNIT_DIP,
            (diameter * 0.2f).coerceIn(16f, 32f),
        )
        root.setTextViewText(R.id.progress_share, progress.share)
        root.setViewVisibility(R.id.progress_share, if (progress.empty) View.GONE else View.VISIBLE)

        if (small) {
            root.setViewVisibility(R.id.progress_empty, View.GONE)
            return
        }
        if (progress.empty) {
            root.setViewVisibility(R.id.progress_legend, View.GONE)
            empty(root, progress.emptyBody, progress.action)
            return
        }
        root.setViewVisibility(R.id.progress_empty, View.GONE)
        root.setViewVisibility(R.id.progress_legend, View.VISIBLE)
        root.removeAllViews(R.id.progress_legend)
        for (state in progress.states) {
            root.addView(R.id.progress_legend, legendItem(R.layout.widget_progress_legend_row, state))
        }
    }

    private fun bar(root: RemoteViews, progress: WidgetProgress) {
        header(root, pages = progress.pages)
        root.setTextViewText(R.id.progress_percent, progress.percent)
        root.setTextViewText(R.id.progress_share, progress.shareMemorized)
        val width = (contentWidth * density).roundToInt().coerceIn(1, MAX_BAR_PX)
        val height = (BAR_DP * density).roundToInt()
        chart(root, progress.description) { it.bar(progress.states, width, height, rtl) }
            .forEach { (id, bitmap) -> root.setImageViewBitmap(id, bitmap) }
        root.removeAllViews(R.id.progress_legend)
        for (pair in progress.states.chunked(2)) {
            val row = RemoteViews(pkg, R.layout.widget_progress_legend_pair)
            for (state in pair) row.addView(R.id.legend_pair, legendItem(R.layout.widget_progress_legend_cell, state))
            root.addView(R.id.progress_legend, row)
        }
    }

    /**
     * Draws the chart in the light and the dark theme; the layout shows the
     * one for the current theme. Both carry the screen reader [description].
     */
    private fun chart(
        root: RemoteViews,
        description: String,
        draw: (ProgressChart) -> Bitmap,
    ): List<Pair<Int, Bitmap>> {
        val light = R.id.progress_chart_light
        val dark = R.id.progress_chart_dark
        root.setContentDescription(light, description)
        root.setContentDescription(dark, description)
        return listOf(
            light to draw(ProgressChart(context, night = false)),
            dark to draw(ProgressChart(context, night = true)),
        )
    }

    /** The title with the pages memorized at its end, or the logo mark. */
    private fun header(root: RemoteViews, pages: String?) {
        root.setViewVisibility(R.id.progress_pages, if (pages != null) View.VISIBLE else View.GONE)
        root.setViewVisibility(R.id.progress_mark, if (pages == null) View.VISIBLE else View.GONE)
        if (pages != null) root.setTextViewText(R.id.progress_pages, pages)
    }

    /** The empty note and, when given, the button that opens [WidgetLaunch.markMemorized]. */
    private fun empty(root: RemoteViews, text: String, action: String?) {
        root.setViewVisibility(R.id.progress_empty, View.VISIBLE)
        root.setTextViewText(R.id.progress_empty_text, text)
        palette.text(root, R.id.progress_empty_text, Role.MUTED)
        root.setViewVisibility(R.id.progress_action, if (action != null) View.VISIBLE else View.GONE)
        if (action == null) return
        root.setTextViewText(R.id.progress_action, action)
        palette.background(root, R.id.progress_action, R.drawable.widget_pill, R.drawable.widget_pill_dynamic)
        palette.text(root, R.id.progress_action, Role.PILL_TEXT)
        root.setOnClickPendingIntent(R.id.progress_action, WidgetLaunch.markMemorized(context))
    }

    private fun legendItem(layout: Int, state: WidgetStatePages): RemoteViews {
        val v = RemoteViews(pkg, layout)
        v.setImageViewResource(R.id.legend_swatch, swatch(state.state))
        v.setTextViewText(R.id.legend_label, state.label)
        v.setTextViewText(R.id.legend_pages, state.text)
        palette.text(v, R.id.legend_label, Role.INK)
        palette.text(v, R.id.legend_pages, Role.MUTED)
        return v
    }

    private fun swatch(state: String) = when (state) {
        "established" -> R.drawable.widget_swatch_established
        "consolidating" -> R.drawable.widget_swatch_consolidating
        "due" -> R.drawable.widget_swatch_due
        else -> R.drawable.widget_swatch_not_started
    }

    /** [dp] in px, capped to keep the two bitmaps small. */
    private fun px(dp: Float) = (dp * density).roundToInt().coerceIn(1, ProgressChart.MAX_SIDE_PX)

    companion object {
        /** Narrower than this: the two-cell layout (as the Today widget). */
        const val SMALL_MAX_WIDTH = 200f
        private const val HEADER_DP = 20f
        private const val MIN_RING_DP = 48f
        private const val MAX_RING_DP = 200f
        private const val BAR_DP = 16f
        private const val MAX_BAR_PX = 1200
    }
}
