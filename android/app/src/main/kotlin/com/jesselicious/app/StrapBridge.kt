package com.jesselicious.app

import android.Manifest
import android.annotation.SuppressLint
import android.app.Activity
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothGatt
import android.bluetooth.BluetoothGattCallback
import android.bluetooth.BluetoothGattCharacteristic
import android.bluetooth.BluetoothGattDescriptor
import android.bluetooth.BluetoothManager
import android.bluetooth.BluetoothProfile
import android.bluetooth.le.ScanFilter
import android.bluetooth.le.ScanResult
import android.companion.AssociationRequest
import android.companion.BluetoothLeDeviceFilter
import android.companion.CompanionDeviceManager
import android.content.Context
import android.content.Intent
import android.content.IntentSender
import android.content.pm.PackageManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.ParcelUuid
import android.os.Parcelable
import android.util.Log
import io.flutter.plugin.common.MethodChannel
import java.util.UUID

@SuppressLint("MissingPermission")
object StrapBridge {
    const val CHANNEL = "jesselicious/strap"
    private const val PROTOCOL_VERSION = 1
    private const val PERMISSION_CODE = 4393
    private const val PAIR_CODE = 4394
    private val HR_SERVICE: UUID = UUID.fromString("0000180d-0000-1000-8000-00805f9b34fb")
    private val HR_MEASUREMENT: UUID = UUID.fromString("00002a37-0000-1000-8000-00805f9b34fb")
    private val CCCD: UUID = UUID.fromString("00002902-0000-1000-8000-00805f9b34fb")

    private val main = Handler(Looper.getMainLooper())
    private var channel: MethodChannel? = null
    private var pendingPermission: MethodChannel.Result? = null
    private var pendingPair: MethodChannel.Result? = null
    private var gatt: BluetoothGatt? = null
    private var wanted: String? = null
    private var app: Context? = null

    fun attach(activity: Activity, ch: MethodChannel) {
        channel = ch
        app = activity.applicationContext
        ch.setMethodCallHandler { call, result ->
            when (call.method) {
                "version" -> result.success(PROTOCOL_VERSION)
                "canPair" -> result.success(canPair(activity))
                "available" -> result.success(adapterOn(activity))
                "granted" -> result.success(granted(activity))
                "permission" -> ask(activity, result)
                "pair" -> pair(activity, result)
                "forget" -> {
                    val id = call.arguments as? String
                    if (id.isNullOrEmpty()) {
                        result.error("invalid_device", "Missing device identifier", null)
                    } else {
                        try {
                            forget(activity, id)
                            result.success(null)
                        } catch (e: SecurityException) {
                            result.error("forget_failed", e.message, null)
                        } catch (e: IllegalStateException) {
                            result.error("forget_failed", e.message, null)
                        }
                    }
                }
                "start" -> {
                    try {
                        result.success(start(activity, call.arguments as? String))
                    } catch (e: SecurityException) {
                        result.error("start_failed", e.message, null)
                    }
                }
                "stop" -> {
                    try {
                        stop()
                        result.success(null)
                    } catch (e: SecurityException) {
                        result.error("stop_failed", e.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    fun onPermissionResult(requestCode: Int, grantResults: IntArray): Boolean {
        if (requestCode != PERMISSION_CODE) return false
        pendingPermission?.success(grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED)
        pendingPermission = null
        return true
    }

    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != PAIR_CODE) return false
        val result = pendingPair ?: return true
        pendingPair = null
        if (resultCode != Activity.RESULT_OK || data == null) {
            result.success(null)
            return true
        }
        val picked: Parcelable? = if (Build.VERSION.SDK_INT >= 33) {
            data.getParcelableExtra(CompanionDeviceManager.EXTRA_DEVICE, Parcelable::class.java)
        } else {
            @Suppress("DEPRECATION") data.getParcelableExtra(CompanionDeviceManager.EXTRA_DEVICE)
        }
        val (device, label) = when (picked) {
            is ScanResult -> picked.device to picked.scanRecord?.deviceName
            is BluetoothDevice -> picked to null
            else -> null to null
        }
        if (device == null) {
            result.success(null)
            return true
        }
        val name = label ?: runCatching { device.name }.getOrNull()
        result.success(mapOf("id" to device.address, "name" to (name ?: "")))
        return true
    }

    private fun adapter(context: Context) =
        (context.getSystemService(Context.BLUETOOTH_SERVICE) as? BluetoothManager)?.adapter

    private fun adapterOn(context: Context) = adapter(context)?.isEnabled == true

    private fun canPair(context: Context) =
        Build.VERSION.SDK_INT >= 26 &&
            adapter(context) != null &&
            context.packageManager.hasSystemFeature(PackageManager.FEATURE_COMPANION_DEVICE_SETUP) &&
            context.packageManager.hasSystemFeature(PackageManager.FEATURE_BLUETOOTH_LE)

    private fun granted(context: Context) =
        Build.VERSION.SDK_INT < 31 ||
            context.checkSelfPermission(Manifest.permission.BLUETOOTH_CONNECT) == PackageManager.PERMISSION_GRANTED

    private fun ask(activity: Activity, result: MethodChannel.Result) {
        if (granted(activity)) {
            result.success(true)
            return
        }
        pendingPermission?.success(false)
        pendingPermission = result
        activity.requestPermissions(arrayOf(Manifest.permission.BLUETOOTH_CONNECT), PERMISSION_CODE)
    }

    private fun pair(activity: Activity, result: MethodChannel.Result) {
        if (!canPair(activity)) {
            result.success(null)
            return
        }
        val cdm = activity.getSystemService(CompanionDeviceManager::class.java)
        if (cdm == null) {
            result.success(null)
            return
        }
        pendingPair?.success(null)
        pendingPair = result
        val filter = BluetoothLeDeviceFilter.Builder()
            .setScanFilter(ScanFilter.Builder().setServiceUuid(ParcelUuid(HR_SERVICE)).build())
            .build()
        val request = AssociationRequest.Builder().addDeviceFilter(filter).setSingleDevice(false).build()
        val callback = object : CompanionDeviceManager.Callback() {
            @Deprecated("Deprecated in Java")
            override fun onDeviceFound(chooserLauncher: IntentSender) {
                try {
                    activity.startIntentSenderForResult(chooserLauncher, PAIR_CODE, null, 0, 0, 0)
                } catch (e: IntentSender.SendIntentException) {
                    pendingPair?.error("pair_failed", e.message, null)
                    pendingPair = null
                }
            }

            override fun onFailure(error: CharSequence?) {
                pendingPair?.error("pair_failed", error?.toString(), null)
                pendingPair = null
            }
        }
        try {
            @Suppress("DEPRECATION") cdm.associate(request, callback, main)
        } catch (e: SecurityException) {
            pendingPair?.error("pair_failed", e.message, null)
            pendingPair = null
        } catch (e: IllegalArgumentException) {
            pendingPair?.error("pair_failed", e.message, null)
            pendingPair = null
        }
    }

    private fun forget(context: Context, id: String?) {
        if (id == null) return
        if (wanted == id) stop()
        if (Build.VERSION.SDK_INT < 26) return
        val manager = context.getSystemService(CompanionDeviceManager::class.java)
            ?: throw IllegalStateException("Companion device manager unavailable")
        @Suppress("DEPRECATION") manager.disassociate(id)
    }

    private fun start(context: Context, id: String?): Boolean {
        if (id.isNullOrEmpty() || !granted(context) || !adapterOn(context)) return false
        stop()
        wanted = id
        val started = connect(context, id, false)
        if (!started) wanted = null
        return started
    }

    private fun connect(context: Context, id: String, auto: Boolean): Boolean {
        val device = try {
            adapter(context)?.getRemoteDevice(id)
        } catch (e: IllegalArgumentException) {
            Log.e("StrapBridge", "Invalid heart monitor address", e)
            null
        } ?: return false
        gatt = device.connectGatt(context, auto, callback, BluetoothDevice.TRANSPORT_LE)
        return gatt != null
    }

    private fun stop() {
        wanted = null
        val g = gatt ?: return
        gatt = null
        try {
            g.disconnect()
        } finally {
            g.close()
        }
    }

    private fun send(g: BluetoothGatt, method: String, value: Any?) =
        main.post { if (g == gatt) channel?.invokeMethod(method, value) }

    private fun read(g: BluetoothGatt, value: ByteArray?) {
        if (value == null || value.size < 2) return
        val sixteen = (value[0].toInt() and 1) == 1
        if (sixteen && value.size < 3) return
        val bpm = if (sixteen) (value[1].toInt() and 0xFF) or ((value[2].toInt() and 0xFF) shl 8) else value[1].toInt() and 0xFF
        if (bpm > 0) main.post { if (g == gatt) channel?.invokeMethod("bpm", bpm) }
    }

    private val callback = object : BluetoothGattCallback() {
        override fun onConnectionStateChange(g: BluetoothGatt, status: Int, newState: Int) {
            main.post {
                try {
                    changed(g, status, newState)
                } catch (e: SecurityException) {
                    Log.e("StrapBridge", "Connection permission was revoked", e)
                    send(g, "error", "connection_permission")
                }
            }
        }

        override fun onServicesDiscovered(g: BluetoothGatt, status: Int) {
            main.post {
                if (g != gatt) return@post
                try {
                    if (status == BluetoothGatt.GATT_SUCCESS) {
                        subscribe(g)
                    } else {
                        send(g, "error", "service_discovery_$status")
                    }
                } catch (e: SecurityException) {
                    Log.e("StrapBridge", "Notification permission was revoked", e)
                    send(g, "error", "notification_permission")
                }
            }
        }

        override fun onCharacteristicChanged(g: BluetoothGatt, ch: BluetoothGattCharacteristic, value: ByteArray) {
            if (ch.uuid == HR_MEASUREMENT) read(g, value)
        }

        @Deprecated("Deprecated in Java")
        override fun onCharacteristicChanged(g: BluetoothGatt, ch: BluetoothGattCharacteristic) {
            if (Build.VERSION.SDK_INT >= 33) return
            @Suppress("DEPRECATION")
            if (ch.uuid == HR_MEASUREMENT) read(g, ch.value)
        }

        override fun onDescriptorWrite(g: BluetoothGatt, descriptor: BluetoothGattDescriptor, status: Int) {
            if (descriptor.uuid == CCCD && status != BluetoothGatt.GATT_SUCCESS) {
                send(g, "error", "notification_write_$status")
            }
        }
    }

    private fun changed(g: BluetoothGatt, status: Int, newState: Int) {
        if (g != gatt) {
            try {
                g.close()
            } catch (e: SecurityException) {
                Log.e("StrapBridge", "Could not close stale connection", e)
            }
            return
        }
        if (status == BluetoothGatt.GATT_SUCCESS && newState == BluetoothProfile.STATE_CONNECTED) {
            if (!g.discoverServices()) send(g, "error", "service_discovery_not_started")
            return
        }
        if (status == BluetoothGatt.GATT_SUCCESS && newState != BluetoothProfile.STATE_DISCONNECTED) return
        if (status != BluetoothGatt.GATT_SUCCESS) channel?.invokeMethod("error", "connection_$status")
        channel?.invokeMethod("lost", null)
        try {
            g.close()
        } catch (e: SecurityException) {
            Log.e("StrapBridge", "Could not close disconnected monitor", e)
        }
        gatt = null
        val id = wanted ?: return
        val context = app ?: return
        main.postDelayed({
            if (wanted == id && gatt == null) {
                try {
                    if (!connect(context, id, true)) channel?.invokeMethod("error", "reconnect_failed")
                } catch (e: SecurityException) {
                    Log.e("StrapBridge", "Could not reconnect monitor", e)
                    channel?.invokeMethod("error", "reconnect_permission")
                }
            }
        }, 2000)
    }

    private fun subscribe(g: BluetoothGatt) {
        val ch = g.getService(HR_SERVICE)?.getCharacteristic(HR_MEASUREMENT)
        if (ch == null || !g.setCharacteristicNotification(ch, true)) {
            send(g, "error", "measurement_unavailable")
            return
        }
        val desc = ch.getDescriptor(CCCD)
        if (desc == null) {
            send(g, "error", "notifications_unavailable")
            return
        }
        val started = if (Build.VERSION.SDK_INT >= 33) {
            g.writeDescriptor(desc, BluetoothGattDescriptor.ENABLE_NOTIFICATION_VALUE) == 0
        } else {
            @Suppress("DEPRECATION")
            desc.value = BluetoothGattDescriptor.ENABLE_NOTIFICATION_VALUE
            @Suppress("DEPRECATION")
            g.writeDescriptor(desc)
        }
        if (!started) send(g, "error", "notification_write_not_started")
    }
}
