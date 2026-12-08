/*
 * Jesselicious adaptation of Tuya BLE protocol helpers from
 * openScale PR #1559 by d1373rgamedev:
 * https://github.com/oliexdev/openScale/pull/1559
 * Copyright (C) 2026 openScale contributors.
 *
 * This file is distributed under the GNU General Public License v3 or later.
 */
package com.jesselicious.app.scale

import java.security.MessageDigest
import java.security.SecureRandom
import javax.crypto.Cipher
import javax.crypto.spec.IvParameterSpec
import javax.crypto.spec.SecretKeySpec

class TuyaBleProtocolException(message: String) : Exception(message)

data class TuyaDataPoint(
    val id: Int,
    val type: Int,
    val value: Any?,
    val timestampSeconds: Long,
    val flags: Int,
)

data class TuyaBleFrame(
    val seqNum: Int,
    val responseTo: Int,
    val code: Int,
    val data: ByteArray,
)

data class TuyaDeviceInfo(
    val deviceVersion: String,
    val protocolMajor: Int,
    val protocolMinor: Int,
    val hardwareVersion: String,
    val flags: Int,
    val bound: Boolean,
    val deviceRandom: ByteArray,
    val authKey: ByteArray,
)

class TuyaSecurity(localKey: String, secKey: String? = null, useNewSecurity: Boolean = secKey != null) {
    private val localKeyBytes: ByteArray = localKey.toByteArray(Charsets.US_ASCII).also {
        require(it.size >= 6) { "Tuya local_key must be at least 6 characters" }
    }
    private val secKeyBytes: ByteArray? = secKey?.takeIf { it.isNotEmpty() }?.let {
        require(it.toByteArray(Charsets.US_ASCII).size == 16) {
            "Tuya sec_key must be exactly 16 characters"
        }
        it.toByteArray(Charsets.US_ASCII)
    }

    init {
        require(!useNewSecurity || secKeyBytes != null) { "Tuya security key is required for the new security mode" }
    }
    val protocolV2: Boolean = useNewSecurity
    val pairingLoginKey: ByteArray = localKeyBytes.copyOf(6)
    private val material: ByteArray =
        if (protocolV2) localKeyBytes + requireNotNull(secKeyBytes) else pairingLoginKey
    val loginKey: ByteArray = md5(material)
    val loginFlag: Int get() = if (protocolV2) 14 else 4
    val sessionFlag: Int get() = if (protocolV2) 15 else 5

    fun sessionKey(deviceRandom: ByteArray): ByteArray {
        require(deviceRandom.size == 6) { "Tuya device random must be 6 bytes" }
        return md5(material + deviceRandom)
    }

    private fun md5(data: ByteArray): ByteArray =
        MessageDigest.getInstance("MD5").digest(data)
}

object TuyaBleProtocol {
    // Tuya SDK capability bits: support security updates, and enable the new mode.
    fun securityLevelForCapabilities(flag: Int): Int = when {
        flag and 512 == 0 -> 0
        flag and 1024 == 0 -> 1
        else -> 2
    }

    const val CODE_DEVICE_INFO = 0x0000
    const val CODE_PAIR = 0x0001
    const val CODE_DPS = 0x0002
    const val CODE_DEVICE_STATUS = 0x0003
    const val CODE_RECEIVE_DP = 0x8001
    const val CODE_RECEIVE_TIME_DP = 0x8003
    const val CODE_RECEIVE_SIGN_DP = 0x8004
    const val CODE_RECEIVE_SIGN_TIME_DP = 0x8005
    const val CODE_RECEIVE_DP_V4 = 0x8006
    const val CODE_RECEIVE_TIME_DP_V4 = 0x8007
    const val CODE_TIME1_REQ = 0x8011
    const val CODE_TIME2_REQ = 0x8012

    const val DP_RAW = 0
    const val DP_BOOL = 1
    const val DP_VALUE = 2
    const val DP_STRING = 3
    const val DP_ENUM = 4
    const val DP_BITMAP = 5
    const val PAIR_ALREADY_PAIRED = 2
    const val GATT_MTU = 20

    private const val SEC_FLAG_AUTH = 1
    private val SEC_FLAG_LOGIN = setOf(4, 14)
    private val SEC_FLAG_SESSION = setOf(5, 15)

    fun crc16(data: ByteArray, offset: Int = 0, length: Int = data.size - offset): Int {
        var crc = 0xFFFF
        for (index in offset until offset + length) {
            crc = crc xor (data[index].toInt() and 0xFF)
            repeat(8) {
                crc = if ((crc and 1) != 0) (crc ushr 1) xor 0xA001 else crc ushr 1
            }
        }
        return crc and 0xFFFF
    }

    fun packVarint(value: Int): ByteArray {
        val out = ArrayList<Byte>(5)
        var current = value
        while (true) {
            var item = current and 0x7F
            current = current ushr 7
            if (current != 0) item = item or 0x80
            out += item.toByte()
            if (current == 0) return out.toByteArray()
        }
    }

    fun unpackVarint(data: ByteArray, position: Int): Pair<Int, Int> {
        var result = 0
        var offset = 0
        while (offset < 5) {
            if (position + offset >= data.size) throw TuyaBleProtocolException("varint truncated")
            val item = data[position + offset].toInt() and 0xFF
            result = result or ((item and 0x7F) shl (offset * 7))
            offset++
            if (item and 0x80 == 0) return result to position + offset
        }
        throw TuyaBleProtocolException("varint too long")
    }

    fun aesCbcEncrypt(key: ByteArray, iv: ByteArray, data: ByteArray): ByteArray =
        Cipher.getInstance("AES/CBC/NoPadding").apply {
            init(Cipher.ENCRYPT_MODE, SecretKeySpec(key, "AES"), IvParameterSpec(iv))
        }.doFinal(data)

    fun aesCbcDecrypt(key: ByteArray, iv: ByteArray, data: ByteArray): ByteArray =
        Cipher.getInstance("AES/CBC/NoPadding").apply {
            init(Cipher.DECRYPT_MODE, SecretKeySpec(key, "AES"), IvParameterSpec(iv))
        }.doFinal(data)

    fun buildPackets(
        seqNum: Int,
        code: Int,
        data: ByteArray,
        responseTo: Int,
        key: ByteArray,
        flag: Int,
        protocolVersion: Int,
        iv: ByteArray,
    ): List<ByteArray> {
        require(iv.size == 16) { "iv must be 16 bytes" }
        val raw = ByteArray(12 + data.size + 2)
        writeU32BE(raw, 0, seqNum)
        writeU32BE(raw, 4, responseTo)
        writeU16BE(raw, 8, code)
        writeU16BE(raw, 10, data.size)
        data.copyInto(raw, 12)
        writeU16BE(raw, 12 + data.size, crc16(raw, 0, 12 + data.size))
        val paddedLength = if (raw.size % 16 == 0) raw.size else raw.size + 16 - raw.size % 16
        val encrypted = ByteArray(1 + 16 + paddedLength)
        encrypted[0] = flag.toByte()
        iv.copyInto(encrypted, 1)
        aesCbcEncrypt(key, iv, raw.copyOf(paddedLength)).copyInto(encrypted, 17)

        val packets = ArrayList<ByteArray>()
        var source = 0
        var packetNumber = 0
        while (source < encrypted.size) {
            val header = ArrayList<Byte>(3)
            packVarint(packetNumber).forEach(header::add)
            if (packetNumber == 0) {
                packVarint(encrypted.size).forEach(header::add)
                header += ((protocolVersion and 0x0F) shl 4).toByte()
            }
            val take = minOf(GATT_MTU - header.size, encrypted.size - source)
            val packet = ByteArray(header.size + take)
            header.toByteArray().copyInto(packet)
            encrypted.copyInto(packet, header.size, source, source + take)
            packets += packet
            source += take
            packetNumber++
        }
        return packets
    }

    fun buildDeviceInfoRequestPayload(): ByteArray = byteArrayOf(0x00, 0xF3.toByte())

    fun buildPairPayload(uuid: String, pairingLoginKey: ByteArray, deviceId: String): ByteArray {
        val payload =
            uuid.toByteArray(Charsets.US_ASCII) +
                pairingLoginKey +
                deviceId.toByteArray(Charsets.US_ASCII)
        return if (payload.size < 44) payload.copyOf(44) else payload
    }

    fun randomIv(): ByteArray = ByteArray(16).also { SecureRandom().nextBytes(it) }

    class FrameReassembler {
        private var buffer: ByteArray? = null
        private var expectedLength = 0
        private var expectedPacket = 0

        fun reset() {
            buffer = null
            expectedLength = 0
            expectedPacket = 0
        }

        fun feed(chunk: ByteArray): ByteArray? {
            var (packet, position) = unpackVarint(chunk, 0)
            if (packet < expectedPacket) {
                if (packet != 0) return null
                reset()
            }
            if (packet != expectedPacket) {
                reset()
                return null
            }
            var target = if (packet == 0) {
                val (length, afterLength) = unpackVarint(chunk, position)
                expectedLength = length
                position = afterLength + 1
                ByteArray(0)
            } else {
                buffer ?: return null
            }
            target += chunk.copyOfRange(position, chunk.size)
            buffer = target
            expectedPacket++
            if (target.size > expectedLength) {
                reset()
                return null
            }
            if (target.size != expectedLength) return null
            reset()
            return target
        }
    }

    fun parseFrame(frame: ByteArray, keyLookup: (Int) -> ByteArray?): TuyaBleFrame {
        if (frame.size < 18) throw TuyaBleProtocolException("frame too short (${frame.size} bytes)")
        val flag = frame[0].toInt() and 0xFF
        val key = keyLookup(flag) ?: throw TuyaBleProtocolException("unknown security flag $flag")
        val raw = aesCbcDecrypt(key, frame.copyOfRange(1, 17), frame.copyOfRange(17, frame.size))
        val sequence = readU32BE(raw, 0)
        val responseTo = readU32BE(raw, 4)
        val code = readU16BE(raw, 8)
        val length = readU16BE(raw, 10)
        val end = 12 + length
        if (raw.size < end) throw TuyaBleProtocolException("payload shorter than announced")
        if (raw.size >= end + 2 && crc16(raw, 0, end) != readU16BE(raw, end)) {
            throw TuyaBleProtocolException("CRC mismatch in frame")
        }
        return TuyaBleFrame(sequence, responseTo, code, raw.copyOfRange(12, end))
    }

    fun keyLookup(
        security: TuyaSecurity,
        sessionKey: ByteArray?,
        authKey: ByteArray?,
    ): (Int) -> ByteArray? = { flag ->
        when {
            flag == SEC_FLAG_AUTH -> authKey
            flag in SEC_FLAG_LOGIN -> security.loginKey
            flag in SEC_FLAG_SESSION -> sessionKey
            else -> null
        }
    }

    fun parseDeviceInfo(data: ByteArray): TuyaDeviceInfo {
        if (data.size < 46) throw TuyaBleProtocolException("device info too short (${data.size} bytes)")
        return TuyaDeviceInfo(
            deviceVersion = "${data[0].toInt() and 0xFF}.${data[1].toInt() and 0xFF}",
            protocolMajor = data[2].toInt() and 0xFF,
            protocolMinor = data[3].toInt() and 0xFF,
            hardwareVersion = "${data[12].toInt() and 0xFF}.${data[13].toInt() and 0xFF}",
            flags = data[4].toInt() and 0xFF,
            bound = (data[5].toInt() and 0xFF) != 0,
            deviceRandom = data.copyOfRange(6, 12),
            authKey = data.copyOfRange(14, 46),
        )
    }

    fun parseDatapoints(
        data: ByteArray,
        start: Int,
        lengthSize: Int,
        timestampSeconds: Long,
        flags: Int = 0,
    ): List<TuyaDataPoint> {
        val output = ArrayList<TuyaDataPoint>()
        var position = start
        val headerSize = 2 + lengthSize
        while (data.size - position >= headerSize) {
            val id = data[position].toInt() and 0xFF
            val type = data[position + 1].toInt() and 0xFF
            if (type > DP_BITMAP) throw TuyaBleProtocolException("unknown datapoint type $type")
            var valueLength = 0
            repeat(lengthSize) { index ->
                valueLength = (valueLength shl 8) or (data[position + 2 + index].toInt() and 0xFF)
            }
            val valuePosition = position + 2 + lengthSize
            if (valuePosition + valueLength > data.size) {
                throw TuyaBleProtocolException("datapoint value shorter than announced")
            }
            val raw = data.copyOfRange(valuePosition, valuePosition + valueLength)
            val value: Any? = when (type) {
                DP_RAW, DP_BITMAP -> raw
                DP_BOOL -> readU32BE(raw, 0, raw.size) != 0
                DP_VALUE, DP_ENUM -> readSignedBE(raw)
                else -> String(raw, Charsets.UTF_8)
            }
            output += TuyaDataPoint(id, type, value, timestampSeconds, flags)
            position = valuePosition + valueLength
        }
        return output
    }

    fun parseTimestamp(data: ByteArray, start: Int): Pair<Long, Int> {
        if (start >= data.size) throw TuyaBleProtocolException("timestamp missing")
        val type = data[start].toInt() and 0xFF
        val position = start + 1
        return when (type) {
            0 -> {
                if (position + 13 > data.size) throw TuyaBleProtocolException("timestamp truncated")
                val millis = String(data, position, 13, Charsets.US_ASCII).toLongOrNull()
                    ?: throw TuyaBleProtocolException("timestamp malformed")
                millis / 1000 to position + 13
            }
            1 -> {
                if (position + 4 > data.size) throw TuyaBleProtocolException("timestamp truncated")
                readU32BE(data, position).toLong() to position + 4
            }
            else -> throw TuyaBleProtocolException("unknown timestamp type $type")
        }
    }

    private fun writeU32BE(out: ByteArray, offset: Int, value: Int) {
        out[offset] = ((value ushr 24) and 0xFF).toByte()
        out[offset + 1] = ((value ushr 16) and 0xFF).toByte()
        out[offset + 2] = ((value ushr 8) and 0xFF).toByte()
        out[offset + 3] = (value and 0xFF).toByte()
    }

    private fun writeU16BE(out: ByteArray, offset: Int, value: Int) {
        out[offset] = ((value ushr 8) and 0xFF).toByte()
        out[offset + 1] = (value and 0xFF).toByte()
    }

    private fun readU32BE(data: ByteArray, offset: Int, length: Int = 4): Int {
        var result = 0
        repeat(length) { index ->
            result = (result shl 8) or (data[offset + index].toInt() and 0xFF)
        }
        return result
    }

    private fun readU16BE(data: ByteArray, offset: Int): Int =
        ((data[offset].toInt() and 0xFF) shl 8) or (data[offset + 1].toInt() and 0xFF)

    private fun readSignedBE(data: ByteArray): Int {
        var result = 0
        data.forEach { byte ->
            result = (result shl 8) or (byte.toInt() and 0xFF)
        }
        val bits = data.size * 8
        if (bits < 32 && result and (1 shl (bits - 1)) != 0) {
            result = result or (-1 shl bits)
        }
        return result
    }
}
