package com.armstrang.xueci

import android.Manifest
import android.annotation.SuppressLint
import android.content.ActivityNotFoundException
import android.content.ClipData
import android.content.Intent
import android.content.pm.PackageManager
import android.media.AudioManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.os.SystemClock
import android.provider.Settings
import android.speech.RecognizerIntent
import android.view.MotionEvent
import android.view.WindowManager
import android.webkit.JavascriptInterface
import android.webkit.WebResourceRequest
import android.webkit.WebResourceResponse
import android.webkit.WebView
import android.webkit.WebViewClient
import androidx.core.app.ActivityCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import androidx.core.content.FileProvider
import androidx.core.splashscreen.SplashScreen.Companion.installSplashScreen
import androidx.webkit.WebViewAssetLoader
import com.google.android.play.core.review.ReviewManagerFactory
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.util.concurrent.Executors
import java.util.concurrent.RejectedExecutionException
import java.util.concurrent.atomic.AtomicBoolean

/**
 * The Flutter app's Android side: method channel "xueci/native" — the recorded voices ([VoicePack]),
 * speaking recognition ([Listen]), disposable BCT recording ([TalkRecording]), daily reminder,
 * sharing, home-screen widgets, donations ([Donate]), plus one-time v1.x progress migration.
 */
class MainActivity : FlutterActivity() {
    private lateinit var channel: MethodChannel
    @Volatile private var ready = false
    private var startedAt = 0L
    private var legacyView: WebView? = null
    private val main = Handler(Looper.getMainLooper())
    private val widgetIo = Executors.newSingleThreadExecutor()
    private var donate: Donate? = null
    private var listenResult: MethodChannel.Result? = null
    private var micResult: MethodChannel.Result? = null
    private var micAskResult: MethodChannel.Result? = null
    private var talkMicResult: MethodChannel.Result? = null
    private var widgetWord: String? = null
    private var wordAsked = false // the app has asked for the word that opened it
    private val pendingBackups = BackupInbox()
    private var listenLimit = Listen.LIMIT_MS
    private var listenConversation = false
    private var listenHotwords: List<String> = emptyList()

    private val backupFileL = lazy { BackupFile(this) }
    private val backupFile: BackupFile by backupFileL
    private val driveSyncL = lazy { DriveSync(this) }
    private val driveSync: DriveSync by driveSyncL

    private fun handleBackupViewIntent(intent: Intent?) {
        if (intent?.action != Intent.ACTION_VIEW) return
        val uri = intent.data ?: return
        if (uri.scheme != "content") return
        if (!pendingBackups.offer(uri.toString())) {
            invokeUi("backupQueueFull", null)
            return
        }
        invokeUi("backupAvailable", null)
    }

    override fun onSaveInstanceState(outState: Bundle) {
        outState.putStringArrayList(BACKUP_INBOX, pendingBackups.snapshot())
        super.onSaveInstanceState(outState)
    }

    private fun safeWidgetIo(block: () -> Unit, onReject: (() -> Unit)? = null) {
        if (widgetIo.isShutdown) {
            onReject?.invoke()
            return
        }
        try {
            widgetIo.execute(block)
        } catch (_: RejectedExecutionException) {
            onReject?.invoke()
        }
    }

    private fun MethodChannel.Result.once(): MethodChannel.Result {
        val answered = AtomicBoolean(false)
        return object : MethodChannel.Result {
            override fun success(res: Any?) {
                if (answered.compareAndSet(false, true)) runCatching { this@once.success(res) }
            }

            override fun error(code: String, msg: String?, details: Any?) {
                if (answered.compareAndSet(false, true)) runCatching { this@once.error(code, msg, details) }
            }

            override fun notImplemented() {
                if (answered.compareAndSet(false, true)) runCatching { this@once.notImplemented() }
            }
        }
    }

    private fun takeBackupFile(result: MethodChannel.Result) {
        val next = pendingBackups.take()
        if (next == null) {
            result.success(null)
            return
        }
        safeWidgetIo(
            block = {
                val bytes = BackupFile.readUri(applicationContext, Uri.parse(next))
                main.post {
                    // Empty bytes mean a failed read. Null means no queued file.
                    if (!isDestroyed) result.success(bytes ?: ByteArray(0))
                }
            },
            onReject = {
                main.post { if (!isDestroyed) result.success(ByteArray(0)) }
            },
        )
    }

    private val asrPackL = lazy { AsrPack(applicationContext) }
    private val asrPack: AsrPack by asrPackL
    private val artPackL = lazy { ArtPack(applicationContext) }
    private val artPack: ArtPack by artPackL

    /** v2.1: the chapter dialogue voices (the app's own assets) */
    private val voicePack: VoicePack by lazy {
        VoicePack(applicationContext) { invokeUi("ttsEv", "{\"t\":\"muted\"}") }
    }
    private var voiceUsed = false

    /** the Downloads sheet: the speech model, its progress, start and stop */
    private val downloadsL = lazy {
        PackDownloads(
            applicationContext,
            here = { _ -> asrPack.locate() != null },
            emit = { ev -> invokeUi("packEv", ev) },
        )
    }
    private val downloads: PackDownloads by downloadsL

    private val neuralAsrL = lazy {
        NeuralAsr(applicationContext, asrPack) { ev -> invokeUi("listenEv", ev) }
    }
    private val neuralAsr: NeuralAsr by neuralAsrL

    private val uiSoundL = lazy {
        UiSound(applicationContext)
    }
    private val uiSound: UiSound by uiSoundL

    private val talkRecordingL = lazy {
        TalkRecording(
            context = applicationContext,
            onEvent = { ev -> invokeUi("talkRecEv", ev) },
            onDone = { invokeUi("talkAudioDone", null) },
        )
    }
    private val talkRecording: TalkRecording by talkRecordingL

    private val ownVoice: OwnVoice by lazy { OwnVoice(applicationContext) }
    private var ownUsed = false

    private val listenerL = lazy {
        Listen(this) { ev -> invokeUi("listenEv", ev) }
    }
    private val listener: Listen by listenerL
    private var listenGen = 0

    private fun startListeningNow(done: (String?) -> Unit) {
        val gen = ++listenGen
        val answered = AtomicBoolean(false)
        val finish: (String?) -> Unit = { ans ->
            if (answered.compareAndSet(false, true)) done(ans)
        }
        if (neuralAsr.isBundled()) {
            neuralAsr.startLive(listenLimit, listenConversation, listenHotwords) { ans ->
                if (ans == "!") {
                    main.post {
                        if (gen != listenGen || isDestroyed) {
                            finish(null)
                        } else {
                            listener.start(listenLimit, listenConversation) { fallback -> main.post { finish(fallback) } }
                        }
                    }
                } else {
                    main.post { finish(ans) }
                }
            }
        } else {
            listener.start(listenLimit, listenConversation) { ans -> main.post { finish(ans) } }
        }
    }

    private fun invokeUi(method: String, arg: Any?) {
        main.post {
            if (::channel.isInitialized && !isDestroyed) {
                runCatching { channel.invokeMethod(method, arg) }
            }
        }
    }

    private fun don(): Donate = donate ?: Donate(this).also { donate = it }

    // v2.0.7: the high refresh rate (90/120 Hz) is asked for only while the learner touches the screen and for a
    // moment after (flings, springs, page moves), and for the opening; on a still screen the system picks the rate
    // again, which saves battery on phones that would otherwise keep the panel at its highest rate. Battery Saver:
    // never asked for.
    private var hiModeId = 0 // the display mode asked for now (0 = the system's choice)
    private var bestModeId = -1 // the fastest mode at the current resolution, -1 = not looked up yet
    private val calmRefresh = Runnable { askDisplayMode(0) }

    private fun askDisplayMode(id: Int) {
        runCatching {
            val lp = window.attributes
            if (lp.preferredDisplayModeId != id) {
                lp.preferredDisplayModeId = id
                window.attributes = lp
            }
            hiModeId = id
        }
    }

    /** the fastest display mode at the native resolution, or 0 when the panel has nothing above 60 Hz */
    private fun fastestMode(): Int = runCatching {
        val disp = (if (Build.VERSION.SDK_INT >= 30) display else {
            @Suppress("DEPRECATION")
            windowManager.defaultDisplay
        }) ?: return@runCatching 0
        val cur = disp.mode ?: return@runCatching 0
        val best = disp.supportedModes
            .filter { it.physicalWidth == cur.physicalWidth && it.physicalHeight == cur.physicalHeight }
            .maxByOrNull { it.refreshRate }
        if (best != null && best.refreshRate > 61f) best.modeId else 0
    }.getOrDefault(0)

    private val powerManager: PowerManager? by lazy { getSystemService(POWER_SERVICE) as? PowerManager }
    private var lastBoostAt = 0L
    private var lastPowerSaveAt = 0L
    private var cachedPowerSave = false

    private fun isPowerSave(force: Boolean = false): Boolean {
        val now = SystemClock.uptimeMillis()
        if (force || now - lastPowerSaveAt >= 1500L) {
            cachedPowerSave = powerManager?.isPowerSaveMode == true
            lastPowerSaveAt = now
        }
        return cachedPowerSave
    }

    /** Asks for the high refresh rate for [holdMs] from now (each call extends it). */
    private fun boostRefresh(holdMs: Long, forceCheck: Boolean = true) {
        val now = SystemClock.uptimeMillis()
        if (!forceCheck && hiModeId != 0 && hiModeId == bestModeId && now - lastBoostAt < 500L) return
        lastBoostAt = now
        main.removeCallbacks(calmRefresh)
        if (isPowerSave(forceCheck)) {
            if (hiModeId != 0) askDisplayMode(0)
            return
        }
        if (bestModeId < 0) bestModeId = fastestMode()
        if (bestModeId == 0) return
        if (hiModeId != bestModeId) askDisplayMode(bestModeId)
        main.postDelayed(calmRefresh, holdMs)
    }

    override fun dispatchTouchEvent(ev: MotionEvent?): Boolean {
        val down = ev?.actionMasked == MotionEvent.ACTION_DOWN
        boostRefresh(REFRESH_HOLD_TOUCH_MS, forceCheck = down)
        return super.dispatchTouchEvent(ev)
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        startedAt = SystemClock.uptimeMillis()
        installSplashScreen().apply {
            setKeepOnScreenCondition { !ready && SystemClock.uptimeMillis() - startedAt < 2500 }
            setOnExitAnimationListener { v ->
                v.view.animate().alpha(0f).setDuration(150).withEndAction { v.remove() }.start()
            }
        }
        super.onCreate(savedInstanceState)
        boostRefresh(REFRESH_HOLD_OPEN_MS)
        volumeControlStream = AudioManager.STREAM_MUSIC
        // only a fresh tap on a widget: an activity put back after Android closed the app, or opened from Recents, still
        // carries the intent of the tap that first started it (audit, 24 Dec 2026)
        val replay = savedInstanceState != null ||
            ((intent?.flags ?: 0) and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY) != 0
        widgetWord = if (replay) null else intent?.getStringExtra(XueciWordWidget.EXTRA_WORD)
        val inbox = savedInstanceState?.getStringArrayList(BACKUP_INBOX)
        if (inbox == null) {
            handleBackupViewIntent(intent)
        } else {
            inbox.forEach { pendingBackups.offer(it) }
            if (inbox.isNotEmpty()) invokeUi("backupAvailable", null)
        }
        TalkRecording.cleanupStaleCache(applicationContext)
        listener.recover()
        if (!neuralAsr.isBundled()) listener.probeOnDeviceSupport()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "xueci/native")
        channel.setMethodCallHandler { call, rawResult ->
            val result = rawResult.once()
            when (call.method) {
                "filesDir" -> result.success(filesDir.absolutePath)
                // Audit a9b0d80 (round 2): how much memory the phone has, so the app can keep smaller caches on
                // low-memory phones. Cheap system calls, safe on the main thread.
                "memInfo" -> {
                    val am = getSystemService(ACTIVITY_SERVICE) as android.app.ActivityManager
                    val mi = android.app.ActivityManager.MemoryInfo()
                    am.getMemoryInfo(mi)
                    result.success(mapOf("low" to am.isLowRamDevice, "total" to mi.totalMem, "heap" to am.memoryClass))
                }
                "haptic" -> {
                    val w = call.argument<String>("w") ?: "tap"
                    val sc = (call.argument<Double>("s") ?: 1.0).toFloat()
                    Haptics.play(applicationContext, w, sc)
                    result.success(null)
                }
                // a simulation is being sat: the screen does not go to sleep in the middle of a recording
                "keepAwake" -> {
                    if (call.argument<Boolean>("on") == true) {
                        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                    } else {
                        window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                    }
                    result.success(null)
                }
                "refreshWidgets" -> {
                    safeWidgetIo({
                        runCatching {
                            XueciWidget.update(applicationContext)
                            XueciStreakWidget.update(applicationContext)
                        }
                    })
                    result.success(null)
                }
                "legacy" -> readLegacy { result.success(it) }
                // Google Play's in-app review sheet. Play decides whether it shows (quota, not from Play):
                // the answer only says the flow ended, never what the person did, so nothing is rewarded or filtered.
                "askReview" -> {
                    try {
                        val rm = ReviewManagerFactory.create(applicationContext)
                        rm.requestReviewFlow().addOnCompleteListener { req ->
                            if (!req.isSuccessful || isFinishing || isDestroyed) {
                                result.success(false)
                            } else {
                                try {
                                    rm.launchReviewFlow(this, req.result).addOnCompleteListener { result.success(it.isSuccessful) }
                                } catch (_: Exception) {
                                    result.success(false)
                                }
                            }
                        }
                    } catch (_: Exception) {
                        result.success(false)
                    }
                }
                "ready" -> {
                    ready = true
                    uiSound.warmUp()
                    // The speech model loads only when a speaking screen opens ("asrPrepare"), never here.
                    // v2.0.6: delete the copy older versions unpacked (~73 MB) and the retired TTS pack (~31 MB).
                    safeWidgetIo({ AsrPack.cleanOldCopy(applicationContext) })
                    result.success(null)
                }
                "playSfx" -> {
                    if (listenerL.isInitialized()) listener.unmuteIfDone()
                    val kind = call.arguments as? String ?: ""
                    if (kind.isNotEmpty()) uiSound.play(kind)
                    result.success(null)
                }
                "stopSpeaking" -> {
                    if (voiceUsed) voicePack.stop()
                    if (ownUsed) ownVoice.stop()
                    result.success(null)
                }
                "setReminder" -> {
                    val o = JSONObject(call.arguments as String)
                    Reminder.save(
                        applicationContext, o.optBoolean("on"), o.optInt("h", 19), o.optInt("m", 0),
                        o.optString("title"), o.optString("body"), o.optString("channel"),
                    )
                    result.success(null)
                }
                "markStudied" -> { Reminder.markStudied(applicationContext); result.success(null) }
                "setRestDays" -> {
                    val a = JSONArray(call.arguments as String)
                    Reminder.setRestDays(applicationContext, (0 until a.length()).joinToString(",") { a.optInt(it).toString() })
                    result.success(null)
                }
                "notifStatus" -> result.success(if (notificationsAllowed()) "granted" else "off")
                "requestNotifications" -> { requestNotifications(); result.success(null) }
                "openNotifSettings" -> { openNotificationSettings(); result.success(null) }
                "canRemind" -> result.success(true)
                "shareText" -> result.success(shareText(call.arguments as String))
                "shareImage" -> {
                    val png = call.argument<ByteArray>("png")
                    val text = call.argument<String>("text") ?: ""
                    shareImage(png, text) { ok -> result.success(ok) }
                }
                "openUrl" -> { openUrl(call.arguments as String); result.success(null) }
                // Settings › Rate on Google Play: the Play app's page for this app, else the same page in a browser
                "openPlayPage" -> { openPlayPage(); result.success(null) }
                // Flutter runs its UI on this same thread (3.29+), so drawing the widget's painting (a PNG decode and
                // a bitmap) happens on widgetIo, like setWords (audit a9b0d80, S5)
                "setWidget" -> {
                    val data = call.arguments as String
                    safeWidgetIo({
                        runCatching {
                            XueciWidget.save(applicationContext, data)
                            XueciStreakWidget.update(applicationContext)
                        }
                    })
                    result.success(null)
                }
                "setWords" -> {
                    val data = call.arguments as String
                    safeWidgetIo({ runCatching { XueciWordWidget.save(applicationContext, data) } })
                    result.success(null)
                }
                "takeWord" -> { wordAsked = true; result.success(widgetWord); widgetWord = null }
                "donProducts" -> {
                    val a = JSONArray(call.arguments as String)
                    don().products((0 until a.length()).map { a.getString(it) }) { main.post { result.success(it) } }
                }
                "donBuy" -> don().buy(call.arguments as String) { main.post { result.success(it) } }
                "donSweep" -> don().sweepOnOpen { main.post { result.success(it) } }
                "canListen" -> {
                    if (neuralAsr.isBundled() || canListen() || listener.available()) {
                        result.success(true)
                    } else {
                        // a Play install before its first speaking screen: the model is a download away
                        asrPack.available { ok -> result.success(ok) }
                    }
                }
                "packStatus" -> downloads.status { r -> result.success(r) }
                "packFetch" -> {
                    val ids = call.argument<List<*>>("ids").orEmpty().mapNotNull { it as? String }
                    downloads.fetch(ids, call.argument<Boolean>("data") == true, this)
                    result.success(null)
                }
                "packCancel" -> {
                    downloads.cancel((call.arguments as? List<*>).orEmpty().mapNotNull { it as? String })
                    result.success(null)
                }
                "asrPrepare" -> if (PackLogic.holdModel(
                        here = asrPack.locate() != null,
                        metered = downloads.metered(),
                        running = downloads.running("asr"),
                        ownRecognizer = canListen() || listener.available(),
                    )
                ) {
                    result.success("none")
                } else neuralAsr.prepare(this, { ev -> invokeUi("asrEv", ev) }) { r -> result.success(r) }
                // Huhu's own pictures (ArtPack.kt), in the app's own assets
                "artRead" -> artPack.read(call.arguments as? String ?: "") { bytes -> result.success(bytes) }
                "micGranted" -> result.success(micGranted())
                // a page that prepares a speaking exercise asks for the microphone before the first answer
                "micRequest" -> {
                    if (micGranted()) {
                        result.success(true)
                    } else {
                        micAskResult?.success(false)
                        micAskResult = result
                        ActivityCompat.requestPermissions(this, arrayOf(Manifest.permission.RECORD_AUDIO), REQ_MIC_ASK)
                    }
                }
                "listenStart" -> {
                    val args = call.arguments as? Map<*, *>
                    listenLimit = ((args?.get("limitMs") ?: call.arguments) as? Number)?.toLong() ?: Listen.LIMIT_MS
                    listenConversation = args?.get("conversation") == true
                    listenHotwords = (args?.get("hotwords") as? List<*>)?.mapNotNull { it as? String } ?: emptyList()
                    // Stop any active playback, BCT recording, or competing recognizer before opening the microphone.
                    if (voiceUsed) voicePack.stop()
                    if (ownUsed) ownVoice.stop()
                    if (neuralAsrL.isInitialized()) neuralAsr.cancelLive()
                    if (listenerL.isInitialized()) listener.end()
                    if (talkRecordingL.isInitialized()) {
                        talkRecording.stop()
                        talkRecording.pause()
                    }
                    if (micGranted()) {
                        startListeningNow { result.success(it) }
                    } else {
                        micResult?.success("denied")
                        micResult = result
                        ActivityCompat.requestPermissions(this, arrayOf(Manifest.permission.RECORD_AUDIO), REQ_MIC)
                    }
                }
                "talkAudioSupported" -> {
                    if (neuralAsr.isBundled()) {
                        result.success(true)
                    } else {
                        // A model that is only a download away does not count: on mobile data it is not fetched, and a
                        // recording then has nobody to read it. Such a phone listens live, with its own recognizer.
                        listener.probeOnDeviceSupport { ok -> result.success(ok) }
                    }
                }
                "talkDownloadOnDevice" -> result.success(listener.triggerOnDeviceDownload())
                "voiceIndex" -> {
                    voiceUsed = true
                    safeWidgetIo(
                        block = {
                            val text = runCatching { voicePack.readIndex() }.getOrNull()
                            main.post { result.success(text) }
                        },
                        onReject = { main.post { result.success(null) } },
                    )
                }
                "voicePlay" -> {
                    voiceUsed = true
                    if (listenerL.isInitialized()) listener.unmuteNow()
                    if (talkRecordingL.isInitialized()) talkRecording.pause()
                    if (ownUsed) ownVoice.stop()
                    val name = call.argument<String>("name") ?: ""
                    voicePack.play(name, (call.argument<Number>("speed")?.toFloat() ?: 1f)) { ok -> result.success(ok) }
                }
                "audioWake" -> { voiceUsed = true; voicePack.warm(); result.success(null) }
                "voiceStop" -> { if (voiceUsed) voicePack.stop(); if (ownUsed) ownVoice.stop(); result.success(null) }
                // the learner's own recordings of 你's lines (OwnVoice): keep the last talkRecord, play, list, delete
                "ownKeep" -> {
                    ownUsed = true
                    val f = ownVoice.file(call.arguments as? String ?: "")
                    if (f == null) result.success(false) else talkRecording.keep(f) { ok -> result.success(ok) }
                }
                "ownPlay" -> {
                    ownUsed = true
                    if (listenerL.isInitialized()) listener.unmuteNow()
                    if (talkRecordingL.isInitialized()) talkRecording.pause()
                    if (voiceUsed) voicePack.stop()
                    ownVoice.play(call.arguments as? String ?: "") { ok -> result.success(ok) }
                }
                "ownList" -> { ownUsed = true; result.success(ownVoice.list()) }
                "ownDelete" -> { ownUsed = true; ownVoice.delete(call.arguments as? String); result.success(null) }
                "talkRecord" -> {
                    if (micGranted()) recordTalk(result)
                    else if (talkMicResult == null) {
                        talkMicResult = result
                        ActivityCompat.requestPermissions(this, arrayOf(Manifest.permission.RECORD_AUDIO), REQ_TALK_MIC)
                    } else result.success(null)
                }
                "talkRecordStop" -> {
                    talkMicResult?.success(null)
                    talkMicResult = null
                    talkRecording.stop()
                    result.success(null)
                }
                "talkAudioPlay" -> {
                    if (listenerL.isInitialized()) listener.unmuteNow()
                    talkRecording.play { ok -> main.post { result.success(ok) } }
                }
                "talkAudioPause" -> { if (talkRecordingL.isInitialized()) talkRecording.pause(); result.success(null) }
                "talkAudioSeek" -> { talkRecording.seek((call.arguments as? Number)?.toInt() ?: 0); result.success(null) }
                "talkAudioPosition" -> result.success(talkRecording.position())
                "talkAudioClear" -> { clearTalkAudio(); result.success(null) }
                "talkAudioSend" -> {
                    talkRecording.pause()
                    val args = call.arguments as? Map<*, *>
                    val recMs = ((args?.get("recordedMs") ?: call.arguments) as? Number)?.toLong() ?: 30_000L
                    val hotwords = (args?.get("hotwords") as? List<*>)?.mapNotNull { it as? String } ?: emptyList()
                    talkRecording.rawAsync { audio ->
                        if (isDestroyed) {
                            audio?.delete()
                            return@rawAsync
                        }
                        if (audio == null) {
                            main.post { result.success(null) }
                        } else if (neuralAsr.isBundled()) {
                            neuralAsr.transcribePcmFile(audio, hotwords) { ans ->
                                main.post { result.success(ans) }
                            }
                        } else {
                            val timeout = (recMs * 2L + 15_000L).coerceIn(30_000L, 90_000L)
                            listener.start(timeout, conversation = true, audio = audio) { ans ->
                                main.post { result.success(ans) }
                            }
                        }
                    }
                }
                "listenStop" -> {
                    listenGen++
                    micResult?.success(null)
                    micResult = null
                    neuralAsr.stopLive()
                    listener.stop()
                    result.success(null)
                }
                "openAppSettings" -> {
                    try {
                        startActivity(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:$packageName")))
                    } catch (_: ActivityNotFoundException) {
                    }
                    result.success(null)
                }
                "saveBackupFile" -> {
                    val name = call.argument<String>("name") ?: "Huhu-Chinese.huhulingo"
                    val bytes = call.argument<ByteArray>("bytes")
                    if (bytes == null) {
                        result.success(false)
                    } else {
                        backupFile.save(name, bytes, REQ_BACKUP_SAVE) { ok -> result.success(ok) }
                    }
                }
                "shareBackupFile" -> {
                    val name = call.argument<String>("name") ?: "Huhu-Chinese.huhulingo"
                    val bytes = call.argument<ByteArray>("bytes")
                    val subject = call.argument<String>("subject") ?: "Huhu Chinese Backup"
                    if (bytes == null) {
                        result.success(false)
                    } else {
                        // the file is written on widgetIo, the share sheet opens on the main thread
                        safeWidgetIo(
                            block = {
                                val file = backupFile.writeShareFile(name, bytes)
                                main.post { result.success(file != null && backupFile.openShare(file, subject)) }
                            },
                            onReject = { main.post { result.success(false) } },
                        )
                    }
                }
                "pickBackupFile" -> backupFile.pick(REQ_BACKUP_PICK) { bytes -> result.success(bytes) }
                "takeBackupFile" -> takeBackupFile(result)
                "finishBackupFile" -> {
                    pendingBackups.finish()
                    result.success(null)
                }
                "driveStatus" -> result.success(driveSync.status())
                "driveSignIn" -> driveSync.signIn(REQ_DRIVE_SIGNIN, REQ_DRIVE_CONSENT) { res -> result.success(res) }
                "driveSignOut" -> driveSync.signOut { result.success(null) }
                "driveDownload" -> driveSync.download { res -> result.success(res) }
                "drivePrevious" -> driveSync.download(previous = true) { res -> result.success(res) }
                "driveUpload" -> {
                    val bytes = call.arguments as? ByteArray
                    if (bytes == null) {
                        result.success(mapOf("ok" to false, "error" to "error"))
                    } else {
                        driveSync.upload(bytes) { res -> result.success(res) }
                    }
                }
                "listen" -> listen(call.arguments as? String ?: "", result)
                else -> result.notImplemented()
            }
        }
    }

    // ---------------------------------------------------------------- speaking practice
    private fun recordTalk(result: MethodChannel.Result) {
        // a clip still playing would be in the recording (audit, 24 Dec 2026)
        if (voiceUsed) voicePack.stop()
        if (ownUsed) ownVoice.stop()
        neuralAsr.cancelLive()
        listener.end()
        listener.unmuteNow()
        talkRecording.start { out -> main.post { result.success(out) } }
    }

    private fun clearTalkAudio() {
        talkMicResult?.success(null)
        talkMicResult = null
        talkRecording.clear()
        neuralAsr.cancelFileTranscription()
        listener.cancelRecordingTranscription()
    }

    private fun recognizeIntent(prompt: String) = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH).apply {
        putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)
        putExtra(RecognizerIntent.EXTRA_LANGUAGE, "zh-CN")
        putExtra(RecognizerIntent.EXTRA_LANGUAGE_PREFERENCE, "zh-CN")
        putExtra("android.speech.extra.EXTRA_ADDITIONAL_LANGUAGES", arrayOf("zh-CN"))
        putExtra(RecognizerIntent.EXTRA_MAX_RESULTS, 5)
        if (prompt.isNotEmpty()) putExtra(RecognizerIntent.EXTRA_PROMPT, prompt)
    }

    private fun micGranted(): Boolean =
        ContextCompat.checkSelfPermission(this, Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED

    private fun canListen(): Boolean =
        recognizeIntent("").resolveActivity(packageManager) != null

    private fun listen(prompt: String, result: MethodChannel.Result) {
        listenResult?.success(null)
        listenResult = result
        try {
            @Suppress("DEPRECATION")
            startActivityForResult(recognizeIntent(prompt), REQ_LISTEN)
        } catch (e: ActivityNotFoundException) {
            listenResult = null
            result.success("!")
        }
    }

    @Deprecated("startActivityForResult is enough here")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == REQ_BACKUP_SAVE || requestCode == REQ_BACKUP_PICK) {
            if (backupFile.onActivityResult(requestCode, resultCode, data, REQ_BACKUP_SAVE, REQ_BACKUP_PICK)) return
        }
        if (requestCode == REQ_DRIVE_SIGNIN || requestCode == REQ_DRIVE_CONSENT) {
            if (driveSync.onActivityResult(requestCode, resultCode, data, REQ_DRIVE_SIGNIN, REQ_DRIVE_CONSENT)) return
        }
        if (requestCode != REQ_LISTEN) return
        val r = listenResult ?: return
        listenResult = null
        if (resultCode != RESULT_OK) {
            r.success(null)
            return
        }
        val heard = data?.getStringArrayListExtra(RecognizerIntent.EXTRA_RESULTS) ?: arrayListOf()
        r.success(JSONArray(heard).toString())
    }

    // ---------------------------------------------------------------- v1.x progress
    @SuppressLint("SetJavaScriptEnabled")
    private fun readLegacy(done: (String?) -> Unit) {
        val data = File(applicationInfo.dataDir, "app_webview")
        if (!data.isDirectory) {
            done(null)
            return
        }
        var answered = false
        fun tearDownLegacy() {
            legacyView?.let { v ->
                runCatching { v.stopLoading() }
                runCatching { v.removeJavascriptInterface("XcLegacy") }
                runCatching { v.destroy() }
            }
            legacyView = null
        }
        fun answer(s: String?) {
            main.post {
                if (answered) return@post
                answered = true
                tearDownLegacy()
                if (!isDestroyed) done(s)
            }
        }
        tearDownLegacy()
        try {
            val host = "appassets.androidplatform.net"
            val loader = WebViewAssetLoader.Builder()
                .setDomain(host)
                .addPathHandler("/assets/", WebViewAssetLoader.AssetsPathHandler(this))
                .build()
            val w = WebView(this)
            legacyView = w
            w.settings.javaScriptEnabled = true
            w.settings.domStorageEnabled = true
            w.settings.allowFileAccess = false
            w.settings.allowContentAccess = false
            w.addJavascriptInterface(object {
                @JavascriptInterface
                fun done(json: String) = answer(json)
            }, "XcLegacy")
            w.webViewClient = object : WebViewClient() {
                override fun shouldInterceptRequest(view: WebView, request: WebResourceRequest): WebResourceResponse? =
                    loader.shouldInterceptRequest(request.url)

                override fun shouldOverrideUrlLoading(view: WebView, request: WebResourceRequest) = true
            }
            w.loadUrl("https://$host/assets/legacy.html")
            main.postDelayed({ answer("!") }, 8000)
        } catch (_: Throwable) {
            answer("!")
        }
    }

    // ---------------------------------------------------------------- notifications
    private fun notificationsAllowed(): Boolean {
        val permitted = Build.VERSION.SDK_INT < 33 ||
            ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED
        return permitted && NotificationManagerCompat.from(this).areNotificationsEnabled()
    }

    private fun notifResult(allowed: Boolean) = invokeUi("notifResult", allowed)

    private fun requestNotifications() {
        if (notificationsAllowed()) {
            notifResult(true)
        } else if (Build.VERSION.SDK_INT >= 33 &&
            ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
        ) {
            ActivityCompat.requestPermissions(this, arrayOf(Manifest.permission.POST_NOTIFICATIONS), NOTIF_REQUEST)
        } else {
            openNotificationSettings()
            notifResult(false)
        }
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == NOTIF_REQUEST) notifResult(notificationsAllowed())
        if (requestCode == REQ_TALK_MIC) {
            val pending = talkMicResult ?: return
            talkMicResult = null
            if (micGranted()) recordTalk(pending) else pending.success(mapOf("denied" to true))
        }
        if (requestCode == REQ_MIC_ASK) {
            micAskResult?.success(micGranted())
            micAskResult = null
        }
        if (requestCode == REQ_MIC) {
            val r = micResult ?: return
            micResult = null
            if (micGranted()) startListeningNow { r.success(it) } else r.success("denied")
        }
    }

    private fun openNotificationSettings() {
        val i = if (Build.VERSION.SDK_INT >= 26) {
            Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
        } else {
            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:$packageName"))
        }
        try {
            startActivity(i)
        } catch (_: ActivityNotFoundException) {
        }
    }

    // ---------------------------------------------------------------- sharing and links
    private fun shareText(text: String): Boolean {
        val send = Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, text)
        return try {
            startActivity(Intent.createChooser(send, null))
            true
        } catch (_: ActivityNotFoundException) {
            false
        }
    }

    private fun shareImage(png: ByteArray?, text: String, done: (Boolean) -> Unit) {
        if (png == null) {
            done(false)
            return
        }
        val appCtx = applicationContext
        safeWidgetIo(
            block = {
                val file = try {
                    val dir = File(appCtx.cacheDir, "share")
                    if (!dir.isDirectory && !dir.mkdirs()) null
                    else File(dir, "xueci-card.png").apply { writeBytes(png) }
                } catch (_: Exception) {
                    null
                }
                main.post {
                    if (file == null || isFinishing || isDestroyed) {
                        done(false)
                        return@post
                    }
                    val ok = try {
                        val uri = FileProvider.getUriForFile(this, "$packageName.files", file)
                        val send = Intent(Intent.ACTION_SEND)
                            .setType("image/png")
                            .putExtra(Intent.EXTRA_STREAM, uri)
                            .putExtra(Intent.EXTRA_TEXT, text)
                            .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                        send.clipData = ClipData.newRawUri("", uri)
                        startActivity(Intent.createChooser(send, null))
                        true
                    } catch (_: Exception) {
                        false
                    }
                    done(ok)
                }
            },
            onReject = { main.post { done(false) } },
        )
    }

    private fun openPlayPage() {
        val id = "com.armstrang.xueci"
        try {
            startActivity(Intent(Intent.ACTION_VIEW, Uri.parse("market://details?id=$id")))
        } catch (_: ActivityNotFoundException) {
            openUrl("https://play.google.com/store/apps/details?id=$id")
        }
    }

    private fun openUrl(url: String) {
        try {
            startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url)))
        } catch (_: ActivityNotFoundException) {
        }
    }

    // ---------------------------------------------------------------- life cycle
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        handleBackupViewIntent(intent)
        val w = intent.getStringExtra(XueciWordWidget.EXTRA_WORD) ?: return
        // a tap that arrives while the app is still starting waits until it asks
        if (wordAsked) invokeUi("openWord", w) else widgetWord = w
    }

    override fun onResume() {
        super.onResume()
        bestModeId = -1 // the display may have changed (folding phones, external screens)
        boostRefresh(REFRESH_HOLD_OPEN_MS)
        Reminder.schedule(this)
        if (!neuralAsr.isBundled()) listener.probeOnDeviceSupport()
    }

    override fun onTrimMemory(level: Int) {
        super.onTrimMemory(level)
        if (level >= android.content.ComponentCallbacks2.TRIM_MEMORY_UI_HIDDEN && neuralAsrL.isInitialized()) {
            neuralAsr.unloadRecognizer()
        }
    }

    override fun onPause() {
        listenGen++
        if (voiceUsed) voicePack.sleep()
        if (ownUsed) ownVoice.stop()
        if (neuralAsrL.isInitialized()) neuralAsr.cancelLive()
        if (listenerL.isInitialized()) {
            listener.end()
            listener.unmuteNow()
        }
        if (talkRecordingL.isInitialized()) {
            talkRecording.stop()
            talkRecording.pause()
        }
        super.onPause()
    }

    override fun onDestroy() {
        main.removeCallbacksAndMessages(null)
        widgetIo.shutdownNow()
        // Release only what this run created: touching a lazy here would build it just to free it.
        if (backupFileL.isInitialized()) backupFile.release()
        if (driveSyncL.isInitialized()) driveSync.release()
        if (talkRecordingL.isInitialized()) talkRecording.release()
        if (voiceUsed) voicePack.release()
        if (ownUsed) ownVoice.release()
        if (neuralAsrL.isInitialized()) neuralAsr.release()
        if (asrPackL.isInitialized()) asrPack.release()
        if (artPackL.isInitialized()) artPack.release()
        if (downloadsL.isInitialized()) downloads.release()
        if (listenerL.isInitialized()) listener.release()
        if (uiSoundL.isInitialized()) uiSound.release()
        legacyView?.destroy()
        legacyView = null
        donate?.end()
        donate = null
        super.onDestroy()
    }

    companion object {
        private const val BACKUP_INBOX = "xueci.backup.pending"
        private const val REQ_LISTEN = 7301
        private const val REQ_MIC = 7302
        private const val REQ_TALK_MIC = 7303
        private const val REQ_MIC_ASK = 7308
        private const val REQ_BACKUP_SAVE = 7304
        private const val REQ_BACKUP_PICK = 7305
        private const val REQ_DRIVE_SIGNIN = 7306
        private const val REQ_DRIVE_CONSENT = 7307
        private const val NOTIF_REQUEST = 7
        private const val REFRESH_HOLD_TOUCH_MS = 3_000L // after the last touch: flings and springs settle
        private const val REFRESH_HOLD_OPEN_MS = 5_000L // the opening and the first screen
    }
}
