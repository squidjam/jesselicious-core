# Tuya uses reflection, JSON field names, and JNI. Preserve the vendor SDK API.
# https://developer.tuya.com/en/docs/app-development/android-fast-integration?id=Kaoszdgqcetcn
-keep class com.thingclips.** { *; }
-keep class com.alibaba.fastjson.** { *; }
-keepclasseswithmembernames,includedescriptorclasses class * {
    native <methods>;
}

# Optional Tuya scene, camera/audio, and cloud-storage integrations are not used
# by the BLE scale. These types are absent from the published base SDK graph.
-dontwarn com.thingclips.smart.api.MicroContext
-dontwarn com.thingclips.smart.api.service.MicroService
-dontwarn com.thingclips.smart.audioengine.**
-dontwarn com.thingclips.smart.avlogger.**
-dontwarn com.thingclips.smart.base.utils.ThingNetworkUtils
-dontwarn com.thingclips.smart.cloudstorage.ThingCloudStorageSignatureTools
-dontwarn com.thingclips.smart.mp3codec.**
-dontwarn com.thingclips.smart.opus.utils.OpusUtils
-dontwarn com.thingclips.smart.opus.utils.OpusUtils$Companion
-dontwarn com.thingclips.smart.statapi.StatService
-dontwarn com.thingclips.smart.utils.NumberUtils

# The app uses a regular Flutter application, not Play deferred components.
-dontwarn com.google.android.play.core.splitcompat.SplitCompatApplication
-dontwarn com.google.android.play.core.splitinstall.SplitInstallManager
-dontwarn com.google.android.play.core.splitinstall.SplitInstallRequest
-dontwarn com.google.android.play.core.splitinstall.SplitInstallRequest$Builder
-dontwarn com.google.android.play.core.splitinstall.SplitInstallStateUpdatedListener
-dontwarn com.google.android.play.core.tasks.OnFailureListener
-dontwarn com.google.android.play.core.tasks.OnSuccessListener
-dontwarn com.google.android.play.core.tasks.Task
