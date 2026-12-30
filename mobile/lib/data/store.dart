/// The progress store. Same keys and values as the earlier version (up to 1.17): JSON text under the old key names,
/// which must never be renamed (a backup code, the Android backup and the move from v1.x all rely on them).
///
/// Everything is kept in memory; file writes are coalesced and dispatched off the main UI isolate via a background
/// isolate (tmp + rename atomically) so answers never stall animations with synchronous fsync(). When the app goes
/// to the background ([flushSync]), everything waiting is written immediately.
///
/// Schema versions (xc_schema), as in store.js:
///   1  up to v1.7   mm_stats {id: [right, wrong] or [right, wrong, level]}, hsk16_known, mm_lang, hsk16_ui, hsk16_theme
///   2  v1.8–v1.11   + xc_mem, xc_log, xc_logA, xc_goal, xc_w, xc_fit, xc_onb, xc_lvl, xc_rem, xc_tests, xc_rest,
///                   xc_game, xc_amb, xc_note
///   3  v1.12        everything in IndexedDB; new: xc_days, xc_bk (later versions only added keys)
///   4  v2.0.8       the HSK 2025 word changes: progress of the few ids that changed meaning is moved or cleared
///                   ([word_moves.dart]); `xc_note['w25']` marks it done, so a damaged xc_schema never runs it again
/// Migrations run in order, once, on the data in memory, and never delete a key.
library;

import 'dart:async';
import 'dart:convert' show jsonDecode, utf8;
import 'dart:io';
import 'dart:isolate';

import '../engine/js.dart';
import 'progress_marks.dart' show salvageNote;
import 'progress_rows.dart';
import 'word_moves.dart';

abstract class KvBackend {
  Map<String, String> loadAll();
  void write(Map<String, String?> changes);
  Future<void> writeAsync(Map<String, String?> changes) async => write(changes);
  bool get prefersAsync => false;
}

/// in memory only (tests)
class MemoryBackend implements KvBackend {
  final Map<String, String> box;
  MemoryBackend([Map<String, String>? init]) : box = init ?? {};
  @override
  Map<String, String> loadAll() => Map.of(box);
  @override
  void write(Map<String, String?> changes) {
    changes.forEach((k, v) => v == null ? box.remove(k) : box[k] = v);
  }

  @override
  Future<void> writeAsync(Map<String, String?> changes) async => write(changes);
  @override
  bool get prefersAsync => false;
}

final _keyOk = RegExp(r'^[A-Za-z0-9_.-]+$');

/// Writes a batch the slow way: every value to its own temp file `<key>.json.<seq>.tmp`, flushed to disk and
/// byte-length verified before any rename. The temp name carries the batch number, so two writers never share a
/// temp file (v2.0.8). Runs on the background isolate.
void _writeTemps(String dirPath, int seq, Map<String, String?> changes) {
  final dir = Directory(dirPath);
  if (!dir.existsSync()) dir.createSync(recursive: true);
  changes.forEach((k, v) {
    if (v == null || !_keyOk.hasMatch(k)) return;
    final bytes = utf8.encode(v);
    final tmp = File('$dirPath/$k.json.$seq.tmp');
    tmp.writeAsBytesSync(bytes, flush: true);
    if (tmp.lengthSync() != bytes.length) {
      throw FileSystemException('Short write for $k', tmp.path);
    }
  });
}

/// one file per key: `<dir>/<key>.json` (keys are plain names like xc_mem)
///
/// Every batch gets a number. The slow part of a background batch (writing and flushing its temp files) runs on
/// another isolate, but the renames that make it visible run back on this isolate, where they cannot interleave with
/// [write]. A key that a later batch already wrote is not renamed again, so an older batch never replaces a newer
/// value, whichever finishes first.
class FileBackend implements KvBackend {
  final Directory dir;
  FileBackend(this.dir);

  // A file that could not be read is not an empty category.
  final Set<String> unreadable = {};

  /// the phone refused to read these at this start, though the files may be whole: they stay where they are. One refused
  /// at the start before as well (its marker `<key>.unread` is there) counts as [unreadable] (QA B1)
  final Set<String> refused = {};

  /// the [unreadable] ones whose bytes were never seen: moved aside under a name of their own ([asideOf]) and brought back
  /// by the first start that can read them, unless the key has a file again by then or was deleted (QA round 2, B1)
  final Set<String> neverRead = {};
  static const _asideEnd = '.refused.damaged';
  File asideOf(String k) =>
      File('${dir.path}/$k.json.${DateTime.now().microsecondsSinceEpoch}${neverRead.contains(k) ? _asideEnd : '.damaged'}');

  List<File> _aside() => [
    for (final f in dir.listSync())
      if (f is File && f.path.endsWith(_asideEnd)) f,
  ]..sort((a, b) => b.path.compareTo(a.path)); // the newest first

  void _bringBack(Map<String, String> out) {
    try {
      for (final f in _aside()) {
        final name = f.uri.pathSegments.last;
        final k = name.substring(0, name.indexOf('.json.'));
        final home = File('${dir.path}/$k.json');
        if (home.existsSync()) continue;
        try {
          beforeRead?.call(f);
          final text = f.readAsStringSync();
          jsonDecode(text);
          f.renameSync(home.path);
          out[k] = text;
        } catch (_) {}
      }
    } catch (_) {}
  }

  /// tests only: stands for a phone whose storage fails
  void Function(File f)? beforeRead;
  int _seq = 0;

  /// per key: the number of the last batch whose value is on disk
  final Map<String, int> _onDisk = {};

  /// tests only: awaited after a background batch wrote its temp files and before they are renamed, so a test can
  /// run a pause flush in exactly that moment
  Future<void> Function()? beforeSettle;

  @override
  bool get prefersAsync => true;

  @override
  Map<String, String> loadAll() {
    unreadable.clear();
    refused.clear();
    neverRead.clear();
    final out = <String, String>{};
    if (!dir.existsSync()) dir.createSync(recursive: true);
    for (final f in dir.listSync()) {
      if (f is! File) continue;
      if (f.path.endsWith('.tmp')) {
        // left by a write the app did not live to finish: the .json beside it still holds the last saved value
        try {
          f.deleteSync();
        } catch (_) {}
        continue;
      }
      if (!f.path.endsWith('.json')) continue;
      final name = f.uri.pathSegments.last;
      final k = name.substring(0, name.length - 5);
      // a read that fails once is asked again: settings were moved aside for a passing fault of the phone's storage
      final marker = File('${dir.path}/$k.unread');
      for (var left = 1; left >= 0; left--) {
        List<int>? bytes;
        try {
          beforeRead?.call(f);
          bytes = f.readAsBytesSync();
          out[k] = utf8.decode(bytes);
        } catch (_) {
          if (left > 0) continue;
          // read, but no text: damaged; not read at all: perhaps only for now
          final again = marker.existsSync();
          (bytes != null || again ? unreadable : refused).add(k);
          if (bytes == null && again) neverRead.add(k);
        }
        try {
          refused.contains(k) ? marker.writeAsStringSync('') : (marker.existsSync() ? marker.deleteSync() : null);
        } catch (_) {}
        break;
      }
    }
    _bringBack(out);
    return out;
  }

  void _settle(int seq, Map<String, String?> changes) {
    final path = dir.path;
    changes.forEach((k, v) {
      if (!_keyOk.hasMatch(k)) return;
      final tmp = File('$path/$k.json.$seq.tmp');
      if ((_onDisk[k] ?? 0) > seq) {
        // a later batch already wrote this key: drop this older value
        if (tmp.existsSync()) tmp.deleteSync();
        return;
      }
      final f = File('$path/$k.json');
      if (v == null) {
        if (f.existsSync()) f.deleteSync();
        // (deleted by the learner: an older copy never comes back)
        for (final old in _aside()) {
          if (old.uri.pathSegments.last.startsWith('$k.json.')) old.deleteSync();
        }
      } else {
        tmp.renameSync(f.path);
      }
      _onDisk[k] = seq;
    });
  }

  @override
  void write(Map<String, String?> changes) {
    final seq = ++_seq;
    try {
      _writeTemps(dir.path, seq, changes);
      _settle(seq, changes);
    } catch (_) {
      _dropTemps(seq, changes);
      rethrow;
    }
  }

  @override
  Future<void> writeAsync(Map<String, String?> changes) async {
    final seq = ++_seq;
    final path = dir.path;
    final copy = Map<String, String?>.of(changes);
    try {
      await Isolate.run(() => _writeTemps(path, seq, copy));
      final hook = beforeSettle;
      if (hook != null) await hook();
      _settle(seq, copy);
    } catch (_) {
      _dropTemps(seq, copy);
      rethrow;
    }
  }

  void _dropTemps(int seq, Map<String, String?> changes) {
    for (final k in changes.keys) {
      try {
        final tmp = File('${dir.path}/$k.json.$seq.tmp');
        if (tmp.existsSync()) tmp.deleteSync();
      } catch (_) {}
    }
  }
}

class Store {
  static const schema = 4;
  final KvBackend backend;
  final Map<String, String> _mem = {};
  final Set<String> _dirty = {};
  Timer? _flushTimer;
  bool _writing = false;
  bool _queued = false;

  /// the keys of the background batch being written now (not on disk yet)
  Set<String> _inflight = const {};
  Future<bool>? _inflightDone;
  int from = schema;
  String mode = 'file';
  int _fails = 0;
  final Set<String> _protected = {};
  // A few optional keys are overwritten without ever being read by a screen.
  final Set<String> _unchecked = {};
  bool get canPersist => mode == 'file' && _protected.isEmpty;
  // Journal learner actions only while a restore can still roll back.
  List<void Function()>? pendingAnswers;
  static const _prefix = 'recovery_';
  static const _recoverable = {'xc_spk', 'xc_bct', 'xc_gram', 'xc_note', 'mm_stats', 'xc_mem', 'xc_log', 'xc_logA'};
  final _working = <String, String>{};
  Set<String> get protectedKeys => Set.unmodifiable(_protected);

  bool checkForBackup() {
    for (final key in _unchecked.toList()) {
      get(key);
    }
    return canPersist;
  }

  bool get hasProtectedFiles => _protected.isNotEmpty;
  bool canRecover(Set<String> keys) => mode == 'file' && hasProtectedFiles && keys.containsAll(_protected);

  /// Only a confirmed file import containing every damaged category can
  /// replace it. Preserve the original bytes even after a successful repair.
  Future<bool> _archiveProtected(Set<String> validated) async {
    final files = backend;
    if (mode != 'file' || files is! FileBackend || !validated.containsAll(_protected)) return false;
    final keys = Set.of(_protected);
    try {
      for (final key in keys) {
        final source = File('${files.dir.path}/$key.json');
        final bytes = await source.readAsBytes();
        final copy = File('${source.path}.${DateTime.now().microsecondsSinceEpoch}.damaged');
        await copy.create(exclusive: true);
        await copy.writeAsBytes(bytes, flush: true);
      }
    } on FileSystemException {
      return false;
    }
    if (mode != 'file' || !keys.containsAll(_protected)) return false;
    // The fresh data is written only by persistRecovery, after import.
    return true;
  }

  Future<bool> persistRecovery(Set<String> validated) async {
    await idle();
    if (!await _archiveProtected(validated)) return false;
    final changes = {for (final key in _protected) key: _mem[key]};
    if (changes.values.any((v) => v == null)) return false;
    await backend.writeAsync(changes);
    _protected.removeAll(changes.keys);
    for (final key in changes.keys) {
      if (_working.remove(key) != null) _dirty.add('$_prefix$key');
    }
    for (final key in changes.keys) {
      if (_mem[key] != changes[key]) _dirty.add(key);
    }
    return persist();
  }

  // Leave damaged originals untouched. Load a working copy containing
  // healthy rows and new reviews if one was saved in a prior session.
  Object? _protect(String key, Object? fallback) {
    _dirty.remove(key);
    if (_protected.add(key)) onPersistError?.call();
    final copy = _working[key];
    if (copy != null) {
      try {
        final decoded = _decode(key, copy);
        if (validProgressRows(key, decoded)) {
          _mem[key] = copy;
          return decoded;
        }
      } on FormatException {
        // Keep the original protected even if the working copy failed.
      }
    }
    return fallback;
  }

  // Do not let a fallback value replace a truncated file. Keep valid
  // categories writable, but never sync or restore a partial snapshot.
  static Object? _decode(String key, String value) {
    final decoded = jsonOrNullStrict(value);
    if (const {'xc_bct', 'xc_gram', 'xc_mem', 'mm_stats', 'xc_note'}.contains(key) && decoded is! Map ||
        const {'xc_log', 'xc_logA'}.contains(key) && decoded is! List) {
      throw const FormatException();
    }
    return decoded;
  }

  /// Optional callback invoked when disk persistence fails repeatedly so UI can alert the learner.
  void Function()? onPersistError;

  /// bumped by every write: what the screens computed from the data stays valid while it is unchanged
  int ver = 0;

  /// bumped only on learning-progress keys (excludes ephemeral UI/note writes)
  int progressVer = 0;

  static const _uiOnlyKeys = {'hsk16_ui', 'hsk16_theme', 'xc_note', 'xc_fx', 'xc_fxd', 'xc_bk', 'xc_onb', 'mm_lang', 'xc_sim', 'xc_simr'};

  Store(this.backend);

  /// load everything; [preloaded] avoids reading the disk twice during boot.
  void open({Map<String, String>? legacy, bool adopt = false, Map<String, String>? preloaded, bool resume = false}) {
    Map<String, String> saved;
    if (preloaded != null) {
      saved = preloaded;
    } else {
      try {
        saved = backend.loadAll();
      } catch (_) {
        saved = {};
        mode = 'memory';
      }
    }
    if (backend case FileBackend files) {
      for (final key in files.unreadable) {
        if (_resettable.contains(key)) {
          _setAside(key, null);
        } else {
          _protected.add(key);
        }
      }
      _protected.addAll(files.refused);
      _unchecked.addAll(saved.keys);
    }
    _mem.addAll(saved);
    for (final key in _recoverable) {
      final copy = _mem.remove('$_prefix$key');
      if (copy != null) {
        _working[key] = copy;
        _unchecked.remove('$_prefix$key');
        if (_protected.contains(key)) _protect(key, null);
      }
    }
    if (legacy == null || legacy.isEmpty || hasProtectedFiles) return;
    if (resume) {
      _fillMissing(legacy, saved);
      return;
    }
    if (saved.containsKey('xc_schema') && !adopt) return;
    // QA retest 15 Dec (R3-1): a damaged xc_schema is moved aside and written again; if that write never landed,
    // the next start has progress but no schema. The old version's data never goes over progress that is here.
    if (!adopt && hasProgress(saved)) return;
    // Legacy adoption can clear every key. Do not adopt over damaged data.
    for (final key in _unchecked.toList()) {
      get(key);
    }
    if (hasProtectedFiles) return;
    if (adopt) {
      _dirty.addAll(_mem.keys);
      _mem.clear();
    }
    legacy.forEach((k, v) {
      _mem[k] = v;
      _dirty.add(k);
    });
  }

  Object? _j(String k) => get(k);

  /// QA retest of 7bd17f5 (R4-1): a move from v1.x that was cut off mid-write left some of its keys on disk. Only the
  /// keys still missing are taken; the ones already here (moved, migrated, maybe practised on) stay. When the word
  /// stats came in raw, the schema is set back to 1 so [migrate] runs its first step again: that step leaves rows
  /// that are already migrated as they are.
  void _fillMissing(Map<String, String> legacy, Map<String, String> saved) {
    for (final key in _unchecked.toList()) {
      get(key);
    }
    if (hasProtectedFiles) return;
    var raw = false;
    legacy.forEach((k, v) {
      if (k == 'xc_legacy' || k == 'xc_schema' || saved.containsKey(k) || saved.containsKey('$_prefix$k')) return;
      _mem[k] = v;
      _dirty.add(k);
      if (k == 'mm_stats' || k == 'hsk16_known') raw = true;
    });
    if (raw) {
      _mem['xc_schema'] = '1';
      _dirty.add('xc_schema');
    }
  }

  /// True when [saved] (the files read at start) holds learning progress: word stats, known words or any xc_ key
  /// but the two that only describe the store (xc_schema, xc_legacy), also as a working copy.
  static bool hasProgress(Map<String, Object?> saved) {
    for (var k in saved.keys) {
      if (k.startsWith(_prefix)) k = k.substring(_prefix.length);
      if (k == 'mm_stats' || k == 'hsk16_known') return true;
      if (k.startsWith('xc_') && k != 'xc_schema' && k != 'xc_legacy') return true;
    }
    return false;
  }

  int version() {
    final v = _j('xc_schema');
    final n = v is num ? v.toInt() : (v is String ? int.tryParse(v) ?? 0 : 0);
    if (n != 0) return n;
    if (_mem.keys.any((k) => k.startsWith('xc_'))) return 2;
    if (_mem.containsKey('mm_stats') || _mem.containsKey('hsk16_known')) return 1;
    return schema;
  }

  void _m1(Set<String> ids) {
    var st = _j('mm_stats');
    if (st is! Map) {
      st = <String, dynamic>{};
      final known = _j('hsk16_known');
      if (known is List) {
        for (final id in known) {
          if (id is String && ids.contains(id)) st[id] = [1, 0];
        }
      }
    }
    final out = <String, dynamic>{};
    st.forEach((k, e) {
      if (e is! List) return;
      final l = List<dynamic>.of(e);
      if (l.length < 3) {
        // a short v1 row gets 0, never null: validStatsRow rejects null, and one rejected row would protect the
        // whole category and stop backups (audit a9b0d80, R1)
        while (l.length < 2) {
          l.add(0);
        }
        for (var i = 0; i < 2; i++) {
          final v = l[i];
          if (v is! num || !v.isFinite || v < 0) l[i] = 0;
        }
        l.add(cli(i32(l[0]) - i32(l[1]), 0, 20));
      }
      out['$k'] = l;
    });
    put('mm_stats', jsJson(out));
  }

  /// True when the raw text of a word-keyed value names one of the ids [wordMoves2025] / [wordResets2025] touch:
  /// a cheap look, so a store without them is never decoded here (the engine decodes it once, right after).
  bool _names2025(String k) {
    final v = _mem[k];
    if (v == null) return false;
    for (final id in [...wordMoves2025.keys, ...wordResets2025]) {
      if (v.contains('"$id"') || v.contains('"$id|') || v.contains('|$id"')) return true;
    }
    return false;
  }

  bool get _w25Done {
    final n = _mem.containsKey('xc_note') ? _j('xc_note') : null;
    return n is Map && n['w25'] == 1;
  }

  /// `xc_note['w25'] = 1`, only on a store that holds word progress (an empty store gets no xc_ key from this)
  void _markW25() {
    if (_w25Done) return;
    if (!_mem.containsKey('mm_stats') && !_mem.containsKey('xc_mem') && !_mem.containsKey('xc_log')) return;
    if (_protected.contains('xc_note')) return;
    final n = _mem.containsKey('xc_note') ? _j('xc_note') : null;
    if (_mem.containsKey('xc_note') && n is! Map) return;
    final out = n is Map ? Map<String, dynamic>.from(n) : <String, dynamic>{};
    out['w25'] = 1;
    put('xc_note', jsJson(out));
  }

  /// schema 3 → 4: the HSK 2025 word changes ([word_moves.dart]). Rows move to the id that now carries the learned
  /// meaning, or are cleared; answer-log rows of a cleared word stay under its retired id. Once only ([_markW25]).
  void _m3() {
    if (_w25Done) return;
    final names = {for (final k in const ['xc_mem', 'mm_stats', 'xc_log', 'xc_logA', 'xc_ear']) k: _names2025(k)};
    if (names.values.any((b) => b)) {
      final mem = names['xc_mem']! ? _j('xc_mem') : null, st = names['mm_stats']! ? _j('mm_stats') : null;
      // a move is left out when its new id already has a row (that row was made on the new meaning); the raw text
      // is enough to tell, so nothing is decoded for it
      final moves = <String, String>{};
      wordMoves2025.forEach((from, to) {
        if ((_mem['xc_mem'] ?? '').contains('"$to"') || (_mem['mm_stats'] ?? '').contains('"$to"')) return;
        moves[from] = to;
      });
      void keep(String k, Object? v) {
        if (v != null && !_protected.contains(k)) put(k, jsJson(v));
      }

      if (mem != null) keep('xc_mem', remapRows(mem, moves));
      if (st != null) keep('mm_stats', remapRows(st, moves));
      for (final k in const ['xc_log', 'xc_logA']) {
        if (names[k]!) keep(k, remapLog(_j(k), moves));
      }
      if (names['xc_ear']!) keep('xc_ear', remapEar(_j('xc_ear'), moves));
    }
    _markW25();
  }

  void migrate(Set<String> ids) {
    from = version();
    for (var v = from; v < schema; v++) {
      if (v == 1) _m1(ids);
      if (v == 3) _m3();
    }
    _markW25();
    if (_j('xc_schema') != schema) put('xc_schema', '$schema');
    flush();
  }

  void put(String k, String? v) {
    if (v == null ? !_mem.containsKey(k) : _mem[k] == v) return;
    if (_unchecked.contains(k)) get(k);
    ver++;
    if (!_uiOnlyKeys.contains(k)) progressVer++;
    if (v == null) {
      _mem.remove(k);
    } else {
      _mem[k] = v;
    }
    if (mode == 'memory') return;
    if (_protected.contains(k)) {
      if (!_recoverable.contains(k) || v == null) return;
      _working[k] = v;
      _dirty.add('$_prefix$k');
    } else {
      _dirty.add(k);
    }
    _scheduleFlush();
  }

  String? _valueToWrite(String key) =>
      key.startsWith(_prefix) ? _working[key.substring(_prefix.length)] : _mem[key];

  void _scheduleFlush() {
    if (backend.prefersAsync) {
      if (_flushTimer != null || _writing) return;
      // Coalesce burst writes (xc_log + mm_stats + xc_mem) into a single background isolate batch.
      _flushTimer = Timer(const Duration(milliseconds: 450), _flushAsync);
    } else if (!_queued) {
      _queued = true;
      scheduleMicrotask(() => Timer.run(flush));
    }
  }

  Future<void> _flushAsync() async {
    _flushTimer = null;
    if (_writing || _dirty.isEmpty || mode == 'memory') return;
    _writing = true;
    final ch = {for (final k in _dirty) k: _valueToWrite(k)};
    _dirty.clear();
    _inflight = ch.keys.toSet();
    final done = Completer<bool>();
    _inflightDone = done.future;
    try {
      await backend.writeAsync(ch);
      _wrote();
    } catch (_) {
      _dirty.addAll(ch.keys);
      _flushTimer?.cancel();
      _flushTimer = Timer(_failed() ? _stalledRetry : const Duration(milliseconds: 1500), _flushAsync);
    } finally {
      _writing = false;
      _inflight = const {};
      _inflightDone = null;
      done.complete(canPersist && _fails == 0);
      if (_dirty.isNotEmpty && mode != 'memory' && _flushTimer == null) {
        _scheduleFlush();
      }
    }
  }

  bool get writing => _writing;

  /// Wait for the actual backend before announcing a restore or uploading it.
  Future<bool> persist() async {
    if (!canPersist) return false;
    // Claim a batch without yielding between the check and the write.
    // Loop so keys dirtied during an in-flight write are persisted before returning true.
    while (true) {
      while (_inflightDone != null) {
        if (!await _inflightDone!) return false;
      }
      if (!canPersist) return false;
      if (_dirty.isEmpty) return true;
      _flushTimer?.cancel();
      _flushTimer = null;
      unawaited(_flushAsync());
    }
  }

  /// Completes once no background write is running (tests, and anyone who must know the disk is up to date).
  Future<void> idle() async {
    while (_inflightDone != null) {
      await _inflightDone;
    }
  }

  /// Immediate synchronous flush (used on lifecycle pause/background, migration, and tests). The keys of a background
  /// batch still being written are written again here with their current values: that batch is not on disk yet, and
  /// the backend drops its older values for keys this flush wrote ([FileBackend]), so nothing waits on it.
  void flush() {
    _flushTimer?.cancel();
    _flushTimer = null;
    _queued = false;
    if ((_dirty.isEmpty && _inflight.isEmpty) || mode == 'memory') return;
    final ch = {for (final k in {..._dirty, ..._inflight}) k: _valueToWrite(k)};
    _dirty.clear();
    try {
      backend.write(ch);
      _wrote();
    } catch (_) {
      _dirty.addAll(ch.keys);
      _flushTimer?.cancel();
      _flushTimer = Timer(_failed() ? _stalledRetry : const Duration(milliseconds: 1500), flush);
    }
  }

  /// Writes keep failing (a full phone, most often). The answers stay in memory and saving is tried again every
  /// [_stalledRetry] for as long as the app runs, so freeing some space saves them. Giving up (memory only until a
  /// restart) lost the practice of anyone who closed the app as told (QA audit 14 Dec).
  bool _stalled = false;
  bool get stalled => _stalled;
  static const _stalledRetry = Duration(seconds: 20);

  /// called once when saving works again after [stalled]
  void Function()? onPersistOk;

  bool _failed() {
    if (++_fails < 3) return false;
    if (!_stalled) {
      _stalled = true;
      onPersistError?.call();
    }
    return true;
  }

  void _wrote() {
    _fails = 0;
    if (!_stalled) return;
    _stalled = false;
    onPersistOk?.call();
  }

  String? raw(String k) => _mem[k];
  Iterable<String> get keys => _mem.keys;
  Map<String, Object> info() => {
    'mode': mode,
    if (hasProtectedFiles) 'protected': _protected.toList(),
    'from': from,
    'schema': schema,
    'keys': _mem.length,
  };

  /// v2.0.7: big progress values decoded in the background during boot ([predecode]); each is handed out once, by
  /// the first [get] of its key, and only while the stored text is still the one that was decoded
  final Map<String, (String, Object?)> _pre = {};

  /// Decodes the values of [keys] on a background isolate, so the first [get] of each (the engine's start) does not
  /// parse them on the screen's thread. Values that fail to parse are left to [get], which treats them as before.
  Future<void> predecode(Iterable<String> keys) async {
    final raw = <String, String>{
      for (final k in keys)
        if (_mem[k] case final v? when v.length > 4096) k: v,
    };
    if (raw.isEmpty) return;
    try {
      final out = await Isolate.run(() {
        final m = <String, Object?>{};
        raw.forEach((k, v) {
          try {
            m[k] = _decode(k, v);
          } on FormatException {
            // left to get(), which falls back the same way it always did
          }
        });
        return m;
      });
      out.forEach((k, v) {
        final r = raw[k];
        if (r != null && identical(_mem[k], r)) _pre[k] = (r, v);
      });
    } catch (_) {
      // no isolate (tests on some hosts): get() decodes as before
    }
  }

  Object? get(String k, [Object? fallback]) {
    final v = _mem[k];
    if (v == null) return fallback;
    _unchecked.remove(k);
    final pre = _pre.remove(k);
    try {
      final decoded = pre != null && identical(pre.$1, v) ? pre.$2 : _decode(k, v);
      if ((k == 'xc_log' || k == 'xc_logA') && decoded is List) {
        final fixed = repairLogRows(decoded);
        if (!identical(fixed, decoded) && validProgressRows(k, fixed)) {
          final rows = _adoptRepairedLog(k, decoded, fixed);
          if (rows != null) return rows;
        }
      }
      if (backend is FileBackend && !validProgressRows(k, decoded)) {
        if ((k == 'xc_log' || k == 'xc_logA') && decoded is List) {
          return _protect(k, decoded.where(validLogRow).toList());
        }
        if (k == 'xc_note' && decoded is Map) return _protect(k, salvageNote(decoded));
        return _protect(k, decoded);
      }
      return decoded;
    } on FormatException {
      if (backend is FileBackend) return _resettable.contains(k) ? _setAside(k, fallback) : _protect(k, fallback);
      return fallback;
    }
  }

  /// Settings, and what the app builds again by itself (rewards, the weekly look-back): a damaged file is moved
  /// aside as `<key>.json.<time>.damaged` and the key starts again from its default. Keeping it protected locked
  /// export and Drive with no way out, since no backup import repairs it (QA audit 14 Dec).
  /// QA retest 15 Dec: the other keys locked export and Drive the same way. They are moved aside too: the
  /// learning ones ([_resetLearning]) are told once, since a Drive sync or a backup file brings them back (a merge
  /// never lowers the realm and unites days, tests and papers); the rest the app builds again (the schema is
  /// written anew by [migrate], the optimizer fits again, a missing legacy mark only skips a retry).
  static const _resettable = {
    'hsk16_ui', 'hsk16_theme', 'mm_lang', 'xc_fx', 'xc_fxd', 'xc_bk', 'xc_onb', 'xc_rem', 'xc_rest', 'xc_amb',
    'xc_rw', 'xc_wrap', 'xc_sim', 'xc_simr', 'xc_bctl',
    'xc_schema', 'xc_legacy', 'xc_fit', 'xc_game', 'xc_res', ..._resetLearning,
  };
  static const _resetLearning = {
    'xc_lvl', 'xc_days', 'xc_tests', 'xc_goal', 'xc_w', 'hsk16_known', 'xc_mock', 'xc_dn', 'xc_ear',
  };

  /// learning keys moved aside this run (the app tells the learner once)
  final Set<String> resetLearning = {};
  void Function()? onResetLearning;

  Object? _setAside(String k, Object? fallback) {
    final files = backend as FileBackend;
    try {
      final f = File('${files.dir.path}/$k.json');
      if (f.existsSync()) f.renameSync(files.asideOf(k).path);
    } on FileSystemException {
      return _protect(k, fallback);
    }
    _mem.remove(k);
    _dirty.remove(k);
    if (_resetLearning.contains(k)) {
      final first = resetLearning.isEmpty;
      if (resetLearning.add(k) && first) onResetLearning?.call();
    }
    return fallback;
  }

  /// A log whose only fault was a negative answer time (B1). Earlier sessions kept such a file aside and wrote
  /// new answers to a working copy (its healthy rows, then the new ones): put the repaired rows back in front of
  /// those new answers, save the whole log again and let backups and Drive run.
  List? _adoptRepairedLog(String k, List original, List fixed) {
    var rows = fixed;
    final copy = _working[k];
    if (copy != null) {
      Object? w;
      try {
        w = _decode(k, copy);
      } on FormatException {
        w = null;
      }
      final newer = w is List ? repairLogRows(w) : null;
      // a working copy this check cannot vouch for stays where it is, and so does the protection
      if (newer == null || !validProgressRows(k, newer)) return null;
      final healthy = original.where(validLogRow).toList();
      // built from this file: its healthy rows, then the answers given since. Otherwise it holds the newest
      // answers and wins as it is.
      rows = _startsWith(newer, healthy) ? [...fixed, ...newer.sublist(healthy.length)] : newer;
      _working.remove(k);
      _dirty.add('$_prefix$k');
    }
    put(k, jsJson(rows));
    return rows;
  }

  static bool _startsWith(List rows, List head) {
    if (rows.length < head.length) return false;
    for (var i = 0; i < head.length; i++) {
      if (jsJson(rows[i]) != jsJson(head[i])) return false;
    }
    return true;
  }

  void set(String k, Object? v) => put(k, jsJson(v));

  void remove(String k) => put(k, null);
}

Object? jsonOrNullStrict(String s) {
  final v = jsonOrNull(s);
  if (v == null && s.trim() != 'null') throw const FormatException();
  return v;
}
