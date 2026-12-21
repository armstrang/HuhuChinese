/// The guided lesson's progress (docs/bab-hidup.md), inside the existing `note` map (no new progress key):
/// - `note['sl']` = {chapterId: {st: step 0–8 (9 = finished), d: lesson day, rv: revisit day | null, sp: speaking
///   average, q: quiz %, rq: revisit quiz %, try: the try-first text, ok: 1 when sealed 好}}
///   Since plan v10 (Dec 2026) also `s6`: the stages passed (bit k = stage k of 识 听 法 懂 仿 写) and `a6`: tries per
///   stage. `st` stays on the old 0–9 scale (9 = finished) so a phone on an older version reads the same chapter as
///   finished or under way; an entry without `s6` (written by an older version) counts its stages from `st`.
/// - `note['sp']` = {grammarPointId: [day1, day2]}: days on which the chapter's pattern was used right
/// Days are the app's day numbers (`LM.today`). Both travel in backups next to `sy` (backup.dart) and merge on
/// restore: the furthest step, the best scores, the newest try.
library;

import 'dart:math' as math;

import '../../data/progress_marks.dart';
import '../app.dart';
import '../syllabus.dart' show SyllabusChapter, SyllabusEngine;

/// one chapter's lesson progress
class LessonMark {
  int st, d;
  int? rv;
  int sp, q, rq;
  String tryText;
  bool ok;

  /// the stages passed (bits), and the tries per stage (plan v10)
  int s6;
  List<int> a6;
  LessonMark({
    this.st = 0,
    this.d = 0,
    this.rv,
    this.sp = 0,
    this.q = 0,
    this.rq = 0,
    this.tryText = '',
    this.ok = false,
    this.s6 = 0,
    List<int>? a6,
  }) : a6 = a6 ?? List.filled(LessonMarks.stages, 0);

  bool get finished => st >= LessonMarks.steps;

  /// the stages passed: its own bits and what the old step [st] already covered
  int get passed => s6 | LessonMarks.stagesFromStep(st);

  Map<String, dynamic> toJson() => {
    'st': st,
    'd': d,
    'rv': rv,
    'sp': sp,
    'q': q,
    'rq': rq,
    if (tryText.isNotEmpty) 'try': tryText,
    if (ok) 'ok': 1,
    if (s6 != 0) 's6': s6,
    if (a6.any((n) => n > 0)) 'a6': a6,
  };

  static LessonMark? of(Object? o) {
    if (o is! Map) return null;
    int n(Object? v, int lo, int hi) => v is num && v.isFinite ? v.toInt().clamp(lo, hi) : lo;
    final rv = o['rv'];
    final t = o['try'];
    return LessonMark(
      st: n(o['st'], 0, LessonMarks.steps),
      d: n(o['d'], 0, LessonMarks.maxDay),
      rv: rv is num && rv.isFinite && rv > 0 ? rv.toInt().clamp(0, LessonMarks.maxDay) : null,
      sp: n(o['sp'], 0, 100),
      q: n(o['q'], 0, 100),
      rq: n(o['rq'], 0, 100),
      tryText: t is String ? (t.length > LessonMarks.maxTry ? t.substring(0, LessonMarks.maxTry) : t) : '',
      ok: o['ok'] == 1 || o['ok'] == true,
      s6: n(o['s6'], 0, LessonMarks.allStages),
      a6: [
        for (var k = 0; k < LessonMarks.stages; k++)
          o['a6'] is List && k < (o['a6'] as List).length ? n((o['a6'] as List)[k], 0, LessonMarks.maxTries) : 0,
      ],
    );
  }
}

/// how many in-app review asks completed (`note['ar']`); builds before Dec 2026 wrote 1 after their one ask
int reviewAsks(Object? v) => v is num ? v.toInt().clamp(0, 2) : 0;

/// the in-app review ask is due: the first after the first 好 seal, the second after the fifth sealed chapter,
/// never a third (Josh, Dec 2026, marketing audit)
bool reviewDue(int asked, int sealed) => (asked == 0 && sealed >= 1) || (asked == 1 && sealed >= 5);

class LessonMarks {
  /// the nine steps 景 识 仿 法 演 写 用 验 结
  static const steps = lessonSteps;

  /// the revisit (回) comes this many days after the lesson (the doc: 2–4 days): 3 (Josh ok, 14 Dec 2026)
  static const revisitAfter = 3;

  /// a revisit that did not pass is offered again this many days later
  static const revisitRetry = 2;

  /// seal 好: quiz %, revisit quiz %, speaking average, share of the core words out of the red band
  static const sealQuiz = 80;
  static const sealSpeak = 70;
  static const sealWords = .8;

  /// the pattern must be used right on this many different days
  static const patternDays = 2;

  /// a word counts as known from this mastery level (out of the red band)
  static const knownLevel = 7;

  static const maxTry = 200;

  // ---------------------------------------------------------------- the six stages (plan v10, Dec 2026)
  /// 识 听 法 懂 仿 写
  static const stages = 6;
  static const allStages = (1 << stages) - 1;
  static const maxTries = 999;

  /// the stages an old step covers (a chapter started before plan v10, or written by an older version): 识 once
  /// the words step was done (2), 听 once the shadowing step was reached (3), 法 after the pattern step (4), the rest
  /// only after the quiz (8); the stages are locked in order, so a chapter left at 4–7 goes on at 懂
  static int stagesFromStep(int st) => st >= 8 ? allStages : (st >= 4 ? 7 : (st >= 3 ? 3 : (st >= 2 ? 1 : 0)));

  /// the old step to write for [n] stages passed in a row (never more than [stagesFromStep] gives back)
  static int stepForStages(int n) => switch (n) {
    <= 0 => 0,
    1 => 2,
    2 => 3,
    < stages => 4,
    _ => 8,
  };

  /// the stages passed in chapter [chapterId] (bits)
  static int passedStages(App a, String chapterId) => of(a, chapterId)?.passed ?? 0;

  /// tries per stage
  static List<int> stageTries(App a, String chapterId) => of(a, chapterId)?.a6 ?? List.filled(stages, 0);

  /// a try of stage [k] started
  static void stageTry(App a, String chapterId, int k) {
    a.store.pendingAnswers?.add(() => stageTry(a, chapterId, k));
    final m = of(a, chapterId) ?? LessonMark(d: a.lm.today());
    if (m.st == 0 && m.passed == 0) m.d = a.lm.today();
    m.a6[k] = math.min(maxTries, m.a6[k] + 1);
    _put(a, chapterId, m);
  }

  /// stage [k] passed; [inRow] = the stages passed in a row from the start (skipped ones counted) after it, so the
  /// old step [st] moves on for older versions
  static void stagePassed(App a, String chapterId, int k, {required int inRow}) {
    a.store.pendingAnswers?.add(() => stagePassed(a, chapterId, k, inRow: inRow));
    final m = of(a, chapterId) ?? LessonMark(d: a.lm.today());
    m.s6 |= 1 << k;
    if (!m.finished) m.st = math.max(m.st, math.min(steps - 1, stepForStages(inRow)));
    _put(a, chapterId, m);
  }
  static const maxDay = lessonDayLimit;
  /// the HSK chapters' marks (`note['sl']`); a BCT module's go in `note['slb']` (see [section])
  static Map<String, dynamic> _sl(App a, [String key = 'sl']) =>
      a.note[key] is Map ? Map<String, dynamic>.from(a.note[key] as Map) : {};

  /// where a chapter's mark lives: `sl` for HSK, `slb` for a BCT module (an older version refuses `sl` with other ids)
  static String section(String chapterId) => bctLessonIdFormat.hasMatch(chapterId) ? 'slb' : 'sl';

  static LessonMark? of(App a, String chapterId) => LessonMark.of(_sl(a, section(chapterId))[chapterId]);

  static void _put(App a, String chapterId, LessonMark m) {
    final key = section(chapterId);
    final sl = _sl(a, key)..[chapterId] = m.toJson();
    a.note[key] = sl;
    a.saveNote();
  }

  /// the step a lesson opens on: where it was left (0 for a new one)
  static int resumeStep(App a, String chapterId) {
    final m = of(a, chapterId);
    if (m == null || m.finished) return 0;
    return m.st;
  }

  static bool finished(App a, String chapterId) => of(a, chapterId)?.finished ?? false;
  static bool sealed(App a, String chapterId) => of(a, chapterId)?.ok ?? false;

  /// chapters sealed 好 so far
  static int sealedCount(App a) => _sl(a).values.where((v) => LessonMark.of(v)?.ok ?? false).length;

  /// the learner reached [step] (0–8): kept as the place to come back to. A finished lesson played again keeps its
  /// marks and only remembers the day.
  static void reach(App a, String chapterId, int step) {
    final m = of(a, chapterId) ?? LessonMark(d: a.lm.today());
    if (m.finished) return;
    a.store.pendingAnswers?.add(() => reach(a, chapterId, step));
    if (step == 0 && m.st == 0) m.d = a.lm.today();
    m.st = step.clamp(0, steps - 1);
    _put(a, chapterId, m);
  }

  static void saveTry(App a, String chapterId, String text) {
    final t = text.trim();
    if (t.isEmpty) return;
    a.store.pendingAnswers?.add(() => saveTry(a, chapterId, t));
    final m = of(a, chapterId) ?? LessonMark(d: a.lm.today());
    m.tryText = t.length > maxTry ? t.substring(0, maxTry) : t;
    _put(a, chapterId, m);
  }

  /// step 8 done: the lesson counts (the next chapter opens), the revisit is planned
  static void finish(App a, String chapterId, {required int quizPct, required int speakAvg}) {
    final m = of(a, chapterId) ?? LessonMark(d: a.lm.today());
    final today = a.lm.today();
    a.store.pendingAnswers?.add(() => finish(a, chapterId, quizPct: quizPct, speakAvg: speakAvg));
    final again = m.finished;
    m.st = steps;
    m.q = math.max(m.q, quizPct.clamp(0, 100));
    m.sp = math.max(m.sp, speakAvg.clamp(0, 100));
    // a BCT module has no revisit and no seal (modules keep no seal)
    if (section(chapterId) == 'sl' && !m.ok && (!again || m.rv == null)) m.rv = today + revisitAfter;
    _put(a, chapterId, m);
    SyllabusEngine.clearCache();
    a.changed();
  }

  /// whether the revisit of this chapter is due today
  static bool revisitDue(App a, String chapterId) {
    final m = of(a, chapterId);
    return m != null && m.finished && !m.ok && m.rv != null && m.rv! <= a.lm.today();
  }

  /// the chapter whose revisit is due (the one waiting longest), or null
  static String? dueRevisit(App a) {
    String? best;
    var bestDay = maxDay;
    _sl(a).forEach((id, v) {
      final m = LessonMark.of(v);
      if (m == null || !m.finished || m.ok || m.rv == null || m.rv! > a.lm.today()) return;
      if (m.rv! < bestDay) {
        bestDay = m.rv!;
        best = id;
      }
    });
    return best;
  }

  /// the revisit ended: its quiz and its unaided role are kept; sealed 好 when every rule of the doc's 5.1A holds,
  /// else it comes back [revisitRetry] days later (the chapter is never locked)
  static bool revisitDone(App a, SyllabusChapter ch, {required int quizPct, required int speakAvg, String? patternId}) {
    a.store.pendingAnswers?.add(() => revisitDone(a, ch, quizPct: quizPct, speakAvg: speakAvg, patternId: patternId));
    final m = of(a, ch.id) ?? LessonMark(st: steps, d: a.lm.today());
    m.rq = math.max(m.rq, quizPct.clamp(0, 100));
    // the role played without help at the revisit is the speaking that counts for the seal
    m.sp = math.max(m.sp, speakAvg.clamp(0, 100));
    m.ok = m.ok || canSeal(a, ch, m, patternId: patternId, revisitQuiz: quizPct, revisitSpeak: speakAvg);
    m.rv = m.ok ? null : a.lm.today() + revisitRetry;
    _put(a, ch.id, m);
    a.changed();
    return m.ok;
  }

  /// seal 好 (docs/bab-hidup.md, the doc's 5.1A §4): lesson quiz ≥ 80 %, this revisit's quiz ≥ 80 %, the unaided role
  /// ≥ 70, ≥ 80 % of the core words known (level ≥ 7), each word met new in this lesson passed recall and sound on a
  /// later day, and the pattern used right on two days
  static bool canSeal(App a, SyllabusChapter ch, LessonMark m,
      {String? patternId, required int revisitQuiz, required int revisitSpeak}) {
    if (m.q < sealQuiz || revisitQuiz < sealQuiz || revisitSpeak < sealSpeak) return false;
    if (patternId != null && !patternDone(a, patternId)) return false;
    return wordsReady(a, ch, m.d);
  }

  /// the word rule of the seal
  static bool wordsReady(App a, SyllabusChapter ch, int lessonDay) {
    final lm = a.lm;
    final core = ch.pillarWords;
    if (core.isEmpty) return true;
    var known = 0;
    for (final w in core) {
      final e = lm.mem[w.id];
      if (lm.levelOf(e) >= knownLevel) known++;
      // met new in (or after) the lesson: recall and sound must have passed on a later day
      if (e != null && lm.dayOf(e.i) >= lessonDay) {
        bool later(List<double>? se) => se != null && se.length > 3 && lm.dayOf(se[2]) > lessonDay && se[3] > 1;
        if (!later(e.f) || !later(e.s)) return false;
      }
    }
    return known / core.length >= sealWords;
  }

  // ---------------------------------------------------------------- the pattern's days (note['sp'])
  static Map<String, dynamic> _sp(App a) => a.note['sp'] is Map ? Map<String, dynamic>.from(a.note['sp'] as Map) : {};

  static List<int> patternDaysOf(App a, String gid) {
    final v = _sp(a)[gid];
    return v is List ? [for (final x in v) if (x is num) x.toInt()] : const [];
  }

  /// the pattern was used right today (kept: the last two different days)
  static void patternUsed(App a, String gid) {
    a.store.pendingAnswers?.add(() => patternUsed(a, gid));
    final today = a.lm.today();
    final days = {...patternDaysOf(a, gid), today}.toList()..sort();
    final sp = _sp(a)..[gid] = days.length > patternDays ? days.sublist(days.length - patternDays) : days;
    a.note['sp'] = sp;
    a.saveNote();
  }

  static bool patternDone(App a, String gid) => patternDaysOf(a, gid).toSet().length >= patternDays;

  // ---------------------------------------------------------------- backups (backup.dart)
  /// only known chapters with checked values; null when nothing is left
  static Map<String, dynamic>? clean(Object? raw, {bool bct = false}) {
    if (raw is! Map) return null;
    final ids = bct ? bctLessonIdFormat : lessonId;
    final out = <String, dynamic>{};
    for (final e in raw.entries) {
      final id = '${e.key}';
      if (!ids.hasMatch(id)) continue;
      final m = LessonMark.of(e.value);
      if (m != null) out[id] = m.toJson();
    }
    return out.isEmpty ? null : out;
  }

  /// two phones' lessons: the furthest step, the best scores, sealed on either, the newest try (by lesson day)
  static Map<String, dynamic>? merge(Object? cur, Object? inc, {bool bct = false}) {
    final a = clean(cur, bct: bct), b = clean(inc, bct: bct);
    if (a == null) return b;
    if (b == null) return a;
    final out = <String, dynamic>{...a};
    b.forEach((id, v) {
      final y = LessonMark.of(v)!;
      final x = LessonMark.of(a[id]);
      if (x == null) {
        out[id] = y.toJson();
        return;
      }
      final newer = y.d > x.d ? y : x;
      final ok = x.ok || y.ok;
      out[id] = LessonMark(
        st: math.max(x.st, y.st),
        d: math.max(x.d, y.d),
        rv: ok ? null : (x.rv == null ? y.rv : (y.rv == null ? x.rv : math.max(x.rv!, y.rv!))),
        sp: math.max(x.sp, y.sp),
        q: math.max(x.q, y.q),
        rq: math.max(x.rq, y.rq),
        tryText: newer.tryText.isNotEmpty ? newer.tryText : (x.tryText.isNotEmpty ? x.tryText : y.tryText),
        ok: ok,
        // a field missing on one side (an older version wrote it) is no news, never "not passed"
        s6: x.s6 | y.s6,
        a6: [for (var k = 0; k < stages; k++) math.max(x.a6[k], y.a6[k])],
      ).toJson();
    });
    return out;
  }

  /// the pattern days: known ids, at most the last two days each
  static Map<String, dynamic>? cleanPatterns(Object? raw) {
    if (raw is! Map) return null;
    final out = <String, dynamic>{};
    for (final e in raw.entries) {
      final id = '${e.key}';
      if (!patternIdFormat.hasMatch(id) || e.value is! List) continue;
      final days = {
        for (final x in e.value as List)
          if (x is num && x.isFinite && x >= 0 && x < maxDay) x.toInt(),
      }.toList()
        ..sort();
      if (days.isNotEmpty) out[id] = days.length > patternDays ? days.sublist(days.length - patternDays) : days;
    }
    return out.isEmpty ? null : out;
  }

  static Map<String, dynamic>? mergePatterns(Object? cur, Object? inc) {
    final a = cleanPatterns(cur), b = cleanPatterns(inc);
    if (a == null) return b;
    if (b == null) return a;
    final out = <String, dynamic>{...a};
    b.forEach((id, v) => out[id] = [...?(a[id] as List?), ...v as List]);
    return cleanPatterns(out);
  }

  /// sets what a restore brings (null = the backup said nothing: this phone's stay)
  static void restore(App a, Object? sl, Object? sp, {Object? slb, bool merge = false}) {
    if (sl != null) {
      final v = merge ? LessonMarks.merge(a.note['sl'], sl) : clean(sl);
      if (v == null) {
        a.note.remove('sl');
      } else {
        a.note['sl'] = v;
      }
    }
    // the BCT modules' lessons (plan v10); a backup without them (an older version) leaves this phone's alone
    if (slb != null) {
      final v = merge ? LessonMarks.merge(a.note['slb'], slb, bct: true) : clean(slb, bct: true);
      if (v == null) {
        a.note.remove('slb');
      } else {
        a.note['slb'] = v;
      }
    }
    if (sp != null) {
      final v = merge ? mergePatterns(a.note['sp'], sp) : cleanPatterns(sp);
      if (v == null) {
        a.note.remove('sp');
      } else {
        a.note['sp'] = v;
      }
    }
    if (sl != null || sp != null || slb != null) a.saveNote();
  }
}
