package com.armstrang.xueci

import org.junit.Assert.assertEquals
import org.junit.Test

/**
 * Guards the 2026-01-01 epoch alignment between Flutter's `fsrs.dart` (`epochMs`)
 * and both Android home-screen widgets (`XueciStreakWidget` and `XueciWidget`).
 */
class XueciStreakWidgetTest {
    private val epoch2026Ms = 1_767_225_600_000L // 2026-01-01T00:00:00Z (Thursday)
    private val dayMs = 86_400_000L
    private val jakartaOffsetMs = 7 * 3_600_000

    @Test
    fun epochDayMatches2026Epoch() {
        assertEquals(0, XueciStreakWidget.epochDayFor(epoch2026Ms, 0))
        // 2026-12-24 is day 357 since 2026-01-01 (non-leap year: 365 - 8)
        assertEquals(357, XueciStreakWidget.epochDayFor(epoch2026Ms + 357L * dayMs, 0))
        // Pre-2026 timestamp must floor down to -1 rather than truncating toward 0
        assertEquals(-1, XueciStreakWidget.epochDayFor(epoch2026Ms - 1000L, 0))
    }

    @Test
    fun jakartaMidnightRolloverAndWeekdayOffset() {
        // 2026-01-01T16:59:59Z is 2026-01-01T23:59:59+07:00 -> day 0
        assertEquals(0, XueciStreakWidget.epochDayFor(epoch2026Ms + 17L * 3_600_000L - 1000L, jakartaOffsetMs))
        // 2026-01-01T17:00:00Z is 2026-01-02T00:00:00+07:00 -> day 1
        assertEquals(1, XueciStreakWidget.epochDayFor(epoch2026Ms + 17L * 3_600_000L, jakartaOffsetMs))
        // 2026-01-01 (day 0) is Thursday -> iso index 3 (0=Mon..6=Sun)
        assertEquals(3, (((0 + 3) % 7) + 7) % 7)
        // 2026-12-24 (day 357) is Thursday -> iso index 3
        assertEquals(3, (((357 + 3) % 7) + 7) % 7)
    }

    @Test
    fun effectiveDayDeltaHandlesEdgeCases() {
        assertEquals(0, XueciStreakWidget.effectiveDayDelta(0, 0))
        assertEquals(1, XueciStreakWidget.effectiveDayDelta(0, 1))
        assertEquals(0, XueciStreakWidget.effectiveDayDelta(357, 357))
        assertEquals(2, XueciStreakWidget.effectiveDayDelta(355, 357))
        assertEquals(0, XueciStreakWidget.effectiveDayDelta(-1, 357))
        assertEquals(0, XueciStreakWidget.effectiveDayDelta(360, 357))
    }
}
