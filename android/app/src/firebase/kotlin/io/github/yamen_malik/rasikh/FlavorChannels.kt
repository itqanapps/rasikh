package io.github.yamen_malik.rasikh

import android.app.Activity
import com.google.firebase.FirebaseApp
import com.google.firebase.appdistribution.FirebaseAppDistribution
import com.google.firebase.appdistribution.FirebaseAppDistributionException
import com.google.firebase.appdistribution.UpdateStatus
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/** Beta builds add the update channel, backed by Firebase App Distribution. */
object FlavorChannels {
    fun register(activity: Activity, messenger: BinaryMessenger) {
        MethodChannel(messenger, "rasikh/updates").setMethodCallHandler(UpdateChannel(activity))
    }
}

/**
 * Answers the app's `rasikh/updates` calls:
 * - `check` (`interactive`: may ask the tester to sign in) returns a map with
 *   `status` (available, upToDate, signInRequired, unavailable, failed) and,
 *   when available, `version`, `build` and `notes`.
 * - `update` downloads and installs the new release; returns whether it
 *   started.
 */
private class UpdateChannel(private val activity: Activity) : MethodChannel.MethodCallHandler {
    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "check" -> {
                val distribution = distribution()
                if (distribution == null) {
                    result.success(status("unavailable"))
                } else {
                    check(distribution, call.argument<Boolean>("interactive") == true, result)
                }
            }
            "update" -> {
                val distribution = distribution()
                if (distribution == null) result.success(false) else update(distribution, result)
            }
            else -> result.notImplemented()
        }
    }

    /** Null when the build has no Firebase config (google-services.json). */
    private fun distribution(): FirebaseAppDistribution? =
        if (FirebaseApp.getApps(activity).isEmpty()) null else FirebaseAppDistribution.getInstance()

    private fun check(
        distribution: FirebaseAppDistribution,
        interactive: Boolean,
        result: MethodChannel.Result,
    ) {
        if (distribution.isTesterSignedIn) {
            fetch(distribution, result)
            return
        }
        // Signing in opens the browser, so it only happens when the tester
        // asked for a check; automatic checks stay quiet.
        if (!interactive) {
            result.success(status("signInRequired"))
            return
        }
        distribution.signInTester()
            .addOnSuccessListener { fetch(distribution, result) }
            .addOnFailureListener { result.success(status(failure(it))) }
    }

    private fun fetch(distribution: FirebaseAppDistribution, result: MethodChannel.Result) {
        distribution.checkForNewRelease()
            .addOnSuccessListener { release ->
                if (release == null) {
                    result.success(status("upToDate"))
                } else {
                    result.success(
                        mapOf(
                            "status" to "available",
                            "version" to release.displayVersion,
                            "build" to release.versionCode,
                            "notes" to release.releaseNotes,
                        ),
                    )
                }
            }
            .addOnFailureListener { result.success(status(failure(it))) }
    }

    private fun update(distribution: FirebaseAppDistribution, result: MethodChannel.Result) {
        var replied = false
        fun reply(started: Boolean) {
            if (!replied) {
                replied = true
                result.success(started)
            }
        }
        // The SDK shows the download progress in a notification and then
        // opens the system installer.
        distribution.updateApp()
            .addOnProgressListener { progress ->
                when (progress.updateStatus) {
                    UpdateStatus.DOWNLOADING,
                    UpdateStatus.DOWNLOADED,
                    UpdateStatus.REDIRECTED_TO_PLAY,
                    -> reply(true)
                    UpdateStatus.DOWNLOAD_FAILED,
                    UpdateStatus.INSTALL_FAILED,
                    UpdateStatus.NEW_RELEASE_CHECK_FAILED,
                    UpdateStatus.NEW_RELEASE_NOT_AVAILABLE,
                    UpdateStatus.UPDATE_CANCELED,
                    -> reply(false)
                    else -> Unit
                }
            }
            .addOnSuccessListener { reply(true) }
            .addOnFailureListener { reply(false) }
    }

    private fun failure(error: Exception): String {
        val code = (error as? FirebaseAppDistributionException)?.errorCode
        return when (code) {
            FirebaseAppDistributionException.Status.AUTHENTICATION_CANCELED,
            FirebaseAppDistributionException.Status.AUTHENTICATION_FAILURE,
            -> "signInRequired"
            else -> "failed"
        }
    }

    private fun status(value: String) = mapOf("status" to value)
}
