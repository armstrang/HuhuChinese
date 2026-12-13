package com.armstrang.xueci

fun main() {
    val queue = BackupInbox()
    check(queue.take() == null)
    check(!queue.offer(""))
    check(!queue.offer("x".repeat(32769)))
    repeat(16) { check(queue.offer("content://file/$it")) }
    check(!queue.offer("content://overflow"))
    check(queue.take() == "content://file/0")
    check(queue.take() == null)
    val restored = BackupInbox()
    queue.snapshot().forEach { check(restored.offer(it)) }
    repeat(16) {
        check(restored.take() == "content://file/$it")
        restored.finish()
        restored.finish()
    }
    check(restored.take() == null)
    check(restored.offer("a".repeat(32768)))
    check(!restored.offer("b"))
    check(restored.take() != null)
    restored.finish()
    check(restored.offer("b"))
    println("PASS bounded URI queue, delivery order, in-flight recreation and acknowledgement")
}
