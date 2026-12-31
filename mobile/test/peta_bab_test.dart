// The Chapter Map after its audit (Josh, 24 Dec 2026): the change-level test, the map's level, the skip test, Stage 0,
// what a finished chapter looks like, the end of a level, the BCT gate. Shots: test/goldens/pb-*
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/first_steps.dart';
import 'package:xueci/app/chapter_test.dart';
import 'package:xueci/app/distinct.dart';
import 'package:xueci/app/lesson.dart';
import 'package:xueci/app/syllabus.dart';
import 'package:xueci/app/syllabus_i18n.dart';
import 'package:xueci/engine/learn.dart';
import 'package:xueci/ui/calm_kit.dart';
import 'package:xueci/ui/chapter_test.dart';
import 'package:xueci/ui/first_lesson.dart';
import 'package:xueci/ui/shell.dart';
import 'package:xueci/ui/syllabus_scroll.dart';

import 'dna_test.dart' show close, looks, open, steps;
import 'screens_test.dart' show bootApp, loadFonts, sample;

const _phone = Size(412, 892);

Future<void> snap(WidgetTester t, String n) async {
  await t.runAsync(() => Future.delayed(const Duration(milliseconds: 80)));
  await steps(t, 10);
  app.toastV.value = null;
  await steps(t, 8);
  await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/pb-$n.png'));
}

Future<void> tapText(WidgetTester t, String s) async {
  await t.ensureVisible(find.text(s).last);
  await steps(t, 4);
  await t.tap(find.text(s).hitTestable().last);
  await steps(t, 26);
}

Future<void> boot(WidgetTester t, {String ui = '"light"', String lang = 'id', bool fresh = false}) => t.runAsync(() async {
  await bootApp({if (!fresh) ...sample(), 'hsk16_theme': ui, 'xc_onb': '1'}, lang: lang);
  await app.ensureGram();
  await app.ensureDailyTalk();
  await app.ensureBct();
});

/// a learner at HSK [r]; the placement was long ago
void realm(int r) => app.lm.setRealm(r, 'test', {'m': r - 1, 'per': const [1, 0, 0, 0, 0, 0], 'pt': [app.lm.now() - 60 * 1440]});

void skipAll(int lv, [int n = 99]) {
  for (final c in SyllabusEngine.chaptersFor(app, lv).take(n)) {
    SyllabusEngine.passChapterTestOut(app, c, known: c.pillarWords.take(7)); // (as a passed test does)
  }
}

Finder station(int n) => find.bySemanticsLabel(RegExp('^Bab $n,'));

void main() {
  setUpAll(loadFonts);

  testWidgets('the change-level test opens long after the placement, and never lowers the level', (t) async {
    await boot(t);
    realm(2);
    expect(app.lm.ptOpen(), isNull);
    await open(t, _phone, 1, () => app.go('syllabus'));
    await t.tap(find.text('4'));
    await steps(t, 24);
    expect(find.text(app.mapc.levelLocked(4)), findsOneWidget);
    expect(find.textContaining('""'), findsNothing);
    await snap(t, 'level4');
    await tapText(t, app.mapc.jumpT);
    expect(app.screen, 'placement');
    expect(find.text(app.mapc.jumpRule), findsOneWidget);
    await snap(t, 'jump');
    await tapText(t, app.t.ptBegin);
    expect(find.text(app.t.ptBegin), findsNothing);
    // opened by mistake: nothing is spent (its 14 days start when it is finished or left after ten answers)
    expect(SyllabusEngine.realmJumpDaysLeft(app), 0);
    await close(t);
  });

  test('a change-level test only lifts the realm', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await bootApp({...sample()}, lang: 'id');
    realm(4);
    PtResult res(int m) {
      final st = app.lm.ptStart();
      for (var i = 0; i < 6; i++) {
        final it = app.lm.ptNext(st)!;
        app.lm.ptAnswer(st, it, m > 0 ? 'ok' : 'ng');
      }
      final r = app.lm.ptResult(st);
      return PtResult(m, r.lv, r.mean, r.sd, r.per, r.right, r.idk, r.n, lvN: r.lvN, lvOk: r.lvOk);
    }

    expect(app.lm.placementJump(res(1)), isFalse);
    expect(app.lm.realm(), 4);
    expect(app.lm.placementJump(res(4)), isTrue);
    expect(app.lm.realm(), 5);
  });

  test('the learner stays at their own chapter whatever level the word list shows', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await bootApp({}, lang: 'id');
    await app.ensureGram();
    for (final w in SyllabusEngine.chaptersFor(app, 1).first.words.take(20)) {
      app.lm.answer(w, Ans('m', true, ms: 1500));
    }
    app.setLevel(3);
    final s = SyllabusEngine.activeSnapshot(app);
    expect((s.level, s.hskChapter?.id), (1, 'h1-01'));
    expect(SyllabusEngine.activeChapterNewWords(app).every((w) => w.l == 1), isTrue);
  });

  testWidgets('the map opens where the learner stands; back from a lesson it keeps its level', (t) async {
    await boot(t);
    realm(2);
    await open(t, _phone, 1, () => app.go('syllabus'));
    await t.tap(find.bySemanticsLabel(RegExp('^HSK 1, ')));
    await steps(t, 20);
    expect(app.mapLv, 1);
    app.go('grammar');
    await steps(t, 20);
    app.go('syllabus');
    await steps(t, 20);
    expect(app.mapLv, 1);
    app.go('home');
    await steps(t, 20);
    app.lm.setRealm(3, 'bt');
    app.go('syllabus');
    await steps(t, 30);
    expect(app.mapLv, isNull);
    expect(find.bySemanticsLabel(SyllabusCopy('id').scrollLabel('HSK 3')), findsOneWidget);
    await close(t);
  });

  test('the skip test asks only what the chapter teaches, four choices, other questions every time', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await bootApp({...sample()}, lang: 'id');
    await app.ensureGram();
    await app.ensureBct();
    var tests = 0;
    void check(SkipTest x, bool Function(SkipQuestion q) taught, String id) {
      final a = x.build(app, random: math.Random(1)), b = x.build(app, random: math.Random(2));
      tests++;
      expect(a.length, SkipTest.count, reason: id);
      expect(a.map((q) => q.prompt).join(), isNot(b.map((q) => q.prompt).join()), reason: id);
      for (final q in [...a, ...b]) {
        expect(taught(q), isTrue, reason: '$id ${q.prompt}');
        expect(q.options.toSet().length, 4, reason: '$id ${q.prompt} ${q.options}');
        expect(q.answer, inInclusiveRange(0, 3));
        if (q.kind == SkipKind.meaning) {
          for (var i = 0; i < 4; i++) {
            if (i != q.answer) expect(Distinct.clash(q.options[i], q.options[q.answer]), isFalse, reason: '$id ${q.options}');
          }
        }
      }
    }

    for (var lv = 1; lv <= 6; lv++) {
      for (final c in SyllabusEngine.chaptersFor(app, lv)) {
        check(SkipTest.chapter(c), (q) => q.word != null ? c.pillarWords.contains(q.word) : c.grammar.contains(q.point), c.id);
      }
    }
    for (final bk in ['a', 'b']) {
      for (final m in SyllabusEngine.bctModulesFor(app, bk)) {
        check(SkipTest.module(m), (q) => q.bct != null ? m.core.contains(q.bct) : m.grammar.contains(q.point), m.id);
      }
    }
    expect(tests, 96 + 16);
    // no bank, no questions: never a free pass
    final m = SyllabusEngine.bctModulesFor(app, 'a').first;
    app.lm.bct = null;
    expect(SkipTest.module(m).build(app).where((q) => q.bct != null), isEmpty);
    SyllabusEngine.clearCache();
  });

  for (final (name, ui, size, scale) in looks) {
    final lang = switch (name) { 'small' => 'vi', 'dark' => 'th', _ => 'id' };
    testWidgets('skip test $name', (t) async {
      await boot(t, ui: ui, lang: lang);
      realm(2);
      skipSeed = math.Random(4);
      addTearDown(() => skipSeed = null);
      await open(t, size, scale, () => app.go('syllabus'));
      await tapText(t, app.calm.skipChapter);
      await snap(t, 'test-open-$name');
      await tapText(t, app.mapc.testGo);
      SkipTestPageState st() => t.state(find.byType(SkipTestPage));
      await snap(t, 'test-q-$name');
      // a double tap answers one question
      final first = find.text(st().qs[0].options[0]).last;
      await t.tap(first);
      await t.pump(const Duration(milliseconds: 40));
      await t.tap(first, warnIfMissed: false);
      await steps(t, 14);
      expect(st().picks.length, 1);
      final gapAt = st().qs.indexWhere((q) => q.kind == SkipKind.gap);
      var shot = false; // the first try only: the second one asks other questions
      Future<void> answer(bool Function(int i) right) async {
        while (st().at < st().qs.length) {
          final i = st().at, q = st().qs[i];
          if (i == gapAt && !shot) {
            shot = true;
            await snap(t, 'test-gap-$name');
          }
          await t.ensureVisible(find.text(q.options[right(i) ? q.answer : (q.answer + 1) % 4]).last);
          await t.tap(find.text(q.options[right(i) ? q.answer : (q.answer + 1) % 4]).last);
          await steps(t, 14);
        }
      }

      await answer((i) => i.isEven);
      expect(find.text(app.dna.notYet), findsOneWidget);
      expect(find.byType(LaoshiAdvice), findsOneWidget);
      await snap(t, 'test-fail-$name');
      expect(SyllabusEngine.progressFor(app, 2).first.state, ChapterState.active);
      await tapText(t, app.mapc.again);
      await answer((i) => i != 1);
      expect(find.text(app.dna.passed), findsOneWidget);
      await snap(t, 'test-pass-$name');
      await tapText(t, app.mapc.toMap);
      final p = SyllabusEngine.progressFor(app, 2);
      expect((p[0].state, p[0].learned, p[1].state), (ChapterState.done, false, ChapterState.active));
      await snap(t, 'after-skip-$name');
      await close(t);
    });

    testWidgets('seals, the gate, the end of a level $name', (t) async {
      await boot(t, ui: ui, lang: lang);
      realm(2);
      final cs = SyllabusEngine.chaptersFor(app, 2);
      final day = app.lm.today();
      // 1 skipped, 2 learned, 3 sealed 好, 4 learned and its revisit due, 5 open
      SyllabusEngine.passChapterTestOut(app, cs[0]);
      app.note['sl'] = {
        cs[1].id: (LessonMark(st: LessonMarks.steps, d: day, rv: day + 3)..s6 = 63).toJson(),
        cs[2].id: (LessonMark(st: LessonMarks.steps, d: day - 9, ok: true)..s6 = 63).toJson(),
        cs[3].id: (LessonMark(st: LessonMarks.steps, d: day - 9, rv: day - 1)..s6 = 63).toJson(),
      };
      SyllabusEngine.clearCache();
      await open(t, size, scale, () => app.go('syllabus'));
      final scroll = t.widget<HandScroll>(find.byType(HandScroll));
      expect([for (final s in scroll.stations.take(4)) (s.look, s.due)],
          [(SealLook.skipped, false), (SealLook.learned, false), (SealLook.good, false), (SealLook.learned, true)]);
      scroll.stations[1].onTap();
      await steps(t, 24);
      expect(find.text(app.mapc.backIn(3)), findsOneWidget);
      await snap(t, 'seals-$name');
      scroll.stations[0].onTap();
      await steps(t, 24);
      expect(find.text(app.mapc.skipped), findsOneWidget);
      await snap(t, 'skipped-$name');
      // a locked chapter says what opens it, and its button leads there
      scroll.stations[8].onTap();
      await steps(t, 24);
      expect(find.text(app.mapc.locked(cs[7].titleOf(app.lang))), findsOneWidget);
      await snap(t, 'locked-$name');
      await tapText(t, app.mapc.toOpen);
      expect(find.text(cs[4].titleOf(app.lang)), findsWidgets);
      scroll.onGate();
      await steps(t, 24);
      expect(find.text(app.mapc.up(3)), findsOneWidget);
      skipAll(2);
      app.go('home');
      await steps(t, 24);
      expect(SyllabusEngine.activeSnapshot(app).levelDone, isTrue);
      expect(find.text(app.mapc.allDone(2)), findsOneWidget);
      await snap(t, 'end-home-$name');
      app.go('syllabus');
      await steps(t, 24);
      expect(find.text(app.mapc.allDone(2)), findsOneWidget);
      await snap(t, 'end-map-$name');
      await tapText(t, app.mapc.strengthen);
      expect(['quiz', 'card'], contains(app.screen));
      await close(t);
    });

    testWidgets('stage 0 $name', (t) async {
      await boot(t, ui: ui, lang: lang, fresh: true);
      final copy = SyllabusCopy(app.lang);
      // a new learner's map opens at HSK 1; Stage 0 is a tap away
      await open(t, size, scale, () => app.go('syllabus'));
      expect(find.bySemanticsLabel(copy.scrollLabel('HSK 1')), findsOneWidget);
      await t.tap(find.text('0').hitTestable().first);
      await steps(t, 30);
      await snap(t, 'stage0-map-$name');
      await tapText(t, copy.openLesson);
      await steps(t, 20);
      // (its pages are played one by one in first_steps_test)
      final p = t.state<FirstLessonPageState>(find.byType(FirstLessonPage));
      expect(SyllabusEngine.stage0Flags(app), everyElement(isFalse));
      for (var i = 0; i < SyllabusEngine.stage0Total; i++) {
        expect(p.at, i);
        p.jump(i, p.pages.length - 1);
        p.next();
        await steps(t, 30);
        expect(SyllabusEngine.stage0Flags(app)[i], isTrue);
        await tapText(t, i < 5 ? app.first.next(app.first.lesson(i + 1).$1) : app.mapc.fromStage0(1));
      }
      // the last one leads to HSK 1
      expect(app.mapLv, 1);
      expect(find.bySemanticsLabel(copy.scrollLabel('HSK 1')), findsOneWidget);
      await snap(t, 'stage0-after-$name');
      await close(t);
    });

    testWidgets('BCT gate and card $name', (t) async {
      await boot(t, ui: ui, lang: lang);
      app.study = 'bct';
      addTearDown(() => app.study = 'hsk');
      await open(t, size, scale, () => app.go('syllabus'));
      // the module's button opens its lesson, like a chapter's
      expect(find.text(app.t.lsStart), findsOneWidget);
      await snap(t, 'bct-$name');
      t.widget<HandScroll>(find.byType(HandScroll)).onGate();
      await steps(t, 24);
      expect(find.text(app.mapc.bctNeed(app.bctInfo.toNext)), findsOneWidget);
      expect(find.text(app.mapc.jumpT), findsNothing);
      await snap(t, 'bct-gate-$name');
      await close(t);
    });
  }

  testWidgets('no realm yet: the end of HSK 1 leads to the placement test', (t) async {
    await boot(t, fresh: true);
    skipAll(1);
    await open(t, _phone, 1, () => app.go('home'));
    expect(find.text(app.mapc.allDone(1)), findsOneWidget);
    await tapText(t, app.mapc.placeGo);
    expect(app.screen, 'placement');
    await close(t);
  });

  testWidgets('HSK missions are no BCT speaking, a skipped chapter is no speaking at all', (t) async {
    await boot(t);
    app.study = 'bct';
    final before = SyllabusEngine.computeFiveSkills(app).asList;
    app.study = 'hsk';
    final hsk = SyllabusEngine.computeFiveSkills(app);
    for (final c in SyllabusEngine.chaptersFor(app, 1).take(9)) {
      SyllabusEngine.markMissionDone(app, c.id);
      SyllabusEngine.markGrammarDone(app, c.id);
      SyllabusEngine.markStrokeBonusDone(app, c.id);
    }
    app.study = 'bct';
    expect(SyllabusEngine.computeFiveSkills(app).asList, before);
    app.study = 'hsk';
    SyllabusEngine.passChapterTestOut(app, SyllabusEngine.chaptersFor(app, 2).first);
    expect(SyllabusEngine.computeFiveSkills(app).speak, lessThanOrEqualTo(hsk.speak + 5));
    await close(t);
  });
}
