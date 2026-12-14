package com.armstrang.xueci

/** A candidate must be invisible to primary and fallback lookups until verified. */
internal data class DriveSnapshot(val primary: String?, val previous: String?) {
    fun publish(
        current: () -> DriveSnapshot,
        bytes: ByteArray,
        stage: () -> String,
        read: (String) -> ByteArray,
        promote: (String) -> Unit,
        promoteToPrevious: (String) -> Unit,
        remove: (String) -> Unit,
    ): Boolean {
        if (bytes.isEmpty() || current() != this) return false
        val id = stage()
        if (id.isEmpty() || id == primary || id == previous) return false
        var verified = false
        try {
            if (!read(id).contentEquals(bytes) || current() != this) return false
            verified = true
        } finally {
            // Only our own uncommitted candidate may be discarded. Network
            // errors during promotion are ambiguous, so never delete then.
            if (!verified) runCatching { remove(id) }
        }
        promote(id)
        if (current() != DriveSnapshot(id, previous)) return false
        primary?.let { old ->
            runCatching {
                promoteToPrevious(old)
                if (current() == DriveSnapshot(id, old)) {
                    previous?.takeIf { it != old }?.let(remove)
                }
            }
        }
        return true
    }
}
