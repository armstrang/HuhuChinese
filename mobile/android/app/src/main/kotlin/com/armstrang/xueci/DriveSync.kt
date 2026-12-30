package com.armstrang.xueci

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.os.Handler
import android.os.Looper
import com.google.android.gms.auth.GoogleAuthException
import com.google.android.gms.auth.GoogleAuthUtil
import com.google.android.gms.auth.UserRecoverableAuthException
import com.google.android.gms.auth.api.signin.GoogleSignIn
import com.google.android.gms.auth.api.signin.GoogleSignInAccount
import com.google.android.gms.auth.api.signin.GoogleSignInClient
import com.google.android.gms.auth.api.signin.GoogleSignInOptions
import com.google.android.gms.auth.api.signin.GoogleSignInStatusCodes
import com.google.android.gms.common.ConnectionResult
import com.google.android.gms.common.GoogleApiAvailability
import com.google.android.gms.common.api.ApiException
import com.google.android.gms.common.api.Scope
import org.json.JSONObject
import java.io.ByteArrayOutputStream
import java.io.IOException
import java.net.HttpURLConnection
import java.net.URL
import java.net.URLEncoder
import java.util.concurrent.Executors

/**
 * Zero-server Google Drive `appDataFolder` sync using Google Play Services Auth (`drive.appdata`,
 * non-sensitive scope) and direct HTTPS calls to Google Drive REST API v3.
 *
 * - Keeps `huhulingo-sync.huhulingo` (latest) plus 1 rolling backup `huhulingo-prev.huhulingo`
 *   inside the user's hidden personal `appDataFolder`.
 * - Zero heavy Google API client JAR dependencies; gracefully degrades on non-GMS devices or
 *   before the Android OAuth Client ID is registered in Google Cloud Console.
 */
@Suppress("DEPRECATION")
class DriveSync(private val activity: Activity) {
    private val appCtx = activity.applicationContext
    private val main = Handler(Looper.getMainLooper())
    private val io = Executors.newSingleThreadExecutor { r ->
        Thread(r, "xueci-drive-sync").apply { isDaemon = true }
    }
    private val prefs by lazy { appCtx.getSharedPreferences(PREFS, Context.MODE_PRIVATE) }

    private var signInCb: ((Map<String, Any?>) -> Unit)? = null
    private var consentAccount: GoogleSignInAccount? = null

    private fun gmsAvailable(): Boolean = runCatching {
        GoogleApiAvailability.getInstance().isGooglePlayServicesAvailable(appCtx) == ConnectionResult.SUCCESS
    }.getOrDefault(false)

    private fun client(): GoogleSignInClient {
        val gso = GoogleSignInOptions.Builder(GoogleSignInOptions.DEFAULT_SIGN_IN)
            .requestEmail()
            .requestScopes(Scope(DRIVE_APPDATA_SCOPE))
            .build()
        return GoogleSignIn.getClient(activity, gso)
    }

    private fun signedInAccount(): GoogleSignInAccount? {
        if (!gmsAvailable()) return null
        val acc = runCatching { GoogleSignIn.getLastSignedInAccount(appCtx) }.getOrNull() ?: return null
        return if (GoogleSignIn.hasPermissions(acc, Scope(DRIVE_APPDATA_SCOPE))) acc else null
    }

    fun status(): Map<String, Any?> {
        val avail = gmsAvailable()
        val acc = if (avail) signedInAccount() else null
        return mapOf(
            "available" to avail,
            "connected" to (acc != null),
            "email" to (acc?.email ?: ""),
            "lastSyncMs" to prefs.getLong(KEY_LAST_SYNC, 0L),
        )
    }

    fun signIn(reqSignIn: Int, reqConsent: Int, done: (Map<String, Any?>) -> Unit) {
        if (!gmsAvailable()) {
            done(mapOf("ok" to false, "error" to "no_gms"))
            return
        }
        signInCb?.invoke(mapOf("ok" to false, "error" to "cancelled"))
        signInCb = done
        val existing = signedInAccount()
        if (existing != null) {
            verifyTokenAfterSignIn(existing, reqConsent)
            return
        }
        try {
            activity.startActivityForResult(client().signInIntent, reqSignIn)
        } catch (_: Exception) {
            signInCb = null
            done(mapOf("ok" to false, "error" to "error"))
        }
    }

    fun signOut(done: () -> Unit) {
        prefs.edit().remove(KEY_LAST_SYNC).apply()
        downloaded = null
        consentAccount = null
        finishSignIn(mapOf("ok" to false, "error" to "cancelled"))
        if (!gmsAvailable()) {
            done()
            return
        }
        runCatching {
            client().signOut().addOnCompleteListener { main.post { done() } }
        }.onFailure { main.post { done() } }
    }

    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?, reqSignIn: Int, reqConsent: Int): Boolean {
        if (requestCode == reqSignIn) {
            val task = runCatching { GoogleSignIn.getSignedInAccountFromIntent(data) }.getOrNull()
            if (task == null) {
                finishSignIn(mapOf("ok" to false, "error" to "cancelled"))
                return true
            }
            try {
                val acc = task.getResult(ApiException::class.java)
                if (acc == null) {
                    finishSignIn(mapOf("ok" to false, "error" to "cancelled"))
                } else {
                    verifyTokenAfterSignIn(acc, reqConsent)
                }
            } catch (e: ApiException) {
                val code = DriveSyncLogic.mapSignInErrorCode(e.statusCode)
                finishSignIn(mapOf("ok" to false, "error" to code, "detail" to signInDetail(e.statusCode)))
            } catch (e: Exception) {
                finishSignIn(mapOf("ok" to false, "error" to "error", "detail" to errorDetail("sign-in", e)))
            }
            return true
        }
        if (requestCode == reqConsent) {
            val acc = consentAccount
            consentAccount = null
            if (resultCode == Activity.RESULT_OK && acc != null) {
                finishSignIn(mapOf("ok" to true, "email" to (acc.email ?: "")))
            } else {
                finishSignIn(mapOf("ok" to false, "error" to "cancelled"))
            }
            return true
        }
        return false
    }

    private fun verifyTokenAfterSignIn(acc: GoogleSignInAccount, reqConsent: Int) {
        val androidAccount = acc.account
        if (androidAccount == null) {
            finishSignIn(mapOf("ok" to false, "error" to "auth_needed"))
            return
        }
        val queued = runCatching {
            io.execute {
                try {
                    GoogleAuthUtil.getToken(appCtx, androidAccount, OAUTH_SCOPE)
                    main.post { finishSignIn(mapOf("ok" to true, "email" to (acc.email ?: ""))) }
                } catch (e: UserRecoverableAuthException) {
                    val intent = e.intent
                    main.post {
                        if (signInCb == null || activity.isFinishing || activity.isDestroyed) return@post
                        if (intent != null) {
                            consentAccount = acc
                            try {
                                activity.startActivityForResult(intent, reqConsent)
                            } catch (_: Exception) {
                                consentAccount = null
                                finishSignIn(mapOf("ok" to false, "error" to "auth_needed"))
                            }
                        } else {
                            finishSignIn(mapOf("ok" to false, "error" to "auth_needed"))
                        }
                    }
                } catch (_: IOException) {
                    main.post { finishSignIn(mapOf("ok" to false, "error" to "offline")) }
                } catch (e: Exception) {
                    // Google refused a token for this app (Josh's phone, 15 Dec: "OAuth Android belum terdaftar"). The
                    // account stays signed in to the Google client otherwise, so a retry would skip the account picker
                    // and hit the same refusal, and the status would read "connected". Sign out first, then answer.
                    val res = mapOf("ok" to false, "error" to "oauth_unconfigured", "detail" to errorDetail("token", e))
                    main.post { signOutThen { finishSignIn(res) } }
                }
            }
        }.isSuccess
        if (!queued) finishSignIn(mapOf("ok" to false, "error" to "error"))
    }

    /** signs the Google client out, then runs [then] once, whatever the outcome */
    private fun signOutThen(then: () -> Unit) {
        var ran = false
        val once = { if (!ran) { ran = true; then() } }
        runCatching {
            client().signOut().addOnCompleteListener { main.post { once() } }
        }.onFailure { once() }
    }

    private fun finishSignIn(res: Map<String, Any?>) {
        val cb = signInCb ?: return
        signInCb = null
        cb(res)
    }

    // Only rotate the exact file offered to Flutter for validation. All
    // accesses run on the same IO executor, including OAuth retries.
    private data class Snapshot(val account: android.accounts.Account, val files: DriveSnapshot)
    @Volatile private var downloaded: Snapshot? = null

    fun download(previous: Boolean = false, done: (Map<String, Any?>) -> Unit) {
        val acc = signedInAccount()
        val androidAccount = acc?.account
        if (androidAccount == null) {
            done(mapOf("error" to "auth_needed"))
            return
        }
        val queued = runCatching {
            io.execute {
                val res = withToken(androidAccount) { token ->
                    downloaded = null
                    val primary = if (previous) null else findFileId(token, PRIMARY_NAME)
                    val prev = findFileId(token, PREV_NAME)
                    val id = primary ?: prev
                    // Only a file that is really too big counts as unreadable. A dropped connection, a timeout or a
                    // Drive error (5xx, 429, a file renamed between list and download) is the network: it goes up to
                    // withToken as "offline" and the next sync tries again (audit a9b0d80, T2).
                    val bytes = try {
                        id?.let { downloadMedia(token, it) }
                    } catch (_: BackupTooLargeException) {
                        return@withToken mapOf("error" to "cloud_unreadable", "previous" to (primary == null))
                    }
                    if (DriveSyncLogic.shouldCacheSnapshot(previous, bytes)) {
                        downloaded = Snapshot(androidAccount, DriveSnapshot(primary, prev))
                    }
                    mapOf("bytes" to bytes, "previous" to (primary == null && prev != null))
                }
                main.post { done(res) }
            }
        }.isSuccess
        if (!queued) done(mapOf("error" to "error"))
    }

    fun upload(bytes: ByteArray, done: (Map<String, Any?>) -> Unit) {
        val acc = signedInAccount()
        val androidAccount = acc?.account
        if (androidAccount == null) {
            done(mapOf("ok" to false, "error" to "auth_needed"))
            return
        }
        val queued = runCatching {
            io.execute {
                val source = downloaded
                if (source == null || source.account != androidAccount) {
                    main.post { done(mapOf("ok" to false, "error" to "error")) }
                    return@execute
                }
                val res = try {
                    withToken(androidAccount) { token ->
                        runCatching { removeStaleStaging(token) }
                        val ok = source.files.publish(
                            current = { DriveSnapshot(findFileId(token, PRIMARY_NAME), findFileId(token, PREV_NAME)) },
                            bytes = bytes,
                            stage = { uploadMultipart(token, STAGING_NAME, bytes) },
                            read = { downloadMedia(token, it) },
                            promote = { renameFile(token, it, PRIMARY_NAME) },
                            promoteToPrevious = { renameFile(token, it, PREV_NAME) },
                            remove = { deleteFile(token, it) },
                        )
                        if (!ok) return@withToken mapOf("ok" to false, "error" to "error")
                        val now = System.currentTimeMillis()
                        prefs.edit().putLong(KEY_LAST_SYNC, now).apply()
                        mapOf("ok" to true, "syncedAt" to now)
                    }
                } finally {
                    if (downloaded === source) downloaded = null
                }
                main.post { done(res) }
            }
        }.isSuccess
        if (!queued) done(mapOf("ok" to false, "error" to "error"))
    }

    private fun withToken(
        androidAccount: android.accounts.Account,
        block: (String) -> Map<String, Any?>,
    ): Map<String, Any?> {
        var token: String? = null
        for (attempt in 0..1) {
            try {
                token = GoogleAuthUtil.getToken(appCtx, androidAccount, OAUTH_SCOPE)
                return block(token)
            } catch (_: HttpUnauthorizedException) {
                val bad = token
                if (bad != null) runCatching { GoogleAuthUtil.clearToken(appCtx, bad) }
                if (attempt == 1) return mapOf("ok" to false, "error" to "auth_needed")
            } catch (_: UserRecoverableAuthException) {
                return mapOf("ok" to false, "error" to "auth_needed")
            } catch (_: IOException) {
                return mapOf("ok" to false, "error" to "offline")
            } catch (e: Exception) {
                return mapOf("ok" to false, "error" to "error", "detail" to errorDetail("drive", e))
            }
        }
        return mapOf("ok" to false, "error" to "error")
    }

    /** the newest file called [name] in the app's Drive folder, or null */
    private fun findFileId(token: String, name: String): String? {
        val q = URLEncoder.encode("name='$name' and trashed=false", "UTF-8")
        val url = URL("https://www.googleapis.com/drive/v3/files?spaces=appDataFolder&q=$q&fields=files(id),nextPageToken,incompleteSearch&orderBy=modifiedTime%20desc&pageSize=1")
        val conn = openConn(url, "GET", token)
        try {
            val code = conn.responseCode
            if (code == 401) throw HttpUnauthorizedException()
            if (code !in 200..299) throw IOException("Drive list HTTP $code")
            val body = conn.inputStream.bufferedReader().use { it.readText() }
            val response = JSONObject(body)
            val files = response.getJSONArray("files")
            if (response.optBoolean("incompleteSearch") ||
                (files.length() == 0 && response.optString("nextPageToken").isNotEmpty())
            ) throw IOException("Incomplete Drive listing")
            if (files.length() == 0) return null
            val id = files.getJSONObject(0).getString("id")
            if (id.isBlank()) throw IOException("Missing Drive file id")
            return id
        } finally {
            conn.disconnect()
        }
    }

    /**
     * Staging copies left by an upload that broke off (no signal, app closed) stay in the hidden Drive folder and count
     * against the person's storage. Copies older than an hour are no one's upload in progress any more, so they go
     * (audit a9b0d80, R2). Best effort: a failure here never stops the sync.
     */
    private fun removeStaleStaging(token: String) {
        val q = URLEncoder.encode("name='$STAGING_NAME' and trashed=false", "UTF-8")
        val url = URL("https://www.googleapis.com/drive/v3/files?spaces=appDataFolder&q=$q&fields=files(id,modifiedTime)&pageSize=20")
        val conn = openConn(url, "GET", token)
        val stale = mutableListOf<String>()
        try {
            val code = conn.responseCode
            if (code == 401) throw HttpUnauthorizedException()
            if (code !in 200..299) return
            val files = JSONObject(conn.inputStream.bufferedReader().use { it.readText() }).optJSONArray("files") ?: return
            val now = System.currentTimeMillis()
            for (i in 0 until files.length()) {
                val f = files.optJSONObject(i) ?: continue
                val id = f.optString("id")
                val at = DriveSyncLogic.parseRfc3339(f.optString("modifiedTime")) ?: continue
                if (id.isNotBlank() && DriveSyncLogic.isStaleStaging(at, now)) stale.add(id)
            }
        } finally {
            conn.disconnect()
        }
        for (id in stale) runCatching { deleteFile(token, id) }
    }

    private fun downloadMedia(token: String, fileId: String): ByteArray {
        val url = URL("https://www.googleapis.com/drive/v3/files/$fileId?alt=media")
        val conn = openConn(url, "GET", token)
        try {
            val code = conn.responseCode
            if (code == 401) throw HttpUnauthorizedException()
            if (code !in 200..299) throw IOException("Drive download HTTP $code")
            return conn.inputStream.use { input ->
                val out = ByteArrayOutputStream()
                val buf = ByteArray(16384)
                var total = 0
                while (true) {
                    val r = input.read(buf)
                    if (r <= 0) break
                    total += r
                    if (total > MAX_BYTES) throw BackupTooLargeException()
                    out.write(buf, 0, r)
                }
                out.toByteArray()
            }
        } finally {
            conn.disconnect()
        }
    }

    private fun deleteFile(token: String, fileId: String) {
        val conn = openConn(URL("https://www.googleapis.com/drive/v3/files/$fileId"), "DELETE", token)
        try {
            val code = conn.responseCode
            if (code == 401) throw HttpUnauthorizedException()
        } finally {
            conn.disconnect()
        }
    }

    private fun renameFile(token: String, fileId: String, newName: String) {
        val conn = openConn(URL("https://www.googleapis.com/drive/v3/files/$fileId"), "PATCH", token)
        conn.doOutput = true
        conn.setRequestProperty("Content-Type", "application/json; charset=UTF-8")
        try {
            val payload = JSONObject().put("name", newName).toString().toByteArray(Charsets.UTF_8)
            conn.outputStream.use { it.write(payload) }
            val code = conn.responseCode
            if (code == 401) throw HttpUnauthorizedException()
            if (code !in 200..299) throw IOException("Drive rename HTTP $code")
        } finally {
            conn.disconnect()
        }
    }

    /** uploads a new file called [name] and returns its id (empty when Drive did not say) */
    private fun uploadMultipart(token: String, name: String, bytes: ByteArray): String {
        val boundary = "huhulingo_sync_${System.currentTimeMillis()}"
        val url = URL("https://www.googleapis.com/upload/drive/v3/files?uploadType=multipart&fields=id,modifiedTime")
        val conn = openConn(url, "POST", token)
        conn.doOutput = true
        conn.setRequestProperty("Content-Type", "multipart/related; boundary=$boundary")
        try {
            val meta = JSONObject()
                .put("name", name)
                .put("parents", org.json.JSONArray().put("appDataFolder"))
                .toString()
            conn.outputStream.use { out ->
                out.write("--$boundary\r\nContent-Type: application/json; charset=UTF-8\r\n\r\n$meta\r\n".toByteArray(Charsets.UTF_8))
                out.write("--$boundary\r\nContent-Type: application/octet-stream\r\n\r\n".toByteArray(Charsets.UTF_8))
                out.write(bytes)
                out.write("\r\n--$boundary--\r\n".toByteArray(Charsets.UTF_8))
                out.flush()
            }
            val code = conn.responseCode
            if (code == 401) throw HttpUnauthorizedException()
            if (code !in 200..299) throw IOException("Drive upload HTTP $code")
            val body = runCatching { conn.inputStream.bufferedReader().use { it.readText() } }.getOrDefault("")
            return runCatching { JSONObject(body).optString("id") }.getOrDefault("")
        } finally {
            conn.disconnect()
        }
    }

    private fun openConn(url: URL, method: String, token: String): HttpURLConnection =
        (url.openConnection() as HttpURLConnection).apply {
            requestMethod = method
            connectTimeout = 15000
            readTimeout = 25000
            setRequestProperty("Authorization", "Bearer $token")
            setRequestProperty("User-Agent", "HuhuChinese-Android/2.0")
        }

    fun release() {
        signInCb = null
        consentAccount = null
        io.shutdownNow()
    }

    private class HttpUnauthorizedException : Exception()

    /** the Drive copy is larger than any backup this app reads: a content problem, not the network */
    private class BackupTooLargeException : IOException("Backup exceeds 16 MB limit")

    /**
     * A short line the learner can read out or copy when sync fails (shown small under the message): the Google
     * sign-in status code and its name, or where a refusal came from and Google's own reason. Shown on the phone
     * only, never sent anywhere. Anything that looks like an email address is cut out.
     */
    private fun signInDetail(status: Int): String =
        DriveSyncLogic.formatSignInDetail(
            status,
            runCatching { GoogleSignInStatusCodes.getStatusCodeString(status) }.getOrNull(),
        )

    private fun errorDetail(stage: String, e: Throwable): String {
        // explicit names: R8 may rename the classes, the reason Google gives stays readable
        val kind = when (e) {
            is GoogleAuthException -> "GoogleAuthException"
            is SecurityException -> "SecurityException"
            is IllegalArgumentException -> "IllegalArgumentException"
            is IllegalStateException -> "IllegalStateException"
            else -> e.javaClass.simpleName.ifBlank { "Exception" }
        }
        return DriveSyncLogic.formatErrorDetail(stage, kind, e.message)
    }

    companion object {
        private const val PREFS = "drive_sync"
        private const val KEY_LAST_SYNC = "last_sync_ms"
        private const val DRIVE_APPDATA_SCOPE = "https://www.googleapis.com/auth/drive.appdata"
        private const val OAUTH_SCOPE = "oauth2:$DRIVE_APPDATA_SCOPE"
        private const val STAGING_NAME = "huhulingo-pending.tmp"
        private const val PRIMARY_NAME = "huhulingo-sync.huhulingo"
        private const val PREV_NAME = "huhulingo-prev.huhulingo"
        private const val MAX_BYTES = 16 * 1024 * 1024
    }
}

internal object DriveSyncLogic {
    const val STAGING_STALE_MS = 60 * 60 * 1000L
    const val DETAIL_MAX = 90
    private val EMAIL_LIKE = Regex("[^\\s@]+@[^\\s@]+")

    fun parseRfc3339(s: String): Long? = runCatching {
        // Drive writes e.g. 2026-12-14T13:05:45.123Z
        val f = java.text.SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss", java.util.Locale.US)
        f.timeZone = java.util.TimeZone.getTimeZone("UTC")
        f.parse(s.take(19))?.time
    }.getOrNull()

    fun isStaleStaging(modifiedMs: Long, nowMs: Long): Boolean =
        modifiedMs < nowMs - STAGING_STALE_MS

    fun mapSignInErrorCode(statusCode: Int): String = when (statusCode) {
        12501 -> "cancelled"
        10 -> "oauth_unconfigured"
        7 -> "offline"
        else -> "error"
    }

    fun shouldCacheSnapshot(previous: Boolean, bytes: ByteArray?): Boolean =
        !previous && (bytes == null || bytes.isNotEmpty())

    fun formatErrorDetail(stage: String, kind: String, rawMessage: String?): String {
        val msg = (rawMessage ?: "")
            .replace(EMAIL_LIKE, "…")
            .replace(Regex("\\s+"), " ")
            .trim()
            .take(DETAIL_MAX)
        return if (msg.isEmpty()) "$stage $kind" else "$stage $kind: $msg"
    }

    fun formatSignInDetail(status: Int, statusName: String?): String {
        val name = statusName?.takeIf { it.isNotBlank() && !it.startsWith("unknown", ignoreCase = true) }
        return if (name == null) "sign-in $status" else "sign-in $status $name"
    }
}
