package io.github.itqanapps.rasikh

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
 *   when available, `version`, `build` and `notes`; when failed, `code` and
 *   `message`.
 * - `update` downloads and installs the new release. Returns a map with
 *   `status` started, or failed with `code` (the SDK's error or update
 *   status name) and `message`. A successful install restarts the app, so a
 *   started update may not answer at all.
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
                if (distribution == null) {
                    result.success(mapOf("status" to "failed", "code" to "NOT_CONFIGURED"))
                } else {
                    update(distribution, result)
                }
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
            .addOnFailureListener { result.success(checkFailure(it)) }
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
            .addOnFailureListener { result.success(checkFailure(it)) }
    }

    private fun update(distribution: FirebaseAppDistribution, result: MethodChannel.Result) {
        var replied = false
        fun reply(answer: Map<String, Any?>) {
            if (!replied) {
                replied = true
                result.success(answer)
            }
        }
        fun failed(code: String, message: String?) =
            reply(mapOf("status" to "failed", "code" to code, "message" to message))
        // The SDK shows the download progress in a notification and then
        // opens the system installer. The answer waits for the outcome, so
        // download and install failures reach the app.
        distribution.updateApp()
            .addOnProgressListener { progress ->
                when (val state = progress.updateStatus) {
                    UpdateStatus.REDIRECTED_TO_PLAY -> reply(status("started"))
                    UpdateStatus.DOWNLOAD_FAILED,
                    UpdateStatus.INSTALL_FAILED,
                    UpdateStatus.INSTALL_CANCELED,
                    UpdateStatus.NEW_RELEASE_CHECK_FAILED,
                    UpdateStatus.NEW_RELEASE_NOT_AVAILABLE,
                    UpdateStatus.UPDATE_CANCELED,
                    -> failed(state.name, null)
                    else -> Unit
                }
            }
            .addOnSuccessListener { reply(status("started")) }
            .addOnFailureListener { failed(errorCode(it), it.message) }
    }

    private fun checkFailure(error: Exception): Map<String, Any?> {
        val code = (error as? FirebaseAppDistributionException)?.errorCode
        val value = when (code) {
            FirebaseAppDistributionException.Status.AUTHENTICATION_CANCELED,
            FirebaseAppDistributionException.Status.AUTHENTICATION_FAILURE,
            -> "signInRequired"
            else -> "failed"
        }
        return mapOf("status" to value, "code" to errorCode(error), "message" to error.message)
    }

    private fun errorCode(error: Exception): String =
        (error as? FirebaseAppDistributionException)?.errorCode?.name
            ?: error.javaClass.simpleName

    private fun status(value: String): Map<String, Any?> = mapOf("status" to value)
}
