package com.armstrang.xueci

fun main() {
    val bytes = byteArrayOf(1, 2, 3)
    val original = DriveSnapshot("latest", "previous")
    val events = mutableListOf<String>()
    fun checkRotation(
        expected: Boolean, order: String,
        source: DriveSnapshot = original, current: DriveSnapshot = source,
        newId: String = "new", verify: ByteArray = bytes, renameFailed: Boolean = false,
    ) {
        events.clear()
        val ok = source.publish(
            current, bytes,
            upload = { events.add("upload"); newId },
            read = { events.add("read-$it"); verify },
            promoteToPrevious = { events.add("rename-$it"); check(!renameFailed) },
            removePrevious = { events.add("delete-$it") },
        )
        check(ok == expected)
        check(events.joinToString(" ") == order) { events }
    }
    checkRotation(false, "", current = original.copy(primary = "another-phone"))
    checkRotation(false, "", current = original.copy(previous = "another-copy"))
    checkRotation(false, "upload", newId = "")
    checkRotation(false, "upload read-new", verify = byteArrayOf(1, 2))
    checkRotation(true, "upload read-new", source = DriveSnapshot(null, null))
    checkRotation(true, "upload read-new", source = DriveSnapshot(null, "previous"))
    checkRotation(true, "upload read-new rename-latest", renameFailed = true)
    checkRotation(true, "upload read-new rename-latest delete-previous")
    println("PASS Drive snapshot changes, first sync, fallback, verification, and rotation order")
}
