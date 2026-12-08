/*
 * Fixtures adapted from openScale PR #1559 by d1373rgamedev.
 * Synthetic credentials only; GPL-3.0-or-later.
 */
package com.jesselicious.app.scale

import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertThrows
import org.junit.Assert.assertTrue
import org.junit.Test

class TuyaBleProtocolTest {
    private val localKey = "testkey_123456"
    private val deviceId = "testdevice01"
    private val uuid = "0123456789abcdef"
    private val security = TuyaSecurity(localKey)
    private val random = byteArrayOf(1, 2, 3, 4, 5, 6)
    private val iv = ByteArray(16) { it.toByte() }

    @Test
    fun `derives legacy and v2 security material`() {
        assertEquals(16, security.loginKey.size)
        assertEquals(6, security.pairingLoginKey.size)
        assertFalse(security.protocolV2)
        assertEquals(4, security.loginFlag)
        assertEquals(5, security.sessionFlag)

        val v2 = TuyaSecurity(localKey, "0123456789abcdef")
        assertTrue(v2.protocolV2)
        assertEquals(14, v2.loginFlag)
        assertEquals(15, v2.sessionFlag)
        assertNotEquals(security.loginKey.toList(), v2.loginKey.toList())
    }

    @Test
    fun `uses advertised security mode even when a security key exists`() {
        val secret = "0123456789abcdef"
        val legacy = TuyaSecurity(localKey, secret, useNewSecurity = false)
        assertEquals(4, legacy.loginFlag)
        assertArrayEquals(security.loginKey, legacy.loginKey)
        assertEquals(0, TuyaBleProtocol.securityLevelForCapabilities(0))
        assertEquals(1, TuyaBleProtocol.securityLevelForCapabilities(512))
        assertEquals(2, TuyaBleProtocol.securityLevelForCapabilities(512 or 1024))
        assertThrows(IllegalArgumentException::class.java) {
            TuyaSecurity(localKey, null, useNewSecurity = true)
        }
    }

    @Test
    fun `encodes varints and rejects truncation`() {
        assertArrayEquals(byteArrayOf(0x80.toByte(), 0x01), TuyaBleProtocol.packVarint(128))
        assertEquals(128 to 2, TuyaBleProtocol.unpackVarint(byteArrayOf(0x80.toByte(), 0x01), 0))
        assertThrows(TuyaBleProtocolException::class.java) {
            TuyaBleProtocol.unpackVarint(byteArrayOf(0x80.toByte()), 0)
        }
    }

    @Test
    fun `frames round trip through GATT chunks and CRC`() {
        val packets = TuyaBleProtocol.buildPackets(
            9,
            TuyaBleProtocol.CODE_DEVICE_STATUS,
            ByteArray(0),
            0,
            security.sessionKey(random),
            security.sessionFlag,
            3,
            iv,
        )
        assertTrue(packets.all { it.size <= TuyaBleProtocol.GATT_MTU })
        val reassembler = TuyaBleProtocol.FrameReassembler()
        val encrypted = packets.mapNotNull(reassembler::feed).single()
        val frame = TuyaBleProtocol.parseFrame(encrypted) {
            if (it == security.sessionFlag) security.sessionKey(random) else null
        }
        assertEquals(9, frame.seqNum)
        assertEquals(0, frame.responseTo)
        assertEquals(TuyaBleProtocol.CODE_DEVICE_STATUS, frame.code)
        assertEquals(0, frame.data.size)
        assertEquals(0x4B37, TuyaBleProtocol.crc16("123456789".toByteArray()))
    }

    @Test
    fun `pair payload contains uuid key prefix and device id`() {
        val payload = TuyaBleProtocol.buildPairPayload(uuid, security.pairingLoginKey, deviceId)
        assertEquals(44, payload.size)
        assertArrayEquals(uuid.toByteArray(), payload.copyOfRange(0, uuid.length))
        assertArrayEquals(
            security.pairingLoginKey,
            payload.copyOfRange(uuid.length, uuid.length + 6),
        )
    }

    @Test
    fun `device info derives a six byte random seed`() {
        val payload = ByteArray(46)
        payload[0] = 1
        payload[1] = 2
        payload[2] = 3
        payload[3] = 1
        payload[5] = 1
        random.copyInto(payload, 6)
        payload[12] = 1
        val info = TuyaBleProtocol.parseDeviceInfo(payload)
        assertEquals("1.2", info.deviceVersion)
        assertEquals("3.1", "${info.protocolMajor}.${info.protocolMinor}")
        assertTrue(info.bound)
        assertArrayEquals(random, info.deviceRandom)
    }

    @Test
    fun `classic and v4 datapoints parse weight realtime and impedance`() {
        val classic = byteArrayOf(1, 2, 4) + int32(8960) +
            byteArrayOf(9, 2, 4) + int32(8810) +
            byteArrayOf(7, 2, 2) + int16(851)
        val values = TuyaBleProtocol.parseDatapoints(classic, 0, 1, 1_700_000_000L)
        assertEquals(listOf(1, 9, 7), values.map { it.id })
        assertEquals(8960, values[0].value)
        assertEquals(8810, values[1].value)
        assertEquals(851, values[2].value)

        val v4 = byteArrayOf(0, 0, 0, 0, 0, 0x80.toByte(), 0) +
            byteArrayOf(1, 2) + int16(4) + int32(8960)
        assertEquals(8960, TuyaBleProtocol.parseDatapoints(v4, 7, 2, 1_700_000_000L).single().value)
    }

    @Test
    fun `prefers current weight over later datapoint with invalid timestamp`() {
        val now = 1_700_000_000_000L
        val current = WeightSample(80.0, now, now / 1000)
        val invalidTimestamp = WeightSample(15.0, now + 5_000, 22)
        assertEquals(current, selectWeightSample(listOf(current, invalidTimestamp)))
    }

    @Test
    fun `an arrival timestamp is not a recent device timestamp`() {
        val now = 1_700_000_000_000L
        val untimed = WeightSample(80.0, now, now / 1000, hasDeviceTimestamp = false)
        assertEquals(true, untimed.hasCurrentTimestamp)
        assertEquals(false, untimed.hasRecentDeviceTimestamp)
        assertEquals(true, untimed.copy(hasDeviceTimestamp = true).hasRecentDeviceTimestamp)
    }

    @Test
    fun `only recent device readings are eligible for publication`() {
        val now = 1_700_000_000_000L
        val stale = WeightSample(15.0, now, now / 1000 - 31)
        val untimed = WeightSample(80.0, now, now / 1000, hasDeviceTimestamp = false)
        val current = WeightSample(82.0, now, now / 1000)
        assertEquals(null, selectFreshWeightSample(listOf(stale, untimed), now))
        assertEquals(current, selectFreshWeightSample(listOf(stale, untimed, current), now))
        assertEquals(current, selectFreshWeightSample(listOf(current), now + 30_000))
        assertEquals(null, selectFreshWeightSample(listOf(current), now + 31_000))
    }

    @Test
    fun `selects latest arrival when timestamps have equal reliability`() {
        val now = 1_700_000_000_000L
        val first = WeightSample(80.0, now, 0)
        val second = WeightSample(81.0, now + 1_000, 0)
        assertEquals(second, selectWeightSample(listOf(first, second)))
        assertEquals(null, selectWeightSample(emptyList()))
    }

    @Test
    fun `corrupt or truncated frames are rejected`() {
        val packets = TuyaBleProtocol.buildPackets(
            10,
            TuyaBleProtocol.CODE_DEVICE_STATUS,
            ByteArray(0),
            0,
            security.sessionKey(random),
            security.sessionFlag,
            3,
            iv,
        )
        val reassembler = TuyaBleProtocol.FrameReassembler()
        val frame = packets.mapNotNull(reassembler::feed).single()
        frame[frame.lastIndex] = (frame.last().toInt() xor 0xFF).toByte()
        assertThrows(TuyaBleProtocolException::class.java) {
            TuyaBleProtocol.parseFrame(frame) {
                if (it == security.sessionFlag) security.sessionKey(random) else null
            }
        }
        assertThrows(TuyaBleProtocolException::class.java) {
            TuyaBleProtocol.parseDatapoints(byteArrayOf(1, 2, 4, 0x11, 0x22), 0, 1, 0)
        }
    }

    private fun int32(value: Int): ByteArray = byteArrayOf(
        ((value ushr 24) and 0xFF).toByte(),
        ((value ushr 16) and 0xFF).toByte(),
        ((value ushr 8) and 0xFF).toByte(),
        (value and 0xFF).toByte(),
    )

    private fun int16(value: Int): ByteArray = byteArrayOf(
        ((value ushr 8) and 0xFF).toByte(),
        (value and 0xFF).toByte(),
    )
}
