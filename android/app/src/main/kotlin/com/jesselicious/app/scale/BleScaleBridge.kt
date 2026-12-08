package com.jesselicious.app.scale

import android.Manifest
import android.app.Activity
import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothGatt
import android.bluetooth.BluetoothGattCallback
import android.bluetooth.BluetoothGattCharacteristic
import android.bluetooth.BluetoothGattDescriptor
import android.bluetooth.BluetoothManager
import android.bluetooth.BluetoothProfile
import android.bluetooth.le.ScanCallback
import android.bluetooth.le.ScanResult
import android.bluetooth.le.ScanSettings
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.MethodChannel
import java.util.UUID
import java.util.ArrayDeque
import java.util.concurrent.ConcurrentHashMap
import java.security.GeneralSecurityException

object BleScaleBridge {
    const val CHANNEL = "jesselicious/ble_scale"
    private const val REQUEST_CODE = 4272
    private const val SCAN_MS = 20_000L
    private const val CCCD = "00002902-0000-1000-8000-00805f9b34fb"

    private var activity: Activity? = null
    private var channel: MethodChannel? = null
    private var pendingPermission: MethodChannel.Result? = null
    private var scannerStop: Runnable? = null
    private var scanning = false
    private var diagnostics = false
    private var gatt: BluetoothGatt? = null
    private var credentialStore: ScaleCredentialStore? = null
    private var tuyaProvisioning: TuyaScaleProvisioning? = null
    private var selectedDriver = DRIVER_NONE
    private var tuyaSession: TuyaScaleSession? = null
    private var writeBusy = false
    private val writes = ArrayDeque<ByteArray>()
    private val handler = Handler(Looper.getMainLooper())
    private val lastSeen = ConcurrentHashMap<String, Long>()
    private val scannedAddresses = ConcurrentHashMap.newKeySet<String>()
    private val scannedDrivers = ConcurrentHashMap<String, String>()

    fun attach(activity: Activity, channel: MethodChannel) {
        this.activity = activity
        this.channel = channel
        credentialStore = ScaleCredentialStore(activity.applicationContext)
        tuyaProvisioning = credentialStore?.let {
            TuyaScaleProvisioning(activity, it) { method, arguments -> send(method, arguments) }
        }
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "status" -> result.success(status(activity))
                "requestPermissions" -> requestPermissions(activity, result)
                "startScan" -> startScan(
                    activity,
                    call.argument<Boolean>("diagnostics") == true,
                    call.argument<Boolean>("automatic") == true,
                    result,
                )
                "stopScan" -> {
                    stopScan()
                    result.success(null)
                }
                "connect" -> connect(activity, call.argument<String>("address").orEmpty(), result)
                "tuyaProvisioningStatus" -> {
                    result.success(tuyaProvisioning?.status() ?: mapOf("configured" to false))
                }
                "tuyaSendCode" -> tuyaProvisioning?.sendEmailCode(
                    call.argument<String>("email").orEmpty(),
                    call.argument<String>("countryCode").orEmpty(),
                    result,
                ) ?: result.error("unavailable", "Tuya provisioning is unavailable", null)
                "tuyaLogin" -> tuyaProvisioning?.loginWithEmailCode(
                    call.argument<String>("email").orEmpty(),
                    call.argument<String>("countryCode").orEmpty(),
                    call.argument<String>("password").orEmpty(),
                    result,
                ) ?: result.error("unavailable", "Tuya provisioning is unavailable", null)
                "tuyaCreatePairingAccount" -> tuyaProvisioning?.createPairingAccount(
                    call.argument<String>("countryCode").orEmpty(),
                    result,
                ) ?: result.error("unavailable", "Tuya provisioning is unavailable", null)
                "tuyaHomes" -> tuyaProvisioning?.homes(result)
                    ?: result.error("unavailable", "Tuya provisioning is unavailable", null)
                "tuyaStartPairing" -> tuyaProvisioning?.start(
                    call.argument<Number>("homeId")?.toLong() ?: 0,
                    call.argument<String>("address").orEmpty(),
                    result,
                ) ?: result.error("unavailable", "Tuya provisioning is unavailable", null)
                "tuyaStopPairing" -> {
                    tuyaProvisioning?.stop()
                    result.success(null)
                }
                "saveTuyaCredentials" -> saveTuyaCredentials(call, result)
                "forgetTuyaCredentials" -> {
                    credentialStore?.forget(call.argument<String>("address").orEmpty())
                    result.success(true)
                }
                "disconnect" -> {
                    disconnect()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    fun detach() {
        tuyaProvisioning?.stop()
        tuyaProvisioning = null
        stopScan()
        disconnect()
        activity = null
        channel = null
        credentialStore = null
    }

    fun onPermissionResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray): Boolean {
        if (requestCode != REQUEST_CODE) return false
        val result = pendingPermission ?: return true
        pendingPermission = null
        result.success(grantResults.isNotEmpty() && grantResults.all { it == PackageManager.PERMISSION_GRANTED })
        activity?.let { send("status", status(it)) }
        return true
    }

    private fun manager(activity: Activity): BluetoothManager? =
        activity.getSystemService(Context.BLUETOOTH_SERVICE) as? BluetoothManager

    private fun status(activity: Activity): Map<String, Any?> {
        val adapter = manager(activity)?.adapter
        return mapOf(
            "supported" to (adapter != null && activity.packageManager.hasSystemFeature(PackageManager.FEATURE_BLUETOOTH_LE)),
            "enabled" to (adapter?.isEnabled == true),
            "scanGranted" to missingPermissions(activity).isEmpty(),
            "connectGranted" to hasConnectPermission(activity),
            "scanning" to scanning,
            "pairedAddresses" to credentialStore?.savedAddresses().orEmpty(),
        )
    }

    private fun missingPermissions(activity: Activity): List<String> = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
        listOf(Manifest.permission.BLUETOOTH_SCAN, Manifest.permission.BLUETOOTH_CONNECT)
            .filter { activity.checkSelfPermission(it) != PackageManager.PERMISSION_GRANTED }
    } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
        listOf(Manifest.permission.ACCESS_FINE_LOCATION)
            .filter { activity.checkSelfPermission(it) != PackageManager.PERMISSION_GRANTED }
    } else {
        emptyList()
    }

    private fun hasConnectPermission(activity: Activity) =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.S ||
            activity.checkSelfPermission(Manifest.permission.BLUETOOTH_CONNECT) == PackageManager.PERMISSION_GRANTED

    private fun requestPermissions(activity: Activity, result: MethodChannel.Result) {
        val missing = missingPermissions(activity)
        if (missing.isEmpty()) {
            result.success(true)
            return
        }
        pendingPermission?.success(false)
        pendingPermission = result
        activity.requestPermissions(missing.toTypedArray(), REQUEST_CODE)
    }

    private fun startScan(activity: Activity, diagnostics: Boolean, automatic: Boolean, result: MethodChannel.Result) {
        if (missingPermissions(activity).isNotEmpty()) return result.error("permission", "Bluetooth permission is required", null)
        val adapter = manager(activity)?.adapter
        if (adapter == null) return result.error("unsupported", "Bluetooth LE is unavailable", null)
        if (!adapter.isEnabled) return result.error("bluetooth-off", "Turn Bluetooth on first", null)
        stopScan()
        this.diagnostics = diagnostics
        lastSeen.clear()
        scannedAddresses.clear()
        scannedDrivers.clear()
        try {
            adapter.bluetoothLeScanner.startScan(
                null,
                ScanSettings.Builder().setScanMode(
                    if (automatic) ScanSettings.SCAN_MODE_BALANCED else ScanSettings.SCAN_MODE_LOW_LATENCY,
                ).build(),
                scanCallback,
            )
            scanning = true
            send("status", status(activity))
            if (!automatic) {
                val runnable = Runnable {
                    stopScan()
                    send("status", activity.let(::status))
                }
                scannerStop = runnable
                handler.postDelayed(runnable, SCAN_MS)
            }
            result.success(true)
        } catch (error: SecurityException) {
            result.error("permission", error.message, null)
        } catch (error: Exception) {
            result.error("scan-failed", error.message, null)
        }
    }

    private fun stopScan() {
        scannerStop?.let(handler::removeCallbacks)
        scannerStop = null
        if (!scanning) return
        val adapter = activity?.let(::manager)?.adapter
        try {
            if (activity?.let(::missingPermissions)?.isEmpty() == true) adapter?.bluetoothLeScanner?.stopScan(scanCallback)
        } catch (_: Exception) {
        }
        scanning = false
    }

    private val scanCallback = object : ScanCallback() {
        override fun onScanResult(callbackType: Int, result: ScanResult) {
            val now = System.currentTimeMillis()
            val address = result.device.address
            if (now - (lastSeen[address] ?: 0L) < 1500L) return
            lastSeen[address] = now
            scannedAddresses += address
            val record = result.scanRecord
            val services = record?.serviceUuids?.map { it.uuid.toString() }?.sorted().orEmpty()
            val standard = ScaleProtocol.WSS.toString() in services || ScaleProtocol.BCS.toString() in services
            val driver = when {
                standard -> DRIVER_STANDARD
                result.device.name.equals("TY", ignoreCase = true) &&
                    ScaleProtocol.TUYA_FD50.toString() in services -> DRIVER_TUYA
                else -> DRIVER_NONE
            }
            scannedDrivers[address] = driver
            val payload = mutableMapOf<String, Any?>(
                "address" to address,
                "name" to (result.device.name ?: record?.deviceName ?: "BLE device"),
                "rssi" to result.rssi,
                "standard" to standard,
                "driver" to driver,
                "paired" to (credentialStore?.contains(address) == true),
                "serviceUuids" to services,
                "connectable" to (Build.VERSION.SDK_INT < Build.VERSION_CODES.O || result.isConnectable),
            )
            if (diagnostics) {
                payload["manufacturerData"] = record?.manufacturerSpecificData?.let { data ->
                    (0 until data.size()).map { index -> data.keyAt(index).toString() + ":" + data.valueAt(index).hex() }
                }.orEmpty()
                payload["serviceData"] = record?.serviceData?.map { (uuid, bytes) -> "$uuid:${bytes.hex()}" }.orEmpty()
            }
            send("candidate", payload)
        }

        override fun onScanFailed(errorCode: Int) {
            stopScan()
            send("error", mapOf("message" to "Bluetooth scan failed ($errorCode)"))
        }
    }

    private fun connect(activity: Activity, address: String, result: MethodChannel.Result) {
        if (!scannedAddresses.contains(address)) return result.error("invalid-device", "Select a current scan result", null)
        if (!hasConnectPermission(activity)) return result.error("permission", "Bluetooth connection permission is required", null)
        val driver = scannedDrivers[address] ?: DRIVER_NONE
        if (driver == DRIVER_NONE) {
            result.success("unsupported")
            return
        }
        val credentials = if (driver == DRIVER_TUYA) credentialStore?.load(address) else null
        if (driver == DRIVER_TUYA && credentials == null) {
            result.success("credentials-required")
            return
        }
        val adapter = manager(activity)?.adapter ?: return result.error("unsupported", "Bluetooth is unavailable", null)
        stopScan()
        disconnect()
        if (credentials != null && credentials.securityLevel == null) {
            val provisioning = tuyaProvisioning
                ?: return result.error("unavailable", "Tuya security discovery is unavailable", null)
            provisioning.discoverSecurityLevel(address) { level, message ->
                if (level != 0 && level != 2) {
                    send("error", mapOf("message" to (message ?: "This scale requires a Tuya SDK security upgrade")))
                    return@discoverSecurityLevel
                }
                try {
                    credentialStore?.save(address, credentials.copy(securityLevel = level))
                        ?: throw IllegalStateException("Credential storage is unavailable")
                    connectGatt(activity, adapter, address, driver)
                } catch (error: GeneralSecurityException) {
                    send("error", mapOf("message" to (error.message ?: "Could not save scale credentials")))
                } catch (error: IllegalArgumentException) {
                    send("error", mapOf("message" to (error.message ?: "Invalid scale data")))
                } catch (error: IllegalStateException) {
                    send("error", mapOf("message" to (error.message ?: "Could not connect to the scale")))
                } catch (error: SecurityException) {
                    send("error", mapOf("message" to (error.message ?: "Could not connect to the scale")))
                }
            }
            result.success("connecting")
            return
        }
        try {
            connectGatt(activity, adapter, address, driver)
            result.success("connecting")
        } catch (error: IllegalArgumentException) {
            result.error("invalid-device", "The scanned Bluetooth address is invalid", null)
        } catch (error: SecurityException) {
            result.error("permission", error.message, null)
        } catch (error: IllegalStateException) {
            result.error("connection-failed", error.message, null)
        }
    }

    private fun connectGatt(activity: Activity, adapter: BluetoothAdapter, address: String, driver: String) {
        selectedDriver = driver
        val device = adapter.getRemoteDevice(address)
        gatt = device.connectGatt(activity, false, gattCallback)
            ?: throw IllegalStateException("Bluetooth connection could not be started")
    }

    private fun disconnect() {
        tuyaProvisioning?.cancelSecurityScan()
        val old = gatt
        gatt = null
        try {
            old?.disconnect()
            old?.close()
        } catch (_: Exception) {
        }
        tuyaSession?.stop()
        tuyaSession = null
        writes.clear()
        writeBusy = false
        selectedDriver = DRIVER_NONE
    }

    private val gattCallback = object : BluetoothGattCallback() {
        override fun onConnectionStateChange(gatt: BluetoothGatt, status: Int, newState: Int) {
            if (gatt !== BleScaleBridge.gatt) return
            if (status != BluetoothGatt.GATT_SUCCESS) {
                send("error", mapOf("message" to "Bluetooth scale connection failed"))
                disconnect()
                return
            }
            if (newState == BluetoothProfile.STATE_CONNECTED) {
                send("status", mapOf("state" to "connected"))
                try {
                    gatt.discoverServices()
                } catch (_: SecurityException) {
                    send("error", mapOf("message" to "Bluetooth permission is required"))
                }
            } else if (newState == BluetoothProfile.STATE_DISCONNECTED) {
                send("status", mapOf("state" to "disconnected"))
                disconnect()
            }
        }

        override fun onServicesDiscovered(gatt: BluetoothGatt, status: Int) {
            if (gatt !== BleScaleBridge.gatt) return
            if (status != BluetoothGatt.GATT_SUCCESS) {
                send("error", mapOf("message" to "Could not read the scale services"))
                return
            }
            val characteristic = if (selectedDriver == DRIVER_TUYA) {
                gatt.getService(ScaleProtocol.TUYA_FD50)?.getCharacteristic(ScaleProtocol.TUYA_NOTIFY)
            } else {
                gatt.getService(ScaleProtocol.WSS)?.getCharacteristic(ScaleProtocol.WEIGHT_MEASUREMENT)
                    ?: gatt.getService(ScaleProtocol.BCS)?.getCharacteristic(ScaleProtocol.BODY_COMPOSITION_MEASUREMENT)
            }
            if (characteristic == null) {
                send("error", mapOf("message" to "This Bluetooth device needs a specific scale driver"))
                disconnect()
                return
            }
            try {
                gatt.setCharacteristicNotification(characteristic, true)
                val descriptor = characteristic.getDescriptor(UUID.fromString(CCCD))
                descriptor?.value = if (characteristic.properties and BluetoothGattCharacteristic.PROPERTY_INDICATE != 0) {
                    BluetoothGattDescriptor.ENABLE_INDICATION_VALUE
                } else {
                    BluetoothGattDescriptor.ENABLE_NOTIFICATION_VALUE
                }
                if (descriptor == null || !gatt.writeDescriptor(descriptor)) {
                    send("error", mapOf<String, Any?>("message" to "The scale notification could not be enabled"))
                    disconnect()
                }
            } catch (error: SecurityException) {
                send("error", mapOf<String, Any?>("message" to (error.message ?: "Bluetooth permission is required")))
                disconnect()
            }
        }

        @Deprecated("Deprecated in Java")
        override fun onDescriptorWrite(gatt: BluetoothGatt, descriptor: BluetoothGattDescriptor, status: Int) {
            if (gatt !== BleScaleBridge.gatt) return
            if (status != BluetoothGatt.GATT_SUCCESS) {
                send("error", mapOf<String, Any?>("message" to "The scale notification could not be enabled"))
                disconnect()
                return
            }
            if (selectedDriver == DRIVER_TUYA) {
                val credentials = credentialStore?.load(gatt.device.address)
                if (credentials == null) {
                    send("status", mapOf<String, Any?>("state" to "credentials-required"))
                    disconnect()
                    return
                }
                tuyaSession = TuyaScaleSession(
                    credentials = credentials,
                    handler = handler,
                    writePackets = ::enqueueWrites,
                    measurement = { kg, impedance, currentTimestamp, timestampSeconds ->
                        send(
                            "measurement",
                            mapOf(
                                "weightKg" to kg,
                                "impedance" to impedance,
                                "currentTimestamp" to currentTimestamp,
                                "sampleTimestamp" to timestampSeconds * 1000,
                                "source" to "silvergear-tuya",
                                "at" to System.currentTimeMillis(),
                                "address" to gatt.device.address,
                            ),
                        )
                        disconnect()
                    },
                    state = { send("status", mapOf<String, Any?>("state" to it)) },
                    error = { message, pairingRejected ->
                        send("error", mapOf<String, Any?>(
                            "message" to message,
                            "pairingRejected" to pairingRejected,
                        ))
                        disconnect()
                    },
                ).also { it.start() }
            } else {
                send("status", mapOf<String, Any?>("state" to "waiting"))
            }
        }

        @Deprecated("Deprecated in Java")
        override fun onCharacteristicChanged(gatt: BluetoothGatt, characteristic: BluetoothGattCharacteristic) {
            if (gatt !== BleScaleBridge.gatt) return
            if (selectedDriver == DRIVER_TUYA && characteristic.uuid == ScaleProtocol.TUYA_NOTIFY) {
                tuyaSession?.onNotification(characteristic.value ?: return)
                return
            }
            val measurement = ScaleDecoders.decode(characteristic.uuid, characteristic.value ?: return)
            if (measurement != null) {
                send(
                    "measurement",
                    mapOf(
                        "weightKg" to measurement.weightKg,
                        "source" to measurement.source,
                        "at" to System.currentTimeMillis(),
                        "address" to gatt.device.address,
                    ),
                )
            }
        }

        @Suppress("DEPRECATION")
        @Deprecated("Deprecated in Java")
        override fun onCharacteristicWrite(
            gatt: BluetoothGatt,
            characteristic: BluetoothGattCharacteristic,
            status: Int,
        ) {
            if (gatt !== BleScaleBridge.gatt) return
            if (status != BluetoothGatt.GATT_SUCCESS) {
                send("error", mapOf<String, Any?>("message" to "Bluetooth write failed"))
                disconnect()
                return
            }
            writeBusy = false
            writeNext()
        }
    }

    private fun saveTuyaCredentials(call: io.flutter.plugin.common.MethodCall, result: MethodChannel.Result) {
            val address = call.argument<String>("address").orEmpty()
            val store = credentialStore ?: return result.error("unavailable", "Credential storage is unavailable", null)
            try {
                store.save(
                    address,
                    TuyaScaleCredentials(
                        deviceId = call.argument<String>("deviceId").orEmpty().trim(),
                        uuid = call.argument<String>("uuid").orEmpty().trim(),
                        localKey = call.argument<String>("localKey").orEmpty().trim(),
                        secKey = call.argument<String>("secKey")?.trim().takeUnless { it.isNullOrEmpty() },
                    ),
                )
                result.success(true)
            } catch (error: IllegalArgumentException) {
                result.error("invalid-credentials", error.message, null)
            }
    }

    private fun enqueueWrites(packets: List<ByteArray>) {
        writes.addAll(packets)
        if (!writeBusy) writeNext()
    }

    @Suppress("DEPRECATION")
    private fun writeNext() {
        if (writeBusy) return
        val packet = writes.poll() ?: return
        val characteristic =
            gatt?.getService(ScaleProtocol.TUYA_FD50)?.getCharacteristic(ScaleProtocol.TUYA_WRITE)
                ?: run {
                    send("error", mapOf<String, Any?>("message" to "The scale write characteristic is unavailable"))
                    disconnect()
                    return
                }
        try {
            characteristic.writeType = BluetoothGattCharacteristic.WRITE_TYPE_NO_RESPONSE
            characteristic.value = packet
            writeBusy = gatt?.writeCharacteristic(characteristic) == true
            if (!writeBusy) {
                send("error", mapOf<String, Any?>("message" to "Bluetooth write could not be started"))
                disconnect()
            }
        } catch (_: SecurityException) {
            send("error", mapOf<String, Any?>("message" to "Bluetooth permission is required"))
            disconnect()
        }
    }

    private fun send(method: String, arguments: Any?) {
        activity?.runOnUiThread { channel?.invokeMethod(method, arguments) }
    }

    private fun ByteArray.hex(): String = joinToString("") { "%02x".format(it.toInt() and 0xff) }

    private const val DRIVER_NONE = "unsupported"
    private const val DRIVER_STANDARD = "standard"
    private const val DRIVER_TUYA = "silvergear-tuya"
}
