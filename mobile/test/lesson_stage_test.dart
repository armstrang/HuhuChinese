// plan v10 (Josh, Dec 2026): the chapter lesson in locked stages 识 听 法 懂 仿 写. A stage passes at 80 % (仿: every
// line 60+), a stage not passed is done again from its start, words are graded on the first try only, half-done
// chapters of the nine steps carry over, and backups stay readable by older versions.
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/backup.dart' show debugPayloadJson;
import 'package:xueci/app/chapter_quiz.dart';
import 'package:xueci/app/dikte.dart' show Dikte;
import 'package:xueci/app/lesson.dart';
import 'package:xueci/app/me.dart' show Me;
import 'package:xueci/app/native.dart';
import 'package:xueci/ui/motion.dart' show MD;
import 'package:xueci/ui/lesson/motion_fx.dart';
import 'package:xueci/app/haptics.dart';
import 'package:xueci/data/pinyin.dart' show plain, tone;
import 'package:xueci/data/progress_marks.dart';
import 'package:xueci/app/speech.dart' show isHan;
import 'package:xueci/app/syllabus.dart' show SyllabusEngine;
import 'package:xueci/ui/lesson.dart';
import 'package:xueci/ui/glass.dart' show Press, Th, palFor;
import 'package:xueci/ui/lesson/answers.dart';
import 'package:xueci/ui/lesson/close_step.dart';
import 'package:xueci/ui/lesson/common.dart' show lessonCanTalk;
import 'package:xueci/ui/lesson/stage_flow.dart';
import 'package:xueci/ui/shell.dart' show XueCiApp;

import 'lesson_shots_test.dart' show openLesson;
import 'lesson_test.dart' show bootLesson, chapter, fixtureBook;
import 'contrast_test.dart' show check;
import 'screens_test.dart' show loadFonts, sample, shot;

StageScreenState _st(WidgetTester t) => t.state<StageScreenState>(find.byType(StageScreen));

/// a phone of [size] dp from the start (a size changed later leaves the painting's pictures stretched)
void _phone(WidgetTester t, [Size size = const Size(412, 1000)]) {
  t.view.physicalSize = size * 2.625;
  t.view.devicePixelRatio = 2.625;
  addTearDown(t.view.reset);
}

Future<void> _pumps(WidgetTester t, [int n = 6]) async {
  for (var k = 0; k < n; k++) {
    await t.pump(const Duration(milliseconds: 200));
  }
}

Future<void> _tapText(WidgetTester t, String s) async {
  app.toastV.value = null; // the welcome-back note lies over the buttons
  await t.pump();
  final f = find.text(s);
  await t.ensureVisible(f.first);
  await t.pump();
  await t.tap(f.first, warnIfMissed: false);
  await _pumps(t, 3);
}

/// answers the open question: right, or wrong when [right] is false (a wrong choice, or "skip")
Future<void> _answer(WidgetTester t, {bool right = true}) async {
  final s = _st(t);
  final q = s.quiz.items[s.i];
  if (q.kind == QKind.shadow) {
    // the other person's line "types" a moment before it comes in
    await t.pump(const Duration(milliseconds: StageScreenState.typingMs + 100));
    await _tapText(t, right ? app.t.lsFollowed : app.t.lsSkipQ);
    return;
  }
  Future<void> tapPress(Finder within, String label) async {
    final f = find.descendant(of: within, matching: find.byWidgetPredicate((w) => w is Press && w.label == label));
    await t.ensureVisible(f.first);
    await t.tap(f.first, warnIfMissed: false);
    await t.pump(const Duration(milliseconds: 80));
  }

  if (!right) {
    await _tapText(t, app.t.lsSkipQ);
  } else if (q.kind == QKind.match) {
    for (final w in q.ws) {
      await tapPress(find.byType(MatchBox), w.h);
      await tapPress(find.byType(MatchBox), app.m1(w));
    }
    await _pumps(t, 2);
  } else if (q.kind == QKind.speed) {
    for (final part in q.parts) {
      final opts = find.descendant(of: find.byType(SpeedBox), matching: find.byType(Press));
      await t.ensureVisible(opts.at(part.ans));
      await t.tap(opts.at(part.ans), warnIfMissed: false);
      await t.pump(const Duration(milliseconds: 80));
    }
    await _pumps(t, 2);
  } else if (q.kind == QKind.drop) {
    await tapPress(find.byType(DropBox), '${app.t.lsGapHere} ${q.ans + 1}');
    await _pumps(t, 2);
  } else if (q.kind == QKind.dict) {
    await t.enterText(find.byType(TextField).first, q.dk!.syl.join(' '));
    await t.pump();
    await _tapText(t, app.t.lsCheck);
  } else if (!q.open) {
    final opts = find.descendant(of: find.byType(Choices), matching: find.byType(Press));
    await t.ensureVisible(opts.at(q.ans));
    await t.tap(opts.at(q.ans), warnIfMissed: false);
    await _pumps(t, 2);
  } else if (q.pieces.isNotEmpty) {
    for (final piece in q.pieces) {
      final f = find.descendant(
        of: find.byType(PiecesBox),
        matching: find.byWidgetPredicate((w) => w is Press && w.label == piece && w.onTap != null),
      );
      await t.ensureVisible(f.last);
      await t.tap(f.last, warnIfMissed: false);
      await t.pump(const Duration(milliseconds: 60));
    }
    await _pumps(t, 2);
  } else {
    final model = q.task?.model.zh ?? '';
    final say = q.kind == QKind.reply && model.isEmpty ? '${q.task!.kw.firstOrNull ?? ''}我知道了' : s.rightOf(q);
    await t.enterText(find.byType(TextField).first, say);
    await t.pump();

    await _tapText(t, app.t.lsCheck);
  }
  expect(s.ok, right, reason: '${q.kind} ${q.ask}');
  await _tapText(t, app.t.lsNext);
}

/// every question of the open stage, the first [wrong] of them wrong
Future<void> _runStage(WidgetTester t, {int wrong = 0}) async {
  final s = _st(t);
  final n = s.quiz.items.length;
  for (var k = 0; k < n; k++) {
    await _answer(t, right: k >= wrong);
  }
  expect(s.phase, StagePhase.result);
}

/// a golden of the open lesson on a [size] phone at [fs] text: the stage [s6] leaves open, started unless [start] is
/// false (past the 法 card), questions answered right until [until] holds; [then] runs before the picture
Future<void> _stageGolden(
  WidgetTester t,
  String name, {
  required String id,
  required int s6,
  required Map<String, String> saved,
  bool start = true,
  bool card = false,
  bool Function(StageScreenState s)? until,
  Future<void> Function()? then,
  Size size = const Size(412, 892),
  double fs = 1,
  bool listen = false,
  bool wait = true,
}) async {
  _phone(t, size);
  t.platformDispatcher.textScaleFactorTestValue = fs;
  addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
  await openLesson(t, id, 0, {...sample(), ...saved});
  app.note['back'] = app.lm.today(); // the welcome-back note is not part of these pictures
  if (listen) {
    app.canListen = true;
    addTearDown(() => app.canListen = false);
  }
  app.note['sl'] = {id: (LessonMark(d: app.lm.today(), st: 0)..s6 = s6).toJson()};
  app.go('lesson');
  await t.pumpWidget(const XueCiApp());
  await _pumps(t);
  if (start) {
    await _tapText(t, app.t.lsStStart);
    if (!card && find.text(app.t.lsPolaGo).evaluate().isNotEmpty) await _tapText(t, app.t.lsPolaGo);
    if (until != null) {
      for (var k = 0; k < 16 && _st(t).phase == StagePhase.run && !until(_st(t)); k++) {
        await _answer(t);
      }
      expect(until(_st(t)), isTrue, reason: '$name: the item was not found');
      await t.pump(const Duration(milliseconds: StageScreenState.typingMs + 100));
    }
  }
  if (then != null) await then();
  // the welcome-back note comes 0.9 s after the screen opens: let it come, then put it away
  if (wait) await t.pump(const Duration(milliseconds: 1000));
  app.toastV.value = null;
  await t.pump(Duration(milliseconds: wait ? 700 : 100));
  await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/lesson-v103/$name.png'));
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 8));
}

bool Function(StageScreenState) _kindIs(Set<QKind> ks) => (s) => s.phase == StagePhase.run && ks.contains(s.quiz.items[s.i].kind);

void main() {
  setUpAll(() async {
    await loadFonts();
  });

  test('half-done chapters of the nine steps carry over as stages; st stays on the old scale', () {
    expect(LessonMarks.stagesFromStep(0), 0);
    expect(LessonMarks.stagesFromStep(1), 0); // 景 and 识 started, nothing marked yet
    expect(LessonMarks.stagesFromStep(2), 1); // past 识 words: 识 Kenal kata
    expect(LessonMarks.stagesFromStep(3), 3); // past 仿 (the dialogue heard): + 听
    expect(LessonMarks.stagesFromStep(4), 7); // past 法: + 法
    expect(LessonMarks.stagesFromStep(7), 7);
    expect(LessonMarks.stagesFromStep(8), LessonMarks.allStages);
    expect(LessonMarks.stagesFromStep(9), LessonMarks.allStages);
    // the old step moves on as stages pass, so an older version opens near the same place
    expect([for (var n = 0; n <= 6; n++) LessonMarks.stepForStages(n)], [0, 2, 3, 4, 4, 4, 8]);
    for (var st = 0; st <= 8; st++) {
      final bits = LessonMarks.stagesFromStep(st);
      var row = 0;
      while (row < LessonMarks.stages && bits & (1 << row) != 0) {
        row++;
      }
      expect(LessonMarks.stepForStages(row), lessThanOrEqualTo(st == 1 ? 1 : st), reason: 'st $st never goes back');
    }
  });

  test('marks: s6/a6 saved only when set, merged as a union and a max, checked by the backup reader', () {
    final m = LessonMark(d: 300, st: 2);
    expect(m.toJson().containsKey('s6'), isFalse);
    expect(m.toJson().containsKey('a6'), isFalse);
    m.s6 = 5;
    m.a6[0] = 2;
    final j = m.toJson();
    expect(j['s6'], 5);
    expect(j['a6'], [2, 0, 0, 0, 0, 0]);
    expect(LessonMark.of(j)!.passed, 5 | 1);
    final merged = LessonMarks.merge(
      {'h1-01': {'st': 2, 'd': 300, 's6': 3, 'a6': [1, 4, 0, 0, 0, 0]}},
      {'h1-01': {'st': 4, 'd': 301, 's6': 8, 'a6': [2, 1, 0, 0, 0, 0]}},
    )!;
    final x = LessonMark.of(merged['h1-01'])!;
    expect(x.s6, 11);
    expect(x.a6.take(2), [2, 4]);
    expect(x.st, 4);
    // an older app reads st and ignores s6/a6; this app refuses broken ones like any other mark
    expect(validMarks('sl', {'h1-01': {'st': 3, 'd': 300, 's6': 7, 'a6': [1, 1, 1]}}), isTrue);
    expect(validMarks('sl', {'h1-01': {'st': 3, 'd': 300, 's6': 64}}), isFalse);
    expect(validMarks('sl', {'h1-01': {'st': 3, 'd': 300, 's6': -1}}), isFalse);
    expect(validMarks('sl', {'h1-01': {'st': 3, 'd': 300, 'a6': [1, 2, 3, 4, 5, 6, 7]}}), isFalse);
  });

  test('aids per level (plan v10.1): HSK 1–2 pinyin always, 3 tap = help, 4–6 none; BCT as HSK 1–2', () {
    expect([for (var lv = 1; lv <= 6; lv++) pinyinAid(lv)], [Aid.always, Aid.always, Aid.tapHelp, Aid.none, Aid.none, Aid.none]);
    expect([for (var lv = 1; lv <= 6; lv++) meaningAid(lv)],
        [Aid.afterHeard, Aid.afterHeard, Aid.tapHelp, Aid.none, Aid.none, Aid.none]);
    expect(pinyinAid(4, bct: true), Aid.always);
    expect(meaningAid(5, bct: true), Aid.afterHeard);
    expect(aidCosts(Aid.tapHelp, marked: true), isTrue);
    expect(aidCosts(Aid.tapHelp, marked: false), isFalse);
    expect(aidCosts(Aid.tapFree, marked: true), isFalse);
  });

  test('every HSK chapter builds its stages; the pass marks are 80 % rounded up (听 none, 仿 every line)', () async {
    final a = await bootLesson();
    expect(ChapterQuiz.needOf(LStage.kata, 2), 2);
    expect(ChapterQuiz.needOf(LStage.kata, 3), 3);
    expect(ChapterQuiz.needOf(LStage.kata, 5), 4);
    expect(ChapterQuiz.needOf(LStage.paham, 8), 7);
    expect(ChapterQuiz.needOf(LStage.paham, 10), 8);
    expect(ChapterQuiz.needOf(LStage.pola, 1), 1);
    expect(ChapterQuiz.shadowPass, 80);
    expect(ChapterQuiz.needOf(LStage.dengar, 0), 0);
    expect(ChapterQuiz.needOf(LStage.tiru, 7), 7);
    for (final id in ['h1-01', 'h2-05', 'h3-05', 'h4-01', 'h5-10', 'h6-20']) {
      final l = LessonBuilder.build(a, chapter(a, id), book: fixtureBook())!;
      final st = ChapterQuiz.present(a, l);
      expect(st.first, LStage.kata, reason: id);
      expect(st, containsAll([LStage.dengar, LStage.paham, LStage.tiru, LStage.rangkai]), reason: id);
      if (l.pattern != null) expect(st, contains(LStage.pola), reason: id);
      for (final s in st.where((s) => s != LStage.dengar)) {
        final q = ChapterQuiz.stage(a, l, s, seed: 2);
        expect(q.items, isNotEmpty, reason: '$id $s');
        // the mic is only for 仿 (plan v10): no other stage has a line to say
        expect(q.items.any((x) => x.kind == QKind.shadow), s == LStage.tiru, reason: '$id $s');
      }
      // 仿 says every line at HSK 1–3, the learner's own lines from HSK 4
      final tiru = ChapterQuiz.stage(a, l, LStage.tiru, seed: 2).items.length;
      final lines = l.dialogue.where((d) => d.zh.isNotEmpty && (l.ch.level < 4 || d.learner)).length;
      expect(tiru, lines, reason: id);
    }
  });

  testWidgets('a stage below 80 % is done again from its start; only the first try grades the words', (t) async {
    await openLesson(t, 'h1-01', 0, {...sample(), 'hsk16_theme': '"light"', 'xc_onb': '1'});
    app.note['sl'] = <String, dynamic>{};
    app.go('lesson');
    await t.pumpWidget(const XueCiApp());
    await _pumps(t);
    expect(find.byType(StageHead), findsOneWidget);
    var s = _st(t);
    expect(s.s, LStage.kata);
    expect(s.phase, StagePhase.intro);
    expect(find.text(app.t.lsPassNeed(s.need, s.quiz.items.length)), findsOneWidget);
    await _tapText(t, app.t.lsStStart);
    final n = s.quiz.items.length;
    final logBefore = app.lm.logR.length + app.lm.logA.length;
    await _runStage(t, wrong: n - s.need + 1);
    expect(find.text(app.dna.moreToPass(1)), findsOneWidget);
    expect(find.text(app.dna.backLater), findsWidgets, reason: 'the wrong ones are listed and come back');
    expect(LessonMarks.passedStages(app, 'h1-01') & 1, 0);
    final graded = app.lm.logR.length + app.lm.logA.length;
    expect(graded, greaterThan(logBefore), reason: 'the first try grades the words');
    await _tapText(t, app.dna.redoStep);
    s = _st(t);
    expect(s.phase, StagePhase.run);
    expect(s.i, 0);
    await _runStage(t);
    expect(app.lm.logR.length + app.lm.logA.length, graded, reason: 'a try again only checks');
    expect(find.text(app.t.lsResPass), findsOneWidget);
    expect(LessonMarks.passedStages(app, 'h1-01') & 1, 1);
    expect(LessonMarks.stageTries(app, 'h1-01')[0], 2);
    expect(LessonMarks.of(app, 'h1-01')!.st, 2, reason: 'an older version opens after its 识 step');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 8));
  });

  testWidgets('the whole lesson: 识 听 法 懂 仿 写 in order, then the end with the bonus role-play', (t) async {
    await openLesson(t, 'h3-05', 0, {...sample(), 'hsk16_theme': '"light"', 'xc_onb': '1'});
    app.note['sl'] = <String, dynamic>{};
    app.go('lesson');
    await t.pumpWidget(const XueCiApp());
    await _pumps(t);
    final seen = <LStage>[];
    for (var guard = 0; guard < 8 && find.byType(StageScreen).evaluate().isNotEmpty; guard++) {
      final s = _st(t);
      seen.add(s.s);
      await _tapText(t, app.t.lsStStart);
      if (s.s == LStage.dengar) {
        expect(_st(t).phase, StagePhase.listen);
        for (var k = 0; k < 40 && find.text(app.t.lsListenDone).evaluate().isEmpty; k++) {
          await _tapText(t, app.t.lsListenNext);
        }
        await _tapText(t, app.t.lsListenDone);
        continue;
      }
      if (s.s == LStage.pola) {
        expect(find.text(app.dna.fromStory), findsOneWidget);
        await _tapText(t, app.t.lsPolaGo);
      }
      await _runStage(t);
      expect(find.text(app.t.lsResPass), findsOneWidget, reason: '${s.s}');
      await _tapText(t, s.widget.last ? app.t.lsToEnd : app.t.lsGoNext);
    }
    expect(seen, [LStage.kata, LStage.dengar, LStage.pola, LStage.paham, LStage.tiru, LStage.rangkai]);
    expect(find.byType(CloseStep), findsOneWidget);
    final m = LessonMarks.of(app, 'h3-05')!;
    expect(m.finished, isTrue);
    expect(m.passed, LessonMarks.allStages);
    expect(m.rv, app.lm.today() + LessonMarks.revisitAfter, reason: 'the 回 revisit in three days still grants 好');
    expect(m.ok, isFalse);
    expect(find.text(app.dna.rolePlay), findsOneWidget);
    await _tapText(t, app.dna.rolePlay);
    expect(find.byType(StageScreen), findsNothing);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 8));
  });

  // the stages on screen: the opening over the scene, the 法 card, a question with its answer, a failed result
  final themes = <(String, Map<String, String>, Size)>[
    ('light', {'hsk16_theme': '"light"', 'xc_onb': '1'}, const Size(412, 892)),
    ('dark', {'xc_onb': '1'}, const Size(412, 892)),
    ('small', {'hsk16_theme': '"black"', 'xc_onb': '1'}, const Size(360, 640)),
  ];
  for (final (name, saved, size) in themes) {
    testWidgets('stage shots, $name', (t) async {
      await openLesson(t, 'h3-05', 0, {...sample(), ...saved});
      app.note['sl'] = <String, dynamic>{};
      await shot(t, 'stage-intro-$name', size: size, before: () => app.go('lesson'));
      // 法 opens once 识 and 听 are passed (an old step 3 carries them over)
      final m = LessonMark(d: app.lm.today(), st: 3);
      app.note['sl'] = {'h3-05': m.toJson()};
      await shot(
        t,
        'stage-pola-card-$name',
        size: size,
        before: () => app.go('lesson'),
        act: () async {
          await _pumps(t);
          await _tapText(t, app.t.lsStStart);
        },
      );
      await shot(
        t,
        'stage-item-wrong-$name',
        size: size,
        before: () => app.go('lesson'),
        act: () async {
          await _pumps(t);
          await _tapText(t, app.t.lsStStart);
          await _tapText(t, app.t.lsPolaGo);
          await _tapText(t, app.t.lsSkipQ);
        },
      );
      await shot(
        t,
        'stage-result-fail-$name',
        size: const Size(412, 1300),
        before: () => app.go('lesson'),
        act: () async {
          await _pumps(t);
          await _tapText(t, app.t.lsStStart);
          await _tapText(t, app.t.lsPolaGo);
          final n = _st(t).quiz.items.length;
          await _runStage(t, wrong: n);
        },
      );
    });
  }

  // the stages' own text keeps WCAG contrast in light, dark and true black: the path, the opening, the 法 card
  for (final theme in ['light', 'dark', 'black']) {
    testWidgets('contrast $theme: the stage path, the opening and the pattern card', (t) async {
      final key = GlobalKey();
      await openLesson(t, 'h3-05', 0, {...sample(), 'hsk16_theme': '"$theme"', 'xc_onb': '1'});
      app.note['sl'] = {'h3-05': LessonMark(d: app.lm.today(), st: 3).toJson()};
      t.view.physicalSize = const Size(412, 1400);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      app.go('lesson');
      await t.pumpWidget(RepaintBoundary(key: key, child: const XueCiApp()));
      await _pumps(t);
      final tt = app.t;
      final mine = <String>{
        for (final n in tt.lsSt) '$n',
        for (final n in tt.lsStWhat) '$n',
        tt.lsStepOf(3, 6),
        app.dna.fromStory,
        app.dna.tiruWhat,
      };
      bool ours(String x) => mine.contains(x) || x.contains(tt.lsPassNeed(4, 5)) || x.contains(app.dna.patOne);
      final a = (await check(t, key, '$theme/stage-intro')).where((x) => ours(x.text)).toList();
      expect(a, isEmpty, reason: a.join('\n'));
      await _tapText(t, tt.lsStStart);
      final b = (await check(t, key, '$theme/stage-pola')).where((x) => ours(x.text)).toList();
      expect(b, isEmpty, reason: b.join('\n'));
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 8));
    });
  }

  testWidgets('HSK 3: a meaning opened on a marked line of 仿 leaves it not passed; HSK 4 shows no aids', (t) async {
    await openLesson(t, 'h3-05', 0, {...sample(), 'hsk16_theme': '"light"', 'xc_onb': '1'});
    // 识 听 法 懂 passed: the lesson opens on 仿
    app.note['sl'] = {'h3-05': (LessonMark(d: app.lm.today(), st: 4)..s6 = 15).toJson()};
    app.go('lesson');
    await t.pumpWidget(const XueCiApp());
    await _pumps(t);
    expect(_st(t).s, LStage.tiru);
    await _tapText(t, app.t.lsStStart);
    await t.pump(const Duration(milliseconds: StageScreenState.typingMs + 100));
    expect(find.text(app.t.lsAidMean), findsWidgets);
    await _tapText(t, app.t.lsAidMean);
    expect(_st(t).helped, contains(0));
    await _tapText(t, app.t.lsFollowed);
    expect(_st(t).quiz.first[0], isFalse, reason: 'help opened: the line is not passed');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 8));

    await openLesson(t, 'h4-01', 0, {...sample(), 'hsk16_theme': '"light"', 'xc_onb': '1'});
    app.note['sl'] = {'h4-01': (LessonMark(d: app.lm.today(), st: 4)..s6 = 15).toJson()};
    app.go('lesson');
    await t.pumpWidget(const XueCiApp());
    await _pumps(t);
    await _tapText(t, app.t.lsStStart);
    await t.pump(const Duration(milliseconds: StageScreenState.typingMs + 100));
    expect(_st(t).s, LStage.tiru);
    expect(find.text(app.t.lsAidMean), findsNothing);
    expect(find.text(app.t.lsAidPy), findsNothing);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 8));
  });

  testWidgets('仿 Tiru: the line types, then the mic; a plain score; 80+ moves on by itself; the first try grades', (t) async {
    var say = '我';
    Native.callTest = (method, args) async => method == 'listenStart' ? json.encode([say]) : null;
    addTearDown(() => Native.callTest = null);
    await openLesson(t, 'h1-01', 0, {...sample(), 'hsk16_theme': '"light"', 'xc_onb': '1'});
    app.canListen = true;
    addTearDown(() => app.canListen = false);
    app.note['sl'] = {'h1-01': (LessonMark(d: app.lm.today(), st: 4)..s6 = 15).toJson()};
    app.go('lesson');
    await t.pumpWidget(const XueCiApp());
    await _pumps(t);
    expect(_st(t).s, LStage.tiru);
    await _tapText(t, app.t.lsStStart);
    final s = _st(t);
    // HSK 1 says every line; the first is the other person's: it "types" first, the mic comes after
    expect(s.quiz.items.length, greaterThanOrEqualTo(2));
    expect(s.typing, isTrue);
    expect(find.byType(TiruMic), findsNothing);
    await t.pump(const Duration(milliseconds: StageScreenState.typingMs + 100));
    expect(s.typing, isFalse);
    expect(find.byType(TiruMic), findsOneWidget);
    // a poor first try: a plain score under 80, the characters to say again, graded once
    final n = app.lm.allLog().length;
    await t.tap(find.descendant(of: find.byType(TiruMic), matching: find.byType(Press)).first, warnIfMissed: false);
    await t.pump(const Duration(milliseconds: 600));
    expect(s.best[0], lessThan(ChapterQuiz.shadowPass));
    expect(find.byType(TiruScore), findsOneWidget);
    expect(find.text(app.t.lsNotYetLbl), findsOneWidget);
    expect(find.text(app.dna.wholeAgain), findsOneWidget, reason: 'nearly every character: the line marks them itself');
    final graded = app.lm.allLog().length;
    expect(graded, greaterThanOrEqualTo(n));
    // a right try: 100, "Bagus", not graded again, and it moves on by itself
    say = s.quiz.items[0].ask;
    await t.tap(find.descendant(of: find.byType(TiruMic), matching: find.byType(Press)).first, warnIfMissed: false);
    await t.pump(const Duration(milliseconds: 600));
    expect(s.best[0], greaterThanOrEqualTo(ChapterQuiz.shadowPass));
    expect(find.text(app.t.lsGoodLbl), findsOneWidget);
    expect(app.lm.allLog().length, graded, reason: 'later tries are not graded');
    await t.pump(const Duration(milliseconds: StageScreenState.autoNextMs + 100));
    expect(s.i, 1, reason: 'a pass moves on by itself');
    expect(s.quiz.first[0], isTrue);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 8));
  });

  // audit 22 Dec 2026: one line that never reached 80 locked the lesson for good, and a redo asked every line again
  testWidgets('仿 Tiru: a redo asks only the open lines; after three tries a line may be carried and the stage passes', (t) async {
    var say = '我';
    Native.callTest = (method, args) async => method == 'listenStart' ? json.encode([say]) : null;
    addTearDown(() => Native.callTest = null);
    _phone(t, const Size(412, 1600));
    await openLesson(t, 'h1-01', 0, {...sample(), 'hsk16_theme': '"light"', 'xc_onb': '1'});
    app.canListen = true;
    addTearDown(() => app.canListen = false);
    app.note['sl'] = {'h1-01': (LessonMark(d: app.lm.today(), st: 4)..s6 = 15).toJson()};
    app.go('lesson');
    await t.pumpWidget(const XueCiApp());
    await _pumps(t);
    await _tapText(t, app.t.lsStStart);
    final s = _st(t);
    Future<void> ready() async {
      await t.pump(const Duration(milliseconds: StageScreenState.typingMs + 100));
      await t.pump(const Duration(milliseconds: 400));
    }

    Future<void> speak(String x) async {
      say = x;
      final mic = find.descendant(of: find.byKey(ValueKey('mic${s.tries}-${s.i}')), matching: find.byType(Press)).first;
      await t.ensureVisible(mic);
      await t.pump();
      await t.tap(mic, warnIfMissed: false);
      await t.pump(const Duration(milliseconds: 600));
    }

    final n = s.quiz.items.length;
    await ready();
    for (var k = 0; k < n; k++) {
      expect(s.i, k);
      if (k == 0 || k == 2) {
        // one poor try, then on: the line stays open
        await speak('我');
        expect(find.text(app.t.lsCarry), findsNothing);
        await _tapText(t, app.t.lsNext);
      } else {
        await speak(s.quiz.items[k].ask);
        await t.pump(const Duration(milliseconds: StageScreenState.autoNextMs + 100));
      }
      await ready();
    }
    expect(s.phase, StagePhase.result);
    expect(s.passed, isFalse);
    expect(s.open, [0, 2]);
    final kept = s.best[1];
    await _tapText(t, app.t.lsRedoLines(2));
    await ready();
    expect(s.i, 0);
    // said right now: on to the other open line, not to the next one
    await speak(s.quiz.items[0].ask);
    await t.pump(const Duration(milliseconds: StageScreenState.autoNextMs + 100));
    await ready();
    expect(s.i, 2);
    expect(s.best[1], kept, reason: 'a passed line keeps its score');
    // the second and the third try in all: now it may be carried
    await speak('我');
    expect(find.text(app.t.lsCarry), findsNothing);
    await speak('我');
    expect(find.text(app.t.lsCarry), findsOneWidget);
    await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/stage-tiru-carry.png'));
    await _tapText(t, app.t.lsCarry);
    expect(s.phase, StagePhase.result);
    expect(s.passed, isTrue);
    expect(s.carried, {2});
    expect(LessonMarks.passedStages(app, 'h1-01') & (1 << LStage.tiru.index), isNot(0));
    expect((app.note[ReviewQueue.key] as Map).values.any((e) => e['i']['a'] == s.quiz.items[2].ask), isTrue,
        reason: 'it comes back in the review');
    expect(find.text(app.t.lsGoNext), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 8));
  });

  test('every chapter and module: 法 and 写 leave room for one mistake; every line of 仿 fits the listening time', () async {
    final a = await bootLesson();
    await SyllabusEngine.loadExtras(a);
    await Dikte.load(a.bundle);
    for (final lang in ['id', 'en', 'th', 'vi']) {
      await a.setLang(lang);
      final ids = [
        for (var lv = 1; lv <= 6; lv++) for (final c in SyllabusEngine.chaptersFor(a, lv)) c.id,
        for (final b in ['a', 'b']) for (final m in SyllabusEngine.bctModulesFor(a, b)) m.id,
      ];
      expect(ids.length, 112);
      for (final id in ids) {
        final l = (await loadLesson(a, id))!;
        for (final seed in [1, 2]) {
          for (final s in [LStage.pola, LStage.rangkai]) {
            for (final hear in [true, false]) {
              final q = ChapterQuiz.stage(a, l, s, seed: seed, canHear: hear);
              expect(ChapterQuiz.needOf(s, q.items.length), lessThan(q.items.length), reason: '$lang $id $s hear=$hear');
              for (final x in q.items.where((x) => x.opts.isNotEmpty)) {
                expect(x.opts.toSet().length, x.opts.length, reason: '$lang $id ${x.kind} ${x.opts}');
              }
              final asks = [for (final x in q.items) if (x.kind == QKind.trans || x.kind == QKind.order) '${x.kind}${x.ask}${x.whole}'];
              expect(asks.toSet().length, asks.length, reason: '$id $s twice');
              expect(q.items.where((x) => x.kind == QKind.order && x.ask.isEmpty), isEmpty, reason: '$id $s: an order with no meaning');
            }
          }
        }
        for (final x in ChapterQuiz.stage(a, l, LStage.tiru, seed: 1).items) {
          final n = x.ask.runes.where((r) => isHan(String.fromCharCode(r))).length;
          expect(n * 1000 / TiruMic.limitMs(x.ask), lessThanOrEqualTo(2.3), reason: '$id ${x.ask}');
        }
      }
    }
  });

  for (final (name, saved) in [('light', {'hsk16_theme': '"light"', 'xc_onb': '1'}), ('dark', {'xc_onb': '1'})]) {
    testWidgets('Tiru shot, $name', (t) async {
      Native.callTest = (method, args) async => method == 'listenStart' ? json.encode(['你']) : null;
      addTearDown(() => Native.callTest = null);
      await openLesson(t, 'h1-01', 0, {...sample(), ...saved});
      app.canListen = true;
      addTearDown(() => app.canListen = false);
      app.note['sl'] = {'h1-01': (LessonMark(d: app.lm.today(), st: 4)..s6 = 15).toJson()};
      await shot(t, 'stage-tiru-$name', size: const Size(412, 1000), before: () => app.go('lesson'), act: () async {
        await _pumps(t);
        await _tapText(t, app.t.lsStStart);
        await t.pump(const Duration(milliseconds: StageScreenState.typingMs + 100));
        await t.tap(find.descendant(of: find.byType(TiruMic), matching: find.byType(Press)).first, warnIfMissed: false);
        await t.pump(const Duration(milliseconds: 600));
      });
    });
  }

  /// a character of the word list in the same syllable as [h] with another tone
  String? toneSlip(String h) {
    final one = [for (final w in app.vocab.data) if (w.h.length == 1 && w.s.length == 1) w];
    final me = one.where((w) => w.h == h).firstOrNull;
    if (me == null) return null;
    return one.where((w) => plain(w.s[0]) == plain(me.s[0]) && tone(w.s[0]) != tone(me.s[0]) && tone(w.s[0]) != 5).firstOrNull?.h;
  }

  testWidgets("Tiru: the learner's own line says so, a tone slip is marked apart from a character not said", (t) async {
    var heard = '';
    Native.callTest = (method, args) async => method == 'listenStart' ? json.encode([heard]) : null;
    addTearDown(() => Native.callTest = null);
    await openLesson(t, 'h1-01', 0, {...sample(), 'xc_onb': '1'});
    app.canListen = true;
    addTearDown(() => app.canListen = false);
    app.note['sl'] = {'h1-01': (LessonMark(d: app.lm.today(), st: 4)..s6 = 15).toJson()};
    app.go('lesson');
    await t.pumpWidget(const XueCiApp());
    await _pumps(t);
    await _tapText(t, app.t.lsStStart);
    await t.pump(const Duration(milliseconds: StageScreenState.typingMs + 100));
    final st = t.state<StageScreenState>(find.byType(StageScreen));
    // go to the first line of 你
    while (!st.lineOf(st.quiz.items[st.i].ask)!.learner) {
      heard = st.quiz.items[st.i].ask;
      await t.tap(find.descendant(of: find.byType(TiruMic), matching: find.byType(Press)).last, warnIfMissed: false);
      await t.pump(const Duration(milliseconds: 600));
      await t.pump(const Duration(milliseconds: StageScreenState.autoNextMs + 100));
      await t.pump(const Duration(milliseconds: StageScreenState.typingMs + 100));
    }
    expect(find.text(app.dna.yourPart), findsOneWidget);
    // say it with the first character in another tone and the last two left out
    final ask = st.quiz.items[st.i].ask;
    final han = [for (final c in ask.runes.map(String.fromCharCode)) if (isHan(c)) c];
    final slip = toneSlip(han.first);
    expect(slip, isNotNull, reason: 'a character in the same syllable with another tone, for ${han.first}');
    heard = slip! + han.sublist(1, han.length - 2).join();
    await t.tap(find.descendant(of: find.byType(TiruMic), matching: find.byType(Press)).last, warnIfMissed: false);
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text(app.t.lsToneOff), findsOneWidget);
    expect(find.bySemanticsLabel('${han.first}, ${app.t.lsToneOff}'), findsOneWidget);
    expect(find.bySemanticsLabel(han.last), findsWidgets);
    await t.binding.setSurfaceSize(const Size(412, 1100));
    await t.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/stage-tiru-tone.png'));
    await t.binding.setSurfaceSize(null);
    await t.pump(const Duration(seconds: 7));
  });

  test("the learner's name reads as its pinyin in 你's lines, also when the profile was saved without it", () async {
    final a = await bootLesson();
    Me.save(a, const Me(g: 'f', name: '明月', country: 'id', look: 1));
    expect(a.note['me'], isNot(contains('p')), reason: 'saved without its pinyin');
    await a.ensureDailyTalk();
    expect(Me.of(a)!.py, 'Míng Yuè');
    final l = LessonBuilder.build(a, chapter(a, 'h1-01'), book: fixtureBook())!;
    final mine = l.dialogue.where((d) => d.learner && d.zh.contains('明月')).toList();
    expect(mine, isNotEmpty);
    for (final d in mine) {
      expect(d.py, contains('Míng Yuè'));
      expect(RegExp(r'[\u4E00-\u9FFF]').hasMatch(d.py), isFalse, reason: d.py);
    }
  });

  test('review queue: every kind of question keeps whole, steps 1-4-12, a miss starts again, backups merge', () async {
    final a = await bootLesson();
    await Dikte.load(a.bundle);
    expect(ReviewQueue.days.length, lessThanOrEqualTo(reviewSteps), reason: 'an older version reads the queue');
    a.note.remove(ReviewQueue.key);
    // every question of every stage comes back the same from the queue
    final kinds = <QKind>{};
    for (final id in ['h1-01', 'h3-05', 'h4-01', 'h6-20']) {
      final l = LessonBuilder.build(a, chapter(a, id), book: fixtureBook())!;
      for (final st in ChapterQuiz.present(a, l).where((s) => s != LStage.dengar)) {
        for (final x in ChapterQuiz.stage(a, l, st, seed: 5).items) {
          kinds.add(x.kind);
          final back = QItem.fromJson(a, l, json.decode(json.encode(x.toJson(l))));
          expect(back, isNotNull, reason: '${x.kind} ${x.ask}');
          expect(back!.toJson(l), x.toJson(l));
          expect(identical(back.task, x.task), isTrue);
        }
      }
    }
    expect(kinds, containsAll([QKind.match, QKind.reply, QKind.shadow, QKind.dict, QKind.order]));

    final l = LessonBuilder.build(a, chapter(a, 'h3-05'), book: fixtureBook())!;
    final xs = ChapterQuiz.stage(a, l, LStage.kata, seed: 1).items.take(3).toList();
    final today = a.lm.today();
    ReviewQueue.missedAll(a, l, xs);
    expect(ReviewQueue.dueCount(a), 0, reason: 'due tomorrow, not today');
    final q = a.note[ReviewQueue.key] as Map;
    expect(q.length, 3);
    for (final e in q.values) {
      expect(e['d'], today + 1);
      e['d'] = today;
    }
    expect(ReviewQueue.nextChapter(a), 'h3-05');
    final round = ReviewQueue.round(a, (_) => l);
    expect(round.length, 3);
    // right twice: 4 and 12 days on; the third takes it out
    final k = round.first.$1;
    for (final step in ReviewQueue.days.skip(1)) {
      ReviewQueue.answered(a, k, true);
      expect((a.note[ReviewQueue.key] as Map)[k]['d'], today + step);
    }
    ReviewQueue.answered(a, k, true);
    // learned: it rests (kept, never due), so an older backup or Drive copy cannot bring it back (QA N1)
    expect(ReviewQueue.live((a.note[ReviewQueue.key] as Map)[k]), isFalse);
    expect((a.note[ReviewQueue.key] as Map)[k]['x'], ReviewQueue.outLearned);
    expect((a.note[ReviewQueue.key] as Map)[k]['l'], today);
    expect(validMarks('lq', a.note[ReviewQueue.key]), isTrue, reason: 'an older version still reads it');
    final stale = {k: {...((a.note[ReviewQueue.key] as Map)[k] as Map), 'n': 4, 'd': today, 'l': today - 30}..remove('x')};
    expect(ReviewQueue.live(ReviewQueue.merge(a.note[ReviewQueue.key], stale)![k]), isFalse,
        reason: 'the Drive copy from before it was learned does not bring it back');
    // a miss starts again from tomorrow
    final k2 = round[1].$1;
    ReviewQueue.answered(a, k2, true);
    ReviewQueue.answered(a, k2, false);
    expect((a.note[ReviewQueue.key] as Map)[k2]['n'], 0);
    expect((a.note[ReviewQueue.key] as Map)[k2]['d'], today + 1);
    expect((a.note[ReviewQueue.key] as Map)[k2]['m'], 2);
    // a question whose word left the lesson leaves the queue
    final k3 = round[2].$1;
    ((a.note[ReviewQueue.key] as Map)[k3] as Map)
      ..['d'] = today
      ..['i'] = {...((a.note[ReviewQueue.key] as Map)[k3]['i'] as Map), 'w': 'no-such-word'};
    expect(ReviewQueue.round(a, (_) => l).map((r) => r.$1), isNot(contains(k3)));
    expect(ReviewQueue.live((a.note[ReviewQueue.key] as Map)[k3]), isFalse);

    // a Tiru line the chapter no longer has leaves the queue too (QA m7: it showed an empty card)
    final gone = QItem(QKind.shadow, ask: '这句话已经不在对话里了。', say: '这句话已经不在对话里了。', q: 's');
    ReviewQueue.missed(a, l, gone);
    final kg = ReviewQueue.keyOf(l.ch.id, gone);
    ((a.note[ReviewQueue.key] as Map)[kg] as Map)['d'] = today;
    expect(ReviewQueue.round(a, (_) => l).map((r) => r.$1), isNot(contains(kg)));
    expect((a.note[ReviewQueue.key] as Map)[kg]['x'], ReviewQueue.outGone);

    // backups: their own section, checked; merge keeps the one changed last
    final mine = Map<String, dynamic>.from(a.note[ReviewQueue.key] as Map);
    expect(validMarks('lq', mine), isTrue);
    expect(validMarks('lq', {'x': {'c': 'h9-01', 'i': {'k': 'mean'}, 'n': 0, 'd': 1, 'l': 1}}), isFalse);
    expect(validMarks('lq', {'x': {'c': 'h1-01', 'i': {'k': 'mean'}, 'n': 9, 'd': 1, 'l': 1}}), isFalse);
    final theirs = {
      k2: {...(mine[k2] as Map), 'n': 2, 'd': today + 7, 'l': today + 1},
      'h1-01|mean|你|||': {'c': 'h1-01', 'i': {'k': 'mean', 'a': '你'}, 'n': 1, 'd': today + 3, 'l': today},
    };
    final merged = ReviewQueue.merge(mine, theirs)!;
    expect(merged[k2]['n'], 2, reason: 'their answer came later');
    expect(merged.containsKey('h1-01|mean|你|||'), isTrue);
    final code = debugPayloadJson(a);
    expect((json.decode(code) as Map)['lq'], isA<Map>());
  });

  test('QA N1: unscored lines never pile up; a missed line rests after two unscored rounds; old stuck lines', () async {
    final a = await bootLesson();
    a.note.remove(ReviewQueue.key);
    final l = LessonBuilder.build(a, chapter(a, 'h1-01'), book: fixtureBook())!;
    final lines = ChapterQuiz.stage(a, l, LStage.tiru, seed: 2).items.where((x) => x.kind == QKind.shadow).toList();
    final today = a.lm.today();
    Map q() => a.note[ReviewQueue.key] as Map;
    // a line missed with a working mic (under 80), then the mic stops working: two unscored rounds, then it rests
    ReviewQueue.missed(a, l, lines[0]);
    final k0 = ReviewQueue.keyOf(l.ch.id, lines[0]);
    ReviewQueue.followed(a, k0);
    expect(ReviewQueue.live(q()[k0]), isTrue);
    expect(q()[k0]['d'], today + LessonMarks.revisitAfter, reason: 'back in three days, not again today');
    expect(q()[k0]['m'], 1, reason: 'not counted wrong');
    ReviewQueue.followed(a, k0);
    expect(q()[k0]['x'], ReviewQueue.outUnscored);
    // a line put off without a score in the lesson rests after one unscored round
    ReviewQueue.later(a, l, lines[1], days: 0);
    final k1 = ReviewQueue.keyOf(l.ch.id, lines[1]);
    ReviewQueue.followed(a, k1);
    expect(ReviewQueue.live(q()[k1]), isFalse);
    // and once rested it is not put off again by the next lesson try
    ReviewQueue.later(a, l, lines[1], days: 0);
    expect(ReviewQueue.live(q()[k1]), isFalse);
    // a line already stuck in an updated phone's queue (put off before `u` existed: m 0) rests after one more round
    final k2 = ReviewQueue.keyOf(l.ch.id, lines[2]);
    a.note[ReviewQueue.key] = {
      ...q(),
      k2: {'c': 'h1-01', 'i': lines[2].toJson(l), 'n': 0, 'd': today - 9, 'l': today - 12, 'm': 0},
    };
    expect(ReviewQueue.dueCount(a), 1);
    expect(ReviewQueue.dueCount(a, talk: false), 0, reason: 'a phone that cannot say lines back is not sent to them');
    ReviewQueue.followed(a, k2);
    expect(ReviewQueue.live(q()[k2]), isFalse);
    expect(ReviewQueue.dueCount(a), 0);
    // a missed line said again with a mic still moves the usual way
    ReviewQueue.missed(a, l, lines[0]);
    expect(ReviewQueue.live(q()[k0]), isTrue, reason: 'missed again: back in play');
    // when the queue is full, rested entries and unscored lines go before questions that moved on
    final full = <String, dynamic>{
      for (var n = 0; n < ReviewQueue.most; n++)
        'h1-01|mean|w$n|||': {'c': 'h1-01', 'i': {'k': 'mean', 'a': 'w$n'}, 'n': 1 + n % 3, 'd': today + 3, 'l': today - 1},
      k1: q()[k1],
      k2: q()[k2],
    };
    final trimmed = ReviewQueue.clean(full)!;
    expect(trimmed.length, ReviewQueue.most + 2);
    expect(trimmed.keys.where((k) => k.contains('|mean|w')).length, ReviewQueue.most, reason: 'no moved-on question lost');
    // QA R2: rested entries keep a room of their own, so an old copy of the queue does not bring one back
    final back = ReviewQueue.merge(full, {k1: {...q()[k1] as Map, 'd': today, 'l': today - 5}..remove('x')})!;
    expect(ReviewQueue.live(back[k1]), isFalse);
    expect(ReviewQueue.clean({for (var n = 0; n < 900; n++) 'h1-01|mean|w$n|||': {'c': 'h1-01', 'i': {'k': 'mean'}, 'n': 0, 'd': 5, 'l': n, 'x': 'ok'}})!.length, ReviewQueue.mostRested);
    // QA R3: a line gets a score, so the microphone works: what nobody could score comes back tomorrow
    ReviewQueue.micWorks(a);
    for (final k in [k1, k2]) {
      expect(ReviewQueue.live(q()[k]), isTrue);
      expect(q()[k]['d'], today + 1);
    }
  });

  test('audit m5: a very long question gets a key a backup accepts, its own one', () async {
    final a = await bootLesson();
    a.note.remove(ReviewQueue.key);
    final l = LessonBuilder.build(a, chapter(a, 'h1-01'), book: fixtureBook())!;
    ReviewQueue.missed(a, l, QItem(QKind.notice, ask: '问' * 900, opts: const ['a', 'b']));
    ReviewQueue.missed(a, l, QItem(QKind.notice, ask: '${'问' * 899}你', opts: const ['a', 'b']));
    expect((a.note[ReviewQueue.key] as Map).length, 2);
    expect(validNoteProgress(a.note), isTrue);
  });

  testWidgets('a missed question comes back in the chapter\'s review round; the round moves it on', (t) async {
    await openLesson(t, 'h1-01', 0, {...sample(), 'hsk16_theme': '"light"', 'xc_onb': '1'});
    app.note['sl'] = <String, dynamic>{};
    app.note.remove(ReviewQueue.key);
    app.go('lesson');
    await t.pumpWidget(const XueCiApp());
    await _pumps(t);
    await _tapText(t, app.t.lsStStart);
    final s = _st(t);
    final n = s.quiz.items.length;
    for (var k = 0; k < n; k++) {
      await _answer(t, right: false);
      if (_st(t).phase == StagePhase.run && _st(t).ok != null) await _tapText(t, app.t.lsNext);
    }
    await _pumps(t);
    final q = app.note[ReviewQueue.key] as Map;
    expect(q.length, n, reason: 'every question skipped');
    final today = app.lm.today();
    for (final e in q.values) {
      e['d'] = today;
    }
    app.go('home');
    await t.binding.setSurfaceSize(const Size(412, 892));
    await _pumps(t, 8);
    final line = app.t.lsReviewLine(math.min(n, ReviewQueue.perRound), chapter(app, 'h1-01').titleOf(app.lang),
        ReviewQueue.minutes(n)).replaceFirst('回 ', '');
    expect(find.text(line), findsOneWidget, reason: "the Today card's line");
    await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/review-home.png'));
    await t.binding.setSurfaceSize(null);
    LessonNav.open(app, 'h1-01', review: true);
    await _pumps(t);
    expect(find.text(app.mapc.roundWhat(math.min(n, ReviewQueue.perRound))), findsOneWidget);
    await t.binding.setSurfaceSize(const Size(412, 1000));
    await t.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/review-intro.png'));
    await t.binding.setSurfaceSize(null);
    await _tapText(t, app.t.lsReviewGo);
    final r = _st(t);
    expect(r.reviewing, isTrue);
    for (var k = 0; k < r.quiz.items.length; k++) {
      await _answer(t);
      if (_st(t).phase == StagePhase.run && _st(t).ok != null) await _tapText(t, app.t.lsNext);
    }
    await _pumps(t);
    expect(find.text(app.t.lsReviewGood), findsOneWidget);
    final after = app.note[ReviewQueue.key] as Map;
    expect(after.values.where((e) => e['n'] == 1 && e['d'] == today + ReviewQueue.days[1]).length, math.min(n, ReviewQueue.perRound));
    LessonNav.review = false;
  });

  testWidgets('feel: 连 n from three right in a row, a pop and a shake, paper on a pass; nothing with calm motion', (t) async {
    await openLesson(t, 'h3-05', 0, {...sample(), 'hsk16_theme': '"light"', 'xc_onb': '1'});
    app.note['sl'] = <String, dynamic>{};
    app.go('lesson');
    await t.pumpWidget(const XueCiApp());
    await _pumps(t);
    await _tapText(t, app.t.lsStStart);
    Hx.record = true;
    Hx.played.clear();
    addTearDown(() => Hx.record = false);
    final s = _st(t);
    final n = s.quiz.items.length;
    expect(n, greaterThanOrEqualTo(StageScreenState.streakFrom + 1));
    for (var k = 0; k < StageScreenState.streakFrom; k++) {
      Hx.fresh();
      await _answer(t);
      if (k == StageScreenState.streakFrom - 1) {
        expect(find.text('连 ${StageScreenState.streakFrom}'), findsOneWidget);
        expect(Hx.played, contains(Hx.streak));
        await t.binding.setSurfaceSize(const Size(412, 1000));
        await t.pump(const Duration(milliseconds: MD.step));
        await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/feel-streak.png'));
        await t.binding.setSurfaceSize(null);
        await t.pump();
      }
      if (_st(t).phase == StagePhase.run && _st(t).ok != null) await _tapText(t, app.t.lsNext);
    }
    // a wrong pick shakes, the right one pops: both Kicks move for a moment
    while (_st(t).phase == StagePhase.run && _st(t).q.opts.isEmpty) {
      await _answer(t);
      if (_st(t).phase == StagePhase.run && _st(t).ok != null) await _tapText(t, app.t.lsNext);
    }
    if (_st(t).phase == StagePhase.run) {
      final q = _st(t).q;
      final wrong = (q.ans + 1) % q.opts.length;
      final opts = find.descendant(of: find.byType(Choices), matching: find.byType(Press));
      await t.tap(opts.at(wrong), warnIfMissed: false);
      await t.pump();
      await t.pump(const Duration(milliseconds: MD.step ~/ 4));
      final moved = find.descendant(of: find.byType(Kick), matching: find.byType(Transform));
      expect(moved, findsWidgets, reason: 'the pick shakes, the answer pops');
      expect(find.text('连 ${StageScreenState.streakFrom}'), findsNothing, reason: 'a miss ends the run');
      await _pumps(t, 2);
      await _tapText(t, app.t.lsNext);
    }
    while (_st(t).phase == StagePhase.run) {
      await _answer(t);
      if (_st(t).phase == StagePhase.run && _st(t).ok != null) await _tapText(t, app.t.lsNext);
    }
    await t.binding.setSurfaceSize(const Size(412, 1000));
    await t.pump(const Duration(milliseconds: 500));
    expect(_st(t).passed, isTrue);
    expect(find.byType(Confetti), findsOneWidget);
    await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/feel-confetti.png'));
    await t.binding.setSurfaceSize(null);
    expect(Hx.played, contains(Hx.seal));
    await t.pump(const Duration(seconds: 2));
  });

  testWidgets('feel: a stage that opens stamps on the path once', (t) async {
    Widget host(bool open) => Directionality(
      textDirection: TextDirection.ltr,
      child: Center(child: Unlock(open: open, child: const SizedBox(width: 40, height: 40))),
    );
    await t.pumpWidget(host(false));
    expect(find.descendant(of: find.byType(Unlock), matching: find.byType(Transform)), findsNothing);
    await t.pumpWidget(host(true));
    await t.pump(const Duration(milliseconds: MD.tap));
    expect(find.descendant(of: find.byType(Unlock), matching: find.byType(Transform)), findsOneWidget);
    await t.pump(const Duration(milliseconds: MD.slow));
    expect(find.descendant(of: find.byType(Unlock), matching: find.byType(Transform)), findsNothing, reason: 'settled');
    await t.pumpWidget(host(true));
    await t.pump(const Duration(milliseconds: MD.tap));
    expect(find.descendant(of: find.byType(Unlock), matching: find.byType(Transform)), findsNothing, reason: 'once');
  });

  testWidgets('feel: with "remove animations" nothing moves and no paper falls', (t) async {
    await openLesson(t, 'h3-05', 0, {...sample(), 'hsk16_theme': '"light"', 'xc_onb': '1'});
    app.note['sl'] = <String, dynamic>{};
    app.go('lesson');
    t.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await t.pumpWidget(const XueCiApp());
    await _pumps(t);
    await _tapText(t, app.t.lsStStart);
    while (_st(t).phase == StagePhase.run) {
      await _answer(t);
      expect(find.descendant(of: find.byType(Kick), matching: find.byType(Transform)), findsNothing);
      if (_st(t).phase == StagePhase.run && _st(t).ok != null) await _tapText(t, app.t.lsNext);
    }
    await t.pump(const Duration(milliseconds: 300));
    expect(find.descendant(of: find.byType(Confetti), matching: find.byType(CustomPaint)), findsNothing);
  });

  // QA LR-B1: on Android the mic is always offered; when it is refused, the phone cannot listen, or it hears nothing
  // twice, a line can still be followed ("Sudah kuikuti"): it passes, has no score and is not in the speaking average
  // (QA R-M1: a try that heard nothing is not a failure; the recognizer failing is)
  for (final (name, answer) in [
    ('the microphone refused', 'denied'),
    ('no recognizer on the phone', '!'),
    ('the recognizer failing, twice', '[]'),
  ]) {
    testWidgets('Tiru on Android, $name: the chapter can still be finished', (t) async {
      Native.androidTest = true;
      Native.callTest = (method, args) async => switch (method) {
        'listenStart' => _withErr(answer == '[]' ? 3 : null, answer),
        'listen' => '!',
        'asrPrepare' => 'none',
        _ => null,
      };
      addTearDown(() {
        Native.androidTest = null;
        Native.callTest = null;
      });
      _phone(t);
      await openLesson(t, 'h1-01', 0, {...sample(), 'hsk16_theme': '"light"', 'xc_onb': '1'});
      app.canListen = answer != '!';
      addTearDown(() => app.canListen = false);
      app.note['sl'] = {'h1-01': (LessonMark(d: app.lm.today(), st: 4)..s6 = 15).toJson()};
      app.go('lesson');
      await t.pumpWidget(const XueCiApp());
      await _pumps(t);
      await _tapText(t, app.t.lsStStart);
      final st = _st(t);
      expect(st.s, LStage.tiru);
      expect(lessonCanTalk(), isTrue, reason: 'Android always offers the microphone');
      final n = st.quiz.items.length;
      for (var k = 0; k < n; k++) {
        await t.pump(const Duration(milliseconds: StageScreenState.typingMs + 100));
        app.toastV.value = null;
        if (k == 0) {
          // the microphone is tried first; its failure shows the mic card: allow and try again
          expect(find.text(app.t.lsFollowNoScore), findsNothing, reason: 'the mic comes first');
          await t.tap(find.descendant(of: find.byType(TiruMic), matching: find.byType(Press)).last, warnIfMissed: false);
          await _pumps(t, 2);
          expect(find.text(app.t.lsMicTrouble), findsOneWidget);
          expect(find.text(app.t.lsFollowNoScore), findsNothing, reason: 'one failure: try again first');
          if (answer == 'denied') {
            app.toastV.value = null;
            await t.pump(const Duration(milliseconds: 300));
            await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/stage-tiru-mic1.png'));
          }
          await _tapText(t, app.t.lsMicAllow);
          await _pumps(t, 2);
          app.toastV.value = null;
          expect(find.text(app.t.lsFollowNoScore), findsOneWidget, reason: 'the second failure offers no score');
          expect(find.text(app.t.lsMicOnceMore), findsOneWidget);
          if (answer == 'denied') {
            await t.pump(const Duration(milliseconds: 300));
            await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/stage-tiru-mic2.png'));
          }
        } else if (answer == '[]') {
          // a recognizer that failed may work on the next line: the card waits for this line's own failures
          expect(find.text(app.t.lsMicTrouble), findsNothing, reason: 'failures are counted per line');
          await t.tap(find.descendant(of: find.byType(TiruMic), matching: find.byType(Press)).last, warnIfMissed: false);
          await _pumps(t, 2);
          expect(find.text(app.t.lsFollowNoScore), findsNothing);
          await _tapText(t, app.t.lsMicAllow);
          await _pumps(t, 2);
          app.toastV.value = null;
        }
        expect(find.text(app.t.lsFollowNoScore), findsOneWidget);
        await _tapText(t, app.t.lsFollowNoScore);
        await _pumps(t, 2);
      }
      await _pumps(t);
      final done = _st(t);
      expect(done.phase, StagePhase.result);
      expect(done.passed, isTrue, reason: 'Tiru can be passed without a microphone');
      expect(done.best, isEmpty, reason: 'no score for a followed line');
      expect(ReviewQueue.tiruLater(app, 'h1-01'), isTrue, reason: 'the lines said without a score come back in 回');
      final due = [for (final e in (app.note[ReviewQueue.key] as Map).values) e['d']];
      expect(due.every((d) => d == app.lm.today() + LessonMarks.revisitAfter), isTrue);
      expect(LessonMarks.passedStages(app, 'h1-01') & (1 << LStage.tiru.index), isNot(0));
      await t.pump(const Duration(seconds: 7));
    });
  }

  for (final (name, saved) in [('light', {'hsk16_theme': '"light"', 'xc_onb': '1'}), ('dark', {'xc_onb': '1'})]) {
    testWidgets('Tiru at HSK 4: the other person\'s line plays first above yours, not scored ($name)', (t) async {
      final said = <String>[];
      Native.callTest = (method, args) async {
        if (method == 'speak' || method == 'speakScript') said.add('$args');
        return method == 'listenStart' ? json.encode(['你']) : null;
      };
      addTearDown(() => Native.callTest = null);
      _phone(t);
      await openLesson(t, 'h4-01', 0, {...sample(), ...saved});
      app.canListen = true;
      addTearDown(() => app.canListen = false);
      app.note['sl'] = {'h4-01': (LessonMark(d: app.lm.today(), st: 4)..s6 = 15).toJson()};
      app.go('lesson');
      await t.pumpWidget(const XueCiApp());
      await _pumps(t);
      await _tapText(t, app.t.lsStStart);
      final s = _st(t);
      expect(s.s, LStage.tiru);
      // from HSK 4 only 你's lines are said; each comes with the line it answers
      expect(s.quiz.items.length, greaterThanOrEqualTo(1));
      await t.pump(const Duration(milliseconds: StageScreenState.typingMs + 100));
      await _pumps(t, 4);
      expect(find.text(app.t.lsPartner), findsOneWidget, reason: 'the partner line is labelled, not scored');
      expect(find.byType(TiruScore), findsNothing, reason: 'nothing scored before the learner speaks');
      await t.pump(const Duration(milliseconds: 300));
      await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/stage-tiru-partner-$name.png'));
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 8));
    });
  }

  testWidgets('Tiru at HSK 1–3 keeps every line and shows no partner label', (t) async {
    Native.callTest = (method, args) async => method == 'listenStart' ? json.encode(['你']) : null;
    addTearDown(() => Native.callTest = null);
    await openLesson(t, 'h3-05', 0, {...sample(), 'hsk16_theme': '"light"', 'xc_onb': '1'});
    app.canListen = true;
    addTearDown(() => app.canListen = false);
    app.note['sl'] = {'h3-05': (LessonMark(d: app.lm.today(), st: 4)..s6 = 15).toJson()};
    app.go('lesson');
    await t.pumpWidget(const XueCiApp());
    await _pumps(t);
    await _tapText(t, app.t.lsStStart);
    await t.pump(const Duration(milliseconds: StageScreenState.typingMs + 100));
    await _pumps(t, 4);
    expect(find.text(app.t.lsPartner), findsNothing);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 8));
  });

  test('写 at HSK 1–2 and BCT is built from word tiles; typing starts at HSK 3', () async {
    final a = await bootLesson();
    await Dikte.load(a.bundle);
    for (final id in ['h1-01', 'h1-05', 'h2-05', 'h2-10']) {
      final l = LessonBuilder.build(a, chapter(a, id), book: fixtureBook())!;
      expect(ChapterQuiz.writeTiles(l), isTrue, reason: id);
      final q = ChapterQuiz.stage(a, l, LStage.rangkai, seed: 3);
      expect(q.items.map((x) => x.kind), isNot(contains(QKind.reply)), reason: '$id: no hanzi typed');
      expect(q.items, isNotEmpty, reason: id);
    }
    for (final id in ['h3-05', 'h4-01', 'h6-20']) {
      final l = LessonBuilder.build(a, chapter(a, id), book: fixtureBook())!;
      expect(ChapterQuiz.writeTiles(l), isFalse, reason: id);
      expect(ChapterQuiz.stage(a, l, LStage.rangkai, seed: 3).items.map((x) => x.kind), contains(QKind.reply), reason: id);
    }
  });

  // plan v10.3 (designer, round 3): the lesson's screens as goldens, light and dark (412×892); a few at 160 % text
  for (final (th, saved) in [('light', {'hsk16_theme': '"light"', 'xc_onb': '1'}), ('dark', {'xc_onb': '1'})]) {
    final cases = <(String, String, int, bool, bool Function(StageScreenState)?)>[
      ('intro-h1', 'h1-01', 0, false, null),
      ('intro-h4', 'h4-01', 0, false, null),
      ('kata-match', 'h3-05', 0, true, _kindIs({QKind.match})),
      ('kata-speed-h1', 'h1-01', 0, true, _kindIs({QKind.speed})),
      ('kata-hanzi', 'h3-05', 0, true, _kindIs({QKind.pinyin, QKind.listen, QKind.char})),
      ('dengar-h1', 'h1-01', 1, true, null),
      ('dengar-h4', 'h4-01', 1, true, null),
      ('pola-drop', 'h3-05', 3, true, _kindIs({QKind.drop, QKind.pattern})),
      ('pola-build', 'h3-05', 3, true, _kindIs({QKind.make, QKind.order})),
      ('paham-dialog', 'h3-05', 7, true, _kindIs({QKind.story, QKind.lines})),
      ('rangkai-message', 'h3-05', 31, true, _kindIs({QKind.fill})),
      ('paham-truefalse', 'h3-05', 7, true, _kindIs({QKind.tf, QKind.trans})),
      ('tiru-ready', 'h1-01', 15, true, (s) => true),
      ('rangkai-tiles-h1', 'h1-01', 31, true, _kindIs({QKind.order})),
      ('rangkai-type-h3', 'h3-05', 31, true, _kindIs({QKind.reply})),
      ('end', 'h3-05', 63, false, null),
    ];
    for (final (name, id, s6, start, until) in cases) {
      testWidgets('lesson golden $name, $th', (t) async {
        await _stageGolden(t, '$name-$th', id: id, s6: s6, saved: saved, start: start, until: until, then: name.startsWith('dengar')
            ? () async {
                for (var k = 0; k < 12; k++) {
                  await t.pump(const Duration(milliseconds: 500));
                }
              }
            : null);
      });
    }

    testWidgets('lesson golden tiru-recording and tiru-pass, $th', (t) async {
      var say = '';
      var slow = true;
      Native.callTest = (method, args) async {
        if (method != 'listenStart') return null;
        if (slow) await Future<void>.delayed(const Duration(seconds: 5));
        return json.encode([say]);
      };
      addTearDown(() {
        Native.callTest = null;
        app.canListen = false;
      });
      await _stageGolden(t, 'tiru-recording-$th', id: 'h1-01', s6: 15, saved: saved, listen: true, until: (s) => true, then: () async {
        await t.pump(const Duration(milliseconds: StageScreenState.typingMs + 100));
        await t.tap(find.descendant(of: find.byType(TiruMic), matching: find.byType(Press)).first, warnIfMissed: false);
        await t.pump(const Duration(milliseconds: 400));
      });
      slow = false;
      await _stageGolden(t, 'tiru-pass-$th', id: 'h1-01', s6: 15, saved: saved, listen: true, wait: false, until: (s) => true, then: () async {
        await t.pump(const Duration(milliseconds: StageScreenState.typingMs + 100));
        say = _st(t).quiz.items[0].ask;
        await t.pump(const Duration(milliseconds: 1000)); // the welcome-back note comes and goes first
        app.toastV.value = null;
        await t.tap(find.descendant(of: find.byType(TiruMic), matching: find.byType(Press)).first, warnIfMissed: false);
        await t.pump(const Duration(milliseconds: 600));
        expect(_st(t).best[0], greaterThanOrEqualTo(ChapterQuiz.shadowPass));
      });
    });

    testWidgets('lesson golden result-pass, $th', (t) async {
      await _stageGolden(t, 'result-pass-$th', id: 'h3-05', s6: 3, saved: saved, size: const Size(412, 1100), then: () async {
        await _runStage(t);
        expect(_st(t).passed, isTrue);
      });
    });

    testWidgets('lesson golden revisit sealed 好, $th', (t) async {
      _phone(t, const Size(412, 1100));
      await openLesson(t, 'h3-05', 0, {...sample(), ...saved}, revisit: true);
      final l = LessonBuilder.build(app, chapter(app, 'h3-05'), book: fixtureBook())!;
      final p = palFor(th, th == 'dark' ? Brightness.dark : Brightness.light);
      await t.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          home: MediaQuery(
            data: const MediaQueryData(size: Size(412, 1100), disableAnimations: true),
            child: Th(
              p: p,
              acc: p.sky.primary,
              rc: p.realm(3),
              low: true,
              full: false,
              fs: 1.0,
              tick: 0,
              child: Scaffold(
                backgroundColor: p.bg,
                body: SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
                    child: CloseStep(l: l, quizPct: 92, sealed: true, parts: const [(4, 4), (3, 3), (5, 6), (2, 2), (0, 0)]),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await t.pump(const Duration(seconds: 2));
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/lesson-v103/revisit-sealed-$th.png'));
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 8));
    });
  }

  // at 160 % text (light): the step opening, the 法 card, a failed result with its explanations, the two mic cards
  final big = {'hsk16_theme': '"light"', 'xc_onb': '1'};
  testWidgets('lesson golden at 160 %: opening, pattern card, failed result', (t) async {
    await _stageGolden(t, 'big-intro', id: 'h3-05', s6: 0, saved: big, start: false, fs: 1.6);
    await _stageGolden(t, 'big-pola-card', id: 'h3-05', s6: 3, saved: big, card: true, fs: 1.6);
    await _stageGolden(t, 'big-result-fail', id: 'h3-05', s6: 3, saved: big, fs: 1.6, size: const Size(412, 1400), then: () async {
      await _runStage(t, wrong: _st(t).quiz.items.length);
    });
  });

  // QA R-M1: two silent taps with a working microphone are two tries, not two mic failures: the usual
  // "nothing heard" line stays, no mic card, no way past the line without a score, and the next line starts clean
  testWidgets('Tiru on Android, a working mic that heard nothing twice: no mic card, no no-score pass', (t) async {
    Native.androidTest = true;
    var heard = '[]';
    Native.callTest = (method, args) async => switch (method) {
      'listenStart' => _withErr(heard == '[]' ? 7 : null, heard),
      'asrPrepare' => 'none',
      _ => null,
    };
    addTearDown(() {
      Native.androidTest = null;
      Native.callTest = null;
    });
    _phone(t);
    await openLesson(t, 'h1-01', 0, {...sample(), 'hsk16_theme': '"light"', 'xc_onb': '1'});
    app.canListen = true;
    addTearDown(() => app.canListen = false);
    app.note['sl'] = {'h1-01': (LessonMark(d: app.lm.today(), st: 4)..s6 = 15).toJson()};
    app.go('lesson');
    await t.pumpWidget(const XueCiApp());
    await _pumps(t);
    await _tapText(t, app.t.lsStStart);
    final st = _st(t);
    await t.pump(const Duration(milliseconds: StageScreenState.typingMs + 100));
    for (var k = 0; k < 2; k++) {
      await t.tap(find.descendant(of: find.byType(TiruMic), matching: find.byType(Press)).last, warnIfMissed: false);
      await _pumps(t, 2);
      app.toastV.value = null;
      expect(find.text(app.t.spkNothing), findsOneWidget, reason: 'the usual try-again line');
      expect(find.text(app.t.lsMicTrouble), findsNothing, reason: 'silence is not a mic failure');
      expect(find.text(app.t.lsFollowNoScore), findsNothing);
    }
    expect(st.lineFails, isEmpty);
    // the line is said after all: it moves on, and the next line shows no card either
    heard = json.encode([st.quiz.items[0].ask]);
    await t.tap(find.descendant(of: find.byType(TiruMic), matching: find.byType(Press)).last, warnIfMissed: false);
    await _pumps(t, 2);
    expect(st.best[0], greaterThanOrEqualTo(ChapterQuiz.shadowPass));
    await t.pump(const Duration(milliseconds: StageScreenState.autoNextMs + 100));
    expect(st.i, 1);
    await t.pump(const Duration(milliseconds: StageScreenState.typingMs + 100));
    expect(find.text(app.t.lsMicTrouble), findsNothing, reason: 'no card carried to the next line');
    expect(st.followedLines, isEmpty);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 8));
  });

  // QA R-M1: in a review round a line followed without a score is not counted right. QA N1: a line put off without a
  // score rests after such a round, so lines that cannot be scored do not pile up in 回
  testWidgets('review round: a Tiru line said without a score is not right; put off once, it rests', (t) async {
    Native.androidTest = true;
    Native.callTest = (method, args) async => switch (method) {
      'listenStart' => 'denied',
      'listen' => '!',
      'asrPrepare' => 'none',
      _ => null,
    };
    addTearDown(() {
      Native.androidTest = null;
      Native.callTest = null;
      LessonNav.review = false;
    });
    _phone(t);
    await openLesson(t, 'h1-01', 0, {...sample(), 'hsk16_theme': '"light"', 'xc_onb': '1'});
    app.canListen = true;
    addTearDown(() => app.canListen = false);
    app.note['sl'] = {'h1-01': (LessonMark(d: app.lm.today(), st: 4)..s6 = 15).toJson()};
    app.note.remove(ReviewQueue.key);
    // the Tiru lines put in the queue as said without a score, due today
    final l = LessonBuilder.build(app, chapter(app, 'h1-01'), book: fixtureBook())!;
    final lines = ChapterQuiz.stage(app, l, LStage.tiru, seed: 2).items.where((x) => x.kind == QKind.shadow).toList();
    expect(lines, isNotEmpty);
    for (final x in lines) {
      ReviewQueue.later(app, l, x, days: 0);
    }
    final before = {for (final e in (app.note[ReviewQueue.key] as Map).entries) e.key: Map.of(e.value as Map)};
    LessonNav.open(app, 'h1-01', review: true);
    await t.pumpWidget(const XueCiApp());
    await _pumps(t);
    await _tapText(t, app.t.lsReviewGo);
    final r = _st(t);
    expect(r.reviewing, isTrue);
    for (var k = 0; k < r.quiz.items.length; k++) {
      await t.pump(const Duration(milliseconds: StageScreenState.typingMs + 100));
      app.toastV.value = null;
      if (r.quiz.items[k].kind != QKind.shadow) break;
      while (find.text(app.t.lsFollowNoScore).evaluate().isEmpty) {
        if (find.text(app.t.lsMicAllow).evaluate().isNotEmpty) {
          await _tapText(t, app.t.lsMicAllow);
        } else {
          await t.tap(find.descendant(of: find.byType(TiruMic), matching: find.byType(Press)).last, warnIfMissed: false);
        }
        await _pumps(t, 2);
        app.toastV.value = null;
      }
      await _tapText(t, app.t.lsFollowNoScore);
      await _pumps(t, 2);
    }
    await _pumps(t);
    expect(r.phase, StagePhase.result);
    expect(r.right, 0, reason: 'a line without a score is not right in a review round');
    final after = app.note[ReviewQueue.key] as Map;
    // the round's lines (at most a round's worth) rest; a line past the round stays due for the next one
    final rested = before.keys.where((k) => after[k]['x'] == ReviewQueue.outUnscored).length;
    expect(rested, r.quiz.items.length, reason: 'second time without a score: each line of the round rests');
    for (final k in before.keys) {
      expect(after[k]['m'], before[k]!['m'], reason: 'not counted wrong either');
    }
    expect(ReviewQueue.dueCount(app), before.length - rested, reason: 'Home points only at lines not yet tried');
    await t.pump(const Duration(seconds: 7));
  });

  testWidgets('lesson golden at 160 %: the two mic cards', (t) async {
    Native.androidTest = true;
    Native.callTest = (method, args) async => switch (method) {
      'listenStart' => 'denied',
      'listen' => '!',
      'asrPrepare' => 'none',
      _ => null,
    };
    addTearDown(() {
      Native.androidTest = null;
      Native.callTest = null;
    });
    await _stageGolden(t, 'big-mic1', id: 'h1-01', s6: 15, saved: big, fs: 1.6, listen: true, until: (s) => true, then: () async {
      await t.tap(find.descendant(of: find.byType(TiruMic), matching: find.byType(Press)).last, warnIfMissed: false);
      await _pumps(t, 2);
      expect(find.text(app.t.lsMicTrouble), findsOneWidget);
    });
    await _stageGolden(t, 'big-mic2', id: 'h1-01', s6: 15, saved: big, fs: 1.6, listen: true, until: (s) => true, then: () async {
      await t.tap(find.descendant(of: find.byType(TiruMic), matching: find.byType(Press)).last, warnIfMissed: false);
      await _pumps(t, 2);
      await _tapText(t, app.t.lsMicAllow);
      await _pumps(t, 2);
      expect(find.text(app.t.lsFollowNoScore), findsOneWidget);
    });
    app.canListen = false;
  });

  test('a dictation needs a voice: without one, 写 has none (QA LR-M1)', () async {
    final a = await bootLesson();
    await Dikte.load(a.bundle);
    for (final id in ['h1-01', 'h3-05', 'h5-10']) {
      final l = LessonBuilder.build(a, chapter(a, id), book: fixtureBook())!;
      final kinds = ChapterQuiz.stage(a, l, LStage.rangkai, seed: 3, canHear: false).items.map((x) => x.kind);
      expect(kinds, isNot(contains(QKind.dict)), reason: id);
    }
  });

  test('the item types of plan v8 appear across the chapters, and their own rules hold', () async {
    final a = await bootLesson();
    await Dikte.load(a.bundle);
    final seen = <QKind>{};
    for (final id in ['h1-01', 'h2-05', 'h3-05', 'h4-01', 'h5-10', 'h6-20']) {
      final l = LessonBuilder.build(a, chapter(a, id), book: fixtureBook())!;
      for (final st in ChapterQuiz.present(a, l).where((s) => s != LStage.dengar)) {
        final q = ChapterQuiz.stage(a, l, st, seed: 3);
        for (final x in q.items) {
          seen.add(x.kind);
          switch (x.kind) {
            case QKind.match:
              expect(x.ws.length, inInclusiveRange(3, ChapterQuiz.matchMost));
              expect({for (final w in x.ws) a.m1(w)}.length, x.ws.length, reason: 'meanings tell the words apart');
              expect(q.isRight(x, text: ChapterQuiz.marks([true, true, false, true].take(x.ws.length).toList())), isTrue);
              expect(q.isRight(x, text: ChapterQuiz.marks([false, false, true, true].take(x.ws.length).toList())), isFalse);
            case QKind.speed:
              expect(x.parts.length, greaterThanOrEqualTo(3));
            case QKind.drop:
              expect(x.pieces.take(x.ans).join() + x.ask + x.pieces.skip(x.ans).join(),
                  x.claim.replaceAll(RegExp(r'[，。？！、,.?!]'), ''));
              expect(q.isRight(x, pick: x.ans), isTrue);
              expect(q.isRight(x, pick: (x.ans + 1) % (x.pieces.length + 1)), isFalse);
            case QKind.dict:
              expect(x.sub, isEmpty, reason: 'a dictation shows nothing of what is typed (QA LR-M1)');
              expect(q.isRight(x, text: x.dk!.syl.join(' ')), isTrue, reason: x.say);
              expect(q.isRight(x, text: 'ma ma'), isFalse);
            case QKind.tf:
              expect(x.opts.length, 2);
            case QKind.gap || QKind.fill || QKind.pinyin || QKind.trans:
              expect(x.opts[x.ans], isNotEmpty);
            default:
              break;
          }
        }
      }
    }
    expect(seen, containsAll([QKind.match, QKind.pinyin, QKind.drop, QKind.tf, QKind.lines, QKind.fill, QKind.gap, QKind.trans, QKind.dict, QKind.speed]));
  });

  for (final (name, id, stage) in [('match', 'h3-05', 0), ('pola', 'h3-05', 3), ('paham', 'h4-01', 7), ('rangkai', 'h3-05', 31)]) {
    testWidgets('item shot, $name', (t) async {
      await openLesson(t, id, 0, {...sample(), 'hsk16_theme': '"light"', 'xc_onb': '1'});
      app.note['sl'] = {id: (LessonMark(d: app.lm.today(), st: 0)..s6 = stage).toJson()};
      await shot(t, 'stage-items-$name', size: const Size(412, 1100), before: () => app.go('lesson'), act: () async {
        await _pumps(t);
        await _tapText(t, app.t.lsStStart);
        if (find.text(app.t.lsPolaGo).evaluate().isNotEmpty) await _tapText(t, app.t.lsPolaGo);
        // the second question of pola / the first of the others
        if (name == 'pola') await _answer(t, right: false);
      });
    });
  }
}

/// the recognizer's answer, after an error event when [err] is set (ERROR_AUDIO = 3: the audio input failed)
String _withErr(int? err, String answer) {
  if (err != null) Native.I.listenEv?.call({'t': 'err', 'v': err});
  return answer;
}
