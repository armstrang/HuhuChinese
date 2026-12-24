// The revisit (回) and the culture notes, redrawn on 24 Dec 2026. Shots: test/goldens/rv-*
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/chapter_quiz.dart';
import 'package:xueci/app/lesson.dart';
import 'package:xueci/ui/art_img.dart';
import 'package:xueci/ui/glass.dart' show Press, noBlur;
import 'package:xueci/ui/lesson.dart';
import 'package:xueci/ui/lesson/answers.dart';
import 'package:xueci/ui/lesson/story_pics.dart';
import 'package:xueci/ui/lesson/stage_flow.dart';
import 'package:xueci/ui/shell.dart';
import 'package:xueci/ui/syllabus_scroll.dart';

import 'dna_test.dart' show close, looks, open, steps;
import 'lesson_shots_test.dart' show openLesson;
import 'peta_bab_test.dart' show boot, realm, skipAll;
import 'screens_test.dart' show loadFonts, sample;
import 'story_pics_test.dart' show panelBytes, storyBook;


Future<void> snap(WidgetTester t, String n) async {
  for (var k = 0; k < 3; k++) {
    await t.runAsync(() => Future.delayed(const Duration(milliseconds: 70)));
    await steps(t, 6);
  }
  app.toastV.value = null;
  await steps(t, 8);
  await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/rv-$n.png'));
}

Future<void> tapText(WidgetTester t, String s) async {
  app.toastV.value = null;
  await t.ensureVisible(find.text(s).last);
  await steps(t, 4);
  await t.tap(find.text(s).last, warnIfMissed: false);
  await steps(t, 26);
}

void main() {
  setUpAll(() async {
    noBlur = true;
    await loadFonts();
  });
  tearDown(() {
    ArtStore.testIndex = null;
    ArtStore.testRead = null;
    LessonNav.revisit = false;
  });

  for (final (name, ui, size, scale) in looks) {
    final lang = switch (name) { 'small' => 'vi', 'dark' => 'th', _ => 'id' };
    for (final wrong in [false, true]) {
      if (wrong && name != 'light') continue;
      testWidgets('the revisit $name${wrong ? ', the role wrong' : ''}', (t) async {
        ArtStore.testIndex = {for (final k in ['1', '2', '3', '4', '5', '6', '7', '8', 'p1', 'p2', 'p3']) ArtImg.panelPath('h2-01-$k'), ArtImg.scenePath('h2-01')};
        ArtStore.testRead = (x) async => panelBytes(x);
        await openLesson(t, 'h2-01', 0, {...sample(), 'hsk16_theme': ui, 'xc_onb': '1'}, lang: lang, revisit: true, book: () => storyBook(const {1, 2, 3, 4, 5, 6}));
        final day = app.lm.today();
        app.note['sl'] = {'h2-01': (LessonMark(st: LessonMarks.steps, d: day - 3, rv: day, q: 90)..s6 = 63).toJson()};
        await open(t, size, scale, () => app.go('lesson'));
        await t.runAsync(() => Future.delayed(const Duration(milliseconds: 400)));
        await steps(t, 20);
        final n = '$name${wrong ? '-wrong' : ''}';
        expect(StoryPics.on(LessonBuilder.build(app, lessonChapter(app, 'h2-01')!, book: LessonBook.cur, revisit: true)!), isTrue);
        await snap(t, '1-open-$n');
        await tapText(t, app.mapc.rvGo);
        final l = LessonBuilder.build(app, lessonChapter(app, 'h2-01')!, book: LessonBook.cur, revisit: true)!;
        final turns = l.role.where((d) => d.learner).take(4).toList();
        for (final (k, d) in turns.indexed) {
          if (find.byType(AnswerBox).evaluate().isEmpty) {
            if (k == 0) await snap(t, '2-pick-$n');
            await tapText(t, d.tr);
          }
          if (k == 0) await snap(t, '2-role-$n');
          await t.enterText(find.byType(TextField).first, wrong ? '不知道' : d.zh);
          await steps(t, 6);
          await tapText(t, app.t.lsCheck);
          if (k == 0) await snap(t, '3-said-$n');
          await tapText(t, app.t.lsNext);
        }
        final s = t.state<StageScreenState>(find.byType(StageScreen));
        for (var k = 0; k < s.quiz.items.length; k++) {
          final q = s.q;
          final miss = wrong && k == 0;
          if (k == 0) await snap(t, '4-quiz-$n');
          if (q.kind == QKind.make || q.kind == QKind.pattern) await snap(t, '5-pattern-$n');
          if (q.pieces.isNotEmpty) {
            for (final x in q.pieces) {
              await t.tap(find.descendant(of: find.byType(PiecesBox), matching: find.ancestor(of: find.text(x), matching: find.byType(Press))).first, warnIfMissed: false);
              await steps(t, 4);
            }
            await steps(t, 6);
            if (s.ok == null) await tapText(t, app.t.lsCheck);
          } else if (q.open) {
            await t.enterText(find.byType(TextField).first, q.task?.model.zh ?? q.ok.first);
            await steps(t, 6);
            await tapText(t, app.t.lsCheck);
          } else {
            t.widget<Choices>(find.byType(Choices)).onPick(miss ? (q.ans + 1) % q.opts.length : q.ans);
            await steps(t, 14);
          }
          expect(s.ok, !miss, reason: '${q.kind} ${q.ask}');
          await tapText(t, app.t.lsNext);
        }
        if (wrong) {
          await snap(t, '6-why-$n');
          await tapText(t, app.t.lsToEnd);
        }
        expect(LessonMarks.sealed(app, 'h2-01'), !wrong);
        if (wrong) expect(find.textContaining(app.mapc.lackRole), findsOneWidget);
        await snap(t, '7-end-$n');
        await close(t);
      });
    }

    testWidgets('culture notes $name', (t) async {
      await boot(t, ui: ui, lang: lang);
      realm(2);
      skipAll(2, 3);
      await open(t, size, scale, () => app.go('syllabus'));
      final notes = t.widget<HandScroll>(find.byType(HandScroll)).notes;
      expect(notes[0]!.open, isTrue);
      notes[0]!.onTap();
      await steps(t, 24);
      await snap(t, 'note-$name');
      await tapText(t, app.mapc.notesAll);
      await snap(t, 'notes-$name');
      await close(t);
    });
  }
}
