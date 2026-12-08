package com.jesselicious.app.scale

import java.util.UUID
import kotlin.math.round

data class DecodedScaleMeasurement(
    val weightKg: Double,
    val source: String,
)

object ScaleProtocol {
    val WSS: UUID = UUID.fromString("0000181d-0000-1000-8000-00805f9b34fb")
    val BCS: UUID = UUID.fromString("0000181b-0000-1000-8000-00805f9b34fb")
    val WEIGHT_MEASUREMENT: UUID = UUID.fromString("00002a9d-0000-1000-8000-00805f9b34fb")
    val BODY_COMPOSITION_MEASUREMENT: UUID = UUID.fromString("00002a9c-0000-1000-8000-00805f9b34fb")
    val TUYA_FD50: UUID = UUID.fromString("0000fd50-0000-1000-8000-00805f9b34fb")
    val TUYA_WRITE: UUID = UUID.fromString("00000001-0000-1001-8001-00805f9b07d0")
    val TUYA_NOTIFY: UUID = UUID.fromString("00000002-0000-1001-8001-00805f9b07d0")
}

object ScaleDecoders {
    fun decode(characteristic: UUID, bytes: ByteArray): DecodedScaleMeasurement? = when (characteristic) {
        ScaleProtocol.WEIGHT_MEASUREMENT -> decodeWeightMeasurement(bytes)
        ScaleProtocol.BODY_COMPOSITION_MEASUREMENT -> decodeBodyCompositionWeight(bytes)
        else -> null
    }

    private fun decodeWeightMeasurement(bytes: ByteArray): DecodedScaleMeasurement? {
        if (bytes.size < 3) return null
        val flags = bytes[0].toInt() and 0xff
        val raw = u16(bytes, 1)
        if (raw < 0) return null
        val kg = if (flags and 0x01 != 0) raw * 0.01 * 0.45359237 else raw * 0.005
        return valid(kg, "wss")
    }

    private fun decodeBodyCompositionWeight(bytes: ByteArray): DecodedScaleMeasurement? {
        if (bytes.size < 4) return null
        val flags = u16(bytes, 0)
        if (flags < 0) return null
        val cursor = Cursor(2, bytes)
        if (!cursor.skip(2)) return null // body fat percentage
        if (flags and 0x0002 != 0 && !cursor.skip(7)) return null
        if (flags and 0x0004 != 0 && !cursor.skip(1)) return null
        if (flags and 0x0008 != 0 && !cursor.skip(2)) return null
        if (flags and 0x0010 != 0 && !cursor.skip(2)) return null
        if (flags and 0x0020 != 0 && !cursor.skip(2)) return null
        if (flags and 0x0040 != 0 && !cursor.skip(2)) return null
        if (flags and 0x0080 != 0 && !cursor.skip(2)) return null
        if (flags and 0x0100 != 0 && !cursor.skip(2)) return null
        if (flags and 0x0200 != 0 && !cursor.skip(2)) return null
        if (flags and 0x0400 == 0) return null
        val raw = cursor.u16() ?: return null
        val kg = if (flags and 0x0001 != 0) raw * 0.01 * 0.45359237 else raw * 0.005
        return valid(kg, "bcs")
    }

    private fun valid(value: Double, source: String): DecodedScaleMeasurement? {
        if (!value.isFinite() || value < 5.0 || value > 300.0) return null
        return DecodedScaleMeasurement(round(value * 100.0) / 100.0, source)
    }

    private fun u16(bytes: ByteArray, offset: Int): Int {
        if (offset + 1 >= bytes.size) return -1
        return (bytes[offset].toInt() and 0xff) or ((bytes[offset + 1].toInt() and 0xff) shl 8)
    }

    private class Cursor(private var offset: Int, private val bytes: ByteArray) {
        fun skip(length: Int): Boolean {
            if (length < 0 || offset + length > bytes.size) return false
            offset += length
            return true
        }

        fun u16(): Int? {
            val value = u16(bytes, offset)
            return if (value >= 0 && skip(2)) value else null
        }
    }
}
