// UI/UX audit round 2 (Dec 2026, batch E): the keyboard. Josh's screenshot of the 景 step showed the keyboard over
// the clerk's line and the answer box. The shell now shrinks the screen stage above the keyboard (KeyboardRoom), and
// the lesson's answer box quotes the line it answers right above the field while the keyboard is open (the dock).
// Also: make_art.py reads every lesson `spot:` line into the scenes (before, a comment cut emptied each heading).
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/lesson.dart';
import 'package:xueci/ui/lesson.dart' show lessonNineSteps;
import 'package:xueci/ui/glass.dart' show noBlur;
import 'package:xueci/ui/keyboard.dart';
import 'package:xueci/ui/lesson/common.dart' show KeyChips, LMain;
import 'package:xueci/ui/shell.dart' show XueCiApp;
import 'package:xueci/ui/lesson/answers.dart';

import 'lesson_shots_test.dart' show openLesson;
import 'screens_test.dart' show loadFonts, sample;

const _kb = 300.0;

/// opens the lesson on [step] on a 360×640 phone at [fs] text size, taps the answer field and raises a 300 dp
/// keyboard; null when the step shows no answer box
Future<Rect?> _typeIn(WidgetTester t, int step, {double fs = 1, String id = 'h3-05'}) async {
  await openLesson(t, id, step, {...sample(), 'hsk16_theme': '"light"', 'xc_onb': '1'});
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
  if (field.evaluate().isEmpty) return null;
  await t.ensureVisible(field);
  await t.tap(field);
  await t.pump();
  final editing = t.state(find.descendant(of: field, matching: find.byType(EditableText)));
  expect(t.testTextInput.isVisible, isTrue, reason: 'step $step: a tap on the field opens the keyboard');
  // the keyboard rises over a few frames, as the OS reports it
  for (final h in [60.0, 160.0, 260.0, _kb]) {
    t.view.viewInsets = FakeViewPadding(bottom: h * 2.625);
    await t.pump(const Duration(milliseconds: 16));
    // Josh, 20 Dec 2026: the keyboard flashed up and closed at once. When the dock came in, the field was built
    // anew and its new EditableText had no connection to the keyboard. The same field must stay, keyboard open.
    expect(identical(t.state(find.descendant(of: field, matching: find.byType(EditableText))), editing), isTrue,
        reason: 'step $step: the field is kept while the keyboard rises (${h.round()} dp)');
    expect(t.testTextInput.isVisible, isTrue, reason: 'step $step: the keyboard stays open (${h.round()} dp)');
  }
  await t.pump(const Duration(milliseconds: 400));
  expect(t.testTextInput.isVisible, isTrue, reason: 'step $step: the keyboard is still open');
  return t.getRect(field);
}

Future<void> _leave(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 8));
}

void main() {
  setUpAll(() async {
    noBlur = true;
    // these test the steps of v2.0.6 that the revisit still uses (a first lesson goes by stages since plan v10)
    lessonNineSteps = true;
    await loadFonts();
  });
  tearDownAll(() => lessonNineSteps = false);

  for (final fs in [1.0, 1.6]) {
    testWidgets('景: with the keyboard open the line, the field and the button stay above it (text ${fs}x)', (t) async {
      final r = await _typeIn(t, LStep.scene.index, fs: fs);
      expect(r, isNotNull, reason: 'the 景 step has an answer box');
      const top = 640 - _kb;
      expect(r!.bottom, lessThanOrEqualTo(top), reason: 'the field sits above the keyboard');
      expect(r.top, greaterThanOrEqualTo(0));
      // the dock's quote: the line being answered, right above the field
      final quote = find.bySemanticsLabel(RegExp('^${app.t.lsAskLabel}: '));
      expect(quote, findsOneWidget, reason: 'the line answered shows again above the field');
      final q = t.getRect(quote);
      expect(q.bottom, lessThanOrEqualTo(r.top + 1));
      // (clear of the floating title, 48 dp at the top)
      expect(q.top, greaterThanOrEqualTo(48), reason: 'the quote is not under the floating title');
      // the dock's own button beside the field (the full-width one would not fit over the keyboard)
      expect(find.descendant(of: find.byType(AnswerBox), matching: find.byType(LMain)), findsNothing);
      final save = find.bySemanticsLabel(app.t.lsSaveAns);
      expect(save, findsOneWidget);
      expect(t.getRect(save).bottom, lessThanOrEqualTo(top + .5), reason: 'the save button is not hidden');
      expect(t.takeException(), isNull);
      await _leave(t);
    });
  }

  testWidgets('every lesson step with an answer box keeps the field above the keyboard', (t) async {
    final seen = <int>[];
    for (var step = 0; step < LessonMarks.steps; step++) {
      final r = await _typeIn(t, step);
      if (r != null) {
        seen.add(step);
        expect(r.bottom, lessThanOrEqualTo(640 - _kb), reason: 'step $step');
      }
      expect(t.takeException(), isNull, reason: 'step $step');
      await _leave(t);
    }
    expect(seen, contains(LStep.scene.index));
    expect(seen.length, greaterThanOrEqualTo(3), reason: 'steps with a free answer: $seen');
  });

  testWidgets('景: a key word goes in where the caret is, never over what was typed or the pinyin being composed', (t) async {
    final r = await _typeIn(t, LStep.scene.index);
    expect(r, isNotNull);
    final field = find.descendant(of: find.byType(AnswerBox), matching: find.byType(TextField));
    TextEditingController c() => t.widget<TextField>(field).controller!;
    final chips = find.byType(KeyChips);
    expect(chips, findsWidgets, reason: 'HSK 3: the key words show at once');
    final k = t.widget<KeyChips>(chips.first).keys.first.h;
    Future<void> tapKey() async {
      // the dock's own row of key words (the keyboard is open)
      await t.tap(find.descendant(of: chips.last, matching: find.text(k)).first);
      await t.pump(const Duration(milliseconds: 200));
    }

    // typed text, the caret in the middle: the word goes there, nothing is replaced
    t.testTextInput.updateEditingValue(const TextEditingValue(text: '我想', selection: TextSelection.collapsed(offset: 1)));
    await t.pump();
    await tapKey();
    expect(c().text, '我$k想');
    expect(c().selection, TextSelection.collapsed(offset: 1 + k.length));
    // the same key twice: the word twice (a line may need it twice)
    await tapKey();
    expect(c().text, '我$k$k想');
    // pinyin still being composed stays the keyboard's: the word goes before it, the composing range moves along
    t.testTextInput.updateEditingValue(const TextEditingValue(
      text: '我xie',
      selection: TextSelection.collapsed(offset: 4),
      composing: TextRange(start: 1, end: 4),
    ));
    await t.pump();
    await tapKey();
    expect(c().text, '我${k}xie');
    expect(c().value.composing, TextRange(start: 1 + k.length, end: 4 + k.length));
    expect(t.testTextInput.isVisible, isTrue, reason: 'a key word tapped leaves the keyboard open');
    await _leave(t);
  });

  testWidgets('景: a key word tapped before the field was ever focused goes at the end', (t) async {
    await openLesson(t, 'h3-05', LStep.scene.index, {...sample(), 'hsk16_theme': '"light"', 'xc_onb': '1'});
    t.view.physicalSize = const Size(360, 640) * 2.625;
    t.view.devicePixelRatio = 2.625;
    addTearDown(() {
      t.view.resetPhysicalSize();
      t.view.resetDevicePixelRatio();
    });
    app.go('lesson');
    await t.pumpWidget(const XueCiApp());
    await t.pump(const Duration(milliseconds: 600));
    await t.pump(const Duration(milliseconds: 600));
    final keys = t.widget<KeyChips>(find.byType(KeyChips).first).keys;
    for (final k in keys.take(2)) {
      await t.ensureVisible(find.text(k.h).first);
      await t.tap(find.text(k.h).first);
      await t.pump(const Duration(milliseconds: 200));
    }
    final field = find.descendant(of: find.byType(AnswerBox), matching: find.byType(TextField));
    expect(t.widget<TextField>(field).controller!.text, keys.take(2).map((k) => k.h).join());
    await _leave(t);
  });

  testWidgets('the room: screens inside the stage see no bottom inset, the shell keeps the sky still', (t) async {
    t.view.viewInsets = const FakeViewPadding(bottom: _kb * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    late double seenInset, seenRoom;
    late Size seenSize;
    await t.pumpWidget(
      MediaQuery(
        data: MediaQueryData.fromView(t.view),
        child: KeyboardRoom(
          child: Builder(
            builder: (c) {
              seenInset = MediaQuery.viewInsetsOf(c).bottom;
              seenRoom = KeyboardRoom.inset(c);
              return LayoutBuilder(
                builder: (c, box) {
                  seenSize = box.biggest;
                  return const SizedBox.expand();
                },
              );
            },
          ),
        ),
      ),
    );
    expect(seenInset, 0);
    expect(seenRoom, _kb);
    expect(seenSize.height, closeTo(t.view.physicalSize.height / 3 - _kb, .01));
  });

  test('make_art reads every lesson spot into its scene (a comment cut used to empty each heading)', () {
    final spots = <String, Set<String>>{};
    String? ch;
    for (final f in Directory('../content/lesson').listSync().whereType<File>().where((f) => f.path.endsWith('.txt'))) {
      for (final raw in f.readAsLinesSync()) {
        if (raw.startsWith('## ')) {
          ch = raw.substring(3).trim().split(RegExp(r'\s')).first;
        } else if (ch != null && raw.startsWith('spot:')) {
          final m = RegExp(r'^spot:\s*(\S+)\s*\|').firstMatch(raw);
          if (m != null) (spots[ch] ??= {}).add(m.group(1)!);
        }
      }
    }
    expect(spots.length, 96, reason: 'every chapter has spot lines');
    final drawn = <String, Set<String>>{};
    for (final l in File('../content/art/scene_spots.tsv').readAsLinesSync()) {
      if (l.startsWith('#') || l.trim().isEmpty) continue;
      final c = l.split('\t');
      if (c.length >= 5 && c[4] == 'thing') (drawn[c[0]] ??= {}).add(c[1]);
    }
    String hex(String h) => h.runes.map((r) => r.toRadixString(16)).join('_');
    final missing = <String>[];
    spots.forEach((ch, words) {
      for (final w in words) {
        // a word with no picture yet (batch H) can't be drawn; every other one must stand where the lesson points
        if (!File('../content/art/words/${hex(w)}.svg').existsSync()) continue;
        if (!(drawn[ch]?.contains(w) ?? false)) missing.add('$ch $w');
      }
    });
    expect(missing, isEmpty);
    // the 景 picture of h4-01 (Josh's screenshot) shows the shoe shop's things, not a suitcase
    expect(drawn['h4-01'], containsAll(['鞋', '椅子']));
  });
}
