import 'progress_marks.dart';

/// Shared storage and backup checks. Older HSK stats may have just two counters.
bool validStatsRow(Object? row) =>
    row is List &&
    row.length >= 2 &&
    row.every((v) => v is num && v.isFinite && v >= 0);

bool validMemoryState(Object? a) =>
    a is List &&
    a.length >= 3 &&
    a.take(3).every((v) => v is num && v.isFinite) &&
    a[0] >= 1 &&
    a[0] <= 10 &&
    a[1] > 0;

bool validMemoryRow(Object? row) =>
    row is Map &&
    validMemoryState(row['w']) &&
    const [
      'm',
      'f',
      's',
    ].every((k) => row[k] == null || validMemoryState(row[k]));

bool validReviewRow(Object? row) =>
    row is List &&
    row.length == 5 &&
    row.every((n) => n is num && n.isFinite) &&
    validMemoryState(row) &&
    row[3] >= 0 &&
    row[4] >= 0 &&
    row[4] <= row[3] &&
    row[3] == row[3].toInt() &&
    row[4] == row[4].toInt();

bool validProgressRows(String key, Object? rows) {
  if (key == 'xc_note') return validNoteProgress(rows);
  if (key == 'xc_spk') return validSpeaking(rows);
  if (key == 'xc_log' || key == 'xc_logA') {
    return rows is List && rows.every(validLogRow);
  }
  final check = switch (key) {
    'xc_bct' || 'xc_gram' => validReviewRow,
    'mm_stats' => validStatsRow,
    'xc_mem' => validMemoryRow,
    _ => null,
  };
  return check == null || rows is Map && rows.values.every(check);
}

bool _integer(Object? v) => v is num && v.isFinite && v == v.toInt();
bool _count(Object? v) => _integer(v) && (v as num) >= 0;
bool _score(Object? v) => _count(v) && (v as num) <= 100;

bool validLogRow(Object? v) =>
    v is List &&
    v.length >= 5 &&
    _integer(v[0]) &&
    v[1] is String &&
    v[2] is String &&
    _integer(v[3]) &&
    (v[3] as num) >= 1 &&
    (v[3] as num) <= 4 &&
    _count(v[4]) &&
    (v.length < 6 || v[5] == null || v[5] == 0 || v[5] is String) &&
    (v.length < 7 || _count(v[6]));

/// Older versions logged a negative answer time when the phone's clock went back during a question (QA,
/// 14 Dec 2026, B1). Such a row is kept with its time read as 0, so one clock change never locks the log.
/// A grade outside 1..4, which versions up to 2.0.9 read without a word, becomes the nearest one for the same reason.
/// Returns [rows] itself when nothing needed repair.
List repairLogRows(List rows) {
  List? out;
  for (var i = 0; i < rows.length; i++) {
    final v = rows[i];
    if (v is! List || v.length < 5) continue;
    final late = v[4] is num && !((v[4] as num) >= 0);
    final odd = _integer(v[3]) && ((v[3] as num) < 1 || (v[3] as num) > 4);
    if (!late && !odd) continue;
    final row = List.of(v);
    if (late) row[4] = 0;
    if (odd) row[3] = (v[3] as num) < 1 ? 1 : 4;
    (out ??= List.of(rows))[i] = row;
  }
  return out ?? rows;
}

bool validSpokenDay(Object? v) =>
    v is List &&
    v.length == 2 &&
    v.every(_count) &&
    (v[1] as num) <= 100 * (v[0] as num);

bool validSpokenMock(Object? v) =>
    v is List &&
    v.length >= 4 &&
    _integer(v[0]) &&
    const {1, 2, 3}.contains(v[1]) &&
    _score(v[2]) &&
    v[3] is Map &&
    (v[3] as Map).values.every(_score);

bool validSpeaking(Object? raw) {
  if (raw is! Map) return false;
  for (final key in ['n', 'c', 'd', 'm']) {
    if (!raw.containsKey(key)) continue;
    final value = raw[key];
    if (key == 'm') {
      if (value is! List || !value.every(validSpokenMock)) return false;
    } else if (value is! Map) {
      return false;
    } else if (key == 'd') {
      if (value.entries.any(
        (e) =>
            int.tryParse(e.key.toString()) == null || !validSpokenDay(e.value),
      )) {
        return false;
      }
    } else if (!value.values.every(_count)) {
      return false;
    }
  }
  return raw.isEmpty || raw.keys.any(const {'m', 'c', 'n', 'd'}.contains);
}
