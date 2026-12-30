/// Progress backup & cross-device smart merge:
/// - Binary `.huhulingo` file & Google Drive format: `"HUHU2\n"` + deflate-raw(JSON v3 with full answer logs).
/// - Legacy text codes (backward compatible with v1.x/v2.0): `"XUECI1:"` + base64url(deflate-raw(JSON)) or `"XUECI0:"` +
///   base64url(JSON). Automatically accepted when importing `.txt` files too.
/// - Smart Merge (`RestoreMode.merge`) combines progress across two devices without losing recent reviews, streak days,
///   answer logs, grammar, BCT, HSKK, rewards, Sharp Ear, look backs, Syllabus Map marks, or earned realms.
/// - Local Pre-Restore Undo Snapshot lets the learner revert the last restore with one tap.
library;

import 'dart:convert';
import 'dart:io' show File, RawZLibFilter, ZLibCodec;
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show visibleForTesting;

import '../data/progress_rows.dart';
import '../data/progress_marks.dart';
import '../data/word_moves.dart' show remapBackupPayload;
import '../data/words.dart' show langs;
import '../engine/js.dart';
import '../engine/model.dart';
import '../i18n/l10.dart' show jsTruthy;
import 'app.dart';
import 'clock_mend.dart';
import 'deletions.dart';
import 'me.dart';
import 'hskk.dart';
import 'lesson/marks.dart' show LessonMarks;
import 'lesson/review_queue.dart' show ReviewQueue;
import 'shadow.dart' show ShadowMarks;
import 'mastery.dart';
import 'native.dart';
import 'speaking_i18n.dart' show SpeakingCopy;
import 'speech.dart' show spkLevels;
import 'syllabus.dart' show SyllabusEngine;
import 'tone_pairs.dart' show cleanTonePairs, mergeTonePairs, setTonePairs;

export '../data/progress_marks.dart' show syllabusMarkLists;

String _b64(List<int> u) => base64Url.encode(u).replaceAll('=', '');
List<int> _unb64(String t) {
  var s = t;
  while (s.length % 4 != 0) {
    s += '=';
  }
  return base64Url.decode(s);
}

const int _maxDecompressedBytes = 16 * 1024 * 1024; // 16 MB safety cap against zip-bomb payloads
const List<int> _huhuMagic = [0x48, 0x55, 0x48, 0x55, 0x32, 0x0A]; // "HUHU2\n"
final _rawEnc = ZLibCodec(raw: true, level: 6);

/// Inflates a backup, refusing more than [_maxDecompressedBytes]. The bytes are gathered in a [BytesBuilder] (one
/// byte each; a growing `List<int>` took 8 bytes per byte, over 128 MB for a big backup).
Uint8List _decodeBounded(List<int> compressed) {
  final filter = RawZLibFilter.inflateFilter(raw: true);
  final out = BytesBuilder(copy: false);
  filter.process(compressed, 0, compressed.length);
  while (true) {
    final chunk = filter.processed(flush: true);
    if (chunk == null) break;
    out.add(chunk);
    if (out.length > _maxDecompressedBytes) {
      throw const FormatException('Backup payload exceeds size limit');
    }
  }
  return out.takeBytes();
}

/// The JSON inside a backup ([deflated]: raw deflate, else plain UTF-8), read on a background isolate (v2.0.8) so
/// a big backup neither stalls the screen nor holds its decompressed copy on the screen's thread.
Future<Object?> _readJson(List<int> data, {required bool deflated}) async {
  Object? work() => json.decode(utf8.decode(deflated ? _decodeBounded(data) : data));
  try {
    return await Isolate.run(work);
  } on IsolateSpawnException {
    return work(); // no isolate on this host: read it here, as before
  }
}

/// The backup's JSON text. The three big parts (stats, every word's memory, the answer log) are written with the
/// saving helpers of engine/model.dart, which reuse each row's text from the last save, so a sync no longer encodes
/// tens of thousands of rows on the screen's thread (audit a9b0d80, S1). Same content as jsJson(_buildPayload(a)),
/// only the key order differs.
String _payloadJson(App a, {required bool includeLogs}) {
  final lm = a.lm;
  final rest = jsJson(_buildPayload(a, includeLogs: includeLogs, heavy: false));
  final logs = includeLogs ? lm.allLog() : const <LogE>[];
  final b = StringBuffer('{"stats":')
    ..write(encodeNumRows(lm.stats))
    ..write(',"mem":')
    ..write(encodeMem(lm.exportMem()));
  if (logs.isNotEmpty) {
    b
      ..write(',"log":')
      ..write(encodeLog(logs));
  }
  b
    ..write(',')
    ..write(rest.substring(1)); // rest is never empty: it always holds 'app', 'v' and the rest
  return b.toString();
}

/// tests: the backup's JSON as written, and as the plain map would give it
@visibleForTesting
String debugPayloadJson(App a, {bool includeLogs = true}) => _payloadJson(a, includeLogs: includeLogs);
@visibleForTesting
String debugPayloadPlain(App a, {bool includeLogs = true}) => jsJson(_buildPayload(a, includeLogs: includeLogs));

Map<String, Object?> _buildPayload(App a, {required bool includeLogs, bool heavy = true}) {
  final lm = a.lm;
  final mem = heavy ? lm.exportMem() : const <String, Mem>{};
  final days = lm.studyDays().toList()..sort();
  final dn = a.store.get('xc_dn', null);
  final amb = a.store.get('xc_amb', null);
  final game = a.store.get('xc_game', null);
  final logs = includeLogs && heavy ? lm.allLog() : const <LogE>[];
  return {
    'app': 'xueci',
    'v': includeLogs ? 3 : 2,
    'at': a.nowMs(),
    if (heavy) 'stats': lm.stats,
    if (heavy) 'mem': {for (final e in mem.entries) e.key: e.value.toJson()},
    if (includeLogs && logs.isNotEmpty) 'log': [for (final e in logs) e.toJson()],
    'goal': lm.goal,
    'w': lm.params,
    if (lm.wMeta != null) 'wm': lm.wMeta,
    'lvl': lm.lvInfo,
    'rest': lm.rest,
    'tests': lm.tests,
    'mock': lm.mocks,
    if (a.spkLog.j.isNotEmpty) 'spk': a.spkLog.j,
    if (a.gprog.j.isNotEmpty) 'gram': a.gprog.j,
    if (a.bprog.j.isNotEmpty) 'bct': a.bprog.j,
    if (dn is Map && dn.isNotEmpty) 'dn': dn,
    if (amb is List && amb.isNotEmpty) 'amb': amb,
    if (game is Map && game.isNotEmpty) 'game': game,
    'rw': ?a.rw.exportJ(),
    if (a.ear.j.isNotEmpty) 'ear': a.ear.j,
    'wrap': ?a.wraps.exportJ(),
    // the Syllabus Map's marks (app.note['sy']): Stage 0, missions, test-outs, notes opened; always written, even empty,
    // so a full replace (and the undo snapshot) sets them exactly
    'sy': cleanSyllabusMarks(a.note['sy']) ?? <String, dynamic>{},
    // the marks follow the rules of two dialogues per HSK 3–6 chapter (Dec 2026); a backup without it is converted.
    // 3 (v2.1): chapters finished before the patterns had to be used in their dialogues are already in `dn`
    'syv': SyllabusEngine.marksVersion(a),
    // the word rows already follow the HSK 2025 word changes (data/word_moves.dart); a backup without it, from v2.0.7
    // or older (also a Drive copy a phone still on v2.0.7 uploads), is moved and cleared the same way on restore
    'w25': 1,
    // the guided lessons (2.1, app/lesson/marks.dart): steps, scores, seals (`note['sl']`) and the days a chapter's
    // pattern was used right (`note['sp']`); always written like `sy`, so a full replace sets them exactly
    'sl': LessonMarks.clean(a.note['sl']) ?? <String, dynamic>{},
    'sp': LessonMarks.cleanPatterns(a.note['sp']) ?? <String, dynamic>{},
    // the BCT modules' lessons (plan v10, `note['slb']`): their own section, since an older version refuses `sl`
    // with an id that is not an HSK chapter (it ignores a section it does not know)
    'slb': LessonMarks.clean(a.note['slb'], bct: true) ?? <String, dynamic>{},
    // the lesson's review queue (`note['lq']`): its own section too
    'lq': ReviewQueue.clean(a.note['lq']) ?? <String, dynamic>{},
    // Latihan bicara's best averages (plan v10.4, `note['sh']`): its own section, which an older version ignores
    'sh': ShadowMarks.clean(a.note['sh']) ?? <String, dynamic>{},
    // Tone Pairs' tally (app.note['tp']); always written, so a full replace sets it exactly
    'tp': cleanTonePairs(a.note['tp']) ?? <String, dynamic>{},
    // 你's profile (app/me.dart, note['me']); left out until it was made
    if (Me.clean(a.note[Me.key]) != null) 'me': Me.clean(a.note[Me.key]),
    // what was deleted on purpose (app/deletions.dart): its own section, so a sync never brings it back
    if (a.note[Deletions.key] is Map) Deletions.key: a.note[Deletions.key],
    'days': days.length > 730 ? days.sublist(days.length - 730) : days,
    'ui': {
      'level': a.level,
      'unitBy': {for (final e in a.unitBy.entries) '${e.key}': e.value},
      'qt': a.qType,
      if (a.mockShort) 'mks': 1,
      if (a.spk != 'n') 'spk': a.spk,
      if (a.hkLv != 1) 'hk': a.hkLv,
      if (a.study != 'hsk') 'sm': a.study,
      if (a.ttsRate != 0.9) 'tr': a.ttsRate,
      'bx': ?a.bctExam,
    },
    'lang': a.langPref,
    'theme': a.theme,
  };
}

/// Legacy single-line text code (kept for backward compatibility & tests).
String makeCode(App a) {
  if (!a.canBackUpProgress()) return '';
  final compressed = _compress(_payloadJson(a, includeLogs: false));
  if (compressed.isEmpty) return '';
  final code = 'XUECI1:${_b64(compressed)}';
  return code.length <= _maxDecompressedBytes ? code : '';
}

/// Compact binary payload. An empty result must never replace a good snapshot.
Uint8List makeBackupBytes(App a, {bool includeLogs = true}) =>
    a.canBackUpProgress() ? _bytesOf(_payloadJson(a, includeLogs: includeLogs)) : Uint8List(0);

/// Only the immutable snapshot crosses the isolate boundary. Keep the app
/// and the active Drive session on the main isolate.
Future<Uint8List> prepareBackupBytes(App a) {
  if (!a.canBackUpProgress()) return Future.value(Uint8List(0));
  final snapshot = _payloadJson(a, includeLogs: true);
  const workerThreshold = 64 * 1024;
  if (snapshot.length < workerThreshold) return Future.value(_bytesOf(snapshot));
  return _encodeLargeBackup(snapshot);
}

Future<Uint8List> _encodeLargeBackup(String snapshot) async {
  Uint8List work() => _bytesOf(snapshot);
  try {
    return await Isolate.run(work);
  } on IsolateSpawnException {
    return work();
  }
}

// A small deflated payload can still exceed the reader's inflated limit.
List<int> _compress(String payloadJson) {
  if (payloadJson.length > _maxDecompressedBytes) return const [];
  final raw = utf8.encode(payloadJson);
  if (raw.length > _maxDecompressedBytes) return const [];
  return _rawEnc.encode(raw);
}

Uint8List _bytesOf(String payloadJson) {
  final compressed = _compress(payloadJson);
  if (compressed.isEmpty || compressed.length + _huhuMagic.length > _maxDecompressedBytes) return Uint8List(0);
  final out = Uint8List(_huhuMagic.length + compressed.length);
  out.setRange(0, _huhuMagic.length, _huhuMagic);
  out.setRange(_huhuMagic.length, out.length, compressed);
  return out;
}

/// Suggested default filename for a `.huhulingo` backup file.
String backupFilename(int ms) {
  final d = DateTime.fromMillisecondsSinceEpoch(ms);
  final y = d.year.toString().padLeft(4, '0');
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return 'Huhu-Chinese-$y-$m-$day.huhulingo';
}

enum RestoreMode { merge, replace }

/// A checked backup snapshot, ready to apply via [RestoreMode.merge] or [RestoreMode.replace].
class Restore {
  final Map<String, List<num>> stats;
  final int at;
  final Object? ui, lang, theme, w, wm, lvl, rest, tests, mock, days, spk, gram, bct, dn, amb, game, rw, ear, wrap;

  /// the Syllabus Map's marks, checked; null = the backup was made before they were backed up (keep this phone's)
  final Map<String, dynamic>? sy;

  /// [sy] already follows the two-dialogue rules (`syv` 2); false = made before them, converted when applied
  final bool syNew;

  /// [sy] already keeps the chapters finished before v2.1 (`syv` 3); false = they are found when applied
  final bool syDone;

  /// [sy] already keeps what was finished before the HSK 2025 content patches (`syv` 4); false = found when applied
  final bool syV3;

  /// [sy] already keeps what was finished before the Content 3.0 package (`syv` 5); false = found when applied
  final bool syV4;

  /// [sy] already keeps what was finished before the content audit of 29 Dec 2026 (`syv` 6); false = found when applied
  final bool syV5;

  /// the guided lessons' marks and pattern days; null = the backup was made before 2.1 (keep this phone's)
  final Object? sl, sp;

  /// the BCT modules' lesson marks (plan v10); null = the backup has none (an older version)
  final Object? slb;

  /// the lesson's review queue; null = the backup has none (an older version)
  final Object? lq;

  /// Latihan bicara's best averages (`note['sh']`), null when the backup has none
  final Object? sh;

  /// Tone Pairs' tally (`note['tp']`); null = the backup was made before it was backed up (keep this phone's)
  final Object? tp;

  /// 你's profile (`note['me']`); null = none in the backup (keep this phone's)
  final Object? me;

  /// what was deleted on purpose (app/deletions.dart); null = nothing, or an older version
  final Object? del;
  final Map<String, Mem>? mem;
  final List<LogE>? logs;
  final bool hasGoal;
  final bool hasLvl;
  final int v;
  final Object? goal;
  Restore({
    required this.stats,
    required this.at,
    this.ui,
    this.lang,
    this.theme,
    this.mem,
    this.logs,
    required this.hasGoal,
    this.hasLvl = false,
    this.v = 1,
    this.goal,
    this.w,
    this.wm,
    this.lvl,
    this.rest,
    this.tests,
    this.mock,
    this.days,
    this.spk,
    this.gram,
    this.bct,
    this.dn,
    this.amb,
    this.game,
    this.rw,
    this.ear,
    this.wrap,
    this.sy,
    this.syNew = false,
    this.syDone = false,
    this.syV3 = false,
    this.syV4 = false,
    this.syV5 = false,
    this.sl,
    this.slb,
    this.lq,
    this.sh,
    this.sp,
    this.tp,
    this.me,
    this.del,
  });
  bool get gate => lvl is Map && jsTruthy((lvl as Map)['gate']);
  int get logCount => logs?.length ?? 0;
  int get realm => (lvl is Map && (lvl as Map)['r'] is num) ? ((lvl as Map)['r'] as num).toInt() : 0;
}

bool _hasMagic(Uint8List b) {
  if (b.length <= _huhuMagic.length) return false;
  for (var i = 0; i < _huhuMagic.length; i++) {
    if (b[i] != _huhuMagic[i]) return false;
  }
  return true;
}

Future<Restore?> _parsePayloadMap(App a, Object? o) async {
  if (o is! Map || o['app'] != 'xueci' || o['stats'] is! Map) return null;
  if (o.containsKey('v') && !const {1, 2, 3}.contains(o['v'])) return null;
  if (o['w25'] != 1) remapBackupPayload(o);
  for (final key in progressSections) {
    if (o.containsKey(key) && !validMarks(key, o[key])) return null;
  }
  if (o.containsKey('spk') && !validSpeaking(o['spk'])) return null;
  var lvl = o['lvl'];
  if (lvl is Map && jsTruthy(lvl['gate'])) {
    final h = lvl['hist'] is List ? lvl['hist'] as List : const [];
    final bt = h.any((e) => e is List && e.length > 2 && e[0] is num && (e[0] as num) >= 7 && e[2] == 'bt');
    final mm = o['mem'] is Map ? o['mem'] as Map : const {};
    final six = a.by(6);
    final solid6 = six.where((d) {
      final e = mm[d.id];
      return e is Map && e['w'] is List && (e['w'] as List).length > 1 && e['w'][1] is num && (e['w'][1] as num) >= 10;
    }).length;
    if (!bt || solid6 < six.length * .5) {
      final clean = Map<String, dynamic>.from(lvl)
        ..remove('gate')
        ..remove('gs');
      if (clean['r'] is num && (clean['r'] as num) > 7) clean['r'] = 7;
      if (clean['lv'] is num && (clean['lv'] as num) > 6) clean['lv'] = 6;
      if (clean['m'] is num && (clean['m'] as num) > 6) clean['m'] = 6;
      lvl = clean;
    }
  }
  final extra = lvl is Map && jsTruthy(lvl['gate']) && !a.band ? await a.bandIds() : null;
  bool known(String k) => a.vocab.idx.containsKey(k) || (extra != null && extra.contains(k));
  // Refuse partial backup data before it can replace a healthy category.
  // Unknown IDs from other syllabuses remain backward compatible.
  for (final key in ['bct', 'gram']) {
    if (o.containsKey(key) && !validProgressRows('xc_$key', o[key])) return null;
  }
  final rawMem = o['mem'];
  if (rawMem != null && (rawMem is! Map || rawMem.entries.any((e) =>
      known(e.key.toString()) && !validMemoryRow(e.value)))) {
    return null;
  }
  if (o['log'] is List) o['log'] = repairLogRows(o['log'] as List);
  if (o['log'] != null && !validProgressRows('xc_log', o['log'])) return null;
  final st = <String, List<num>>{};
  (o['stats'] as Map).forEach((k, e) {
    if (!known('$k')) return;
    if (!validStatsRow(e)) throw const FormatException('Invalid word statistics');
    final r = (e[0] as num).floor(), w = (e[1] as num).floor();
    st['$k'] = [r, w, ((e.length > 2 ? e[2] as num : r - w).floor()).clamp(0, maxL)];
  });

  List<LogE>? logs;
  if (o['log'] is List) {
    final rawLogs = o['log'] as List;
    final parsed = <LogE>[];
    for (final item in rawLogs) {
      final e = LogE.fromJson(item);
      if (e == null) return null;
      // a cleared word's rows (data/word_moves.dart) keep their place under its retired id, for the practice days
      if (known(e.id) || (e.id.endsWith('~') && known(e.id.substring(0, e.id.length - 1)))) parsed.add(e);
    }
    logs = parsed.length > 30000 ? parsed.sublist(parsed.length - 30000) : parsed;
  }

  return Restore(
    stats: st,
    at: o['at'] is num && (o['at'] as num) > 0 ? (o['at'] as num).toInt() : a.nowMs(),
    ui: o['ui'],
    lang: o['lang'],
    theme: o['theme'],
    mem: o['mem'] != null ? a.lm.importMem(o['mem'], extra) : null,
    logs: logs,
    hasGoal: o.containsKey('goal'),
    hasLvl: o.containsKey('lvl'),
    v: o['v'] is num ? (o['v'] as num).toInt() : 1,
    goal: o['goal'],
    w: o['w'],
    wm: o['wm'],
    lvl: lvl,
    rest: o['rest'],
    tests: o['tests'],
    mock: o['mock'],
    days: o['days'],
    spk: o['spk'],
    gram: o['gram'],
    bct: o['bct'],
    dn: o['dn'],
    amb: o['amb'],
    game: o['game'],
    rw: o['rw'],
    ear: o['ear'],
    wrap: o['wrap'],
    sy: o.containsKey('sy') ? (cleanSyllabusMarks(o['sy']) ?? <String, dynamic>{}) : null,
    syNew: o['syv'] is num && (o['syv'] as num) >= 2,
    syDone: o['syv'] is num && (o['syv'] as num) >= 3,
    syV3: o['syv'] is num && (o['syv'] as num) >= 4,
    syV4: o['syv'] is num && (o['syv'] as num) >= 5,
    syV5: o['syv'] is num && (o['syv'] as num) >= 6,
    sl: o.containsKey('sl') ? (o['sl'] ?? const <String, dynamic>{}) : null,
    slb: o.containsKey('slb') ? (o['slb'] ?? const <String, dynamic>{}) : null,
    lq: o.containsKey('lq') ? (o['lq'] ?? const <String, dynamic>{}) : null,
    sh: o.containsKey('sh') ? (o['sh'] ?? const <String, dynamic>{}) : null,
    sp: o.containsKey('sp') ? (o['sp'] ?? const <String, dynamic>{}) : null,
    tp: o.containsKey('tp') ? (o['tp'] ?? const <String, dynamic>{}) : null,
    me: Me.clean(o['me']),
    del: o[Deletions.key],
  );
}

// ---------------------------------------------------------------- Syllabus marks (app.note['sy'])

/// Only the known marks, each list of short ids, sorted and without repeats; `s0s` (Stage 0 skipped) and `rj` (last
/// realm jump, minutes) as they are. Null when there is nothing to keep or [raw] is not a map.
Map<String, dynamic>? cleanSyllabusMarks(Object? raw) {
  if (raw is! Map) return null;
  final out = <String, dynamic>{};
  for (final k in syllabusMarkLists) {
    final v = raw[k];
    if (v is! List) continue;
    final ids = <String>{
      for (final x in v)
        if ((x is String || x is int) && syllabusId.hasMatch('$x')) '$x',
    }.toList()
      ..sort();
    if (ids.isNotEmpty) out[k] = ids.length > 600 ? ids.sublist(0, 600) : ids;
  }
  if (raw['s0s'] == true) out['s0s'] = true;
  final rj = raw['rj'];
  if (rj is num && rj.isFinite && rj > 0) out['rj'] = rj;
  return out.isEmpty ? null : out;
}

/// Two phones' marks together: every list joined, Stage 0 skipped on either, the later realm jump.
Map<String, dynamic>? mergeSyllabusMarks(Object? cur, Object? inc) {
  final a = cleanSyllabusMarks(cur), b = cleanSyllabusMarks(inc);
  if (a == null) return b;
  if (b == null) return a;
  final out = <String, dynamic>{};
  for (final k in syllabusMarkLists) {
    final ids = <String>{...?(a[k] as List?)?.cast<String>(), ...?(b[k] as List?)?.cast<String>()}.toList()..sort();
    if (ids.isNotEmpty) out[k] = ids;
  }
  if (a['s0s'] == true || b['s0s'] == true) out['s0s'] = true;
  final rj = math.max((a['rj'] as num?) ?? 0, (b['rj'] as num?) ?? 0);
  if (rj > 0) out['rj'] = rj;
  return cleanSyllabusMarks(out);
}

/// Sets the marks a restore brings ([sy]: the backup's, or both phones' joined; this phone's own were turned to the
/// two-dialogue rules in [applyRestore]). A backup made before those rules has its missions and old seals converted.
void _applySyllabusMarks(App a, Restore b, Map<String, dynamic>? sy) {
  _setSyllabusMarks(a, sy);
  if (!b.syNew && b.sy != null) SyllabusEngine.adoptOldMarks(a, b.sy!);
  if (!b.syDone && b.sy != null) SyllabusEngine.adoptOldDone(a);
  if (!b.syV3 && b.sy != null) SyllabusEngine.adoptV3(a);
  if (!b.syV4 && b.sy != null) SyllabusEngine.adoptV4(a);
  if (!b.syV5 && b.sy != null) SyllabusEngine.adoptV5(a);
}

void _setSyllabusMarks(App a, Map<String, dynamic>? sy) {
  if (sy == null || sy.isEmpty) {
    if (!a.note.containsKey('sy')) return;
    a.note.remove('sy');
  } else {
    a.note['sy'] = sy;
  }
  a.saveNote();
}

/// Why a backup could not be read (audit a9b0d80, S2). [BackupFault.damaged] only when the bytes plainly are not a
/// backup any version wrote: a `HUHU2` file whose deflate or JSON is broken, or bytes with neither a `HUHU` start nor a
/// legacy code. Anything else (a newer format, a payload too big for this version, JSON this version does not accept)
/// is [BackupFault.newer], and a copy that may be a newer app's is never written over.
enum BackupFault { newer, damaged }

Future<BackupFault> backupFault(Uint8List bytes) async {
  if (bytes.isEmpty) return BackupFault.damaged;
  if (_hasMagic(bytes)) {
    try {
      final o = await _readJson(Uint8List.sublistView(bytes, _huhuMagic.length), deflated: true);
      return o is Map && o['app'] == 'xueci' ? BackupFault.newer : BackupFault.damaged;
    } on FormatException catch (e) {
      // the size cap is not damage: a bigger backup than this version takes
      return e.message.contains('size limit') ? BackupFault.newer : BackupFault.damaged;
    } catch (_) {
      return BackupFault.damaged;
    }
  }
  final head = bytes.length >= 4 ? latin1.decode(bytes.sublist(0, 4)) : '';
  if (head == 'HUHU') return BackupFault.newer;
  final txt = utf8.decode(bytes, allowMalformed: true);
  return txt.contains('XUECI') ? BackupFault.newer : BackupFault.damaged;
}

/// Reads either a binary `.huhulingo` (`HUHU2\n`) file or a text file containing a legacy `XUECI1:`/`XUECI0:` code.
Future<Restore?> readBackupBytes(App a, Uint8List bytes) async {
  if (bytes.isEmpty || bytes.length > _maxDecompressedBytes) return null;
  if (_hasMagic(bytes)) {
    try {
      final o = await _readJson(Uint8List.sublistView(bytes, _huhuMagic.length), deflated: true);
      return await _parsePayloadMap(a, o);
    } catch (_) {
      return null;
    }
  }
  try {
    final txt = utf8.decode(bytes, allowMalformed: true);
    return await readCode(a, txt);
  } catch (_) {
    return null;
  }
}

/// Finds a legacy code inside any text and checks every entry; null when there is none or it is broken.
Future<Restore?> readCode(App a, String text) async {
  final m = RegExp(r'XUECI([01]):([A-Za-z0-9_-]+)').firstMatch(text.replaceAll(RegExp(r'\s+'), ''));
  if (m == null) return null;
  try {
    final u = _unb64(m.group(2)!);
    final deflated = m.group(1) == '1';
    if (!deflated && u.length > _maxDecompressedBytes) return null;
    final o = await _readJson(u, deflated: deflated);
    return await _parsePayloadMap(a, o);
  } catch (_) {
    return null;
  }
}

// ---------------------------------------------------------------- Pre-Restore Undo Snapshot
Uint8List? _memUndoBytes;
int? _memUndoAt;
const _undoFileName = 'pre-restore.huhulingo';

Future<File?> _undoFile() async {
  final dir = await Native.I.filesDir();
  if (dir == null || dir.isEmpty) return null;
  return File('$dir/$_undoFileName');
}

/// Captures a local safety snapshot before applying any restore so the user can revert with one tap. False when it
/// could not be saved to the phone (it is still kept in memory, so Undo works until the app is closed).
Future<bool> saveUndoSnapshot(App a, {Uint8List? bytes}) async {
  final snap = bytes ?? makeBackupBytes(a, includeLogs: true);
  if (snap.isEmpty) return false;
  final at = a.nowMs();
  _memUndoBytes = snap;
  _memUndoAt = at;
  try {
    final f = await _undoFile();
    if (f == null) return false;
    final temp = File('${f.path}.tmp');
    await temp.writeAsBytes(snap, flush: true);
    await temp.rename(f.path);
    return true;
  } catch (_) {
    return false;
  }
}

/// v2.0.8: whether the last [applyRestore] could not save its Undo copy to the phone (the backup sheet says so)
bool undoNotSaved = false;

/// Returns the timestamp (ms) of the available pre-restore undo snapshot, or null if none exists.
Future<int?> undoSnapshotAt() async {
  if (_memUndoBytes != null && _memUndoAt != null) return _memUndoAt;
  try {
    final f = await _undoFile();
    if (f != null && await f.exists()) {
      final stat = await f.stat();
      return stat.modified.millisecondsSinceEpoch;
    }
  } catch (_) {}
  return null;
}

Future<bool> hasUndoSnapshot() async => (await undoSnapshotAt()) != null;

Future<void> clearUndoSnapshot() async {
  _memUndoBytes = null;
  _memUndoAt = null;
  try {
    final f = await _undoFile();
    if (f != null && await f.exists()) await f.delete();
  } catch (_) {}
}

/// Reverts the last restore using the saved pre-restore snapshot and clears it.
/// `note` key: when an Undo put progress back (ms). Not in backups (only listed note sections are).
const undoneKey = 'udo';

Future<bool> restoreUndoSnapshot(App a) async {
  if (a.restoring || a.driveSync.busy) return false;
  a.restoring = true;
  var ok = false;
  try {
    ok = await _undoLocked(a);
  } finally {
    a.restoring = false;
  }
  if (ok) {
    // QA audit 14 Dec: the Drive copy still holds what was just undone, and the next sync's merge used to bring it
    // back. Until this phone has uploaded once, a Drive copy made before now is not merged (DriveSyncController).
    // Mark dirty AFTER restoring = false so note['drivePending'] persists to disk immediately.
    a.note[undoneKey] = a.nowMs();
    a.saveNote();
    a.driveSync.markDirty(a);
    await a.store.persist();
  }
  return ok;
}

Future<bool> _undoLocked(App a) async {
  Uint8List? bytes = _memUndoBytes;
  if (bytes == null) {
    try {
      final f = await _undoFile();
      if (f != null && await f.exists()) bytes = await f.readAsBytes();
    } catch (_) {}
  }
  if (bytes == null || bytes.isEmpty) return false;
  final snap = await readBackupBytes(a, bytes);
  if (snap == null) return false;
  final ok = await _restoreOnce(a, snap, RestoreMode.replace, false, false, true, false);
  if (ok) {
    await clearUndoSnapshot();
  }
  return ok;
}

// ---------------------------------------------------------------- Apply (Replace & Smart Merge)

/// Applies a checked backup in place (full replace — preserves legacy `applyCode` contract).
Future<bool> applyCode(App a, Restore b) => applyRestore(a, b, mode: RestoreMode.replace, saveUndo: false);

/// Applies a checked backup using [mode] (`merge` or `replace`), optionally saving an Undo snapshot first.
Future<bool> applyRestore(
  App a,
  Restore b, {
  RestoreMode mode = RestoreMode.replace,
  bool saveUndo = true,
  bool confirmedFileImport = false,
  bool fromDrive = false,
}) async {
  if (a.restoring || (!fromDrive && a.driveSync.busy)) return false;
  a.restoring = true;
  try {
    // QA R-M2: the marks are turned and adopted with the grammar book and the BCT bank, which a cold start (and a
    // Drive sync right after it) may not have loaded yet
    if (b.sy != null) await SyllabusEngine.loadExtras(a);
    return await _restoreOnce(a, b, mode, saveUndo, confirmedFileImport, false, fromDrive);
  } finally {
    a.restoring = false;
  }
}

Future<bool> _restoreOnce(App a, Restore b, RestoreMode mode, bool saveUndo, bool confirmedFileImport, bool undo, bool fromDrive) async {
  if ((b.spk != null && !validSpeaking(b.spk)) ||
      {'sy': b.sy, 'sl': b.sl, 'sp': b.sp, 'tp': b.tp, 'slb': b.slb, 'lq': b.lq, 'sh': b.sh, 'del': b.del}.entries.any((e) => e.value != null && !validMarks(e.key, e.value)) ||
      (b.bct != null && !validProgressRows('xc_bct',b.bct)) ||
      (b.gram != null && !validProgressRows('xc_gram',b.gram)) ||
      !b.stats.values.every(validStatsRow)) {
    a.toast(SpeakingCopy(a.lang).bkBadFile);
    return false;
  }
  a.store.checkForBackup();
  if (!validNoteProgress(a.note) && !a.store.protectedKeys.contains('xc_note')) {
    a.warnStorage();
    return false;
  }
  final recovery = <String>{};
  if (confirmedFileImport && a.store.hasProtectedFiles) {
    // Older backups without a record of the note cannot repair that file.
    if (b.sy != null && b.sl is Map && b.sp is Map && b.tp is Map) recovery.add('xc_note');
    if (b.spk is Map && (b.spk as Map).values.any((v) => v is Map && v.isNotEmpty || v is List && v.isNotEmpty)) {
      recovery.add('xc_spk');
    }
    if (b.stats.isNotEmpty) recovery.add('mm_stats');
    if (b.mem?.isNotEmpty == true) recovery.add('xc_mem');
    if (b.logs?.isNotEmpty == true) recovery.addAll(['xc_log','xc_logA']);
    for (final entry in {'xc_bct': b.bct, 'xc_gram': b.gram}.entries) {
      final rows = entry.value;
      if (rows is Map && rows.isNotEmpty && _mergeFiveTupleMap({}, rows).length == rows.length) {
        recovery.add(entry.key);
      }
    }
  }
  final repair = a.store.canRecover(recovery);
  if (!a.store.canPersist && !repair) {
    a.warnStorage();
    return false;
  }
  if (b.gate && !a.band) {
    try {
      await a.openBand();
    } catch (_) {
      a.toast(a.t.dataFail);
      return false;
    }
  }
  // Retire the previous on-disk Undo before changes. If the app closes
  // before saving the new one, the old Undo cannot appear as the latest.
  File? retired;
  File? original;
  if (repair || saveUndo || undo) {
    try {
      original = await _undoFile();
      if (original != null && await original.exists()) {
        retired = await original.rename('${original.path}.retired');
      }
    } catch (_) {
      a.warnStorage();
      return false;
    }
  }
  var committed = false;
  try {
    committed = await _commitRestore(a, b, mode, saveUndo, undo, repair, recovery, fromDrive);
    return committed;
  } finally {
    if (retired != null && original != null) {
      try {
        if (committed) {
          await retired.delete();
        } else {
          await retired.rename(original.path);
        }
      } catch (_) {
        a.warnStorage();
      }
    }
  }
}

Future<bool> _commitRestore(App a, Restore b, RestoreMode mode, bool saveUndo, bool undo, bool repair, Set<String> recovery, bool fromDrive) async {
  // this phone's own Syllabus marks follow the two-dialogue rules before anything of the backup arrives
  if (b.sy != null) SyllabusEngine.beforeRestore(a);
  // v2.0.8: the restore writes part after part. When one part fails on odd data, everything goes back to this
  // copy of the progress from just before, so the phone never keeps half old, half new progress.
  final before = _payloadJson(a, includeLogs: true);
  // Validate Undo before any destructive writes. Keep the previous snapshot
  // if the current data would exceed the reader's limit.
  final undoBytes = saveUndo && !repair ? _bytesOf(before) : null;
  if (undoBytes != null && undoBytes.isEmpty) {
    a.toast(SpeakingCopy(a.lang).bkTooLarge, 5000);
    return false;
  }
  undoNotSaved = false;
  // Retain the previous Undo until the new change has persisted.
  final answers = <void Function()>[];
  a.store.pendingAnswers = answers;
  var writeFailed = false;
  try {
    final applied = mode == RestoreMode.merge ? await _applyMerge(a, b, fromDrive: fromDrive) : await _applyReplace(a, b, rollback: undo);
    if (recovery.contains('xc_note')) a.saveNote();
    if (recovery.contains('xc_log') || recovery.contains('xc_logA')) a.lm.restoreLogs(a.lm.allLog());
    if (applied) mendClock(a);
    writeFailed = true;
    if (applied && (repair ? await a.store.persistRecovery(recovery) : await a.store.persist())) {
      a.store.pendingAnswers = null;
      if (repair) {
        // Never publish an incomplete starting state as a healthy Undo target.
        await clearUndoSnapshot();
      } else if (undoBytes != null) {
        undoNotSaved = !await saveUndoSnapshot(a, bytes: undoBytes);
      }
      return true;
    }
    throw StateError('Restore was not persisted');
  } catch (_) {
    try {
      final back = await _parsePayloadMap(a, json.decode(before));
      if (back != null) {
        a.store.pendingAnswers = null;
        await _applyReplace(a, back, rollback: true, replay: answers, exact: true);
        if (!await a.store.persist()) writeFailed = true;
        if (answers.isNotEmpty) a.noteDriveDirty();
      }
    } catch (_) {
      writeFailed = true;
    }
    final copy = SpeakingCopy(a.lang);
    a.toast(writeFailed ? copy.restoreWriteFailed : copy.bkRolledBack, 5000);
    return false;
  } finally {
    a.store.pendingAnswers = null;
  }
}

Future<bool> _applyReplace(App a, Restore b, {bool rollback = false, bool exact = false, List<void Function()> replay = const []}) async {
  final del = Deletions.sound(b.del, a.lm.now());
  Deletions.put(a, exact ? del : Deletions.replaced(Deletions.of(a.note[Deletions.key]), del, a.lm.now()));
  final lm = a.lm;
  // Clear prior answer logs, then restore logs if this backup carries them (HUHU2).
  lm.clearLogs();
  if (b.logs != null && b.logs!.isNotEmpty) {
    lm.restoreLogs(b.logs!);
  }
  lm.stats = b.stats;
  lm.saveStats();
  if (b.hasGoal) {
    lm.replace(b.mem ?? {}, goal_: b.goal, w: b.w, wm: b.wm);
  } else {
    lm.replace(b.mem ?? {}, w: b.w, wm: b.wm);
  }
  lm.restoreLevel(b.lvl, clear: rollback || b.hasLvl);
  lm.restoreExtra({
    'tests': b.tests,
    'rest': b.rest,
    'days': b.days,
    'mock': b.mock,
    'amb': b.amb,
    'game': b.game,
  });
  final spk = SpkLog.clean(b.spk);
  a.setSpkLog(spk ?? <String, dynamic>{});
  a.gprog.restore(b.gram);
  a.bprog.restore(b.bct);
  // A pre-import snapshot without donations must undo an imported badge.
  // Preserve the legacy behavior for ordinary files missing this field.
  if (rollback) a.store.remove('xc_dn');
  if (b.dn is Map) {
    final dn = b.dn as Map;
    final n = dn['n'] is num && (dn['n'] as num) >= 0 ? (dn['n'] as num).toInt() : 0;
    final r = dn['r'] is List ? [for (final x in dn['r'] as List) if (x is num) x.toInt()] : <int>[];
    if (n > 0 || r.isNotEmpty) {
      a.store.set('xc_dn', {'n': n, 'r': r});
    }
  }
  a.rw.restore(b.rw, clear: rollback || b.v >= 3);
  a.ear.restore(b.ear, clear: rollback || b.v >= 3);
  a.wraps.restore(b.wrap, clear: rollback || b.v >= 3);
  // a backup from before the syllabus marks were backed up says nothing about them: this phone's stay
  if (b.sy != null) _applySyllabusMarks(a, b, b.sy);
  LessonMarks.restore(a, b.sl, b.sp, slb: b.slb);
  ReviewQueue.restore(a, b.lq);
  ShadowMarks.restore(a, b.sh);
  if (b.tp != null) setTonePairs(a, cleanTonePairs(b.tp));
  if (Me.fromJson(b.me) case final profile?) {
    Me.save(a, profile, fromRestore: true);
  } else if ((rollback || b.v >= 3) && a.note.remove(Me.key) != null) {
    a.saveNote();
    a.refillMe();
  }
  // Reapply only learner actions to the original histories, before yielding.
  for (final action in replay) {
    action();
  }
  if (replay.isNotEmpty) lm.flush();
  a.syncRest();
  await _applyUiPrefs(a, b);
  a.setLevel(a.level);
  return true;
}

double _memLastT(Mem m) => m.w.length >= 3 ? m.w[2] : -1;

Mem _mergeMem(Mem a, Mem b) {
  final aNewer = _memLastT(a) >= _memLastT(b);
  final primary = aNewer ? a : b;
  final other = aNewer ? b : a;
  List<double>? pickSk(List<double>? sa, List<double>? sb) {
    if (sa == null) return sb == null ? null : List.of(sb);
    if (sb == null) return List.of(sa);
    final ta = sa.length >= 3 ? sa[2] : -1;
    final tb = sb.length >= 3 ? sb[2] : -1;
    return List.of(ta >= tb ? sa : sb);
  }

  final firstSeen = (a.i > 0 && b.i > 0) ? math.min(a.i, b.i) : math.max(a.i, b.i);
  final firstSolid = (a.k != null && b.k != null) ? math.min(a.k!, b.k!) : (a.k ?? b.k);
  final legacyL = (a.L != null && b.L != null) ? math.max(a.L!, b.L!) : (a.L ?? b.L);
  return Mem(
    w: List.of(primary.w.isNotEmpty ? primary.w : other.w),
    i: firstSeen,
    L: legacyL,
    p: primary.p ?? other.p,
    k: firstSolid,
    m: pickSk(a.m, b.m),
    f: pickSk(a.f, b.f),
    s: pickSk(a.s, b.s),
  );
}

Map<String, List<num>> _mergeFiveTupleMap(Map<String, List<num>> cur, Object? raw) {
  final out = <String, List<num>>{
    for (final e in cur.entries) e.key: List<num>.of(e.value),
  };
  if (raw is! Map) return out;
  raw.forEach((k, v) {
    if (k is! String || v is! List || v.length != 5 || !v.every((x) => x is num && x.isFinite)) return;
    final d = (v[0] as num).toDouble();
    final s = (v[1] as num).toDouble();
    final t = jsRound(v[2] as num);
    final n = (v[3] as num).toInt();
    final r = (v[4] as num).toInt();
    if (d < 1 || d > 10 || s <= 0 || n < 0 || r < 0 || r > n) return;
    final prev = out[k];
    // Use the latest FSRS state and the longest observed history.
    // Adding histories could count shared reviews twice.
    if (prev == null) {
      out[k] = [d, s, t, n, r];
    } else {
      // For exact minute/count ties choose a complete, conservative row.
      final tie = t == prev[2] && n == prev[3];
      final conservative = s < prev[1] || (s == prev[1] && (d > prev[0] || (d == prev[0] && r < prev[4])));
      final newer = t > prev[2] || (t == prev[2] && n > prev[3]) || (tie && conservative);
      final longer = n > prev[3] || (n == prev[3] && newer);
      out[k] = [...(newer ? [d,s,t] : prev.take(3)), ...(longer ? [n,r] : prev.skip(3))];
    }
  });
  return out;
}

Map<String, dynamic> _mergeSpk(Map<String, dynamic> cur, Object? raw) {
  final inc = SpkLog.clean(raw);
  if (inc == null) return Map<String, dynamic>.from(cur);
  final out = Map<String, dynamic>.from(cur);

  // Merge mock exams deduplicated by (timestamp, level)
  final mockMap = <String, List>{};
  for (final src in [cur['m'], inc['m']]) {
    if (src is List) {
      for (final x in src) {
        if (x is List && x.length >= 4) mockMap['${x[0]}:${x[1]}'] = x;
      }
    }
  }
  if (mockMap.isNotEmpty) {
    final list = mockMap.values.toList()..sort((a, b) => (a[0] as num).compareTo(b[0] as num));
    out['m'] = list.length > 50 ? list.sublist(list.length - 50) : list;
  }

  // Merge counters (take max per key)
  for (final key in const ['n', 'c']) {
    final m = <String, int>{};
    for (final src in [cur[key], inc[key]]) {
      if (src is Map) {
        src.forEach((k, v) {
          if (v is num) {
            final iv = v.toInt();
            m['$k'] = math.max(m['$k'] ?? 0, iv);
          }
        });
      }
    }
    if (m.isNotEmpty) out[key] = m;
  }

  // Merge daily speaking stats (keep higher count for same day)
  final days = <String, List<int>>{};
  for (final src in [cur['d'], inc['d']]) {
    if (src is Map) {
      src.forEach((k, v) {
        if (v is List && v.length == 2 && v.every((x) => x is num)) {
          final c = (v[0] as num).toInt(), sum = (v[1] as num).toInt();
          final prev = days['$k'];
          // Aggregate counts cannot identify individual answers. Keep one
          // complete row, preferring the higher total when counts tie.
          if (prev == null || c > prev[0] || (c == prev[0] && sum > prev[1])) {
            days['$k'] = [c, sum];
          }
        }
      });
    }
  }
  if (days.isNotEmpty) {
    final keep = days.keys.map(int.tryParse).whereType<int>().toList()..sort();
    for (final k in keep.take(math.max(0, keep.length - 30))) {
      days.remove('$k');
    }
    out['d'] = days;
  }
  return out;
}

int _effectiveRealm(Map m) {
  final r = m['r'];
  if (r is num && r.isFinite && r == r.toInt()) return r.toInt();
  if (m['src'] == 'manual') return 0;
  if (m['m'] == 6) return 7;
  return m['lv'] is num ? (m['lv'] as num).toInt() : 0;
}

Map<String, dynamic>? _mergeLvl(Map<String, dynamic>? cur, Object? raw) {
  if (raw is! Map) return cur;
  if (cur == null) return Map<String, dynamic>.from(raw);
  final out = Map<String, dynamic>.from(cur);
  final curR = _effectiveRealm(cur);
  final incR = _effectiveRealm(raw);
  final curAt = cur['at'] is num && (cur['at'] as num).isFinite ? (cur['at'] as num) : 0;
  final incAt = raw['at'] is num && (raw['at'] as num).isFinite ? (raw['at'] as num) : 0;
  if (incR > curR) {
    out['r'] = incR;
    if (raw['lv'] is num) out['lv'] = raw['lv'];
    if (raw['m'] is num) out['m'] = raw['m'];
    if (raw['at'] is num) out['at'] = raw['at'];
    if (raw['src'] is String) out['src'] = raw['src'];
    if (raw['th'] != null) out['th'] = raw['th'];
    if (raw['per'] != null) out['per'] = raw['per'];
    if (raw['jp'] != null) {
      out['jp'] = raw['jp'];
    } else {
      out.remove('jp');
    }
  }
  final curStab = cur['stab'] is num && (cur['stab'] as num).isFinite ? (cur['stab'] as num) : null;
  final incStab = raw['stab'] is num && (raw['stab'] as num).isFinite ? (raw['stab'] as num) : null;
  if (incStab != null && (curStab == null || incStab > curStab)) out['stab'] = incStab;
  if (jsTruthy(raw['gate']) && !jsTruthy(out['gate'])) out['gate'] = raw['gate'];
  if (jsTruthy(raw['gs']) && !jsTruthy(out['gs'])) out['gs'] = raw['gs'];
  // Merge placement test timestamps (pt is a List of up to 5 timestamps, not a single num)
  final curPtList = cur['pt'] is List ? [for (final x in cur['pt'] as List) if (x is num && x.isFinite) x] : <num>[];
  final incPtList = raw['pt'] is List ? [for (final x in raw['pt'] as List) if (x is num && x.isFinite) x] : <num>[];
  final ptSet = <num>{...curPtList, ...incPtList};
  if (ptSet.isNotEmpty) {
    final ptSorted = ptSet.toList()..sort();
    out['pt'] = ptSorted.length > 5 ? ptSorted.sublist(ptSorted.length - 5) : ptSorted;
    final curMaxPt = curPtList.isEmpty ? 0 : curPtList.reduce(math.max);
    final incMaxPt = incPtList.isEmpty ? 0 : incPtList.reduce(math.max);
    if (incMaxPt > curMaxPt || (incR == curR && incAt > curAt && incMaxPt >= curMaxPt)) {
      if (raw['th'] != null) out['th'] = raw['th'];
      if (raw['per'] != null) out['per'] = raw['per'];
      if (incMaxPt > curMaxPt && raw['jp'] == null) out.remove('jp');
    }
  }
  // Merge history entries deduplicated by (level, timestamp, source)
  final histMap = <String, List>{};
  for (final src in [cur['hist'], raw['hist']]) {
    if (src is List) {
      for (final e in src) {
        if (e is List && e.length >= 3 && e[1] is num && (e[1] as num).isFinite) {
          histMap['${e[0]}:${e[1]}:${e[2]}'] = e;
        }
      }
    }
  }
  if (histMap.isNotEmpty) {
    final hist = histMap.values.toList()..sort((a, b) => (a[1] as num).compareTo(b[1] as num));
    out['hist'] = hist;
  }
  return out;
}

Map<String, dynamic>? _mergeRewards(Map<String, dynamic>? cur, Object? raw) {
  if (raw is! Map) return cur;
  final out = cur == null ? <String, dynamic>{} : Map<String, dynamic>.from(cur);
  for (final key in const ['g', 'u']) {
    final m = <String, dynamic>{};
    for (final src in [out[key], raw[key]]) {
      if (src is Map) {
        src.forEach((k, v) {
          if (v is num) {
            final prev = m['$k'];
            // Preserve earliest earned timestamp
            m['$k'] = (prev is num && prev < v) ? prev : v;
          }
        });
      }
    }
    if (m.isNotEmpty) out[key] = m;
  }
  if (out['t'] == null && raw['t'] is String) out['t'] = raw['t'];
  // Merge Streak Charms: RewardBook stores {'h': held, 'g': given, 'r': runStart, 'k': keptDays}
  if (raw['c'] is Map || out['c'] is Map) {
    final curC = out['c'] is Map ? Map<String, dynamic>.from(out['c'] as Map) : <String, dynamic>{};
    final incC = raw['c'] is Map ? raw['c'] as Map : const {};
    final kept = <int>{};
    for (final src in [curC['k'], incC['k']]) {
      if (src is List) {
        for (final x in src) {
          if (x is num && x.isFinite) kept.add(x.toInt());
        }
      }
    }
    final keptSorted = kept.toList()..sort();
    final curR = curC['r'] is num ? (curC['r'] as num).toInt() : -1;
    final incR = incC['r'] is num ? (incC['r'] as num).toInt() : -1;
    final curH = curC['h'] is num ? (curC['h'] as num).toInt().clamp(0, 2) : 0;
    final incH = incC['h'] is num ? (incC['h'] as num).toInt().clamp(0, 2) : 0;
    final curG = curC['g'] is num ? (curC['g'] as num).toInt() : 0;
    final incG = incC['g'] is num ? (incC['g'] as num).toInt() : 0;
    final mergedC = <String, dynamic>{};
    if (incR > curR) {
      mergedC['r'] = incR;
      mergedC['h'] = incH;
      mergedC['g'] = incG;
    } else if (curR > incR) {
      mergedC['r'] = curR;
      mergedC['h'] = curH;
      mergedC['g'] = curG;
    } else if (curR >= 0) {
      mergedC['r'] = curR;
      mergedC['h'] = math.max(curH, incH);
      mergedC['g'] = math.max(curG, incG);
    } else if (math.max(curH, incH) > 0 || math.max(curG, incG) > 0) {
      mergedC['h'] = math.max(curH, incH);
      mergedC['g'] = math.max(curG, incG);
    }
    if (keptSorted.isNotEmpty) {
      mergedC['k'] = keptSorted.length > 60 ? keptSorted.sublist(keptSorted.length - 60) : keptSorted;
    }
    if (mergedC.isNotEmpty) out['c'] = mergedC;
  }
  // Merge failed breakthroughs f: [[realm, minute], ...]
  if (raw['f'] is List || out['f'] is List) {
    final fMap = <String, List<num>>{};
    for (final src in [out['f'], raw['f']]) {
      if (src is List) {
        for (final x in src) {
          if (x is List && x.length >= 2 && x[0] is num && x[1] is num && (x[0] as num).isFinite && (x[1] as num).isFinite) {
            fMap['${x[0]}:${x[1]}'] = [x[0] as num, x[1] as num];
          }
        }
      }
    }
    if (fMap.isNotEmpty) {
      final fList = fMap.values.toList()..sort((a, b) => a[1].compareTo(b[1]));
      out['f'] = fList.length > 30 ? fList.sublist(fList.length - 30) : fList;
    }
  }
  return out.isEmpty ? null : out;
}

Map<String, dynamic> _mergeEar(Map<String, dynamic> cur, Object? raw) {
  if (raw is! Map) return Map<String, dynamic>.from(cur);
  final pOut = <String, List<int>>{};
  for (final src in [cur['p'], raw['p']]) {
    if (src is Map) {
      src.forEach((k, v) {
        if (v is List) {
          final days = <int>{...(pOut['$k'] ?? const [])};
          for (final x in v) {
            if (x is num) days.add(x.toInt());
          }
          final sorted = days.toList()..sort();
          pOut['$k'] = sorted.length > 3 ? sorted.sublist(sorted.length - 3) : sorted;
        }
      });
    }
  }
  final wOut = <String, num>{};
  for (final src in [cur['w'], raw['w']]) {
    if (src is Map) {
      src.forEach((k, v) {
        if (v is num) wOut['$k'] = math.max(wOut['$k'] ?? 0, v);
      });
    }
  }
  return {'p': pOut, 'w': wOut};
}

Map<String, dynamic>? _mergeWraps(Map<String, dynamic>? cur, Object? raw) {
  if (raw is! Map || raw['w'] is! Map) return cur;
  final w = <String, dynamic>{};
  if (cur != null && cur['w'] is Map) {
    (cur['w'] as Map).forEach((k, v) => w['$k'] = v);
  }
  (raw['w'] as Map).forEach((k, v) {
    if (v is! Map) return;
    final prev = w['$k'];
    final incA = v['a'] is num ? v['a'] as num : 0;
    final prevA = prev is Map && prev['a'] is num ? prev['a'] as num : 0;
    if (prev is! Map || incA > prevA) {
      w['$k'] = v;
    }
  });
  return w.isEmpty ? null : {'w': w};
}

Future<bool> _applyMerge(App a, Restore b, {required bool fromDrive}) async {
  final lm = a.lm;
  final wasFresh = !a.hasAnyProgress();

  // 1. Merge FSRS word memory (per word, latest review wins + preserve earliest firstSeen/firstSolid)
  // what was deleted on purpose stays deleted: rows last touched before it are left out on both sides
  final localDel = Deletions.sound(a.note[Deletions.key], lm.now());
  final bDel = fromDrive ? Deletions.sound(b.del, lm.now()) : const <String, List<int>>{};
  var del = Map<String, List<int>>.from(localDel);
  if (fromDrive) {
    del = Deletions.join(del, bDel);
  } else {
    // a file opened by hand brings back what it holds
    for (final k in del.keys.toList()) {
      final u = Deletions.until(del, k);
      if (u == 0) continue;
      final holds = k == Deletions.log
          ? (b.logs ?? const <LogE>[]).any((e) => e.t <= u)
          : b.stats.keys.any((id) => '${lm.idx[id]?.l}' == k && (() {
              final m = b.mem?[id];
              return m == null || _memLastT(m) <= u;
            })());
      if (holds) del[k] = [math.max(lm.now(), del[k]![0] + 1), 0];
    }
  }
  // Same-minute practice performed right after a deletion on that same side survives merge
  // unless a strictly newer tombstone arrived from the other device.
  bool pastSide(Map<String, List<int>> sideDel, String id, Mem? m) {
    final k = '${lm.idx[id]?.l}';
    final su = Deletions.until(sideDel, k);
    final du = Deletions.until(del, k);
    if (du <= 0) return false;
    if (m == null) return du > su;
    final mt = _memLastT(m);
    return du > su ? mt <= du : mt < su;
  }
  Deletions.put(a, del);
  final localLogUntil = Deletions.until(localDel, Deletions.log);
  final incLogUntil = Deletions.until(bDel, Deletions.log);
  final logUntil = Deletions.until(del, Deletions.log);

  final mergedMem = <String, Mem>{
    for (final e in lm.mem.entries)
      if (!pastSide(localDel, e.key, e.value)) e.key: e.value.clone(),
  };
  if (b.mem != null) {
    b.mem!.forEach((id, inc) {
      if (pastSide(bDel, id, inc)) return;
      final prev = mergedMem[id];
      mergedMem[id] = prev == null ? inc.clone() : _mergeMem(prev, inc);
    });
  }

  // 2. Merge per-word stats (keep higher practice counts and max level)
  final mergedStats = <String, List<num>>{
    for (final e in lm.stats.entries)
      if (!pastSide(localDel, e.key, lm.mem[e.key])) e.key: List<num>.of(e.value),
  };
  b.stats.forEach((id, inc) {
    if (pastSide(bDel, id, b.mem?[id])) return;
    final prev = mergedStats[id];
    if (prev == null) {
      mergedStats[id] = List<num>.of(inc);
    } else {
      final pr = prev[0].toInt(), pw = prev[1].toInt(), pl = prev[2].toInt();
      final ir = inc[0].toInt(), iw = inc[1].toInt(), il = inc[2].toInt();
      mergedStats[id] = [math.max(pr, ir), math.max(pw, iw), math.max(pl, il).clamp(0, maxL)];
    }
  });

  // No event IDs in legacy logs. Preserve the larger multiplicity of each
  // complete event (including chosen distractor and flags) without doubling it.
  final kept = [
    for (final e in lm.allLog())
      if (logUntil == 0 || (logUntil > localLogUntil ? e.t > logUntil : e.t >= localLogUntil)) e,
  ];
  if (kept.length < lm.allLog().length) lm.restoreLogs(kept);
  if (b.logs != null && b.logs!.isNotEmpty) {
    final events = List<LogE>.of(kept);
    final remaining = <(int, String, String, int, int, String?, int), int>{};
    (int, String, String, int, int, String?, int) key(LogE e) => (e.t, e.id, e.q, e.g, e.ms, e.x, e.f);
    for (final e in events) {
      remaining.update(key(e), (n) => n + 1, ifAbsent: () => 1);
    }
    for (final e in b.logs!) {
      if (logUntil > 0 && (logUntil > incLogUntil ? e.t <= logUntil : e.t < incLogUntil)) continue;
      final id = key(e);
      final copies = remaining[id] ?? 0;
      if (copies > 0) {
        remaining[id] = copies - 1;
      } else {
        events.add(e);
      }
    }
    if (events.length > kept.length) lm.restoreLogs(events);
  }

  // 4. Commit merged stats, memory, goal, and FSRS params
  lm.stats = mergedStats;
  lm.saveStats();
  final useGoal = lm.goal ?? (b.hasGoal ? b.goal : null);
  final bwm = b.wm is Map ? b.wm as Map : null;
  final bwmAt = bwm != null && bwm['at'] is num ? (bwm['at'] as num) : 0;
  final bwmN = bwm != null && bwm['n'] is num ? (bwm['n'] as num) : 0;
  final curAt = lm.wMeta != null && lm.wMeta!['at'] is num ? (lm.wMeta!['at'] as num) : 0;
  final curN = lm.wMeta != null && lm.wMeta!['n'] is num ? (lm.wMeta!['n'] as num) : 0;
  final curFitValid = lm.wMeta != null &&
      (logUntil == 0 || (logUntil > localLogUntil ? curAt > logUntil : curAt >= localLogUntil));
  final incFitValid =
      logUntil == 0 || (logUntil > incLogUntil ? bwmAt > logUntil : bwmAt >= incLogUntil);
  final incFitNewer =
      b.w != null &&
      bwm != null &&
      incFitValid &&
      (!curFitValid || bwmAt > curAt || (bwmAt == curAt && bwmN > curN));
  // a fit made from a history that was deleted goes with it
  final incFit = logUntil == 0;
  final Object? useW = incFitNewer ? b.w : (curFitValid ? lm.params : (incFit ? b.w : null));
  final Object? useWm = incFitNewer ? b.wm : (curFitValid ? lm.wMeta : (incFit ? b.wm : null));
  lm.replace(mergedMem, goal_: useGoal, w: useW, wm: useWm);

  // 5. Merge level/realm, study days, mocks, tests, rest, amb, game
  lm.restoreLevel(_mergeLvl(lm.lvInfo, b.lvl));

  final daySet = <int>{...lm.studyDays()};
  if (b.days is List) {
    for (final x in b.days as List) {
      if (x is num) daySet.add(x.toInt());
    }
  }
  if (logUntil > 0) {
    final logDays = {for (final e in lm.allLog()) lm.dayOf(e.t)};
    // the day of the deletion itself stays when it was practised after it: with business words, grammar or speaking it
    // stands in no log, and the phone that deleted emptied its days then (QA B2)
    final last = lm.dayOf(logUntil);
    if (localLogUntil == logUntil && lm.studyDays().contains(last)) logDays.add(last);
    if (incLogUntil == logUntil && b.days is List && (b.days as List).contains(last)) logDays.add(last);
    daySet.removeWhere((d) => d <= last && !logDays.contains(d));
  }
  final mergedDays = daySet.toList()..sort();

  final testSet = <int>{...lm.tests};
  if (b.tests is List) {
    for (final x in b.tests as List) {
      if (x is num) testSet.add(jsRound(x));
    }
  }
  final mergedTests = testSet.toList()..sort();

  final mockMap = <String, List<dynamic>>{};
  for (final x in lm.mocks) {
    if (x.length >= 5 && x[0] is num && (x[0] as num).isFinite) mockMap['${x[0]}:${x[1]}'] = x;
  }
  if (b.mock is List) {
    for (final x in b.mock as List) {
      if (x is List && x.length >= 5 && x[0] is num && (x[0] as num).isFinite) mockMap['${x[0]}:${x[1]}'] = x;
    }
  }
  final mergedMocks = mockMap.values.toList()..sort((x, y) => (x[0] as num).compareTo(y[0] as num));

  final mergedAmb = <String>{...lm.amb};
  if (b.amb is List) mergedAmb.addAll((b.amb as List).whereType<String>());

  final mergedGame = Map<String, dynamic>.from(lm.game);
  if (b.game is Map) {
    final incG = b.game as Map;
    final curChalN = mergedGame['chalN'] is num ? (mergedGame['chalN'] as num).toInt() : 0;
    final incChalN = incG['chalN'] is num ? (incG['chalN'] as num).toInt() : 0;
    if (incChalN > curChalN) mergedGame['chalN'] = incChalN;
    if (incG['chal'] is Map) {
      final incC = Map<String, dynamic>.from(incG['chal'] as Map);
      final curC = mergedGame['chal'] is Map ? mergedGame['chal'] as Map : null;
      if (curC == null) {
        mergedGame['chal'] = incC;
      } else {
        final curDay = curC['day'] is num ? (curC['day'] as num).toInt() : -1;
        final incDay = incC['day'] is num ? (incC['day'] as num).toInt() : -1;
        final curDone = curC['done'] == true;
        final incDone = incC['done'] == true;
        final curCnt = curC['cnt'] is num ? (curC['cnt'] as num).toInt() : 0;
        final incCnt = incC['cnt'] is num ? (incC['cnt'] as num).toInt() : 0;
        if (incDay > curDay ||
            (incDay == curDay && ((incDone && !curDone) || (incDone == curDone && incCnt > curCnt)))) {
          mergedGame['chal'] = incC;
        }
      }
    }
  }

  lm.restoreExtra({
    'tests': mergedTests,
    'rest': lm.rest.isNotEmpty ? lm.rest : b.rest,
    'days': mergedDays,
    'mock': mergedMocks,
    'amb': mergedAmb.toList(),
    'game': mergedGame,
  });

  // 6. Merge HSKK, Grammar, BCT, Donor seal, Rewards, Sharp Ear, Look Back
  a.setSpkLog(_mergeSpk(a.spkLog.j, b.spk));
  a.gprog.restore(_mergeFiveTupleMap(a.gprog.j, b.gram));
  a.bprog.restore(_mergeFiveTupleMap(a.bprog.j, b.bct));

  if (b.dn is Map) {
    final curDn = a.store.get('xc_dn', null);
    final curN = curDn is Map && curDn['n'] is num ? (curDn['n'] as num).toInt() : 0;
    final curR = curDn is Map && curDn['r'] is List ? {for (final x in curDn['r'] as List) if (x is num) x.toInt()} : <int>{};
    final dn = b.dn as Map;
    final incN = dn['n'] is num && (dn['n'] as num) >= 0 ? (dn['n'] as num).toInt() : 0;
    final incR = dn['r'] is List ? {for (final x in dn['r'] as List) if (x is num) x.toInt()} : <int>{};
    final maxN = math.max(curN, incN);
    final unionR = {...curR, ...incR}.toList()..sort();
    if (maxN > 0 || unionR.isNotEmpty) {
      a.store.set('xc_dn', {'n': maxN, 'r': unionR});
    }
  }

  final mergedRw = _mergeRewards(a.rw.exportJ(), b.rw);
  if (mergedRw != null) a.rw.restore(mergedRw, keepPending: true);
  a.ear.restore(_mergeEar(a.ear.j, b.ear));
  final mergedWraps = _mergeWraps(a.wraps.exportJ(), b.wrap);
  if (mergedWraps != null) a.wraps.restore(mergedWraps, keepSeen: true);
  if (b.sy != null) _applySyllabusMarks(a, b, mergeSyllabusMarks(a.note['sy'], b.sy));
  LessonMarks.restore(a, b.sl, b.sp, slb: b.slb, merge: true);
  ReviewQueue.restore(a, b.lq, merge: true);
  ShadowMarks.restore(a, b.sh, merge: true);
  if (b.tp != null) setTonePairs(a, mergeTonePairs(a.note['tp'], b.tp));
  // merge: this phone's profile stays; a phone without one takes the backup's
  if (Me.of(a) == null) {
    final profile = Me.fromJson(b.me);
    if (profile != null) Me.save(a, profile, fromRestore: true);
  }

  a.syncRest();
  // Only adopt incoming UI prefs if this phone was fresh/empty; otherwise keep local UI prefs!
  if (wasFresh) {
    await _applyUiPrefs(a, b);
  }
  if (wasFresh) {
    a.setLevel(a.level);
  } else {
    // never setLevel here: it drops the round on the screen, and a Drive sync runs in the middle of one (audit,
    // 24 Dec 2026: half a minute of thinking sent the quiz back to its first question)
    a.redraw();
  }
  return true;
}

Future<void> _applyUiPrefs(App a, Restore b) async {
  final ui = b.ui;
  if (ui is Map) {
    if (ui['level'] is num && a.vocab.levels.contains((ui['level'] as num).toInt())) {
      final ub = ui['unitBy'] is Map ? ui['unitBy'] as Map : const {};
      for (final l in a.vocab.levels) {
        final u = ub['$l'];
        a.unitBy[l] = u is int && u >= 0 && u <= (a.vocab.units[l] ?? 1) ? u : 1;
      }
      a.level = (ui['level'] as num).toInt();
    }
    if (qTypes.contains(ui['qt'])) a.qType = ui['qt'] as String;
    a.mockShort = ui['mks'] == 1;
    if (spkLevels.contains(ui['spk'])) a.spk = ui['spk'] as String;
    if (ui['hk'] is num && hkLevels.contains((ui['hk'] as num).toInt())) a.hkLv = (ui['hk'] as num).toInt();
    if (ui['bb'] == 'a' || ui['bb'] == 'b') a.bctBook = ui['bb'] as String;
    if (ui['sm'] == 'bct' || ui['sm'] == 'hsk') {
      final sm = ui['sm'] as String;
      if (sm == 'bct' && a.lm.bct == null) await a.ensureBct();
      a.study = sm == 'bct' && a.lm.bct != null ? 'bct' : 'hsk';
      a.gramBook = a.study;
    }
    if (ui['tr'] is num) a.setTtsRate((ui['tr'] as num).toDouble());
    a.bctExam = App.checkBctExam(ui['bx']);
  }
  if ((b.lang == 'auto' || langs.contains(b.lang)) && b.lang != a.langPref) {
    await a.setLang(b.lang as String, silent: true);
  }
  if (themes.contains(b.theme) && b.theme != a.theme) a.setTheme(b.theme as String);
}
