package io.github.itqanapps.rasikh.widget

import android.os.Build
import android.widget.RemoteViews
import io.github.itqanapps.rasikh.R

/**
 * Colors the widget can take from the wallpaper, as color resources from
 * values-v31 (light) and values-night-v31 (dark).
 */
enum class Role(val color: Int) {
    INK(R.color.widget_dyn_ink),
    MUTED(R.color.widget_dyn_muted),
    PRIMARY(R.color.widget_dyn_primary),
    ON_PRIMARY(R.color.widget_dyn_on_primary),
    ON_PRIMARY_CONTAINER(R.color.widget_dyn_on_primary_container),
    SEPARATOR(R.color.widget_dyn_separator),
    LINE(R.color.widget_dyn_line),
}

/**
 * Applies wallpaper (Material You) colors over the teal defaults of the
 * layouts. Colors are resources, resolved by the launcher when it draws
 * the widget, so they follow the system light/dark theme. Does nothing
 * when off or below Android 12. Track dots and the logo mark keep their
 * colors.
 */
class WidgetPalette(enabled: Boolean) {
    val dynamic = enabled && Build.VERSION.SDK_INT >= Build.VERSION_CODES.S

    fun text(views: RemoteViews, id: Int, role: Role) {
        if (dynamic && Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            views.setColor(id, "setTextColor", role.color)
        }
    }

    /** A plain color view (separator, line). */
    fun fill(views: RemoteViews, id: Int, role: Role) {
        if (dynamic && Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            views.setColor(id, "setBackgroundColor", role.color)
        }
    }

    /** Tints a vector icon. */
    fun image(views: RemoteViews, id: Int, role: Role) {
        if (dynamic && Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            views.setColorStateList(id, "setImageTintList", role.color)
        }
    }

    /** Swaps the background for its wallpaper-colored [drawable] (drawable-v31). */
    fun background(views: RemoteViews, id: Int, drawable: Int) {
        if (dynamic) views.setInt(id, "setBackgroundResource", drawable)
    }
}
