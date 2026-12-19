package io.github.yamen_malik.rasikh

import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        // System version and device model for the error log and problem
        // reports.
        MethodChannel(messenger, "rasikh/device").setMethodCallHandler { call, result ->
            if (call.method == "info") {
                result.success(
                    mapOf(
                        "os" to "Android ${Build.VERSION.RELEASE} (API ${Build.VERSION.SDK_INT})",
                        "model" to "${Build.MANUFACTURER} ${Build.MODEL}",
                    ),
                )
            } else {
                result.notImplemented()
            }
        }
        // Channels that exist only in some build flavors (e.g. updates).
        FlavorChannels.register(this, messenger)
    }
}
