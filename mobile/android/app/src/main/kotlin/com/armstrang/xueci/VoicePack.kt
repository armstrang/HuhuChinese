package com.armstrang.xueci

import android.content.Context
import android.content.res.AssetFileDescriptor
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.MediaPlayer
import android.media.PlaybackParams
import android.net.ConnectivityManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import com.google.android.play.core.assetpacks.AssetPackManager
import com.google.android.play.core.assetpacks.AssetPackManagerFactory
import com.google.android.play.core.assetpacks.AssetPackStateUpdateListener
import com.google.android.play.core.assetpacks.model.AssetPackStatus
import java.io.File
import kotlin.math.abs

/**
 * The recorded voices (v2.1, "versi 2"): one Opus/WebM clip per chapter dialogue line (mobile/tool/make_voice.py)
 * and per Latihan bicara line (mobile/tool/make_shadow_voice.py), in the folder `voice/` (`index.json` +
 * `clips/<name>.webm`; mobile/tool/fetch_voice_pack.sh puts both packs there).
 *
 * - The APK shared outside Play carries them in its own assets (one file, like the speech model).
 * - The Google Play bundle carries them as the on-demand asset pack `voice_pack`. [index] starts a quiet download
 *   the first time a dialogue screen asks, only on an unmetered network and never with a dialog
 *   (approved default: quiet Wi-Fi fetch, TTS fallback); until it is there the app speaks with the phone's TTS.
 *
 * Plays one clip at a time with a MediaPlayer; never changes the pitch (its speed is a time-stretch at pitch 1).
 * Other sound (music) goes quiet while a clip plays, as with the phone's voice ([SpeechEngine]).
 * Call everything on the main thread.
 */
class VoicePack(context: Context, private val onMuted: () -> Unit = {}) {
    private val appCtx = context.applicationContext
    private val main = Handler(Looper.getMainLooper())

    private val manager: AssetPackManager? by lazy {
        runCatching { AssetPackManagerFactory.getInstance(appCtx) }.getOrNull()
    }

    private val attrs = AudioAttributes.Builder()
        .setUsage(AudioAttributes.USAGE_MEDIA)
        .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
        .build()

    /** the clips inside the APK's own assets (the APK shared outside Play, and debug builds) */
    private val inAssets: Boolean by lazy {
        runCatching { appCtx.assets.open("$DIR/$INDEX").close() }.isSuccess
    }

    private val audio = appCtx.getSystemService(Context.AUDIO_SERVICE) as? AudioManager
    private var focusRequest: AudioFocusRequest? = null
    private var hasFocus = false

    private val wake = AudioWake(appCtx)
    private var player: MediaPlayer? = null
    private var playDone: ((Boolean) -> Unit)? = null
    private var started = false
    private var fetching: AssetPackStateUpdateListener? = null

    /** the folder Play put the pack in, when it is complete on the phone */
    private fun packDir(): File? {
        val base = runCatching { manager?.getPackLocation(PACK)?.assetsPath() }.getOrNull() ?: return null
        val dir = File(base, DIR)
        return if (File(dir, INDEX).isFile) dir else null
    }

    /** the clips are on the phone */
    fun here(): Boolean = inAssets || packDir() != null

    /** The clip index (json) when the clips are on the phone, else null. Only reads: safe off the main thread. */
    fun readIndex(): String? {
        if (inAssets) {
            return runCatching { appCtx.assets.open("$DIR/$INDEX").bufferedReader().use { it.readText() } }.getOrNull()
        }
        return packDir()?.let { dir -> runCatching { File(dir, INDEX).readText() }.getOrNull() }
    }

    /** The clip index (json) when the clips are on the phone, else null (and a Play install may start fetching). */
    fun index(): String? {
        if (inAssets) {
            return runCatching { appCtx.assets.open("$DIR/$INDEX").bufferedReader().use { it.readText() } }.getOrNull()
        }
        val dir = packDir()
        if (dir != null) return runCatching { File(dir, INDEX).readText() }.getOrNull()
        fetchQuietly()
        return null
    }

    private fun fetchQuietly() {
        val m = manager ?: return
        if (!VoicePackLogic.shouldStartQuietFetch(true, fetching != null, metered())) return
        val l = AssetPackStateUpdateListener { st ->
            if (st.name() != PACK) return@AssetPackStateUpdateListener
            when (st.status()) {
                AssetPackStatus.COMPLETED, AssetPackStatus.FAILED, AssetPackStatus.CANCELED,
                AssetPackStatus.UNKNOWN, AssetPackStatus.WAITING_FOR_WIFI,
                AssetPackStatus.REQUIRES_USER_CONFIRMATION -> main.post { endFetch(m) }
                else -> Unit
            }
        }
        fetching = l
        runCatching {
            m.registerListener(l)
            m.fetch(listOf(PACK)).addOnFailureListener { main.post { endFetch(m) } }
        }.onFailure { endFetch(m) }
    }

    private fun endFetch(m: AssetPackManager) {
        fetching?.let { runCatching { m.unregisterListener(it) } }
        fetching = null
    }

    private fun metered(): Boolean {
        val cm = appCtx.getSystemService(Context.CONNECTIVITY_SERVICE) as? ConnectivityManager ?: return true
        return runCatching { cm.isActiveNetworkMetered }.getOrDefault(true)
    }

    /**
     * Plays the clip [name] (as in the index, without `.webm`). [done] gets true once it has finished or was
     * stopped, false when it could not be played (the caller speaks the line with TTS instead).
     */
    fun play(name: String, speed: Float, done: (Boolean) -> Unit) {
        stop()
        if (!VoicePackLogic.isValidClipName(name)) return done(false)
        wake.warm()
        val own = VoicePackLogic.ownAsset(name)
        val packFile = if (own != null) null else packDir()?.let { File(it, "$CLIPS/$name.webm") }?.takeIf { it.isFile }
        var afd: AssetFileDescriptor? = null
        var made: MediaPlayer? = null
        try {
            val mp = MediaPlayer()
            made = mp
            mp.setAudioAttributes(attrs)
            when (VoicePackLogic.resolveClipSource(packFile != null, inAssets, own != null)) {
                ClipSource.APP_ASSET -> mp.setDataSource(ownFile(checkNotNull(own)).absolutePath)
                ClipSource.PACK_FILE -> mp.setDataSource(checkNotNull(packFile).absolutePath)
                ClipSource.APK_ASSET -> {
                    val fd = appCtx.assets.openFd("$DIR/$CLIPS/$name.webm")
                    afd = fd
                    mp.setDataSource(fd.fileDescriptor, fd.startOffset, fd.length)
                }
                ClipSource.NONE -> {
                    mp.release()
                    return done(false)
                }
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
     * A sound that comes with the app itself (the first lessons, mobile/assets/first). It is copied out once: whether an
     * asset can be opened in place depends on how the store packed it, and this one has to play on the first start.
     */
    private fun ownFile(asset: String): File {
        val f = File(File(appCtx.cacheDir, "first"), asset.substringAfterLast('/'))
        // (the length tells an older version's copy apart)
        val size = appCtx.assets.open(asset).use { it.available().toLong() }
        if (f.isFile && f.length() == size) return f
        f.parentFile?.mkdirs()
        val tmp = File(f.path + ".part")
        appCtx.assets.open(asset).use { i -> tmp.outputStream().use { o -> i.copyTo(o) } }
        if (!tmp.renameTo(f)) throw java.io.IOException("first clip")
        return f
    }

    /** a clip or the phone's voice is about to play: the sound path wakes meanwhile */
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

    fun release() {
        sleep()
        manager?.let { endFetch(it) }
    }

    companion object {
        const val PACK = "voice_pack"
        private const val DIR = "voice"
        private const val INDEX = "index.json"
        private const val CLIPS = "clips"
    }
}

internal enum class ClipSource { APP_ASSET, PACK_FILE, APK_ASSET, NONE }

internal object VoicePackLogic {
    private val NAME = Regex("^[a-z0-9-]{1,40}$")

    fun isValidClipName(name: String): Boolean = NAME.matches(name)

    /** Returns the clamped time-stretch speed when distinct from 1x, or null to leave PlaybackParams unchanged. */
    fun playbackSpeedOrNull(speed: Float): Float? =
        if (abs(speed - 1f) > 0.02f) speed.coerceIn(0.5f, 1.5f) else null

    /** `first-<name>` = a sound of the first lessons, in the app's own Flutter assets; else null */
    fun ownAsset(name: String): String? =
        if (name.startsWith("first-") && isValidClipName(name)) "flutter_assets/assets/first/${name.removePrefix("first-")}.webm" else null

    fun resolveClipSource(packClipExists: Boolean, inAssets: Boolean, own: Boolean = false): ClipSource = when {
        own -> ClipSource.APP_ASSET
        packClipExists -> ClipSource.PACK_FILE
        inAssets -> ClipSource.APK_ASSET
        else -> ClipSource.NONE
    }

    fun shouldStartQuietFetch(hasManager: Boolean, alreadyFetching: Boolean, metered: Boolean): Boolean =
        hasManager && !alreadyFetching && !metered

    fun errorOutcome(started: Boolean): Boolean = started
}
