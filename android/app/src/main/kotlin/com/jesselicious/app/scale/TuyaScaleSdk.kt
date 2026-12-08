package com.jesselicious.app.scale

import android.app.Application
import android.util.Log
import com.jesselicious.app.BuildConfig
import com.thingclips.smart.home.sdk.ThingHomeSdk
import java.util.concurrent.atomic.AtomicBoolean

object TuyaScaleSdk {
    private val didInitialize = AtomicBoolean(false)

    val configured: Boolean =
        BuildConfig.TUYA_APP_KEY.isNotBlank() && BuildConfig.TUYA_APP_SECRET.isNotBlank()

    val initialized: Boolean get() = didInitialize.get()

    fun initialize(application: Application) {
        if (!configured || !didInitialize.compareAndSet(false, true)) return
        try {
            ThingHomeSdk.init(
                application,
                BuildConfig.TUYA_APP_KEY,
                BuildConfig.TUYA_APP_SECRET,
            )
            ThingHomeSdk.setDebugMode(false)
        } catch (error: RuntimeException) {
            didInitialize.set(false)
            Log.e(TAG, "Tuya SDK initialization failed", error)
        }
    }

    private const val TAG = "TuyaScaleSdk"
}
