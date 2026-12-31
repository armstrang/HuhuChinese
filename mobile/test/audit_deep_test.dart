// The findings of the deep audit (24 Dec 2026) that no other test holds: the page that stays while Tests and HSKK change
// places, two reviews waiting on Home, where the path goes on, a level set by hand, the end of BCT, new words that ease
// off, what a passed skip test says about words. Shots: test/goldens/ad-*
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/chapter_quiz.dart';
import 'package:xueci/app/lesson.dart';
import 'package:xueci/app/syllabus.dart';
import 'package:xueci/app/syllabus_i18n.dart';
import 'package:xueci/engine/learn.dart';
import 'package:xueci/engine/model.dart' show Mem;
import 'package:xueci/ui/lesson.dart' show loadLesson;
import 'package:xueci/ui/level_end.dart';
import 'package:xueci/ui/shell.dart';
import 'package:xueci/ui/syllabus_scroll.dart';

import 'dna_test.dart' show close, looks, open, steps;
import 'peta_bab_test.dart' show boot, realm, skipAll, tapText;
import 'screens_test.dart' show loadFonts;

const _phone = Size(412, 892);

Future<void> snap(WidgetTester t, String n) async {
  await t.runAsync(() => Future.delayed(const Duration(milliseconds: 80)));
  await steps(t, 10);
  app.toastV.value = null;
  await steps(t, 8);
  await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/ad-$n.png'));
}

/// a revisit due and [n] missed questions of two chapters due
void twoReviews(int n) {
  final day = app.lm.today();
  final cs = SyllabusEngine.chaptersFor(app, 2);
  app.note['sl'] = {
    cs[0].id: (LessonMark(st: LessonMarks.steps, d: day - 4, rv: day - 1)..s6 = 63).toJson(),
    cs[1].id: (LessonMark(st: LessonMarks.steps, d: day - 1, rv: day + 2)..s6 = 63).toJson(),
  };
  app.note.remove(ReviewQueue.key);
  for (final (k, c) in cs.take(2).indexed) {
    final l = LessonBuilder.build(app, c, book: LessonBook.cur)!;
    for (final q in ChapterQuiz.stage(app, l, LStage.kata, seed: 3 + k).items.take(n ~/ 2)) {
      ReviewQueue.missed(app, l, q);
    }
  }
  for (final e in (app.note[ReviewQueue.key] as Map).values) {
    e['d'] = day - 1;
  }
  SyllabusEngine.clearCache();
}

void main() {
  setUpAll(loadFonts);

  testWidgets('Tests and HSKK change places with both pages drawn', (t) async {
    await boot(t);
    await open(t, _phone, 1, () => app.go('exam'));
    for (final s in ['hskk', 'exam', 'hskk', 'home', 'exam']) {
      app.go(s);
      for (var i = 0; i < 30; i++) {
        await t.pump(const Duration(milliseconds: 16));
        expect(t.takeException(), isNull, reason: 'to $s, frame $i');
      }
    }
    await close(t);
  });

  for (final (name, ui, size, scale) in looks) {
    final lang = switch (name) { 'small' => 'vi', 'dark' => 'th', _ => 'id' };
    testWidgets('a revisit and missed questions wait together $name', (t) async {
      await boot(t, ui: ui, lang: lang);
      realm(2);
      await t.runAsync(() => LessonBook.ensure(app.bundle));
      await t.runAsync(() => loadLesson(app, SyllabusEngine.chaptersFor(app, 2).first.id));
      twoReviews(6);
      await open(t, size, scale, () => app.go('home'));
      expect(find.text(app.mapc.twoWait), findsOneWidget);
      await snap(t, 'two-$name');
      await tapText(t, app.mapc.twoWait);
      expect(find.text(app.mapc.sealWay), findsOneWidget);
      await snap(t, 'two-sheet-$name');
      await tapText(t, app.mapc.roundT);
      await t.runAsync(() => Future.delayed(const Duration(milliseconds: 400)));
      await steps(t, 20);
      expect((app.screen, LessonNav.review), ('lesson', true));
      expect(find.textContaining(app.mapc.roundWhat(0).substring(2)), findsOneWidget);
      await snap(t, 'round-$name');
      LessonNav.review = false;
      await close(t);
    });
  }

  testWidgets('a round takes the longest waiting of every chapter', (t) async {
    await boot(t);
    realm(2);
    await t.runAsync(() => LessonBook.ensure(app.bundle));
    twoReviews(8);
    final r = ReviewQueue.round(app, (id) => LessonBuilder.build(app, SyllabusEngine.chaptersFor(app, 2).firstWhere((c) => c.id == id), book: LessonBook.cur));
    expect(r.map((x) => x.$3.ch.id).toSet().length, 2);
    expect(r.length, lessThanOrEqualTo(ReviewQueue.perRound));
    await t.pump(const Duration(seconds: 1));
  });

  testWidgets('a level set by hand before the realms: open for who studied there, closed for who did not', (t) async {
    await boot(t, fresh: true);
    void met(int l) {
      for (final w in app.by(l).take(30)) {
        app.lm.mem[w.id] = Mem(w: [5, 5, app.lm.now().toDouble()], i: 1);
      }
    }
    app.lm.lvInfo = {'lv': 6, 'src': 'manual', 't': app.lm.now()};
    SyllabusEngine.clearCache();
    expect(app.lm.baseLevel(), 1, reason: 'picked on the first day');
    expect(SyllabusEngine.progressFor(app, 6).first.state, ChapterState.locked);
    met(3);
    met(6);
    app.lm.lvInfo = {'lv': 3, 'src': 'manual', 't': app.lm.now()};
    SyllabusEngine.clearCache();
    expect(app.lm.realm(), 0);
    expect(SyllabusEngine.progressFor(app, 3).first.state, ChapterState.active);
    app.lm.lvInfo = {'lv': 6, 'src': 'manual', 't': app.lm.now()};
    SyllabusEngine.clearCache();
    for (final all in [false, true]) {
      if (all) skipAll(6);
      final e = levelEnd();
      expect('${e.title} ${e.line} ${e.cta}', isNot(contains('7')));
    }
    await t.pump(const Duration(seconds: 1));
  });

  testWidgets('the end of a level brings new words too; a passed skip test vouches only for what it asked', (t) async {
    await boot(t, fresh: true);
    realm(1);
    final c = SyllabusEngine.chaptersFor(app, 1).first;
    SyllabusEngine.passChapterTestOut(app, c, known: c.pillarWords.take(3));
    expect(app.lm.mem.length, 3);
    for (final w in app.by(1).take(30)) {
      app.lm.answer(w, Ans('m', false, ms: 2000));
    }
    final before = app.lm.mem.length;
    // (today's new words are used up: the weak ones are asked)
    strengthenLevel(1);
    expect(app.runner.pending?.mode ?? 'quiz', 'quiz');
    app.runner.pending = null;
    expect(before, greaterThan(20));
    await t.pump(const Duration(seconds: 1));
  });

  testWidgets('BCT: every module done, Home trains the whole book', (t) async {
    await boot(t);
    app.study = 'bct';
    addTearDown(() => app.study = 'hsk');
    for (final m in SyllabusEngine.bctModulesFor(app, 'a')) {
      SyllabusEngine.passBctModuleTestOut(app, m);
    }
    SyllabusEngine.clearCache();
    final s = SyllabusEngine.activeSnapshot(app);
    expect((s.levelDone, s.bctModule), (true, null));
    await open(t, _phone, 1, () => app.go('home'));
    expect(find.text(app.mapc.modulesDone), findsOneWidget);
    await snap(t, 'bct-end');
    app.go('syllabus');
    await steps(t, 24);
    t.widget<HandScroll>(find.byType(HandScroll)).onGate();
    await steps(t, 24);
    await tapText(t, SyllabusCopy(app.lang).trainVocab);
    expect(app.screen, 'home');
    await close(t);
  });

  testWidgets('a chapter finished before the lessons existed says so', (t) async {
    await boot(t);
    realm(2);
    final c = SyllabusEngine.chaptersFor(app, 2).first;
    app.note['sy'] = {...?(app.note['sy'] as Map?)?.cast<String, dynamic>(), 'dn': [c.id]};
    SyllabusEngine.clearCache();
    await open(t, _phone, 1, () => app.go('syllabus'));
    t.widget<HandScroll>(find.byType(HandScroll)).stations[0].onTap();
    await steps(t, 24);
    expect(find.text(app.mapc.doneBefore), findsOneWidget);
    expect(find.text(app.t.lsStart), findsNothing);
    await snap(t, 'old-done');
    await close(t);
  });

  test('new words ease off as the reviews of a day grow, and never stop for who knows many words', () {
    expect([for (final x in [0.0, 40.0, 65.0, 90.0]) LM.freeNew(100, x)], [10, 10, 5, 0]);
    expect(LM.freeNew(10, 95), LM.freeNewLeast);
    expect(LM.freeNew(10, 200), 0);
  });
}
