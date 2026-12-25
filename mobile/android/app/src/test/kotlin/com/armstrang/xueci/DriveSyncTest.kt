package com.armstrang.xueci

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class DriveSyncTest {
    @Test
    fun parseRfc3339ParsesUtcTimestampsAndRejectsInvalidInput() {
        // 2026-12-14T13:05:45Z (milliseconds ignored by take(19))
        val expected = 1_797_253_545_000L
        assertEquals(expected, DriveSyncLogic.parseRfc3339("2026-12-14T13:05:45.123Z"))
        assertEquals(expected, DriveSyncLogic.parseRfc3339("2026-12-14T13:05:45Z"))
        assertNull(DriveSyncLogic.parseRfc3339(""))
        assertNull(DriveSyncLogic.parseRfc3339("not-a-date"))
        assertNull(DriveSyncLogic.parseRfc3339("2026-12-14"))
    }

    @Test
    fun staleStagingUsesStrictOneHourCutoff() {
        val now = 10_000_000L
        val oneHour = DriveSyncLogic.STAGING_STALE_MS
        assertFalse(DriveSyncLogic.isStaleStaging(modifiedMs = now - oneHour, nowMs = now))
        assertTrue(DriveSyncLogic.isStaleStaging(modifiedMs = now - oneHour - 1L, nowMs = now))
        assertFalse(DriveSyncLogic.isStaleStaging(modifiedMs = now, nowMs = now))
    }

    @Test
    fun signInErrorCodesMapExpectedCategories() {
        assertEquals("cancelled", DriveSyncLogic.mapSignInErrorCode(12501))
        assertEquals("oauth_unconfigured", DriveSyncLogic.mapSignInErrorCode(10))
        assertEquals("offline", DriveSyncLogic.mapSignInErrorCode(7))
        assertEquals("error", DriveSyncLogic.mapSignInErrorCode(13))
    }

    @Test
    fun snapshotCacheSkipsFallbackAndEmptyBodies() {
        assertTrue(DriveSyncLogic.shouldCacheSnapshot(previous = false, bytes = null))
        assertTrue(DriveSyncLogic.shouldCacheSnapshot(previous = false, bytes = byteArrayOf(1, 2, 3)))
        assertFalse(DriveSyncLogic.shouldCacheSnapshot(previous = false, bytes = byteArrayOf()))
        assertFalse(DriveSyncLogic.shouldCacheSnapshot(previous = true, bytes = byteArrayOf(1, 2, 3)))
        assertFalse(DriveSyncLogic.shouldCacheSnapshot(previous = true, bytes = null))
    }

    @Test
    fun formatErrorDetailRedactsEmailsCollapsesSpaceAndTruncates() {
        assertEquals("drive IOException", DriveSyncLogic.formatErrorDetail("drive", "IOException", null))
        assertEquals("drive IOException", DriveSyncLogic.formatErrorDetail("drive", "IOException", "   "))
        assertEquals(
            "token GoogleAuthException: failed for … ok",
            DriveSyncLogic.formatErrorDetail("token", "GoogleAuthException", "failed   for\nuser@example.com  ok"),
        )
        val longMsg = "a".repeat(120)
        val formatted = DriveSyncLogic.formatErrorDetail("drive", "Exception", longMsg)
        assertEquals("drive Exception: ${"a".repeat(DriveSyncLogic.DETAIL_MAX)}", formatted)
    }

    @Test
    fun formatSignInDetailDropsBlankOrUnknownNames() {
        assertEquals("sign-in 10 DEVELOPER_ERROR", DriveSyncLogic.formatSignInDetail(10, "DEVELOPER_ERROR"))
        assertEquals("sign-in 999", DriveSyncLogic.formatSignInDetail(999, "unknown status code: 999"))
        assertEquals("sign-in 12501", DriveSyncLogic.formatSignInDetail(12501, "   "))
        assertEquals("sign-in 12501", DriveSyncLogic.formatSignInDetail(12501, null))
    }
}
