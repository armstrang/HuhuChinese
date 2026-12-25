package com.armstrang.xueci

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class XueciWidgetTest {
    @Test
    fun skyKeyMatchesTimeAndNightMode() {
        assertEquals("malam", XueciWidgetLogic.skyKeyFor(isNight = true, hourOfDay = 9))
        assertEquals("malam", XueciWidgetLogic.skyKeyFor(isNight = true, hourOfDay = 17))
        assertEquals("pagi", XueciWidgetLogic.skyKeyFor(isNight = false, hourOfDay = 5))
        assertEquals("pagi", XueciWidgetLogic.skyKeyFor(isNight = false, hourOfDay = 14))
        assertEquals("sore", XueciWidgetLogic.skyKeyFor(isNight = false, hourOfDay = 15))
        assertEquals("sore", XueciWidgetLogic.skyKeyFor(isNight = false, hourOfDay = 4))
    }

    @Test
    fun computeSampleSizeHalvesWithoutDroppingBelowTarget() {
        assertEquals(1, XueciWidgetLogic.computeSampleSize(outWidth = 640, targetWidth = 640))
        assertEquals(1, XueciWidgetLogic.computeSampleSize(outWidth = 1000, targetWidth = 640))
        assertEquals(2, XueciWidgetLogic.computeSampleSize(outWidth = 1280, targetWidth = 640))
        assertEquals(4, XueciWidgetLogic.computeSampleSize(outWidth = 2560, targetWidth = 640))
    }

    @Test
    fun isTodayCurrentHandlesDayZeroAndMidnightRollover() {
        assertTrue(XueciWidgetLogic.isTodayCurrent(litDay = -1, localEpochDay = 357))
        assertTrue(XueciWidgetLogic.isTodayCurrent(litDay = 0, localEpochDay = 0))
        assertFalse(XueciWidgetLogic.isTodayCurrent(litDay = 0, localEpochDay = 1))
        assertTrue(XueciWidgetLogic.isTodayCurrent(litDay = 357, localEpochDay = 357))
        assertFalse(XueciWidgetLogic.isTodayCurrent(litDay = 357, localEpochDay = 358))
    }
}
