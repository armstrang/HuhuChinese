/// The HSK 2025 content patches (Dec 2026) kept every word id ("level:hanzi"), but a few of them now carry another
/// reading or meaning. Progress made on the old meaning must not show as mastery of the new one (QA final retest of
/// 4574b1c, F1). This file lists them and moves or clears their rows in the raw progress data, once:
/// - on this phone, by the store's schema 4 step ([Store.migrate]);
/// - in a backup or a Drive copy made before those patches (`syv` below 4), before it is restored or merged, so a
///   phone still on v2.0.7 that syncs through Drive brings its old-meaning reviews to the right word.
///
/// Moved: the meaning learned now lives at another id with the same reading (背 bèi "memorize" went from HSK 4 to
/// HSK 5, where 4:背 is now bēi "carry"). Cleared: the reading changed and the old meaning has no word of its own any
/// more (子 zǐ "son" is now the suffix zi). Answer-log rows of a cleared word stay, under the id with `~` added, so
/// practice days, streaks and the optimizer keep them, but no word shows them as its own.
///
/// Words whose reading stayed and whose main meaning is still the one learned keep their progress: 2:过 guò, 5:调 diào,
/// 5:系 xì, 6:卷 juǎn, 6:露 lù (a second reading got its own id), 5:精神 (neutral tone only).
library;

/// old id → the id that now carries the meaning and reading that were learned
const wordMoves2025 = {'4:背': '5:背', '4:量': '5:量', '4:数': '5:数'};

/// ids whose reading and meaning changed with no new home: their progress starts again. The ones of the band after
/// the last open level get their level number at runtime, like that band's labels, so no source names it.
final Set<String> wordResets2025 = {
  '3:子', '5:扇', '6:倒车', '6:盛',
  for (final (n, h) in const [(1, '奔'), (1, '当日'), (1, '杆'), (1, '应'), (2, '撇')]) '${6 + n}:$h',
};

/// the id a cleared word's answer-log rows are kept under (no word has it)
String retiredId(String id) => '$id~';

/// The moves that apply to data holding these word rows: a move whose new id already has a row of its own (in
/// [rowsMaps]) is left out, since such data already follows the new ids.
Map<String, String> movesFor(Iterable<Map?> rowsMaps) {
  final out = <String, String>{};
  wordMoves2025.forEach((from, to) {
    if (rowsMaps.any((m) => m != null && m.containsKey(to))) return;
    out[from] = to;
  });
  return out;
}

/// A map keyed by word id (`xc_mem`, `mm_stats`): moved rows under their new id, cleared rows gone. Null when nothing
/// changed.
Map<String, dynamic>? remapRows(Object? raw, Map<String, String> moves) {
  if (raw is! Map) return null;
  if (!raw.keys.any((k) => moves.containsKey(k) || wordResets2025.contains(k))) return null;
  final out = <String, dynamic>{};
  raw.forEach((k, v) {
    final id = '$k';
    if (wordResets2025.contains(id)) return;
    final to = moves[id];
    out[to ?? id] = v;
  });
  return out;
}

String _logId(String id, Map<String, String> moves) =>
    moves[id] ?? (wordResets2025.contains(id) ? retiredId(id) : id);

/// Answer-log rows (`[t, id, q, g, ms, x, f]`): the word and the word chosen ([5]) follow the moves; a cleared word's
/// rows keep their place under [retiredId]. Null when nothing changed.
List? remapLog(Object? raw, Map<String, String> moves) {
  if (raw is! List) return null;
  var changed = false;
  final out = <Object?>[];
  for (final r in raw) {
    if (r is List && r.length > 1 && r[1] is String) {
      final id = r[1] as String, nid = _logId(id, moves);
      final x = r.length > 5 && r[5] is String ? r[5] as String : null;
      final nx = x == null ? null : _logId(x, moves);
      if (nid != id || nx != x) {
        changed = true;
        final c = List<Object?>.of(r);
        c[1] = nid;
        if (nx != null) c[5] = nx;
        out.add(c);
        continue;
      }
    }
    out.add(r);
  }
  return changed ? out : null;
}

/// Sharp Ear (`xc_ear`: p {"idA|idB": days}, w {"idA|idB": times}): a pair's ids follow the moves; a pair with a
/// cleared word is dropped (its sound-alike was the old reading). Null when nothing changed.
Map<String, dynamic>? remapEar(Object? raw, Map<String, String> moves) {
  if (raw is! Map) return null;
  var changed = false;
  final out = Map<String, dynamic>.from(raw);
  for (final part in const ['p', 'w']) {
    final m = raw[part];
    if (m is! Map) continue;
    final n = <String, dynamic>{};
    m.forEach((k, v) {
      final ids = '$k'.split('|');
      if (ids.any(wordResets2025.contains)) {
        changed = true;
        return;
      }
      final moved = [for (final id in ids) moves[id] ?? id];
      // same order as EarPair.keyOf, so the pair is found again
      if (moved.length == 2 && moved[0].compareTo(moved[1]) > 0) moved.setAll(0, [moved[1], moved[0]]);
      final nk = moved.join('|');
      if (nk != '$k') changed = true;
      final old = n[nk];
      if (old is num && v is num) {
        n[nk] = old > v ? old : v;
      } else if (old is List && v is List) {
        final merged = <int>{
          for (final x in old) if (x is num) x.toInt(),
          for (final x in v) if (x is num) x.toInt(),
        }.toList()..sort();
        n[nk] = merged;
      } else {
        n[nk] = v;
      }
    });
    out[part] = n;
  }
  return changed ? out : null;
}

/// A backup's decoded payload ([o]: `stats`, `mem`, `log`, `ear`) made before the patches: its word rows are moved
/// and cleared in place.
void remapBackupPayload(Map o) {
  final moves = movesFor([o['mem'] is Map ? o['mem'] as Map : null, o['stats'] is Map ? o['stats'] as Map : null]);
  if (remapRows(o['stats'], moves) case final s?) o['stats'] = s;
  if (remapRows(o['mem'], moves) case final m?) o['mem'] = m;
  if (remapLog(o['log'], moves) case final l?) o['log'] = l;
  if (remapEar(o['ear'], moves) case final e?) o['ear'] = e;
}
