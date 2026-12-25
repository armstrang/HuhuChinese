/// The learning engine: memory model, storage, plan and question choice (checked by test/engine_trace_test.dart).
/// Everything runs on the phone; nothing is sent anywhere.
///
/// Memory model: FSRS-6 (fsrs.dart). Every word has one state for the word (drives scheduling and the 0–20 level)
/// plus one per skill: m = meaning, f = form (meaning → hanzi, sentence gap, typed pinyin), s = sound (tones,
/// listening). Level 0–20 = 20·ln(1+S)/ln(121); green also needs a passed form and sound answer.
///
/// Storage (Store, same keys as v1.x):
///   xc_mem   {id: {w:[d,s,t], m|f|s:[d,s,t,lastGrade,timesRight], i, L, p, k}}
///   xc_log   recent answers, xc_logA older answers: [t, id, type, grade, tenths, wrong pick|0, flags]
///   xc_goal  {t:'level'|'exam'|'none', lv, date:'YYYY-MM-DD', pace:'min'|'new'|'auto', n}
///   xc_lvl   realm, placement result, history, gate, stabilising trial
///   xc_tests xc_days xc_rest xc_game xc_amb xc_w xc_fit xc_mock, and mm_stats (the old per-word records)
library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import '../data/bct.dart';
import '../data/pinyin.dart';
import '../data/store.dart';
import '../data/words.dart';
import 'fsrs.dart' as fsrs;
import 'js.dart';
import 'model.dart';

part 'learn_types.dart';
part 'learn_mock.dart';
part 'learn_opt.dart';
part 'learn_realms.dart';
part 'learn_plan.dart';

class LM {
  final Store ls;
  final Vocab V;
  final JsRandom rnd;

  /// minutes since 1 Jan 2026 UTC (tests set a fixed clock)
  final int Function() _clock;

  /// JS getTimezoneOffset(): minutes, positive west of UTC
  int tz;
  final bool _tzFixed; // tests and replays pass their own

  LM(this.ls, this.V, {JsRandom? random, int Function()? clock, int? tzOffset})
    : rnd = random ?? JsRandom.system(),
      _clock = clock ?? _sysClock,
      _tzFixed = tzOffset != null,
      tz = tzOffset ?? -DateTime.now().timeZoneOffset.inMinutes {
    _init();
  }

  /// Follows the phone's time zone when the app comes back (a trip, daylight saving), so "today" is the phone's day
  /// without a restart (audit a9b0d80, R9). Answers are kept in UTC minutes, so only the day lines move. True when
  /// the zone changed.
  bool refreshTz() {
    if (_tzFixed) return false;
    final n = -DateTime.now().timeZoneOffset.inMinutes;
    if (n == tz) return false;
    tz = n;
    return true;
  }

  static int _sysClock() => jsRound((DateTime.now().millisecondsSinceEpoch - fsrs.epochMs) / 6e4);

  int now() => _clock();
  int dayOf(num t) => fsrs.dayOfTz(t, tz);
  bool sameDay(num t, num t0) => fsrs.sameDayTz(t, t0, tz);
  double R() => rnd.next();

  List<Word> get data => V.data;
  Map<String, Word> get idx => V.idx;
  List<Word> by(int l) => V.by[l] ?? const [];
  List<int> get levels => V.levels;
  String m1(Word d) => V.m1(d);
  String tr(Word d) => V.trOf(d);

  static double r2(num x) => jsRound(x * 100) / 100;
  static double r3(num x) => jsRound(x * 1000) / 1000;

  // ---------------------------------------------------------------- word difficulty
  /// A word's difficulty inside its HSK level, from how common it is (Zipf frequency f) and whether it brings
  /// characters that are new at its level: −0.6 (easy) … +0.6 (hard).
  Map<String, double>? _wd;
  double wdiff(Word d) {
    if (_wd == null) {
      final wd = <String, double>{};
      final seen = <String>{};
      for (final l in levels) {
        final w = by(l);
        final nov = w.map((x) {
          final c = chars(x.h);
          return c.where((y) => !seen.contains(y)).length / c.length;
        }).toList();
        final fm = w.fold<double>(0, (a, x) => a + (x.f ?? 0)) / w.length;
        double fOr(Word x) => (x.f == null || x.f == 0) ? fm : x.f!;
        var fs = math.sqrt(w.fold<double>(0, (a, x) => a + (fOr(x) - fm) * (fOr(x) - fm)) / w.length);
        if (fs == 0 || fs.isNaN) fs = 1;
        final nm = nov.fold<double>(0, (a, b) => a + b) / w.length;
        for (var i = 0; i < w.length; i++) {
          final x = w[i];
          wd[x.id] = cl((-0.28 * (fOr(x) - fm)) / fs + 0.35 * (nov[i] - nm), -0.6, 0.6);
        }
        for (final x in w) {
          seen.addAll(chars(x.h));
        }
      }
      _wd = wd;
    }
    return _wd![d.id] ?? 0;
  }

  // ---------------------------------------------------------------- storage
  List<double> W = List.of(fsrs.w0);
  double get _decay => fsrs.decayOf(W);
  double get decay => _decay;
  Json? wMeta;
  Map<String, Mem> mem = {};
  Json? goal;
  List<LogE> logR = [], logA = [];
  List<LogE>? _logCache;
  Map<String, int>? _confMap;
  Map<String, double>? _charS;
  final Map<String, double> _medCache = {};
  Map<String, List<Word>>? _byMeaning;
  String _byMeaningLang = '';
  Map<String, List<num>> stats = {};
  Timer? _saveT;

  List<double> step(List<double>? st, int g, num t, [double prior = 0, double dd = 0]) =>
      fsrs.step(W, st, g, t, tz, prior, dd);

  int get _logLen => logA.length + logR.length;
  List<LogE> allLog() => _logCache ??= logA.isNotEmpty ? [...logA, ...logR] : List.of(logR);

  /// Iterates log entries newest-first without allocating a combined copy; return false from [fn] to stop early.
  void _forEachLogRev(bool Function(LogE e) fn) {
    for (var i = logR.length - 1; i >= 0; i--) {
      if (!fn(logR[i])) return;
    }
    for (var i = logA.length - 1; i >= 0; i--) {
      if (!fn(logA[i])) return;
    }
  }

  void _logPush(LogE e) {
    logR.add(e);
    if (logR.length >= 2000) {
      final all = [...logA, ...logR];
      logA = all.length > 28000 ? all.sublist(all.length - 28000) : all;
      ls.put('xc_logA', encodeLog(logA));
      logR = [];
    }
    ls.put('xc_log', encodeLog(logR));
    _logCache = null;
    if (e.g > 1) _medCache.remove(e.q);
  }

  void flush() {
    _saveT?.cancel();
    _saveT = null;
    ls.put('xc_mem', encodeMem(mem));
  }

  void _saveMem() {
    _saveT?.cancel();
    _saveT = Timer(const Duration(milliseconds: 300), flush);
  }

  void saveStats() => ls.put('mm_stats', encodeNumRows(stats));

  /// when the app goes to the background
  void pause() {
    if (_saveT != null) flush();
  }

  /// A skill counts as verified if its last answer passed, OR if it has been passed ≥2 times with solid stability (≥10d),
  /// preventing a single slip on a long-mastered word from collapsing its level from 18 straight down to 13.
  static bool okS(List<double>? se) => se != null && (se[3] > 1 || (se[4] >= 2 && se[1] >= 10));
  static final double _ln121 = math.log(121);
  int levelOf(Mem? e) {
    if (e == null || e.w.isEmpty) return -1;
    var l = cl(jsRound((20 * math.log(1 + e.w[1])) / _ln121), 0, 20).toInt();
    if (l > 13 && e.L != 1 && !(okS(e.f) && okS(e.s))) l = 13;
    return l;
  }

  /// a solid word: level 10+ (remembered for about a week) and a passed recall and tone question
  bool solid(Mem? e) => e != null && levelOf(e) >= 10 && okS(e.f) && okS(e.s);
  int skLevel(List<double>? se) => se == null ? -1 : cl(jsRound((20 * math.log(1 + se[1])) / _ln121), 0, 20).toInt();

  static bool _isState(Object? a) {
    if (a is! List || a.length < 3) return false;
    if (!a.take(3).every(isFin)) return false;
    final d = (a[0] as num), s = (a[1] as num);
    return d >= 1 && d <= 10 && s > 0;
  }

  static Mem? cleanEntry(Object? e) {
    if (e is! Map || !_isState(e['w'])) return null;
    final w = e['w'] as List;
    final i = e['i'];
    final o = Mem(
      w: [r2(w[0] as num), r3(w[1] as num), jsRound(w[2] as num).toDouble()],
      i: isFin(i) ? jsRound(i as num) : 0,
    );
    for (final k in const ['m', 'f', 's']) {
      final s = e[k];
      if (_isState(s)) {
        final a = s as List;
        o.setSk(k, [
          r2(a[0] as num),
          r3(a[1] as num),
          jsRound(a[2] as num).toDouble(),
          cli(i32(a.length > 3 ? a[3] : null), 1, 4).toDouble(),
          math.max(0, i32(a.length > 4 ? a[4] : null)).toDouble(),
        ]);
      }
    }
    if (e['L'] == 1 || e['L'] == 2) o.L = (e['L'] as num).toInt();
    if (e['p'] == 1) o.p = 1;
    if (isFin(e['k'])) o.k = jsRound(e['k'] as num);
    return o;
  }

  /// Keep the old per-word records (mm_stats) and the memory states in step: old progress becomes a state with
  /// the same level ("needs confirming"); every level is recalculated from the state.
  void sync({bool forceWrite = false}) {
    final t = now();
    var memDirty = false;
    var statsDirty = false;
    stats.forEach((id, e) {
      if (!idx.containsKey(id) || e[0] + e[1] <= 0 || mem.containsKey(id)) return;
      final l = cl(i32(e[2]), 0, 20);
      final s = math.max(0.1, math.pow(121, l / 20) - 1);
      final d = cl(4 + (6 * e[1]) / math.max(1, e[0] + e[1]), 1, 10);
      mem[id] = Mem(w: [r2(d), r3(s), t.toDouble()], i: 0, L: 1);
      memDirty = true;
    });
    mem.forEach((id, m) {
      final lv = math.max(0, levelOf(m));
      final st = stats[id];
      if (st == null) {
        stats[id] = [0, 0, lv];
        statsDirty = true;
      } else if (st[2] != lv) {
        st[2] = lv;
        statsDirty = true;
      }
    });
    _charS = null;
    if (forceWrite || memDirty) flush();
    if (forceWrite || statsDirty) saveStats();
  }

  void _loadStats() {
    final s = ls.get('mm_stats', null);
    stats = {};
    if (s is Map) {
      s.forEach((k, e) {
        if (e is! List) return;
        final l = <num>[for (final x in e) x is num ? x : i32(x)];
        while (l.length < 2) {
          l.add(0);
        }
        if (l.length < 3) l.add(cl(i32(l[0]) - i32(l[1]), 0, 20).toInt());
        stats['$k'] = l;
      });
    }
  }

  // ---------------------------------------------------------------- answering
  static const sk = {'cm': 'm', 'cs': 's', 'cn': 'm', 'm': 'm', 'f': 'f', 's': 's', 'l': 's', 'c': 'f', 'p': 'f', 't': 'm'};
  static const defMs = {
    'cm': 4500,
    'cs': 4500,
    'cu': 4500,
    'cn': 4500,
    'm': 5000,
    'f': 6000,
    's': 6000,
    'l': 7000,
    'c': 9000,
    'p': 15000,
    't': 12000,
  };
  static const quiz = {'m', 'f', 's', 'l', 'c', 'p', 't'};
  ({String id, Mem? mem, List<num>? st, int rLen, int aLen})? _last;

  double medMs(String q) {
    final cached = _medCache[q];
    if (cached != null) return cached;
    final a = <double>[];
    var scanned = 0;
    _forEachLogRev((e) {
      if (scanned++ >= 800 || a.length >= 40) return false;
      if (e.q == q && e.g > 1) a.add(e.ms * 100.0);
      return true;
    });
    final double res;
    if (a.length < 8) {
      res = (defMs[q] ?? 6000).toDouble();
    } else {
      jsSort(a, byNum);
      res = a[a.length >> 1];
    }
    return _medCache[q] = res;
  }

  int _grade(Ans o, Mem e) {
    final med = medMs(o.q);
    var g = o.ms <= med * 1.8 && !o.hint ? 3 : 2;
    if (g == 3 && o.ms >= 0 && o.ms < med * 0.6 && e.w.isNotEmpty && e.w[1] >= 3 && !const {'m', 'cm', 'cu'}.contains(o.q)) g = 4;
    return g;
  }

  double knownShare(Word d) {
    if (_charS == null) {
      final cs = <String, double>{};
      mem.forEach((id, e) {
        final x = idx[id];
        if (x == null) return;
        final s = e.w[1];
        for (final c in chars(x.h)) {
          if ((cs[c] ?? 0) < s) cs[c] = s;
        }
      });
      _charS = cs;
    }
    final cs = chars(d.h).toSet().toList();
    if (cs.isEmpty) return 0;
    return cs.where((c) => (_charS![c] ?? 0) >= 2).length / cs.length;
  }

  ({int g, int before, int after}) answer(Word d, Ans o) {
    ls.pendingAnswers?.add(() => answer(d,o));
    final t = now(), id = d.id, had = mem[id];
    final prevS = had != null && had.w.length > 1 ? had.w[1] : 0.0;
    if (o.placement) o.exam = true;
    final flags =
        (o.unchecked ? 1 : 0) |
        (o.claim ? 2 : 0) |
        (o.over ? 4 : 0) |
        (o.exam ? 8 : 0) |
        (o.placement ? 16 : 0) |
        (o.hint ? 32 : 0);
    // a clock moved back mid-question gives a negative time: log it as 0, never a row the store refuses (B1)
    final ms = math.max(0, math.min(9999, jsRound(o.ms / 100)));
    if (o.exam && had == null && !o.ok) {
      _logPush(LogE(t, id, o.q, 1, ms, o.x, flags));
      if (o.x != null) _addConf(id, o.x!);
      return (g: 1, before: -1, after: -1);
    }
    _last = (id: id, mem: had?.clone(), st: stats[id] == null ? null : List.of(stats[id]!), rLen: logR.length, aLen: logA.length);
    final e = had ?? Mem(i: t);
    final before = levelOf(had);
    final g = o.ok ? _grade(o, e) : 1;
    if (had == null && o.exam) e.p = 1;
    e.w = step(e.w.isEmpty ? null : e.w, g, t, had != null ? 0 : knownShare(d), had != null ? 0 : wdiff(d));
    if (o.over) e.w[0] = math.min(10, e.w[0] + 1);
    e.w = [r2(e.w[0]), r3(e.w[1]), t.toDouble()];
    final k = o.unchecked || o.hint ? null : sk[o.q];
    if (k != null) {
      final se = e.sk(k);
      final ns = step(se?.sublist(0, 3), g, t, 0);
      e.setSk(k, [r2(ns[0]), r3(ns[1]), t.toDouble(), g.toDouble(), (se != null ? se[4] : 0) + (g > 1 ? 1 : 0)]);
    }
    if (e.L == 1 && e.f != null && e.s != null) e.L = 2;
    if ((e.k ?? 0) == 0 && solid(e)) e.k = t;
    mem[id] = e;
    final st = stats[id] ?? <num>[0, 0, 0];
    if (o.ok) {
      st[0] = st[0] + 1;
    } else {
      st[1] = st[1] + 1;
    }
    st[2] = levelOf(e);
    stats[id] = st;
    _logPush(LogE(t, id, o.q, g, ms, o.x, flags));
    if (o.x != null) _addConf(id, o.x!);
    if (had == null || (prevS < 2) != (e.w[1] < 2)) _charS = null;
    _saveMem();
    saveStats();
    return (g: g, before: before, after: st[2].toInt());
  }

  /// "Turns out I was wrong" right after an unchecked claim: take that answer back (safe across logA rollover)
  bool undo() {
    final l = _last;
    if (l == null) return false;
    ls.pendingAnswers?.add(() => undo());
    _last = null;
    if (l.mem != null) {
      mem[l.id] = l.mem!;
    } else {
      mem.remove(l.id);
    }
    if (l.st != null) {
      stats[l.id] = l.st!;
    } else {
      stats.remove(l.id);
    }
    if (logR.length > l.rLen && logA.length == l.aLen) {
      logR = logR.sublist(0, l.rLen);
      ls.put('xc_log', encodeLog(logR));
      _logCache = null;
    } else if (logR.isEmpty && logA.isNotEmpty && logA.last.id == l.id) {
      // The entry rolled over into logA when logR reached 2000: pop it cleanly from logA.
      logA.removeLast();
      ls.put('xc_logA', encodeLog(logA));
      _logCache = null;
    }
    _medCache.clear();
    _charS = null;
    _confMap = null;
    _saveMem();
    saveStats();
    return true;
  }

  // ---------------------------------------------------------------- confusions
  Set<String> amb = {};
  void markAmbiguous(String a, String b) {
    amb.add(pairKey(a, b));
    final l = amb.toList();
    ls.set('xc_amb', l.length > 500 ? l.sublist(l.length - 500) : l);
  }

  static String pairKey(String a, String b) => a.compareTo(b) < 0 ? '$a|$b' : '$b|$a';

  Map<String, int> confs() {
    if (_confMap == null) {
      final m = <String, int>{};
      for (final e in logA) {
        if (e.x != null && idx.containsKey(e.x)) {
          final k = pairKey(e.id, e.x!);
          m[k] = (m[k] ?? 0) + 1;
        }
      }
      for (final e in logR) {
        if (e.x != null && idx.containsKey(e.x)) {
          final k = pairKey(e.id, e.x!);
          m[k] = (m[k] ?? 0) + 1;
        }
      }
      _confMap = m;
    }
    return _confMap!;
  }

  void _addConf(String a, String b) {
    if (_confMap == null || !idx.containsKey(b)) return;
    final k = pairKey(a, b);
    _confMap![k] = (_confMap![k] ?? 0) + 1;
  }

  List<String> partners(String id) {
    final out = <(String, int)>[];
    confs().forEach((k, n) {
      final p = k.split('|');
      if (p[0] == id) {
        out.add((p[1], n));
      } else if (p[1] == id) {
        out.add((p[0], n));
      }
    });
    jsSort(out, (x, y) => y.$2 - x.$2);
    return out.map((x) => x.$1).toList();
  }

  // ---------------------------------------------------------------- calibration
  ({int n, double acc}) calib() {
    var n = 0, c = 0;
    _forEachLogRev((e) {
      if (n >= 40) return false;
      if (e.q == 'cm' || e.q == 'cs') {
        n++;
        if (e.g > 1) c++;
      }
      return true;
    });
    return (n: n, acc: n > 0 ? c / n : 0.0);
  }

  double checkP(Word d) {
    final e = mem[d.id];
    if (e == null || e.L == 1 || !(e.m != null || e.s != null)) return 1;
    final c = calib();
    if (c.n < 8) return 1;
    return cl((1 - c.acc) * 4 + 0.25, 0.25, 1);
  }

  String checkType(Word d, [bool heard = false]) {
    final e = mem[d.id], t = now();
    if (heard || e == null || !okS(e.m)) return 'cm';
    double r(List<double>? se) => se != null ? fsrs.rt((t - se[2]) / 1440, se[1], _decay) : 0;
    return r(e.s) < r(e.m) ? 'cs' : 'cm';
  }

  // ---------------------------------------------------------------- question material
  ({Map<String, List<Word>> byChar, Map<String, List<Word>> byPk})? _ix;
  ({Map<String, List<Word>> byChar, Map<String, List<Word>> byPk}) ix() {
    if (_ix != null) return _ix!;
    final byChar = <String, List<Word>>{}, byPk = <String, List<Word>>{};
    for (final d in data) {
      for (final c in chars(d.h).toSet()) {
        (byChar[c] ??= []).add(d);
      }
      (byPk[d.pk] ??= []).add(d);
    }
    return _ix = (byChar: byChar, byPk: byPk);
  }

  static final _pyStrip = RegExp(r"['\s]");
  static String fullPy(Word d) => d.p.toLowerCase().replaceAll(_pyStrip, '');

  List<Word> similar(Word d) {
    final x = ix();
    final out = <Word>[];
    final seen = <String>{d.id};
    void add(Word? w) {
      if (w != null && !seen.contains(w.id) && !amb.contains(pairKey(d.id, w.id))) {
        seen.add(w.id);
        out.add(w);
      }
    }

    for (final id in partners(d.id)) {
      add(idx[id]);
    }
    for (final w in x.byPk[d.pk] ?? const <Word>[]) {
      add(w);
    }
    final sh = <Word>{};
    for (final c in chars(d.h).toSet()) {
      for (final w in x.byChar[c] ?? const <Word>[]) {
        if (!seen.contains(w.id)) sh.add(w);
      }
    }
    final n = charLen(d.h);
    final scored = <(double, Word)>[];
    for (final w in sh) {
      scored.add(((charLen(w.h) - n).abs() * 2 + (w.l - d.l).abs() + R(), w));
    }
    jsSort(scored, (a, b) => a.$1 - b.$1);
    for (final p in scored) {
      add(p.$2);
    }
    return out;
  }

  ({int n, double acc}) recentAcc() {
    var n = 0, c = 0;
    _forEachLogRev((e) {
      if (n >= 30) return false;
      if (quiz.contains(e.q) && e.f & 8 == 0) {
        n++;
        if (e.g > 1) c++;
      }
      return true;
    });
    return (n: n, acc: n > 0 ? c / n : 0.0);
  }

  /// how often a wrong option is a look-alike: more for words you know better, adjusted to keep you near 80–85 %
  double hardness(Word d) {
    final l = levelOf(mem[d.id]);
    var h = l < 0 ? 0.15 : (l < 7 ? 0.3 : (l < 14 ? 0.6 : 0.85));
    final a = recentAcc();
    if (a.n >= 10) {
      if (a.acc > 0.88) {
        h += 0.15;
      } else if (a.acc < 0.72) {
        h -= 0.25;
      }
    }
    return cl(h, 0, 1);
  }

  List<T> shuf<T>(List<T> a0) {
    final a = List<T>.of(a0);
    for (var i = a.length - 1; i > 0; i--) {
      final j = (R() * (i + 1)).floor();
      final t = a[i];
      a[i] = a[j];
      a[j] = t;
    }
    return a;
  }

  /// Four (or [nOpts]) options: the word plus distractors that never share any meaning sense, never share exact
  /// pronunciation in listening (`type == 'l'` or [noHomophone]), and never collide with user-marked ambiguous pairs.
  List<Word> wordOpts(Word d, String type, double? hard, [int nOpts = 4, bool noHomophone = false, bool exam = false]) {
    final used = <String>{type == 'm' ? m1(d).toLowerCase() : d.h};
    final usedSenses = <String>{...V.senses(d)};
    final fp = fullPy(d);
    final picks = <Word>[];
    // no two options that sound the same (划/滑 huá); in an exam none even without the tones (画/花/划 hua)
    final sounds = <String>{fp};
    final bare = <String>{d.pk};
    var strict = true;
    final dm = m1(d).toLowerCase();
    final checkSound = type == 'l' || noHomophone;

    bool sharesSense(Word x) {
      final xs = V.senses(x);
      for (final s in xs) {
        if (usedSenses.contains(s)) return true;
      }
      final xm = m1(x).toLowerCase();
      if (xm == dm) return true;
      if (xm.length > 2 && dm.length > 2 && (xm.contains(dm) || dm.contains(xm))) return true;
      return false;
    }

    bool okX(Word x) {
      if (x.id == d.id) return false;
      if (amb.contains(pairKey(d.id, x.id))) return false;
      if (checkSound && sounds.contains(fullPy(x))) return false;
      if (checkSound && exam && bare.contains(x.pk)) return false;
      if (type == 'c' && clozeFits(d, x, strict: strict)) return false;
      if (type == 'm') {
        final m = m1(x).toLowerCase();
        return m.isNotEmpty && !used.contains(m) && !sharesSense(x);
      }
      if (used.contains(x.h)) return false;
      return !sharesSense(x);
    }

    void take(Word x) {
      picks.add(x);
      used.add(type == 'm' ? m1(x).toLowerCase() : x.h);
      usedSenses.addAll(V.senses(x));
      sounds.add(fullPy(x));
      bare.add(x.pk);
    }

    final h = type == 'c' ? 0.0 : (hard ?? hardness(d));
    final sim = type == 'c' ? <Word>[] : similar(d);
    final n = charLen(d.h);
    final lvWords = by(d.l);
    final near = lvWords.where((x) => (x.u - d.u).abs() <= 3).toList();
    double sameClass(Word x) =>
        type == 'c' && d.g != null && d.g!.isNotEmpty && x.g != null && x.g!.isNotEmpty && x.g![0] == d.g![0]
        ? 0
        : (type == 'c' ? 1.2 : 0);
    final sh = shuf(near.length >= 12 ? near : lvWords).where((x) => !amb.contains(pairKey(d.id, x.id))).toList();
    final sc = <(double, Word)>[];
    for (final x in sh) {
      sc.add(((type == 'm' ? 0 : (charLen(x.h) - n).abs()) + sameClass(x) + R() * 1.5, x));
    }
    jsSort(sc, (a, b) => a.$1 - b.$1);
    final rndL = sc.map((p) => p.$2).toList();
    // a cloze first looks for options that cannot fit the gap; if too few, a second pass only refuses the same
    // open slot
    for (var pass = 0; pass < (type == 'c' ? 2 : 1); pass++) {
      strict = pass == 0;
      var si = 0, ri = 0;
      while (picks.length < nOpts - 1 && (si < sim.length || ri < rndL.length)) {
        Word? x;
        if (R() < h) {
          while (si < sim.length && x == null) {
            final c = sim[si++];
            if (okX(c)) x = c;
          }
        }
        while (x == null && ri < rndL.length) {
          final c = rndL[ri++];
          if (okX(c)) x = c;
        }
        while (x == null && si < sim.length) {
          final c = sim[si++];
          if (okX(c)) x = c;
        }
        if (x != null) {
          take(x);
        } else {
          break;
        }
      }
    }
    return shuf([d, ...picks]);
  }

  /// word classes that name a slot any word of the class fills (你__在哪儿: 现在/明天/晚上; __好吗: 你/他/它)
  static const _openSlots = {'r', 't', 'm', 'q', 'f', 's', 'nr', 'ns', 'nz', 'nt'};
  static String _cls(Word w) {
    final g = w.g ?? '';
    if (g.isEmpty) return '';
    if (_openSlots.contains(g)) return g;
    if (g.length > 1 && _openSlots.contains(g.substring(0, 2))) return g.substring(0, 2);
    return g[0];
  }

  String? _corpus;
  int _corpusN = -1;

  /// every example sentence, joined: which neighbours a word is known to take
  String get corpus {
    if (_corpus == null || _corpusN != data.length) {
      _corpus = data.map((w) => w.z).join('|');
      _corpusN = data.length;
    }
    return _corpus!;
  }

  static final _punct = RegExp(r'[，。？！、；：“”‘’（）…—\s,.?!;:()"]');

  /// could [x] also fill [d]'s gap in its sentence? A word of the same open-slot class always could; [strict] also
  /// refuses a word the sentences show beside the gap's neighbour (你 + 明天, 他 + 好)
  /// ([z]: another sentence with [d] in it, for the lesson's gaps)
  bool clozeFits(Word d, Word x, {bool strict = true, String? z}) {
    final cd = _cls(d), cx = _cls(x);
    if (cd.isNotEmpty && cd == cx && _openSlots.contains(cd)) return true;
    if (!strict) return false;
    z ??= d.z;
    final i = z.indexOf(d.h);
    if (i < 0) return false;
    final left = i > 0 ? z.substring(i - 1, i) : '';
    final j = i + d.h.length;
    final right = j < z.length ? z.substring(j, j + 1) : '';
    final c = corpus;
    if (left.isNotEmpty && !_punct.hasMatch(left) && c.contains(left + x.h)) return true;
    if (right.isNotEmpty && !_punct.hasMatch(right) && c.contains(x.h + right)) return true;
    return false;
  }

  static const _near = {
    1: [4, 2, 3],
    2: [3, 1, 4],
    3: [2, 4, 1],
    4: [1, 3, 2],
    5: [4, 1, 3],
  };

  /// tone options: the word's pinyin plus three versions with other tones (一/不 and neutral syllables keep theirs,
  /// unless nothing else can change)
  QMat toneOpts(Word d) {
    final syl = d.s;
    final ch = chars(d.h);
    String key(List<String> a) => a.join(' ');
    final seen = <String>{key(syl)};
    final out = <List<String>>[];
    bool can(int i) => markTone(bareSyl(syl[i]), 1) != bareSyl(syl[i]);
    var ix = [
      for (var i = 0; i < syl.length; i++)
        if (can(i) && tone(syl[i]) != 5 && !(syl.length == ch.length && (ch[i] == '一' || ch[i] == '不'))) i,
    ];
    if (ix.isEmpty) ix = [for (var i = 0; i < syl.length; i++) if (can(i)) i];
    List<String> vary(List<String> a, int i, int t) {
      final b = List<String>.of(a);
      b[i] = markTone(bareSyl(a[i]), t);
      return b;
    }

    final near = <List<String>>[], far = <List<String>>[];
    for (final i in ix) {
      final nn = _near[tone(syl[i])]!;
      near.add(vary(syl, i, nn[0]));
      near.add(vary(syl, i, nn[1]));
      far.add(vary(syl, i, nn[2]));
    }
    for (var k = 0; k < 16 && ix.length > 1; k++) {
      final i = ix[(R() * ix.length).floor()];
      final j = ix[(R() * ix.length).floor()];
      if (i == j) continue;
      final inner = vary(syl, i, _near[tone(syl[i])]![(R() * 2).floor()]);
      far.add(vary(inner, j, _near[tone(syl[j])]![(R() * 2).floor()]));
    }
    final a = shuf(near);
    final b = shuf(far);
    for (final v in [...a, ...b]) {
      if (out.length == 3) break;
      final k = key(v);
      if (!seen.contains(k)) {
        seen.add(k);
        out.add(v);
      }
    }
    final opts = shuf(<List<String>>[syl, ...out]);
    return QMat(tones: opts, ans: opts.indexWhere((x) => identical(x, syl)));
  }

  static bool clozeOK(Word d) => d.z.isNotEmpty && d.z.contains(d.h);
  bool Function() ttsReady = () => false;
  BctBank? bct; // the BCT-style practice bank (bct.dart), set at boot

  /// the translation of an example sentence: the right one and three of other words' sentences, preferring look-
  /// or sound-alikes, then sentences of about the same length
  QMat transOpts(Word d, double? hard, [int n = 4]) {
    String trx(Word x) => tr(x).trim();
    final own = trx(d);
    final used = <String>{own};
    final picks = <Word>[];
    final len = own.isEmpty ? 1 : own.length;
    final sim = R() < (hard ?? 0.6) ? similar(d) : <Word>[];
    final nearS = <(double, Word)>[];
    for (final x in by(d.l).where((x) => (x.u - d.u).abs() <= 4)) {
      nearS.add(((trx(x).length - len).abs() / len + R() * 0.25, x));
    }
    jsSort(nearS, (a, b) => a.$1 - b.$1);
    final near = nearS.map((p) => p.$2).toList();
    final all = [...sim, ...near, ...shuf(by(d.l))];
    for (final x in all) {
      if (picks.length == n - 1) break;
      final t = trx(x);
      if (x.id == d.id || t.isEmpty || used.contains(t) || !clozeOK(x)) continue;
      used.add(t);
      picks.add(x);
    }
    final opts = shuf([d, ...picks]);
    return QMat(words: opts, ans: opts.indexOf(d));
  }

  /// material for one question: ans is the index of the right option; a typed question has no options
  QMat question(Word d, String q, [double? hard, int n = 4]) {
    if (q == 's' || q == 'cs') return toneOpts(d);
    if (q == 'p') return const QMat(typed: true);
    if (q == 't') return transOpts(d, hard);
    // typed pinyin, then the meaning (placement): both must be right
    if (q == 'pm') {
      final opts = wordOpts(d, 'm', hard, n);
      return QMat(words: opts, ans: opts.indexOf(d), typed: true);
    }
    // hear the word, pick its meaning (placement): exclude exact homophones!
    if (q == 'lm') {
      final opts = wordOpts(d, 'm', hard, n, true);
      return QMat(words: opts, ans: opts.indexOf(d));
    }
    final opts = wordOpts(d, q == 'cm' ? 'm' : q, hard, n);
    return QMat(words: opts, ans: opts.indexOf(d));
  }

  // ---------------------------------------------------------------- typed pinyin
  static const Map<String, (String, int)> _toned = {
    'ā': ('a', 1), 'á': ('a', 2), 'ǎ': ('a', 3), 'à': ('a', 4),
    'ē': ('e', 1), 'é': ('e', 2), 'ě': ('e', 3), 'è': ('e', 4),
    'ī': ('i', 1), 'í': ('i', 2), 'ǐ': ('i', 3), 'ì': ('i', 4),
    'ō': ('o', 1), 'ó': ('o', 2), 'ǒ': ('o', 3), 'ò': ('o', 4),
    'ū': ('u', 1), 'ú': ('u', 2), 'ǔ': ('u', 3), 'ù': ('u', 4),
    'ǖ': ('v', 1), 'ǘ': ('v', 2), 'ǚ': ('v', 3), 'ǜ': ('v', 4),
    'ü': ('v', 0),
    // syllabic n and m (嗯 ǹg, ńg, ňg; 呣 ḿ): QA final retest F2
    'ń': ('n', 2), 'ň': ('n', 3), 'ǹ': ('n', 4), 'ḿ': ('m', 2),
  };

  static final _pyCleanRe = RegExp(r"[\s'’\-·]");

  /// typed text → letters + tones by letter position (null when it has other characters)
  static ({String letters, Map<int, int> tones})? pyParse(String? text) {
    final s = composePinyin(text ?? '').toLowerCase().replaceAll('u:', 'v').replaceAll(_pyCleanRe, '');
    final letters = StringBuffer();
    var n = 0;
    final tones = <int, int>{};
    for (final r in s.runes) {
      final ch = String.fromCharCode(r);
      final t = _toned[ch];
      if (t != null) {
        letters.write(t.$1);
        n++;
        if (t.$2 != 0) tones[n - 1] = t.$2;
      } else if (r >= 0x30 && r <= 0x35) {
        if (n > 0) {
          final v = r - 0x30;
          tones[n - 1] = v == 0 ? 5 : v;
        }
      } else if (r >= 0x61 && r <= 0x7A) {
        letters.write(ch);
        n++;
      } else {
        return null;
      }
    }
    return (letters: letters.toString(), tones: tones);
  }

  PyRes pyCheck(Word d, String text) {
    final inp = pyParse(text);
    if (inp == null || inp.letters.isEmpty) return const PyRes(false, empty: true);
    final syl = d.s.map(pyParse).toList();
    final want = syl.map((x) => x?.letters ?? '').join();
    if (inp.letters != want) {
      Word? alt;
      for (final x in similarMeaning(d)) {
        if (pyParse(x.s.join())?.letters == inp.letters && pyCheck(x, text).ok) {
          alt = x;
          break;
        }
      }
      return alt != null ? PyRes(true, alt: alt) : const PyRes(false);
    }
    final ch = chars(d.h);
    var pos = 0;
    var toneless = true, ok = true;
    for (var i = 0; i < syl.length; i++) {
      final x = syl[i]!;
      final end = pos + x.letters.length;
      var given = 0;
      for (var k = pos; k < end; k++) {
        final v = inp.tones[k];
        if (v != null && v != 0) given = v;
      }
      if (given != 0) toneless = false;
      final t = tone(d.s[i]), g = given != 0 ? given : 5;
      final c = syl.length == ch.length ? ch[i] : '';
      final fine = g == t || t == 5 || (g == 5 && d.nt.contains(i)) || (c == '一' && const [1, 2, 4].contains(g)) || (c == '不' && const [2, 4].contains(g));
      if (!fine) ok = false;
      pos = end;
    }
    return PyRes(ok, toneless: toneless && !ok);
  }

  List<Word> similarMeaning(Word d) {
    if (_byMeaning == null || _byMeaningLang != V.lang) {
      final map = <String, List<Word>>{};
      for (final x in data) {
        final k = m1(x).toLowerCase();
        if (k.isNotEmpty) (map[k] ??= []).add(x);
      }
      _byMeaning = map;
      _byMeaningLang = V.lang;
    }
    final m = m1(d).toLowerCase();
    final list = _byMeaning![m];
    if (list == null || list.length <= 1) return const [];
    return [for (final x in list) if (x.id != d.id) x];
  }

  // ---------------------------------------------------------------- what to ask next
  static bool _has(Mem? e, String k) => e != null && e.sk(k) != null && e.sk(k)![4] > 0;
  Map<String, double> skillW = {'m': 0, 'f': 0, 's': 0};

  String pickType(Word d) {
    final e = mem[d.id], t = now();
    if (e == null) return 'm';
    if (e.L == 1) {
      if (e.f == null) return 'f';
      if (e.s == null) return 's';
    }
    // Auto-deescalate leeches back to simple meaning recognition until meaning stability recovers.
    if (isLeech(d.id, e) && (e.m == null || e.m![3] <= 1 || e.m![1] < 2.0)) return 'm';
    final dec = _decay;
    double r(List<double>? se) => se != null ? fsrs.rt((t - se[2]) / 1440, se[1], dec) : 0;
    final c = <(String, double)>[('m', r(e.m))];
    if (_has(e, 'm') || e.L != null) {
      c.add(('f', r(e.f)));
      c.add(('s', r(e.s)));
    }
    final thresh = dr();
    final sc = <(String, double)>[
      for (final p in c) (p.$1, p.$2 - skillW[p.$1]! + R() * 0.12 - (p.$2 < thresh ? 0.5 : 0.0)),
    ];
    jsSort(sc, (a, b) => a.$2 - b.$2);
    final k = sc[0].$1;
    final x = R();
    if (k == 'f' && _has(e, 'f') && x < 0.2) return 'p';
    if (k == 'm' && _has(e, 'm') && d.l >= 3 && clozeOK(d) && x < 0.2) return 't';
    if (k == 'f' && _has(e, 'f') && clozeOK(d) && x < 0.5) return 'c';
    if (k == 's' && _has(e, 's') && ttsReady() && R() < 0.4) return 'l';
    return k;
  }

  double dr([Json? g, bool useGoal = true]) {
    g = useGoal ? (g ?? goal) : g;
    if (g != null && g['t'] == 'exam' && g['date'] is String && (g['date'] as String).isNotEmpty) {
      final dl = daysTo(g['date']);
      if (dl >= 0 && dl <= 30) return 0.9 + 0.05 * (1 - dl / 30);
    }
    return 0.9;
  }

  double rNowE(Mem? e, int t) => e != null && e.w.isNotEmpty ? fsrs.rt((t - e.w[2]) / 1440, e.w[1], _decay) : 0;

  /// Effective recall for scheduling: catches overdue form/sound/meaning skills even when overall word stability is high,
  /// without letting an untouched sub-skill immediately re-queue a word that was already reviewed and passed today.
  double rEff(String id, Mem e, int t, {bool fuzz = false}) {
    if (e.w.length < 3) return 0;
    final dec = _decay;
    final fz = fuzz ? fsrs.fuzzFactor(id, e.i, e.w[1]) : 1.0;
    var best = fsrs.rt((t - e.w[2]) / 1440, e.w[1] * fz, dec);
    if (fsrs.sameDayTz(t, e.w[2], tz) && e.w[1] >= 1.0) return best;
    for (final k in const ['m', 'f', 's']) {
      final se = e.sk(k);
      if (se != null && se[4] > 0) {
        final sr = fsrs.rt((t - se[2]) / 1440, se[1] * fz, dec);
        if (sr < best) best = sr;
      }
    }
    return best;
  }

  bool isLeech(String id, Mem e) {
    if (e.w.length < 2) return false;
    final st = stats[id];
    final wrong = st != null && st.length > 1 ? st[1] : 0;
    return e.w[0] >= 9.0 && wrong >= 6 && e.w[1] < 2.0;
  }

  /// words in curriculum order that haven't been seen yet; familiar-looking ones a little earlier, and two
  /// look-alikes never introduced together
  List<Word> pickNew(int n, List<Word> src) {
    if (n <= 0) return [];
    final cand = <Word>[];
    for (final d in src) {
      if (!mem.containsKey(d.id)) cand.add(d);
      if (cand.length >= 60) break;
    }
    final scs = <(double, Word)>[];
    for (var i = 0; i < cand.length; i++) {
      final d = cand[i];
      scs.add((i - 14 * knownShare(d) + 12 * wdiff(d), d));
    }
    jsSort(scs, (a, b) => a.$1 - b.$1);
    final sc = scs.map((p) => p.$2).toList();
    final out = <Word>[];
    final ch = <String>{}, pks = <String>{};
    for (final d in sc) {
      if (out.length >= n) break;
      final cs = chars(d.h);
      if (cs.any(ch.contains) || pks.contains(d.pk)) continue;
      out.add(d);
      ch.addAll(cs);
      pks.add(d.pk);
    }
    for (final d in sc) {
      if (out.length >= n) break;
      if (!out.contains(d)) out.add(d);
    }
    return out;
  }

  static List<Word> tsort(Iterable<Word> a) => sorted(a, (x, y) => x.l != y.l ? x.l - y.l : x.n - y.n);

  /// Cards: due words first (lowest recall chance), then up to half a round of new ones, then the rest by weakness
  List<Word> cardDeck(List<Word> pool, int n) {
    final t = now(), r = dr();
    final due = <(double, Word)>[], rest = <(double, Word)>[];
    for (final d in pool) {
      final e = mem[d.id];
      if (e == null) continue;
      final rr = rEff(d.id, e, t);
      if (rr < r) {
        due.add((rr, d));
      } else {
        rest.add((rr, d));
      }
    }
    jsSort(due, (a, b) => a.$1 - b.$1);
    jsSort(rest, (a, b) => a.$1 - b.$1);
    final out = due.take(n).map((p) => p.$2).toList();
    if (out.length < n) out.addAll(pickNew(math.min(n - out.length, math.max(4, jsRound(n / 2))), tsort(pool)));
    for (final p in rest) {
      if (out.length >= n) break;
      out.add(p.$2);
    }
    return spread(out.take(n).toList());
  }

  bool alike(Word? a, Word? b) =>
      a != null &&
      b != null &&
      (chars(a.h).any((c) => b.h.contains(c)) || a.pk == b.pk || confs().containsKey(pairKey(a.id, b.id)));

  /// random order, and two look-alikes never one after the other
  List<Word> spread(List<Word> words) {
    final a = shuf(words);
    for (var i = 1; i < a.length; i++) {
      if (alike(a[i], a[i - 1])) {
        final nx = i + 1 < a.length ? a[i + 1] : null;
        var j = -1;
        for (var k = 0; k < a.length; k++) {
          if (k > i && !alike(a[k], a[i - 1]) && !alike(a[k], nx)) {
            j = k;
            break;
          }
        }
        if (j > 0) {
          final t = a[i];
          a[i] = a[j];
          a[j] = t;
        }
      }
    }
    return a;
  }

  /// Spreads items so look-alike/confusable words never appear consecutively.
  List<Item> spreadItems(List<Item> items) {
    final a = shuf(items);
    for (var i = 1; i < a.length; i++) {
      if (alike(a[i].d, a[i - 1].d)) {
        final nx = i + 1 < a.length ? a[i + 1].d : null;
        var j = -1;
        for (var k = i + 1; k < a.length; k++) {
          if (!alike(a[k].d, a[i - 1].d) && !alike(a[k].d, nx)) {
            j = k;
            break;
          }
        }
        if (j > 0) {
          final t = a[i];
          a[i] = a[j];
          a[j] = t;
        }
      }
    }
    return a;
  }

  /// Quiz round inside the chosen level/unit; type null = the app chooses per word
  List<Item> quizRound(List<Word> pool, int n, String? type) {
    final t = now(), r = dr();
    final sc = <(double, Word)>[];
    final src = type == 'c' || type == 't' ? pool.where(clozeOK).toList() : pool;
    for (final d in src) {
      final e = mem[d.id];
      if (e == null) continue;
      final rr = rEff(d.id, e, t);
      sc.add((rr < r ? rr : (e.L == 1 ? 0.95 : 1 + rr), d));
    }
    jsSort(sc, (a, b) => a.$1 - b.$1);
    var words = sc.take(n).map((p) => p.$2).toList();
    final fresh = pickNew(math.max(type != null ? 0 : 3, n - words.length), tsort(src));
    if (type == null && words.length > n - 3 && fresh.isNotEmpty) {
      words = words.take(math.max(0, n - math.min(3, fresh.length))).toList();
    }
    words = [...words, ...fresh].take(n).toList();
    return [for (final d in spread(words)) Item.q(d, type ?? pickType(d))];
  }

  /// a word the learner is sure of (the highest recall now, at least 0.9), for a quick win after misses
  Word? easyWord(Iterable<Word> pool, Set<String> skip) {
    final t = now();
    Word? best;
    var br = 0.9;
    for (final d in pool) {
      final e = mem[d.id];
      if (e == null || skip.contains(d.id) || levelOf(e) < 7) continue;
      final r = rNowE(e, t);
      if (r >= br) {
        br = r;
        best = d;
      }
    }
    return best;
  }

  // ---------------------------------------------------------------- HSK simulation (the HSK 3.0 paper)
  /// the real paper per level (汉考国际, 新版HSK 1–6 考试结构, 2025-12): questions in listening, reading, writing and
  /// the minutes for each. HSK 5–6 write two essays (40 / 45 min); until those come, that section builds sentences
  static const mockPaper = {
    1: (n: [20, 20, 0], min: [12, 20, 0]),
    2: (n: [25, 25, 10], min: [17, 25, 10]),
    3: (n: [30, 30, 10], min: [23, 30, 20]),
    4: (n: [32, 32, 6], min: [20, 30, 25]),
    5: (n: [35, 35, 6], min: [25, 35, 30]),
    6: (n: [40, 40, 6], min: [30, 40, 30]),
  };
  static const mockSections = ['listen', 'read', 'write'];

  /// the kinds of question in a section, with weights: l a word heard, lj is this what you heard (true/false), lt
  /// what the sentence heard means; m c t reading; wo sentence building, wh the character for the pinyin in a
  /// sentence. No "which word was in the sentence" (a tone drill, not an HSK question; Josh, Dec 2026)
  static Map<String, int> mockMix(String part, int l) => switch (part) {
    'listen' => l == 1
        ? const {'l': 6, 'lj': 7, 'lt': 7}
        : l == 2
        ? const {'l': 4, 'lj': 10, 'lt': 11}
        : l <= 4
        ? const {'lj': 3, 'lt': 7}
        : const {'lj': 1, 'lt': 3},
    'read' => l == 1
        ? const {'m': 1, 'c': 1}
        : l == 2
        ? const {'m': 1, 'c': 2, 't': 1}
        : l <= 4
        ? const {'c': 1, 't': 1}
        : const {'c': 2, 't': 3},
    _ => l <= 3 ? const {'wo': 1, 'wh': 1} : const {'wo': 1},
  };

  /// the BCT-style papers (practice in that style, not official questions): questions and minutes per section.
  /// A: listening 30, reading 30, writing 10 (65 min); B: 50, 40, 10 (140 min). Writing builds sentences.
  static const bctPaper = {
    101: (n: [30, 30, 10], min: [25, 30, 10]),
    102: (n: [50, 40, 10], min: [40, 60, 40]),
  };

  static Map<String, int> bctMix(String part, int l) => switch (part) {
    'listen' => l == 101 ? const {'lt': 7, 'lj': 3} : const {'lt': 8, 'lj': 2},
    'read' => l == 101 ? const {'c': 1, 't': 1} : const {'c': 1, 't': 2},
    _ => const {'wo': 1},
  };

  /// the paper of a BCT-style practice: [only] keeps one section ('listen' / 'read' / 'write'); [short] is a third
  Mock bctExam(String book, {bool short = false, String? only}) {
    final L = bctLevel(book);
    mockL = L;
    final paper = bctPaper[L]!;
    final bank = bct?.of(book) ?? const <BctS>[];
    final pool = shuf(bank.toList());
    final used = <String>{};
    BctS? take(bool Function(BctS) ok) {
      for (final s in pool) {
        if (!used.contains(s.id) && ok(s)) {
          used.add(s.id);
          return s;
        }
      }
      return null;
    }

    String lang() => V.lang;
    QMat meaning(BctS s) {
      final me = (s.t[lang()] ?? '').trim();
      final len = me.length;
      final c = shuf(bank.where((x) => x.id != s.id && (x.t[lang()] ?? '').trim() != me && (x.t[lang()] ?? '').isNotEmpty).toList())
          .take(30)
          .toList();
      c.sort((a, b) => (a.t[lang()]!.length - len).abs() - (b.t[lang()]!.length - len).abs());
      final opts = shuf([s.word, ...c.take(3).map((x) => x.word)]);
      return QMat(words: opts, ans: opts.indexOf(s.word));
    }

    QMat gap(BctS s) {
      final opts = shuf([s.word, ...s.wrong]);
      return QMat(words: opts, ans: opts.indexOf(s.word));
    }

    final parts = <({String k, int n, int sec})>[];
    final items = <Item>[];
    for (var i = 0; i < 3; i++) {
      final part = mockSections[i];
      if (only != null && only != part) continue;
      var n = paper.n[i];
      if (n == 0 || (part == 'listen' && !ttsReady())) continue;
      var sec = paper.min[i] * 60;
      if (short) {
        final m = math.max(3, (n / 3).round());
        sec = math.max(180, (sec * m / n / 60).round() * 60);
        n = m;
      }
      final mine = <Item>[];
      split(n, bctMix(part, L)).forEach((q, k) {
        for (var j = 0; j < k; j++) {
          final s = take((x) => switch (q) {
            'wo' => x.w != null && x.w!.length >= 3,
            'c' || 'ls' => x.wrong.length >= 3,
            'lj' => x.wrong.isNotEmpty,
            _ => true,
          });
          if (s == null) continue;
          final it = Item.q(s.word, q, part: part);
          switch (q) {
            case 'c' || 'ls':
              it.apply(gap(s));
            case 't' || 'lt':
              it.apply(meaning(s));
            case 'lj':
              final x = R() < 0.5 && s.wrong.isNotEmpty ? s.wrong[(R() * s.wrong.length).floor()] : null;
              it.apply(QMat(words: [x ?? s.word], ans: x == null ? 0 : 1));
            case 'wo':
              final p = s.w!;
              var sh = shuf(p);
              for (var k2 = 0; k2 < 4 && sh.join() == p.join(); k2++) {
                sh = shuf(p);
              }
              it.apply(QMat(parts: sh));
          }
          mine.add(it);
        }
      });
      if (mine.isEmpty) continue;
      items.addAll(mine);
      parts.add((k: part, n: mine.length, sec: sec));
    }
    return Mock(L, parts, items, parts.fold<int>(0, (a, p) => a + p.sec), !ttsReady(), short, book);
  }

  /// n split by weights (largest remainders first, ties in the given order)
  static Map<String, int> split(int n, Map<String, int> w) {
    final tot = w.values.fold<int>(0, (a, b) => a + b);
    final out = {for (final e in w.entries) e.key: n * e.value ~/ tot};
    var left = n - out.values.fold<int>(0, (a, b) => a + b);
    final rem = w.keys.toList()..sort((a, b) => (n * w[b]! % tot) - (n * w[a]! % tot));
    for (var i = 0; left > 0; i++, left--) {
      out[rem[i % rem.length]] = out[rem[i % rem.length]]! + 1;
    }
    return out;
  }

  /// the answer as the log keeps it: listening kinds count as listening, writing kinds as form
  static String logQ(String q) => const {'ls': 'l', 'lt': 'l', 'lj': 'l', 'wh': 'f', 'wo': 'c', 'u': 's', 'pm': 'p', 'lm': 'l'}[q] ?? q;

  Set<String>? _syl;
  static final _nonAlphaRe = RegExp('[^a-z]');
  static final _apostropheRe = RegExp("['’]");

  /// syllables in a word of pinyin (null when it doesn't read as pinyin); respects apostrophe boundaries (Xī'ān)
  int? sylCount(String w) {
    final syl = _syl ??= {
      for (final d in data)
        for (final x in d.s) plain(x).replaceAll(_nonAlphaRe, ''),
    }..remove('');
    int? countSeg(String seg) {
      final t = plain(seg).replaceAll(_nonAlphaRe, '');
      if (t.isEmpty) return 0;
      final best = List<int?>.filled(t.length + 1, null)..[0] = 0;
      for (var i = 0; i < t.length; i++) {
        if (best[i] == null) continue;
        for (var j = i + 1; j <= math.min(t.length, i + 6); j++) {
          if (syl.contains(t.substring(i, j)) && (best[j] == null || best[j]! > best[i]! + 1)) best[j] = best[i]! + 1;
        }
      }
      return best[t.length];
    }

    if (!_apostropheRe.hasMatch(w)) return countSeg(w);
    var total = 0;
    for (final seg in w.split(_apostropheRe)) {
      if (seg.isEmpty) continue;
      final n = countSeg(seg);
      if (n == null) return null;
      total += n;
    }
    return total;
  }

  static final _hz = RegExp(r'[一-鿿]');
  static final _endPunctRe = RegExp(r'[。！？!?.]+$');
  static final _badSentRe = RegExp(r'[、：；“”‘’（）;:"\s0-9a-zA-Z。！？!?]');
  static final _braceRe = RegExp('[{}]');
  static final _wsRe = RegExp(r'\s+');
  static const _after = {'的', '了', '着', '过', '吗', '呢', '吧', '啊', '们', '得', '地'};
  static const _before = {'这', '那', '一', '两', '几', '每', '很', '最', '不', '没', '也', '都', '还', '就', '太', '真', '更', '在', '把', '被', '给', '跟', '和', '对', '从'};

  static const _num = '零一二三四五六七八九十百千万两几半第';
  static const _place = {'边', '面', '里', '上', '下', '前', '后', '外', '内', '中'};
  Set<String>? _one, _known;

  /// the example sentence cut into words by its pinyin, then into a few pieces for sentence building (null when
  /// the sentence doesn't line up with its pinyin, has a question or exclamation mark inside, has a comma inside and
  /// [commas] is off, or gives fewer than three pieces). Numbers stay with their measure word, a name the pinyin
  /// spells syllable by syllable stays whole, a comma stays with the piece before it, and little words lean on the
  /// word they belong to.
  List<String>? pieces(Word d, int max, {bool commas = false}) {
    final zp = d.zp;
    var z = d.z.trim();
    if (zp == null || zp.isEmpty || !clozeOK(d)) return null;
    final end = _endPunctRe.firstMatch(z);
    if (end != null) z = z.substring(0, end.start);
    if (z.isEmpty || _badSentRe.hasMatch(z)) return null;
    final nComma = '，'.allMatches(z).length + ','.allMatches(z).length;
    if (nComma > 0 && (!commas || nComma > 2)) return null;
    final cs = chars(z);
    final words = <String>[];
    var i = 0;
    for (final tk in zp.replaceAll(_braceRe, '').split(_wsRe)) {
      final n = sylCount(tk);
      if (n == null || n == 0) continue;
      final b = StringBuffer();
      var k = 0;
      while (i < cs.length && k < n) {
        if (_hz.hasMatch(cs[i])) k++;
        b.write(cs[i++]);
      }
      if (k != n) return null;
      while (i < cs.length && (cs[i] == '，' || cs[i] == ',')) {
        b.write('，');
        i++;
      }
      words.add(b.toString());
    }
    if (i != cs.length || words.length < 3) return null;
    final one = _one ??= {for (final x in data) if (charLen(x.h) == 1) x.h, ..._after, ..._before, ..._num.split('')};
    bool comma(String w) => w.endsWith('，');
    String bare(String w) => w.replaceAll('，', '');
    // a name spelt syllable by syllable (雅 加 达): from the first to the last character that is no word of its own,
    // within a run of single characters, everything joins; a lone one takes a single neighbour that isn't a little word
    bool single(String w) => charLen(bare(w)) == 1;
    bool lone(String w) => single(w) && !one.contains(bare(w));
    bool little(String w) => _after.contains(bare(w)) || _before.contains(bare(w));
    final ws = <String>[];
    var j = 0;
    while (j < words.length) {
      if (!lone(words[j])) {
        ws.add(words[j++]);
        continue;
      }
      var e = j;
      for (var k = j + 1; k < words.length && single(words[k]) && !comma(words[k - 1]); k++) {
        if (lone(words[k])) e = k;
      }
      var st = j;
      if (e == j) {
        if (j + 1 < words.length && single(words[j + 1]) && !little(words[j + 1]) && !comma(words[j])) {
          e = j + 1;
        } else if (ws.isNotEmpty && single(ws.last) && !little(ws.last) && !comma(ws.last)) {
          st = j;
          ws[ws.length - 1] += words.sublist(j, e + 1).join();
          j = e + 1;
          continue;
        }
      }
      ws.add(words.sublist(st, e + 1).join());
      j = e + 1;
    }
    if (ws.any(lone)) return null;
    // single characters the pinyin split but the word list knows as one word (钱 包 → 钱包), and 上/下 + 个/周/月/星期
    final known = _known ??= {for (final x in data) x.h};
    for (var q = 0; q < ws.length - 1; q++) {
      if (comma(ws[q])) continue;
      for (var e = math.min(ws.length - 1, q + 2); e > q; e--) {
        final run = ws.sublist(q, e + 1);
        if (run.sublist(0, run.length - 1).any(comma)) continue;
        final joined = run.map(bare).join();
        final time = const {'上', '下', '这', '那'}.contains(bare(run[0])) &&
            (run.length == 2 && single(run[1]) && const {'周', '月', '次', '午'}.contains(bare(run[1])) ||
                run.length == 3 && bare(run[1]) == '个' && const {'月', '星期', '礼拜'}.contains(bare(run[2])));
        final allSingle = run.every(single);
        if ((allSingle && known.contains(joined)) || time) {
          ws.replaceRange(q, e + 1, [run.join()]);
          break;
        }
      }
    }
    // numbers: the digits together, then with the measure word after them (and 这/那/每 + 一 + 个 stays together)
    final nw = <String>[];
    for (final w in ws) {
      final bw = bare(w);
      final isNum = bw.isNotEmpty && bw.split('').every((c) => _num.contains(c));
      if (nw.isNotEmpty && !comma(nw.last) && bare(nw.last).split('').every((c) => _num.contains(c))) {
        nw[nw.length - 1] += w;
      } else {
        nw.add(w);
      }
      if (isNum && nw.length > 1 && !comma(nw[nw.length - 2]) && const {'这', '那', '每', '第'}.contains(nw[nw.length - 2])) {
        final last = nw.removeLast();
        nw[nw.length - 1] += last;
      }
    }
    // little words lean on a neighbour
    final out = <String>[];
    var glue = false;
    for (var q = 0; q < nw.length; q++) {
      final w = nw[q];
      final bw = bare(w);
      // a place word (边 上 里 …) after a noun belongs to it: 从东边, 在科学上
      final place = _place.contains(bw) && out.isNotEmpty && (q + 1 == nw.length || !single(nw[q + 1]));
      final detNum = out.isNotEmpty &&
          !comma(out.last) &&
          const {'这', '那', '每'}.contains(bare(out.last)) &&
          bw.isNotEmpty &&
          _num.contains(bw[0]);
      if (out.isNotEmpty && !comma(out.last) && (glue || detNum || _after.contains(bw) || place)) {
        out[out.length - 1] += w;
      } else {
        out.add(w);
      }
      glue = !comma(w) && _before.contains(bw) && bw != d.h;
    }
    // too many pieces: a one-character piece joins the word it belongs to first, then the shortest pair, never
    // across a comma while another choice is left
    // a one-character piece goes to the right (a verb takes its object: 有 三十个人, 到 那里), unless it is a little
    // word that leans left
    int cost(int k) {
      final a = out[k], b = out[k + 1];
      var c = charLen(a) + charLen(b) + (comma(a) ? 100 : 0);
      if (charLen(a) == 1 && !comma(a)) c -= 4;
      if (charLen(b) == 1 && _after.contains(b)) c -= 4;
      if (charLen(b) == 1 && !_after.contains(b) && k + 2 < out.length) c += 3;
      return c;
    }

    while (out.length > max) {
      var j = 0;
      for (var k = 1; k < out.length - 1; k++) {
        if (cost(k) < cost(j)) j = k;
      }
      out[j] += out.removeAt(j + 1);
    }
    return out.length >= 3 && out.toSet().length == out.length ? out : null;
  }

  static int piecesMax(int l) => l <= 3 ? 4 : (l == 4 ? 5 : 6);

  /// the paper being sat: HSK 1–3 papers give three options, 4–6 four (the BCT-style papers four)
  int mockL = 6;
  List<List<dynamic>> mocks = [];

  // ---------------------------------------------------------------- realms and the placement test
  Json? lvInfo;

  static bool _truthy(Object? v) => v != null && v != false && v != 0 && v != '' && !(v is double && v.isNaN);

  static bool okHist(Object? h) =>
      h is List &&
      h.length >= 2 &&
      h.length <= 4 &&
      isInt(h[0]) &&
      (h[0] as num) >= 0 &&
      (h[0] as num) <= 10 &&
      isFin(h[1]) &&
      (h.length < 3 || h[2] == 'test' || h[2] == 'bt') &&
      (h.length < 4 || const [1, 2, 3, 4].contains(h[3]));

  // ---------------------------------------------------------------- the placement test (v1.6, Josh: an exam)
  // 60 questions, each with a clock; "don't know" and running out of time are simply wrong; no level is shown.
  // Guessing is expected, so the chance of a lucky guess comes from the question itself (1 in the number of
  // options; next to none for typing and for putting a sentence in order), and the levels from HSK 4 up ask for
  // typing, listening and building sentences that a guess can't pass.
  static const ptN = 60, ptK = 2.4, ptSlip = 0.04;
  static const ptDQ = {'m': -0.3, 'f': 0.0, 's': 0.1, 'c': 0.2, 'lm': 0.1, 'p': 0.3, 'pm': 0.5, 'wo': 0.3};
  /// question kinds per level and how often each comes (a weight); listening needs the phone's voice
  static const ptMix = {
    1: {'m': 1, 'f': 1, 's': 1},
    2: {'m': 1, 'f': 1, 's': 1},
    3: {'m': 1, 'f': 1, 's': 1, 'c': 1, 'wo': 1},
    4: {'p': 2, 'lm': 1, 'c': 1, 'wo': 1},
    5: {'pm': 2, 'lm': 1, 'c': 1, 'wo': 1},
    6: {'pm': 2, 'lm': 1, 'c': 1, 'wo': 1},
  };
  /// seconds per question kind
  static int ptSec(String q) => const {'p': 30, 'pm': 35, 'wo': 45, 'lm': 25}[q] ?? 20;
  static int ptOpts(int l) => l >= 4 ? 6 : 4;
  static int ptMinPieces(int l) => l >= 5 ? 5 : 4;
  static final List<double> grid = List.generate(71, (i) => i / 10);
  static const plv = [1, 2, 3, 4, 5, 6];
  Map<int, List<Word>>? _pb;
  bool ptTts = true; // the screen says whether the phone can speak; without it listening becomes typing

  static const _ptTimeWords = ['今天', '明天', '昨天', '现在', '以前', '以后', '最近', '每天', '早上', '晚上', '刚才', '周末', '去年',
    '明年', '今年', '上午', '下午', '后来', '将来', '当时', '平时', '中午', '这时', '那时', '马上', '已经', '突然', '终于', '其实', '当然',
    '也许', '可能', '下周', '上周', '下个月', '上个月', '这次', '那天', '每周'];
  static const _ptPreps = ['在', '跟', '给', '对', '从', '向', '往', '为', '和', '把', '被', '比', '离', '按照', '关于', '通过', '除了'];

  /// a sentence fit for building in the placement test: enough pieces, and only one right order (no time word that
  /// could also stand before or after the subject, no two phrases that could swap places)
  final Map<String, List<String>?> _ptPiecesCache = {};

  /// how likely a guess is right for this question
  static double ptGuess(Item it) {
    if (it.q == 'p' || it.q == 'pm') return 0.02;
    if (it.q == 'wo') return 0.02;
    // a clever guess: some wrong options can be ruled out (half of three, a third of five)
    final n = it.words?.length ?? it.tones?.length ?? 4;
    return math.min(0.5, 1.5 / math.max(2, n));
  }

  /// questions a level needs before it can be passed (clearly-below-ability levels need only a quick check)
  static int ptNeed(int l) => l >= 5 ? 10 : (l == 4 ? 6 : 5);
  static int _ptNeedAt(int l, double geL) => l <= 3 && geL >= 0.99 ? 2 : ptNeed(l);

  /// a level still short of questions: below its need, below the estimate and not yet passed, or (near the estimate) in
  /// the grey zone, 55–90 % right, and below the most it may get, so a lucky streak doesn't decide it
  static bool ptShort(PtState st, int l, double mean, [double geL = 0]) {
    final its = st.items.where((x) => x.l == l).toList();
    if (its.length < _ptNeedAt(l, geL)) return true;
    final r = its.where((x) => x.r == 'ok').length / its.length;
    // below the estimate: a level is done once it is passed; a slip there (1 of 2 wrong) gets more questions, or one
    // slip on an easy level would keep a strong learner at the start
    if (l < mean.floor()) return r < (l >= 5 ? 0.8 : 0.75) && its.length < (l >= 5 ? 16 : 12);
    return r > 0.55 && r < 0.9 && its.length < (l >= 5 ? 16 : 12);
  }

  static double pKnow(double th, double b) => 1 / (1 + math.exp(-ptK * (th - b)));

  /// Compound typed-pinyin + meaning ('pm') compounds slip risk across two responses (~1 - 0.96^2 = 0.078).
  static double ptSlipFor(String? q) => q == 'pm' ? 0.08 : ptSlip;

  /// right: knew it (and didn't slip) or guessed it; anything else (wrong, don't know, out of time) is wrong
  static double likelihood(bool ok, double pk, double g, [double slip = ptSlip]) =>
      ok ? pk * (1 - slip) + (1 - pk) * g : pk * slip + (1 - pk) * (1 - g);

  // ---------------------------------------------------------------- weekly test, stages
  static const week = 7 * 1440;
  List<int> tests = [];

  // ---------------------------------------------------------------- the tribulation
  static const strikes = [
    Strike('shi', '识', 'shí', 'm', 5),
    Strike('yi', '忆', 'yì', 'p', 5),
    Strike('ting', '听', 'tīng', 'l', 5, tts: true),
    Strike('du', '读', 'dú', 'c', 5),
    Strike('yu', '语', 'yǔ', 'wo', 5),
    Strike('su', '速', 'sù', 'm', 8, timed: true),
    Strike('fan', '译', 'yì', 't', 5, band: true),
  ];
  static double cutOf(int l) => l >= 7 ? 0.85 : (l >= 5 ? 0.8 : 0.75);
  static int limitOf(int l) => l <= 3 ? 6 : (l <= 6 ? 5 : 4);
  static const gradeNames = ['', '下品', '中品', '上品', '完美'];

  /// the most recent skill answer of a word: true right, false wrong, null none
  static bool? lastOk(Mem e) {
    var t = -1.0, g = 0.0;
    for (final k in const ['m', 'f', 's']) {
      final se = e.sk(k);
      if (se != null && se[2] > t) {
        t = se[2];
        g = se[3];
      }
    }
    return t < 0 ? null : g > 1;
  }

  // ---------------------------------------------------------------- cultivation days, meditation days, challenge
  List<int> rest = [];
  /// JS new Date((day·1440 + TZ)·6e4 + EPOCH).getDay(): the weekday of that local day (1 Jan 2026 was a Thursday)
  int weekday(int day) => (day + 4) % 7;

  bool isRest(int day) => rest.contains(weekday(day));
  void setRest(List a) {
    final l = a.where((x) => isInt(x) && (x as num) >= 0 && x <= 6).map((x) => (x as num).toInt()).toList();
    rest = l.length > 2 ? l.sublist(0, 2) : l;
    ls.set('xc_rest', rest);
  }

  List<int> days0 = [];

  /// days with practice: from the answer log, plus the days a restored backup code brought
  Set<int> studyDays() {
    final s = <int>{...days0};
    for (final e in logA) {
      if (e.f & 16 == 0) s.add(dayOf(e.t));
    }
    for (final e in logR) {
      if (e.f & 16 == 0) s.add(dayOf(e.t));
    }
    return s;
  }

  /// days a streak charm (护身符, app/rewards.dart) kept: they hold the run like a practice day, nothing else
  Set<int> keep = {};

  /// consecutive days of cultivation: a practice day counts; a meditation day and one free day a week keep the run
  ({int days, bool today}) streak() {
    final s = studyDays();
    if (s.isEmpty) return (days: 0, today: false);
    final today = dayOf(now());
    var d = s.contains(today) ? today : today - 1;
    var n = 0, grace = -99;
    for (var k = 0; k < 3650; k++, d--) {
      if (s.contains(d) || keep.contains(d)) {
        n++;
        continue;
      }
      if (isRest(d)) {
        n++;
        continue;
      }
      if (grace - d >= 7 || grace == -99) {
        grace = d;
        n++;
        continue;
      }
      break;
    }
    while (n > 0 && !s.contains(d + 1) && d + 1 < today) {
      d++;
      n--;
    }
    return (days: n, today: s.contains(today));
  }

  /// the day the run of [streak] broke at (the first day back it could not cover), or null with no practice
  int? streakGap() {
    final s = studyDays();
    if (s.isEmpty) return null;
    final today = dayOf(now());
    var d = s.contains(today) ? today : today - 1;
    var grace = -99;
    for (var k = 0; k < 3650; k++, d--) {
      if (s.contains(d) || keep.contains(d) || isRest(d)) continue;
      if (grace - d >= 7 || grace == -99) {
        grace = d;
        continue;
      }
      return d;
    }
    return null;
  }

  Json game = {};
  static const skq = {
    'm': ['m', 'cm'],
    'f': ['f', 'c'],
    's': ['s', 'l', 'cs'],
  };

  /// today's challenge: the weakest skill, a target a bit above the last 7 days (answers ×1.15, accuracy +10)
  Json challenge() {
    final today = dayOf(now());
    final ch = game['chal'];
    if (ch is! Map || ch['day'] != today) {
      final cnt = {'m': 0, 'f': 0, 's': 0}, ok = {'m': 0, 'f': 0, 's': 0};
      final days = <int>{};
      _forEachLogRev((e) {
        final d = dayOf(e.t);
        if (d >= today) return true;
        if (today - d > 7) return false;
        if (e.f & 24 != 0) return true;
        for (final k in skq.keys) {
          if (skq[k]!.contains(e.q)) {
            cnt[k] = cnt[k]! + 1;
            if (e.g > 1) ok[k] = ok[k]! + 1;
            days.add(d);
          }
        }
        return true;
      });
      double? acc(String k) => cnt[k]! >= 8 ? ok[k]! / cnt[k]! : null;
      var k = 'm';
      final cand = sorted(['s', 'f', 'm'].where((x) => acc(x) != null), (a, b) => acc(a)! - acc(b)!);
      if (cand.isNotEmpty) {
        k = cand[0];
      } else if (cnt['m']! >= 8) {
        k = 'f';
      }
      final perDay = days.isNotEmpty ? cnt[k]! / days.length : 0.0;
      final nn = jsRound((perDay * 1.15) / 5) * 5;
      game['chal'] = {
        'day': today,
        'k': k,
        'n': cl(nn == 0 ? 10 : nn, 10, 30).toInt(),
        'a': acc(k) == null ? 75 : cl(jsRound((acc(k)! * 100 + 10) / 5) * 5, 70, 95).toInt(),
        'done': false,
      };
      ls.set('xc_game', game);
    }
    final c = game['chal'] as Map;
    var n = 0, o = 0;
    _forEachLogRev((e) {
      if (dayOf(e.t) != today) return false;
      if (e.f & 24 != 0) return true;
      if (skq[c['k']]!.contains(e.q)) {
        n++;
        if (e.g > 1) o++;
      }
      return true;
    });
    final acc = n > 0 ? jsRound((o / n) * 100) : 0;
    final done = n >= (c['n'] as num) && acc >= (c['a'] as num);
    if (done && c['done'] != true) {
      c['done'] = true;
      game['chalN'] = ((game['chalN'] as num?) ?? 0) + 1;
      ls.set('xc_game', game);
    }
    return {...c, 'cnt': n, 'acc': acc, 'done': c['done'] == true || done, 'total': (game['chalN'] as num?) ?? 0};
  }

  // ---------------------------------------------------------------- rest: the memory model's own numbers
  /// what one more right answer adds to a word's memory now vs after a night's sleep vs after 2 days (in days)
  ({double now, double day, double two, double S})? restGain() {
    final e = mem.values.where((x) => x.w[1] >= 1).toList();
    if (e.isEmpty) return null;
    double med(List<double> a) {
      final b = sorted(a, byNum);
      return b[b.length >> 1];
    }

    final d = med(e.map((x) => x.w[0]).toList()), s = med(e.map((x) => x.w[1]).toList());
    const t0 = 1000000;
    double g(int dt) => step([d, s, t0.toDouble()], 3, t0 + dt)[1] - s;
    return (now: g(10), day: g(1440), two: g(2880), S: s);
  }

  ({int n, double now, double later}) gainList(Iterable<Word> words) {
    var a = 0.0, b = 0.0;
    var n = 0;
    final t = now();
    for (final d in words) {
      final e = mem[d.id];
      if (e == null || dayOf(e.w[2].toInt()) != dayOf(t)) continue;
      n++;
      a += step(e.w, 3, t)[1] - e.w[1];
      b += step(e.w, 3, e.w[2] + 1440 * 1.5)[1] - e.w[1];
    }
    return (n: n, now: a, later: b);
  }

  /// days since the last practice and how much is still remembered
  ({int gap, int? recall})? sinceLast() {
    int? lastT;
    _forEachLogRev((e) {
      if (e.f & 16 == 0) {
        lastT = e.t;
        return false;
      }
      return true;
    });
    if (lastT == null) return null;
    final gap = dayOf(now()) - dayOf(lastT!);
    var rs = 0.0;
    var rn = 0;
    final t = now();
    for (final e in mem.values) {
      rs += rNowE(e, t);
      rn++;
    }
    return (gap: gap, recall: rn > 0 ? jsRound((rs / rn) * 100) : null);
  }

  // ---------------------------------------------------------------- the five elements
  static const daoA = 20;
  ({int n, int c, double score}) daoStat() {
    final l = allLog(), t0 = now() - 90 * 1440;
    final open = <String, int>{};
    var n = 0, c = 0;
    for (final e in l) {
      if (e.t < t0 || e.f & 16 != 0) continue;
      final id = e.id, q = e.q, f = e.f;
      if (f & 2 != 0 && (q == 'cm' || q == 'cs')) {
        n++;
        if (e.g > 1) c++;
        open.remove(id);
        continue;
      }
      if (f & 2 != 0 && f & 1 != 0) {
        open.remove(id);
        open[id] = e.t;
        continue;
      }
      if (open.containsKey(id) && (quiz.contains(q) || q == 'cn') && f & 32 == 0) {
        final t = open.remove(id)!;
        if (e.t - t <= 14 * 1440) {
          n++;
          if (e.g > 1) c++;
        }
      }
    }
    return (n: n, c: c, score: (c + daoA / 2) / (n + daoA));
  }

  Json soul() {
    final t = now(), r = realm();
    final l = r < 1 ? baseLevel() : realmLevel(r);
    final st = stage(r < 1 ? l : r);
    final es = mem.values.toList();
    var x = 0.0;
    for (final e in es) {
      x += math.min(e.w[1], 365);
    }
    var rs = 0.0;
    for (final d in by(l)) {
      final e = mem[d.id];
      if (e != null) rs += rNowE(e, t);
    }
    final ks = sorted(
      es.where((e) => (e.k ?? 0) != 0 && e.i != 0).map((e) => (e.k! - e.i) / 1440).where((v) => v >= 0),
      byNum,
    );
    final dao = daoStat();
    int? v(num? y) => y == null ? null : jsRound(cl(y, 0, 100));
    return {
      'L': l,
      'root': v(st != null ? st.share * 100 : (es.isNotEmpty ? 0 : null)),
      'cult': v((100 * math.log(1 + x / 100)) / math.log(1 + (data.length * 120) / 100)),
      'cultDays': jsRound(x),
      'sense': v(es.isNotEmpty ? (rs / by(l).length) * 100 : null),
      'senseN': jsRound(rs),
      'senseOf': by(l).length,
      'dao': v(dao.n >= 5 ? dao.score * 100 : null),
      'daoN': dao.n,
      'daoOk': dao.c,
      'insight': v(ks.length >= 10 ? (100 * (30 - ks[ks.length >> 1])) / 26 : null),
      'insightDays': ks.length >= 10 ? jsRound(ks[ks.length >> 1]) : null,
      'words': es.length,
    };
  }

  // ---------------------------------------------------------------- guidance
  static final double solidS = math.pow(121, 0.5) - 1;

  // ---------------------------------------------------------------- goals and the daily plan
  static final _goalDateRe = RegExp(r'^\d{4}-\d\d-\d\d$');

  static String isoDay(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// new words a day when no goal asks for a number: ten while the words learned ask for at most 40 reviews a day, then
  /// fewer, none from 90 (audit, 24 Dec 2026: always ten made 300 questions a day within two months for who forgets a
  /// lot). Once few reviews wait there are still [freeNewLeast], so who knows many words does not stand still, up to
  /// [freeNewStop] reviews a day
  static int freeNew(int due, double load) {
    if (!easeNew) return 10;
    final n = cl(jsRound(10 * (freeNewNone - load) / (freeNewNone - freeNewFull)), 0, 10).toInt();
    return due <= freeNewFull && load < freeNewStop ? math.max(n, freeNewLeast) : n;
  }

  static const freeNewFull = 40, freeNewNone = 90, freeNewLeast = 3, freeNewStop = 130;

  /// off only where the engine is compared with its reference recordings
  static bool easeNew = true;

  // ---------------------------------------------------------------- personalising the model (see learn_opt.dart)
  static const minFit = 100;
  bool _fitting = false;
  int _optGen = 0;

  /// the gate opened and the sealed words joined the word list: drop everything built from it
  void bandAdded() {
    _wd = null;
    _pb = null;
    _ix = null;
    _tp = null;
    _charS = null;
    _byMeaning = null;
    _ptPiecesCache.clear();
  }

  // ---------------------------------------------------------------- backup, reset, history
  Map<String, Mem> exportMem() {
    flush();
    return mem;
  }

  /// extra: ids of sealed words that are not loaded yet (a code from a learner past the gate)
  Map<String, Mem>? importMem(Object? o, [Set<String>? extra]) {
    if (o is! Map) return null;
    final out = <String, Mem>{};
    o.forEach((id, v) {
      if (!idx.containsKey(id) && !(extra != null && extra.contains(id))) return;
      final c = cleanEntry(v);
      if (c != null) out['$id'] = c;
    });
    return out;
  }

  static bool _validWList(Object? w) {
    if (w is! List || (w.length != 19 && w.length != fsrs.paramCount)) return false;
    for (var i = 0; i < w.length; i++) {
      if (!isFin(w[i]) || (w[i] as num) < lb(i) || (w[i] as num) > ub(i)) return false;
    }
    return true;
  }

  void replace(Map<String, Mem>? m, {Object? goal_ = const _Missing(), Object? w, Object? wm}) {
    _optGen++;
    mem = m ?? {};
    if (goal_ is! _Missing) {
      goal = validGoal(goal_) ? Map<String, dynamic>.from(goal_ as Map) : null;
      ls.set('xc_goal', goal);
    }
    if (wm is Map && _validWList(wm['w'])) {
      W = fsrs.normalizeW((wm['w'] as List).map((x) => (x as num).toDouble()).toList());
      wMeta = {
        'w': W,
        'n': isFin(wm['n']) ? jsRound(wm['n'] as num) : 0,
        'at': isFin(wm['at']) ? jsRound(wm['at'] as num) : now(),
        if (isFin(wm['ll'])) 'll': r3(wm['ll'] as num),
        if (isFin(wm['ll0'])) 'll0': r3(wm['ll0'] as num),
      };
      ls.set('xc_w', wMeta);
    } else if (_validWList(w)) {
      W = fsrs.normalizeW((w as List).map((x) => (x as num).toDouble()).toList());
      wMeta = {'w': W, 'n': 0, 'at': now()};
      ls.set('xc_w', wMeta);
    } else {
      W = List.of(fsrs.w0);
      wMeta = null;
      ls.remove('xc_w');
    }
    _confMap = null;
    _charS = null;
    _last = null;
    sync(forceWrite: true);
  }

  static double lb(int i) => fsrs.lb[i];
  static double ub(int i) => fsrs.ub[i];

  void forget(String id) {
    mem.remove(id);
    _charS = null;
    _saveMem();
  }

  /// Clears answer logs only (used before applying a backup restore so old local logs don't mix with restored data).
  void clearLogs() {
    _optGen++;
    logR = [];
    logA = [];
    _logCache = null;
    _confMap = null;
    _medCache.clear();
    _last = null;
    ls.set('xc_log', []);
    ls.set('xc_logA', []);
    ls.remove('xc_fit');
  }

  /// Restores answer logs from a HUHU2 file/cloud backup or merged log list (capped at 30,000 entries).
  void restoreLogs(List<LogE> entries) {
    _optGen++;
    final sorted = List<LogE>.of(entries)..sort((a, b) => a.t.compareTo(b.t));
    final trimmed = sorted.length > 30000 ? sorted.sublist(sorted.length - 30000) : sorted;
    if (trimmed.length >= 2000) {
      final split = trimmed.length - 1000;
      logA = trimmed.sublist(0, split);
      logR = trimmed.sublist(split);
    } else {
      logA = [];
      logR = trimmed;
    }
    _logCache = null;
    _confMap = null;
    _medCache.clear();
    _last = null;
    ls.put('xc_logA', encodeLog(logA));
    ls.put('xc_log', encodeLog(logR));
  }

  void clearLog() {
    clearLogs();
    ls.remove('xc_bctl');
    W = List.of(fsrs.w0);
    wMeta = null;
    ls.remove('xc_w');
    days0 = [];
    ls.remove('xc_days');
    skillW = {'m': 0, 'f': 0, 's': 0};
  }

  void setGoal(Object? g) {
    goal = validGoal(g) ? Map<String, dynamic>.from(g as Map) : null;
    ls.set('xc_goal', goal);
  }

  void testsReset() {
    tests = [];
    ls.set('xc_tests', tests);
  }

  Mem? memOf(String id) => mem[id];
  bool has(String id) => mem.containsKey(id);
  double rNow(String id) => rNowE(mem[id], now());
  double? nextDue(String id) {
    final e = mem[id];
    if (e == null) return null;
    return (e.w[2] + fsrs.ivl(e.w[1], dr(), _decay) * 1440 - now()) / 1440;
  }

  List<double>? get params => wMeta != null ? W : null;
  int today() => dayOf(now());

  // ---------------------------------------------------------------- start
  void _init() {
    final o = ls.get('xc_w', null);
    if (o is Map && _validWList(o['w'])) {
      W = fsrs.normalizeW((o['w'] as List).map((x) => (x as num).toDouble()).toList());
      wMeta = Map<String, dynamic>.from(o)..['w'] = W;
    }
    final m = ls.get('xc_mem', null);
    final raw = m is Map ? m : const {};
    final g = ls.get('xc_goal', null);
    goal = validGoal(g) ? Map<String, dynamic>.from(g as Map) : null;
    final lr = ls.get('xc_log', []), la = ls.get('xc_logA', []);
    logR = lr is List ? lr.map(LogE.fromJson).whereType<LogE>().toList() : [];
    logA = la is List ? la.map(LogE.fromJson).whereType<LogE>().toList() : [];
    mem = {};
    raw.forEach((id, e) {
      final c = idx.containsKey(id) ? cleanEntry(e) : null;
      if (c != null) mem['$id'] = c;
    });
    final a = ls.get('xc_amb', []);
    amb = a is List ? a.map((x) => '$x').toSet() : {};
    _loadStats();
    final mk = ls.get('xc_mock', []);
    mocks = mk is List ? mk.whereType<List<dynamic>>().toList() : [];
    final li = ls.get('xc_lvl', null);
    lvInfo = li is Map && li['lv'] is num && li['lv'] >= 1 && li['lv'] <= 9 ? Map<String, dynamic>.from(li) : null;
    if (lvInfo != null && realm() == 7 && lvInfo!['src'] == 'bt' && !_truthy(lvInfo!['gate'])) {
      lvInfo!['gate'] = now();
      ls.set('xc_lvl', lvInfo);
    }
    final ts = ls.get('xc_tests', []);
    tests = ts is List ? ts.whereType<num>().map((x) => x.toInt()).toList() : [];
    if (tests.isEmpty && lvInfo != null && lvInfo!['src'] == 'test' && isFin(lvInfo!['at'])) {
      tests = [(lvInfo!['at'] as num).toInt()];
    }
    final rs = ls.get('xc_rest', []);
    final rl = rs is List ? rs.where((x) => isInt(x) && (x as num) >= 0 && x <= 6).map((x) => (x as num).toInt()).toList() : <int>[];
    rest = rl.length > 2 ? rl.sublist(0, 2) : rl;
    final ds = ls.get('xc_days', []);
    days0 = ds is List ? ds.where(isInt).map((x) => (x as num).toInt()).toList() : [];
    final gm = ls.get('xc_game', {});
    game = gm is Map ? Map<String, dynamic>.from(gm) : {};
    sync();
    updWeak();
  }
}

class _Missing {
  const _Missing();
}

/// typed pinyin in decomposed form (a vowel followed by a combining tone mark) → the composed letters (JS NFC)
String composePinyin(String s) {
  if (!s.runes.any((r) => r >= 0x300 && r <= 0x36F)) return s;
  const comb = {0x304: 0, 0x301: 1, 0x30C: 2, 0x300: 3};
  const vow = {
    'a': 'āáǎà', 'e': 'ēéěè', 'i': 'īíǐì', 'o': 'ōóǒò', 'u': 'ūúǔù', 'ü': 'ǖǘǚǜ', //
    'A': 'ĀÁǍÀ', 'E': 'ĒÉĚÈ', 'I': 'ĪÍǏÌ', 'O': 'ŌÓǑÒ', 'U': 'ŪÚǓÙ', 'Ü': 'ǕǗǙǛ',
  };
  final out = <String>[];
  for (final r in s.runes) {
    if (r == 0x308 && out.isNotEmpty && (out.last == 'u' || out.last == 'U')) {
      out[out.length - 1] = out.last == 'u' ? 'ü' : 'Ü';
      continue;
    }
    final c = comb[r];
    if (c != null && out.isNotEmpty && vow.containsKey(out.last)) {
      out[out.length - 1] = vow[out.last]![c];
      continue;
    }
    // syllabic n / m: only the marks that exist as letters (ń ň ǹ, ḿ)
    final nm = c == null || out.isEmpty ? null : const {'n': ['', 'ń', 'ň', 'ǹ'], 'm': ['', 'ḿ', '', '']}[out.last]?[c];
    if (nm != null && nm.isNotEmpty) {
      out[out.length - 1] = nm;
      continue;
    }
    out.add(String.fromCharCode(r));
  }
  return out.join();
}
