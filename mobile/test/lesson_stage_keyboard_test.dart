// QA retest of fb53f32 (Dec 2026), items 8 and 9: the stage lesson (plan v10) had no keyboard or landscape tests.
// 8: with the keyboard open, the answer box of every typed item of the stages stays the same field (the keyboard
// does not close) and stays above the keyboard with its button: 写's reply, 法's own sentence, the dictation and the
// picture + word. 9: the stage screen, Tiru and Latihan bicara turned to landscape, also at 160 % text: nothing
// overflows, the main button can be reached, and a typed answer is still there after turning the phone.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/chapter_quiz.dart';
import 'package:xueci/app/lesson.dart';
import 'package:xueci/app/me.dart' show Me;
import 'package:xueci/app/native.dart';
import 'package:xueci/app/shadow.dart';
import 'package:xueci/ui/glass.dart' show noBlur;
import 'package:xueci/ui/lesson/answers.dart';
import 'package:xueci/ui/lesson/common.dart' show LMain;
import 'package:xueci/ui/lesson/shadow_talk.dart';
import 'package:xueci/ui/lesson/stage_flow.dart';
import 'package:xueci/ui/shell.dart' show XueCiApp, navKey;

import 'lesson_shots_test.dart' show openLesson;
import 'lesson_test.dart' show chapter;
import 'screens_test.dart' show loadFonts, sample;

const _kb = 300.0;
const _portrait = Size(360, 640), _landscape = Size(780, 360);

LessonBook _realBook() => LessonBook(
      LessonBook.parseBlocks(Me.filler(app).fillTree(json.decode(File('assets/data/lesson.json').readAsStringSync()))),
      const {},
    );

StageScreenState _st(WidgetTester t) => t.state<StageScreenState>(find.byType(StageScreen));

Future<void> _pumps(WidgetTester t, [int n = 6]) async {
  for (var k = 0; k < n; k++) {
    await t.pump(const Duration(milliseconds: 200));
  }
}

Future<void> _tapText(WidgetTester t, String s) async {
  app.toastV.value = null;
  await t.pump();
  final f = find.text(s);
  await t.ensureVisible(f.first);
  await t.pump();
  await t.tap(f.first, warnIfMissed: false);
  await _pumps(t, 3);
}

void _size(WidgetTester t, Size s, double fs) {
  t.view.physicalSize = s * 2.625;
  t.view.devicePixelRatio = 2.625;
  t.platformDispatcher.textScaleFactorTestValue = fs;
}

/// the stage screen of [id] with the stages in [s6] passed (the next one open), on a [size] phone at [fs] text
Future<void> _open(WidgetTester t, String id, int s6, {Size size = _portrait, double fs = 1, bool voice = false}) async {
  addTearDown(() {
    t.view.resetViewInsets();
    t.view.resetPhysicalSize();
    t.view.resetDevicePixelRatio();
    t.platformDispatcher.clearTextScaleFactorTestValue();
  });
  await openLesson(t, id, 0, {...sample(), 'hsk16_theme': '"light"', 'xc_onb': '1'}, book: _realBook);
  _size(t, size, fs);
  if (voice) {
    Native.I.ttsTest = 'ready';
    app.ttsTest = true;
    addTearDown(() {
      app.ttsTest = false;
      Native.I.ttsTest = 'missing';
    });
  }
  app.note['back'] = app.lm.today();
  app.note['sl'] = {id: (LessonMark(d: app.lm.today(), st: 0)..s6 = s6).toJson()};
  app.go('lesson');
  await t.pumpWidget(const XueCiApp());
  await _pumps(t);
  await _tapText(t, app.t.lsStStart);
  if (find.text(app.t.lsPolaGo).evaluate().isNotEmpty) await _tapText(t, app.t.lsPolaGo);
}

/// passes over the questions before the first that [want] takes (skipped: only the screen is looked at)
Future<void> _skipTo(WidgetTester t, bool Function(QItem) want, String what) async {
  for (var k = 0; k < 12 && !want(_st(t).q); k++) {
    await t.pump(const Duration(milliseconds: StageScreenState.typingMs + 100));
    await _tapText(t, app.t.lsSkipQ);
    await _tapText(t, app.t.lsNext);
  }
  expect(want(_st(t).q), isTrue, reason: '$what: ${[for (final x in _st(t).quiz.items) x.kind.name]}');
  await t.pump(const Duration(milliseconds: StageScreenState.typingMs + 100));
}

Finder get _field => find.descendant(of: find.byType(AnswerBox), matching: find.byType(TextField));

/// taps the answer field and raises a 300 dp keyboard over a few frames: the same field stays, the keyboard stays
/// open, and the field ends above the keyboard; returns the field's box
Future<Rect> _keyboard(WidgetTester t, String what, {double height = 640, double kb = _kb}) async {
  expect(_field, findsOneWidget, reason: '$what: an answer box');
  await t.ensureVisible(_field);
  await t.tap(_field);
  await t.pump();
  final editing = t.state(find.descendant(of: _field, matching: find.byType(EditableText)));
  expect(t.testTextInput.isVisible, isTrue, reason: '$what: a tap on the field opens the keyboard');
  for (final h in [kb * .2, kb * .53, kb * .87, kb]) {
    t.view.viewInsets = FakeViewPadding(bottom: h * 2.625);
    await t.pump(const Duration(milliseconds: 16));
    expect(identical(t.state(find.descendant(of: _field, matching: find.byType(EditableText))), editing), isTrue,
        reason: '$what: the field is kept while the keyboard rises (${h.round()} dp)');
    expect(t.testTextInput.isVisible, isTrue, reason: '$what: the keyboard stays open (${h.round()} dp)');
  }
  await t.pump(const Duration(milliseconds: 400));
  expect(t.testTextInput.isVisible, isTrue, reason: '$what: the keyboard is still open');
  final r = t.getRect(_field);
  expect(r.bottom, lessThanOrEqualTo(height - kb + .5), reason: '$what: the field sits above the keyboard');
  expect(r.top, greaterThanOrEqualTo(0), reason: '$what: the field is on the screen');
  // the button that sends the answer is above the keyboard too
  final send = find.descendant(of: find.byType(AnswerBox), matching: find.bySemanticsLabel(RegExp('^(${app.t.lsCheck}|${app.t.lsSaveAns})')));
  if (send.evaluate().isNotEmpty) {
    expect(t.getRect(send.first).bottom, lessThanOrEqualTo(height - kb + .5), reason: '$what: the button is not hidden');
  }
  expect(t.takeException(), isNull, reason: what);
  return r;
}

Future<void> _leave(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 8));
}

/// the main button is on the screen once scrolled to, and nothing overflowed
Future<void> _reach(WidgetTester t, String what, Size size) async {
  expect(t.takeException(), isNull, reason: '$what: no overflow');
  final main = find.byType(LMain);
  if (main.evaluate().isEmpty) return;
  await t.ensureVisible(main.last);
  await t.pump(const Duration(milliseconds: 300));
  final r = t.getRect(main.last);
  expect(r.top, greaterThanOrEqualTo(0), reason: '$what: the main button can be reached');
  expect(r.bottom, lessThanOrEqualTo(size.height + .5), reason: '$what: the main button can be reached');
  expect(r.height, greaterThanOrEqualTo(44), reason: '$what: big enough to tap');
}

void main() {
  setUpAll(() async {
    noBlur = true;
    await loadFonts();
  });

  // ---------------------------------------------------------------- 8: the keyboard in the stages
  for (final fs in [1.0, 1.6]) {
    testWidgets('写: the typed reply keeps its field and stays above the keyboard (text ${fs}x)', (t) async {
      await _open(t, 'h3-05', 1 | 2 | 4 | 8 | 16, fs: fs);
      expect(_st(t).s, LStage.rangkai);
      await _skipTo(t, (x) => x.kind == QKind.reply, '写 reply');
      await _keyboard(t, '写 reply');
      await _leave(t);
    });
  }

  // 写's situation: every chapter answers its new moment as the surprise in 懂 (plan v10.4, lesson_new_items_test
  // checks all 96), so 写 has no situation to type; the surprise below is that answer box

  testWidgets('懂: the surprise answer keeps its field above the keyboard', (t) async {
    await _open(t, 'h3-05', 1 | 2 | 4);
    expect(_st(t).s, LStage.paham);
    await _skipTo(t, (x) => x.kind == QKind.surprise, '懂 surprise');
    await _keyboard(t, '懂 surprise');
    await _leave(t);
  });

  testWidgets('法: the own sentence typed with the pattern keeps its field above the keyboard', (t) async {
    await _open(t, 'h4-01', 1 | 2);
    expect(_st(t).s, LStage.pola);
    await _skipTo(t, (x) => x.kind == QKind.make && x.pieces.isEmpty, '法 make');
    await _keyboard(t, '法 make');
    await _leave(t);
  });

  testWidgets('写: the dictation keeps its field above the keyboard', (t) async {
    await _open(t, 'h3-05', 1 | 2 | 4 | 8 | 16, voice: true);
    await _skipTo(t, (x) => x.kind == QKind.dict, '写 dictation');
    await _keyboard(t, '写 dictation');
    await _leave(t);
  });

  for (final fs in [1.0, 1.6]) {
    testWidgets('写: the picture + word keeps its field above the keyboard (text ${fs}x)', (t) async {
      await _open(t, 'h4-01', 1 | 2 | 4 | 8 | 16, fs: fs);
      await _skipTo(t, (x) => x.kind == QKind.picBuild, '写 picture + word');
      await _keyboard(t, '写 picture + word');
      await _leave(t);
    });
  }

  // ---------------------------------------------------------------- 9: landscape
  for (final fs in [1.0, 1.6]) {
    testWidgets('landscape (text ${fs}x): the stage screen, a question, the result; a typed answer survives turning',
        (t) async {
      await _open(t, 'h4-01', 1 | 2 | 4 | 8 | 16, size: _landscape, fs: fs);
      await _reach(t, 'stage, landscape', _landscape);
      await _skipTo(t, (x) => x.kind == QKind.picBuild, 'landscape picture + word');
      await _reach(t, 'question, landscape', _landscape);
      // typed in landscape, then the phone turns upright and back: the answer is still there
      await t.ensureVisible(_field);
      await t.enterText(_field, '这双鞋很合适');
      await t.pump();
      _size(t, _portrait, fs);
      await _pumps(t, 2);
      expect(t.widget<TextField>(_field).controller!.text, '这双鞋很合适', reason: 'kept after turning upright');
      expect(t.takeException(), isNull);
      _size(t, _landscape, fs);
      await _pumps(t, 2);
      expect(t.widget<TextField>(_field).controller!.text, '这双鞋很合适', reason: 'kept after turning back');
      // with the keyboard up in landscape the field is still above it
      // a phone's keyboard in landscape takes about half the height
      await _keyboard(t, 'landscape picture + word', height: _landscape.height, kb: 180);
      await _leave(t);
    });

    testWidgets('landscape (text ${fs}x): Tiru, its mic card and the line followed without a score', (t) async {
      await _open(t, 'h1-01', 1 | 2 | 4 | 8, size: _landscape, fs: fs);
      expect(_st(t).s, LStage.tiru);
      await t.pump(const Duration(milliseconds: StageScreenState.typingMs + 400));
      await _pumps(t, 3);
      await _reach(t, 'Tiru, landscape', _landscape);
      final follow = find.text(app.t.lsFollowNoScore);
      if (follow.evaluate().isNotEmpty) {
        await t.ensureVisible(follow.first);
        await t.pump();
        final r = t.getRect(follow.first);
        expect(r.bottom, lessThanOrEqualTo(_landscape.height + .5), reason: 'the follow button can be reached');
      }
      expect(t.takeException(), isNull);
      await _leave(t);
    });

    testWidgets('landscape (text ${fs}x): Latihan bicara, its lines and the end', (t) async {
      addTearDown(() {
        t.view.resetPhysicalSize();
        t.view.resetDevicePixelRatio();
        t.platformDispatcher.clearTextScaleFactorTestValue();
      });
      await openLesson(t, 'h1-01', 0, {...sample(), 'hsk16_theme': '"light"', 'xc_onb': '1'});
      _size(t, _landscape, fs);
      final m = LessonMarks.of(app, 'h1-01')!..s6 = 1 << LStage.tiru.index;
      app.note['sl'] = {'h1-01': m.toJson()};
      app.note['back'] = app.lm.today();
      app.go('syllabus');
      await t.pumpWidget(const XueCiApp());
      await _pumps(t);
      final talk = ShadowBook.cur!.forChapter('h1-01').first;
      navKey.currentState!.push(MaterialPageRoute<void>(builder: (_) => ShadowTalkScreen(ch: chapter(app, 'h1-01'), talk: talk)));
      await _pumps(t, 8);
      expect(find.byType(ShadowTalkScreen), findsOneWidget);
      expect(t.takeException(), isNull, reason: 'Latihan bicara, landscape: no overflow');
      // every visible button on the screen is inside it
      for (final e in find.descendant(of: find.byType(ShadowTalkScreen), matching: find.byType(FilledButton)).evaluate()) {
        final r = t.getRect(find.byWidget(e.widget));
        expect(r.right, lessThanOrEqualTo(_landscape.width + .5));
      }
      await _leave(t);
    });
  }
}
