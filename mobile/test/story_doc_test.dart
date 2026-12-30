// The readings of HSK 4–6 (28 Dec 2026): their questions in 懂 came without the reading, so nobody could answer them. The
// reading stands over them now, its speaker beside it, its meaning after the answer.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/chapter_quiz.dart';
import 'package:xueci/app/lesson.dart';
import 'package:xueci/app/me.dart' show Me;
import 'package:xueci/app/native.dart';
import 'package:xueci/app/syllabus.dart';
import 'package:xueci/ui/lesson/pic_items.dart';
import 'package:xueci/ui/lesson/stage_flow.dart';
import 'package:xueci/ui/shell.dart' show XueCiApp;
import 'package:xueci/ui/word_ui.dart' show Spk;

import 'lesson_shots_test.dart' show openLesson;
import 'lesson_test.dart' show bootLesson;
import 'screens_test.dart' show loadFonts, sample;

LessonBook book() {
  Object? read(String f) => Me.filler(app).fillTree(json.decode(File('assets/data/$f.json').readAsStringSync()));
  return LessonBook(LessonBook.parseBlocks(read('lesson')), LessonBook.parseStories(read('story')));
}

StageScreenState st(WidgetTester t) => t.state<StageScreenState>(find.byType(StageScreen));
Future<void> pumps(WidgetTester t, [int n = 6]) async {
  for (var k = 0; k < n; k++) {
    await t.pump(const Duration(milliseconds: 200));
  }
}

Future<void> tap(WidgetTester t, String s) async {
  app.toastV.value = null;
  await t.pump();
  await t.ensureVisible(find.text(s).first);
  await t.pump();
  await t.tap(find.text(s).first, warnIfMissed: false);
  await pumps(t, 3);
}

void main() {
  setUpAll(loadFonts);

  test('every chapter of HSK 4–6 asks about its reading, and says that the reading belongs over the question', () async {
    final a = await bootLesson();
    final b = LessonBook.cur = book();
    var n = 0;
    for (var lv = 4; lv <= 6; lv++) {
      for (final ch in SyllabusEngine.chaptersFor(a, lv)) {
        final l = LessonBuilder.build(a, ch, book: b)!;
        expect(l.story, isNotNull, reason: ch.id);
        final asked = {for (final q in l.story!.qs) q.q.zh};
        for (var seed = 1; seed < 4; seed++) {
          final items = ChapterQuiz.stage(a, l, LStage.paham, seed: seed).items.where((x) => x.kind == QKind.story);
          for (final x in items) {
            expect(x.claim == readingClaim, asked.contains(x.ask), reason: '${ch.id}: ${x.ask}');
            // the review queue keeps it so
            expect(QItem.fromJson(a, l, json.decode(json.encode(x.toJson(l))) as Map)?.claim, x.claim);
          }
          n += items.length;
        }
      }
    }
    expect(n, greaterThan(150));
  });

  for (final (name, theme, size, text) in [
    ('light', 'light', const Size(412, 892), 1.0),
    ('small', 'dark', const Size(360, 680), 1.0),
    ('big', 'light', const Size(412, 892), 1.6),
    ('side', 'light', const Size(892, 412), 1.0),
  ]) {
    testWidgets('the reading over its question $name', (t) async {
      t.view.physicalSize = size * 2;
      t.view.devicePixelRatio = 2;
      t.platformDispatcher.textScaleFactorTestValue = text;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(t.view.reset);
      Native.I.ttsTest = 'ready';
      addTearDown(() => Native.I.ttsTest = 'missing');
      await openLesson(t, 'h4-01', 0, {...sample(), 'hsk16_theme': '"$theme"'}, book: book);
      app.ttsTest = true;
      app.note['back'] = app.lm.today();
      app.note['sl'] = {'h4-01': (LessonMark(d: app.lm.today(), st: 0)..s6 = 7).toJson()};
      app.go('lesson');
      await t.pumpWidget(const XueCiApp());
      await pumps(t);
      await tap(t, app.t.lsStStart);
      for (var k = 0; k < 8 && st(t).q.claim != readingClaim; k++) {
        await tap(t, app.t.lsSkipQ);
        await tap(t, app.t.lsNext);
      }
      final q = st(t).q;
      expect(q.claim, readingClaim);
      final doc = find.byType(StoryDoc);
      expect(doc, findsOneWidget);
      expect(find.descendant(of: doc, matching: find.byType(Spk)), findsNothing); // read, not heard (Josh, 30 Dec 2026)
      final story = LessonBook.cur!.story('h4-01')!;
      expect(find.text(story.text.trIn(app.lang)), findsNothing);
      expect(t.takeException(), isNull);
      await t.pump(const Duration(seconds: 1));
      app.toastV.value = null;
      await t.pump(const Duration(milliseconds: 700));
      await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/st-$name.png'));
      await t.ensureVisible(find.text(q.opts[q.ans]).last);
      await pumps(t, 2);
      await t.tap(find.text(q.opts[q.ans]).last, warnIfMissed: false);
      await pumps(t, 4);
      expect(st(t).ok, isTrue);
      expect(find.text(story.text.trIn(app.lang), skipOffstage: false), findsOneWidget);
      await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/st-$name-after.png'));
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 8));
    });
  }
}
