// UI/UX audit round 2 (Dec 2026, batch G): motion. Durations come from the tokens in `MD` (motion.dart); only a
// ceremony (over 600 ms) may keep its own number. Content never leaves in 0 ms: switchers fade through (the old one
// out in 90 ms, then the new one in), and a lesson step leaves on the forward axis before the next comes in, with the
// page going to the top only once the old step has faded.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/lesson.dart';
import 'package:xueci/ui/glass.dart';
import 'package:xueci/ui/lesson.dart' show lessonNineSteps;
import 'package:xueci/ui/lesson/common.dart' show LSecond;
import 'package:xueci/ui/lesson/scene_step.dart';
import 'package:xueci/ui/lesson/words_step.dart';
import 'package:xueci/ui/motion.dart';
import 'package:xueci/ui/shell.dart' show XueCiApp;

import 'lesson_shots_test.dart' show openLesson;
import 'screens_test.dart' show loadFonts, sample;

Iterable<(String, int, String)> _lines() sync* {
  for (final f in Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
    final ls = f.readAsLinesSync();
    for (var i = 0; i < ls.length; i++) {
      yield (f.path, i + 1, ls[i]);
    }
  }
}

void main() {
  setUpAll(() async {
    noBlur = true;
    // the lesson's steps of v2.0.6 (the revisit still uses them; the stages share the same step switch)
    lessonNineSteps = true;
    await loadFonts();
  });
  tearDownAll(() => lessonNineSteps = false);

  test('the tokens keep their rules: leaving is quicker than arriving', () {
    expect([MD.tap, MD.fast, MD.base, MD.step, MD.slow, MD.ceremony], [120, 160, 220, 300, 420, 900]);
    expect(MD.fast <= .6 * MD.step, isTrue);
    expect(MD.through <= .6 * (MD.step - MD.through), isTrue);
    expect(5 * MD.stagger, lessThanOrEqualTo(MD.step));
  });

  test('no raw duration under a ceremony in motion(context, …)', () {
    final raw = RegExp(r'motion\(\w+, (\d+)\)');
    final bad = [
      for (final (f, n, l) in _lines())
        for (final m in raw.allMatches(l))
          if (int.parse(m.group(1)!) <= 600) '$f:$n ${m.group(0)}',
    ];
    expect(bad, isEmpty, reason: 'use MD.tap/fast/base/step/slow/ceremony:\n${bad.join('\n')}');
  });

  test('a scroll with motion(…) goes through scrollSoft (a zero duration jumps), and setState returns nothing', () {
    final future = RegExp(r'setState\(\(\) => [^;]*(Future =|\bload[A-Z]\w*\()');
    final bad = [
      for (final (f, n, l) in _lines())
        if (l.contains('.animateTo(') && l.contains('motion(') || future.hasMatch(l)) '$f:$n',
    ];
    expect(bad, isEmpty);
  });

  test('no switcher cuts its old content at once', () {
    final bad = [
      for (final (f, n, l) in _lines())
        if (l.contains('reverseDuration: Duration.zero')) '$f:$n',
    ];
    expect(bad, isEmpty, reason: 'use fadeThrough (throughIn/throughOut/topStack):\n${bad.join('\n')}');
  });

  testWidgets('fade-through: the old one is gone before the new one shows; never both at once', (t) async {
    var k = 0;
    late StateSetter set;
    await t.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: StatefulBuilder(
          builder: (c, s) {
            set = s;
            return AnimatedSwitcher(
              duration: throughIn(c),
              reverseDuration: throughOut(c),
              layoutBuilder: topStack,
              transitionBuilder: fadeThrough,
              child: SizedBox(key: ValueKey(k), height: 40, child: Text('card $k')),
            );
          },
        ),
      ),
    );
    double op(String s) {
      final f = find.ancestor(of: find.text(s), matching: find.byType(FadeTransition));
      if (f.evaluate().isEmpty) return 0;
      return t.widget<FadeTransition>(f.first).opacity.value;
    }

    set(() => k = 1);
    for (var ms = 0; ms <= 320; ms += 16) {
      await t.pump(const Duration(milliseconds: 16));
      final a = op('card 0'), b = op('card 1');
      expect(a > .01 && b > .01, isFalse, reason: 'both seen at $ms ms ($a, $b)');
    }
    expect(op('card 1'), 1);
    expect(find.text('card 0'), findsNothing);
  });

  testWidgets('a lesson step leaves on the forward axis; the page goes up only after it faded', (t) async {
    await openLesson(t, 'h3-05', 0, {...sample(), 'hsk16_theme': '"light"', 'xc_onb': '1'});
    t.view.physicalSize = const Size(412, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(() {
      t.view.resetPhysicalSize();
      t.view.resetDevicePixelRatio();
    });
    app.go('lesson');
    await t.pumpWidget(const XueCiApp());
    await t.pump(const Duration(milliseconds: 600));
    await t.pump(const Duration(milliseconds: 700));
    final skip = find.text(app.t.lsSkipNow);
    final scroll = t.widget<SingleChildScrollView>(
      find.ancestor(of: find.byType(SceneStep), matching: find.byType(SingleChildScrollView)).first,
    ).controller!;
    scroll.jumpTo(scroll.position.maxScrollExtent);
    await t.pump();
    final before = scroll.offset;
    expect(before, greaterThan(0));
    // (the welcome-back note of the sample data lies over the bottom of the screen: press the button itself)
    t.widget<LSecond>(find.ancestor(of: skip, matching: find.byType(LSecond))).onTap!();
    await t.pump(const Duration(milliseconds: 60));
    // the old step is still there, fading, taking no taps; the page has not jumped yet
    expect(find.byType(SceneStep), findsOneWidget);
    expect(scroll.offset, before);
    final ignoring = find.ancestor(of: find.byType(SceneStep), matching: find.byType(IgnorePointer));
    expect(t.widgetList<IgnorePointer>(ignoring).any((w) => w.ignoring), isTrue);
    await t.pump(const Duration(milliseconds: 160));
    expect(scroll.offset, 0);
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byType(SceneStep), findsNothing);
    expect(find.byType(WordsStep), findsOneWidget);
    expect(LessonMarks.of(app, 'h3-05')!.st, greaterThanOrEqualTo(1));
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 8));
  });

  testWidgets('light motion: the step changes at once, with nothing left behind', (t) async {
    await openLesson(t, 'h3-05', 0, {...sample(), 'hsk16_theme': '"light"', 'xc_onb': '1'});
    app.fxPref = 'low';
    t.view.physicalSize = const Size(412, 892);
    t.view.devicePixelRatio = 1;
    addTearDown(() {
      t.view.resetPhysicalSize();
      t.view.resetDevicePixelRatio();
    });
    app.go('lesson');
    await t.pumpWidget(const XueCiApp());
    await t.pump(const Duration(milliseconds: 600));
    final skip = find.text(app.t.lsSkipNow);
    t.widget<LSecond>(find.ancestor(of: skip, matching: find.byType(LSecond))).onTap!();
    await t.pump();
    await t.pump();
    expect(find.byType(SceneStep), findsNothing);
    expect(find.byType(WordsStep), findsOneWidget);
    app.fxPref = 'auto';
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 8));
  });
}
