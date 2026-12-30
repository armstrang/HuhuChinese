// One right answer in every question of the lessons and the skip tests, in four languages; the questions that stood
// aside for the pictures are asked again; wrong options do not repeat (audit, 24 Dec 2026).
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/chapter_quiz.dart';
import 'package:xueci/app/chapter_test.dart';
import 'package:xueci/app/distinct.dart';
import 'package:xueci/app/grammar.dart';
import 'package:xueci/app/lesson.dart';
import 'package:xueci/app/me.dart' show Me;
import 'package:xueci/app/syllabus.dart';
import 'package:xueci/data/words.dart';

import 'lesson_test.dart' show bootLesson;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('lessons: no option means or sounds the same as the answer; notices and readings are asked', () async {
    final a = await bootLesson();
    final raw = json.decode(File('assets/data/lesson.json').readAsStringSync()) as Map;
    final book = LessonBook.cur = LessonBook(LessonBook.parseBlocks(Me.filler(a).fillTree(raw)), const {}, const {1, 2, 3, 4, 5, 6});
    final bad = <String>[];
    var asked = 0, notices = 0, thin = 0;
    final kinds = <QKind, int>{};
    for (final lang in ['id', 'en', 'th', 'vi']) {
      a.vocab.setLang(lang);
      a.lang = lang;
      final byHan = LessonLex.of(a).byHan;
      for (var lv = 1; lv <= 6; lv++) {
        for (final ch in SyllabusEngine.chaptersFor(a, lv)) {
          final l = LessonBuilder.build(a, ch, book: book)!;
          for (var seed = 1; seed <= 2; seed++) {
            for (final s in LStage.values) {
              final z = ChapterQuiz.stage(a, l, s, seed: seed, pics: true);
              final all = [for (final q in z.items) ...[q, ...q.parts]];
              if (s == LStage.paham && l.block.notice != null) {
                expect(z.items.where((q) => q.kind == QKind.notice).length, l.block.notice!.qs.length, reason: ch.id);
                notices++;
              }
              for (final q in all) {
                if (q.opts.isEmpty) continue;
                asked++;
                kinds[q.kind] = (kinds[q.kind] ?? 0) + 1;
                final w = q.w;
                if (w == null) continue;
                for (var i = 0; i < q.opts.length; i++) {
                  if (i == q.ans) continue;
                  final x = byHan[q.opts[i]];
                  final wrong = switch (q.kind) {
                    QKind.listen || QKind.pinyin => x != null && Distinct.sameSound(x, w),
                    QKind.word || QKind.gap || QKind.fill => x != null && Distinct.sameMeaning(a, x, w),
                    QKind.mean => Distinct.clash(q.opts[i], a.m1(w)),
                    _ => false,
                  };
                  if (wrong) bad.add('$lang ${ch.id} ${q.kind.name} ${w.h}: ${q.opts}');
                }
                if ({QKind.listen, QKind.mean, QKind.word, QKind.gap, QKind.fill, QKind.pinyin}.contains(q.kind) && q.opts.length < 3) thin++;
              }
            }
          }
        }
      }
    }
    // ignore: avoid_print
    print('$asked questions, ${bad.length} unfair, $thin with two options, $notices notices; $kinds');
    // ignore: avoid_print
    bad.take(15).forEach(print);
    expect(bad, isEmpty);
    expect(thin, lessThan(asked ~/ 100));
    expect(notices, 60 * 2 * 4);
  }, timeout: const Timeout(Duration(minutes: 12)));

  test('skip tests: one right answer, a wrong option at most twice, no pattern gap two words fit', () async {
    final a = await bootLesson();
    await a.ensureGram();
    await a.ensureBct();
    var most = 0, thrice = 0, n = 0;
    void check(SkipTest x, String id) {
      for (var seed = 1; seed <= 3; seed++) {
        final qs = x.build(a, random: math.Random(seed));
        expect(qs.length, SkipTest.count, reason: id);
        final used = <String, int>{};
        for (final q in qs) {
          for (var i = 0; i < q.options.length; i++) {
            if (i == q.answer) continue;
            if (q.kind == SkipKind.gap) {
              expect(Distinct.alike(q.options[i], q.options[q.answer]), isFalse, reason: '$id ${q.options}');
              continue;
            }
            used[q.options[i]] = (used[q.options[i]] ?? 0) + 1;
            if (q.word case final Word w when q.kind == SkipKind.hanzi) {
              final o = a.vocab.data.where((d) => d.h == q.options[i]).first;
              expect(Distinct.sameMeaning(a, o, w), isFalse, reason: '$id ${q.options}');
            }
          }
        }
        n++;
        final m = used.values.fold(0, math.max);
        most = math.max(most, m);
        if (m > 2) thrice++;
      }
    }

    for (var lv = 1; lv <= 6; lv++) {
      for (final c in SyllabusEngine.chaptersFor(a, lv)) {
        check(SkipTest.chapter(c), c.id);
      }
    }
    for (final bk in ['a', 'b']) {
      for (final m in SyllabusEngine.bctModulesFor(a, bk)) {
        check(SkipTest.module(m), m.id);
      }
    }
    // ignore: avoid_print
    print('$n skip tests: a wrong option stands in at most $most questions; $thrice tests with three');
    expect(thrice, 0);
  }, timeout: const Timeout(Duration(minutes: 6)));

  test('grammar gaps keep three wrong options without a word that fits as well', () async {
    final a = await bootLesson();
    await a.ensureGram();
    var made = 0, none = 0;
    for (final GPoint p in a.gram!.pts.where((p) => p.practisable && p.l <= 6)) {
      for (final d in a.gpr.sentences(p).take(3)) {
        if (p.keySpanIn(d.z) == null) continue;
        final g = a.gpr.gap(p, d);
        if (g == null) {
          // (a sentence that says its word again would show the answer: left out on purpose)
          if (p.keySpanIn(d.z)!.$1.allMatches(d.z).length < 2) none++;
          continue;
        }
        made++;
        expect(g.opts.toSet().length, 4);
        for (final o in g.opts) {
          if (o != g.opts[g.ans]) expect(Distinct.alike(o, g.opts[g.ans]), isFalse, reason: '${d.z} ${g.opts}');
        }
      }
    }
    // ignore: avoid_print
    print('grammar gaps: $made made, $none left out');
    expect(none, 0);
  });
}
