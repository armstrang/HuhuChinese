// The moves inside the pages, frame by frame (28 Dec 2026): FILM=1 flutter test --update-goldens test/deep_film_test.dart
// writes test/goldens/dv-<move>-NN.png. Without FILM the same way is walked and nothing may go wrong on it.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/ui/answer_room.dart';
import 'package:xueci/ui/glass.dart' show Press;
import 'package:xueci/ui/hskk.dart' show hskkHubMode;
import 'package:xueci/ui/kit.dart' show GoBtn;
import 'package:xueci/ui/lesson/stage_flow.dart';
import 'package:xueci/ui/run_view.dart' show OptBtn;
import 'package:xueci/ui/shell.dart' show XueCiApp;
import 'package:xueci/ui/splash.dart' show splashOn;
import 'package:xueci/ui/stage.dart';
import 'package:xueci/ui/turn.dart';

import 'lesson_shots_test.dart' show openLesson;
import 'screens_test.dart' show loadFonts, sample;

final _film = Platform.environment['FILM'] != null;

void main() {
  setUpAll(() async {
    splashOn = false;
    await loadFonts();
  });

  Future<void> film(WidgetTester t, String name, {int frames = 8, int every = 3}) async {
    for (var i = 0; i < frames; i++) {
      for (var k = 0; k < every; k++) {
        await t.pump(const Duration(microseconds: 16667));
      }
      if (_film) await expectLater(find.byType(MaterialApp).first, matchesGoldenFile('goldens/dv-$name-${'$i'.padLeft(2, '0')}.png'));
      expect(t.takeException(), isNull, reason: '$name, frame $i');
    }
    await t.pump(const Duration(milliseconds: 900));
  }

  /// what stands on the page once every move is over
  Future<void> rest(WidgetTester t) async {
    for (var i = 0; i < 30; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
    app.toastV.value = null;
    await t.pump(const Duration(milliseconds: 400));
  }

  testWidgets('the pages inside the pages', (t) async {
    stagePrepare = true;
    await openLesson(t, 'h3-05', 0, {...sample(), 'hsk16_theme': '"light"', 'xc_onb': '1'});
    t.view.physicalSize = const Size(412, 892);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    app.deviceCores = 8;
    await t.pumpWidget(const XueCiApp());
    await t.pump(const Duration(seconds: 2));
    app.go('lesson');
    for (var i = 0; i < 6; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
      await t.pump(const Duration(milliseconds: 300));
    }
    app.toastV.value = null;
    await t.pump(const Duration(seconds: 1));
    if (_film) await expectLater(find.byType(MaterialApp).first, matchesGoldenFile('goldens/dv-start-00.png'));
    final next = find.text(app.t.lsStStart);
    await t.tap(next.hitTestable().last);
    await film(t, 'stage-begin');
    expect(find.byType(PageTurn), findsWidgets);
    expect(find.byType(AskPage), findsOneWidget);
    // one question answered, then the next
    final st = t.state<StageScreenState>(find.byType(StageScreen));
    st.answerForTest(st.quiz.items[st.i].ans);
    await t.pump(const Duration(seconds: 1));
    st.nextForTest();
    await film(t, 'lesson-next');

    app.go('stats');
    app.soulTab = 1;
    app.changed();
    await rest(t);
    await t.tap(find.text(app.dna.historyT).hitTestable().first);
    await film(t, 'stats-open');
    await rest(t);
    app.backHook!();
    await film(t, 'stats-close');
    app.soulTab = 0;

    app.go('exam');
    await rest(t);
    await t.tap(find.text('HSKK').hitTestable().first);
    await film(t, 'exam-tab');
    app.go('hskk');
    hskkHubMode = 0;
    await rest(t);
    await t.tap(find.text('Shadowing').hitTestable().first);
    await film(t, 'speak-tab');
    hskkHubMode = 0;

    app.go('quiz');
    app.runner.reset();
    app.setRun(type: 'm');
    app.changed();
    await rest(t);
    final it = app.runner.run!.cur!;
    await t.tap(find.byType(OptBtn).hitTestable().at((it.words!.indexOf(it.d) + 1) % 4));
    await film(t, 'quiz-wrong');
    app.runner.next();
    app.changed();
    await film(t, 'quiz-next');

    // a point of the grammar book, out of its row
    app.go('grammar');
    await rest(t);
    await t.tap(find.byWidgetPredicate((w) => w is Press && w.wash).hitTestable().at(2), warnIfMissed: false);
    await film(t, 'gram-open');
    app.backHook?.call();
    await rest(t);

    // the map: another chapter's card, another level
    app.go('syllabus');
    await rest(t);
    await t.tap(find.text('1').hitTestable().first, warnIfMissed: false);
    await film(t, 'map-level');

    // a paper: its opening, a section, the first page and the next
    app.startPaper(3);
    for (var i = 0; i < 6; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
      await t.pump(const Duration(milliseconds: 100));
    }
    await rest(t);
    for (final name in ['paper-sec', 'paper-page', 'paper-next']) {
      final b = find.byType(GoBtn).hitTestable();
      await t.tap(b.last, warnIfMissed: false);
      await film(t, name);
      await rest(t);
    }
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 100));
  });
}
