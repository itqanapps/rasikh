package io.github.itqanapps.rasikh

import android.app.Application

class RasikhApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        CrashLog.install(this)
    }
}
