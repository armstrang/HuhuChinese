package com.armstrang.xueci

import android.content.Context
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.os.Handler
import android.os.Looper
import java.io.File

/**
 * The learner's own recordings of 你's lines in the chapter dialogues (v2.1 你): one WAV per line in
 * filesDir/own_voice/<talkId>-<turn>[-<k>].wav, kept until the learner deletes them (never sent anywhere, not in
 * the backup). [play] completes once the clip was heard (or stopped), like the voice pack, so a dialogue can be
 * played back line after line with the pack's voices and the learner's own.
 */
class OwnVoice(context: Context) {
    private val dir = File(context.applicationContext.filesDir, "own_voice")
    private val main = Handler(Looper.getMainLooper())
    private val attrs = AudioAttributes.Builder()
        .setUsage(AudioAttributes.USAGE_MEDIA)
        .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
        .build()
    private var player: MediaPlayer? = null
    private var pending: ((Boolean) -> Unit)? = null

    /** the file for a line name, or null when the name is not a plain line name */
    fun file(name: String): File? = if (NAME.matches(name)) File(dir, "$name.wav") else null

    fun list(): List<String> =
        dir.listFiles { f -> f.name.endsWith(".wav") }?.map { it.name.removeSuffix(".wav") }?.sorted() ?: emptyList()

    /** deletes one line's recording, or all of them when [name] is null */
    fun delete(name: String?) {
        stop()
        if (name == null) dir.listFiles()?.forEach { it.delete() } else file(name)?.delete()
    }

    fun play(name: String, done: (Boolean) -> Unit) {
        stop()
        val f = file(name)
        if (f == null || !f.isFile) {
            done(false)
            return
        }
        pending = done
        var made: MediaPlayer? = null
        try {
            val mp = MediaPlayer()
            made = mp
            player = mp
            mp.setAudioAttributes(attrs)
            mp.setDataSource(f.absolutePath)
            mp.setOnPreparedListener {
                if (player !== it) return@setOnPreparedListener
                runCatching { it.start() }.onFailure { finish(false) }
            }
            mp.setOnCompletionListener { if (player === it) finish(true) }
            mp.setOnErrorListener { it, _, _ ->
                if (player === it) finish(false)
                true
            }
            mp.prepareAsync()
        } catch (_: Exception) {
            if (player == null && made != null) runCatching { made.release() }
            finish(false)
        }
    }

    /** stops a clip that is playing; its play call completes with true (it was cut short, not missing) */
    fun stop() {
        if (player != null) finish(true)
    }

    private fun finish(ok: Boolean) {
        runCatching { player?.release() }
        player = null
        val cb = pending
        pending = null
        if (cb != null) main.post { cb(ok) }
    }

    fun release() = stop()

    companion object {
        private val NAME = Regex("^[a-z0-9]+(-[a-z0-9]+){1,4}$")
    }
}
