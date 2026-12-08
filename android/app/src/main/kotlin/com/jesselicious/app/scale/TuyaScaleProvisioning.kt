package com.jesselicious.app.scale

import android.app.Activity
import android.os.Handler
import android.os.Looper
import android.util.Log
import com.jesselicious.app.BuildConfig
import com.thingclips.smart.android.ble.IThingBleOperator
import com.thingclips.smart.android.ble.api.BleScanResponse
import com.thingclips.smart.android.ble.api.LeScanSetting
import com.thingclips.smart.android.ble.api.ScanDeviceBean
import com.thingclips.smart.android.ble.api.ScanType
import com.thingclips.smart.android.ble.api.ConfigErrorBean
import com.thingclips.smart.home.sdk.ThingHomeSdk
import com.thingclips.smart.home.sdk.callback.IThingGetHomeListCallback
import com.thingclips.smart.home.sdk.callback.IThingHomeResultCallback
import com.thingclips.smart.home.sdk.bean.HomeBean
import com.thingclips.smart.sdk.api.IBleActivator
import com.thingclips.smart.sdk.api.IBleActivatorListener
import com.thingclips.smart.sdk.bean.BleActivatorBean
import com.thingclips.smart.sdk.bean.DeviceBean
import com.thingclips.smart.sdk.api.IResultCallback
import io.flutter.plugin.common.MethodChannel
import java.security.GeneralSecurityException
import java.util.concurrent.atomic.AtomicBoolean

class TuyaScaleProvisioning(
    private val activity: Activity,
    private val credentialStore: ScaleCredentialStore,
    private val emit: (String, Map<String, Any?>) -> Unit,
) {
    private var pairing: Pairing? = null
    private val startingActivation = AtomicBoolean(false)
    private val handler = Handler(Looper.getMainLooper())
    private var securityScan: AtomicBoolean? = null
    private var securityTimeout: Runnable? = null
    private var pairingScanTimeout: Runnable? = null

    fun discoverSecurityLevel(address: String, complete: (Int?, String?) -> Unit) {
        if (!TuyaScaleSdk.configured || !TuyaScaleSdk.initialized) {
            complete(null, "Tuya SDK is required to identify the scale's security mode")
            return
        }
        cancelSecurityScan()
        val active = AtomicBoolean(true)
        securityScan = active
        fun finish(level: Int?, message: String?) {
            if (!active.compareAndSet(true, false)) return
            handler.post {
                if (securityScan !== active) return@post
                securityTimeout?.let(handler::removeCallbacks)
                securityTimeout = null
                securityScan = null
                try {
                    bleOperator.stopLeScan()
                } catch (error: RuntimeException) {
                    complete(null, error.message ?: "Could not stop the Tuya security scan")
                    return@post
                }
                complete(level, message)
            }
        }
        val timeout = Runnable { finish(null, "Could not identify the scale's security mode; wake it and try again") }
        securityTimeout = timeout
        handler.postDelayed(timeout, SECURITY_SCAN_MS.toLong())
        val setting = LeScanSetting.Builder()
            .setTimeout(SECURITY_SCAN_MS.toLong())
            .addScanType(ScanType.SINGLE)
            .setNeedBoundResult(true)
            .build()
        try {
            bleOperator.startLeScan(setting, object : BleScanResponse {
                override fun onResult(device: ScanDeviceBean) {
                    if (device.address.orEmpty().equals(address, ignoreCase = true)) {
                        finish(TuyaBleProtocol.securityLevelForCapabilities(device.flag), null)
                    }
                }
            })
        } catch (error: RuntimeException) {
            finish(null, error.message ?: "Could not scan for the scale's security mode")
        }
    }

    fun cancelSecurityScan() {
        val scan = securityScan ?: return
        scan.set(false)
        securityScan = null
        securityTimeout?.let(handler::removeCallbacks)
        securityTimeout = null
        try {
            bleOperator.stopLeScan()
        } catch (error: SecurityException) {
            Log.w("JesseliciousScale", "Could not stop security scan", error)
        }
    }

    fun status(): Map<String, Any?> {
        val available = TuyaScaleSdk.configured && TuyaScaleSdk.initialized
        return mapOf(
            "configured" to TuyaScaleSdk.configured,
            "initialized" to TuyaScaleSdk.initialized,
            "signedIn" to (available && ThingHomeSdk.getUserInstance().isLogin),
        )
    }

    fun sendEmailCode(email: String, countryCode: String, result: MethodChannel.Result) {
        if (!ensureConfigured(result)) return
        if (email.isBlank() || countryCode.isBlank()) {
            result.error("invalid-input", "Email and country code are required", null)
            return
        }
        ThingHomeSdk.getUserInstance().sendVerifyCodeWithUserName(
            email.trim(),
            "",
            countryCode.trim(),
            LOGIN_CODE,
            object : IResultCallback {
                override fun onSuccess() = result.success(true)
                override fun onError(code: String, message: String) =
                    result.error(code.ifBlank { "tuya-code-failed" }, message, null)
            },
        )
    }

    fun loginWithEmailCode(
        email: String,
        countryCode: String,
        password: String,
        result: MethodChannel.Result,
    ) {
        if (!ensureConfigured(result)) return
        if (email.isBlank() || countryCode.isBlank() || password.isBlank()) {
            result.error("invalid-input", "Email, country code, and password are required", null)
            return
        }
        ThingHomeSdk.getUserInstance().loginWithEmail(
            countryCode.trim(),
            email.trim(),
            password,
            object : com.thingclips.smart.android.user.api.ILoginCallback {
                override fun onSuccess(user: com.thingclips.smart.android.user.bean.User) {
                    result.success(true)
                }

                override fun onError(errorCode: String, errorMessage: String) {
                    result.error(errorCode.ifBlank { "tuya-login-failed" }, errorMessage, null)
                }
            },
        )
    }

    fun homes(result: MethodChannel.Result) {
        if (!ensureConfigured(result)) return
        if (!ThingHomeSdk.getUserInstance().isLogin) {
            result.error("tuya-login-required", "Sign in to Smart Life first", null)
            return
        }
        ThingHomeSdk.getHomeManagerInstance().queryHomeList(
            object : IThingGetHomeListCallback {
                override fun onSuccess(homeList: List<HomeBean>) {
                    if (homeList.isEmpty()) {
                        ThingHomeSdk.getHomeManagerInstance().createHome(
                            "Jesselicious",
                            0.0,
                            0.0,
                            "",
                            emptyList(),
                            object : IThingHomeResultCallback {
                                override fun onSuccess(home: HomeBean) =
                                    result.success(listOf(mapOf("id" to home.homeId, "name" to "Jesselicious")))

                                override fun onError(code: String, message: String) =
                                    result.error(code.ifBlank { "tuya-home-failed" }, message, null)
                            },
                        )
                        return
                    }
                    result.success(homeList.map {
                        mapOf("id" to it.homeId, "name" to it.name.orEmpty().ifBlank { "Home" })
                    })
                }

                override fun onError(code: String, message: String) =
                    result.error(code.ifBlank { "tuya-home-failed" }, message, null)
            },
        )
    }

    fun createPairingAccount(countryCode: String, result: MethodChannel.Result) {
        if (!ensureConfigured(result)) return
        ThingHomeSdk.getUserInstance().touristRegisterAndLogin(
            countryCode.trim(),
            object : com.thingclips.smart.android.user.api.IRegisterCallback {
                override fun onSuccess(user: com.thingclips.smart.android.user.bean.User) =
                    result.success(true)

                override fun onError(code: String, message: String) =
                    result.error(code.ifBlank { "tuya-register-failed" }, message, null)
            },
        )
    }

    fun start(homeId: Long, expectedAddress: String, result: MethodChannel.Result) {
        if (!ensureConfigured(result)) return
        if (!ThingHomeSdk.getUserInstance().isLogin) {
            result.error("tuya-login-required", "Sign in to Smart Life first", null)
            return
        }
        if (homeId <= 0) {
            result.error("invalid-input", "Select a Smart Life home", null)
            return
        }
        stop()
        pairing = Pairing(homeId, expectedAddress.uppercase())
        val current = requireNotNull(pairing)
        val setting = LeScanSetting.Builder()
            .setTimeout(PAIR_SCAN_MS.toLong())
            .addScanType(ScanType.SINGLE)
            .setNeedBoundResult(true)
            .build()
        try {
            bleOperator.startLeScan(setting, scanResponse)
            if (BuildConfig.DEBUG) Log.d(TAG, "Pairing scan started")
            val timeout = Runnable {
                if (pairing === current && !startingActivation.get()) {
                    fail("Tuya could not find the reset scale. Wake it and try again.")
                }
            }
            pairingScanTimeout = timeout
            handler.postDelayed(timeout, PAIR_SCAN_MS.toLong())
            emit("status", mapOf("state" to "tuya-scanning"))
            result.success(true)
        } catch (error: Exception) {
            pairing = null
            result.error("tuya-scan-failed", error.message, null)
        }
    }

    fun stop() {
        cancelSecurityScan()
        pairingScanTimeout?.let(handler::removeCallbacks)
        pairingScanTimeout = null
        try {
            bleOperator.stopLeScan()
        } catch (_: Exception) {
        }
        pairing?.let {
            it.activator?.stopActivator(it.uuid)
        }
        pairing = null
        startingActivation.set(false)
    }

    private val bleOperator: IThingBleOperator
        get() = ThingHomeSdk.getBleOperator()

    private val scanResponse = object : BleScanResponse {
        override fun onResult(device: ScanDeviceBean) {
            val current = pairing ?: return
            val addressMatches =
                current.expectedAddress.isBlank() ||
                    device.address.orEmpty().uppercase() == current.expectedAddress
            if (BuildConfig.DEBUG) Log.d(TAG, "Pairing scan result; target=$addressMatches, bound=${device.isbind}")
            if (!addressMatches) return
            if (device.isbind) {
                if (!startingActivation.compareAndSet(false, true)) return
                val credentials = credentialStore.load(current.expectedAddress)
                val level = TuyaBleProtocol.securityLevelForCapabilities(device.flag)
                if (BuildConfig.DEBUG) Log.d(TAG, "Bound scale security level=$level")
                if (credentials == null) {
                    fail("Tuya reports this scale is already paired. Reset it into pairing mode to pair it with this app.")
                    return
                }
                if (level != 0 && level != 2) {
                    fail("This scale requires a Tuya SDK security upgrade before it can connect.")
                    return
                }
                try {
                    credentialStore.save(current.expectedAddress, credentials.copy(securityLevel = level))
                } catch (error: GeneralSecurityException) {
                    fail(error.message ?: "Could not save the scale's security mode")
                    return
                } catch (error: IllegalArgumentException) {
                    fail(error.message ?: "Invalid saved scale credentials")
                    return
                } catch (error: IllegalStateException) {
                    fail(error.message ?: "Could not save the scale's security mode")
                    return
                }
                fail("Tuya reports this scale is already paired. Its saved pairing is ready to try connecting.")
                return
            }
            if (!startingActivation.compareAndSet(false, true)) return
            pairingScanTimeout?.let(handler::removeCallbacks)
            pairingScanTimeout = null
            current.uuid = device.uuid.orEmpty()
            current.securityLevel = TuyaBleProtocol.securityLevelForCapabilities(device.flag)
            bleOperator.stopLeScan()
            emit(
                "status",
                mapOf(
                    "state" to "tuya-activating",
                    "name" to device.name,
                    "uuid" to device.uuid,
                ),
            )
            val bean = BleActivatorBean(device).apply {
                homeId = current.homeId
                uuid = device.uuid.orEmpty()
                address = device.address.orEmpty()
                productId = device.productId.orEmpty()
                deviceType = device.deviceType
                isShare = device.isShare
                timeout = ACTIVATION_MS.toLong()
            }
            val activator = ThingHomeSdk.getActivator().newBleActivator()
            current.activator = activator
            if (BuildConfig.DEBUG) Log.d(TAG, "Pairing activation started")
            activator.startActivator(bean, activationListener)
        }
    }

    private val activationListener = object : IBleActivatorListener {
        override fun onSuccess(device: DeviceBean) {
            if (BuildConfig.DEBUG) Log.d(TAG, "Pairing activation succeeded")
            saveActivatedDevice(device)
        }

        override fun onFailure(code: Int, message: String?, handle: Any?) {
            if (BuildConfig.DEBUG) Log.d(TAG, "Pairing activation failed; code=$code")
            val current = pairing
            val configError = handle as? ConfigErrorBean
            if (code == CONFIG_SERVER_DEVICE_DETAIL_ERROR && current != null && !configError?.devId.isNullOrBlank()) {
                ThingHomeSdk.getDataInstance().queryDev(
                    current.homeId,
                    configError!!.devId,
                    object : com.thingclips.smart.sdk.api.IThingDataCallback<DeviceBean> {
                        override fun onSuccess(device: DeviceBean) = saveActivatedDevice(device)
                        override fun onError(errorCode: String, errorMessage: String) =
                            fail(errorMessage.ifBlank { "Tuya pairing succeeded but credentials could not be loaded" })
                    },
                )
                return
            }
            fail(message?.takeIf { it.isNotBlank() } ?: "Tuya pairing failed ($code)")
        }

        private fun saveActivatedDevice(device: DeviceBean) {
            val current = pairing
            val devId = device.devId.orEmpty()
            val uuid = device.uuid.orEmpty()
            val localKey = device.localKey.orEmpty()
            if (current == null || devId.isBlank() || uuid.isBlank() || localKey.length < 6) {
                fail("Tuya pairing completed without usable scale credentials")
                return
            }
            val address = device.mac.orEmpty().ifBlank {
                current.expectedAddress
            }
            try {
                credentialStore.save(
                    address,
                    TuyaScaleCredentials(
                        deviceId = devId,
                        uuid = uuid,
                        localKey = localKey,
                        secKey = device.secKey?.takeIf { it.isNotBlank() },
                        securityLevel = current.securityLevel?.takeIf { it != 1 },
                    ),
                )
                emit(
                    "status",
                    mapOf(
                        "state" to "tuya-paired",
                        "address" to address,
                    ),
                )
                pairing = null
                startingActivation.set(false)
                logout()
            } catch (error: Exception) {
                fail(error.message ?: "Could not save scale credentials")
            }
        }
    }

    private fun ensureConfigured(result: MethodChannel.Result): Boolean {
        if (TuyaScaleSdk.configured && TuyaScaleSdk.initialized) return true
        result.error(
            "tuya-not-configured",
            "Tuya AppKey and AppSecret are not configured for this build",
            null,
        )
        return false
    }

    private fun fail(message: String) {
        stop()
        emit("error", mapOf("message" to message))
    }

    private fun logout() {
        ThingHomeSdk.getUserInstance().logout(
            object : com.thingclips.smart.android.user.api.ILogoutCallback {
                override fun onSuccess() = Unit
                override fun onError(code: String, message: String) = Unit
            },
        )
    }

    private data class Pairing(
        val homeId: Long,
        val expectedAddress: String,
        var uuid: String = "",
        var activator: IBleActivator? = null,
        var securityLevel: Int? = null,
    )

    companion object {
        private const val LOGIN_CODE = 2
        private const val PAIR_SCAN_MS = 120_000
        private const val SECURITY_SCAN_MS = 20_000
        private const val ACTIVATION_MS = 120_000
        private const val CONFIG_SERVER_DEVICE_DETAIL_ERROR = 116
        private const val TAG = "JesseliciousScale"
    }
}
