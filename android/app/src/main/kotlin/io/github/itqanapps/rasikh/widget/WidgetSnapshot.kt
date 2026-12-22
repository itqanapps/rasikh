package io.github.itqanapps.rasikh.widget

import org.json.JSONArray
import org.json.JSONObject

/**
 * The snapshot written by the app (see lib/features/widgets/widget_snapshot.dart):
 * one entry per day from the day it was written, every text already
 * localized. The widget only picks the entry for the current date.
 */
class WidgetSnapshot(
    val language: String?,
    val rtl: Boolean,
    val appName: String,
    val stale: String,
    val days: List<WidgetDay>,
    /** The Progress widget's part; null in snapshots written before it. */
    val progress: WidgetProgress?,
) {
    /** The entry for [date] (ISO yyyy-MM-dd), or null when not covered. */
    fun day(date: String): WidgetDay? = days.firstOrNull { it.date == date }

    companion object {
        const val VERSION = 1

        /** Parses [json]; null when missing, unreadable or of another version. */
        fun parse(json: String?): WidgetSnapshot? {
            if (json.isNullOrEmpty()) return null
            return try {
                val o = JSONObject(json)
                if (o.optInt("version") != VERSION) return null
                WidgetSnapshot(
                    language = o.text("language"),
                    rtl = o.optBoolean("rtl", true),
                    appName = o.optString("appName"),
                    stale = o.optString("stale"),
                    days = o.optJSONArray("days").objects().map(WidgetDay::from),
                    progress = o.optJSONObject("progress")?.let(WidgetProgress::from),
                )
            } catch (e: Exception) {
                null
            }
        }
    }
}

class WidgetDay(
    val date: String,
    val state: String,
    val title: String,
    /** The title for widgets two cells wide. */
    val shortTitle: String,
    val heading: String?,
    val body: String?,
    val action: String?,
    val remaining: String,
    val count: String,
    val ofTotal: String,
    val leftToday: String,
    val doneCount: String,
    val tasks: List<WidgetTask>,
    val more: String?,
    val next: WidgetNext?,
    val week: List<WidgetWeekDay>,
) {
    companion object {
        fun from(o: JSONObject) = WidgetDay(
            date = o.optString("date"),
            state = o.optString("state"),
            title = o.optString("title"),
            shortTitle = o.optString("shortTitle").ifEmpty { o.optString("title") },
            heading = o.text("heading"),
            body = o.text("body"),
            action = o.text("action"),
            remaining = o.optString("remaining"),
            count = o.optString("count"),
            ofTotal = o.optString("ofTotal"),
            leftToday = o.optString("leftToday"),
            doneCount = o.optString("doneCount"),
            tasks = o.optJSONArray("tasks").objects().map(WidgetTask::from),
            more = o.text("more"),
            next = o.optJSONObject("next")?.let(WidgetNext::from),
            week = o.optJSONArray("week").objects().map(WidgetWeekDay::from),
        )
    }
}

class WidgetTask(
    val track: String,
    val label: String,
    val range: String,
    val short: String,
    val done: Boolean,
) {
    /** Whether [short] is a range (Quran font) rather than a track name. */
    val shortIsRange: Boolean get() = short == range

    companion object {
        fun from(o: JSONObject) = WidgetTask(
            track = o.optString("track"),
            label = o.optString("label"),
            range = o.optString("range"),
            short = o.optString("short"),
            done = o.optBoolean("done"),
        )
    }
}

/** The next day with tasks and its first task. */
class WidgetNext(
    val date: String,
    val day: String,
    val heading: String,
    val task: WidgetTask,
) {
    companion object {
        fun from(o: JSONObject) = WidgetNext(
            date = o.optString("date"),
            day = o.optString("day"),
            heading = o.optString("heading"),
            task = WidgetTask.from(o),
        )
    }
}

class WidgetWeekDay(
    val date: String,
    val weekday: String,
    val day: String,
    val current: Boolean,
    val after: Boolean,
    val rest: Boolean,
    val dots: List<Pair<String, Boolean>>,
) {
    companion object {
        fun from(o: JSONObject) = WidgetWeekDay(
            date = o.optString("date"),
            weekday = o.optString("weekday"),
            day = o.optString("day"),
            current = o.optBoolean("current"),
            after = o.optBoolean("after"),
            rest = o.optBoolean("rest"),
            dots = o.optJSONArray("dots").objects().map {
                it.optString("track") to it.optBoolean("done")
            },
        )
    }
}

/**
 * Pages of the whole mushaf per state, as on the Stats page, in its order
 * (Rasikh, consolidating, needs revision, not started).
 */
class WidgetProgress(
    /** Nothing memorized yet. */
    val empty: Boolean,
    val title: String,
    /** Pages memorized out of the mushaf's, e.g. «٢٥٤ من ٦٠٤ صفحات». */
    val pages: String,
    val percent: String,
    /** Under the percentage in the ring: «من المصحف». */
    val share: String,
    /** After the percentage in the bar style: «من المصحف محفوظ». */
    val shareMemorized: String,
    val states: List<WidgetStatePages>,
    /** What a screen reader says for the chart. */
    val description: String,
    val emptyBody: String,
    val emptyShort: String,
    val action: String,
) {
    companion object {
        fun from(o: JSONObject) = WidgetProgress(
            empty = o.optBoolean("empty"),
            title = o.optString("title"),
            pages = o.optString("pages"),
            percent = o.optString("percent"),
            share = o.optString("share"),
            shareMemorized = o.optString("shareMemorized"),
            states = o.optJSONArray("states").objects().map(WidgetStatePages::from),
            description = o.optString("description"),
            emptyBody = o.optString("emptyBody"),
            emptyShort = o.optString("emptyShort"),
            action = o.optString("action"),
        )
    }
}

/** One state's share: [pages] to draw, [text] to show. */
class WidgetStatePages(
    val state: String,
    val label: String,
    val pages: Double,
    val text: String,
) {
    companion object {
        fun from(o: JSONObject) = WidgetStatePages(
            state = o.optString("state"),
            label = o.optString("label"),
            pages = o.optDouble("pages", 0.0).takeIf { it.isFinite() && it > 0 } ?: 0.0,
            text = o.optString("text"),
        )
    }
}

private fun JSONArray?.objects(): List<JSONObject> =
    if (this == null) emptyList() else (0 until length()).mapNotNull { optJSONObject(it) }

/** A string field, or null when missing or JSON null. */
private fun JSONObject.text(key: String): String? =
    if (isNull(key)) null else optString(key)
