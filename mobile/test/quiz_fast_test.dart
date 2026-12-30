// Kenali's fast mode (Josh, 30 Dec 2026): the » in the head of a round; look at test/goldens/qf-*
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/bct_engine.dart' show BctQuizKind;
import 'package:xueci/ui/bct_study.dart';
import 'package:xueci/ui/live.dart';
import 'package:xueci/ui/run_view.dart' show OptBtn;
import 'package:xueci/ui/shell.dart';

import 'screens_test.dart' show bootApp, loadFonts, sample;

Future<void> open(WidgetTester t, {String look = 'light', Size size = const Size(412, 892), double fs = 1, String qt = 'm', String more = ''}) async {
  await t.runAsync(() => bootApp({...sample(), 'hsk16_theme': '"$look"', 'hsk16_ui': '{"level":2,"qt":"$qt"$more}'}, lang: 'id'));
  t.view.physicalSize = size * 2;
  t.view.devicePixelRatio = 2;
  t.platformDispatcher.textScaleFactorTestValue = fs;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearAllTestValues);
  app.go('quiz');
  await t.pumpWidget(const XueCiApp());
  await tick(t, 900);
}

Future<void> tick(WidgetTester t, int ms) async {
  for (var k = 0; k < ms; k += 50) {
    await t.pump(const Duration(milliseconds: 50));
  }
}

Future<void> close(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 8));
}

void main() {
  setUpAll(loadFonts);

  testWidgets('on: every answer goes on by itself, right or wrong, with nothing to read', (t) async {
    await open(t);
    expect(app.quizFast, isFalse);
    await t.tap(find.byType(FastBtn));
    await tick(t, 200);
    expect(app.quizFast, isTrue);
    expect((app.store.get('hsk16_ui', null) as Map)['qf'], 1);
    final r = app.runner.run!;
    app.runner.qAnswer(r.cur!, r.cur!.ans);
    await tick(t, 200);
    expect(r.i, 0);
    expect(find.text(app.t.next), findsNothing);
    await tick(t, 300);
    expect(r.i, 1);
    await tick(t, 500);
    final n = r.items.length, miss = r.cur!;
    app.runner.qAnswer(miss, (miss.ans + 1) % 4);
    await tick(t, 700);
    expect(r.i, 1, reason: 'time to see the right one');
    expect(find.byType(OptBtn), findsNWidgets(4), reason: 'the page stays as it is');
    expect(find.text(app.t.next), findsNothing);
    await tick(t, 700);
    expect(r.i, 2);
    expect(r.items.length, n + 1, reason: 'a missed word still comes back');
    await tick(t, 500);
    // off again while an answer stands: the explanation is there
    final it = r.cur!;
    app.runner.qAnswer(it, (it.ans + 1) % 4);
    await tick(t, 200);
    await t.tap(find.byType(FastBtn));
    await tick(t, 3000);
    expect(r.i, 2);
    expect(find.text(app.t.next), findsOneWidget);
    await close(t);
  });

  testWidgets('a whole round to its result, and the setting is still there', (t) async {
    await open(t, more: ',"qf":1');
    expect(app.quizFast, isTrue);
    final r = app.runner.run!;
    for (var k = 0; k < 60 && r.cur != null; k++) {
      app.runner.qAnswer(r.cur!, k == 2 ? (r.cur!.ans + 1) % 4 : r.cur!.ans);
      await tick(t, 1700);
    }
    expect(r.cur, isNull);
    expect(t.takeException(), isNull);
    await close(t);
  });

  testWidgets('leaving in the middle of the wait moves nothing', (t) async {
    await open(t, more: ',"qf":1');
    final r = app.runner.run!;
    app.runner.qAnswer(r.cur!, r.cur!.ans);
    await t.pump(const Duration(milliseconds: 50));
    app.go('home');
    await tick(t, 1500);
    expect(app.screen, 'home');
    expect(r.i, 0);
    await close(t);
  });

  testWidgets('the other kinds of question keep their explanation', (t) async {
    await open(t, qt: 'f', more: ',"qf":1');
    expect(find.byType(FastBtn), findsNothing);
    final r = app.runner.run!;
    app.runner.qAnswer(r.cur!, (r.cur!.ans + 1) % 4);
    await tick(t, 2500);
    expect(r.i, 0);
    expect(find.text(app.t.next), findsOneWidget);
    await close(t);
  });

  testWidgets('the business words: the same button on the same kind', (t) async {
    await open(t, more: ',"qf":1,"sm":"bct"');
    app.go('home');
    await tick(t, 1500);
    final s = t.state<BctStudyState>(find.byType(BctStudyScreen));
    s.quizForTest();
    await tick(t, 800);
    var met = 0;
    for (var k = 0; k < 40 && s.mode == 'quiz'; k++) {
      final q = s.qs[s.i], at = s.i, fast = q.kind == BctQuizKind.meaning;
      expect(find.byType(FastBtn), fast ? findsOneWidget : findsNothing, reason: '${q.kind}');
      if (q.kind == BctQuizKind.speak) break;
      if (!fast) {
        await t.tap(find.byKey(ValueKey('bct-quiz-option-${q.ans}')));
        await tick(t, 1900);
        expect(s.i, at);
        await t.tap(find.text(app.t.bsNext));
        await tick(t, 600);
        continue;
      }
      await t.tap(find.byKey(ValueKey('bct-quiz-option-${met.isEven ? q.ans : (q.ans + 1) % 4}')));
      await tick(t, 1900);
      met++;
      expect(s.i > at || s.mode != 'quiz', isTrue);
    }
    expect(met, greaterThan(0));
    expect(t.takeException(), isNull);
    await close(t);
  });

  for (final (name, look, size, fs) in const [
    ('light', 'light', Size(412, 892), 1.0),
    ('dark', 'dark', Size(412, 892), 1.0),
    ('small', 'light', Size(360, 640), 1.0),
    ('big', 'giok', Size(360, 640), 1.6),
    ('lying', 'dark', Size(892, 412), 1.0),
  ]) {
    testWidgets('fast mode, $name', (t) async {
      await open(t, look: look, size: size, fs: fs, more: name == 'light' ? '' : ',"qf":1');
      if (name == 'light') {
        await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/qf-off.png'));
        await t.tap(find.byType(FastBtn));
        await tick(t, 500);
      }
      final r = app.runner.run!;
      app.runner.qAnswer(r.cur!, (r.cur!.ans + 1) % 4);
      await tick(t, 600);
      expect(t.takeException(), isNull);
      await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/qf-$name.png'));
      await close(t);
    });
  }
}
