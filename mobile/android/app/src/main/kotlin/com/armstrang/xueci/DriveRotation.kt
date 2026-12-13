package com.armstrang.xueci

/** Only the pair seen at download may be rotated. Null ids mean the
 * corresponding files were absent, never that their lookup failed. */
internal data class DriveSnapshot(val primary: String?, val previous: String?) {
    fun publish(
        current: DriveSnapshot,
        bytes: ByteArray,
        upload: () -> String,
        read: (String) -> ByteArray,
        promoteToPrevious: (String) -> Unit,
        removePrevious: (String) -> Unit,
    ): Boolean {
        if (current != this || bytes.isEmpty()) return false
        val newId = upload()
        if (newId.isEmpty() || newId == primary || newId == previous || !read(newId).contentEquals(bytes)) return false
        // A failure after verification may leave an extra copy. Keep the
        // previous file until the validated primary has taken its place.
        primary?.let { old ->
            runCatching {
                promoteToPrevious(old)
                previous?.takeIf { it != old }?.let(removePrevious)
            }
        }
        return true
    }
}
