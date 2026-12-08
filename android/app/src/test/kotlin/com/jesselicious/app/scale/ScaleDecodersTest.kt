package com.jesselicious.app.scale

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class ScaleDecodersTest {
    @Test
    fun `decodes metric and imperial standard weight measurements`() {
        assertEquals(
            68.25,
            ScaleDecoders.decode(ScaleProtocol.WEIGHT_MEASUREMENT, bytes(0, 0x52, 0x35))!!.weightKg,
            0.001,
        )
        assertEquals(
            68.27,
            ScaleDecoders.decode(ScaleProtocol.WEIGHT_MEASUREMENT, bytes(1, 0xca, 0x3a))!!.weightKg,
            0.02,
        )
    }

    @Test
    fun `decodes body composition weight after optional fields`() {
        val flags = 0x0400
        assertEquals(
            68.25,
            ScaleDecoders.decode(
                ScaleProtocol.BODY_COMPOSITION_MEASUREMENT,
                bytes(flags and 0xff, flags shr 8, 0, 0, 0x52, 0x35),
            )!!.weightKg,
            0.001,
        )
    }

    @Test
    fun `rejects truncated zero and implausible measurements`() {
        assertNull(ScaleDecoders.decode(ScaleProtocol.WEIGHT_MEASUREMENT, byteArrayOf(0, 1)))
        assertNull(ScaleDecoders.decode(ScaleProtocol.WEIGHT_MEASUREMENT, bytes(0, 0, 0)))
        assertNull(ScaleDecoders.decode(ScaleProtocol.WEIGHT_MEASUREMENT, bytes(0, 0xff, 0xff)))
    }

    private fun bytes(vararg values: Int) = ByteArray(values.size) { values[it].toByte() }
}
