/// The lesson's review queue (plan v8, phase D): every question missed in a lesson stage comes back in a short round
/// the next day, then 4 and 12 days after each right answer; a miss starts it again from the next day (audit, 24 Dec
/// 2026: five rounds a question, one chapter a round, let the queue only grow; a round now takes the longest waiting of
/// every chapter). After the last step it leaves the queue (its words go on in the word memory). Kept in `note['lq']`
/// (its own backup section: an older version ignores it) as {key: {c: chapter id, i: the question, n: step,
/// d: the day it is due, l: the day it last changed, m: misses}}.
/// The 回 revisit three days after a lesson stays as it was (it alone grants the 好 seal); this queue is beside it.
///
/// A question that leaves is not deleted but rested (QA N1, Dec 2026): it stays as an entry that is never due, with
/// `x` saying why and `l` the day it left. Backups and Drive sync merge the queue per question by the day it last
/// changed, so a deleted question came back from the Drive copy made before it left; a rested one wins over that copy.
/// Rested entries have room of their own ([ReviewQueue.mostRested]). `u` counts the rounds a Tiru line was followed without a score
/// (no working microphone): such a line rests after [unscoredMost], so lines that cannot be scored never pile up;
/// they come back once a line gets a score ([ReviewQueue.micWorks]).
library;

import 'dart:math' as math;

import '../../data/progress_marks.dart';
import '../app.dart';
import '../voice_pack.dart';
import '../chapter_quiz.dart';
import '../lesson.dart';

class ReviewQueue {
  static const key = 'lq';

  /// days until the next round after 0, 1, 2… right answers in a row; past the last one the question leaves
  static const days = [1, 4, 12];

  /// questions waiting at most (the ones furthest along go first), questions in one round, seconds per question
  static const most = 300, perRound = 8, secondsEach = 20;

  /// rested entries kept beside them, all a backup may carry: one let go too early came back from an old Drive copy
  static const mostRested = reviewMost - most;

  /// a longer key (a long notice, a long line) is cut and ends in a number of its own: [validReviewEntry] refuses it
  /// past 600 characters, and one refused entry would stop backups
  static const _keyMost = 560;

  /// rounds a line may be followed without a score before it rests (a line put off without a score already counts
  /// one: it rests after one more such round)
  static const unscoredMost = 2;

  /// why a question rested: it was learned (all its steps right), it is no longer in the lesson, it could not be
  /// scored
  static const outLearned = 'ok', outGone = 'gone', outUnscored = 'u';

  /// an entry still in play (not rested, and with the day it is due: anything else is no entry)
  static bool live(Object? e) => e is Map && e['x'] == null && e['d'] is num;

  /// the day a rested entry is "due": never
  static const _never = lessonDayLimit - 1;

  /// [k] rests: kept, never due, changed today (so a merge keeps it over an older copy where it was still due)
  static void _rest(Map<String, dynamic> q, String k, int today, String why) {
    final e = q[k];
    if (e is! Map) return;
    final n = math.min((e['n'] as num?)?.toInt() ?? 0, reviewSteps - 1);
    final i = e['i'];
    // (one that will not come back needs only its kind; a line nobody could score may: [micWorks])
    q[k] = {...e, if (why != outUnscored && i is Map) 'i': {'k': i['k']}, 'n': n, 'd': _never, 'l': today, 'x': why};
  }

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
  static String keyOf(String chapterId, QItem x) {
    final k = [chapterId, x.kind.name, x.ask, x.claim, x.w?.id ?? '', x.pieces.join('·'), if (x.kind == QKind.dict) x.dk?.zh ?? x.say].join('|');
    if (k.length <= _keyMost) return k;
    var h = 0;
    for (final c in k.codeUnits) {
      h = (h * 31 + c) & 0x3fffffff;
    }
    return '${k.substring(0, _keyMost)}#$h';
  }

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
    // a question already waiting keeps its day; one that rested stays rested (no pile of unscored lines)
    if (q[k] is Map) return;
    final today = a.lm.today();
    q[k] = {'c': l.ch.id, 'i': x.toJson(l), 'n': 0, 'd': today + days, 'l': today, 'm': 0, 'u': 1};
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
    q[k] = {'c': chapterId, 'i': _lineJson(x), 'n': 0, 'd': today + days, 'l': today, 'm': 0, 'u': 1};
    _trim(q);
    _put(a, q);
  }

  /// the chapter has Tiru lines waiting for 回 (said without a score)
  static bool tiruLater(App a, String chapterId) => _q(a).values.any(
    (e) => live(e) && e['c'] == chapterId && e['i'] is Map && (e['i'] as Map)['k'] == QKind.shadow.name,
  );

  /// the unscored rounds an entry has had; a line put off without a score before `u` existed (m 0) counts one
  static int _unscored(Map e) => (e['u'] as num?)?.toInt() ?? ((e['m'] as num?)?.toInt() == 0 ? 1 : 0);

  /// a round's Tiru line followed without a score (no working microphone, QA N1): not right, not wrong; it comes
  /// back in three days, and rests after [unscoredMost] such rounds. With a working microphone a try that heard
  /// nothing is only a try (QA R-M1): the line is not followed, so this never runs for it
  static void followed(App a, String k) {
    final q = _q(a);
    final e = q[k];
    if (!live(e)) return;
    final m = e as Map;
    final today = a.lm.today();
    final u = _unscored(m) + 1;
    q[k] = {...m, 'u': u, 'd': today + LessonMarks.revisitAfter, 'l': today};
    if (u >= unscoredMost) _rest(q, k, today, outUnscored);
    _put(a, q);
  }

  /// a line got a score, so the microphone works: the lines that rested because nobody could score them come back
  /// tomorrow (QA R3)
  static void micWorks(App a) {
    final v = a.note[key];
    if (v is! Map || !v.values.any((e) => e is Map && e['x'] == outUnscored)) return;
    final q = _q(a);
    final today = a.lm.today();
    for (final MapEntry(key: k, value: e) in q.entries.toList()) {
      if (e is Map && e['x'] == outUnscored) q[k] = {...e, 'n': 0, 'd': today + days.first, 'l': today, 'u': 0}..remove('x');
    }
    _trim(q);
    _put(a, q);
  }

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
    if (!live(e)) return;
    e as Map;
    final today = a.lm.today();
    if (!right) {
      q[k] = {...e, 'n': 0, 'd': today + days.first, 'l': today, 'm': ((e['m'] as num?)?.toInt() ?? 0) + 1};
    } else {
      final n = ((e['n'] as num?)?.toInt() ?? 0) + 1;
      if (n >= days.length) {
        _rest(q, k, today, outLearned);
      } else {
        q[k] = {...e, 'n': n, 'd': today + days[n], 'l': today};
      }
    }
    _put(a, q);
  }

  /// whether a question's picture is on the phone, for the parts of the app that draw nothing themselves (Laoshi's
  /// plan); set by wireSheets, null in tests without the screens
  static bool Function(String kind, String claim, String chId)? shows;

  /// a question asked by ear whose recording this phone does not have (yet): it waits, and is not counted
  static bool mute(App a, QItem x) => _mute(a, x.kind.name, x.w?.id ?? '', x.say, x.clip, x.ask);
  static bool _mute(App a, String kind, String word, String say, String clip, String ask) => switch (kind) {
    'listen' => ask.isEmpty && !a.lm.said(say, a.vocab.idx[word]?.p ?? a.lm.bct?.wordByHanzi[say]?.p ?? ''),
    'dict' => !a.lm.said(say, ''),
    'picHear' => !VoicePack.instance.hasClip(clip) && !a.lm.said(say, ''),
    _ => false,
  };

  /// the questions due today (and before), per chapter
  /// [talk]: the phone can say lines back (a round without it leaves Tiru lines out, so they are not counted)
  /// [hear]: the phone can speak Mandarin (without it dict/picHear wait)
  /// [canShow]: optional predicate checking whether a picture-based item's art is on the phone
  static Map<String, List<String>> dueByChapter(
    App a, {
    bool talk = true,
    bool hear = true,
    bool Function(String kind, String claim, String chId)? canShow,
  }) {
    final today = a.lm.today();
    final out = <String, List<String>>{};
    final q = _q(a);
    bool counts(Object? e) {
      if (!live(e) || ((e as Map)['d'] as num? ?? 1 << 30) > today) return false;
      final item = e['i'] as Map?;
      final k = '${item?['k'] ?? ''}';
      if (!talk && k == QKind.shadow.name) return false;
      if (!hear && (k == QKind.dict.name || k == QKind.picHear.name || k == QKind.listen.name && '${item?['a'] ?? ''}'.isEmpty)) return false;
      if (item != null && _mute(a, k, '${item['w'] ?? ''}', '${item['y'] ?? ''}', '${item['cl'] ?? ''}', '${item['a'] ?? ''}')) return false;
      if (canShow != null && !canShow(k, '${item?['c'] ?? ''}', '${e['c'] ?? ''}')) return false;
      return true;
    }
    final keys = q.keys.where((k) => counts(q[k])).toList()
      ..sort((x, y) => (q[x]['d'] as num).compareTo(q[y]['d'] as num));
    for (final k in keys) {
      (out['${q[k]['c']}'] ??= []).add(k);
    }
    return out;
  }

  static int dueCount(
    App a, {
    bool talk = true,
    bool hear = true,
    bool Function(String kind, String claim, String chId)? canShow,
    bool? bct,
  }) => _dueKeys(a, talk: talk, hear: hear, canShow: canShow, bct: bct).length;

  /// the questions due, the longest waiting first (on one day a chapter's together); HSK or BCT only with [bct]
  static List<(String, String)> _dueKeys(
    App a, {
    bool talk = true,
    bool hear = true,
    bool Function(String kind, String claim, String chId)? canShow,
    bool? bct,
  }) {
    final q = _q(a);
    final out = <(String, String)>[
      for (final e in dueByChapter(a, talk: talk, hear: hear, canShow: canShow).entries)
        if (bct == null || e.key.startsWith('b') == bct)
          for (final k in e.value) (e.key, k),
    ];
    final at = {for (var i = 0; i < out.length; i++) out[i].$2: i};
    int day((String, String) x) => (q[x.$2]['d'] as num).toInt();
    return out..sort((x, y) => day(x) != day(y) ? day(x) - day(y) : at[x.$2]! - at[y.$2]!);
  }

  /// the chapter whose question comes first in the next round. A round mixes chapters, but never HSK and BCT: HSK
  /// goes first, however many wait in BCT ([bct]: only one of the two)
  static String? nextChapter(
    App a, {
    bool talk = true,
    bool hear = true,
    bool Function(String kind, String claim, String chId)? canShow,
    bool? bct,
  }) {
    if (bct == null) {
      return nextChapter(a, talk: talk, hear: hear, canShow: canShow, bct: false) ??
          nextChapter(a, talk: talk, hear: hear, canShow: canShow, bct: true);
    }
    return _dueKeys(a, talk: talk, hear: hear, canShow: canShow, bct: bct).firstOrNull?.$1;
  }

  /// how many questions the next round has, and how many of them are lines to say
  static (int, int) nextRound(
    App a, {
    bool talk = true,
    bool hear = true,
    bool Function(String kind, String claim, String chId)? canShow,
    required bool bct,
  }) {
    final ks = _dueKeys(a, talk: talk, hear: hear, canShow: canShow, bct: bct).take(perRound);
    return (ks.length, ks.where((k) => k.$2.startsWith('${k.$1}|${QKind.shadow.name}|')).length);
  }

  /// the next round: at most [perRound] questions of any chapter ([lessonOf] builds a chapter's lesson); questions that
  /// no longer fit their lesson (a word or a line gone) leave the queue
  static List<(String, QItem, Lesson)> round(
    App a,
    Lesson? Function(String id) lessonOf, {
    bool talk = true,
    bool hear = true,
    bool Function(String kind, String claim, String chId)? canShow,
    bool bct = false,
  }) {
    final q = _q(a);
    final out = <(String, QItem, Lesson)>[];
    final lessons = <String, Lesson?>{};
    var gone = false;
    final today = a.lm.today();
    for (final (id, k) in _dueKeys(a, talk: talk, hear: hear, canShow: canShow, bct: bct)) {
      if (out.length >= perRound) break;
      final l = lessons.containsKey(id) ? lessons[id] : lessons[id] = lessonOf(id);
      final x = l == null ? null : QItem.fromJson(a, l, (q[k] as Map)['i']);
      // a Tiru line the chapter no longer has (renumbered or retired content, in its dialogues or its Latihan bicara)
      // would show an empty card: it goes
      if (x == null || (x.kind == QKind.shadow && l!.lineOf(x.ask) == null)) {
        _rest(q, k, today, outGone);
        gone = true;
        continue;
      }
      if (canShow != null && (x.kind == QKind.see || x.kind == QKind.scene) && !canShow(x.kind.name, x.claim, l!.ch.id)) {
        continue;
      }
      out.add((k, x, l!));
    }
    if (gone) _put(a, q);
    return out;
  }

  /// minutes a round of [n] questions takes, about
  static int minutes(int n) => math.max(1, (math.min(n, perRound) * secondsEach / 60).round());

  /// when the queue is full: of the rested entries the oldest go; of the waiting ones first lines that could not be
  /// scored, then the questions furthest along
  static void _trim(Map<String, dynamic> q) {
    if (q.length <= most) return;
    num n(Object? e, String k) => e is Map && e[k] is num ? e[k] as num : 0;
    final rested = [for (final k in q.keys) if (!live(q[k])) k];
    if (rested.length > mostRested) {
      rested.sort((x, y) => n(q[x], 'l').compareTo(n(q[y], 'l')));
      rested.take(rested.length - mostRested).toList().forEach(q.remove);
    }
    final waiting = [for (final k in q.keys) if (live(q[k])) k];
    if (waiting.length <= most) return;
    bool mute(Object? e) => _unscored(e as Map) > 0 && (e['i'] as Map?)?['k'] == QKind.shadow.name;
    waiting.sort((x, y) {
      final ex = q[x], ey = q[y];
      if (mute(ex) != mute(ey)) return mute(ex) ? -1 : 1;
      final d = n(ey, 'n').compareTo(n(ex, 'n'));
      return d != 0 ? d : n(ex, 'l').compareTo(n(ey, 'l'));
    });
    waiting.take(waiting.length - most).toList().forEach(q.remove);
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
      final hLive = live(h), vLive = live(v);
      if (lv > lh || (lv == lh && ((!vLive && hLive) || (vLive == hLive && (v['n'] as num) < (h['n'] as num))))) {
        out[k] = v;
      }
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
