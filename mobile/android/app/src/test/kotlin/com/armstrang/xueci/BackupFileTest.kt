package com.armstrang.xueci

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class BackupFileTest {
    @Test
    fun sanitizeShareFilenameReplacesUnsafeCharsAndAddsExtension() {
        assertEquals("backup_2026-12-25.huhulingo", BackupFileLogic.sanitizeShareFilename("backup 2026-12-25"))
        assertEquals("my.backup.huhulingo", BackupFileLogic.sanitizeShareFilename("my.backup.huhulingo"))
        assertEquals(".._.._etc_passwd.huhulingo", BackupFileLogic.sanitizeShareFilename("../../etc/passwd"))
        assertEquals("huhu_ok.huhulingo", BackupFileLogic.sanitizeShareFilename("huhu:ok"))
    }

    @Test
    fun isAllowedSizeRespects16MbLimit() {
        assertTrue(BackupFileLogic.isAllowedSize(0))
        assertTrue(BackupFileLogic.isAllowedSize(1024))
        assertTrue(BackupFileLogic.isAllowedSize(BackupFileLogic.MAX_BYTES))
        assertFalse(BackupFileLogic.isAllowedSize(BackupFileLogic.MAX_BYTES + 1))
        assertFalse(BackupFileLogic.isAllowedSize(-1))
    }
}
