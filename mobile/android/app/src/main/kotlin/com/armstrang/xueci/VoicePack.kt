package com.armstrang.xueci

import android.content.Context
import android.content.res.AssetFileDescriptor
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.MediaPlayer
import android.media.PlaybackParams
import android.os.Build
import android.os.Handler
import android.os.Looper
import java.io.File
import kotlin.math.abs

/**
 * The recorded voices (v2.1, "versi 2"): one Opus/WebM clip a line, for the chapter dialogues, Latihan bicara, the
 * simulations and the speaking pages, in the app's own assets `voice/` (`index.json` + `clips/<name>.webm`, put there by
 * mobile/tool/fetch_voice_pack.sh). They come with the app (Josh, 28 Dec 2026: no download of their own, and
 * nothing is said by the phone's own voice any more): inside the APK, and in the Play bundle in the asset pack
 * `voice_pack` that Play installs together with the app, which the AssetManager reads like the app's own assets.
 *
 * Plays one clip at a time with a MediaPlayer; never changes the pitch (its speed is a time-stretch at pitch 1).
 * Other sound (music) goes quiet while a clip plays.
 * Call everything on the main thread.
 */
class VoicePack(context: Context, private val onMuted: () -> Unit = {}) {
    private val appCtx = context.applicationContext
    private val main = Handler(Looper.getMainLooper())

    private val attrs = AudioAttributes.Builder()
        .setUsage(AudioAttributes.USAGE_MEDIA)
        .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
        .build()

    private val audio = appCtx.getSystemService(Context.AUDIO_SERVICE) as? AudioManager
    private var focusRequest: AudioFocusRequest? = null
    private var hasFocus = false

    private val wake = AudioWake(appCtx)
    private var player: MediaPlayer? = null
    private var playDone: ((Boolean) -> Unit)? = null
    private var started = false

    /** The clip index (json), null in a build without the clips. Only reads: safe off the main thread. */
    fun readIndex(): String? =
        runCatching { appCtx.assets.open("$DIR/$INDEX").bufferedReader().use { it.readText() } }.getOrNull()

    /**
     * Plays the clip [name] (as in the index, without `.webm`). [done] gets true once it has finished or was
     * stopped, false when it could not be played .
     */
    fun play(name: String, speed: Float, done: (Boolean) -> Unit) {
        stop()
        if (!VoicePackLogic.isValidClipName(name)) return done(false)
        wake.warm()
        val own = VoicePackLogic.ownAsset(name)
        var afd: AssetFileDescriptor? = null
        var made: MediaPlayer? = null
        try {
            val mp = MediaPlayer()
            made = mp
            mp.setAudioAttributes(attrs)
            // (older packs are WebM, the newer ones Ogg)
            val names = if (own != null) listOf(own) else listOf("ogg", "webm").map { "$DIR/$CLIPS/$name.$it" }
            // played in place; the first lessons' sounds, and a clip the store packed otherwise, from a copy
            val fd = if (own == null) names.firstNotNullOfOrNull { runCatching { appCtx.assets.openFd(it) }.getOrNull() } else null
            if (fd != null) {
                afd = fd
                mp.setDataSource(fd.fileDescriptor, fd.startOffset, fd.length)
            } else {
                mp.setDataSource(names.firstNotNullOf { runCatching { copyOf(it) }.getOrNull() }.absolutePath)
            }
            player = mp
            playDone = done
            started = false
            mp.setOnPreparedListener { ready ->
                if (player !== ready) return@setOnPreparedListener
                checkVolume()
                requestFocus()
                // not before the sound path is awake, or the first words are lost
                wake.whenAwake {
                    if (player !== ready) return@whenAwake
                    // (a speed given to a prepared player starts it: only now)
                    VoicePackLogic.playbackSpeedOrNull(speed)?.let { s ->
                        runCatching { ready.playbackParams = PlaybackParams().setSpeed(s).setPitch(1f) }
                    }
                    started = runCatching { ready.start() }.isSuccess
                    if (!started) end(false)
                }
            }
            mp.setOnCompletionListener { if (player === it) end(true) }
            mp.setOnErrorListener { p, _, _ ->
                if (player === p) end(VoicePackLogic.errorOutcome(started))
                true
            }
            mp.prepareAsync()
        } catch (_: Exception) {
            if (playDone != null) {
                end(false)
            } else {
                runCatching { made?.release() }
                done(false)
            }
        } finally {
            runCatching { afd?.close() }
        }
    }

    /**
     * [asset] copied out, once: whether an asset can be opened in place depends on how the store packed it, and the first
     * lessons' sounds (mobile/assets/first) have to play on the first start.
     */
    private fun copyOf(asset: String): File {
        val safe = asset.replace('/', '_')
        val f = File(File(appCtx.cacheDir, "first"), safe)
        val meta = File(f.path + ".v")
        val fdLen = runCatching { appCtx.assets.openFd(asset).use { it.length } }.getOrDefault(-1L)
        // (an update may bring another sound of the same name, even of the same length: the copy is made again)
        val updated = runCatching { appCtx.packageManager.getPackageInfo(appCtx.packageName, 0).lastUpdateTime }.getOrDefault(0L)
        val stamp = "$fdLen:$updated"
        if (f.isFile && f.length() > 0L && (fdLen <= 0L || f.length() == fdLen) && runCatching { meta.readText() }.getOrNull() == stamp) {
            return f
        }
        f.parentFile?.mkdirs()
        val tmp = File(f.path + ".part")
        try {
            val copied = appCtx.assets.open(asset).use { i -> tmp.outputStream().use { o -> i.copyTo(o) } }
            if (copied <= 0L || !tmp.renameTo(f)) throw java.io.IOException("first clip")
            runCatching { meta.writeText(stamp) }
        } catch (e: Exception) {
            runCatching { tmp.delete() }
            throw e
        }
        return f
    }

    /** a clip is about to play: the sound path wakes meanwhile */
    fun warm() = wake.warm()

    /** the app went out of sight */
    fun sleep() {
        stop()
        wake.sleep()
    }

    /** stops the clip that is playing (its caller hears true: it was played) */
    fun stop() {
        if (player != null) end(true)
    }

    private fun end(ok: Boolean) {
        val p = player
        player = null
        runCatching { p?.stop() }
        runCatching { p?.release() }
        abandonFocus()
        val d = playDone
        playDone = null
        d?.invoke(ok)
    }

    private fun checkVolume() {
        val am = audio ?: return
        if (runCatching { am.getStreamVolume(AudioManager.STREAM_MUSIC) == 0 }.getOrDefault(false)) onMuted()
    }

    private fun requestFocus() {
        val am = audio ?: return
        hasFocus = runCatching {
            if (Build.VERSION.SDK_INT >= 26) {
                val req = focusRequest ?: AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT_MAY_DUCK)
                    .setAudioAttributes(attrs)
                    .setOnAudioFocusChangeListener { change ->
                        if (change == AudioManager.AUDIOFOCUS_LOSS || change == AudioManager.AUDIOFOCUS_LOSS_TRANSIENT) {
                            main.post { stop() }
                        }
                    }
                    .build()
                    .also { focusRequest = it }
                am.requestAudioFocus(req)
            } else {
                @Suppress("DEPRECATION")
                am.requestAudioFocus(null, AudioManager.STREAM_MUSIC, AudioManager.AUDIOFOCUS_GAIN_TRANSIENT_MAY_DUCK)
            }
        }.getOrNull() == AudioManager.AUDIOFOCUS_REQUEST_GRANTED
    }

    private fun abandonFocus() {
        val am = audio ?: return
        if (!hasFocus) return
        hasFocus = false
        runCatching {
            if (Build.VERSION.SDK_INT >= 26) {
                focusRequest?.let { am.abandonAudioFocusRequest(it) }
            } else {
                @Suppress("DEPRECATION")
                am.abandonAudioFocus(null)
            }
        }
    }

    fun release() = sleep()

    companion object {
        private const val DIR = "voice"
        private const val INDEX = "index.json"
        private const val CLIPS = "clips"
    }
}

internal object VoicePackLogic {
    private val NAME = Regex("^[a-z0-9-]{1,40}$")

    fun isValidClipName(name: String): Boolean = NAME.matches(name)

    /** Returns the clamped time-stretch speed when distinct from 1x, or null to leave PlaybackParams unchanged. */
    fun playbackSpeedOrNull(speed: Float): Float? =
        if (abs(speed - 1f) > 0.02f) speed.coerceIn(0.5f, 1.5f) else null

    /** `first-<name>` = a sound of the first lessons, in Flutter's assets; else null */
    fun ownAsset(name: String): String? =
        if (name.startsWith("first-") && isValidClipName(name)) "flutter_assets/assets/first/${name.removePrefix("first-")}.webm" else null

    fun errorOutcome(started: Boolean): Boolean = started
}
