package com.armstrang.xueci

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioDeviceInfo
import android.media.AudioFormat
import android.media.AudioManager
import android.media.AudioTrack
import android.os.Handler
import android.os.Looper
import android.os.SystemClock

/**
 * Keeps the phone's sound path awake around the recorded voices (Josh, 28 Dec 2026: the first recording of a simulation
 * seemed to begin at its second second, and was whole when played again). A path that slept drops what is played while it
 * wakes: a moment on the speaker, up to about a second on Bluetooth. So an unhearable track (one step of 16 bits) runs
 * first, and a clip starts once that track has really moved on. It ends by itself a few seconds after the last use.
 * Call everything on the main thread.
 */
class AudioWake(context: Context) {
    private val audio = context.applicationContext.getSystemService(Context.AUDIO_SERVICE) as? AudioManager
    private val main = Handler(Looper.getMainLooper())
    private var track: AudioTrack? = null
    private var awake = false
    private var since = 0L
    private val waiting = ArrayList<() -> Unit>()

    private val rest = Runnable { sleep() }
    private val look = object : Runnable {
        override fun run() {
            val gone = SystemClock.elapsedRealtime() - since
            val heard = track?.let { t -> runCatching { t.playbackHeadPosition.toLong() * 1000 / RATE }.getOrNull() }
            if (AudioWakeLogic.ready(heard, gone, lead)) {
                awake = true
                val all = waiting.toList()
                waiting.clear()
                for (f in all) f()
            } else {
                main.postDelayed(this, 30)
            }
        }
    }
    private var lead = 0L

    /** starts waking the path; nothing waits for it */
    fun warm() {
        main.removeCallbacks(rest)
        main.postDelayed(rest, REST_MS)
        if (since != 0L) return
        since = SystemClock.elapsedRealtime()
        lead = AudioWakeLogic.leadMs(wireless())
        track = runCatching { silence() }.getOrNull()
        main.postDelayed(look, 30)
    }

    /** runs [f] once the path is awake: at once when it already is */
    fun whenAwake(f: () -> Unit) {
        warm()
        if (awake) f() else waiting += f
    }

    fun sleep() {
        main.removeCallbacks(rest)
        main.removeCallbacks(look)
        waiting.clear()
        awake = false
        since = 0L
        val t = track ?: return
        track = null
        runCatching { t.pause() }
        runCatching { t.release() }
    }

    private fun wireless(): Boolean = runCatching {
        audio?.getDevices(AudioManager.GET_DEVICES_OUTPUTS).orEmpty().any {
            it.type == AudioDeviceInfo.TYPE_BLUETOOTH_A2DP || it.type == TYPE_BLE_HEADSET || it.type == TYPE_BLE_SPEAKER ||
                it.type == AudioDeviceInfo.TYPE_HEARING_AID
        }
    }.getOrDefault(false)

    private fun silence(): AudioTrack {
        // two seconds round and round, one step up and down: digital zero would let some earphones sleep on
        val pcm = ShortArray(RATE * 2) { i -> if (i / 24 % 2 == 0) 0 else 1 }
        val t = AudioTrack.Builder()
            .setAudioAttributes(
                AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_MEDIA).setContentType(AudioAttributes.CONTENT_TYPE_SPEECH).build(),
            )
            .setAudioFormat(
                AudioFormat.Builder().setEncoding(AudioFormat.ENCODING_PCM_16BIT).setSampleRate(RATE)
                    .setChannelMask(AudioFormat.CHANNEL_OUT_MONO).build(),
            )
            .setBufferSizeInBytes(pcm.size * 2)
            .setTransferMode(AudioTrack.MODE_STATIC)
            .build()
        try {
            check(t.write(pcm, 0, pcm.size) == pcm.size)
            t.setLoopPoints(0, pcm.size, -1)
            t.play()
        } catch (e: Exception) {
            runCatching { t.release() }
            throw e
        }
        return t
    }

    companion object {
        private const val RATE = 24000
        private const val REST_MS = 12_000L
        private const val TYPE_BLE_HEADSET = 26 // AudioDeviceInfo, Android 12
        private const val TYPE_BLE_SPEAKER = 27
    }
}

internal object AudioWakeLogic {
    /** how much of the silent track has to be over before a clip starts */
    fun leadMs(wireless: Boolean): Long = if (wireless) 900L else 300L

    /** [playedMs] of the silent track (null: there is none), [goneMs] since it started; never waits longer than twice the lead */
    fun ready(playedMs: Long?, goneMs: Long, leadMs: Long): Boolean = when {
        playedMs == null -> goneMs >= leadMs
        playedMs >= leadMs -> true
        else -> goneMs >= leadMs * 2
    }
}
