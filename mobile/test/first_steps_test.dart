// A learner's first minutes (Josh, 26 Dec 2026): the welcome's one question, the six small lessons, the first goal, the
// Home with one button and how it opens. Shots: test/goldens/fs-*
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/first_i18n.dart';
import 'package:xueci/app/first_steps.dart';
import 'package:xueci/app/huhu_tour.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/app/syllabus.dart';
import 'package:xueci/ui/first_goal.dart';
import 'package:xueci/ui/first_lesson.dart';
import 'package:xueci/ui/home14.dart';
import 'package:xueci/ui/home_first.dart';
import 'package:xueci/ui/shell.dart';
import 'package:xueci/ui/tone_line.dart';
import 'package:xueci/ui/welcome.dart';

import 'dna_test.dart' show close, open, steps;
import 'screens_test.dart' show bootApp, loadFonts, sample;

const _phone = Size(412, 892);
final heard = <String>[];

Future<void> boot(WidgetTester t, {String ui = '"light"', String lang = 'id', Map<String, String> saved = const {}}) => t.runAsync(() async {
  await bootApp({...saved, 'hsk16_theme': ui}, lang: lang);
  await app.ensureGram();
  await app.ensureDailyTalk();
  heard.clear();
  Native.callTest = (m, a) async {
    if (m == 'voicePlay') {
      heard.add((a as Map)['name'] as String);
      return true;
    }
    return null;
  };
});

Future<void> snap(WidgetTester t, String n) async {
  await t.runAsync(() => Future.delayed(const Duration(milliseconds: 80)));
  await steps(t, 12);
  await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/fs-$n.png'));
}

Future<void> tap(WidgetTester t, Finder f, [int n = 20]) async {
  await t.ensureVisible(f.last);
  await steps(t, 3);
  await t.tap(f.hitTestable().last);
  await steps(t, n);
}

Future<void> tapText(WidgetTester t, String s, [int n = 20]) => tap(t, find.text(s), n);

FirstLessonPageState lesson(WidgetTester t) => t.state<FirstLessonPageState>(find.byType(FirstLessonPage));

/// the finger follows the tone's line from its start
Future<void> trace(WidgetTester t, int tone) async {
  final r = t.getRect(find.byType(ToneTrace));
  Offset at(double u) => Offset(r.left + 16 + u * (r.width - 32), r.top + 16 + toneAt(tone, u) * (r.height - 32));
  final g = await t.startGesture(at(0.02));
  for (var u = .06; u <= 1.0; u += .06) {
    await g.moveTo(at(u));
    await t.pump(const Duration(milliseconds: 16));
  }
  await g.up();
  await steps(t, 20);
}

/// does what the page asks, as a learner would
Future<void> solve(WidgetTester t) async {
  final c = app.first;
  final s = lesson(t);
  await steps(t, 24); // the sound that opens the page
  switch (s.page) {
    case FGuess(:final opts) || FBuildHan(:final opts):
      await steps(t, 60);
      await tapText(t, opts.first);
    case FSay():
      return tapText(t, c.said, 24);
    case FTrace(:final w):
      await trace(t, w.tone);
    case FTone(:final w):
      await tapText(t, '${w.tone} · ${c.toneName(w.tone)}');
    case FMouth(:final a, :final b):
      await tapText(t, a.py, 6);
      await tapText(t, b.py, 6);
    case FSound(:final w):
      await tapText(t, w.py);
    case FPict():
      await steps(t, 60);
    case FRead(:final pics):
      final name = {'山': c.mountain, '水': c.water}[pics.first]!;
      await tap(t, find.bySemanticsLabel(name));
    case FOrder(:final tiles):
      for (final (zh, m) in tiles) {
        await tap(t, find.bySemanticsLabel('$zh, $m'), 6);
      }
    case FChat(:final turns):
      for (final (_, _, right, _) in turns) {
        await tap(t, find.bySemanticsLabel('${right.zh}, ${right.py}'), 40);
      }
  }
  expect(s.done, isTrue, reason: 'lesson ${s.at} page ${s.i} ${s.page.runtimeType}');
  await steps(t, 10);
}

Future<void> toEnd(WidgetTester t, {Set<int> shots = const {}, String tag = ''}) async {
  final s = lesson(t);
  while (!s.ended) {
    final k = s.i, l = s.at;
    if (shots.contains(l * 10 + k)) {
      await steps(t, 24);
      await snap(t, '$l-$k$tag');
    }
    await solve(t);
    if (s.i == k) {
      if (shots.contains(l * 10 + k)) await snap(t, '$l-${k}b$tag');
      await tapText(t, app.first.go, 24);
    }
    expect(s.i, k + 1);
  }
}

void main() {
  setUpAll(loadFonts);
  tearDown(() {
    Native.callTest = null;
    Native.androidTest = null;
  });

  test('every sound of the lessons is in the app, every word is told in four languages', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    for (final l in ['id', 'en', 'th', 'vi']) {
      await bootApp({}, lang: l);
      for (final n in firstClips()) {
        expect(File('assets/first/$n.webm').existsSync(), isTrue, reason: n);
      }
      for (var i = 0; i < FirstCopy.lessons; i++) {
        for (final p in firstLesson(i)) {
          if (p case FGuess(:final opts) || FBuildHan(:final opts)) {
            expect(opts.toSet().length, opts.length, reason: '$l $i $opts');
          }
        }
      }
    }
    final used = firstClips();
    final extra = [for (final f in Directory('assets/first').listSync()) f.uri.pathSegments.last.split('.').first]..removeWhere(used.contains);
    expect(extra, isEmpty);
  });

  test('old marks count, new marks are written so an older version reads them', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await bootApp({});
    app.note['sy'] = {'s0': ['0', '2']};
    expect(SyllabusEngine.stage0Flags(app), [true, true, false, true, true, false]);
    app.note['sy'] = <String, dynamic>{};
    for (final i in [0, 1, 3]) {
      SyllabusEngine.completeStage0Lesson(app, i);
    }
    expect((app.note['sy'] as Map)['s0'], ['0', 'n0', 'n1', 'n3']);
    for (final i in [2, 4, 5]) {
      SyllabusEngine.completeStage0Lesson(app, i);
    }
    expect((app.note['sy'] as Map)['s0'], containsAll(['0', '1', '2', '3']));
    expect(SyllabusEngine.isStage0Done(app), isTrue);
  });

  // Josh, 28 Dec 2026: on his phone the welcome was skipped and the tour came. The start's reward check left its version
  // behind, which counted as progress; the tests did not run that check
  testWidgets('a new phone, the start as it really runs: the welcome stays until it is answered, no tour over it', (t) async {
    App.liveInTests = true;
    addTearDown(() => App.liveInTests = false);
    await boot(t);
    await open(t, _phone, 1, () {});
    for (var s = 0; s < 8; s++) {
      await t.pump(const Duration(seconds: 1));
    }
    expect(find.byType(WelcomePage), findsOneWidget);
    expect(HuhuTour.I.active, isFalse);
    // another language is only another language
    for (final l in ['th', 'vi', 'en', 'id']) {
      app.setLang(l);
      await steps(t, 20);
      expect(find.byType(WelcomePage), findsOneWidget, reason: l);
      expect(HuhuTour.I.active, isFalse, reason: l);
    }
    // the check of a visit to Home is no progress either
    app.charmTick();
    app.rewardsCheck();
    expect(app.hasAnyProgress(), isFalse);
    expect(FirstSteps.due, isTrue);
    await tapText(t, app.first.never, 30);
    expect(find.byType(FirstLessonPage), findsOneWidget);
    expect(HuhuTour.I.active, isFalse);
    await close(t);
  });

  testWidgets('never studied: welcome, the six lessons, the goal, Home with one button, Chapter 1', (t) async {
    Native.androidTest = true;
    await boot(t);
    await open(t, _phone, 1, () {});
    await steps(t, 30);
    expect(find.byType(WelcomePage), findsOneWidget);
    expect(heard, ['first-nihao']);
    await snap(t, 'welcome');
    await tapText(t, app.first.never, 30);
    expect(find.byType(WelcomePage), findsNothing);
    await toEnd(t, shots: {0, 1, 2, 5});
    await steps(t, 20);
    expect(find.text(app.first.done(0)), findsOneWidget);
    expect(SyllabusEngine.stage0DoneCount(app), 1);
    expect(app.lm.streak(), (days: 1, today: true));
    await snap(t, 'end');
    // enough for today: the goal once, then the small Home
    await tapText(t, app.first.enough, 30);
    expect(find.byType(FirstGoalPage), findsOneWidget);
    await snap(t, 'goal');
    await tapText(t, app.first.minutes(5), 6);
    await tapText(t, app.first.save, 30);
    expect(app.lm.goal, {'t': 'none', 'pace': 'min', 'n': 5});
    expect(find.byType(FirstHome), findsOneWidget);
    expect(find.byType(TabBar2).hitTestable(), findsNothing);
    await snap(t, 'home');
    await tapText(t, app.first.more, 24);
    await snap(t, 'more');
    Navigator.of(t.element(find.text(app.first.moreSay))).pop();
    await steps(t, 24);
    // on to the next one; the goal is not asked again
    await tapText(t, app.first.go, 30);
    expect(lesson(t).at, 1);
    await toEnd(t, shots: {10, 12});
    await tapText(t, app.first.next(app.first.lesson(2).$1), 30);
    expect(find.byType(FirstGoalPage), findsNothing);
    await toEnd(t, shots: {21, 24, 27});
    await tapText(t, app.first.next(app.first.lesson(3).$1), 30);
    await toEnd(t, shots: {30, 31});
    await tapText(t, app.first.next(app.first.lesson(4).$1), 30);
    await toEnd(t, shots: {40, 42, 43, 47});
    await tapText(t, app.first.next(app.first.lesson(5).$1), 30);
    await toEnd(t, shots: {50, 51, 55});
    await snap(t, 'end6');
    expect(SyllabusEngine.isStage0Done(app), isTrue);
    await tapText(t, app.first.enough, 30);
    expect(find.text(app.first.ch1), findsOneWidget);
    await snap(t, 'home-ch1');
    // Chapter 1 done: the whole Home, said once
    SyllabusEngine.passChapterTestOut(app, SyllabusEngine.chaptersFor(app, 1).first);
    await steps(t, 30);
    expect(find.byType(FirstHome), findsNothing);
    expect(find.byType(Home14), findsOneWidget);
    expect(app.toastV.value?.toString() ?? '', isNotEmpty);
    await close(t);
  });

  // Josh, 30 Dec 2026: "pelajaran pertamanya tidak bisa dilewati"
  testWidgets('the small lessons can be skipped: from the first page, half-way, from Home and from the map', (t) async {
    Native.androidTest = true;
    await boot(t);
    await open(t, _phone, 1, () {});
    await steps(t, 30);
    await tapText(t, app.first.never, 30);
    final c = app.first;
    // asked first; whoever stays finds the page as it was, and the page's own sound still brings its button
    lesson(t).jump(4, 0);
    await steps(t, 4);
    await tapText(t, c.skip, 24);
    await snap(t, 'skip-ask');
    await tapText(t, c.leaveStay, 90);
    expect(lesson(t).done, isTrue);
    expect(SyllabusEngine.isStage0Skipped(app), isFalse);
    // yes: the goal once, then the map at Chapter 1
    lesson(t).jump(1, 2);
    await steps(t, 30);
    await tapText(t, c.skip, 24);
    await tapText(t, c.toCh1, 30);
    expect(find.byType(FirstGoalPage), findsOneWidget);
    await tapText(t, c.later, 40);
    expect(find.byType(FirstLessonPage), findsNothing);
    expect(app.screen, 'syllabus');
    expect(SyllabusEngine.activeSnapshot(app).inStage0, isFalse);
    expect(SyllabusEngine.activeSnapshot(app).level, 1);
    await snap(t, 'skip-map');
    app.go('home');
    await steps(t, 30);
    expect(find.text(c.ch1), findsOneWidget);
    expect(find.text(c.skipHome), findsNothing);
    // they stay on the map, now without the way past them
    openStage0Lesson(t.element(find.byType(FirstHome)), 0);
    await steps(t, 50);
    expect(find.text(c.skip), findsNothing);
    lesson(t).jump(0, 0);
    await t.binding.handlePopRoute();
    await steps(t, 30);
    await close(t);
  });

  testWidgets('skipped from Home: Home itself goes on to Chapter 1, the goal is not asked twice', (t) async {
    await boot(t);
    FirstSteps.never();
    FirstSteps.goalAsked();
    await open(t, _phone, 1, () {});
    await steps(t, 30);
    final c = app.first;
    await tapText(t, c.skipHome, 24);
    await tapText(t, c.leaveStay, 24);
    expect(find.text(c.skipHome), findsOneWidget);
    await tapText(t, c.skipHome, 24);
    await tapText(t, c.toCh1, 30);
    expect(find.byType(FirstGoalPage), findsNothing);
    expect(find.text(c.ch1), findsOneWidget);
    expect(find.text(c.skipHome), findsNothing);
    await close(t);
  });

  testWidgets('a wrong guess costs nothing: the sound again, another try', (t) async {
    await boot(t);
    app.store.set('xc_onb', 1);
    await open(t, _phone, 1, () {});
    openStage0Lesson(t.element(find.byType(Home14)), 0);
    await steps(t, 50);
    // the phone's "media sound is off" is read over the lesson, not under it
    app.toast(app.t.ttsMuted);
    await steps(t, 12);
    expect(find.text(app.t.ttsMuted).hitTestable(at: Alignment.center), findsOneWidget);
    await snap(t, 'muted');
    app.toastV.value = null;
    await steps(t, 12);
    heard.clear();
    await tapText(t, app.first.bye, 24);
    expect(find.text(app.first.almost), findsOneWidget);
    expect(heard, ['first-nihao']);
    expect(lesson(t).done, isFalse);
    await snap(t, 'wrong');
    await tapText(t, app.first.hello, 24);
    expect(lesson(t).done, isTrue);
    await close(t);
  });

  testWidgets('studied before: a level of their own, no realm, no tour', (t) async {
    await boot(t);
    await open(t, _phone, 1, () {});
    await steps(t, 30);
    await tapText(t, app.first.already, 30);
    await snap(t, 'far');
    await tapText(t, app.first.can(3), 40);
    expect(app.lm.realm(), 0);
    expect(app.lm.baseLevel(), 3);
    expect(app.screen, 'syllabus');
    expect(FirstSteps.small, isFalse);
    await snap(t, 'far3-map');
    app.go('home');
    await steps(t, 30);
    expect(find.byType(Home14), findsOneWidget);
    await snap(t, 'far3-home');
    await close(t);
  });

  testWidgets('the four languages stand on the welcome; a tap changes the page at once', (t) async {
    await boot(t, lang: 'en');
    await open(t, _phone, 1, () {});
    await steps(t, 30);
    expect(app.lang, 'en');
    for (final l in ['Indonesia', 'English', 'ไทย', 'Tiếng Việt']) {
      expect(find.text(l).hitTestable(), findsOneWidget);
    }
    await t.runAsync(() async {
      await t.tap(find.text('Indonesia'));
      await Future<void>.delayed(const Duration(milliseconds: 600));
    });
    await steps(t, 20);
    expect((app.lang, app.langPref), ('id', 'id'));
    expect(find.text('Pernah belajar Mandarin?'), findsOneWidget);
    expect(find.byType(WelcomePage), findsOneWidget);
    await close(t);
  });

  testWidgets('who already uses the app sees none of it', (t) async {
    await boot(t, saved: sample());
    await open(t, _phone, 1, () {});
    await steps(t, 40);
    expect(find.byType(WelcomePage), findsNothing);
    expect(find.byType(FirstHome), findsNothing);
    expect(find.byType(Home14), findsOneWidget);
    await close(t);
  });

  // every kind of page and the new screens: dark, a small phone, large text, Thai, lying down
  for (final (name, ui, lang, size, scale) in [
    ('dark', '"dark"', 'en', _phone, 1.0),
    ('small', '"light"', 'vi', const Size(360, 640), 1.0),
    ('big', '"giok"', 'th', _phone, 1.6),
    ('low', '"light"', 'id', const Size(892, 412), 1.0),
    ('tab', '"sore"', 'en', const Size(800, 1200), 1.0),
  ]) {
    testWidgets('the first steps, $name', (t) async {
      Native.androidTest = true;
      await boot(t, ui: ui, lang: lang);
      await open(t, size, scale, () {});
      await steps(t, 30);
      await snap(t, 'welcome-$name');
      await tapText(t, app.first.already, 30);
      await snap(t, 'far-$name');
      await t.binding.handlePopRoute();
      await steps(t, 20);
      await tapText(t, app.first.never, 30);
      final s = lesson(t);
      for (final (l, k) in const [(0, 0), (1, 0), (2, 4), (3, 0), (4, 0), (4, 7), (5, 1), (5, 5)]) {
        s.jump(l, k);
        await steps(t, 60);
        await snap(t, '$l-$k-$name');
        await solve(t);
        await snap(t, '$l-${k}b-$name');
      }
      s.jump(0, 99);
      await steps(t, 60);
      await snap(t, 'end-$name');
      await tapText(t, app.first.enough, 30);
      await snap(t, 'goal-$name');
      await tapText(t, app.first.later, 30);
      await snap(t, 'home-$name');
      await tapText(t, app.first.more, 24);
      await snap(t, 'more-$name');
      await close(t);
    });
  }
}
