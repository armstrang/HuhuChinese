package com.armstrang.xueci

import org.junit.Assert.assertEquals
import org.junit.Test

class XueciWordWidgetTest {
    private fun word(u: Int, h: String, tones: String = "1") =
        XueciWordWidget.Word(u, h, listOf(h), tones, "m", "z", "tr")

    private fun sampleData(lv: Int = 1): XueciWordWidget.Data = XueciWordWidget.Data(
        lv = lv,
        realm = "练气",
        unit = "Unit",
        unitShort = "U",
        labels = listOf("Prev U", "Next U", "Prev", "Next"),
        w = listOf(
            word(1, "你"),
            word(1, "好"),
            word(2, "谢谢"),
            word(3, "再见"),
            word(3, "明天"),
            word(3, "今天"),
        ),
    )

    @Test
    fun unitsGroupConsecutiveEntriesAndLocateIndices() {
        val d = sampleData()
        assertEquals(listOf(0 to 2, 2 to 1, 3 to 3), d.units)
        assertEquals(0, d.unitOf(0))
        assertEquals(0, d.unitOf(1))
        assertEquals(1, d.unitOf(2))
        assertEquals(2, d.unitOf(3))
        assertEquals(2, d.unitOf(5))
        assertEquals(0, d.unitOf(99))
    }

    @Test
    fun placeIndexResetsOnLevelChangeOrOutOfBounds() {
        assertEquals(3, WordWidgetLogic.placeIndex(savedIndex = 3, savedLevel = 1, dataLevel = 1, wordCount = 6))
        assertEquals(0, WordWidgetLogic.placeIndex(savedIndex = 3, savedLevel = 1, dataLevel = 2, wordCount = 6))
        assertEquals(0, WordWidgetLogic.placeIndex(savedIndex = -1, savedLevel = 1, dataLevel = 1, wordCount = 6))
        assertEquals(0, WordWidgetLogic.placeIndex(savedIndex = 6, savedLevel = 1, dataLevel = 1, wordCount = 6))
        assertEquals(0, WordWidgetLogic.placeIndex(savedIndex = 0, savedLevel = 1, dataLevel = 1, wordCount = 0))
    }

    @Test
    fun steppingWrapsWithinUnitAndAcrossUnits() {
        val d = sampleData()
        // Word step wraps inside unit 1 (indices 0..1)
        assertEquals(1, WordWidgetLogic.nextStepIndex(d, 0, 1))
        assertEquals(0, WordWidgetLogic.nextStepIndex(d, 1, 1))
        assertEquals(1, WordWidgetLogic.nextStepIndex(d, 0, -1))
        // Single-word unit 2 stays on index 2
        assertEquals(2, WordWidgetLogic.nextStepIndex(d, 2, 1))
        assertEquals(2, WordWidgetLogic.nextStepIndex(d, 2, -1))
        // Unit step jumps to first word of next/previous unit and wraps
        assertEquals(2, WordWidgetLogic.nextStepIndex(d, 1, 2))
        assertEquals(3, WordWidgetLogic.nextStepIndex(d, 2, 2))
        assertEquals(0, WordWidgetLogic.nextStepIndex(d, 5, 2))
        assertEquals(3, WordWidgetLogic.nextStepIndex(d, 0, -2))
        assertEquals(0, WordWidgetLogic.nextStepIndex(d, 2, -2))
        // Unknown dir leaves clamped index alone
        assertEquals(4, WordWidgetLogic.nextStepIndex(d, 4, 0))
        assertEquals(5, WordWidgetLogic.nextStepIndex(d, 99, 0))
    }

    @Test
    fun shapeSelectionMatchesBreakpointThresholds() {
        assertEquals(WordWidgetShape.WIDE, WordWidgetLogic.pickShape(widthDp = 260, heightDp = 120))
        assertEquals(WordWidgetShape.TALL_BIG, WordWidgetLogic.pickShape(widthDp = 200, heightDp = 255))
        assertEquals(WordWidgetShape.TALL, WordWidgetLogic.pickShape(widthDp = 180, heightDp = 180))
        assertEquals(WordWidgetShape.TALL, WordWidgetLogic.pickShape(widthDp = 200, heightDp = 200))
        assertEquals(WordWidgetShape.WIDE, WordWidgetLogic.pickShape(widthDp = 200, heightDp = 150))
    }

    @Test
    fun toneColorIndexClampsAndDefaultsToNeutralTone() {
        assertEquals(0, WordWidgetLogic.toneColorIndex("12345", 0))
        assertEquals(1, WordWidgetLogic.toneColorIndex("12345", 1))
        assertEquals(2, WordWidgetLogic.toneColorIndex("12345", 2))
        assertEquals(3, WordWidgetLogic.toneColorIndex("12345", 3))
        assertEquals(4, WordWidgetLogic.toneColorIndex("12345", 4))
        assertEquals(4, WordWidgetLogic.toneColorIndex("12", 5))
        assertEquals(0, WordWidgetLogic.toneColorIndex("0", 0))
        assertEquals(4, WordWidgetLogic.toneColorIndex("9", 0))
        assertEquals(4, WordWidgetLogic.toneColorIndex("x", 0))
    }
}
