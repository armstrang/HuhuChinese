/// Laoshi Huhu's way of working (Dec 2026, Josh: "pusat kepintaran"): find what goes wrong in the learner's own
/// answers, show the proof, put one practice together, look whether it helped, change the way when it did not.
///
/// Everything comes from the answer log on the phone; nothing is guessed: too few answers = no finding. What was tried
/// and how it went is kept in `note['lh']['tr']` (a few numbers per finding, this phone only).
library;

import 'dart:math' as math;

import '../data/pinyin.dart';
import '../data/words.dart';
import '../engine/learn.dart' show LM;
import '../engine/model.dart' show Item, LogE;
import 'app.dart';
import 'laoshi.dart';
import 'laoshi_counsel.dart';
import 'lesson.dart' show LessonMarks;
import 'runner.dart' show Pending, Run;
import 'syllabus.dart';

/// what a wrong answer had in common with the right one
enum CoachCause {
  tone, // the same syllables, another tone
  initial, // another first sound
  finale, // another ending
  shape; // characters that look alike or share one

  static CoachCause? of(String s) => values.where((c) => c.name == s).firstOrNull;
  bool get sound => this != shape;
}

/// two words the learner mixes up: [a] was asked, [b] was picked, [n] times
class CoachPair {
  final Word a, b;
  final int n;
  const CoachPair(this.a, this.b, this.n);
}

/// one finding with its proof
class CoachCase {
  final CoachCause cause;

  /// the wrong answers of the last [days] days: [total] of them, [counts] by what they had in common
  final int days, total;
  final Map<CoachCause, int> counts;
  final List<CoachPair> pairs;

  /// 0 or 1: the way it is practised (the other one after two rounds that did not help)
  final int way;
  const CoachCase({
    required this.cause,
    required this.days,
    required this.total,
    required this.counts,
    required this.pairs,
    required this.way,
  });
  int get n => counts[cause] ?? 0;
}

/// how one finding went: the answers on its words before the first round, then each round
class CoachTrack {
  final CoachCause cause;
  final int start;
  int way;
  final (int, int) before; // right, asked
  final List<(int, int, int)> rounds; // day, right, asked
  CoachTrack(this.cause, this.start, this.way, this.before, this.rounds);

  static int? pct((int, int) x) => x.$2 == 0 ? null : (x.$1 * 100 / x.$2).round();

  /// the last two rounds together
  (int, int) get now {
    var r = 0, n = 0;
    for (final x in rounds.skip(math.max(0, rounds.length - 2))) {
      r += x.$2;
      n += x.$3;
    }
    return (r, n);
  }

  List<Object> toJson() => [
    cause.name,
    start,
    way,
    before.$1,
    before.$2,
    for (final r in rounds.skip(math.max(0, rounds.length - 4))) ...[r.$1, r.$2, r.$3],
  ];

  static CoachTrack? fromJson(Object? o) {
    if (o is! List || o.length < 5) return null;
    final c = CoachCause.of('${o[0]}');
    final v = [for (final x in o.skip(1)) x is num ? x.toInt() : null];
    if (c == null || v.contains(null)) return null;
    return CoachTrack(c, v[0]!, v[1]!.clamp(0, 1), (v[2]!, v[3]!), [
      for (var i = 4; i + 2 < v.length; i += 3) (v[i]!, v[i + 1]!, v[i + 2]!),
    ]);
  }
}

enum CoachPartKind { cause, due, easy, lesson, step }

/// one part of today's practice
class CoachPart {
  final CoachPartKind kind;
  final int minutes;
  final List<Item> items; // asked in the one round ([lesson] and [step] open after it)
  final int words;
  final bool soon; // due: none are due yet, these come first tomorrow
  final int heavyDay; // due: a full day ahead (index into the week), -1 = none
  final int heavyN;
  final LaoshiStep? step;
  const CoachPart(
    this.kind,
    this.minutes, {
    this.items = const [],
    this.words = 0,
    this.soon = false,
    this.heavyDay = -1,
    this.heavyN = 0,
    this.step,
  });
}

class CoachPlan {
  final List<CoachPart> parts;
  final bool light; // tired, back after a break, or calm days agreed on: only words still known
  const CoachPlan(this.parts, {this.light = false});
  int get minutes => parts.fold(0, (a, p) => a + p.minutes);
  List<Item> get items => [for (final p in parts) ...p.items];
  CoachPart? get after => parts.where((p) => p.items.isEmpty).firstOrNull;
}

/// what the end of a round says
class CoachResult {
  final CoachCause? cause;
  final List<CoachPair> pairs;
  final (int, int) before, today;

  /// better: today beats before; solved: two rounds on two days ≥ 80 %; changed: it did not help, another way next time
  final bool better, solved, changed;
  final int due, dueRight;
  final Word? missed;
  final CoachPart? after;
  final int minutes;
  const CoachResult({
    this.cause,
    this.pairs = const [],
    this.before = (0, 0),
    this.today = (0, 0),
    this.better = false,
    this.solved = false,
    this.changed = false,
    this.due = 0,
    this.dueRight = 0,
    this.missed,
    this.after,
    this.minutes = 0,
  });
}

/// carried by a round started here ([Run.coach])
class CoachRun {
  final CoachCase? found;
  final CoachPlan plan;

  /// when it began (minutes, as in the log): answers before it are the "before"
  final int at;
  CoachResult? result;
  CoachRun(this.found, this.plan, this.at);
}

class LaoshiCoach {
  LaoshiCoach._();

  // ---------------------------------------------------------------- the notes
  static Map<String, dynamic> _lh(App a) {
    final raw = a.note['lh'];
    return raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{};
  }

  /// the notes are not "progress" to [App.memo]: what is kept from them carries their state in its key
  static int _sig(App a) => '${a.note['lh']}'.hashCode;

  static void _save(App a, Map<String, dynamic> m) {
    a.note['lh'] = m;
    a.saveNote();
  }

  static Map<String, int> _days(App a, String key) {
    final m = _lh(a)[key];
    return m is Map
        ? {
            for (final e in m.entries)
              if (e.value is num) '${e.key}': (e.value as num).toInt(),
          }
        : <String, int>{};
  }

  static List<CoachTrack> tracks(App a) {
    final l = _lh(a)['tr'];
    return l is List ? [for (final x in l) ?CoachTrack.fromJson(x)] : [];
  }

  static void _saveTracks(App a, List<CoachTrack> l, {CoachCause? solved}) {
    final m = _lh(a);
    m['tr'] = [for (final t in l.skip(math.max(0, l.length - 4))) t.toJson()];
    if (solved != null) m['ok'] = {..._days(a, 'ok'), solved.name: a.lm.today()};
    _save(a, m);
  }

  /// "not my problem": the finding rests for two weeks, the next one comes up
  static void dismiss(App a, CoachCause c) {
    final m = _lh(a);
    m['no'] = {..._days(a, 'no'), c.name: a.lm.today()};
    _save(a, m);
    a.changed();
  }

  /// the minutes picked last
  static int minutesOf(App a) {
    final m = _lh(a)['mn'];
    return minuteChoices.contains(m) ? m as int : 10;
  }

  static void setMinutes(App a, int m) {
    _save(a, _lh(a)..['mn'] = m);
    a.changed();
  }

  // ---------------------------------------------------------------- the finding
  static final _initRe = RegExp(r'^(zh|ch|sh|[bpmfdtnlgkhjqxrzcsyw])');
  static String _init(String s) => _initRe.firstMatch(s)?.group(1) ?? '';

  /// what [wrong] had in common with [right] (null: neither sound nor shape)
  static CoachCause? causeOf(Word right, Word wrong) {
    if (right.h == wrong.h) return null;
    if (right.s.isNotEmpty && right.s.length == wrong.s.length) {
      var tones = 0, inits = 0, finals = 0, other = 0;
      for (var i = 0; i < right.s.length; i++) {
        final a = right.s[i].toLowerCase(), b = wrong.s[i].toLowerCase();
        final ba = bareSyl(a), bb = bareSyl(b);
        if (ba == bb) {
          if (tone(a) != tone(b)) tones++;
          continue;
        }
        final ia = _init(ba), ib = _init(bb);
        final fa = ba.substring(ia.length), fb = bb.substring(ib.length);
        if (ia != ib && fa == fb) {
          inits++;
        } else if (ia == ib && fa != fb) {
          finals++;
        } else {
          other++;
        }
      }
      if (other == 0) {
        if (inits + finals == 0 && tones > 0) return CoachCause.tone;
        if (inits > 0 && finals == 0) return CoachCause.initial;
        if (finals > 0 && inits == 0) return CoachCause.finale;
      }
    }
    final shared = right.h.runes.toSet().intersection(wrong.h.runes.toSet());
    return shared.isNotEmpty ? CoachCause.shape : null;
  }

  static bool _open(App a, Word? w) => w != null && (a.band || w.l <= 6);

  /// the finding that stands today, or null: too few wrong answers, or none with a pattern
  static CoachCase? find(App a) => a.memo('coachCase${_sig(a)}', () => _find(a));

  static CoachCase? _find(App a) {
    final lm = a.lm, today = lm.today();
    final no = _days(a, 'no'), ok = _days(a, 'ok');
    bool rests(CoachCause c) => today - (no[c.name] ?? -99) < 14 || today - (ok[c.name] ?? -99) < 7;
    final miss = <(int, CoachCause?, Word?, Word?)>[];
    for (final e in _log(lm)) {
      final day = lm.dayOf(e.t);
      if (today - day > 30) break;
      if (e.f & 16 != 0 || e.g > 1) continue;
      final w = lm.idx[e.id];
      if (!_open(a, w)) continue;
      final x = e.x == null ? null : lm.idx[e.x!];
      // the tone question has no other word: a wrong tone is a wrong tone
      miss.add((
        day,
        _open(a, x) ? causeOf(w!, x!) : (e.q == 's' ? CoachCause.tone : null),
        w,
        _open(a, x) ? x : null,
      ));
    }
    for (final days in const [7, 14, 30]) {
      final now = miss.where((m) => today - m.$1 < days).toList();
      if (now.length < 5) continue;
      final counts = <CoachCause, int>{};
      final pairs = <CoachCause, Map<String, (Word, Word, int)>>{};
      for (final (_, c, w, x) in now) {
        if (c == null) continue;
        counts[c] = (counts[c] ?? 0) + 1;
        if (w == null || x == null) continue;
        final m = pairs[c] ??= {};
        final key = '${w.id}|${x.id}', back = '${x.id}|${w.id}';
        final k = m.containsKey(back) ? back : key;
        final o = m[k];
        m[k] = o == null ? (w, x, 1) : (o.$1, o.$2, o.$3 + 1);
      }
      final order = counts.keys.where((c) => counts[c]! >= 2 && !rests(c) && (pairs[c]?.isNotEmpty ?? false)).toList()
        ..sort((x, y) => counts[y]!.compareTo(counts[x]!));
      if (order.isEmpty) continue;
      final c = order.first;
      final ps = [for (final v in pairs[c]!.values) CoachPair(v.$1, v.$2, v.$3)]..sort((x, y) => y.n.compareTo(x.n));
      return CoachCase(
        cause: c,
        days: days,
        total: now.length,
        counts: counts,
        pairs: ps.take(3).toList(),
        way: tracks(a).where((t) => t.cause == c).lastOrNull?.way ?? 0,
      );
    }
    return null;
  }

  /// the log, newest first
  static Iterable<LogE> _log(LM lm) sync* {
    for (final l in [lm.logR, lm.logA]) {
      for (var i = l.length - 1; i >= 0; i--) {
        yield l[i];
      }
    }
  }

  /// answers of the last 30 days on [ids] in the questions this cause is about: right, asked (ten at most)
  static (int, int) _before(App a, CoachCause c, Set<String> ids, int until) {
    final lm = a.lm, today = lm.today();
    final qs = c.sound ? const {'l', 's'} : const {'m', 'f', 'c', 't'};
    var r = 0, n = 0;
    for (final e in _log(lm)) {
      if (n >= 10 || today - lm.dayOf(e.t) > 30) break;
      if (e.t >= until || e.f & 16 != 0 || !ids.contains(e.id) || !qs.contains(e.q)) continue;
      n++;
      if (e.g > 1) r++;
    }
    return (r, n);
  }

  // ---------------------------------------------------------------- today's practice
  static const minuteChoices = [5, 10, 20];

  /// a rest day for the head: tired today, two days or more away, or calm days agreed on
  static bool light(App a) {
    if (LaoshiEngine.energyOf(a) == LaoshiEnergy.tired) return true;
    if (LaoshiCounsel.activePact(a)?.kind == CounselPactKind.recovery) return true;
    final sl = a.lm.sinceLast();
    return !a.isNewbie() && sl != null && sl.gap >= 2 && LaoshiEngine.energyOf(a) != LaoshiEnergy.fresh;
  }

  static CoachPlan plan(App a, LaoshiSnapshot snap, int minutes) =>
      a.memo('coachPlan$minutes:${_sig(a)}', () => _plan(a, snap, minutes));

  static CoachPlan _plan(App a, LaoshiSnapshot snap, int minutes) {
    final lm = a.lm;
    // a question and reading what follows it
    final sec = (lm.pace().rev + 3).clamp(7.0, 24.0);
    int mins(int n) => math.max(1, (n * sec / 60).round());
    if (light(a)) {
      final easy = <(double, Word)>[];
      lm.mem.forEach((id, e) {
        final w = lm.idx[id];
        if (!_open(a, w)) return;
        final r = lm.rNow(id);
        if (r >= .85) easy.add((r, w!));
      });
      // still known, but the nearest to fading of them: easy, and not wasted
      easy.sort((x, y) => x.$1.compareTo(y.$1));
      final ws = [for (final x in easy.take(5)) x.$2];
      if (ws.length >= 3) {
        return CoachPlan([
          CoachPart(CoachPartKind.easy, 3, items: [for (final w in lm.spread(ws)) Item.q(w, 'm')], words: ws.length),
        ], light: true);
      }
    }
    final parts = <CoachPart>[];
    final used = <String>{};
    final found = find(a);
    if (found != null) {
      final way = found.way;
      final q = found.cause.sound ? (way == 0 && a.ttsOK ? 'l' : 's') : (way == 0 ? 'm' : 'f');
      final ws = <Word>[];
      for (final p in found.pairs) {
        for (final w in [p.a, p.b]) {
          if (used.add(w.id)) ws.add(w);
        }
      }
      if (minutes <= 5 && ws.length > 4) {
        for (final w in ws.sublist(4)) {
          used.remove(w.id);
        }
        ws.length = 4;
      }
      parts.add(
        CoachPart(CoachPartKind.cause, mins(ws.length), items: [for (final w in lm.spread(ws)) Item.q(w, q)], words: ws.length),
      );
    }
    // the chapter's lesson, or what was agreed in Tanya Laoshi, closes a practice of ten minutes or more
    CoachPart? last;
    if (minutes >= 10) {
      final pact = LaoshiCounsel.activePact(a)?.kind;
      final want = switch (pact) {
        CounselPactKind.grammar => 'hsk_gram',
        CounselPactKind.speakCulture => 'hsk_talk',
        CounselPactKind.examSprint => 'hsk_exam_pact',
        CounselPactKind.toneEar => 'hsk_ear',
        _ => null,
      };
      final step = want == null ? null : snap.steps.where((s) => s.id == want).firstOrNull;
      final ch = SyllabusEngine.activeSnapshot(a).hskChapter;
      if (step != null) {
        last = CoachPart(CoachPartKind.step, step.minutes, step: step);
      } else if (!a.bctMode && ch != null && !LessonMarks.finished(a, ch.id)) {
        last = CoachPart(CoachPartKind.lesson, minutes >= 20 ? 6 : 4);
      }
    }
    final left = math.max(2, minutes - parts.fold(0, (x, p) => x + p.minutes) - (last?.minutes ?? 0));
    final n = math.max(4, (left * 60 / sec).floor());
    final write = LaoshiCounsel.activePact(a)?.kind == CounselPactKind.hanziWrite;
    final soon = <(double, Word)>[];
    var due = 0;
    lm.mem.forEach((id, e) {
      final w = lm.idx[id];
      if (!_open(a, w) || used.contains(id)) return;
      if (lm.rEff(id, e, lm.now()) < lm.dr()) {
        due++;
        soon.add((lm.rNow(id) - 9, w!));
      } else {
        final d = lm.nextDue(id);
        if (d != null && d <= math.max(2, snap.cliffDay)) soon.add((d, w!));
      }
    });
    soon.sort((x, y) => x.$1.compareTo(y.$1));
    final ws = [for (final x in soon.take(n)) x.$2];
    if (ws.isNotEmpty) {
      final heavy = due < ws.length && snap.cliffDay > 0;
      parts.add(
        CoachPart(
          CoachPartKind.due,
          mins(ws.length),
          items: [for (final w in lm.spread(ws)) Item.q(w, write ? 'f' : lm.pickType(w))],
          words: ws.length,
          soon: due == 0,
          heavyDay: heavy ? snap.cliffDay : -1,
          heavyN: heavy ? snap.cliffCount : 0,
        ),
      );
    }
    if (last != null) parts.add(last);
    return CoachPlan(parts);
  }

  /// starts the round (one round for all its questions); false when there is nothing to ask
  static bool start(App a, CoachPlan plan) {
    final items = plan.items;
    if (items.isEmpty) return false;
    a.setStudy('hsk');
    a.mockMode = false;
    a.runner.reset();
    final found = plan.parts.any((p) => p.kind == CoachPartKind.cause) ? find(a) : null;
    // fresh items: a plan opened twice must not show answered questions
    a.runner.pending = Pending('quiz', [for (final it in items) Item.q(it.d, it.q!)], coach: CoachRun(found, plan, a.lm.now()));
    a.go('quiz');
    return true;
  }

  /// only the words of the finding (from its proof)
  static bool startCause(App a) {
    final found = find(a);
    if (found == null) return false;
    final p = _plan(a, LaoshiEngine.compute(a, bctMode: false), 10).parts.where((x) => x.kind == CoachPartKind.cause).firstOrNull;
    return p != null && start(a, CoachPlan([p]));
  }

  // ---------------------------------------------------------------- did it help?
  static CoachResult finish(App a, Run r) {
    final c = r.coach!;
    if (c.result case final done?) return done;
    final found = c.found;
    final ids = {if (found != null) for (final p in found.pairs) ...[p.a.id, p.b.id]};
    var right = 0, asked = 0, due = 0, dueRight = 0;
    Word? missed;
    final seen = <String>{};
    for (final it in r.items) {
      // the first answer on each word is the honest one
      if (!it.done || it.ok == null || !seen.add(it.d.id)) continue;
      if (ids.contains(it.d.id)) {
        asked++;
        if (it.ok!) right++;
      } else {
        due++;
        if (it.ok!) {
          dueRight++;
        } else {
          missed ??= it.d;
        }
      }
    }
    var before = (0, 0);
    var solved = false, changed = false;
    if (found != null && asked > 0) {
      final all = tracks(a);
      var t = all.where((x) => x.cause == found.cause).lastOrNull;
      final today = a.lm.today();
      // a finding that came back after more than three weeks starts a new record
      if (t == null || today - (t.rounds.lastOrNull?.$1 ?? t.start) > 21) {
        t = CoachTrack(found.cause, today, found.way, _before(a, found.cause, ids, c.at), []);
        all.add(t);
      }
      before = t.rounds.isEmpty ? t.before : t.now;
      t.rounds.add((today, right, asked));
      final now = t.now;
      final days = {for (final x in t.rounds.skip(math.max(0, t.rounds.length - 2))) x.$1};
      if (days.length >= 2 && now.$2 >= 4) {
        final p = CoachTrack.pct(now)!, b = CoachTrack.pct(t.before);
        if (p >= 80) {
          solved = true;
        } else if (b != null && p <= b + 5) {
          t.way = 1 - t.way;
          changed = true;
        }
      }
      _saveTracks(a, all, solved: solved ? found.cause : null);
    }
    final pb = CoachTrack.pct(before), pn = CoachTrack.pct((right, asked));
    return c.result = CoachResult(
      cause: asked > 0 ? found?.cause : null,
      pairs: found?.pairs ?? const [],
      before: before,
      today: (right, asked),
      better: pn != null && (pb == null ? pn >= 60 : pn > pb),
      solved: solved,
      changed: changed,
      due: due,
      dueRight: dueRight,
      missed: missed,
      after: c.plan.after,
      minutes: math.max(1, ((r.t1 ?? DateTime.now().millisecondsSinceEpoch) - r.t0) ~/ 60000),
    );
  }

  /// the last piece of advice that has a before and an after
  static CoachTrack? lastResult(App a) =>
      tracks(a).where((t) => t.before.$2 >= 2 && t.rounds.isNotEmpty && t.now.$2 >= 2).lastOrNull;

  // ---------------------------------------------------------------- questions answered from the learner's own numbers
  /// ready for the HSK exam? The level, the days left (null: no date), the three skills in % of the level's words
  static ({int level, int? days, int read, int write, int listen}) ready(App a) {
    final lm = a.lm, g = lm.goal;
    final gl = g?['lv'];
    final exam = g?['t'] == 'exam';
    final r = lm.realm();
    final l = (exam && gl is num ? gl.toInt() : (r < 1 ? lm.baseLevel() : lm.realmLevel(r))).clamp(1, a.band ? 9 : 6);
    final date = g?['date'] as String?;
    final sk = lm.skillReady(l);
    return (
      level: l,
      days: exam && date != null && date.isNotEmpty ? lm.daysTo(date) : null,
      read: sk['m'] ?? 0,
      write: sk['f'] ?? 0,
      listen: sk['s'] ?? 0,
    );
  }

  /// why do I forget? Words still known now, words waiting past their day, new words of the last seven days
  static ({int known, int late, int fresh, int words}) forget(App a) {
    final lm = a.lm;
    var sum = 0.0, n = 0, late = 0;
    lm.mem.forEach((id, e) {
      if (!_open(a, lm.idx[id])) return;
      n++;
      sum += lm.rNow(id);
      if (lm.rEff(id, e, lm.now()) < lm.dr()) late++;
    });
    final first = <String>{};
    final old = <String>{};
    for (final e in _log(lm)) {
      (lm.today() - lm.dayOf(e.t) < 7 ? first : old).add(e.id);
    }
    return (known: n == 0 ? 0 : (sum * 100 / n).round(), late: late, fresh: first.difference(old).length, words: n);
  }

  /// what five minutes a day hold: questions in five minutes, questions the next seven days ask for on average
  static ({int fits, int needs}) five(App a, LaoshiSnapshot snap) {
    final sec = (a.lm.pace().rev + 3).clamp(7.0, 24.0);
    final f = snap.forecast7;
    final sum = f.fold<int>(0, (x, y) => x + y);
    return (fits: (300 / sec).floor(), needs: f.isEmpty ? 0 : (sum / f.length).ceil());
  }
}
