package io.github.yamen_malik.rasikh

import android.app.Activity
import io.flutter.plugin.common.BinaryMessenger

/** Store builds add no platform channels: there is no update source. */
object FlavorChannels {
    @Suppress("UNUSED_PARAMETER")
    fun register(activity: Activity, messenger: BinaryMessenger) = Unit
}
