package com.jesselicious.app.scale

import com.thingclips.smart.sdk.api.cache.IThingCachePlugin
import org.junit.Test

class TuyaScaleSdkTest {
    @Test
    fun deviceCachePluginIsAvailableToTheSdk() {
        val sdkClassLoader = IThingCachePlugin::class.java.classLoader
        Class.forName("com.thingclips.sdk.device.cache.ThingCachePlugin", false, sdkClassLoader)
            .asSubclass(IThingCachePlugin::class.java)
    }
}
