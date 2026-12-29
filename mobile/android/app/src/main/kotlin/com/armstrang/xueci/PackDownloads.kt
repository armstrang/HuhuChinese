package com.armstrang.xueci

import android.app.Activity
import android.content.Context
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.os.Handler
import android.os.Looper
import com.google.android.play.core.assetpacks.AssetPackException
import com.google.android.play.core.assetpacks.AssetPackManager
import com.google.android.play.core.assetpacks.AssetPackManagerFactory
import com.google.android.play.core.assetpacks.AssetPackState
import com.google.android.play.core.assetpacks.AssetPackStateUpdateListener
import com.google.android.play.core.assetpacks.model.AssetPackErrorCode
import com.google.android.play.core.assetpacks.model.AssetPackStatus
import org.json.JSONArray
import org.json.JSONObject

/**
 * What the learner sees and steers on the Downloads sheet (lib/ui/downloads.dart): whether the on-demand
 * pack (the speech model; voices and pictures are part of the app) is on the phone, how far a download is, starting and
 * stopping one. It is still found and read by [AsrPack]; a download started there shows here too.
 *
 * Play itself holds a download back off Wi-Fi only above 200 MB, and ours is smaller. So the app asks
 * about mobile data, and a pack the learner wants to have on Wi-Fi is kept in [WAIT] until the phone is on an
 * unmetered network while the app is open.
 *
 * Call everything on the main thread. [here] = whether a pack's files are on the phone now; [emit] gets one pack's
 * state (json) at each change.
 */
class PackDownloads(context: Context, private val here: (String) -> Boolean, private val emit: (String) -> Unit) {
    private val appCtx = context.applicationContext
    private val main = Handler(Looper.getMainLooper())
    private val prefs = appCtx.getSharedPreferences("packs", Context.MODE_PRIVATE)
    private val net = appCtx.getSystemService(Context.CONNECTIVITY_SERVICE) as? ConnectivityManager

    private val manager: AssetPackManager? by lazy {
        runCatching { AssetPackManagerFactory.getInstance(appCtx) }.getOrNull()
    }

    private var listener: AssetPackStateUpdateListener? = null
    private var watcher: ConnectivityManager.NetworkCallback? = null
    private var released = false
    private val now = mutableMapOf<String, String>() // the last state told, by id
    private val dataOk = mutableSetOf<String>() // the learner agreed to mobile data for these, in this run
    private var asked = false

    fun metered(): Boolean = runCatching { net?.isActiveNetworkMetered }.getOrNull() ?: true

    /** a download of [id] runs now */
    fun running(id: String): Boolean = now[id] == "dl"

    /** Play has said once that this install can have [id] */
    private fun known(id: String) {
        val old = prefs.getStringSet(KNOWN, null).orEmpty()
        if (id !in old) prefs.edit().putStringSet(KNOWN, old + id).apply()
    }

    private fun wanted(): Set<String> = prefs.getStringSet(WAIT, null).orEmpty().filter { it in PACKS }.toSet()
    private fun want(ids: Set<String>) = prefs.edit().putStringSet(WAIT, ids).apply()

    /** Every pack: `{metered, packs: [{n, s, d, t, e}]}`; s = here, none (cannot be had here), idle, wait, dl, fail. */
    fun status(done: (String) -> Unit) {
        val found = mutableMapOf<String, JSONObject>()
        val m = manager
        fun put(id: String, o: JSONObject) {
            if (found.containsKey(id)) return
            found[id] = o
            now[id] = o.getString("s")
            if (found.size < PACKS.size) return
            done(JSONObject().put("metered", metered()).put("packs", JSONArray(PACKS.keys.map { found[it] })).toString())
            resume()
        }
        for ((id, pack) in PACKS) {
            if (here(id)) {
                put(id, json(id, "here"))
                continue
            }
            if (m == null) {
                put(id, json(id, "none"))
                continue
            }
            listen(m)
            // one by one: a pack this install does not know would fail the question for all of them
            runCatching {
                m.getPackStates(listOf(pack))
                    .addOnSuccessListener { r ->
                        val st = r.packStates()[pack]
                        main.post {
                            if (released) return@post
                            val o = if (st == null) json(id, "none") else read(id, st)
                            if (o.getString("s") != "none") known(id)
                            put(id, o)
                        }
                    }
                    .addOnFailureListener { e ->
                        // without internet Play cannot answer: the pack is still missing, not impossible
                        val code = (e as? AssetPackException)?.errorCode ?: 0
                        val s = PackLogic.unanswered(code, id in prefs.getStringSet(KNOWN, null).orEmpty(), id in wanted())
                        main.post { if (!released) put(id, json(id, s)) }
                    }
            }.onFailure { put(id, json(id, "none")) }
        }
    }

    /** Gets [ids]; with [data] also over mobile data, else a metered network means waiting for Wi-Fi. */
    fun fetch(ids: List<String>, data: Boolean, activity: Activity?) {
        val m = manager ?: return
        val todo = ids.filter { it in PACKS && !here(it) }
        if (todo.isEmpty()) return
        listen(m)
        if (!data && metered()) {
            want(wanted() + todo)
            for (id in todo) tell(id, "wait")
            watch()
            return
        }
        want(wanted() - todo.toSet())
        if (data) {
            dataOk += todo
            asked = false
            host = activity
        }
        for (id in todo) {
            tell(id, "dl")
            runCatching {
                m.fetch(listOf(PACKS.getValue(id)))
                    .addOnSuccessListener { r -> r.packStates()[PACKS.getValue(id)]?.let { onState(it) } }
                    .addOnFailureListener { main.post { if (!released) tell(id, if (here(id)) "here" else "fail") } }
            }.onFailure { tell(id, "fail") }
        }
    }

    fun cancel(ids: List<String>) {
        val todo = ids.filter { it in PACKS && !here(it) }
        want(wanted() - todo.toSet())
        if (wanted().isEmpty()) unwatch()
        dataOk -= todo.toSet()
        runCatching { manager?.cancel(todo.map { PACKS.getValue(it) }) }
        for (id in todo) tell(id, "idle")
    }

    private var host: Activity? = null

    private fun listen(m: AssetPackManager) {
        if (listener != null) return
        val l = AssetPackStateUpdateListener { st -> onState(st) }
        listener = l
        runCatching { m.registerListener(l) }
    }

    private fun onState(st: AssetPackState) {
        val id = PACKS.entries.firstOrNull { it.value == st.name() }?.key ?: return
        main.post {
            if (released) return@post
            val o = read(id, st)
            now[id] = o.getString("s")
            emit(o.toString())
            // Play has a question of its own (its "Wi-Fi only" setting): asked once, after the learner's yes
            val act = host
            if (o.getString("s") == "wait" && id in dataOk && !asked && act != null && !act.isFinishing && !act.isDestroyed) {
                asked = true
                runCatching {
                    manager?.showConfirmationDialog(act)
                        ?.addOnSuccessListener { code ->
                            if (code != Activity.RESULT_OK) {
                                main.post {
                                    if (!released) {
                                        asked = false
                                        dataOk -= id
                                        tell(id, "wait")
                                    }
                                }
                            }
                        }
                        ?.addOnFailureListener {
                            main.post {
                                if (!released) {
                                    asked = false
                                    dataOk -= id
                                    tell(id, "wait")
                                }
                            }
                        }
                }.onFailure {
                    asked = false
                    dataOk -= id
                }
            }
        }
    }

    private fun read(id: String, st: AssetPackState): JSONObject {
        var s = PackLogic.state(st.status(), here(id))
        if (s == "idle" && id in wanted()) s = "wait"
        return json(id, s, st.bytesDownloaded(), st.totalBytesToDownload(), if (s == "fail") PackLogic.why(st.errorCode()) else "")
    }

    private fun tell(id: String, s: String) {
        now[id] = s
        emit(json(id, s).toString())
    }

    private fun json(id: String, s: String, d: Long = 0, t: Long = 0, e: String = "") =
        JSONObject().put("n", id).put("s", s).put("d", d).put("t", t).put("e", e)

    /** starts what waited for Wi-Fi, once the network costs nothing */
    private fun resume() {
        if (released) return
        val ids = wanted().filter { !here(it) }
        if (ids.isEmpty()) {
            unwatch()
            return
        }
        if (metered()) {
            watch()
        } else {
            unwatch()
            fetch(ids, false, null)
        }
    }

    private fun watch() {
        val cm = net ?: return
        if (watcher != null) return
        val w = object : ConnectivityManager.NetworkCallback() {
            override fun onCapabilitiesChanged(n: Network, c: NetworkCapabilities) {
                if (c.hasCapability(NetworkCapabilities.NET_CAPABILITY_NOT_METERED)) main.post { resume() }
            }
        }
        if (runCatching { cm.registerDefaultNetworkCallback(w) }.isSuccess) watcher = w
    }

    private fun unwatch() {
        watcher?.let { w -> runCatching { net?.unregisterNetworkCallback(w) } }
        watcher = null
    }

    fun release() {
        released = true
        host = null
        listener?.let { l -> runCatching { manager?.unregisterListener(l) } }
        listener = null
        unwatch()
    }

    companion object {
        private const val WAIT = "wifi"
        private const val KNOWN = "known"
        val PACKS = linkedMapOf("asr" to AsrPack.PACK)
    }
}

internal object PackLogic {
    /** a pack's state in the app's words; [here] = its files are on the phone, whatever Play says */
    fun state(status: Int, here: Boolean): String = when {
        here -> "here"
        status == AssetPackStatus.PENDING || status == AssetPackStatus.DOWNLOADING ||
            status == AssetPackStatus.TRANSFERRING -> "dl"
        status == AssetPackStatus.WAITING_FOR_WIFI || status == AssetPackStatus.REQUIRES_USER_CONFIRMATION -> "wait"
        status == AssetPackStatus.FAILED || status == AssetPackStatus.COMPLETED -> "fail"
        status == AssetPackStatus.UNKNOWN -> "none"
        else -> "idle"
    }

    /** a pack's state when Play did not answer with [code] */
    fun unanswered(code: Int, known: Boolean, wanted: Boolean): String = when {
        !known && code != AssetPackErrorCode.NETWORK_ERROR -> "none"
        wanted -> "wait"
        else -> "idle"
    }

    /** why it failed, when the learner can do something about it */
    fun why(code: Int): String = when (code) {
        AssetPackErrorCode.INSUFFICIENT_STORAGE -> "full"
        AssetPackErrorCode.NETWORK_ERROR -> "net"
        else -> ""
    }

    /**
     * Whether a speaking screen leaves the speech model for later: it would cost mobile data nobody agreed to, and
     * the phone has a recognizer of its own meanwhile.
     */
    fun holdModel(here: Boolean, metered: Boolean, running: Boolean, ownRecognizer: Boolean): Boolean =
        !here && metered && !running && ownRecognizer
}
