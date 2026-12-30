// D5 (29 Dec 2026): on the role page of a chapter's revisit the page is built another way once the keyboard takes room.
// The field was made anew there, lost the keyboard, the keyboard closed, and nothing could be typed. Here the keyboard
// opens, an answer is typed and sent, on three phones and one lying down.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/lesson.dart';
import 'package:xueci/ui/art_img.dart';
import 'package:xueci/ui/lesson.dart' show lessonChapter;
import 'package:xueci/ui/lesson/answers.dart';
import 'package:xueci/ui/lesson/common.dart' show Verdict;

import 'dna_test.dart' show close, open, steps;
import 'lesson_shots_test.dart' show openLesson;
import 'screens_test.dart' show loadFonts, sample;
import 'story_pics_test.dart' show panelBytes, storyBook;

void main() {
  setUpAll(loadFonts);
  tearDown(() {
    ArtStore.testIndex = null;
    ArtStore.testRead = null;
    LessonNav.revisit = false;
  });

  for (final (n, size, kb, fs) in [
    ('360x640', const Size(360, 640), 290.0, 1.0),
    ('360x640, large text', const Size(360, 640), 290.0, 1.6),
    ('393x851', const Size(393, 851), 330.0, 1.0),
    ('412x892', const Size(412, 892), 340.0, 1.0),
    ('lying down', const Size(800, 360), 200.0, 1.0),
    ('lying down, large text', const Size(800, 360), 200.0, 1.6),
  ]) {
    testWidgets('the revisit: the keyboard stays open and an answer is typed and sent, $n', (t) async {
      ArtStore.testIndex = {for (final k in ['1', '2', '3', '4', '5', '6', '7', '8', 'p1', 'p2', 'p3']) ArtImg.panelPath('h2-01-$k'), ArtImg.scenePath('h2-01')};
      ArtStore.testRead = (x) async => panelBytes(x);
      await openLesson(t, 'h2-01', 0, {...sample(), 'hsk16_theme': '"light"', 'xc_onb': '1'}, lang: 'id', revisit: true, book: () => storyBook(const {1, 2, 3, 4, 5, 6}));
      final day = app.lm.today();
      app.note['sl'] = {'h2-01': (LessonMark(st: LessonMarks.steps, d: day - 3, rv: day, q: 90)..s6 = 63).toJson()};
      app.note['back'] = day;
      await open(t, size, fs, () => app.go('lesson'));
      await t.runAsync(() => Future.delayed(const Duration(milliseconds: 400)));
      await steps(t, 20);
      Future<void> tapText(String s) async {
        app.toastV.value = null;
        await t.ensureVisible(find.text(s).last);
        await steps(t, 4);
        await t.tap(find.text(s).last, warnIfMissed: false);
        await steps(t, 26);
      }

      await tapText(app.mapc.rvGo);
      final l = LessonBuilder.build(app, lessonChapter(app, 'h2-01')!, book: LessonBook.cur, revisit: true)!;
      final d = l.role.firstWhere((x) => x.learner);
      if (find.byType(AnswerBox).evaluate().isEmpty) await tapText(d.tr);

      final f = find.descendant(of: find.byType(AnswerBox), matching: find.byType(EditableText));
      await t.ensureVisible(f);
      await steps(t, 4);
      await t.tap(f, warnIfMissed: false);
      await t.pump();
      expect(t.testTextInput.isVisible, isTrue, reason: 'a tap opens the keyboard');
      for (var k = 1; k <= 10; k++) {
        t.view.viewInsets = FakeViewPadding(bottom: kb * k / 10 * t.view.devicePixelRatio);
        await t.pump(const Duration(milliseconds: 25));
      }
      await steps(t, 10);
      expect(t.testTextInput.isVisible, isTrue, reason: 'the keyboard stays open');
      final r = t.getRect(f);
      expect(r.top, greaterThan(0));
      expect(r.bottom, lessThanOrEqualTo(size.height - kb), reason: 'the field stands over the keyboard');
      expect(find.text(d.tr).hitTestable(), findsWidgets, reason: 'what to say is in sight');

      // (through the keyboard's own connection: a field that was made anew has none)
      t.testTextInput.enterText(d.zh);
      await t.pump();
      expect(t.widget<EditableText>(f).controller.text, d.zh);
      await t.testTextInput.receiveAction(TextInputAction.done);
      t.view.viewInsets = FakeViewPadding.zero;
      await steps(t, 26);
      expect(find.byType(Verdict), findsWidgets, reason: 'the answer was sent');
      expect(find.text(app.t.lsRight), findsWidgets);
      expect(t.takeException(), isNull);
      await close(t);
    });
  }
}
