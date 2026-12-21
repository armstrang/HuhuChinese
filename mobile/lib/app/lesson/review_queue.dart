/// The lesson's review queue (plan v8, phase D): every question missed in a lesson stage comes back in a short round
/// of its chapter: the next day, then 3, 7, 14 and 30 days after each right answer; a miss starts it again from the
/// next day. After the last step it leaves the queue (its words go on in the word memory). Kept in `note['lq']`
/// (its own backup section: an older version ignores it) as {key: {c: chapter id, i: the question, n: step,
/// d: the day it is due, l: the day it last changed, m: misses}}.
/// The 回 revisit three days after a lesson stays as it was (it alone grants the 好 seal); this queue is beside it.
library;

import 'dart:math' as math;

import '../../data/progress_marks.dart';
import '../app.dart';
import '../chapter_quiz.dart';
import '../lesson.dart';

class ReviewQueue {
  static const key = 'lq';

  /// days until the next round after 0, 1, 2… right answers in a row; past the last one the question leaves
  static const days = [1, 3, 7, 14, 30];

  /// questions kept at most (the ones furthest along go first), questions in one round, seconds per question
  static const most = 300, perRound = 8, secondsEach = 20;

  static Map<String, dynamic> _q(App a) {
    final v = a.note[key];
    return v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};
  }

  static void _put(App a, Map<String, dynamic> q) {
    if (q.isEmpty) {
      a.note.remove(key);
    } else {
      a.note[key] = q;
    }
    a.saveNote();
    if (!a.restoring) a.noteDriveDirty();
  }

  /// one question of a chapter, the same whichever try or round it came in
  static String keyOf(String chapterId, QItem x) =>
      [chapterId, x.kind.name, x.ask, x.claim, x.w?.id ?? '', x.pieces.join('·')].join('|');

  /// a question missed in a stage (or in a round): due the next day, from the first step again
  static void missed(App a, Lesson l, QItem x) {
    final q = _q(a);
    final k = keyOf(l.ch.id, x);
    final today = a.lm.today();
    final had = q[k] is Map ? q[k] as Map : null;
    q[k] = {
      'c': l.ch.id,
      'i': x.toJson(l),
      'n': 0,
      'd': today + days.first,
      'l': today,
      'm': ((had?['m'] as num?)?.toInt() ?? 0) + 1,
    };
    _trim(q);
    _put(a, q);
  }

  /// a question put off (a Tiru line said without a score, plan v10.3): due in [days] days, from the first step; a
  /// question already waiting keeps its own day
  static void later(App a, Lesson l, QItem x, {required int days}) {
    final q = _q(a);
    final k = keyOf(l.ch.id, x);
    if (q[k] is Map) return;
    final today = a.lm.today();
    q[k] = {'c': l.ch.id, 'i': x.toJson(l), 'n': 0, 'd': today + days, 'l': today, 'm': 0};
    _trim(q);
    _put(a, q);
  }

  /// the entry of a line of Latihan bicara (plan v10.4): a Tiru line of [chapterId], kept without a Lesson
  static Map<String, dynamic> _lineJson(QItem x) =>
      {'k': x.kind.name, 'a': x.ask, if (x.sub.isNotEmpty) 's': x.sub, if (x.say.isNotEmpty) 'y': x.say, 'q': x.q};

  /// a line of Latihan bicara said under 80 (or helped at HSK 3): due the next day, as a missed question
  static void missedLine(App a, String chapterId, QItem x) {
    final q = _q(a);
    final k = keyOf(chapterId, x);
    final today = a.lm.today();
    final had = q[k] is Map ? q[k] as Map : null;
    q[k] = {
      'c': chapterId,
      'i': _lineJson(x),
      'n': 0,
      'd': today + days.first,
      'l': today,
      'm': ((had?['m'] as num?)?.toInt() ?? 0) + 1,
    };
    _trim(q);
    _put(a, q);
  }

  /// a line of Latihan bicara said without a score: due in [days] days (a line already waiting keeps its day)
  static void laterLine(App a, String chapterId, QItem x, {required int days}) {
    final q = _q(a);
    final k = keyOf(chapterId, x);
    if (q[k] is Map) return;
    final today = a.lm.today();
    q[k] = {'c': chapterId, 'i': _lineJson(x), 'n': 0, 'd': today + days, 'l': today, 'm': 0};
    _trim(q);
    _put(a, q);
  }

  /// the chapter has Tiru lines waiting for 回 (said without a score)
  static bool tiruLater(App a, String chapterId) => _q(a).values.any(
    (e) => e is Map && e['c'] == chapterId && e['i'] is Map && (e['i'] as Map)['k'] == QKind.shadow.name,
  );

  /// the queue's questions missed in one stage try (a question right in the stage changes nothing)
  static void missedAll(App a, Lesson l, Iterable<QItem> xs) {
    for (final x in xs) {
      missed(a, l, x);
    }
  }

  /// a round's answer: right moves the question a step on (or out), wrong starts it again from the next day
  static void answered(App a, String k, bool right) {
    final q = _q(a);
    final e = q[k];
    if (e is! Map) return;
    final today = a.lm.today();
    if (!right) {
      q[k] = {...e, 'n': 0, 'd': today + days.first, 'l': today, 'm': ((e['m'] as num?)?.toInt() ?? 0) + 1};
    } else {
      final n = ((e['n'] as num?)?.toInt() ?? 0) + 1;
      if (n >= days.length) {
        q.remove(k);
      } else {
        q[k] = {...e, 'n': n, 'd': today + days[n], 'l': today};
      }
    }
    _put(a, q);
  }

  /// the questions due today (and before), per chapter
  static Map<String, List<String>> dueByChapter(App a) {
    final today = a.lm.today();
    final out = <String, List<String>>{};
    final q = _q(a);
    final keys = q.keys.where((k) => q[k] is Map && ((q[k]['d'] as num?) ?? 1 << 30) <= today).toList()
      ..sort((x, y) => (q[x]['d'] as num).compareTo(q[y]['d'] as num));
    for (final k in keys) {
      (out['${q[k]['c']}'] ??= []).add(k);
    }
    return out;
  }

  static int dueCount(App a) => dueByChapter(a).values.fold(0, (s, v) => s + v.length);

  /// the chapter whose round comes next: the one with the most questions due (on a tie, the one due longest)
  static String? nextChapter(App a) {
    final by = dueByChapter(a);
    String? best;
    for (final e in by.entries) {
      if (best == null || e.value.length > by[best]!.length) best = e.key;
    }
    return best;
  }

  /// a round of [l]'s chapter: its due questions, at most [perRound]; questions that no longer fit the lesson (a
  /// word or a line gone) leave the queue
  static List<(String, QItem)> round(App a, Lesson l) {
    final q = _q(a);
    final out = <(String, QItem)>[];
    var gone = false;
    for (final k in dueByChapter(a)[l.ch.id] ?? const <String>[]) {
      final x = QItem.fromJson(a, l, (q[k] as Map)['i']);
      // a Tiru line the chapter no longer has (renumbered or retired content, in its dialogues or its Latihan bicara)
      // would show an empty card: it goes
      if (x == null || (x.kind == QKind.shadow && l.lineOf(x.ask) == null)) {
        q.remove(k);
        gone = true;
        continue;
      }
      if (out.length < perRound) out.add((k, x));
    }
    if (gone) _put(a, q);
    return out;
  }

  /// minutes a round of [n] questions takes, about
  static int minutes(int n) => math.max(1, (math.min(n, perRound) * secondsEach / 60).round());

  /// the furthest along go first when the queue is full
  static void _trim(Map<String, dynamic> q) {
    if (q.length <= most) return;
    final keys = q.keys.toList()
      ..sort((x, y) {
        final nx = (q[x]['n'] as num?) ?? 0, ny = (q[y]['n'] as num?) ?? 0;
        return nx != ny ? ny.compareTo(nx) : ((q[x]['l'] as num?) ?? 0).compareTo((q[y]['l'] as num?) ?? 0);
      });
    for (final k in keys.take(q.length - most)) {
      q.remove(k);
    }
  }

  // ---------------------------------------------------------------- backups

  /// a backup's queue with only well-formed entries (null = none)
  static Map<String, dynamic>? clean(Object? raw) {
    if (raw is! Map) return null;
    final out = <String, dynamic>{
      for (final e in raw.entries)
        if (validEntry(e.key, e.value)) '${e.key}': Map<String, dynamic>.from(e.value as Map),
    };
    _trim(out);
    return out.isEmpty ? null : out;
  }

  static bool validEntry(Object? k, Object? v) => validReviewEntry(k, v);

  /// this phone's queue and a backup's: per question the one changed last (on the same day, the one further back)
  static Map<String, dynamic>? merge(Object? mine, Object? theirs) {
    final a = clean(mine) ?? {}, b = clean(theirs) ?? {};
    final out = <String, dynamic>{...a};
    b.forEach((k, v) {
      final h = out[k];
      if (h == null) {
        out[k] = v;
        return;
      }
      final lh = h['l'] as num, lv = v['l'] as num;
      if (lv > lh || (lv == lh && (v['n'] as num) < (h['n'] as num))) out[k] = v;
    });
    _trim(out);
    return out.isEmpty ? null : out;
  }

  /// sets what a restore brings (null = the backup said nothing: this phone's stay)
  static void restore(App a, Object? lq, {bool merge = false}) {
    if (lq == null) return;
    final v = merge ? ReviewQueue.merge(a.note[key], lq) : clean(lq);
    if (v == null) {
      a.note.remove(key);
    } else {
      a.note[key] = v;
    }
    a.saveNote();
  }
}
