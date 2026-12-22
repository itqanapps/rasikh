package io.github.itqanapps.rasikh.widget

import android.content.Context
import android.content.res.Configuration
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.Path
import android.graphics.RectF
import io.github.itqanapps.rasikh.R
import kotlin.math.PI
import kotlin.math.max
import kotlin.math.min
import kotlin.math.sqrt

/**
 * Draws the Progress widget's ring or bar into a bitmap: one segment per
 * state with pages, split by small transparent gaps (the widget surface
 * shows through, so they follow wallpaper colors too), the needs-revision
 * segment with thin diagonal stripes. State colors are fixed per theme
 * (values / values-night), as on the map.
 */
class ProgressChart(context: Context, night: Boolean) {
    private val density = context.resources.displayMetrics.density
    private val colors = themed(context, night)
    private val fill = Paint(Paint.ANTI_ALIAS_FLAG).apply { style = Paint.Style.FILL }
    private val stripe = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.STROKE
        strokeWidth = 1.5f * density
        color = colors.dueMark
    }

    private class Colors(
        val established: Int,
        val consolidating: Int,
        val due: Int,
        val dueMark: Int,
        val notStarted: Int,
    )

    private fun colorOf(state: String) = when (state) {
        "established" -> colors.established
        "consolidating" -> colors.consolidating
        "due" -> colors.due
        else -> colors.notStarted
    }

    /**
     * A ring [sizePx] wide, clockwise from 12 o'clock in both languages.
     * Without pages it is a plain not-started ring.
     */
    fun ring(states: List<WidgetStatePages>, sizePx: Int): Bitmap {
        val bitmap = Bitmap.createBitmap(sizePx, sizePx, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val size = sizePx.toFloat()
        val thickness = size * RING_THICKNESS
        val outer = RectF(0f, 0f, size, size)
        val inner = RectF(thickness, thickness, size - thickness, size - thickness)
        val parts = states.filter { it.pages > 0 }
        if (parts.size <= 1) {
            val path = Path().apply {
                fillType = Path.FillType.EVEN_ODD
                addOval(outer, Path.Direction.CW)
                addOval(inner, Path.Direction.CW)
            }
            draw(canvas, path, parts.firstOrNull()?.state ?: "notStarted", size, size)
            return bitmap
        }
        val midRadius = (size - thickness) / 2
        val gap = (GAP_DP * density / midRadius * 180 / PI).toFloat()
        val sweeps = shares(parts.map { it.pages }, 360f - gap * parts.size, MIN_SWEEP)
        var start = -90f + gap / 2
        parts.forEachIndexed { i, part ->
            val sweep = sweeps[i]
            val path = Path().apply {
                arcTo(outer, start, sweep, true)
                arcTo(inner, start + sweep, -sweep, false)
                close()
            }
            draw(canvas, path, part.state, size, size)
            start += sweep + gap
        }
        return bitmap
    }

    /** One stacked bar [widthPx] × [heightPx], filled from the start edge (right in RTL). */
    fun bar(states: List<WidgetStatePages>, widthPx: Int, heightPx: Int, rtl: Boolean): Bitmap {
        val bitmap = Bitmap.createBitmap(widthPx, heightPx, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val w = widthPx.toFloat()
        val h = heightPx.toFloat()
        val radius = min(h / 2, BAR_RADIUS_DP * density)
        canvas.clipPath(Path().apply { addRoundRect(RectF(0f, 0f, w, h), radius, radius, Path.Direction.CW) })
        val parts = states.filter { it.pages > 0 }.ifEmpty {
            listOf(WidgetStatePages("notStarted", "", 1.0, ""))
        }
        val gap = GAP_DP * density
        val widths = shares(parts.map { it.pages }, w - gap * (parts.size - 1), MIN_BAR_DP * density)
        var x = 0f
        parts.forEachIndexed { i, part ->
            val left = if (rtl) w - x - widths[i] else x
            val path = Path().apply { addRect(RectF(left, 0f, left + widths[i], h), Path.Direction.CW) }
            draw(canvas, path, part.state, w, h)
            x += widths[i] + gap
        }
        return bitmap
    }

    /** Fills [shape] in the color of [state]; needs revision also gets stripes. */
    private fun draw(canvas: Canvas, shape: Path, state: String, w: Float, h: Float) {
        fill.color = colorOf(state)
        canvas.drawPath(shape, fill)
        if (state != "due") return
        canvas.save()
        canvas.clipPath(shape)
        // 45° lines, [STRIPE_PERIOD_DP] apart.
        val step = STRIPE_PERIOD_DP * density * sqrt(2f)
        var c = 0f
        while (c < w + h) {
            canvas.drawLine(c, 0f, c - h, h, stripe)
            c += step
        }
        canvas.restore()
    }

    companion object {
        /** Ring thickness as a share of its size. */
        const val RING_THICKNESS = 0.125f
        private const val GAP_DP = 2f
        private const val MIN_SWEEP = 2f
        private const val MIN_BAR_DP = 2f
        private const val BAR_RADIUS_DP = 6f
        private const val STRIPE_PERIOD_DP = 5f

        /** Largest bitmap side in px, to stay well below the RemoteViews bitmap limit. */
        const val MAX_SIDE_PX = 420

        /**
         * Splits [total] by [values], each part at least [minimum] (taken
         * from the largest), so a few pages still show.
         */
        fun shares(values: List<Double>, total: Float, minimum: Float): List<Float> {
            val sum = values.sum()
            if (sum <= 0 || total <= 0) return values.map { 0f }
            val raw = values.map { (it / sum * total).toFloat() }
            val parts = raw.map { max(it, minimum) }.toMutableList()
            val extra = parts.sum() - total
            if (extra > 0) {
                val largest = parts.indices.maxByOrNull { parts[it] }!!
                parts[largest] = max(minimum, parts[largest] - extra)
            }
            return parts
        }

        private fun themed(context: Context, night: Boolean): Colors {
            val config = Configuration(context.resources.configuration).apply {
                uiMode = (uiMode and Configuration.UI_MODE_NIGHT_MASK.inv()) or
                    (if (night) Configuration.UI_MODE_NIGHT_YES else Configuration.UI_MODE_NIGHT_NO)
            }
            val c = context.createConfigurationContext(config)
            return Colors(
                established = c.getColor(R.color.widget_state_established),
                consolidating = c.getColor(R.color.widget_state_consolidating),
                due = c.getColor(R.color.widget_state_due),
                dueMark = c.getColor(R.color.widget_state_due_mark),
                notStarted = c.getColor(R.color.widget_state_not_started),
            )
        }
    }
}
