// QA retest of UI round 2 (Dec 2026, from-qa/retest-ui-round2.md), the code minors:
// 4: at the largest text the dock's quote showed one line, cut short; a tap now shows all of it.
// 5: with nothing typed the dock's dimmed Save took taps and TalkBack read it as an active button.
// 6: the step change on slow phones: each step is painted once into its own layer, and a low-memory phone with full
//    effects gets a light change (the new step fades in, no way out, no slide).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/ui/kit.dart' show Tonal;
import 'package:xueci/app/lesson.dart';
import 'package:xueci/ui/lesson.dart' show lessonNineSteps;
import 'package:xueci/ui/lesson/answers.dart';
import 'package:xueci/ui/lesson/scene_step.dart';
import 'package:xueci/ui/lesson/words_step.dart';
import 'package:xueci/ui/shell.dart' show XueCiApp;
import 'package:xueci/ui/turn.dart' show PageTurn;

import 'lesson_shots_test.dart' show openLesson;
import 'screens_test.dart' show loadFonts, sample;

const _kb = 300.0;

/// the 景 step on a 360×640 phone at [fs] text size, the field tapped and a 300 dp keyboard up
Future<Finder> _dock(WidgetTester t, {double fs = 1}) async {
  await openLesson(t, 'h3-05', LStep.scene.index, {...sample(), 'hsk16_theme': '"light"', 'xc_onb': '1'});
  t.view.physicalSize = const Size(360, 640) * 2.625;
  t.view.devicePixelRatio = 2.625;
  t.platformDispatcher.textScaleFactorTestValue = fs;
  addTearDown(() {
    t.view.resetViewInsets();
    t.view.resetPhysicalSize();
    t.view.resetDevicePixelRatio();
    t.platformDispatcher.clearTextScaleFactorTestValue();
  });
  app.go('lesson');
  await t.pumpWidget(const XueCiApp());
  await t.pump(const Duration(milliseconds: 600));
  await t.pump(const Duration(milliseconds: 600));
  final field = find.descendant(of: find.byType(AnswerBox), matching: find.byType(TextField));
  expect(field, findsOneWidget);
  await t.ensureVisible(field);
  await t.tap(field);
  await t.pump();
  for (final h in [60.0, 160.0, 260.0, _kb]) {
    t.view.viewInsets = FakeViewPadding(bottom: h * 2.625);
    await t.pump(const Duration(milliseconds: 16));
  }
  await t.pump(const Duration(milliseconds: 400));
  return field;
}

Future<void> _leave(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 8));
}

void main() {
  setUpAll(() async {
    // the lesson's steps of v2.0.6 (the revisit still uses them; the stages share the same step switch)
    lessonNineSteps = true;
    await loadFonts();
  });
  tearDownAll(() => lessonNineSteps = false);

  testWidgets('minor 5: the dock\'s Save reads as dimmed until something is typed', (t) async {
    final h = t.ensureSemantics();
    final field = await _dock(t);
    final save = find.bySemanticsLabel(app.t.lsSaveAns);
    expect(save, findsOneWidget);
    expect(t.getSemantics(save), isSemantics(hasEnabledState: true, isEnabled: false));
    await t.enterText(field, '我想买鞋');
    await t.pump();
    expect(t.getSemantics(save), isSemantics(hasEnabledState: true, isEnabled: true, isButton: true));
    // spaces alone are still nothing typed
    await t.enterText(field, '   ');
    await t.pump();
    expect(t.getSemantics(save), isSemantics(hasEnabledState: true, isEnabled: false));
    expect(t.takeException(), isNull);
    h.dispose();
    await _leave(t);
  });

  testWidgets('minor 4: at the largest text a tap on the quoted line shows all of it, a second folds it', (t) async {
    final field = await _dock(t, fs: 1.6);
    Finder line() => find.descendant(
      of: find.byType(AnswerBox),
      matching: find.byWidgetPredicate((w) => w is Text && (w.maxLines == 1 || w.overflow == TextOverflow.visible)),
    );
    expect(line(), findsOneWidget, reason: 'the quote shows one line at large text');
    expect(t.widget<Text>(line()).maxLines, 1);
    final folded = t.getRect(line()).height;
    await t.tap(line());
    await t.pump();
    final open = t.widget<Text>(line());
    expect(open.maxLines, isNull);
    expect(open.overflow, TextOverflow.visible);
    expect(t.getRect(line()).height, greaterThanOrEqualTo(folded));
    // the field and the button stay above the keyboard with the whole line shown
    await t.pump(const Duration(milliseconds: 400));
    expect(t.getRect(field).bottom, lessThanOrEqualTo(640 - _kb + .5));
    expect(t.getRect(find.bySemanticsLabel(app.t.lsSaveAns)).bottom, lessThanOrEqualTo(640 - _kb + .5));
    await t.tap(line());
    await t.pump();
    expect(t.widget<Text>(line()).maxLines, 1);
    expect(t.takeException(), isNull);
    await _leave(t);
  });

  Future<void> skipScene(WidgetTester t, {void Function()? before}) async {
    await openLesson(t, 'h3-05', 0, {...sample(), 'hsk16_theme': '"light"', 'xc_onb': '1'});
    t.view.physicalSize = const Size(412, 892);
    t.view.devicePixelRatio = 1;
    addTearDown(() {
      t.view.resetPhysicalSize();
      t.view.resetDevicePixelRatio();
    });
    // (a phone is marked low on memory at start, before any lesson opens)
    before?.call();
    app.go('lesson');
    await t.pumpWidget(const XueCiApp());
    await t.pump(const Duration(milliseconds: 600));
    await t.pump(const Duration(milliseconds: 700));
    final skip = find.text(app.t.lsSkipNow);
    t.widget<Tonal>(find.ancestor(of: skip, matching: find.byType(Tonal))).onTap!();
  }

  // (since 28 Dec 2026 a step changes in a PageTurn: the arriving page is a repaint boundary of its own inside it)
  bool ownLayer(WidgetTester t) {
    final turn = t.renderObject(find.ancestor(of: find.byType(WordsStep), matching: find.byType(PageTurn)).first);
    for (var o = t.renderObject(find.byType(WordsStep)).parent; o != null && o != turn; o = o.parent) {
      if (o.isRepaintBoundary) return true;
    }
    return false;
  }

  testWidgets('minor 6: the arriving step moves as one layer (its own repaint boundary)', (t) async {
    await skipScene(t);
    await t.pump(const Duration(milliseconds: 220));
    expect(find.byType(WordsStep), findsOneWidget);
    expect(ownLayer(t), isTrue);
    await t.pump(const Duration(milliseconds: 600));
    await _leave(t);
  });

  testWidgets('minor 6: a low-memory phone with full effects gets the light change', (t) async {
    await skipScene(
      t,
      before: () {
        app.fxPref = 'full';
        app.lowRam = true;
      },
    );
    addTearDown(() {
      app.lowRam = false;
      app.fxPref = 'auto';
    });
    await t.pump();
    await t.pump(const Duration(milliseconds: 16));
    // the old step leaves at once; the new one only fades in, in place
    expect(find.byType(SceneStep), findsNothing);
    expect(find.byType(WordsStep), findsOneWidget);
    final moved = t
        .widgetList<Transform>(find.ancestor(of: find.byType(WordsStep), matching: find.byType(Transform)))
        .where((w) => w.child is RepaintBoundary)
        .map((w) => w.transform.getTranslation().x);
    expect(moved, everyElement(0.0), reason: 'no slide on the light change');
    await t.pump(const Duration(milliseconds: 260));
    final op = t
        .widgetList<Opacity>(find.ancestor(of: find.byType(WordsStep), matching: find.byType(Opacity)))
        .map((o) => o.opacity);
    expect(op, everyElement(1.0));
    expect(t.takeException(), isNull);
    await _leave(t);
  });
}
