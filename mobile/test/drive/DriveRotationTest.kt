package com.armstrang.xueci

import java.io.IOException

fun main() {
    val bytes = byteArrayOf(1, 2, 3)
    val original = DriveSnapshot("latest", "previous")
    fun checkRotation(
        expected: Boolean, order: String, source: DriveSnapshot = original,
        current: DriveSnapshot = source, newId: String = "new",
        verify: ByteArray = bytes, renameFailed: Boolean = false,
        race: Boolean = false, readFailed: Boolean = false, promoteFailed: Boolean = false,
    ) {
        val events = mutableListOf<String>()
        val staged = mutableSetOf<String>()
        val primary = listOfNotNull(current.primary).toMutableList()
        val previous = listOfNotNull(current.previous).toMutableList()
        fun visible() = DriveSnapshot(primary.firstOrNull(), previous.firstOrNull())
        val ok = try {
            source.publish(
                current = ::visible, bytes = bytes,
                stage = { events.add("stage"); staged.add(newId); newId },
                read = {
                    events.add("read-$it")
                    if (readFailed) throw IOException("read")
                    if (race) primary.add(0, "other")
                    verify
                },
                promote = {
                    events.add("promote-$it")
                    if (promoteFailed) throw IOException("promote")
                    check(staged.remove(it))
                    primary.add(0, it)
                },
                promoteToPrevious = {
                    events.add("rename-$it")
                    check(!renameFailed)
                    check(primary.remove(it))
                    previous.add(0, it)
                },
                remove = {
                    events.add("delete-$it")
                    check(staged.remove(it) || previous.remove(it))
                },
            )
        } catch (_: IOException) {
            check(readFailed || promoteFailed)
            false
        }
        check(ok == expected)
        check(events.joinToString(" ") == order) { events }
        check(visible().primary == (if (expected) newId else if (race) "other" else current.primary))
        if (!expected) check(visible().previous == current.previous)
        if (expected && !renameFailed) check(visible().previous == (source.primary ?: source.previous))
    }
    checkRotation(false, "", current = original.copy(primary = "another-phone"))
    checkRotation(false, "", current = original.copy(previous = "another-copy"))
    checkRotation(false, "stage", newId = "")
    checkRotation(false, "stage", newId = "latest")
    checkRotation(false, "stage read-new delete-new", verify = byteArrayOf(1, 2))
    checkRotation(false, "stage read-new delete-new", race = true)
    checkRotation(false, "stage read-new delete-new", readFailed = true)
    checkRotation(false, "stage read-new promote-new", promoteFailed = true)
    checkRotation(true, "stage read-new promote-new", source = DriveSnapshot(null, null))
    checkRotation(true, "stage read-new promote-new", source = DriveSnapshot(null, "previous"))
    checkRotation(true, "stage read-new promote-new rename-latest", renameFailed = true)
    checkRotation(true, "stage read-new promote-new rename-latest delete-previous")
    println("PASS K1 staging, failed reread, races, first sync, fallback and rotation (12 cases)")
}
