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
import 'package:xueci/ui/glass.dart' show noBlur, Press;
import 'package:xueci/ui/lesson/answers.dart';
import 'package:xueci/ui/lesson/close_step.dart';
import 'package:xueci/ui/lesson/common.dart' show Bubble;
import 'package:xueci/ui/lesson/stage_flow.dart';
import 'package:xueci/ui/shell.dart' show XueCiApp;

import 'lesson_shots_test.dart' show openLesson;
import 'lesson_test.dart' show bootLesson, chapter, fixtureBook;
import 'contrast_test.dart' show check;
import 'screens_test.dart' show loadFonts, sample, shot;

StageScreenState _st(WidgetTester t) => t.state<StageScreenState>(find.byType(StageScreen));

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
    await t.enterText(find.byType(TextField).first, q.sub);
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

void main() {
  setUpAll(() async {
    noBlur = true;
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

  test('aids per level (plan v10.1): HSK 1 pinyin always, 2 free tap, 3 tap = help, 4–6 none; BCT as HSK 1–2', () {
    expect([for (var lv = 1; lv <= 6; lv++) pinyinAid(lv)], [Aid.always, Aid.tapFree, Aid.tapHelp, Aid.none, Aid.none, Aid.none]);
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
    expect(find.byType(StagePath), findsOneWidget);
    var s = _st(t);
    expect(s.s, LStage.kata);
    expect(s.phase, StagePhase.intro);
    expect(find.text(app.t.lsPassNeed(s.need, s.quiz.items.length)), findsOneWidget);
    await _tapText(t, app.t.lsStStart);
    final n = s.quiz.items.length;
    final logBefore = app.lm.logR.length + app.lm.logA.length;
    await _runStage(t, wrong: n - s.need + 1);
    expect(find.text(app.t.lsResFail), findsOneWidget);
    expect(find.text(app.t.lsRemember), findsOneWidget, reason: 'the explanations of the wrong ones');
    expect(LessonMarks.passedStages(app, 'h1-01') & 1, 0);
    final graded = app.lm.logR.length + app.lm.logA.length;
    expect(graded, greaterThan(logBefore), reason: 'the first try grades the words');
    await _tapText(t, app.t.lsRetry);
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
        expect(find.text(app.t.lsPolaUse), findsOneWidget);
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
    expect(find.text(app.t.lsBonus), findsOneWidget);
    await _tapText(t, app.t.lsBonus);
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
        tt.lsPolaUse,
        tt.lsPolaCases,
        tt.lsNewWords,
      };
      bool ours(String x) => mine.contains(x) || x.startsWith(tt.lsPassNeed(1, 1).split(' ').first);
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
    expect(find.text(app.t.lsAgainHan), findsOneWidget);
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

  testWidgets("Tiru: the learner's line waits dashed, a tone slip is marked apart from a character not said", (t) async {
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
    expect(find.byWidgetPredicate((w) => w is Bubble && w.dashed), findsOneWidget);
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
    expect(find.byWidgetPredicate((w) => w is Bubble && w.dashed), findsOneWidget, reason: 'not passed yet');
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

  test('review queue: every kind of question keeps whole, steps 1-3-7-14-30, a miss starts again, backups merge', () async {
    final a = await bootLesson();
    await Dikte.load(a.bundle);
    expect(ReviewQueue.days.length, reviewSteps);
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
    final round = ReviewQueue.round(a, l);
    expect(round.length, 3);
    // right four times: 3, 7, 14, 30 days on; the fifth takes it out
    final k = round.first.$1;
    for (final step in ReviewQueue.days.skip(1)) {
      ReviewQueue.answered(a, k, true);
      expect((a.note[ReviewQueue.key] as Map)[k]['d'], today + step);
    }
    ReviewQueue.answered(a, k, true);
    expect((a.note[ReviewQueue.key] as Map).containsKey(k), isFalse);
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
    expect(ReviewQueue.round(a, l).map((r) => r.$1), isNot(contains(k3)));
    expect((a.note[ReviewQueue.key] as Map).containsKey(k3), isFalse);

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
        ReviewQueue.minutes(n));
    expect(find.text(line), findsOneWidget, reason: "the Today card's line");
    await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/review-home.png'));
    await t.binding.setSurfaceSize(null);
    LessonNav.open(app, 'h1-01', review: true);
    await _pumps(t);
    expect(find.text(app.t.lsReviewWhat(math.min(n, ReviewQueue.perRound))), findsOneWidget);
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
    expect(after.values.where((e) => e['n'] == 1 && e['d'] == today + 3).length, math.min(n, ReviewQueue.perRound));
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
              expect(q.isRight(x, text: x.sub), isTrue, reason: '${x.say} ${x.sub}');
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
