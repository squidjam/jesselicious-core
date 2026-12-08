/*
 * Jesselicious adaptation of openScale PR #1559's Silvergear handler by d1373rgamedev.
 * Copyright (C) 2026 openScale contributors.
 *
 * Distributed under GPL-3.0-or-later.
 */
package com.jesselicious.app.scale

import android.os.Handler
import android.util.Log
import com.jesselicious.app.BuildConfig
import java.util.Calendar
import java.util.TimeZone
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.atomic.AtomicBoolean
import java.util.concurrent.atomic.AtomicInteger
import java.util.concurrent.atomic.AtomicLong

private const val TIMESTAMP_TOLERANCE_SECONDS = 300L

internal data class WeightSample(
    val kg: Double,
    val receivedAtMillis: Long,
    val timestampSeconds: Long,
    val hasDeviceTimestamp: Boolean = true,
) {
    val hasCurrentTimestamp: Boolean
        get() = timestampSeconds in
            (receivedAtMillis / 1000 - TIMESTAMP_TOLERANCE_SECONDS)..
            (receivedAtMillis / 1000 + TIMESTAMP_TOLERANCE_SECONDS)
    val hasRecentDeviceTimestamp: Boolean
        get() = hasDeviceTimestamp && hasCurrentTimestamp
}

// Prefer a recent device timestamp; some scales also repeat data with an unset clock.
internal fun selectWeightSample(samples: Collection<WeightSample>): WeightSample? =
    samples.maxWithOrNull(compareBy<WeightSample> { it.hasCurrentTimestamp }.thenBy { it.receivedAtMillis })

internal fun selectFreshWeightSample(samples: Collection<WeightSample>, nowMillis: Long): WeightSample? {
    val nowSeconds = nowMillis / 1000
    return selectWeightSample(samples.filter {
        it.hasDeviceTimestamp && it.timestampSeconds in (nowSeconds - 30)..(nowSeconds + 30)
    })
}

class TuyaScaleSession(
    private val credentials: TuyaScaleCredentials,
    private val handler: Handler,
    private val writePackets: (List<ByteArray>) -> Unit,
    private val measurement: (Double, Double?, Boolean, Long) -> Unit,
    private val state: (String) -> Unit,
    private val error: (String, Boolean) -> Unit,
) {
    private val security = try {
        require(credentials.securityLevel == 0 || credentials.securityLevel == 2) {
            "Tuya security mode is unavailable or requires an SDK upgrade"
        }
        TuyaSecurity(credentials.localKey, credentials.secKey, credentials.securityLevel == 2)
    } catch (exception: IllegalArgumentException) {
        error(exception.message ?: "Invalid Tuya credentials", false)
        null
    }
    private val reassembler = TuyaBleProtocol.FrameReassembler()
    private val sequence = AtomicInteger(1)
    private val pending = ConcurrentHashMap<Int, PendingRequest>()
    private val startedAt = AtomicLong(System.currentTimeMillis())
    private val lastChange = AtomicLong(0L)
    private val changed = AtomicBoolean(false)
    private val published = AtomicBoolean(false)
    private val active = AtomicBoolean(false)
    private val weights = ConcurrentHashMap<Int, WeightSample>()
    private val impedances = ConcurrentHashMap<Int, Double>()
    private val impedanceTimes = ConcurrentHashMap<Int, Long>()
    private val earlyImpedances = ConcurrentHashMap<Int, Double>()
    private val earlyImpedanceTimes = ConcurrentHashMap<Int, Long>()
    private var sessionKey: ByteArray? = null
    private var authKey: ByteArray? = null
    private var protocolVersion = 2

    fun start() {
        val security = security ?: return
        if (BuildConfig.DEBUG) Log.d(TAG, "Starting device-info request; security-key present=${security.protocolV2}")
        active.set(true)
        startedAt.set(System.currentTimeMillis())
        sendRequest(
            code = TuyaBleProtocol.CODE_DEVICE_INFO,
            data = TuyaBleProtocol.buildDeviceInfoRequestPayload(),
            key = security.loginKey,
            flag = security.loginFlag,
            fatal = true,
        ) {
            pair()
        }
    }

    fun stop() {
        active.set(false)
        pending.values.forEach { handler.removeCallbacks(it.timeout) }
        pending.clear()
        handler.removeCallbacks(stability)
        handler.removeCallbacks(statusPoll)
        reassembler.reset()
    }

    fun onNotification(data: ByteArray) {
        val security = security ?: return
        if (BuildConfig.DEBUG) Log.d(TAG, "Notification received; bytes=${data.size}")
        val frameBytes = try {
            reassembler.feed(data) ?: return
        } catch (exception: TuyaBleProtocolException) {
            reassembler.reset()
            error("Bad Tuya packet: ${exception.message}", false)
            return
        }
        val frame = try {
            TuyaBleProtocol.parseFrame(
                frameBytes,
                TuyaBleProtocol.keyLookup(security, sessionKey, authKey),
            )
        } catch (exception: Exception) {
            error("Could not decrypt Tuya packet: ${exception.message}", false)
            return
        }
        dispatch(frame)
        if (BuildConfig.DEBUG) Log.d(TAG, "Frame received; code=${frame.code}, responseTo=${frame.responseTo}")
    }

    private fun pair() {
        val security = security ?: return
        val key = sessionKey ?: return fail("Tuya device did not provide a session key")
        sendRequest(
            code = TuyaBleProtocol.CODE_PAIR,
            data = TuyaBleProtocol.buildPairPayload(
                credentials.uuid,
                security.pairingLoginKey,
                credentials.deviceId,
            ),
            key = key,
            flag = security.sessionFlag,
            fatal = true,
        ) { result ->
            if (result != 0 && result != TuyaBleProtocol.PAIR_ALREADY_PAIRED) {
                fail("Tuya pairing was rejected ($result)", pairingRejected = true)
                return@sendRequest
            }
            state("waiting")
            handler.postDelayed(stability, STABILITY_TICK_MS)
            handler.postDelayed(statusPoll, STATUS_POLL_MS)
        }
    }

    private fun dispatch(frame: TuyaBleFrame) {
        var result = 0
        when (frame.code) {
            TuyaBleProtocol.CODE_DEVICE_INFO -> {
                try {
                    val info = TuyaBleProtocol.parseDeviceInfo(frame.data)
                    protocolVersion = info.protocolMajor
                    sessionKey = security?.sessionKey(info.deviceRandom)
                    authKey = info.authKey
                } catch (exception: TuyaBleProtocolException) {
                    fail(exception.message ?: "Invalid Tuya device information")
                    return
                }
            }
            TuyaBleProtocol.CODE_PAIR, TuyaBleProtocol.CODE_DEVICE_STATUS -> {
                if (frame.data.isNotEmpty()) result = frame.data[0].toInt() and 0xFF
            }
            TuyaBleProtocol.CODE_TIME1_REQ -> respondTime1(frame.seqNum)
            TuyaBleProtocol.CODE_TIME2_REQ -> respondTime2(frame.seqNum)
            TuyaBleProtocol.CODE_RECEIVE_DP -> {
                handleDatapoints(frame.data, 0, 1, 0)
                respond(frame.code, ByteArray(0), frame.seqNum)
            }
            TuyaBleProtocol.CODE_RECEIVE_SIGN_DP -> handleSigned(frame.data, false, frame.seqNum)
            TuyaBleProtocol.CODE_RECEIVE_TIME_DP -> handleTimed(frame.data, frame.seqNum)
            TuyaBleProtocol.CODE_RECEIVE_SIGN_TIME_DP -> handleSigned(frame.data, true, frame.seqNum)
            TuyaBleProtocol.CODE_RECEIVE_DP_V4 -> handleV4(frame.data, false, frame.seqNum)
            TuyaBleProtocol.CODE_RECEIVE_TIME_DP_V4 -> handleV4(frame.data, true, frame.seqNum)
        }
        if (frame.responseTo == 0) return
        val request = pending.remove(frame.responseTo) ?: return
        handler.removeCallbacks(request.timeout)
        request.complete(result)
    }

    private fun handleSigned(data: ByteArray, timed: Boolean, sequence: Int) {
        if (data.size < 3) return
        val responseTo = (data[0].toInt() and 0xFF shl 8) or (data[1].toInt() and 0xFF)
        val flags = data[2].toInt() and 0xFF
        val timestamp = if (timed) {
            try {
                TuyaBleProtocol.parseTimestamp(data, 3)
            } catch (_: TuyaBleProtocolException) {
                return
            }
        } else {
            null
        }
        handleDatapoints(data, timestamp?.second ?: 3, 1, flags, timestamp?.first)
        val response = byteArrayOf(
            ((responseTo ushr 8) and 0xFF).toByte(),
            (responseTo and 0xFF).toByte(),
            flags.toByte(),
            0,
        )
        respond(if (timed) TuyaBleProtocol.CODE_RECEIVE_SIGN_TIME_DP else TuyaBleProtocol.CODE_RECEIVE_SIGN_DP, response, sequence)
    }

    private fun handleTimed(data: ByteArray, sequence: Int) {
        try {
            val (seconds, position) = TuyaBleProtocol.parseTimestamp(data, 0)
            handleDatapoints(data, position, 1, 0, seconds)
            respond(TuyaBleProtocol.CODE_RECEIVE_TIME_DP, ByteArray(0), sequence)
        } catch (_: TuyaBleProtocolException) {
        }
    }

    private fun handleV4(data: ByteArray, timed: Boolean, responseTo: Int) {
        if (data.size < (if (timed) 8 else 7) || data[0].toInt() != 0) return
        val sendFlags = data[5].toInt() and 0xFF
        val mode = data[6].toInt() and 0xFF
        try {
            val timestamp = if (timed) TuyaBleProtocol.parseTimestamp(data, 7) else null
            handleDatapoints(data, timestamp?.second ?: 7, 2, mode, timestamp?.first)
            if (sendFlags and 0x80 == 0) {
                val code =
                    if (timed) TuyaBleProtocol.CODE_RECEIVE_TIME_DP_V4 else TuyaBleProtocol.CODE_RECEIVE_DP_V4
                respond(code, data.copyOfRange(0, if (timed) timestamp!!.second else 7) + byteArrayOf(0), responseTo)
            }
        } catch (_: TuyaBleProtocolException) {
        }
    }

    private fun handleDatapoints(
        data: ByteArray,
        start: Int,
        lengthSize: Int,
        flags: Int,
        timestamp: Long? = null,
    ) {
        val now = System.currentTimeMillis()
        val points = try {
            TuyaBleProtocol.parseDatapoints(data, start, lengthSize, timestamp ?: now / 1000, flags)
        } catch (_: TuyaBleProtocolException) {
            return
        }
        for (point in points) {
            when (point.id) {
                1, 9 -> {
                    val value = (point.value as? Number)?.toDouble()?.div(100.0) ?: continue
                    val sample = WeightSample(value, now, point.timestampSeconds, timestamp != null)
                    val previous = weights.put(point.id, sample)?.kg
                    if (previous == null) {
                        if (value >= MIN_WEIGHT_KG) {
                            changed.set(true)
                            lastChange.set(now)
                        }
                    } else if (previous != value) {
                        lastChange.set(now)
                    }
                }
                7 -> {
                    val impedance = (point.value as? Number)?.toDouble() ?: continue
                    if (now - startedAt.get() >= ARM_DELAY_MS) {
                        impedances[point.id] = impedance
                        impedanceTimes[point.id] = now
                    } else if (impedance > 0) {
                        earlyImpedances[point.id] = impedance
                        earlyImpedanceTimes[point.id] = now
                    }
                }
            }
        }
    }

    private val stability = object : Runnable {
        override fun run() {
            if (!active.get() || published.get()) return
            val now = System.currentTimeMillis()
            if (changed.get() && now >= startedAt.get() + ARM_DELAY_MS) {
                val reference = maxOf(lastChange.get(), startedAt.get() + ARM_DELAY_MS)
                if (now - reference >= STABLE_AFTER_MS) {
                    if (publishStable(now)) return
                }
            }
            handler.postDelayed(this, STABILITY_TICK_MS)
        }
    }

    private val statusPoll = object : Runnable {
        override fun run() {
            if (!active.get() || published.get()) return
            sendRequest(
                code = TuyaBleProtocol.CODE_DEVICE_STATUS,
                data = ByteArray(0),
                key = sessionKey ?: return,
                flag = security?.sessionFlag ?: return,
                fatal = false,
            )
            handler.postDelayed(this, STATUS_POLL_MS)
        }
    }

    private fun publishStable(now: Long): Boolean {
        val sample = selectFreshWeightSample(weights.values, now) ?: return false
        val kg = sample.kg
        if (kg < MIN_WEIGHT_KG) return false
        if (!published.compareAndSet(false, true)) return true
        val impedance = impedanceTimes.entries.maxByOrNull { it.value }?.key?.let(impedances::get)
            ?: earlyImpedanceTimes.entries.maxByOrNull { it.value }?.key?.let(earlyImpedances::get)
        measurement(kg, impedance?.takeIf { it > 0 }, sample.hasRecentDeviceTimestamp, sample.timestampSeconds)
        return true
    }

    private fun sendRequest(
        code: Int,
        data: ByteArray,
        key: ByteArray,
        flag: Int,
        fatal: Boolean,
        complete: (Int) -> Unit = {},
    ) {
        val sequence = sequence.getAndIncrement()
        val timeout = Runnable {
            pending.remove(sequence)
            if (fatal) fail("Tuya request timed out (0x%04x)".format(code))
        }
        pending[sequence] = PendingRequest(timeout, complete)
        handler.postDelayed(timeout, RESPONSE_TIMEOUT_MS)
        send(sequence, code, data, 0, key, flag)
    }

    private fun respond(code: Int, data: ByteArray, responseTo: Int) {
        val key = sessionKey ?: return
        val flag = security?.sessionFlag ?: return
        send(sequence.getAndIncrement(), code, data, responseTo, key, flag)
    }

    private fun send(
        sequence: Int,
        code: Int,
        data: ByteArray,
        responseTo: Int,
        key: ByteArray,
        flag: Int,
    ) {
        writePackets(
            TuyaBleProtocol.buildPackets(
                seqNum = sequence,
                code = code,
                data = data,
                responseTo = responseTo,
                key = key,
                flag = flag,
                protocolVersion = protocolVersion,
                iv = TuyaBleProtocol.randomIv(),
            ),
        )
    }

    private fun respondTime1(sequence: Int) {
        val millis = System.currentTimeMillis().toString().toByteArray(Charsets.US_ASCII)
        val zone = timezoneUnits()
        respond(
            TuyaBleProtocol.CODE_TIME1_REQ,
            millis + byteArrayOf(((zone ushr 8) and 0xFF).toByte(), (zone and 0xFF).toByte()),
            sequence,
        )
    }

    private fun respondTime2(sequence: Int) {
        val calendar = Calendar.getInstance()
        val zone = timezoneUnits()
        val weekday = (calendar.get(Calendar.DAY_OF_WEEK) + 5) % 7
        respond(
            TuyaBleProtocol.CODE_TIME2_REQ,
            byteArrayOf(
                (calendar.get(Calendar.YEAR) % 100).toByte(),
                (calendar.get(Calendar.MONTH) + 1).toByte(),
                calendar.get(Calendar.DAY_OF_MONTH).toByte(),
                calendar.get(Calendar.HOUR_OF_DAY).toByte(),
                calendar.get(Calendar.MINUTE).toByte(),
                calendar.get(Calendar.SECOND).toByte(),
                weekday.toByte(),
                ((zone ushr 8) and 0xFF).toByte(),
                (zone and 0xFF).toByte(),
            ),
            sequence,
        )
    }

    private fun timezoneUnits(): Int =
        TimeZone.getDefault().getOffset(System.currentTimeMillis()) / 36_000

    private fun fail(message: String, pairingRejected: Boolean = false) {
        if (!active.getAndSet(false)) return
        error(message, pairingRejected)
    }

    private data class PendingRequest(val timeout: Runnable, val complete: (Int) -> Unit)

    companion object {
        private const val ARM_DELAY_MS = 5_000L
        private const val STABLE_AFTER_MS = 3_000L
        private const val STABILITY_TICK_MS = 250L
        private const val STATUS_POLL_MS = 2_000L
        private const val RESPONSE_TIMEOUT_MS = 15_000L
        private const val MIN_WEIGHT_KG = 5.0
        private const val TAG = "JesseliciousScale"
    }
}
