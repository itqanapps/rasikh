package io.github.itqanapps.rasikh.widget

import android.os.Build
import android.widget.RemoteViews
import io.github.itqanapps.rasikh.R

/**
 * Widget colors as color resources: [teal] from values/values-night,
 * [dynamic] (wallpaper, Material You) from values-v31/values-night-v31.
 */
enum class Role(val teal: Int, val dynamic: Int) {
    INK(R.color.widget_ink, R.color.widget_dyn_ink),
    MUTED(R.color.widget_muted, R.color.widget_dyn_muted),
    PRIMARY(R.color.widget_primary, R.color.widget_dyn_primary),
    LEAF(R.color.widget_leaf, R.color.widget_dyn_primary),
    ON_PRIMARY(R.color.widget_surface, R.color.widget_dyn_on_primary),
    PILL_TEXT(R.color.widget_primary, R.color.widget_dyn_on_primary_container),
    SEPARATOR(R.color.widget_separator, R.color.widget_dyn_separator),
    LINE(R.color.widget_line, R.color.widget_dyn_line),

    /** The logo mark keeps its color in both modes. */
    MARK(R.color.widget_mark, R.color.widget_mark),
}

/**
 * Colors the widget in teal or wallpaper colors. Every call sets the
 * property in both modes: the launcher reapplies a new render onto the
 * views it already shows, so a value left to the layout default would keep
 * whatever an earlier render set. Colors are resources, resolved by the
 * launcher when it draws, so they follow the system light/dark theme.
 * Below Android 12 only teal exists and the layout defaults are never
 * changed, so colors are left as they are.
 */
class WidgetPalette(enabled: Boolean) {
    val dynamic = enabled && Build.VERSION.SDK_INT >= Build.VERSION_CODES.S

    private fun color(role: Role) = if (dynamic) role.dynamic else role.teal

    fun text(views: RemoteViews, id: Int, role: Role) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            views.setColor(id, "setTextColor", color(role))
        }
    }

    /** A plain color view (separator, line). */
    fun fill(views: RemoteViews, id: Int, role: Role) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            views.setColor(id, "setBackgroundColor", color(role))
        }
    }

    /** Tints a single-color vector icon. */
    fun image(views: RemoteViews, id: Int, role: Role) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            views.setColorStateList(id, "setImageTintList", color(role))
        }
    }

    /** Sets the [teal] background, or its wallpaper-colored [dynamic] one (drawable-v31). */
    fun background(views: RemoteViews, id: Int, teal: Int, dynamic: Int) {
        views.setInt(id, "setBackgroundResource", if (this.dynamic) dynamic else teal)
    }
}
