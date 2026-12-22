package io.github.itqanapps.rasikh.widget

import android.content.Context
import android.content.res.ColorStateList
import android.os.Build
import android.widget.RemoteViews
import androidx.annotation.RequiresApi

/** Colors the widget can take from the wallpaper. */
enum class Role { SURFACE, INK, MUTED, PRIMARY, PRIMARY_SOFT, SEPARATOR }

/**
 * Applies wallpaper (Material You) colors over the teal defaults of the
 * layouts, with a light and a dark value so the widget follows the system
 * theme. Does nothing when off or below Android 12. Track dots and the
 * logo mark keep their colors.
 */
class WidgetPalette(private val context: Context, enabled: Boolean) {
    private val dynamic = enabled && Build.VERSION.SDK_INT >= Build.VERSION_CODES.S

    fun text(views: RemoteViews, id: Int, role: Role) {
        if (dynamic) colorInt(views, id, "setTextColor", role)
    }

    fun background(views: RemoteViews, id: Int, role: Role) {
        if (dynamic) colorList(views, id, "setBackgroundTintList", role)
    }

    fun image(views: RemoteViews, id: Int, role: Role) {
        if (dynamic) colorList(views, id, "setImageTintList", role)
    }

    @RequiresApi(Build.VERSION_CODES.S)
    private fun colorInt(views: RemoteViews, id: Int, method: String, role: Role) {
        val (light, dark) = colors(role)
        views.setColorInt(id, method, light, dark)
    }

    @RequiresApi(Build.VERSION_CODES.S)
    private fun colorList(views: RemoteViews, id: Int, method: String, role: Role) {
        val (light, dark) = colors(role)
        views.setColorStateList(
            id,
            method,
            ColorStateList.valueOf(light),
            ColorStateList.valueOf(dark),
        )
    }

    @RequiresApi(Build.VERSION_CODES.S)
    private fun colors(role: Role): Pair<Int, Int> {
        val (light, dark) = when (role) {
            Role.SURFACE -> android.R.color.system_neutral1_50 to android.R.color.system_neutral1_900
            Role.INK -> android.R.color.system_neutral1_900 to android.R.color.system_neutral1_50
            Role.MUTED -> android.R.color.system_neutral2_700 to android.R.color.system_neutral2_200
            Role.PRIMARY -> android.R.color.system_accent1_600 to android.R.color.system_accent1_200
            Role.PRIMARY_SOFT -> android.R.color.system_accent1_100 to android.R.color.system_accent1_800
            Role.SEPARATOR -> android.R.color.system_neutral2_300 to android.R.color.system_neutral2_600
        }
        return context.getColor(light) to context.getColor(dark)
    }
}
