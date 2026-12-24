/// The test that skips a chapter or a BCT module (audit of the Chapter Map, 24 Dec 2026): ten questions, only on what
/// the chapter teaches (its core words and its patterns), other questions every time, four choices that look alike.
library;

import 'dart:math' as math;

import '../data/bct.dart';
import '../data/words.dart';
import '../engine/learn.dart' show Ans;
import 'app.dart';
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

  /// two meanings that could both be right are never offered together
  static bool clash(String x, String y) {
    Set<String> senses(String s) => {
      for (final v in s.toLowerCase().replaceAll(RegExp(r'\([^)]*\)|（[^）]*）'), ' ').split(RegExp(r'[;,/；，、]')))
        if (v.trim().isNotEmpty) v.trim(),
    };
    return senses(x).intersection(senses(y)).isNotEmpty;
  }

  List<SkipQuestion> _words(App a, math.Random rng, int n) {
    final c = ch!;
    final kinds = [SkipKind.meaning, SkipKind.hanzi, if (c.level <= 3) SkipKind.pinyin];
    final mates = a.by(c.level).toList()..shuffle(rng);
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
      // words that look or sound alike first, then the level's own
      final alike = [for (final x in a.lm.similar(w)) if (x.l <= c.level + 1) x].take(6).toList()..shuffle(rng);
      for (final x in [...alike.take(2), ...mates]) {
        if (opts.length == 4) break;
        final v = val(x);
        if (x.h == w.h || v.isEmpty || opts.contains(v) || clash(a.m1(x), a.m1(w))) continue;
        if (kind == SkipKind.meaning && opts.any((o) => clash(o, v))) continue;
        opts.add(v);
      }
      if (opts.length < 4) continue;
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
    final mates = [for (final w in a.lm.bct?.words ?? const <BctW>[]) if (w.b == m.book) w]..shuffle(rng);
    final out = <SkipQuestion>[];
    var i = rng.nextInt(2);
    for (final w in m.core.toList()..shuffle(rng)) {
      if (out.length >= n) break;
      final kind = i.isEven ? SkipKind.meaning : SkipKind.hanzi;
      String val(BctW x) => kind == SkipKind.meaning ? bctMean(a, x) : x.h;
      final mean = bctMean(a, w), want = val(w);
      if (mean.isEmpty) continue;
      final opts = [want];
      // one that shares a character, then words as long as this one, then any
      final near = [for (final x in mates) if (x.h != w.h && x.h.runes.any(w.h.runes.contains)) x].take(1);
      final same = [for (final x in mates) if (x.h.length == w.h.length) x].take(12);
      for (final x in [...near, ...same, ...mates]) {
        if (opts.length == 4) break;
        final v = val(x);
        if (x.h == w.h || v.isEmpty || opts.contains(v) || clash(bctMean(a, x), mean)) continue;
        if (kind == SkipKind.meaning && opts.any((o) => clash(o, v))) continue;
        opts.add(v);
      }
      if (opts.length < 4) continue;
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
  void pass(App a, List<SkipQuestion> missed) {
    for (final q in missed) {
      if (q.word case final w? when !a.lm.mem.containsKey(w.id)) {
        a.lm.answer(w, Ans('m', false, ms: 1800, placement: true));
      }
      if (q.bct case final w? when !a.bprog.seen(w.h)) a.bprog.answer(w.h, false);
    }
    ch != null ? SyllabusEngine.passChapterTestOut(a, ch!) : SyllabusEngine.passBctModuleTestOut(a, mod!);
  }
}
