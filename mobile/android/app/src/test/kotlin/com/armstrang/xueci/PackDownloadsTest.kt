package com.armstrang.xueci

import com.google.android.play.core.assetpacks.model.AssetPackErrorCode
import com.google.android.play.core.assetpacks.model.AssetPackStatus
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class PackDownloadsTest {
    @Test
    fun filesOnThePhoneWinOverWhatPlaySays() {
        assertEquals("here", PackLogic.state(AssetPackStatus.NOT_INSTALLED, here = true))
        assertEquals("fail", PackLogic.state(AssetPackStatus.COMPLETED, here = false))
    }

    @Test
    fun eachStatusHasItsWord() {
        assertEquals("dl", PackLogic.state(AssetPackStatus.PENDING, false))
        assertEquals("dl", PackLogic.state(AssetPackStatus.DOWNLOADING, false))
        assertEquals("dl", PackLogic.state(AssetPackStatus.TRANSFERRING, false))
        assertEquals("wait", PackLogic.state(AssetPackStatus.WAITING_FOR_WIFI, false))
        assertEquals("wait", PackLogic.state(AssetPackStatus.REQUIRES_USER_CONFIRMATION, false))
        assertEquals("idle", PackLogic.state(AssetPackStatus.NOT_INSTALLED, false))
        assertEquals("idle", PackLogic.state(AssetPackStatus.CANCELED, false))
        assertEquals("fail", PackLogic.state(AssetPackStatus.FAILED, false))
        assertEquals("none", PackLogic.state(AssetPackStatus.UNKNOWN, false))
    }

    @Test
    fun withoutInternetAPackIsMissingNotImpossible() {
        assertEquals("idle", PackLogic.unanswered(AssetPackErrorCode.NETWORK_ERROR, known = false, wanted = false))
        assertEquals("idle", PackLogic.unanswered(AssetPackErrorCode.INTERNAL_ERROR, known = true, wanted = false))
        assertEquals("wait", PackLogic.unanswered(AssetPackErrorCode.NETWORK_ERROR, known = true, wanted = true))
        assertEquals("none", PackLogic.unanswered(AssetPackErrorCode.INTERNAL_ERROR, known = false, wanted = false))
    }

    @Test
    fun onlyReasonsTheLearnerCanMendAreNamed() {
        assertEquals("full", PackLogic.why(AssetPackErrorCode.INSUFFICIENT_STORAGE))
        assertEquals("net", PackLogic.why(AssetPackErrorCode.NETWORK_ERROR))
        assertEquals("", PackLogic.why(AssetPackErrorCode.INTERNAL_ERROR))
    }

    @Test
    fun theSpeechModelNeverCostsMobileDataWhenThePhoneCanListen() {
        assertTrue(PackLogic.holdModel(here = false, metered = true, running = false, ownRecognizer = true))
        assertFalse(PackLogic.holdModel(here = true, metered = true, running = false, ownRecognizer = true))
        assertFalse(PackLogic.holdModel(here = false, metered = false, running = false, ownRecognizer = true))
        assertFalse(PackLogic.holdModel(here = false, metered = true, running = true, ownRecognizer = true))
        assertFalse(PackLogic.holdModel(here = false, metered = true, running = false, ownRecognizer = false))
    }
}
