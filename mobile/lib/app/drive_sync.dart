/// Opt-in, zero-server Google Drive (`drive.appdata`) synchronization controller.
///
/// - Stores backups inside the user's hidden personal Google Drive appDataFolder (`huhulingo-sync.huhulingo`
///   plus 1 rolling previous copy `huhulingo-prev.huhulingo`).
/// - Always uses [applyRestore] with [RestoreMode.merge], so neither phone's study is overwritten; a Drive backup this
///   version cannot read, or cannot apply, is left as it is (nothing is uploaded over it).
/// - Smart, battery-friendly triggers: syncs quietly on startup/resume (if connected & >15 min elapsed)
///   and after study sessions / backgrounding when local data is dirty — zero background wake-locks.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';

import 'app.dart';
import 'backup.dart';
import 'native.dart';

class DriveSyncStatus {
  final bool available;
  final bool connected;
  final String email;
  final bool syncing;
  final int lastSyncMs;
  final bool pendingUpload;
  final String? errorCode; // null, 'no_gms', 'oauth_unconfigured', 'cancelled', 'offline', 'auth_needed', 'error',
  // 'cloud_unreadable' (maybe a newer app's: kept), 'cloud_damaged' (no backup at all: the learner may replace it)
  /// what Google or Drive said, as the native side put it ("sign-in 10 DEVELOPER_ERROR", "token GoogleAuthException:
  /// …"): shown small under the message so a failure can be told apart; it goes with the error it came with
  final String? errorDetail;

  const DriveSyncStatus({
    this.available = false,
    this.connected = false,
    this.email = '',
    this.syncing = false,
    this.lastSyncMs = 0,
    this.pendingUpload = false,
    this.errorCode,
    this.errorDetail,
  });

  DriveSyncStatus copyWith({
    bool? available,
    bool? connected,
    String? email,
    bool? syncing,
    int? lastSyncMs,
    bool? pendingUpload,
    String? errorCode,
    String? errorDetail,
    bool clearError = false,
  }) => DriveSyncStatus(
    available: available ?? this.available,
    connected: connected ?? this.connected,
    email: email ?? this.email,
    syncing: syncing ?? this.syncing,
    lastSyncMs: lastSyncMs ?? this.lastSyncMs,
    pendingUpload: pendingUpload ?? this.pendingUpload,
    errorCode: clearError ? null : (errorCode ?? this.errorCode),
    // a new error brings its own detail (or none): an old one never stays under a new message
    errorDetail: clearError ? null : (errorCode != null ? errorDetail : (errorDetail ?? this.errorDetail)),
  );
}

/// the detail a native answer carries, trimmed; null when there is none
String? driveDetail(Map<Object?, Object?>? res) {
  final d = res?['detail'];
  if (d is! String) return null;
  final t = d.trim();
  return t.isEmpty ? null : (t.length > 120 ? t.substring(0, 120) : t);
}

class DriveSyncController extends ChangeNotifier {
  DriveSyncStatus _st = const DriveSyncStatus();
  DriveSyncStatus get state => _st;

  bool _inFlight = false;
  bool get busy => _inFlight || _st.syncing;
  bool _dirty = false;
  int _gen = 0; // counts markDirty: a change while an upload runs is not covered by that upload
  Timer? _debounce;
  static const _minResumeIntervalMs = 15 * 60 * 1000; // 15 minutes

  /// tests: show a sync state without the native side
  @visibleForTesting
  void debugState(DriveSyncStatus s) => _emit(s);

  void _emit(DriveSyncStatus next) {
    _st = next;
    notifyListeners();
  }

  /// Probes Google Play Services availability and existing signed-in Google Drive session.
  Future<void> refreshStatus() async {
    final res = await Native.I.driveStatus();
    if (res == null) {
      _emit(_st.copyWith(available: false, connected: false, email: ''));
      return;
    }
    _emit(
      _st.copyWith(
        available: res['available'] == true,
        connected: res['connected'] == true,
        email: '${res['email'] ?? ''}',
        lastSyncMs: (res['lastSyncMs'] as num?)?.toInt() ?? _st.lastSyncMs,
        clearError: true,
      ),
    );
  }

  /// Connects the user's Google account with `drive.appdata` scope and performs an initial Smart-Merge sync.
  Future<bool> connect(App a) async {
    if (busy || a.restoring) return false;
    _emit(_st.copyWith(syncing: true, clearError: true));
    final res = await Native.I.driveSignIn();
    if (res == null) {
      _emit(_st.copyWith(syncing: false, errorCode: 'no_gms'));
      return false;
    }
    final err = res['error'] as String?;
    if (res['ok'] != true) {
      _emit(
        _st.copyWith(
          syncing: false,
          connected: false,
          errorCode: err == 'cancelled' ? null : (err ?? 'error'),
          errorDetail: driveDetail(res),
          clearError: err == 'cancelled',
        ),
      );
      return false;
    }
    _emit(
      _st.copyWith(
        available: true,
        connected: true,
        email: '${res['email'] ?? ''}',
        syncing: false,
        clearError: true,
      ),
    );
    return syncNow(a, manual: true);
  }

  /// Disconnects Google Drive sync on this phone without deleting the cloud backup.
  Future<void> disconnect() async {
    _debounce?.cancel();
    _dirty = false;
    await Native.I.driveSignOut();
    _emit(
      DriveSyncStatus(
        available: _st.available,
        connected: false,
        email: '',
        syncing: false,
        lastSyncMs: 0,
        pendingUpload: false,
      ),
    );
  }

  /// Marks local progress dirty so the next debounced/background sync uploads cleanly.
  void markDirty(App a) {
    if (!_st.connected) return;
    if (!a.restoring) a.setPendingDriveWrite(true);
    _gen++;
    _dirty = true;
    if (!_st.pendingUpload) _emit(_st.copyWith(pendingUpload: true));
    _later(a);
  }

  void _later(App a) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(seconds: 25), () {
      if (_dirty && _st.connected && !_inFlight) {
        unawaited(syncNow(a, manual: false));
      }
    });
  }

  /// Called on app startup/resume: pulls & merges quietly if connected and due (or if local changes are pending).
  Future<void> syncIfDue(App a, {bool onBackground = false}) async {
    if (!_st.connected || _inFlight) return;
    if (!_dirty && a.pendingDriveWrite) markDirty(a);
    if (onBackground) {
      if (_dirty) await syncNow(a, manual: false);
      return;
    }
    final elapsed = a.nowMs() - _st.lastSyncMs;
    if (_dirty || _st.lastSyncMs == 0 || elapsed < 0 || elapsed >= _minResumeIntervalMs) {
      await syncNow(a, manual: false);
    }
  }

  /// Performs a full 2-way Smart-Merge sync with Google Drive `appDataFolder`.
  Future<bool> syncNow(App a, {bool manual = false}) async {
    if (busy || !_st.connected) return false;
    if (a.restoring) return false;
    if (!a.canBackUpProgress()) {
      _emit(_st.copyWith(pendingUpload: true, errorCode: 'local_unavailable'));
      if (manual) a.warnStorage();
      return false;
    }
    _inFlight = true;
    _debounce?.cancel();
    _emit(_st.copyWith(syncing: true, clearError: manual));
    try {
      // 1. Download existing cloud backup (if any)
      final dl = await Native.I.driveDownload();
      if (!_st.connected) return false;
      if (dl == null) {
        _dirty = true;
        a.setPendingDriveWrite(true);
        _emit(_st.copyWith(syncing: false, pendingUpload: true, errorCode: 'error'));
        return false;
      }
      final dlErr = dl['error'] as String?;
      if (dlErr != null && dlErr.isNotEmpty && dlErr != 'cloud_unreadable') {
        if (dlErr != 'auth_needed') {
          _dirty = true;
          a.setPendingDriveWrite(true);
        }
        _emit(
          _st.copyWith(
            syncing: false,
            pendingUpload: _dirty,
            errorCode: dlErr,
            errorDetail: driveDetail(dl),
            connected: dlErr == 'auth_needed' ? false : _st.connected,
          ),
        );
        return false;
      }

      // 2. Smart-Merge the cloud snapshot into this phone. Always a merge: on an empty phone it gives the same as a
      // replace, and a learner with only grammar, BCT, HSKK or Stage 0 behind them keeps it. A backup this version
      // cannot read (a newer app's, or damaged), or one that could not be applied, is never replaced by this phone's.
      final rawBytes = dl['bytes'];
      final missing = dl.containsKey('bytes') && rawBytes == null && dlErr == null;
      if (!missing) {
        final cloud = rawBytes is Uint8List && rawBytes.isNotEmpty ? await readBackupBytes(a, rawBytes) : null;
        if (!_st.connected) return false;
        if (cloud == null) {
          // Never promote an older snapshot over an unreadable primary.
          // Only a user-initiated recovery may merge it locally, with Undo.
          // A primary that plainly is no backup at all (S2) can be replaced, but only when the learner asks for it.
          final damaged = dl['previous'] != true && rawBytes is Uint8List && rawBytes.isNotEmpty &&
              await backupFault(rawBytes) == BackupFault.damaged;
          if (!_st.connected) return false;
          var recovered = false;
          if (manual && dl['previous'] != true) {
            final previous = await Native.I.drivePrevious();
            if (!_st.connected) return false;
            final bytes = previous?['bytes'];
            if (previous?['error'] == null && bytes is Uint8List && bytes.isNotEmpty) {
              final backup = await readBackupBytes(a, bytes);
              if (!_st.connected) return false;
              if (backup != null) recovered = await applyRestore(a, backup, mode: RestoreMode.merge, fromDrive: true);
            }
          }
          if (!_st.connected) return false;
          _dirty = true;
          a.setPendingDriveWrite(true);
          _emit(_st.copyWith(syncing: false, pendingUpload: true,
              errorCode: damaged ? 'cloud_damaged' : (recovered ? 'previous_recovered' : 'cloud_unreadable')));
          return false;
        }
        // QA audit 14 Dec: after an Undo, a Drive copy made before it holds what was undone; it is not merged back
        // (one made later, by another phone, still is)
        final undone = a.note[undoneKey];
        final stale = undone is num && cloud.at <= undone;
        if (!stale) {
          final ok = await applyRestore(a, cloud, mode: RestoreMode.merge, fromDrive: true, saveUndo: manual && a.hasAnyProgress());
          if (!ok) {
            if (!_st.connected) return false;
            _dirty = true;
            a.setPendingDriveWrite(true);
            _emit(_st.copyWith(syncing: false, pendingUpload: true, errorCode: 'error'));
            return false;
          }
        }
      }
      if (!_st.connected) return false;
      a.lm.pause();
      if (!await a.store.persist()) {
        if (!_st.connected) return false;
        _dirty = true;
        a.setPendingDriveWrite(true);
        _emit(_st.copyWith(syncing: false, pendingUpload: true, errorCode: 'local_unavailable'));
        return false;
      }

      // 3. Upload merged snapshot (native side rotates previous copy to huhulingo-prev.huhulingo).
      return await _upload(a);
    } catch (_) {
      if (_st.connected) {
        _dirty = true;
        a.setPendingDriveWrite(true);
        _emit(_st.copyWith(syncing: false, pendingUpload: true, errorCode: 'error'));
      }
      return false;
    } finally {
      _inFlight = false;
    }
  }

  /// Uploads this phone's progress over the file the last download offered (native side rotates the previous copy).
  /// What is noted here is what the upload holds: progress made while it travels stays pending.
  Future<bool> _upload(App a) async {
    final gen = _gen;
    final sig = a.driveSig();
    final mergedBytes = await prepareBackupBytes(a);
    if (!_st.connected) return false;
    if (mergedBytes.isEmpty || a.restoring || !a.canBackUpProgress()) {
      final oversized = mergedBytes.isEmpty && !a.restoring && a.canBackUpProgress();
      if (!a.restoring) {
        _dirty = true;
        a.setPendingDriveWrite(true);
      }
      _emit(_st.copyWith(syncing: false, pendingUpload: !a.restoring,
          errorCode: a.restoring ? null : (oversized ? 'backup_too_large' : 'local_unavailable')));
      return false;
    }
    final up = await Native.I.driveUpload(mergedBytes);
    if (!_st.connected) return false;
    if (up == null || up['ok'] != true) {
      final upErr = (up?['error'] as String?) ?? 'error';
      if (upErr != 'auth_needed') {
        _dirty = true;
        a.setPendingDriveWrite(true);
      }
      _emit(
        _st.copyWith(
          syncing: false,
          pendingUpload: true,
          errorCode: upErr,
          errorDetail: driveDetail(up),
          connected: upErr == 'auth_needed' ? false : _st.connected,
        ),
      );
      return false;
    }

    final now = (up['syncedAt'] as num?)?.toInt() ?? a.nowMs();
    if (a.note.remove(undoneKey) != null) a.saveNote();
    a.driveSynced(sig);
    final again = _gen != gen || a.driveSig() != sig;
    _dirty = again;
    a.setPendingDriveWrite(again);
    a.bkNoted();
    _emit(
      _st.copyWith(
        syncing: false,
        lastSyncMs: now,
        pendingUpload: again,
        clearError: true,
      ),
    );
    if (again) _later(a);
    return true;
  }

  /// S2: the learner asked to put this phone's progress in place of a Drive copy that plainly is no backup (see
  /// [backupFault]). The previous copy is merged in first, because the upload moves the damaged file into its place.
  /// Anything unexpected (the copy changed, reads now, or may be a newer app's) leaves Drive as it is.
  Future<bool> replaceDamaged(App a) async {
    if (busy || !_st.connected || _st.errorCode != 'cloud_damaged') return false;
    if (a.restoring) return false;
    if (!a.canBackUpProgress()) {
      _emit(_st.copyWith(pendingUpload: true, errorCode: 'local_unavailable'));
      a.warnStorage();
      return false;
    }
    _inFlight = true;
    _debounce?.cancel();
    _emit(_st.copyWith(syncing: true));
    try {
      // the previous copy first: reading it clears the native side's note of the primary, which the upload needs
      final previous = await Native.I.drivePrevious();
      if (!_st.connected) return false;
      final pBytes = previous?['bytes'];
      if (previous?['error'] == null && pBytes is Uint8List && pBytes.isNotEmpty) {
        final backup = await readBackupBytes(a, pBytes);
        if (!_st.connected) return false;
        if (backup != null &&
            !await applyRestore(a, backup, mode: RestoreMode.merge, fromDrive: true, saveUndo: a.hasAnyProgress())) {
          if (!_st.connected) return false;
          _dirty = true;
          a.setPendingDriveWrite(true);
          _emit(_st.copyWith(syncing: false, pendingUpload: true, errorCode: 'error'));
          return false;
        }
        if (!_st.connected) return false;
      }
      final dl = await Native.I.driveDownload();
      if (!_st.connected) return false;
      final raw = dl?['bytes'];
      final err = dl?['error'] as String?;
      final parsed = raw is Uint8List && raw.isNotEmpty ? await readBackupBytes(a, raw) : null;
      if (!_st.connected) return false;
      final fault = raw is Uint8List && raw.isNotEmpty && parsed == null ? await backupFault(raw) : null;
      if (!_st.connected) return false;
      if (dl == null || (err != null && err.isNotEmpty) || dl['previous'] == true || raw is! Uint8List ||
          raw.isEmpty || parsed != null || fault != BackupFault.damaged) {
        // not the damaged copy the learner saw any more: an ordinary sync decides what to do
        _dirty = true;
        a.setPendingDriveWrite(true);
        _emit(_st.copyWith(syncing: false, pendingUpload: true, clearError: true));
        _inFlight = false;
        return await syncNow(a, manual: true);
      }
      a.lm.pause();
      if (!await a.store.persist()) {
        if (!_st.connected) return false;
        _dirty = true;
        a.setPendingDriveWrite(true);
        _emit(_st.copyWith(syncing: false, pendingUpload: true, errorCode: 'local_unavailable'));
        return false;
      }
      return await _upload(a);
    } catch (_) {
      if (_st.connected) {
        _dirty = true;
        a.setPendingDriveWrite(true);
        _emit(_st.copyWith(syncing: false, pendingUpload: true, errorCode: 'error'));
      }
      return false;
    } finally {
      _inFlight = false;
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
