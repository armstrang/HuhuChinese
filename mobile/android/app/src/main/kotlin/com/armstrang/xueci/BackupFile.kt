package com.armstrang.xueci

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.ClipData
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.provider.DocumentsContract
import androidx.core.content.FileProvider
import java.io.ByteArrayOutputStream
import java.io.File
import java.util.concurrent.Executors

/**
 * Native Android file backup/restore helper using Storage Access Framework (SAF) + FileProvider:
 * - [save]: opens Android's system "Save As" picker (`ACTION_CREATE_DOCUMENT`) so the user can save
 *   a `.huhulingo` file anywhere (Downloads, Google Drive, OneDrive, SD card) with zero storage permissions.
 * - [pick]: opens Android's system file picker (`ACTION_OPEN_DOCUMENT`) accepting `.huhulingo`, `.xueci`, `.txt`, `.json`.
 * - [share]: writes a temporary file into `cache/share/` (already exposed by `file_paths.xml`) and opens the share sheet.
 * - [readUri]: safely reads up to 16 MB from any `content://` or `file://` URI (also supports "Open with Huhu Chinese").
 */
class BackupFile(private val activity: Activity) {
    private val main = Handler(Looper.getMainLooper())
    private val io = Executors.newSingleThreadExecutor { r ->
        Thread(r, "xueci-backup-file").apply { isDaemon = true }
    }

    private var pendingSaveBytes: ByteArray? = null
    private var pendingSaveDone: ((Boolean) -> Unit)? = null
    private var pendingPickDone: ((ByteArray?) -> Unit)? = null

    fun save(filename: String, bytes: ByteArray, reqCode: Int, done: (Boolean) -> Unit) {
        pendingSaveDone?.invoke(false)
        pendingSaveBytes = bytes
        pendingSaveDone = done
        // Android may close the app while the file picker is open: the copy here lets the next start finish the save
        val copy = pendingSaveFile()
        runCatching { io.execute { runCatching { copy.writeBytes(bytes) } } }
        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = "application/octet-stream"
            putExtra(Intent.EXTRA_TITLE, filename)
        }
        try {
            @Suppress("DEPRECATION")
            activity.startActivityForResult(intent, reqCode)
        } catch (_: Exception) {
            pendingSaveBytes = null
            pendingSaveDone = null
            runCatching { io.execute { runCatching { copy.delete() } } }
            done(false)
        }
    }

    fun pick(reqCode: Int, done: (ByteArray?) -> Unit) {
        pendingPickDone?.invoke(null)
        pendingPickDone = done
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = "*/*"
        }
        try {
            @Suppress("DEPRECATION")
            activity.startActivityForResult(intent, reqCode)
        } catch (_: Exception) {
            pendingPickDone = null
            done(null)
        }
    }

    fun share(filename: String, bytes: ByteArray, subject: String): Boolean {
        val file = writeShareFile(filename, bytes) ?: return false
        return openShare(file, subject)
    }

    /** writes the backup to cache/share (any thread); null when it could not be written */
    fun writeShareFile(filename: String, bytes: ByteArray): File? {
        return try {
            val dir = File(activity.cacheDir, "share")
            if (!dir.isDirectory && !dir.mkdirs()) return null
            // Clean up older temporary backup files before writing the fresh one.
            dir.listFiles()?.forEach { f ->
                if (f.isFile && f.name.endsWith(".huhulingo")) runCatching { f.delete() }
            }
            val file = File(dir, BackupFileLogic.sanitizeShareFilename(filename))
            file.writeBytes(bytes)
            file
        } catch (_: Exception) {
            null
        }
    }

    /** opens the share sheet for a file written by [writeShareFile] (main thread) */
    fun openShare(file: File, subject: String): Boolean {
        return try {
            val uri = FileProvider.getUriForFile(activity, "${activity.packageName}.files", file)
            val send = Intent(Intent.ACTION_SEND).apply {
                type = "application/octet-stream"
                putExtra(Intent.EXTRA_STREAM, uri)
                putExtra(Intent.EXTRA_SUBJECT, subject)
                putExtra(Intent.EXTRA_TEXT, subject)
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                clipData = ClipData.newRawUri("", uri)
            }
            activity.startActivity(Intent.createChooser(send, null))
            true
        } catch (_: Exception) {
            false
        }
    }

    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?, reqSave: Int, reqPick: Int): Boolean {
        if (requestCode == reqSave) {
            val bytes = pendingSaveBytes
            val cb = pendingSaveDone
            pendingSaveBytes = null
            pendingSaveDone = null
            val uri = if (resultCode == Activity.RESULT_OK) data?.data else null
            val copy = pendingSaveFile()
            if (uri == null) {
                runCatching { io.execute { runCatching { copy.delete() } } }
                cb?.invoke(false)
                return true
            }
            val app = activity.applicationContext
            val queued = runCatching {
                io.execute {
                    val full = bytes ?: runCatching { copy.readBytes() }.getOrNull()?.takeIf { it.isNotEmpty() }
                    val ok = full != null && runCatching {
                        val stream = runCatching { app.contentResolver.openOutputStream(uri, "wt") }.getOrNull()
                            ?: app.contentResolver.openOutputStream(uri, "w")
                        stream?.use { out ->
                            out.write(full)
                            out.flush()
                        } != null
                    }.getOrDefault(false)
                    // an empty file must not pass for a backup (one with something in it is never deleted: it may be older work)
                    if (!ok) runCatching {
                        val empty = app.contentResolver.openInputStream(uri)?.use { it.read() } == -1
                        if (empty) DocumentsContract.deleteDocument(app.contentResolver, uri)
                    }
                    runCatching { copy.delete() }
                    main.post { cb?.invoke(ok) }
                }
            }.isSuccess
            if (!queued) cb?.invoke(false)
            return true
        }
        if (requestCode == reqPick) {
            val cb = pendingPickDone
            pendingPickDone = null
            val uri = if (resultCode == Activity.RESULT_OK) data?.data else null
            if (uri == null) {
                cb?.invoke(null)
                return true
            }
            val app = activity.applicationContext
            val queued = runCatching {
                io.execute {
                    val bytes = readUri(app, uri)
                    main.post { cb?.invoke(bytes) }
                }
            }.isSuccess
            if (!queued) cb?.invoke(null)
            return true
        }
        return false
    }

    private fun pendingSaveFile() = File(activity.cacheDir, "pending-save.huhulingo")

    fun release() {
        pendingSaveBytes = null
        pendingSaveDone = null
        pendingPickDone = null
        io.shutdownNow()
    }

    companion object {
        fun readUri(context: Context, uri: Uri): ByteArray? = runCatching {
            context.contentResolver.openInputStream(uri)?.use { input ->
                val out = ByteArrayOutputStream()
                val buf = ByteArray(16384)
                var total = 0
                var zeroReads = 0
                while (true) {
                    val r = input.read(buf)
                    if (r < 0) break
                    if (r == 0) {
                        if (++zeroReads > 16) return null
                        continue
                    }
                    zeroReads = 0
                    total += r
                    if (!BackupFileLogic.isAllowedSize(total)) return null
                    out.write(buf, 0, r)
                }
                out.toByteArray()
            }
        }.getOrNull()
    }
}

internal object BackupFileLogic {
    const val MAX_BYTES = 16 * 1024 * 1024
    private val UNSAFE_NAME_CHARS = Regex("[^A-Za-z0-9._-]")

    fun sanitizeShareFilename(filename: String): String {
        val safeName = filename.replace(UNSAFE_NAME_CHARS, "_")
        return if (safeName.endsWith(".huhulingo")) safeName else "$safeName.huhulingo"
    }

    fun isAllowedSize(byteCount: Int): Boolean = byteCount in 0..MAX_BYTES
}
