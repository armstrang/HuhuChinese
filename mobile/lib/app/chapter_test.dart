/// The test that skips a chapter or a BCT module (audit of the Chapter Map, 24 Dec 2026): ten questions, only on what
/// the chapter teaches (its core words and its patterns), other questions every time, four choices that look alike.
library;

import 'dart:math' as math;

import '../data/bct.dart';
import '../data/words.dart';
import '../engine/learn.dart' show Ans;
import 'app.dart';
import 'distinct.dart';
import 'grammar.dart';
import 'syllabus.dart';

enum SkipKind { meaning, hanzi, pinyin, gap }

class SkipQuestion {
  final SkipKind kind;
  final String prompt; // a hanzi word, a meaning, or a sentence with its gap
  final String sub; // the gap's translation; the pinyin beside a hanzi at HSK 1–2
  final List<String> options;
  final int answer;

  /// what the result names when it was missed: the word (or the whole sentence), how it is read, what it means
  final String han, py, mean;
  final Word? word;
  final BctW? bct;
  final GPoint? point;
  const SkipQuestion({
    required this.kind,
    required this.prompt,
    this.sub = '',
    required this.options,
    required this.answer,
    required this.han,
    this.py = '',
    required this.mean,
    this.word,
    this.bct,
    this.point,
  });
}

/// a chapter's or a module's skip test: its questions and what passing or missing does
class SkipTest {
  static const count = 10;
  static const patterns = 3;

  /// how many of [n] must be right: 80 %
  static int need(int n) => (n * .8).ceil();

  final SyllabusChapter? ch;
  final BctModule? mod;
  const SkipTest.chapter(SyllabusChapter this.ch) : mod = null;
  const SkipTest.module(BctModule this.mod) : ch = null;

  List<GPoint> get grammar => ch?.grammar ?? mod!.grammar;
  int get level => ch?.level ?? (mod!.book == 'b' ? 5 : 2);
  String titleOf(String lang) => ch?.titleOf(lang) ?? mod!.titleOf(lang);

  /// the questions of one try; too few to judge (a bank that is not loaded) = none
  List<SkipQuestion> build(App a, {math.Random? random}) {
    final rng = random ?? math.Random();
    final gaps = _gaps(a, rng);
    final words = ch != null ? _words(a, rng, count - gaps.length) : _bctWords(a, rng, count - gaps.length);
    if (words.length + gaps.length < 6) return const [];
    return [...words, ...gaps];
  }

  List<SkipQuestion> _gaps(App a, math.Random rng) {
    if (a.gram == null) return const [];
    final pr = a.gpr;
    final pts = [for (final p in grammar) if (p.practisable) p]..shuffle(rng);
    final out = <SkipQuestion>[];
    final used = <String>{};
    // every pattern once before one comes a second time
    for (var round = 0; round < 2 && out.length < patterns; round++) {
      for (final p in pts) {
        if (out.length >= patterns) break;
        for (final d in pr.sentences(p)..shuffle(rng)) {
          if (used.contains(d.z)) continue;
          final g = pr.gap(p, d, activeBook: mod != null ? 'bct' : null);
          if (g == null) continue;
          used.add(d.z);
          out.add(SkipQuestion(
            kind: SkipKind.gap,
            prompt: g.gapText,
            sub: a.tr(d),
            options: g.opts,
            answer: g.ans,
            han: d.z,
            mean: a.tr(d),
            point: p,
          ));
          break;
        }
      }
    }
    return out;
  }

  /// wrong options already used in this test: others come first, so none stands in three questions
  static List<T> _fresh<T>(Iterable<T> xs, Map<String, int> used, String Function(T) id, math.Random rng) {
    final l = xs.toList()..shuffle(rng);
    final at = {for (var i = 0; i < l.length; i++) id(l[i]): i};
    int n(T x) => used[id(x)] ?? 0;
    return l..sort((x, y) => n(x) != n(y) ? n(x) - n(y) : at[id(x)]! - at[id(y)]!);
  }

  List<SkipQuestion> _words(App a, math.Random rng, int n) {
    final c = ch!;
    final kinds = [SkipKind.meaning, SkipKind.hanzi, if (c.level <= 3) SkipKind.pinyin];
    final mates = a.by(c.level);
    final used = <String, int>{};
    final seen = <String>{};
    final pool = [for (final w in c.pillarWords.toList()..shuffle(rng)) if (seen.add(w.h)) w];
    final out = <SkipQuestion>[];
    var i = rng.nextInt(kinds.length);
    for (final w in pool) {
      if (out.length >= n) break;
      final kind = kinds[i % kinds.length];
      String val(Word x) => switch (kind) {
        SkipKind.meaning => a.m1(x),
        SkipKind.pinyin => x.p,
        _ => x.h,
      };
      final want = val(w);
      if (want.isEmpty || a.m1(w).isEmpty) continue;
      final opts = [want];
      final picked = <Word>[];
      // words that look or sound alike first, then the level's own
      final alike = [for (final x in a.lm.similar(w)) if (x.l <= c.level + 1) x].take(6);
      for (final x in [..._fresh(alike, used, (x) => x.id, rng).take(2), ..._fresh(mates, used, (x) => x.id, rng)]) {
        if (opts.length == 4) break;
        final v = val(x);
        if (x.h == w.h || v.isEmpty || opts.contains(v) || Distinct.sameMeaning(a, x, w)) continue;
        if (picked.any((o) => Distinct.sameMeaning(a, o, x))) continue;
        opts.add(v);
        picked.add(x);
      }
      if (opts.length < 4) continue;
      for (final x in picked) {
        used[x.id] = (used[x.id] ?? 0) + 1;
      }
      opts.shuffle(rng);
      i++;
      out.add(SkipQuestion(
        kind: kind,
        prompt: kind == SkipKind.hanzi ? a.m1(w) : w.h,
        sub: kind == SkipKind.meaning && c.level <= 2 ? w.p : (kind == SkipKind.pinyin ? a.m1(w) : ''),
        options: opts,
        answer: opts.indexOf(want),
        han: w.h,
        py: w.p,
        mean: a.m1(w),
        word: w,
      ));
    }
    return out;
  }

  static String bctMean(App a, BctW w) => w.t[a.lang] ?? w.t['en'] ?? w.t['id'] ?? '';

  List<SkipQuestion> _bctWords(App a, math.Random rng, int n) {
    final m = mod!;
    final mates = [for (final w in a.lm.bct?.words ?? const <BctW>[]) if (w.b == m.book) w];
    final used = <String, int>{};
    final out = <SkipQuestion>[];
    var i = rng.nextInt(2);
    for (final w in m.core.toList()..shuffle(rng)) {
      if (out.length >= n) break;
      final kind = i.isEven ? SkipKind.meaning : SkipKind.hanzi;
      String val(BctW x) => kind == SkipKind.meaning ? bctMean(a, x) : x.h;
      final mean = bctMean(a, w), want = val(w);
      if (mean.isEmpty) continue;
      final opts = [want];
      final picked = <BctW>[];
      final fresh = _fresh(mates, used, (x) => x.h, rng);
      // one that shares a character, then words as long as this one, then any
      final near = [for (final x in fresh) if (x.h != w.h && x.h.runes.any(w.h.runes.contains)) x].take(1);
      final same = [for (final x in fresh) if (x.h.length == w.h.length) x].take(12);
      for (final x in [...near, ...same, ...fresh]) {
        if (opts.length == 4) break;
        final v = val(x);
        if (x.h == w.h || v.isEmpty || opts.contains(v) || Distinct.clash(bctMean(a, x), mean) || Distinct.near(x.h, w.h)) continue;
        if (picked.any((o) => Distinct.clash(bctMean(a, o), bctMean(a, x)) || Distinct.near(o.h, x.h))) continue;
        opts.add(v);
        picked.add(x);
      }
      if (opts.length < 4) continue;
      for (final x in picked) {
        used[x.h] = (used[x.h] ?? 0) + 1;
      }
      opts.shuffle(rng);
      i++;
      out.add(SkipQuestion(
        kind: kind,
        prompt: kind == SkipKind.hanzi ? mean : w.h,
        sub: kind == SkipKind.meaning && m.book == 'a' ? w.p : '',
        options: opts,
        answer: opts.indexOf(want),
        han: w.h,
        py: w.p,
        mean: mean,
        bct: w,
      ));
    }
    return out;
  }

  /// passed: the chapter counts as skipped. The words the learner did not know come back in the reviews as missed
  void pass(App a, List<SkipQuestion> asked, List<SkipQuestion> missed) {
    for (final q in missed) {
      if (q.word case final w? when !a.lm.mem.containsKey(w.id)) {
        a.lm.answer(w, Ans('m', false, ms: 1800));
      }
      if (q.bct case final w? when !a.bprog.seen(w.h)) a.bprog.answer(w.h, false);
    }
    final right = asked.where((q) => !missed.contains(q));
    ch != null
        ? SyllabusEngine.passChapterTestOut(a, ch!, known: [for (final q in right) ?q.word])
        : SyllabusEngine.passBctModuleTestOut(a, mod!, known: [for (final q in right) ?q.bct]);
  }
}
