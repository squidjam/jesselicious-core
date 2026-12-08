package com.jesselicious.app.scale

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class ScaleCredentialStoreTest {
    @Test
    fun `restores only valid saved device addresses`() {
        assertEquals("00:11:22:33:44:55", savedScaleAddress("tuya_001122334455"))
        assertNull(savedScaleAddress("tuya_invalid"))
        assertNull(savedScaleAddress("other_001122334455"))
    }
}
