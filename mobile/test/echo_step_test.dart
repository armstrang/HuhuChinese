// UI round 3 (Josh, 20 Dec 2026): the Echo step 仿 as voice-only shadowing, one line at a time. Checks which lines
// are echoed, how a try is marked (right, tone off, not heard), the flow (a heard-only line goes on by itself, the
// learner's line waits for the mic, a passed try moves on, skip), the key words of the 景 step written once, and
// films the step into test/goldens/echo-* (git-ignored; look at them with --update-goldens).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/lesson.dart';
import 'package:xueci/app/syllabus.dart';
import 'package:xueci/ui/glass.dart' show noBlur;
import 'package:xueci/ui/lesson/common.dart' show KeyChips, LMain, LSecond;
import 'package:xueci/ui/lesson/shadow_step.dart';
import 'package:xueci/ui/word_ui.dart' show BigMic;

import 'lesson_shots_test.dart' show openLesson;
import 'lesson_test.dart' show bootLesson, chapter;
import 'screens_test.dart' show loadFonts, sample, shot;

void main() {
  setUpAll(() async {
    noBlur = true;
    await loadFonts();
  });

  tearDown(() {
    echoTestHeard = null;
    app.canListen = false;
  });

  test('every line is echoed up to HSK 3; from HSK 4 only the learner’s', () async {
    final a = await bootLesson();
    final b3 = echoBeats(LessonBuilder.build(a, chapter(a, 'h3-05'))!);
    expect(b3, isNotEmpty);
    expect(b3.every((b) => b.echo), isTrue);
    final b4 = echoBeats(LessonBuilder.build(a, chapter(a, 'h4-01'))!);
    expect(b4.where((b) => b.d.learner).every((b) => b.echo), isTrue);
    expect(b4.where((b) => !b.d.learner).any((b) => b.echo), isFalse);
    // every HSK 1–6 chapter has something to say back
    for (var lv = 1; lv <= 6; lv++) {
      for (final ch in SyllabusEngine.chaptersFor(a, lv)) {
        final l = LessonBuilder.build(a, ch);
        if (l == null) continue;
        expect(echoBeats(l).where((b) => b.echo), isNotEmpty, reason: ch.id);
      }
    }
  });

  test('a try is marked hanzi by hanzi: tone off apart from not heard', () {
    const x = EchoTry(50, [true, false, false, true], [false, true, false, false], '你号么');
    final (tones, miss) = x.marks('你好吗？');
    expect(tones, ['好']);
    expect(miss, ['吗']);
    const all = EchoTry(100, [true, true, true], [false, false, false], '你好。');
    final (t2, m2) = all.marks('你好。');
    expect([...t2, ...m2], isEmpty);
  });

  test('the mic listens longer for longer lines, within 4–15 s', () {
    expect(echoLimitMs('好'), 4450);
    expect(echoLimitMs('你好，这双鞋尺码偏小，我想换大一码的。'), lessThanOrEqualTo(15000));
    expect(echoLimitMs('，。'), 4000);
  });

  testWidgets('one line at a time: the clerk’s line goes on by itself, then the learner’s waits; a try moves on', (t) async {
    await openLesson(t, 'h4-01', LStep.shadow.index, {...sample(), 'xc_onb': '1'});
    await shot(
      t,
      'echo-h4-turn-dark',
      before: () {
        app.canListen = true;
        app.go('lesson');
      },
      act: () async {
        // the clerk's line, read (no voice in tests), then the learner's line with the mic
        for (var i = 0; i < 30; i++) {
          await t.pump(const Duration(milliseconds: 200));
        }
        expect(find.byType(BigMic), findsOneWidget);
        expect(find.text(app.t.lsEchoSkip), findsOneWidget);
      },
    );
  });

  testWidgets('a passed try shows the marks and the next line comes by itself', (t) async {
    await openLesson(t, 'h4-01', LStep.shadow.index, {...sample(), 'xc_onb': '1'});
    // said with one tone off and one hanzi missing
    echoTestHeard = '你好，这双鞋尺码偏小，我想还大一';
    await shot(
      t,
      'echo-h4-marked-dark',
      before: () {
        app.canListen = true;
        app.go('lesson');
      },
      act: () async {
        for (var i = 0; i < 30; i++) {
          await t.pump(const Duration(milliseconds: 200));
        }
        await t.tap(find.byType(BigMic));
        await t.pump(const Duration(milliseconds: 300));
        expect(find.text(app.t.lsNext), findsOneWidget);
      },
    );
  });

  testWidgets('HSK 3: the other person’s line is echoed too; skip goes on', (t) async {
    await openLesson(t, 'h3-05', LStep.shadow.index, {...sample(), 'hsk16_theme': '"light"', 'xc_onb': '1'});
    await shot(
      t,
      'echo-h3-light',
      before: () {
        app.canListen = true;
        app.go('lesson');
      },
      act: () async {
        for (var i = 0; i < 6; i++) {
          await t.pump(const Duration(milliseconds: 200));
        }
        // the first line is the other person's, and it waits to be said back
        expect(find.byType(BigMic), findsOneWidget);
        await t.tap(find.text(app.t.lsEchoSkip));
        for (var i = 0; i < 6; i++) {
          await t.pump(const Duration(milliseconds: 200));
        }
        expect(find.text(app.t.lsEchoSkipped), findsOneWidget);
      },
    );
  });

  testWidgets('without a microphone the learner says it aloud and goes on', (t) async {
    await openLesson(t, 'h4-01', LStep.shadow.index, {...sample(), 'hsk16_theme': '"black"', 'xc_onb': '1'});
    await shot(
      t,
      'echo-nomic-small',
      size: const Size(360, 640),
      before: () => app.go('lesson'),
      act: () async {
        for (var i = 0; i < 30; i++) {
          await t.pump(const Duration(milliseconds: 200));
        }
        expect(find.byType(BigMic), findsNothing);
        expect(find.widgetWithText(LMain, app.t.lsEchoSaid), findsOneWidget);
      },
    );
  });

  testWidgets('large text: the dock still fits', (t) async {
    await openLesson(t, 'h1-01', LStep.shadow.index, {...sample(), 'xc_onb': '1'});
    await shot(
      t,
      'echo-h1-big-dark',
      fs: 1.6,
      before: () {
        app.canListen = true;
        app.go('lesson');
      },
      act: () async {
        for (var i = 0; i < 6; i++) {
          await t.pump(const Duration(milliseconds: 200));
        }
        expect(find.byType(LSecond), findsWidgets);
      },
    );
  });

  testWidgets('景: a key word is written once and marked as used', (t) async {
    await openLesson(t, 'h1-01', LStep.scene.index, {...sample(), 'xc_onb': '1'});
    await shot(
      t,
      'echo-scene-keys-dark',
      before: () => app.go('lesson'),
      act: () async {
        await t.pump(const Duration(milliseconds: 600));
        final field = find.byType(TextField);
        final first = LessonBuilder.build(app, chapter(app, 'h1-01'))!.tryKeys.first.h;
        final chip = find.descendant(of: find.byType(KeyChips).first, matching: find.text(first));
        expect(chip, findsOneWidget);
        await t.tap(chip);
        await t.pump(const Duration(milliseconds: 200));
        await t.tap(find.descendant(of: find.byType(KeyChips).first, matching: find.text(first)));
        await t.pump(const Duration(milliseconds: 200));
        expect(t.widget<TextField>(field).controller!.text, first);
        expect(find.bySemanticsLabel(RegExp(app.t.lsKeyUsed)), findsWidgets);
      },
    );
  });
}
