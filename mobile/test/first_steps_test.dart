// A learner's first minutes (Josh, 26 and 31 Dec 2026): the start holds only settings (language, how far, minutes a day),
// then Home with one button, Chapter 1. Stage 0 stands on the map alone: six introductions without a question. Shots: test/goldens/fs-*
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/first_i18n.dart';
import 'package:xueci/app/first_steps.dart';
import 'package:xueci/app/huhu_tour.dart';
import 'package:xueci/app/lesson/marks.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/app/syllabus.dart';
import 'package:xueci/app/syllabus_i18n.dart';
import 'package:xueci/ui/first_goal.dart';
import 'package:xueci/ui/first_lesson.dart';
import 'package:xueci/ui/home14.dart';
import 'package:xueci/ui/home_first.dart';
import 'package:xueci/ui/shell.dart';
import 'package:xueci/ui/syllabus_screen.dart';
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

/// through the lesson with the one button each page has
Future<void> toEnd(WidgetTester t, {bool shots = false}) async {
  final s = lesson(t);
  while (!s.ended) {
    final k = s.i;
    if (shots) await steps(t, 60);
    if (shots) await snap(t, '${s.at}-$k');
    await tapText(t, app.first.go, 24);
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
        expect(firstLesson(i), isNotEmpty);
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
    expect(SyllabusEngine.stage0DoneCount(app), 6);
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
    expect(find.byType(FirstGoalPage), findsOneWidget);
    expect(HuhuTour.I.active, isFalse);
    await close(t);
  });

  testWidgets('never studied: welcome, the minutes a day, Home with one button, Chapter 1, the whole Home', (t) async {
    Native.androidTest = true;
    await boot(t);
    await open(t, _phone, 1, () {});
    await steps(t, 30);
    expect(find.byType(WelcomePage), findsOneWidget);
    expect(heard, ['first-nihao']);
    await snap(t, 'welcome');
    await tapText(t, app.first.never, 30);
    expect(find.byType(WelcomePage), findsNothing);
    await snap(t, 'goal');
    await tapText(t, app.first.minutes(5), 6);
    await tapText(t, app.first.save, 30);
    expect(app.lm.goal, {'t': 'none', 'pace': 'min', 'n': 5});
    // no small lesson in the way
    expect(find.byType(FirstLessonPage), findsNothing);
    expect(find.byType(FirstHome), findsOneWidget);
    expect(find.byType(TabBar2).hitTestable(), findsNothing);
    expect(find.text(app.first.ch1), findsOneWidget);
    expect(find.text(app.first.step(1, 6)), findsOneWidget);
    await snap(t, 'home');
    await tapText(t, app.first.more, 24);
    await snap(t, 'more');
    Navigator.of(t.element(find.text(app.first.moreSay))).pop();
    await steps(t, 24);
    await tapText(t, app.first.begin, 30);
    expect(app.screen, 'lesson');
    app.go('home');
    await steps(t, 30);
    // two stages in: Home says where the chapter stands
    LessonMarks.reach(app, 'h1-01', 3);
    app.changed();
    await steps(t, 20);
    await snap(t, 'home-on');
    // Chapter 1 done: the whole Home, said once
    SyllabusEngine.passChapterTestOut(app, SyllabusEngine.chaptersFor(app, 1).first);
    await steps(t, 30);
    expect(find.byType(FirstHome), findsNothing);
    expect(find.byType(Home14), findsOneWidget);
    expect(app.toastV.value?.toString() ?? '', isNotEmpty);
    await close(t);
  });

  testWidgets('the six introductions: open in any order on the map, one button a page, then HSK 1', (t) async {
    await boot(t);
    app.store.set('xc_onb', 1);
    await open(t, _phone, 1, () {
      app.mapLv = 0;
      app.go('syllabus');
    });
    await steps(t, 30);
    await snap(t, 'map');
    await tapText(t, SyllabusCopy(app.lang).openLesson, 40);
    lesson(t).jump(3, 0); // (any of them, first)
    await steps(t, 40);
    await toEnd(t, shots: true);
    await steps(t, 40);
    expect(SyllabusEngine.stage0Flags(app), [false, false, false, true, false, false]);
    expect(app.lm.streak(), (days: 1, today: true));
    await snap(t, 'end');
    for (final n in [4, 5, 0, 1, 2]) {
      await tapText(t, app.first.next(app.first.lesson(n).$1), 30);
      expect(lesson(t).at, n);
      await toEnd(t, shots: true);
      await steps(t, 30);
    }
    expect(SyllabusEngine.stage0DoneCount(app), 6);
    await tapText(t, app.first.toCh1, 30);
    expect(app.screen, 'syllabus');
    expect(app.mapLv, 1);
    await close(t);
  });

  // Josh, 31 Dec 2026: the talk with Huhu stood still after a tap on a bubble. Now nothing waits for the voice at all
  testWidgets('no page can keep anybody: a voice that never ends, taps on everything, and back at once', (t) async {
    await boot(t);
    app.store.set('xc_onb', 1);
    await open(t, _phone, 1, () => app.go('home'));
    Native.callTest = (m, a) => m == 'voicePlay' ? Completer<Object?>().future : Future.value();
    openStage0Lesson(t.element(find.byType(Home14)), 0);
    await steps(t, 40);
    final s = lesson(t);
    for (var l = 0; l < FirstCopy.lessons; l++) {
      s.jump(l, 0);
      while (!s.ended) {
        final k = s.i;
        await steps(t, 6);
        for (final e in find.bySemanticsLabel(RegExp('^${app.first.replay}')).evaluate().toList()) {
          await t.tapAt(t.getCenter(find.byElementPredicate((x) => x == e)));
          await t.pump(const Duration(milliseconds: 30));
        }
        await tapText(t, app.first.go, 4);
        expect(s.i, k + 1, reason: 'lesson $l page $k');
      }
      await steps(t, 20);
    }
    // leaving asks nothing
    s.jump(1, 2);
    await steps(t, 30);
    await t.binding.handlePopRoute();
    await steps(t, 40);
    expect(find.byType(FirstLessonPage), findsNothing);
    await t.pump(const Duration(seconds: 8));
    await close(t);
  });

  testWidgets('a phone without sound says so, and the page goes on', (t) async {
    await boot(t);
    app.store.set('xc_onb', 1);
    await open(t, _phone, 1, () => app.go('home'));
    Native.callTest = (m, a) async => m == 'voicePlay' ? false : null;
    openStage0Lesson(t.element(find.byType(Home14)), 0);
    await steps(t, 60);
    expect(find.text(app.first.noSound), findsOneWidget);
    // the phone's "media sound is off" is read over the lesson, not under it
    app.toast(app.t.ttsMuted);
    await steps(t, 12);
    expect(find.text(app.t.ttsMuted).hitTestable(at: Alignment.center), findsOneWidget);
    await snap(t, 'muted');
    app.toastV.value = null;
    await tapText(t, app.first.go, 20);
    expect(lesson(t).i, 1);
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
      await snap(t, 'goal-$name');
      await tapText(t, app.first.later, 30);
      await snap(t, 'home-$name');
      await tapText(t, app.first.more, 24);
      await snap(t, 'more-$name');
      Navigator.of(t.element(find.text(app.first.moreSay))).pop();
      await steps(t, 24);
      app.mapLv = 0;
      app.go('syllabus');
      await steps(t, 40);
      await snap(t, 'map-$name');
      openStage0Lesson(t.element(find.byType(SyllabusScreen)), 0);
      await steps(t, 40);
      final s = lesson(t);
      for (final (l, k) in const [(0, 1), (1, 0), (2, 4), (3, 0), (4, 0), (4, 5), (5, 3)]) {
        s.jump(l, k);
        await steps(t, 60);
        await snap(t, '$l-$k-$name');
      }
      s.jump(0, 99);
      await steps(t, 60);
      await snap(t, 'end-$name');
      await close(t);
    });
  }
}
