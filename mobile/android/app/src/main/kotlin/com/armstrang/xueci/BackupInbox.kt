package com.armstrang.xueci

/** Only URI references are queued. Retain the active reference until the
 * preview closes so a recreated activity can present it again. */
internal class BackupInbox {
    private val pending = java.util.ArrayDeque<String>()
    private var length = 0
    private var busy = false

    fun offer(uri: String): Boolean {
        if (uri.isEmpty() || pending.size >= 16 || uri.length > 32768 - length) return false
        pending.addLast(uri)
        length += uri.length
        return true
    }

    fun take(): String? {
        if (busy) return null
        val next = pending.peekFirst() ?: return null
        busy = true
        return next
    }

    fun finish() {
        if (!busy) return
        length -= pending.removeFirst().length
        busy = false
    }

    fun snapshot() = ArrayList(pending)
}
