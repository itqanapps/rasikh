package io.github.itqanapps.rasikh.widget

import android.content.Context
import android.text.SpannableString
import android.text.Spanned
import android.text.style.StrikethroughSpan
import android.view.View
import android.widget.RemoteViews
import io.github.itqanapps.rasikh.R

enum class WidgetSize { SMALL, MEDIUM, LARGE }

/**
 * Lays out one day of the snapshot for a widget [size]: tasks left, all
 * done, rest day, nothing planned or no plan. Without a snapshot entry for
 * today it asks to open the app.
 */
class TodayWidgetViews(
    private val context: Context,
    private val snapshot: WidgetSnapshot?,
    private val size: WidgetSize,
    dynamicColors: Boolean,
) {
    private val pkg = context.packageName
    private val palette = WidgetPalette(dynamicColors)
    private val root = RemoteViews(pkg, R.layout.widget_today)

    fun build(day: WidgetDay?): RemoteViews {
        root.setInt(
            android.R.id.background,
            "setLayoutDirection",
            if (snapshot?.rtl != false) View.LAYOUT_DIRECTION_RTL else View.LAYOUT_DIRECTION_LTR,
        )
        // The launcher reapplies this onto the views it shows, so the frame
        // is reset in full: colors, header and content gravity.
        palette.background(root, android.R.id.background, R.drawable.widget_bg, R.drawable.widget_bg_dynamic)
        palette.text(root, R.id.widget_title, Role.INK)
        palette.text(root, R.id.widget_header_text, Role.MUTED)
        root.setViewVisibility(R.id.widget_header, View.VISIBLE)
        root.setViewVisibility(R.id.widget_header_text, View.GONE)
        root.setViewVisibility(R.id.widget_header_icon, View.GONE)
        root.setInt(R.id.widget_content, "setGravity", android.view.Gravity.START or android.view.Gravity.TOP)
        root.removeAllViews(R.id.widget_content)
        root.setOnClickPendingIntent(android.R.id.background, WidgetLaunch.today(context))

        if (day == null) {
            header(snapshot?.appName ?: context.getString(R.string.app_name), icon = R.drawable.widget_ic_mark)
            add(muted(snapshot?.stale ?: ""))
            return root
        }
        when (day.state) {
            "noPlan" -> noPlan(day)
            "done" -> done(day)
            "rest" -> rest(day)
            "empty" -> empty(day)
            else -> tasks(day)
        }
        return root
    }

    // States

    private fun tasks(day: WidgetDay) {
        if (size == WidgetSize.SMALL) {
            header(title(day), icon = R.drawable.widget_ic_mark)
            add(count(day.count, day.ofTotal))
            add(muted(day.leftToday))
            for (task in day.tasks.filter { !it.done }.take(2)) add(shortRow(task))
            return
        }
        header(title(day), text = day.remaining)
        if (size == WidgetSize.LARGE) add(week(day))
        taskRows(day)
        footer(day)
    }

    private fun done(day: WidgetDay) {
        if (size == WidgetSize.SMALL) {
            centered()
            add(check())
            add(centerMuted(day.doneCount))
            return
        }
        if (size == WidgetSize.LARGE) {
            header(title(day), text = day.doneCount)
            add(week(day))
            add(spacer())
        } else {
            centered()
        }
        add(check())
        add(centerTitle(day.heading ?: ""))
        day.body?.let { add(centerMuted(it)) }
        if (size == WidgetSize.LARGE) {
            add(spacer())
            footer(day, spacer = false)
        }
    }

    private fun rest(day: WidgetDay) {
        header(title(day), icon = R.drawable.widget_ic_leaf)
        val next = day.next
        if (size == WidgetSize.SMALL) {
            add(spacer())
            if (next == null) {
                day.body?.let { add(muted(it)) }
                return
            }
            add(strong(next.heading).also { open(it, R.id.text_strong, next.date) })
            add(quran(next.task.range).also { open(it, R.id.text_quran, next.date) })
            return
        }
        if (size == WidgetSize.LARGE) add(week(day))
        day.body?.let { add(muted(it)) }
        if (next != null) {
            add(strong(next.heading).also { open(it, R.id.text_strong, next.date) })
            add(taskRow(next.task).also { open(it, R.id.task_row, next.date) })
        }
    }

    private fun empty(day: WidgetDay) {
        header(title(day), icon = R.drawable.widget_ic_mark)
        if (size == WidgetSize.LARGE) add(week(day))
        day.body?.let { add(muted(it)) }
        if (size == WidgetSize.LARGE) footer(day)
    }

    private fun noPlan(day: WidgetDay) {
        root.setOnClickPendingIntent(android.R.id.background, WidgetLaunch.setup(context))
        header(title(day), icon = R.drawable.widget_ic_mark)
        day.heading?.let { add(strong(it)) }
        day.body?.let { add(muted(it)) }
        add(spacer())
        day.action?.let { add(pill(it)) }
    }

    // Parts

    /** The day's title; the short one when two cells wide. */
    private fun title(day: WidgetDay) = if (size == WidgetSize.SMALL) day.shortTitle else day.title

    private fun header(title: String, text: String? = null, icon: Int? = null) {
        root.setTextViewText(R.id.widget_title, title)
        if (text != null) {
            root.setTextViewText(R.id.widget_header_text, text)
            root.setViewVisibility(R.id.widget_header_text, View.VISIBLE)
        }
        if (icon != null) {
            root.setImageViewResource(R.id.widget_header_icon, icon)
            palette.image(root, R.id.widget_header_icon, if (icon == R.drawable.widget_ic_leaf) Role.LEAF else Role.MARK)
            root.setViewVisibility(R.id.widget_header_icon, View.VISIBLE)
        }
    }

    /** Hides the header and centers the content (all done). */
    private fun centered() {
        root.setViewVisibility(R.id.widget_header, View.GONE)
        root.setInt(R.id.widget_content, "setGravity", android.view.Gravity.CENTER)
    }

    private fun taskRows(day: WidgetDay) {
        for (task in day.tasks.take(3)) add(taskRow(task))
        day.more?.let { add(muted(it)) }
    }

    /** Large widget: the next day's first task at the bottom. */
    private fun footer(day: WidgetDay, spacer: Boolean = true) {
        if (size != WidgetSize.LARGE) return
        val next = day.next ?: return
        if (spacer) add(spacer())
        val v = RemoteViews(pkg, R.layout.widget_footer)
        v.setTextViewText(R.id.footer_day, next.day)
        v.setTextViewText(R.id.footer_range, next.task.range)
        palette.text(v, R.id.footer_day, Role.MUTED)
        palette.text(v, R.id.footer_range, Role.INK)
        palette.fill(v, R.id.footer_sep, Role.SEPARATOR)
        palette.fill(v, R.id.footer_line, Role.LINE)
        open(v, R.id.footer, next.date)
        add(v)
    }

    private fun taskRow(task: WidgetTask): RemoteViews {
        val v = RemoteViews(pkg, R.layout.widget_task_row)
        v.setImageViewResource(R.id.task_dot, dot(task.track, filled = true))
        v.setTextViewText(R.id.task_label, task.label)
        v.setTextViewText(R.id.task_range, if (task.done) struck(task.range) else task.range)
        palette.text(v, R.id.task_label, Role.MUTED)
        palette.text(v, R.id.task_range, Role.INK)
        palette.fill(v, R.id.task_sep, Role.SEPARATOR)
        // Done rows stay, dimmed, so the list does not jump.
        if (task.done) v.setFloat(R.id.task_row, "setAlpha", 0.55f)
        v.setOnClickPendingIntent(R.id.task_row, WidgetLaunch.today(context))
        return v
    }

    private fun shortRow(task: WidgetTask): RemoteViews {
        val v = RemoteViews(pkg, R.layout.widget_task_short)
        v.setImageViewResource(R.id.short_dot, dot(task.track, filled = true))
        val (shown, hidden) = if (task.shortIsRange) {
            R.id.short_quran to R.id.short_text
        } else {
            R.id.short_text to R.id.short_quran
        }
        v.setTextViewText(shown, task.short)
        v.setViewVisibility(hidden, View.GONE)
        palette.text(v, shown, Role.INK)
        return v
    }

    private fun week(day: WidgetDay): RemoteViews {
        val strip = RemoteViews(pkg, R.layout.widget_week)
        for (d in day.week) {
            val cell = RemoteViews(pkg, R.layout.widget_week_day)
            cell.setTextViewText(R.id.day_weekday, d.weekday)
            cell.setTextViewText(R.id.day_number, d.day)
            // With wallpaper colors today is a filled pill: its texts and
            // dots take the color on it, as track colors would not show.
            val pill = d.current && palette.dynamic
            palette.text(cell, R.id.day_weekday, if (pill) Role.ON_PRIMARY else Role.MUTED)
            palette.text(cell, R.id.day_number, if (pill) Role.ON_PRIMARY else Role.INK)
            if (d.current) {
                palette.background(cell, R.id.day_cell, R.drawable.widget_day_current, R.drawable.widget_day_current_dynamic)
            }
            // Dimming would cost the pill its contrast; it stands out anyway.
            if ((d.after || d.rest) && !pill) cell.setFloat(R.id.day_cell, "setAlpha", 0.7f)
            if (d.rest) {
                val leaf = RemoteViews(pkg, R.layout.widget_leaf_small)
                palette.image(leaf, R.id.small_leaf, if (pill) Role.ON_PRIMARY else Role.MUTED)
                cell.addView(R.id.day_dots, leaf)
            }
            for ((track, done) in d.dots.take(3)) {
                val dot = RemoteViews(pkg, R.layout.widget_dot_small)
                val icon = when {
                    !pill -> dot(track, done)
                    done -> R.drawable.widget_dot_on_primary
                    else -> R.drawable.widget_ring_on_primary
                }
                dot.setImageViewResource(R.id.small_dot, icon)
                cell.addView(R.id.day_dots, dot)
            }
            open(cell, R.id.day_cell, d.date)
            strip.addView(R.id.week, cell)
        }
        return strip
    }

    private fun count(big: String, of: String): RemoteViews {
        val v = RemoteViews(pkg, R.layout.widget_count)
        v.setTextViewText(R.id.count_big, big)
        v.setTextViewText(R.id.count_of, of)
        palette.text(v, R.id.count_big, Role.PRIMARY)
        palette.text(v, R.id.count_of, Role.MUTED)
        return v
    }

    private fun check(): RemoteViews = RemoteViews(pkg, R.layout.widget_check).also {
        palette.image(it, R.id.check_icon, Role.PRIMARY)
    }

    private fun pill(text: String): RemoteViews {
        val v = RemoteViews(pkg, R.layout.widget_pill)
        v.setTextViewText(R.id.pill, text)
        palette.background(v, R.id.pill, R.drawable.widget_pill, R.drawable.widget_pill_dynamic)
        palette.text(v, R.id.pill, Role.PILL_TEXT)
        v.setOnClickPendingIntent(R.id.pill, WidgetLaunch.setup(context))
        return v
    }

    private fun muted(text: String) = text(R.layout.widget_text_muted, R.id.text_muted, text, Role.MUTED)

    private fun strong(text: String) = text(R.layout.widget_text_strong, R.id.text_strong, text, Role.INK)
    private fun quran(text: String) = text(R.layout.widget_text_quran, R.id.text_quran, text, Role.INK)
    private fun centerTitle(text: String) =
        text(R.layout.widget_text_center_title, R.id.text_center_title, text, Role.INK)
    private fun centerMuted(text: String) =
        text(R.layout.widget_text_center_muted, R.id.text_center_muted, text, Role.MUTED)

    private fun text(layout: Int, id: Int, text: String, role: Role): RemoteViews {
        val v = RemoteViews(pkg, layout)
        v.setTextViewText(id, text)
        palette.text(v, id, role)
        return v
    }

    private fun spacer() = RemoteViews(pkg, R.layout.widget_spacer)

    private fun add(child: RemoteViews) = root.addView(R.id.widget_content, child)

    /** Tapping [id] opens Today on [date]. */
    private fun open(views: RemoteViews, id: Int, date: String) =
        views.setOnClickPendingIntent(id, WidgetLaunch.today(context, date))

    private fun struck(text: String): CharSequence = SpannableString(text).apply {
        setSpan(StrikethroughSpan(), 0, length, Spanned.SPAN_EXCLUSIVE_EXCLUSIVE)
    }

    private fun dot(track: String, filled: Boolean): Int = when (track) {
        "new" -> if (filled) R.drawable.widget_dot_new else R.drawable.widget_ring_new
        "near" -> if (filled) R.drawable.widget_dot_near else R.drawable.widget_ring_near
        else -> if (filled) R.drawable.widget_dot_far else R.drawable.widget_ring_far
    }
}
