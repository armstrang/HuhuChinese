/// What the learner deleted on purpose (Statistics › delete), so a Drive sync does not bring it back (audit, 24 Dec
/// 2026: the merge joined the older Drive copy, and "deleted" progress was whole again half a minute later).
/// Kept in `note['del']`, its own backup section (an older version ignores it): {HSK level or `log`: [minute it was
/// last set, everything up to this minute is deleted (0 = taken back)]}. Two phones: the entry set last wins.
/// Restoring a file by hand takes a deletion back when the file holds what was deleted: that is why it was opened.
library;

import 'dart:math' as math;

import 'app.dart';
import 'clock_mend.dart' show farAhead;

class Deletions {
  static const key = 'del', log = 'log';

  static Map<String, List<int>> of(Object? raw) => {
    if (raw is Map)
      for (final e in raw.entries)
        if (e.value case [final num at, final num until]) '${e.key}': [math.max(0, at.toInt()), math.max(0, until.toInt())],
  };

  /// [of] without the marks a wrong date made (clock_mend.dart): "deleted up to next year" would take every word
  /// practised until then at each sync
  static Map<String, List<int>> sound(Object? raw, int now) =>
      of(raw)..removeWhere((_, v) => farAhead(v[0], now) || farAhead(v[1], now));

  static void put(App a, Map<String, List<int>> d) {
    if (d.isEmpty) {
      if (a.note.remove(key) == null) return;
    } else {
      a.note[key] = d;
    }
    a.saveNote();
  }

  static void _mark(App a, String k) {
    final t = math.max(0, a.lm.now());
    final cur = of(a.note[key]);
    final at = cur[k] == null ? t : math.max(t, cur[k]![0] + 1);
    put(a, cur..[k] = [at, t]);
  }

  /// every word of level [l] starts over
  static void level(App a, int l) {
    for (final w in a.by(l)) {
      a.lm.stats.remove(w.id);
      a.lm.forget(w.id);
    }
    a.lm.saveStats();
    _mark(a, '$l');
  }

  /// the answer history goes; what each word is worth stays
  static void history(App a) {
    a.lm.clearLog();
    _mark(a, log);
  }

  static int until(Map<String, List<int>> d, String k) => d[k]?[1] ?? 0;

  static Map<String, List<int>> join(Map<String, List<int>> a, Map<String, List<int>> b) => {
    for (final k in {...a.keys, ...b.keys})
      k: a[k] == null
          ? b[k]!
          : b[k] == null || a[k]![0] > b[k]![0] || (a[k]![0] == b[k]![0] && a[k]![1] >= b[k]![1])
          ? a[k]!
          : b[k]!,
  };

  /// the phone was put back to a copy ([to]: that copy's own deletions): set now, so the Drive copy's entries give way
  static Map<String, List<int>> replaced(Map<String, List<int>> cur, Map<String, List<int>> to, int now) => {
    for (final k in {...cur.keys, ...to.keys})
      k: cur[k] != null && to[k] != null && cur[k]![0] == to[k]![0] && cur[k]![1] == to[k]![1]
          ? cur[k]!
          : [math.max(now, (cur[k]?[0] ?? 0) + 1), until(to, k)],
  };
}
