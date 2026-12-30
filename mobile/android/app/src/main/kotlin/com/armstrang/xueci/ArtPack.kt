package com.armstrang.xueci

import android.content.Context
import android.os.Handler
import android.os.Looper
import java.util.concurrent.Executors

/**
 * Huhu's own pictures (word pictures, chapter scenes, the cast; mobile/tool/make_art.py). They are part of the app
 * itself, in `assets/art/`, in the Play bundle as in the APK (Josh, 28 Dec 2026: no download of their own, Chapter 1
 * is whole from the first start). Flutter reads each one through [read]: no copy on disk.
 *
 * A build made without them (the render step failed) shows the hanzi instead.
 */
class ArtPack(context: Context) {
    private val appCtx = context.applicationContext
    private val main = Handler(Looper.getMainLooper())
    private val io = Executors.newSingleThreadExecutor()

    /** one picture, e.g. `words/82f9_679c.webp`, or their list `index.txt` (null when it is not there). Off the main thread; [done] runs on the
     *  main thread. */
    fun read(path: String, done: (ByteArray?) -> Unit) {
        if (path.contains("..") || path.startsWith("/") || io.isShutdown) return done(null)
        try {
            io.execute {
                val bytes = runCatching { appCtx.assets.open("$DIR/$path").use { it.readBytes() } }.getOrNull()
                main.post { done(bytes) }
            }
        } catch (_: java.util.concurrent.RejectedExecutionException) {
            done(null)
        }
    }

    fun release() {
        io.shutdownNow()
    }

    companion object {
        private const val DIR = "art"
    }
}
