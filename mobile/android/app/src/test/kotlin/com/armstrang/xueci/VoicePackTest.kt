package com.armstrang.xueci

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class VoicePackTest {
    @Test
    fun clipNameAcceptsSafeIdsAndRejectsTraversalOrInvalidChars() {
        assertTrue(VoicePackLogic.isValidClipName("h1-01-1-zh"))
        assertTrue(VoicePackLogic.isValidClipName("h4-20-1-zh-0"))
        assertTrue(VoicePackLogic.isValidClipName("sh1-34-01"))
        assertTrue(VoicePackLogic.isValidClipName("a".repeat(40)))

        assertFalse(VoicePackLogic.isValidClipName(""))
        assertFalse(VoicePackLogic.isValidClipName("a".repeat(41)))
        assertFalse(VoicePackLogic.isValidClipName("../secret"))
        assertFalse(VoicePackLogic.isValidClipName("h1-01-1-zh.webm"))
        assertFalse(VoicePackLogic.isValidClipName("H1-01"))
        assertFalse(VoicePackLogic.isValidClipName("h1_01"))
        assertFalse(VoicePackLogic.isValidClipName("h1 01"))
        assertFalse(VoicePackLogic.isValidClipName("clips/h1-01"))
    }

    @Test
    fun playbackSpeedSkipsNearNormalAndClampsExtremes() {
        assertNull(VoicePackLogic.playbackSpeedOrNull(1.0f))
        assertNull(VoicePackLogic.playbackSpeedOrNull(0.99f))
        assertNull(VoicePackLogic.playbackSpeedOrNull(1.01f))
        assertNull(VoicePackLogic.playbackSpeedOrNull(Float.NaN))

        assertEquals(0.75f, VoicePackLogic.playbackSpeedOrNull(0.75f)!!, 1e-5f)
        assertEquals(1.25f, VoicePackLogic.playbackSpeedOrNull(1.25f)!!, 1e-5f)
        assertEquals(0.5f, VoicePackLogic.playbackSpeedOrNull(0.2f)!!, 1e-5f)
        assertEquals(1.5f, VoicePackLogic.playbackSpeedOrNull(2.5f)!!, 1e-5f)
        assertEquals(0.5f, VoicePackLogic.playbackSpeedOrNull(Float.NEGATIVE_INFINITY)!!, 1e-5f)
        assertEquals(1.5f, VoicePackLogic.playbackSpeedOrNull(Float.POSITIVE_INFINITY)!!, 1e-5f)
    }

    @Test
    fun clipSourcePrefersAssetPackOverApkAssets() {
        assertEquals(ClipSource.PACK_FILE, VoicePackLogic.resolveClipSource(packClipExists = true, inAssets = true))
        assertEquals(ClipSource.PACK_FILE, VoicePackLogic.resolveClipSource(packClipExists = true, inAssets = false))
        assertEquals(ClipSource.APK_ASSET, VoicePackLogic.resolveClipSource(packClipExists = false, inAssets = true))
        assertEquals(ClipSource.NONE, VoicePackLogic.resolveClipSource(packClipExists = false, inAssets = false))
    }

    @Test
    fun firstLessonSoundsComeFromTheAppItself() {
        assertEquals("flutter_assets/assets/first/nihao.webm", VoicePackLogic.ownAsset("first-nihao"))
        assertEquals(null, VoicePackLogic.ownAsset("h1-01-0-zh"))
        assertEquals(null, VoicePackLogic.ownAsset("first-../x"))
        assertEquals(ClipSource.APP_ASSET, VoicePackLogic.resolveClipSource(packClipExists = true, inAssets = true, own = true))
    }

    @Test
    fun quietFetchRequiresManagerNotBusyAndUnmeteredNetwork() {
        assertTrue(VoicePackLogic.shouldStartQuietFetch(hasManager = true, alreadyFetching = false, metered = false))
        assertFalse(VoicePackLogic.shouldStartQuietFetch(hasManager = false, alreadyFetching = false, metered = false))
        assertFalse(VoicePackLogic.shouldStartQuietFetch(hasManager = true, alreadyFetching = true, metered = false))
        assertFalse(VoicePackLogic.shouldStartQuietFetch(hasManager = true, alreadyFetching = false, metered = true))
    }

    @Test
    fun errorOutcomeFallsBackToTtsOnlyBeforePlaybackStarts() {
        assertFalse(VoicePackLogic.errorOutcome(started = false))
        assertTrue(VoicePackLogic.errorOutcome(started = true))
    }
}
