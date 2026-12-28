package com.armstrang.xueci

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import java.util.Locale
import org.junit.Test

class SpeechEngineTest {
    @Test
    fun cleanPreferredVoiceRejectsBlankSystemAndNeural() {
        assertNull(SpeechEngineLogic.cleanPreferredVoice(null))
        assertNull(SpeechEngineLogic.cleanPreferredVoice(""))
        assertNull(SpeechEngineLogic.cleanPreferredVoice("   "))
        assertNull(SpeechEngineLogic.cleanPreferredVoice("system"))
        assertNull(SpeechEngineLogic.cleanPreferredVoice("neural:zh-CN"))
        assertEquals("cmn-cn-x-ssa-local", SpeechEngineLogic.cleanPreferredVoice("cmn-cn-x-ssa-local"))
    }

    @Test
    fun theAppPicksManOneThenWomanOne() {
        val names = listOf("cmn-cn-x-ccc-local", "cmn-cn-x-ssa-local", "cmn-cn-x-ccd-local", "cmn-cn-x-cce-local")
        assertEquals("cmn-cn-x-cce-local", names.minByOrNull(SpeechEngineLogic::ownRank))
        assertEquals("cmn-cn-x-ssa-local", names.dropLast(1).minByOrNull(SpeechEngineLogic::ownRank))
    }

    @Test
    fun clampRateAndPitchEnforceSafeBounds() {
        assertEquals(0.45f, SpeechEngineLogic.clampRate(0.1f), 1e-5f)
        assertEquals(0.9f, SpeechEngineLogic.clampRate(0.9f), 1e-5f)
        assertEquals(1.5f, SpeechEngineLogic.clampRate(3.0f), 1e-5f)
        assertEquals(0.5f, SpeechEngineLogic.clampPitch(0.1f), 1e-5f)
        assertEquals(1.0f, SpeechEngineLogic.clampPitch(1.0f), 1e-5f)
        assertEquals(2.0f, SpeechEngineLogic.clampPitch(4.0f), 1e-5f)
    }

    @Test
    fun mandarinLocaleMatchingExcludesCantoneseAndAllowsFallbacks() {
        assertTrue(SpeechEngineLogic.isMandarinCn(Locale.SIMPLIFIED_CHINESE))
        assertTrue(SpeechEngineLogic.isMandarinCn(Locale.forLanguageTag("cmn-CN")))
        assertTrue(SpeechEngineLogic.isMandarinCn(Locale.forLanguageTag("zh-Hans-SG")))
        assertTrue(SpeechEngineLogic.isMandarinCn(Locale.forLanguageTag("zh")))
        assertFalse(SpeechEngineLogic.isMandarinCn(Locale.TAIWAN))
        assertFalse(SpeechEngineLogic.isMandarinCn(Locale.ENGLISH))
        assertFalse(SpeechEngineLogic.isMandarinCn(null))

        assertTrue(SpeechEngineLogic.isAnyMandarin(Locale.SIMPLIFIED_CHINESE))
        assertTrue(SpeechEngineLogic.isAnyMandarin(Locale.TAIWAN))
        assertTrue(SpeechEngineLogic.isAnyMandarin(Locale.forLanguageTag("zh-SG")))
        assertFalse(SpeechEngineLogic.isAnyMandarin(Locale.forLanguageTag("zh-HK")))
        assertFalse(SpeechEngineLogic.isAnyMandarin(Locale.forLanguageTag("zh-MO")))
        assertFalse(SpeechEngineLogic.isAnyMandarin(Locale.forLanguageTag("yue-HK")))
    }

    @Test
    fun parseSidSequenceExtractsUtteranceSequenceNumber() {
        assertEquals(12, SpeechEngineLogic.parseSidSequence("xc12_0"))
        assertEquals(7, SpeechEngineLogic.parseSidSequence("xc7_lead"))
        assertEquals(42, SpeechEngineLogic.parseSidSequence("xc42"))
        assertNull(SpeechEngineLogic.parseSidSequence("other_12"))
        assertNull(SpeechEngineLogic.parseSidSequence("xc_0"))
        assertNull(SpeechEngineLogic.parseSidSequence("xcabc_1"))
    }
}
