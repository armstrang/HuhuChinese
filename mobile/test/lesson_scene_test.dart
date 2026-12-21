// UI/UX audit round 2 (Dec 2026, batch F): the 景 step. Key words to use show as chips at HSK 1–3 and wait behind
// "Bantu" at HSK 4–6 (the data has had them for every chapter); the scene shows the real place name, taken from
// the painting the chapter uses (or a `place:` line), not the old map name; a 9-part step bar with the step's name
// replaces the nine faded brush seals. Everything new keeps WCAG contrast in light, dark and true black.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/lesson.dart';
import 'package:xueci/app/lesson/places.dart';
import 'package:xueci/app/syllabus.dart';
import 'package:xueci/ui/glass.dart' show noBlur;
import 'package:xueci/ui/lesson.dart';
import 'package:xueci/ui/lesson/common.dart' show KeyChips;
import 'package:xueci/ui/shell.dart' show XueCiApp;

import 'contrast_test.dart' show check;
import 'screens_test.dart' show bootApp, loadFonts, sample;

final _key = GlobalKey();

/// the real lesson book (assets/data, built by make_assets) on chapter [id], step 景
Future<void> _open(WidgetTester t, String id, {String theme = 'light', double fs = 1, Size size = const Size(412, 892)}) async {
  await t.runAsync(() async {
    SyllabusEngine.clearCache();
    await bootApp({...sample(), 'hsk16_theme': '"$theme"', 'xc_onb': '1'}, lang: 'id');
    app.note['me'] ??= {'g': 'f', 'n': '明月', 'c': 'id', 'k': 1};
    LessonBook.cur = LessonBook(
      LessonBook.parseBlocks(json.decode(File('assets/data/lesson.json').readAsStringSync())),
      LessonBook.parseStories(json.decode(File('assets/data/story.json').readAsStringSync())),
    );
    await loadLesson(app, id);
  });
  LessonMarks.reach(app, id, 0);
  app.note['sl'] = {id: LessonMarks.of(app, id)!.toJson()};
  lessonQuizSeed = 3;
  LessonNav.chapterId = id;
  LessonNav.revisit = false;
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  t.platformDispatcher.textScaleFactorTestValue = fs;
  addTearDown(() {
    t.view.resetPhysicalSize();
    t.view.resetDevicePixelRatio();
    t.platformDispatcher.clearTextScaleFactorTestValue();
  });
  app.go('lesson');
  await t.pumpWidget(RepaintBoundary(key: _key, child: const XueCiApp()));
  await t.pump(const Duration(milliseconds: 600));
  await t.pump(const Duration(milliseconds: 700));
}

Future<void> _close(WidgetTester t) async {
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

  test('every chapter has a painting, and every painting has a place name in 4 languages with hanzi', () {
    final blocks = LessonBook.parseBlocks(json.decode(File('assets/data/lesson.json').readAsStringSync()));
    expect(blocks.length, 96);
    final chars = File('assets/fonts/charset.txt').readAsStringSync();
    for (final e in blocks.entries) {
      final art = e.value.art ?? '';
      expect(art, isNotEmpty, reason: '${e.key} has no painting');
      final n = artPlaceNames[art];
      expect(n, isNotNull, reason: '${e.key}: no name for $art');
      for (final lang in ['id', 'en', 'th', 'vi', 'zh']) {
        expect(n![lang], isNotEmpty, reason: '$art $lang');
      }
      for (final ch in n!['zh']!.runes) {
        expect(chars.contains(String.fromCharCode(ch)), isTrue, reason: '$art: ${String.fromCharCode(ch)} not in the font');
      }
    }
  });

  testWidgets('HSK 3: the key words show; the place is the painting\'s (Kantor · 办公室)', (t) async {
    await _open(t, 'h3-05');
    expect(find.byType(KeyChips), findsWidgets);
    expect(find.text(app.t.lsKeys), findsOneWidget);
    expect(find.textContaining('办公室'), findsWidgets);
    expect(find.text(app.t.lsHelp), findsNothing);
    await _close(t);
  });

  testWidgets('HSK 4: the key words wait behind Bantu; the shoe shop scene says Toko sepatu · 鞋店 (batch I, UR2-1)', (t) async {
    await _open(t, 'h4-01');
    expect(find.byType(KeyChips), findsNothing);
    expect(find.textContaining('鞋店'), findsWidgets);
    final help = find.text(app.t.lsHelp);
    await t.ensureVisible(help);
    await t.tap(help);
    await t.pump(const Duration(milliseconds: 300));
    expect(find.byType(KeyChips), findsWidgets);
    await _close(t);
  });

  testWidgets('a chip puts its word in the answer box', (t) async {
    await _open(t, 'h3-05');
    final chip = find.descendant(of: find.byType(KeyChips).first, matching: find.byType(Semantics)).first;
    await t.ensureVisible(chip);
    await t.tap(chip, warnIfMissed: false);
    await t.pump(const Duration(milliseconds: 300));
    final field = tester(t).firstWhere((w) => w.controller != null && w.controller!.text.isNotEmpty, orElse: () => const TextField());
    expect(field.controller?.text ?? '', isNotEmpty);
    await _close(t);
  });

  testWidgets('the step bar: the step\'s name and n/9; a tap lists all 9 steps', (t) async {
    await _open(t, 'h3-05');
    expect(find.byType(StepBar), findsOneWidget);
    expect(find.textContaining('1/9'), findsOneWidget);
    final names = [for (final n in app.t.lsSteps) '$n'];
    expect(find.text(names.first), findsOneWidget);
    await t.tap(find.byType(StepBar));
    await t.pump(const Duration(milliseconds: 700));
    await t.pump(const Duration(milliseconds: 700));
    expect(find.text(app.t.lsStepsT), findsOneWidget);
    for (final n in names) {
      expect(find.text(n), findsWidgets, reason: n);
    }
    expect(find.text(app.t.lsStepNow), findsOneWidget);
    await _close(t);
  });

  testWidgets('160% text on a small phone: the chips and the step bar fit (no overflow)', (t) async {
    await _open(t, 'h3-05', fs: 1.6, size: const Size(360, 640));
    expect(t.takeException(), isNull);
    await t.scrollUntilVisible(find.byType(KeyChips).first, 200, scrollable: find.byType(Scrollable).first);
    await t.pump(const Duration(milliseconds: 300));
    expect(t.takeException(), isNull);
    await _close(t);
  });

  for (final theme in ['light', 'dark', 'black']) {
    testWidgets('contrast $theme: the place name, the key words, the step bar and the free note', (t) async {
      await _open(t, 'h3-05', theme: theme, size: const Size(412, 1400));
      final mine = <String>{
        app.t.lsKeys,
        app.t.lsFreeNote,
        app.t.lsFreeNoteType,
        for (final n in app.t.lsSteps) '$n',
        '1/9',
      };
      final f = (await check(t, _key, '$theme/景')).where((x) {
        return mine.contains(x.text) || x.text.contains('办公室') || x.text.contains(' · ') || x.text.contains('帮') || x.text.contains('邮件');
      }).toList();
      expect(f, isEmpty, reason: f.join('\n'));
      await _close(t);
    });
  }
}

List<TextField> tester(WidgetTester t) => t.widgetList<TextField>(find.byType(TextField)).toList();
