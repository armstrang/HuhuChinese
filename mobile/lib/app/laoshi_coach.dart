/// Huhu Laoshi's way of working (Dec 2026, Josh: "pusat kepintaran"): find what goes wrong in the learner's own
/// answers, show the proof, put one practice together, look whether it helped, change the way when it did not.
///
/// One brain for every piece of advice (23 Dec 2026, Josh: "kepintaran untuk rekomendasi"): [LaoshiCoach.plan] weighs
/// what the app knows (mistakes in the log, the simulations, the grammar points, the lessons' missed questions and the
/// lines said under 80, a revisit due, the words due, the exam's date) and keeps at most three parts, the heaviest
/// first, each with its reason. Laoshi's page, the realm sheet and the look back read the same list; Home's Today card
/// takes its revisit and its missed questions from the same two places.
///
/// Everything comes from the answer log on the phone; nothing is guessed: too few answers = no finding. What was tried
/// and how it went is kept in `note['lh']['tr']` (a few numbers per finding, this phone only).
library;

import 'dart:math' as math;

import '../data/bct.dart';
import '../data/pinyin.dart';
import '../data/words.dart';
import '../engine/learn.dart' show LM;
import '../engine/model.dart' show Item, LogE;
import 'app.dart';
import 'bct_engine.dart';
import 'laoshi.dart';
import 'grammar.dart' show GPoint;
import 'laoshi_counsel.dart';
import 'lesson.dart' show LessonMarks, ReviewQueue;
import 'native.dart' show Native;
import 'runner.dart' show Pending, Run;
import 'syllabus.dart';
import 'weak.dart';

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

enum CoachPartKind {
  cause, // two words mixed up
  weak, // a kind of question weak in the simulations
  due,
  easy,
  gram, // a grammar point that keeps going wrong
  revisit, // a chapter's 回 is due
  missed, // questions missed in a lesson, lines said under 80
  lesson,
  step, // agreed on in Tanya Laoshi
}

/// a grammar point that keeps going wrong: [wrong] of [asked] answers so far
class CoachGram {
  final GPoint p;
  final int wrong, asked;
  const CoachGram(this.p, this.wrong, this.asked);

  /// what stands for it in a row: its word when it is a short one, else 法
  String get han {
    final k = p.keys.isEmpty ? '' : p.keys.first;
    return k.isNotEmpty && k.length <= 2 ? k : '法';
  }
}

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
  final CoachCase? found; // cause: the pairs
  final Weak? weak;
  final CoachGram? gram;
  final String chapter; // revisit, missed: whose
  final int lines; // missed: how many of [words] are lines to say

  /// how much it matters today; the plan is in this order
  final double weight;
  const CoachPart(
    this.kind,
    this.minutes, {
    this.items = const [],
    this.words = 0,
    this.soon = false,
    this.heavyDay = -1,
    this.heavyN = 0,
    this.step,
    this.found,
    this.weak,
    this.gram,
    this.chapter = '',
    this.lines = 0,
    this.weight = 0,
  });

  /// its questions, asked in the round (the others open a page of their own)
  bool get asks => items.isNotEmpty;
}

class CoachPlan {
  final List<CoachPart> parts;
  final bool light; // tired, back after a break, or calm days agreed on: only words still known
  const CoachPlan(this.parts, {this.light = false});
  int get minutes => parts.fold(0, (a, p) => a + p.minutes);
  List<Item> get items => [for (final p in parts) ...p.items];
  CoachPart? get after => parts.where((p) => !p.asks).firstOrNull;
}

/// what the end of a round says
class CoachResult {
  final CoachCause? cause;
  final List<CoachPair> pairs;
  final (int, int) before, today;

  /// better: today beats before; solved: two rounds on two days ≥ 80 %; changed: it did not help, another way next time
  final bool solved, changed;
  int? get _pb => CoachTrack.pct(before);
  int? get _pn => CoachTrack.pct(today);
  bool get better => _pn != null && (_pb == null ? _pn! >= 60 : _pn! > _pb!);
  bool get worse => _pn != null && _pb != null && _pn! < _pb!;
  bool get strong => _pn != null && _pn! >= 80 && !better && !worse;
  final int due, dueRight;

  /// the weak kind of question practised in it: which, right, asked
  final String? weakQ;
  final (int, int) weak;
  final Word? missed;
  final CoachPart? after;
  final int minutes;
  const CoachResult({
    this.cause,
    this.pairs = const [],
    this.before = (0, 0),
    this.today = (0, 0),
    this.solved = false,
    this.changed = false,
    this.due = 0,
    this.dueRight = 0,
    this.weakQ,
    this.weak = (0, 0),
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

  /// BCT keeps its own notes beside HSK's
  static String _k(String key, bool bct) => bct ? '${key}b' : key;

  static List<CoachTrack> tracks(App a, {bool bct = false}) {
    final l = _lh(a)[_k('tr', bct)];
    return l is List ? [for (final x in l) ?CoachTrack.fromJson(x)] : [];
  }

  static void _saveTracks(App a, List<CoachTrack> l, {CoachCause? solved, bool bct = false}) {
    final m = _lh(a), ok = _k('ok', bct);
    m[_k('tr', bct)] = [for (final t in l.skip(math.max(0, l.length - 4))) t.toJson()];
    if (solved != null) m[ok] = {..._days(a, ok), solved.name: a.lm.today()};
    _save(a, m);
  }

  /// today's practice was done: how many right of how many (null: not yet)
  static (int, int)? doneToday(App a, {bool bct = false}) {
    final d = _lh(a)[_k('dt', bct)];
    if (d is! List || d.length < 3 || d.any((x) => x is! num) || d[0] != a.lm.today()) return null;
    return ((d[1] as num).toInt(), (d[2] as num).toInt());
  }

  static void _markDone(App a, int right, int asked, {bool bct = false}) {
    if (asked == 0) return;
    final was = doneToday(a, bct: bct) ?? (0, 0);
    _save(a, _lh(a)..[_k('dt', bct)] = [a.lm.today(), was.$1 + right, was.$2 + asked]);
  }

  /// the record of a finding's last rounds, or null
  static CoachTrack? trackOf(App a, CoachCause c, {bool bct = false}) =>
      tracks(a, bct: bct).where((t) => t.cause == c && t.rounds.isNotEmpty).lastOrNull;

  /// its round of today is behind the learner: the next one is tomorrow's
  static bool restsToday(App a, CoachCause c, {bool bct = false}) =>
      trackOf(a, c, bct: bct)?.rounds.last.$1 == a.lm.today();

  /// "not my problem": the finding rests for two weeks, the next one comes up
  static void dismiss(App a, CoachCause c, {bool bct = false}) {
    final m = _lh(a), no = _k('no', bct);
    m[no] = {..._days(a, no), c.name: a.lm.today()};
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

  /// a BCT word as the pages show it
  static Word _bctWord(BctW w) => Word(
    l: bctLevel(w.b),
    n: 0,
    u: 1,
    h: w.h,
    p: w.p,
    s: BctEngine.splitSyllables(w),
    z: w.z ?? '',
    zp: w.zp,
  )
    ..m.addAll(w.t)
    ..t.addAll(w.x ?? const {});

  /// wrong answers of the last 30 days: day, word, the picked word, a question about the tones alone
  static List<(int, Word, Word?, bool)> _misses(App a, bool bct) {
    final lm = a.lm, today = lm.today();
    final out = <(int, Word, Word?, bool)>[];
    if (bct) {
      final by = lm.bct?.wordByHanzi ?? const <String, BctW>{};
      for (final e in a.bprog.log.reversed) {
        final day = lm.dayOf(e[0] as num);
        if (today - day > 30) break;
        final w = by[e[1]];
        if (e[3] == 1 || w == null) continue;
        final x = e.length > 4 ? by[e[4]] : null;
        out.add((day, _bctWord(w), x == null ? null : _bctWord(x), e[2] == 's'));
      }
      return out;
    }
    for (final e in _log(lm)) {
      final day = lm.dayOf(e.t);
      if (today - day > 30) break;
      if (e.f & 16 != 0 || e.g > 1) continue;
      final w = lm.idx[e.id];
      if (!_open(a, w)) continue;
      final x = e.x == null ? null : lm.idx[e.x!];
      out.add((day, w!, _open(a, x) ? x : null, e.q == 's'));
    }
    return out;
  }

  /// the finding that stands today, or null: too few wrong answers, or none with a pattern
  static CoachCase? find(App a, {bool bct = false}) => bct && a.lm.bct == null
      ? null
      : a.memo('coachCase$bct${_sig(a)}', () => _find(a, bct));

  static CoachCase? _find(App a, bool bct) {
    final today = a.lm.today();
    final no = _days(a, _k('no', bct)), ok = _days(a, _k('ok', bct));
    bool rests(CoachCause c) => today - (no[c.name] ?? -99) < 14 || today - (ok[c.name] ?? -99) < 7;
    // what was solved or set aside starts from zero: only mistakes made after that day bring it back
    bool old(CoachCause c, int day) => day <= math.max(no[c.name] ?? -99, ok[c.name] ?? -99);
    final miss = <(int, CoachCause?, Word, Word?)>[];
    for (final (day, w, x, toneQ) in _misses(a, bct)) {
      // the tone question has no other word: a wrong tone is a wrong tone
      final c = x != null ? causeOf(w, x) : (toneQ ? CoachCause.tone : null);
      if (c != null && old(c, day)) continue;
      miss.add((day, c, w, x));
    }
    for (final days in const [7, 14, 30]) {
      final now = miss.where((m) => today - m.$1 < days).toList();
      if (now.length < 5) continue;
      final counts = <CoachCause, int>{};
      final pairs = <CoachCause, Map<String, (Word, Word, int)>>{};
      for (final (_, c, w, x) in now) {
        if (c == null) continue;
        counts[c] = (counts[c] ?? 0) + 1;
        if (x == null) continue;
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
        way: tracks(a, bct: bct).where((t) => t.cause == c).lastOrNull?.way ?? 0,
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
  static (int, int) _before(App a, CoachCause c, Set<String> ids, int until, {bool bct = false}) {
    final lm = a.lm, today = lm.today();
    final qs = c.sound ? const {'l', 's'} : const {'m', 'f', 'c', 't'};
    var r = 0, n = 0;
    if (bct) {
      for (final e in a.bprog.log.reversed) {
        if (n >= 10 || today - lm.dayOf(e[0] as num) > 30) break;
        if ((e[0] as num) >= until || !ids.contains(e[1]) || !qs.contains(e[2])) continue;
        n++;
        if (e[3] == 1) r++;
      }
      return (r, n);
    }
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

  /// a day without a full practice: 'exam' = the exam is today, 'rest' = one of the learner's rest days (Home says so
  /// too). null: an ordinary day, or the learner asked for the usual amount
  static String? dayOff(App a, {bool bct = false}) {
    if (LaoshiEngine.energyOf(a) == LaoshiEnergy.fresh) return null;
    if ((bct ? bctExamDays(a) : examDays(a)) == 0) return 'exam';
    return a.lm.isRest(a.lm.today()) ? 'rest' : null;
  }

  /// days to the BCT exam of the book being studied, null without one (or once it is over)
  static int? bctExamDays(App a) {
    final x = a.bctExam;
    if (x == null || x['res'] != null || x['lv'] != (a.bctBook == 'b' ? 102 : 101)) return null;
    final d = a.lm.daysTo(x['date'] as String);
    return d < 0 ? null : d;
  }

  /// the nearer the exam, the more what it asks for counts
  static double _near(int? exam) => exam == null ? 0 : (exam <= 30 ? 40 : (exam <= 90 ? 15 : 0));

  /// a rest day for the head: tired today, two days or more away, or calm days agreed on
  static bool light(App a) {
    if (LaoshiEngine.energyOf(a) == LaoshiEnergy.tired) return true;
    if (dayOff(a) != null) return true;
    if (LaoshiCounsel.activePact(a)?.kind == CounselPactKind.recovery) return true;
    final sl = a.lm.sinceLast();
    return !a.isNewbie() && sl != null && sl.gap >= 2 && LaoshiEngine.energyOf(a) != LaoshiEnergy.fresh;
  }

  static CoachPlan plan(App a, LaoshiSnapshot snap, int minutes) =>
      a.memo('coachPlan$minutes:${_sig(a)}:${_sigOf(a)}', () => _plan(a, snap, minutes));

  /// what the plan reads outside the progress store (the notes, what loads after the first screen)
  static String _sigOf(App a) =>
      '${a.gram != null}|${a.note['wk']}|${LessonMarks.dueRevisit(a)}|${ReviewQueue.dueCount(a, talk: canTalk(a), hear: a.ttsOK, canShow: ReviewQueue.shows)}';

  /// the phone can say lines back (as Home counts them)
  static bool canTalk(App a) => Native.I.isAndroid || a.canListen;

  /// days to the HSK exam the learner set, null without one (or once it is over)
  static int? examDays(App a) {
    final d = ready(a).days;
    return d == null || d < 0 ? null : d;
  }

  /// the grammar point that goes wrong most: half or more of at least four answers, practised in the last 60 days and
  /// not today
  static CoachGram? gramOf(App a) {
    final b = a.gram;
    if (b == null) return null;
    final lm = a.lm;
    CoachGram? best;
    var top = 0.0;
    for (final e in a.gprog.j.entries) {
      final n = a.gprog.n(e.key), wrong = n - (e.value[4]).toInt();
      if (n < 4 || wrong * 2 < n || a.gprog.held(e.key)) continue;
      final ago = lm.today() - lm.dayOf(e.value[2]);
      if (ago < 1 || ago > 60) continue;
      final p = b.byId[e.key];
      if (p == null || p.nh || !p.practisable || (!a.band && p.l > 6)) continue;
      // the share wrong, a little more for more answers behind it
      final v = wrong / n + n.clamp(0, 12) / 100;
      if (v > top) {
        top = v;
        best = CoachGram(p, wrong, n);
      }
    }
    return best;
  }

  /// the kind of question weak in the simulations; it rests once it was practised today (here or in the session)
  static Weak? weakToday(App a) {
    final w = a.simWeak;
    return w == null || w.level > (a.band ? 9 : 6) || a.note['wk'] == a.lm.today() ? null : w;
  }

  static List<Item> _weakItems(App a, Weak w, int n, Set<String> skip) {
    if (w.q == 'l' && !a.ttsOK) return const [];
    // only words the learner has met: of the paper's level first, then of the levels under it
    final pool = <Word>[];
    for (var l = w.level; l >= 1 && pool.length < n; l--) {
      final met = a.by(l).where((d) => a.lm.has(d.id) && !skip.contains(d.id)).toList();
      final left = n - pool.length;
      if (met.length > left) met.sort((x, y) => a.lm.rNow(x.id).compareTo(a.lm.rNow(y.id)));
      pool.addAll(l == w.level ? met : met.take(left));
    }
    return a.lm.quizRound(pool, n, w.q);
  }

  /// the questions on the words of a finding
  static CoachPart _causePart(App a, CoachCase found, int minutes, int Function(int) mins, {double weight = 0}) {
    final way = found.way;
    final q = found.cause.sound ? (way == 0 && a.ttsOK ? 'l' : 's') : (way == 0 ? 'm' : 'f');
    final ws = <Word>[];
    final used = <String>{};
    for (final p in found.pairs) {
      for (final w in [p.a, p.b]) {
        if (used.add(w.id)) ws.add(w);
      }
    }
    if (minutes <= 5 && ws.length > 4) ws.length = 4;
    return CoachPart(
      CoachPartKind.cause,
      mins(ws.length),
      items: [for (final w in a.lm.spread(ws)) Item.q(w, q == 'l' && !a.lm.said(w.h, w.p) ? 's' : q)],
      words: ws.length,
      found: found,
      weight: weight,
    );
  }

  static int _mins(App a, int n) => math.max(1, (n * (a.lm.pace().rev + 3).clamp(7.0, 24.0) / 60).round());

  static CoachPlan _plan(App a, LaoshiSnapshot snap, int minutes) {
    final lm = a.lm;
    // a question and reading what follows it
    final sec = (lm.pace().rev + 3).clamp(7.0, 24.0);
    int mins(int n) => _mins(a, n);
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
      final off = dayOff(a) != null;
      if (off && ws.isEmpty) return const CoachPlan([], light: true);
      if (ws.length >= 3 || off) {
        return CoachPlan([
          CoachPart(CoachPartKind.easy, 3, items: [for (final w in lm.spread(ws)) Item.q(w, 'm')], words: ws.length),
        ], light: true);
      }
    }
    final exam = examDays(a);
    final near = _near(exam);
    final used = <String>{};
    final all = <CoachPart>[];

    final found = find(a);
    // its round of today is done: the pairs come back tomorrow, not twice in one day
    if (found != null && !restsToday(a, found.cause)) {
      final w = 50.0 + math.min(30, 5 * found.n) + 20 * found.n / math.max(1, found.total);
      final part = _causePart(a, found, minutes, mins, weight: w);
      used.addAll([for (final it in part.items) it.d.id]);
      all.add(part);
    }

    final weak = weakToday(a);
    if (weak != null) {
      final items = _weakItems(a, weak, (minutes * 60 * .35 / sec).floor().clamp(5, 20), used);
      if (items.length >= 4) {
        used.addAll([for (final it in items) it.d.id]);
        all.add(
          CoachPart(
            CoachPartKind.weak,
            mins(items.length),
            items: items,
            words: items.length,
            weak: weak,
            weight: 55 + (60 - weak.pct).clamp(0, 40) * .7 + near,
          ),
        );
      }
    }

    // what opens a page of its own: one of them at most, after the questions
    final pages = <CoachPart>[];
    final pact = LaoshiCounsel.activePact(a)?.kind;
    final want = switch (pact) {
      CounselPactKind.grammar => 'hsk_gram',
      CounselPactKind.speakCulture => 'hsk_talk',
      CounselPactKind.examSprint => 'hsk_exam_pact',
      CounselPactKind.toneEar => 'hsk_ear',
      _ => null,
    };
    final step = want == null ? null : snap.steps.where((s) => s.id == want).firstOrNull;
    // agreed on in Tanya Laoshi: it goes before what the numbers say
    if (step != null) pages.add(CoachPart(CoachPartKind.step, step.minutes, step: step, weight: 200));
    if (!a.bctMode) {
      final rv = LessonMarks.dueRevisit(a);
      if (rv != null && rv.startsWith('h')) {
        // Home's Today card asks for it too, and it alone gives the 好 seal
        pages.add(CoachPart(CoachPartKind.revisit, 5, chapter: rv, weight: 90));
      } else {
        final m = _missed(a, bct: false);
        if (m != null) pages.add(m);
      }
      final gram = gramOf(a);
      if (gram != null) {
        pages.add(
          CoachPart(CoachPartKind.gram, 3, gram: gram, weight: 42 + 35 * gram.wrong / gram.asked + near * .4),
        );
      }
      final ch = SyllabusEngine.activeSnapshot(a).hskChapter;
      if (ch != null && !LessonMarks.finished(a, ch.id)) {
        // two weeks before the exam what is known comes before what is new
        final late = exam != null && exam <= 14;
        pages.add(CoachPart(CoachPartKind.lesson, minutes >= 20 ? 6 : 4, weight: late ? 15 : 45));
      }
    }
    pages.sort((x, y) => y.weight.compareTo(x.weight));
    // five minutes are for the questions alone
    if (pages.isNotEmpty && minutes >= 10) all.add(pages.first);

    // words whose time has come always keep a place: without them the rest does not stay
    final soon = <(double, Word)>[];
    var due = 0;
    lm.mem.forEach((id, e) {
      final w = lm.idx[id];
      if (!_open(a, w) || used.contains(id)) return;
      if (lm.rEff(id, e, lm.now()) < lm.dr()) {
        due++;
        soon.add((lm.rNow(id) - 9, w!));
      } else {
        // not yet due: ahead of a full day, but never a word already asked today
        final d = lm.nextDue(id);
        final today = e.w.length > 2 && lm.dayOf(e.w[2]) == lm.today();
        if (d != null && !today && d <= math.max(2, snap.cliffDay)) soon.add((d, w!));
      }
    });
    all.sort((x, y) => y.weight.compareTo(x.weight));
    final slots = minutes <= 5 ? 2 : 3;
    final parts = all.take(soon.isEmpty ? slots : slots - 1).toList();
    if (soon.isNotEmpty) {
      final left = math.max(2, minutes - parts.fold(0, (x, p) => x + p.minutes));
      final n = math.max(4, (left * 60 / sec).floor());
      final write = pact == CounselPactKind.hanziWrite;
      soon.sort((x, y) => x.$1.compareTo(y.$1));
      final ws = [for (final x in soon.take(n)) x.$2];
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
          weight: due == 0 ? 46 : 48 + math.min(30, due * 1.5),
        ),
      );
    }
    // nothing to ask: the page is the practice, however short the time
    if (parts.isEmpty && pages.isNotEmpty) parts.add(pages.first);
    parts.sort((x, y) => y.weight.compareTo(x.weight));
    // the round asks its questions first; the page opens from its end
    return CoachPlan([...parts.where((p) => p.asks), ...parts.where((p) => !p.asks)]);
  }

  /// the round of missed lesson questions that waits, as a part of the advice
  static CoachPart? _missed(App a, {required bool bct}) {
    final id = ReviewQueue.nextChapter(a, talk: canTalk(a), hear: a.ttsOK, canShow: ReviewQueue.shows, bct: bct);
    if (id == null) return null;
    final (n, said) = ReviewQueue.nextRound(a, talk: canTalk(a), hear: a.ttsOK, canShow: ReviewQueue.shows, bct: bct);
    return CoachPart(
      CoachPartKind.missed,
      ReviewQueue.minutes(n),
      chapter: id,
      words: n,
      lines: said,
      weight: 55 + math.min(20, 2.5 * ReviewQueue.dueCount(a, talk: canTalk(a), hear: a.ttsOK, canShow: ReviewQueue.shows, bct: bct)),
    );
  }

  /// the words of the BCT book met so far (a practice of a weak kind never asks others)
  static List<BctW> bctMet(App a) =>
      [for (final w in a.lm.bct?.wordsOf(a.bctBook) ?? const <BctW>[]) if (a.bprog.seen(w.h)) w];

  /// the kind of question weak in the simulations of the BCT book; it rests once it was practised today
  static Weak? bctWeakToday(App a) {
    final w = a.bctWeak;
    if (w == null || _lh(a)['wkb'] == a.lm.today() || bctMet(a).length < 6) return null;
    return w.q == 'l' && !a.ttsOK ? null : w;
  }

  /// today's advice for BCT: like [plan], but each part opens on its own. Empty for a new learner
  static CoachPlan bctPlan(App a, LaoshiSnapshot snap) {
    if (a.bprog.j.isEmpty) return const CoachPlan([]);
    CoachPart stepPart(LaoshiStep s, double w, [int? min]) =>
        CoachPart(CoachPartKind.step, min ?? s.minutes, step: s, weight: w);
    if (dayOff(a, bct: true) != null) {
      final calm = snap.steps.where((s) => s.id == 'bct_rev' || s.id == 'bct_calm').firstOrNull;
      return CoachPlan([if (calm != null) stepPart(calm, 0, 2)], light: true);
    }
    if (LaoshiEngine.energyOf(a) == LaoshiEnergy.tired) {
      return CoachPlan([for (final s in snap.steps) stepPart(s, 0)], light: true);
    }
    final near = _near(bctExamDays(a));
    final all = <CoachPart>[];
    final found = find(a, bct: true);
    if (found != null && !restsToday(a, found.cause, bct: true)) {
      final w = 50.0 + math.min(30, 5 * found.n) + 20 * found.n / math.max(1, found.total);
      all.add(CoachPart(CoachPartKind.cause, 1, words: found.pairs.length * 2, found: found, weight: w));
    }
    final weak = bctWeakToday(a);
    if (weak != null) {
      all.add(CoachPart(CoachPartKind.weak, 2, weak: weak, weight: 55 + (60 - weak.pct).clamp(0, 40) * .7 + near));
    }
    final missed = _missed(a, bct: true);
    if (missed != null) all.add(missed);
    CoachPart? due;
    for (final s in snap.steps) {
      if (s.done) continue;
      if (s.id == 'bct_rev') {
        due = stepPart(s, 48 + math.min(30, a.bctInfo.due * 1.5));
      } else {
        final pact = s.id.startsWith('bct_pact');
        all.add(stepPart(s, pact ? 200 : (s.id == 'bct_mock' ? 70 : (s.id == 'bct_topic' ? 45 : 40))));
      }
    }
    all.sort((x, y) => y.weight.compareTo(x.weight));
    // words whose time has come always keep a place
    final parts = [...all.take(due == null ? 3 : 2), ?due]..sort((x, y) => y.weight.compareTo(x.weight));
    return CoachPlan(parts);
  }

  /// a BCT round on a weak kind is over: once a day is enough
  static void bctWeakDone(App a, int right, int asked) {
    if (asked == 0) return;
    _save(a, _lh(a)..['wkb'] = a.lm.today());
    _markDone(a, right, asked, bct: true);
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
    return start(a, CoachPlan([_causePart(a, found, 10, (n) => _mins(a, n))]));
  }

  // ---------------------------------------------------------------- did it help?
  static CoachResult finish(App a, Run r) {
    final c = r.coach!;
    if (c.result case final done?) return done;
    final found = c.found;
    final ids = {if (found != null) for (final p in found.pairs) ...[p.a.id, p.b.id]};
    final weak = c.plan.parts.where((p) => p.kind == CoachPartKind.weak).firstOrNull;
    final weakIds = {if (weak != null) for (final it in weak.items) it.d.id};
    var right = 0, asked = 0, due = 0, dueRight = 0, wAsked = 0, wRight = 0;
    Word? missed;
    final seen = <String>{};
    for (final it in r.items) {
      // the first answer on each word is the honest one
      if (!it.done || it.ok == null || !seen.add(it.d.id)) continue;
      if (ids.contains(it.d.id)) {
        asked++;
        if (it.ok!) right++;
      } else if (weakIds.contains(it.d.id)) {
        wAsked++;
        if (it.ok!) wRight++;
      } else {
        due++;
        if (it.ok!) {
          dueRight++;
        } else {
          missed ??= it.d;
        }
      }
    }
    _markDone(a, right + dueRight + wRight, asked + due + wAsked);
    if (wAsked > 0) {
      // as in the day's session: once a day is enough
      a.note['wk'] = a.lm.today();
      a.saveNote();
    }
    var before = (0, 0);
    var solved = false, changed = false;
    if (found != null && asked > 0) {
      (before, solved, changed) = _record(a, found, ids, right, asked, c.at);
    }
    return c.result = CoachResult(
      cause: asked > 0 ? found?.cause : null,
      pairs: found?.pairs ?? const [],
      before: before,
      today: (right, asked),
      solved: solved,
      changed: changed,
      due: due,
      dueRight: dueRight,
      weakQ: wAsked > 0 ? weak!.weak!.q : null,
      weak: (wRight, wAsked),
      missed: missed,
      after: c.plan.after,
      minutes: math.max(1, ((r.t1 ?? DateTime.now().millisecondsSinceEpoch) - r.t0) ~/ 60000),
    );
  }

  /// a round on [found] is over: before, solved, changed
  static ((int, int), bool, bool) _record(
    App a,
    CoachCase found,
    Set<String> ids,
    int right,
    int asked,
    int at, {
    bool bct = false,
  }) {
    var solved = false, changed = false;
    final all = tracks(a, bct: bct);
    var t = all.where((x) => x.cause == found.cause).lastOrNull;
    final today = a.lm.today();
    // a finding that came back after more than three weeks starts a new record
    if (t == null || today - (t.rounds.lastOrNull?.$1 ?? t.start) > 21) {
      t = CoachTrack(found.cause, today, found.way, _before(a, found.cause, ids, at, bct: bct), []);
      all.add(t);
    }
    final before = t.rounds.isEmpty ? t.before : t.now;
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
    _saveTracks(a, all, solved: solved ? found.cause : null, bct: bct);
    return (before, solved, changed);
  }

  /// the end of a BCT round on [found]: [answers] = each word's first answer in it; [at] = when it began
  static CoachResult finishBct(App a, CoachCase found, Map<String, bool> answers, int at) {
    final ids = {for (final p in found.pairs) ...[p.a.h, p.b.h]};
    final mine = [for (final e in answers.entries) if (ids.contains(e.key)) e.value];
    final rest = [for (final e in answers.entries) if (!ids.contains(e.key)) e.value];
    final right = mine.where((x) => x).length;
    _markDone(a, answers.values.where((x) => x).length, answers.length, bct: true);
    final (before, solved, changed) = mine.isEmpty
        ? ((0, 0), false, false)
        : _record(a, found, ids, right, mine.length, at, bct: true);
    return CoachResult(
      cause: mine.isEmpty ? null : found.cause,
      pairs: found.pairs,
      before: before,
      today: (right, mine.length),
      solved: solved,
      changed: changed,
      due: rest.length,
      dueRight: rest.where((x) => x).length,
    );
  }

  /// the last piece of advice that has a before and an after
  static CoachTrack? lastResult(App a, {bool bct = false}) =>
      tracks(a, bct: bct).where((t) => t.before.$2 >= 2 && t.rounds.isNotEmpty && t.now.$2 >= 2).lastOrNull;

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
