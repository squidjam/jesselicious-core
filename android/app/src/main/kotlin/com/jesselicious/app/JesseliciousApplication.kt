package com.jesselicious.app

import android.app.Application
import com.jesselicious.app.scale.TuyaScaleSdk
import io.flutter.FlutterInjector

class JesseliciousApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        TuyaScaleSdk.initialize(this)
        GraphicsMode.judgeLastLaunch(this)
        if (!GraphicsMode.compat(this)) return
        try {
            val loader = FlutterInjector.instance().flutterLoader()
            loader.startInitialization(this)
            loader.ensureInitializationComplete(this, arrayOf(GraphicsMode.DISABLE_IMPELLER))
        } catch (e: Throwable) {
        }
    }
}
