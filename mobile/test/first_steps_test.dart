// A learner's first minutes (Josh, 26 and 31 Dec 2026): the start holds only settings (language, how far, minutes a day),
// then Stage 0, six introductions without a question, which can be skipped on every page and lead to Chapter 1. Shots: test/goldens/fs-*
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/first_i18n.dart';
import 'package:xueci/app/first_steps.dart';
import 'package:xueci/app/huhu_tour.dart';
import 'package:xueci/app/huhu_tour_i18n.dart';
import 'package:xueci/app/lesson.dart' show LessonNav;
import 'package:xueci/app/native.dart';
import 'package:xueci/app/syllabus.dart';
import 'package:xueci/app/syllabus_i18n.dart';
import 'package:xueci/ui/first_lesson.dart';
import 'package:xueci/ui/home14.dart';
import 'package:xueci/ui/shell.dart';
import 'package:xueci/ui/kit.dart' show GoBtn;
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
    expect(find.byType(FirstLessonPage), findsOneWidget);
    expect(HuhuTour.I.active, isFalse);
    await close(t);
  });

  void atHome(WidgetTester t, String why) {
    expect(find.byType(FirstLessonPage), findsNothing, reason: why);
    expect(find.byType(WelcomePage), findsNothing, reason: why);
    expect(app.screen, 'home', reason: why);
    expect(find.byType(Home14), findsOneWidget, reason: why);
    expect(find.byType(TabBar2).hitTestable(), findsOneWidget, reason: why);
    expect(HuhuTour.I.active, isFalse, reason: why);
    expect(FirstSteps.due, isFalse, reason: why);
  }

  // Josh, 31 Dec 2026: "taruh tahap 0 aja … di tahap akhir bisa melewatinya dan digiring ke bab 1"
  testWidgets('never studied: the welcome, the whole of Stage 0, Chapter 1, and Home behind it', (t) async {
    Native.androidTest = true;
    await boot(t);
    await open(t, _phone, 1, () {});
    await steps(t, 30);
    expect(find.byType(WelcomePage), findsOneWidget);
    expect(heard, ['first-nihao']);
    await snap(t, 'welcome');
    await tapText(t, app.first.never, 40);
    for (var l = 0; l < FirstCopy.lessons; l++) {
      expect(lesson(t).at, l);
      await steps(t, 40);
      if (l < 2) await snap(t, 'start$l');
      await toEnd(t);
      await steps(t, 40);
      expect(find.text(app.first.toHome), l < 5 ? findsNothing : findsOneWidget);
      if (l == 0 || l == 5) await snap(t, 'start-end$l');
      await tapText(t, l < 5 ? app.first.next(app.first.lesson(l + 1).$1) : app.first.chapter1, 40);
    }
    expect(SyllabusEngine.stage0DoneCount(app), 6);
    expect(find.byType(FirstLessonPage), findsNothing);
    expect((app.screen, LessonNav.chapterId), ('lesson', 'h1-01'));
    await t.binding.handlePopRoute();
    await steps(t, 40);
    atHome(t, 'back from Chapter 1');
    await snap(t, 'home');
    await close(t);
  });

  testWidgets('a skip from any page, or from the end of a lesson, leads to Chapter 1 or Home', (t) async {
    for (final (l, k) in [for (var l = 0; l < FirstCopy.lessons; l++) for (final k in [0, 1, 99]) if (l < 5 || k < 99) (l, k)]) {
      for (final home in [false, true]) {
        final why = 'lesson $l page $k, home $home';
        await boot(t);
        await open(t, _phone, 1, () {});
        await steps(t, 24);
        await tapText(t, app.first.never, 24);
        lesson(t).jump(l, k);
        await steps(t, 24);
        await tapText(t, app.first.skip, 30);
        expect(find.text(app.first.ready1), findsOneWidget, reason: why);
        if (l == 0 && k == 0 && !home) await snap(t, 'skipped');
        final at = t.getCenter(find.text(home ? app.first.toHome : app.first.chapter1));
        await t.tapAt(at);
        await t.pump(const Duration(milliseconds: 40));
        await t.tapAt(at); // (a second tap while the page slides away)
        await steps(t, 40);
        expect(find.byType(FirstLessonPage), findsNothing, reason: why);
        if (home) {
          atHome(t, why);
        } else {
          expect((app.screen, LessonNav.chapterId), ('lesson', 'h1-01'), reason: why);
        }
        await t.pump(const Duration(seconds: 7));
        await close(t);
      }
    }
  });

  // "jangan sampai ada bug tidak bisa masuk beranda": every way out of every page, with a voice that is well, hangs or breaks,
  // and with fingers that tap twice
  for (final voice in ['well', 'hangs', 'breaks', 'silent']) {
    testWidgets('Home is reached from every page of the start, the voice $voice', (t) async {
      Native.androidTest = true;
      for (final way in ['skip', 'close', 'back', 'through', 'hurry']) {
        for (var page = 0; page < 3; page++) {
          if ((way == 'through' || way == 'hurry') && page > 0) continue;
          final why = '$way at page $page, the voice $voice';
          await boot(t);
          Native.callTest = (m, a) => m != 'voicePlay'
              ? Future.value()
              : switch (voice) {
                  'hangs' => Completer<Object?>().future,
                  'breaks' => Future.error(StateError('no player')),
                  _ => Future.value(voice == 'well'),
                };
          await open(t, _phone, 1, () {});
          await steps(t, 24);
          await tapText(t, app.first.never, 24);
          for (var k = 0; k < page; k++) {
            await tapText(t, app.first.go, 10);
          }
          expect(lesson(t).i, page, reason: why);
          final shut = find.bySemanticsLabel(RegExp('^${app.t.back}, ')).hitTestable();
          switch (way) {
            case 'skip':
              final at = t.getCenter(find.text(app.first.skip));
              await t.tapAt(at);
              await t.pump(const Duration(milliseconds: 40));
              await t.tapAt(at);
              await steps(t, 24);
              await tapText(t, app.first.toHome, 8);
            case 'close':
              final at = t.getCenter(shut.first);
              await t.tapAt(at);
              await t.pump(const Duration(milliseconds: 40));
              await t.tapAt(at);
            case 'back':
              await t.binding.handlePopRoute();
            case 'through':
              lesson(t).jump(5, 0);
              await steps(t, 10);
              await toEnd(t);
              // (the others are still open: the end offers them, and the skip beside them)
              await tapText(t, app.first.skip, 24);
              await tapText(t, app.first.toHome, 8);
            case 'hurry':
              final at = t.getCenter(find.text(app.first.go).hitTestable());
              for (var k = 0; k < 14; k++) {
                await t.tapAt(at);
                await t.pump(const Duration(milliseconds: 60));
              }
              await t.pump(const Duration(seconds: 1));
              if (!lesson(t).skipped) await tapText(t, app.first.skip, 24);
              await tapText(t, app.first.toHome, 8);
          }
          await steps(t, 40);
          atHome(t, why);
          await t.pump(const Duration(seconds: 7));
          await close(t);
        }
      }
    });
  }

  testWidgets('the app closed in the middle of Stage 0 opens on Home', (t) async {
    await boot(t);
    await open(t, _phone, 1, () {});
    await steps(t, 24);
    await tapText(t, app.first.never, 24);
    expect(FirstSteps.due, isFalse);
    await close(t);
  });

  testWidgets('the six introductions: one after another on the map, one button a page, then HSK 1', (t) async {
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
    await tapText(t, app.mapc.fromStage0(1), 30);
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

  // Josh, 31 Dec 2026: nobody picks a high level by themselves; the placement test opens one, what is above stays shut
  testWidgets('studied before: no level to pick, only the test, the old progress or HSK 1', (t) async {
    await boot(t);
    await open(t, _phone, 1, () {});
    await steps(t, 30);
    await tapText(t, app.first.already, 30);
    await snap(t, 'far');
    for (var l = 2; l <= 6; l++) {
      expect(find.textContaining('HSK $l'), findsNothing);
    }
    await tapText(t, app.first.atOne, 40);
    atHome(t, 'HSK 1');
    expect((app.lm.realm(), app.lm.baseLevel()), (0, 1));
    // every level above is shut on the map, and its one button is the test
    for (var l = 2; l <= 6; l++) {
      app.go('home');
      await steps(t, 30);
      app.mapLv = l;
      app.go('syllabus');
      await steps(t, 30);
      expect(find.text(app.mapc.levelLocked(l)), findsOneWidget, reason: 'HSK $l');
      expect(find.text(app.mapc.jumpT).hitTestable(), findsOneWidget, reason: 'HSK $l');
    }
    await close(t);
  });

  testWidgets('studied before: the placement test, left before it begins or after some answers, leads Home', (t) async {
    for (final begin in [false, true]) {
      await boot(t);
      await open(t, _phone, 1, () {});
      await steps(t, 30);
      await tapText(t, app.first.already, 30);
      await tapText(t, app.first.test, 40);
      expect(app.screen, 'placement');
      if (begin) {
        await t.tap(find.byType(GoBtn).hitTestable().last);
        await steps(t, 30);
        for (var k = 0; k < 3; k++) {
          await tapText(t, app.t.idk, 20);
        }
      }
      await t.binding.handlePopRoute();
      await steps(t, 30);
      // (with answers given it asks first)
      if (begin) await tapText(t, 'Keluar', 40);
      atHome(t, begin ? 'left in the middle' : 'left at the opening');
      expect(app.lm.baseLevel(), 1);
      await close(t);
    }
  });

  // Josh, 31 Dec 2026: "Kalau pilih pernah, kita tes penempatan, setelah itu masuk beranda dan ada turnya"
  for (final way in ['finished', 'left', 'HSK 1']) {
    testWidgets('studied before, $way: Home, and Huhu shows the way, with no sheet over the tour', (t) async {
      Native.androidTest = true;
      App.liveInTests = true;
      HuhuTour.enableInTests = true;
      addTearDown(() {
        App.liveInTests = false;
        HuhuTour.enableInTests = false;
        HuhuTour.I.clearMemory();
        FirstSteps.toHome = false;
      });
      await boot(t);
      await open(t, _phone, 1, () {});
      for (var s = 0; s < 6; s++) {
        await t.pump(const Duration(seconds: 1));
      }
      await tapText(t, app.first.already, 30);
      expect(HuhuTour.I.active, isFalse);
      if (way == 'HSK 1') {
        await tapText(t, app.first.atOne, 20);
      } else {
        await tapText(t, app.first.test, 40);
        expect((app.screen, HuhuTour.I.active), ('placement', false));
        await t.tap(find.byType(GoBtn).hitTestable().last);
        await steps(t, 30);
        for (var k = 0; k < (way == 'left' ? 2 : 80) && find.text(app.t.idk).evaluate().isNotEmpty; k++) {
          await tapText(t, app.t.idk, 20);
        }
        if (way == 'left') {
          await t.binding.handlePopRoute();
          await steps(t, 30);
          await tapText(t, 'Keluar', 10);
        } else {
          await steps(t, 60);
          await snap(t, 'placed');
          expect(find.text(app.dna.startLearning), findsNothing);
          await tapText(t, app.first.toHome, 10);
        }
      }
      for (var s = 0; s < 4; s++) {
        await t.pump(const Duration(seconds: 1));
      }
      expect((app.screen, HuhuTour.I.tourId), ('home', 'home'));
      expect(find.byType(WelcomePage), findsNothing);
      expect(navKey.currentState!.canPop(), isFalse, reason: 'a sheet lies over the tour');
      if (way == 'finished') await snap(t, 'tour');
      await t.pump(const Duration(seconds: 6));
      final copy = HuhuTourCopy(app.lang);
      for (var k = copy.stepsFor('home').length; k > 0; k--) {
        await t.pump(const Duration(milliseconds: 600));
        await tapText(t, k > 1 ? copy.next : copy.done, 20);
      }
      expect(HuhuTour.I.active, isFalse);
      expect(FirstSteps.toHome, isFalse);
      await t.pump(const Duration(seconds: 8));
      // once only
      app.go('exam');
      await steps(t, 40);
      HuhuTour.I.dismiss(app);
      app.go('home');
      await t.pump(const Duration(seconds: 2));
      expect(HuhuTour.I.active, isFalse);
      await t.pump(const Duration(seconds: 8));
      await close(t);
    });
  }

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
      final h = lesson(t);
      h.jump(1, 0);
      await steps(t, 60);
      await snap(t, 'start-$name');
      await tapText(t, app.first.skip, 30);
      await snap(t, 'skipped-$name');
      await tapText(t, app.first.toHome, 30);
      await snap(t, 'home-$name');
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
