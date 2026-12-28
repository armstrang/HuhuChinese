package com.armstrang.xueci

import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class AudioWakeTest {
    @Test
    fun aClipWaitsForTheSoundPathAndNotForever() {
        val lead = AudioWakeLogic.leadMs(wireless = false)
        assertFalse(AudioWakeLogic.ready(playedMs = 0, goneMs = 100, leadMs = lead))
        // the clock alone is not enough while the path still sleeps
        assertFalse(AudioWakeLogic.ready(playedMs = 10, goneMs = lead + 50, leadMs = lead))
        assertTrue(AudioWakeLogic.ready(playedMs = lead, goneMs = lead + 200, leadMs = lead))
        assertTrue(AudioWakeLogic.ready(playedMs = 0, goneMs = lead * 2, leadMs = lead))
        assertTrue(AudioWakeLogic.ready(playedMs = null, goneMs = lead, leadMs = lead))
        assertTrue(AudioWakeLogic.leadMs(wireless = true) > lead)
    }
}
