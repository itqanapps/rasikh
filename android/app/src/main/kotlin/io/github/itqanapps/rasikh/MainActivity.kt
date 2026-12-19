package io.github.itqanapps.rasikh

import android.app.ActivityManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        MethodChannel(messenger, "rasikh/device").setMethodCallHandler { call, result ->
            when (call.method) {
                // System version and device model for the error log and
                // problem reports.
                "info" -> result.success(
                    mapOf(
                        "os" to "Android ${Build.VERSION.RELEASE} (API ${Build.VERSION.SDK_INT})",
                        "model" to "${Build.MANUFACTURER} ${Build.MODEL}",
                    ),
                )
                // Whether the system may hold back reminders to save battery.
                "power" -> result.success(powerStatus())
                // The app's page in the system settings (battery and
                // background options live there).
                "openAppSettings" -> result.success(openAppSettings())
                // Which of the given reminder ids still have an alarm set.
                "armedReminders" -> result.success(
                    armedReminders(call.argument<List<Int>>("ids") ?: emptyList()),
                )
                else -> result.notImplemented()
            }
        }
        // Channels that exist only in some build flavors (e.g. updates).
        FlavorChannels.register(this, messenger)
    }

    private fun powerStatus(): Map<String, Boolean> {
        val power = getSystemService(Context.POWER_SERVICE) as PowerManager
        val activity = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
        return mapOf(
            "batteryOptimized" to !power.isIgnoringBatteryOptimizations(packageName),
            "backgroundRestricted" to
                (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P && activity.isBackgroundRestricted),
        )
    }

    /**
     * The ids whose alarm is still set. The notifications plugin schedules
     * each reminder with a broadcast PendingIntent (request code = id) to
     * its receiver; a force stop (or an OEM battery manager acting like
     * one) cancels them, while the plugin's own list of scheduled
     * notifications stays. FLAG_NO_CREATE only looks the intent up.
     */
    private fun armedReminders(ids: List<Int>): List<Int> {
        val intent = Intent().setClassName(
            this,
            "com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver",
        )
        val flags = PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE
        return ids.filter { PendingIntent.getBroadcast(this, it, intent, flags) != null }
    }

    private fun openAppSettings(): Boolean = try {
        startActivity(
            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS)
                .setData(Uri.fromParts("package", packageName, null))
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
        )
        true
    } catch (e: Exception) {
        false
    }
}
