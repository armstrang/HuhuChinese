package com.armstrang.xueci

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class ReminderTest {
    @Test
    fun cleanRestDaysFiltersInvalidAndDeduplicates() {
        assertEquals("0,3,6", ReminderLogic.cleanRestDays(" 0, 3 ,3, 7, -1, a, 6, "))
        assertEquals("", ReminderLogic.cleanRestDays(null))
        assertEquals("", ReminderLogic.cleanRestDays("9,10,x"))
    }

    @Test
    fun isRestWeekdayMatchesOnlyListedDays() {
        assertTrue(ReminderLogic.isRestWeekday("0,3", 0))
        assertTrue(ReminderLogic.isRestWeekday("0,3", 3))
        assertFalse(ReminderLogic.isRestWeekday("0,3", 2))
        assertFalse(ReminderLogic.isRestWeekday("", 0))
    }

    @Test
    fun shouldShowChecksEnabledStudiedAndRest() {
        assertTrue(ReminderLogic.shouldShow(enabled = true, today = "2026-12-25", studiedDay = "2026-12-24", restToday = false))
        assertFalse(ReminderLogic.shouldShow(enabled = false, today = "2026-12-25", studiedDay = "2026-12-24", restToday = false))
        assertFalse(ReminderLogic.shouldShow(enabled = true, today = "2026-12-25", studiedDay = "2026-12-25", restToday = false))
        assertFalse(ReminderLogic.shouldShow(enabled = true, today = "2026-12-25", studiedDay = "2026-12-24", restToday = true))
    }
}
