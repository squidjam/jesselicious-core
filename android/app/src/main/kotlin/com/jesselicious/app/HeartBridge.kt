package com.jesselicious.app

import android.Manifest
import android.app.Activity
import android.content.Context
import android.content.pm.PackageManager
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.MethodChannel

object HeartBridge {
    const val CHANNEL = "jesselicious/heart"
    private const val REQUEST_CODE = 4392
    private const val PROTOCOL_VERSION = 1
    private val main = Handler(Looper.getMainLooper())
    private var channel: MethodChannel? = null
    private var pending: MethodChannel.Result? = null
    private var listener: SensorEventListener? = null

    private val permission: String
        get() = if (Build.VERSION.SDK_INT >= 36) "android.permission.health.READ_HEART_RATE" else Manifest.permission.BODY_SENSORS

    fun attach(activity: Activity, ch: MethodChannel) {
        channel = ch
        ch.setMethodCallHandler { call, result ->
            when (call.method) {
                "version" -> result.success(PROTOCOL_VERSION)
                "available" -> result.success(sensor(activity) != null)
                "permission" -> ask(activity, result)
                "start" -> {
                    try {
                        result.success(start(activity))
                    } catch (e: SecurityException) {
                        result.error("start_failed", e.message, null)
                    }
                }
                "stop" -> {
                    stop(activity)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    fun onPermissionResult(requestCode: Int, grantResults: IntArray): Boolean {
        if (requestCode != REQUEST_CODE) return false
        pending?.success(grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED)
        pending = null
        return true
    }

    private fun manager(context: Context) = context.getSystemService(Context.SENSOR_SERVICE) as? SensorManager
    private fun sensor(context: Context) = manager(context)?.getDefaultSensor(Sensor.TYPE_HEART_RATE)
    private fun granted(context: Context) = context.checkSelfPermission(permission) == PackageManager.PERMISSION_GRANTED

    private fun ask(activity: Activity, result: MethodChannel.Result) {
        if (granted(activity)) {
            result.success(true)
            return
        }
        pending?.success(false)
        pending = result
        activity.requestPermissions(arrayOf(permission), REQUEST_CODE)
    }

    private fun start(context: Context): Boolean {
        val sm = manager(context) ?: return false
        val hr = sensor(context) ?: return false
        if (!granted(context)) return false
        stop(context)
        val watch = object : SensorEventListener {
            override fun onSensorChanged(event: SensorEvent) {
                if (event.accuracy == SensorManager.SENSOR_STATUS_NO_CONTACT ||
                    event.accuracy == SensorManager.SENSOR_STATUS_UNRELIABLE
                ) return
                val value = event.values.firstOrNull() ?: return
                if (!value.isFinite() || value <= 0) return
                main.post { if (listener === this) channel?.invokeMethod("bpm", value.toInt()) }
            }

            override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {
                if (accuracy == SensorManager.SENSOR_STATUS_NO_CONTACT ||
                    accuracy == SensorManager.SENSOR_STATUS_UNRELIABLE
                ) {
                    main.post { if (listener === this) channel?.invokeMethod("lost", null) }
                }
            }
        }
        listener = watch
        if (sm.registerListener(watch, hr, SensorManager.SENSOR_DELAY_NORMAL)) return true
        listener = null
        return false
    }

    private fun stop(context: Context) {
        val watch = listener ?: return
        listener = null
        manager(context)?.unregisterListener(watch)
    }
}
