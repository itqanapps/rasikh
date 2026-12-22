package io.github.itqanapps.rasikh.widget

import android.app.Activity
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.res.Configuration
import android.os.Build
import android.os.Bundle
import android.view.View
import android.widget.Button
import android.widget.Switch
import android.widget.TextView
import io.github.itqanapps.rasikh.R
import java.util.Locale

/**
 * Settings of one placed Today widget: for now whether it takes the
 * wallpaper colors (Android 12+). Opens when the widget is placed below
 * Android 12, and from the launcher's widget settings on Android 12+
 * (where the widget is placed right away with the defaults). Shown in the
 * app's language when the snapshot has it.
 */
class WidgetConfigActivity : Activity() {
    private var widgetId = AppWidgetManager.INVALID_APPWIDGET_ID

    override fun attachBaseContext(newBase: Context) {
        val language = WidgetStore.load(newBase)?.language
        if (language.isNullOrEmpty()) return super.attachBaseContext(newBase)
        val locale = Locale.forLanguageTag(language)
        val config = Configuration(newBase.resources.configuration).apply {
            setLocale(locale)
            setLayoutDirection(locale)
        }
        super.attachBaseContext(newBase.createConfigurationContext(config))
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        widgetId = intent?.extras?.getInt(
            AppWidgetManager.EXTRA_APPWIDGET_ID,
            AppWidgetManager.INVALID_APPWIDGET_ID,
        ) ?: AppWidgetManager.INVALID_APPWIDGET_ID
        // Leaving without saving cancels: when placing, the launcher then
        // drops the widget (the platform contract).
        setResult(RESULT_CANCELED, result())
        if (widgetId == AppWidgetManager.INVALID_APPWIDGET_ID) {
            finish()
            return
        }
        setContentView(R.layout.widget_config)

        val supported = Build.VERSION.SDK_INT >= Build.VERSION_CODES.S
        val colors = findViewById<Switch>(R.id.config_colors)
        val row = findViewById<View>(R.id.config_colors_row)
        val save = findViewById<Button>(R.id.config_save)
        row.visibility = if (supported) View.VISIBLE else View.GONE
        findViewById<TextView>(R.id.config_old_android).visibility =
            if (supported) View.GONE else View.VISIBLE
        colors.isChecked = WidgetStore.dynamicColors(this, widgetId)
        row.setOnClickListener { colors.toggle() }
        save.setText(if (supported) R.string.widget_config_save else R.string.widget_config_done)
        save.setOnClickListener {
            if (supported) WidgetStore.setDynamicColors(this, widgetId, colors.isChecked)
            // The configuring screen draws the first frame of a new widget.
            TodayWidgetProvider.render(
                this,
                AppWidgetManager.getInstance(this),
                intArrayOf(widgetId),
            )
            setResult(RESULT_OK, result())
            finish()
        }
    }

    private fun result() = Intent().putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId)
}
