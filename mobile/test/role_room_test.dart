// K-M1 (30 Dec 2026, QA): on a small phone with the largest text the role page of a chapter's revisit put the field and
// "check" under the edge of the screen, with nothing to scroll and no way past it. On every turn the task, the field and
// the button are in sight or can be scrolled to; with the keyboard open the field stands over it.
// By itself: for each language the chapters with the longest tasks, and those QA named. ALL=1 = every HSK 1-6 chapter
// (no pictures); FS=1.3 = another text size.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/lesson.dart';
import 'package:xueci/app/syllabus.dart';
import 'package:xueci/ui/art_img.dart';
import 'package:xueci/ui/lesson.dart' show lessonChapter, loadLesson;
import 'package:xueci/ui/lesson/answers.dart';
import 'package:xueci/ui/lesson/common.dart' show LChoice;
import 'package:xueci/ui/lesson/role_step.dart';
import 'package:xueci/ui/lesson/story_pics.dart';

import 'dna_test.dart' show close, open;
import 'lesson_shots_test.dart' show openLesson;
import 'screens_test.dart' show loadFonts, sample;
import 'story_pics_test.dart' show panelBytes, storyBook;

const _size = Size(360, 640);
const _kb = 290.0;
final _all = Platform.environment.containsKey('ALL');
final _fs = double.parse(Platform.environment['FS'] ?? '1.6');
const _qa = ['h5-15', 'h5-17', 'h5-20', 'h6-08', 'h6-11', 'h6-12'];

Future<void> _st(WidgetTester t, [int n = 4]) async {
  for (var i = 0; i < n; i++) {
    await t.pump(const Duration(milliseconds: 160));
  }
}

/// scrolls to [f] as a finger could, and says what is wrong ('' = it stands whole on the page)
Future<String> _reach(WidgetTester t, Finder f, double end, {bool taps = true}) async {
  if (f.evaluate().isEmpty) return 'missing';
  var r = t.getRect(f.first);
  if (r.top < 60 || r.bottom > end) {
    final s = Scrollable.maybeOf(t.element(f.first));
    if (s == null) return 'at ${r.top.round()}–${r.bottom.round()}, nothing scrolls';
    await Scrollable.ensureVisible(t.element(f.first), alignment: .9);
    await t.pump();
    r = t.getRect(f.first);
  }
  return r.top >= 0 && r.bottom <= end + .5 && (!taps || f.hitTestable().evaluate().isNotEmpty) ? '' : 'at ${r.top.round()}–${r.bottom.round()} of $end';
}

void main() {
  setUpAll(loadFonts);
  tearDown(() {
    ArtStore.testIndex = null;
    ArtStore.testRead = null;
    LessonNav.revisit = false;
    StoryPics.preview = false;
  });

  for (final lang in const ['id', 'en', 'th', 'vi']) {
    testWidgets('the revisit\'s role page, $lang: task, field and button can be reached at the largest text', (t) async {
      ArtStore.testRead = (x) async => panelBytes(x);
      await openLesson(t, 'h5-15', 0, {...sample(), 'hsk16_theme': '"light"', 'xc_onb': '1'}, lang: lang, revisit: true, book: () => storyBook(const {1, 2, 3, 4, 5, 6}));
      app.note['back'] = app.lm.today();
      final book = LessonBook.cur!;
      final all = [for (var lv = 1; lv <= 6; lv++) for (final c in SyllabusEngine.chaptersFor(app, lv)) c.id];
      ArtStore.testIndex = {
        for (final id in all) ...[for (final k in ['1', '2', '3', '4', '5', '6', '7', '8', 'p1', 'p2', 'p3']) ArtImg.panelPath('$id-$k'), ArtImg.scenePath(id)],
      };
      // the longest tasks first
      int longest(String id) {
        final l = LessonBuilder.build(app, lessonChapter(app, id)!, book: book, revisit: true);
        return l == null ? 0 : [0, for (final d in l.role.where((d) => d.learner).take(roleMost)) d.tr.length].reduce((a, b) => a > b ? a : b);
      }

      final by = {for (final id in all) id: longest(id)};
      final ids = _all ? all : {..._qa, ...(all.toList()..sort((a, b) => by[b]!.compareTo(by[a]!))).take(4)}.toList();

      await open(t, _size, _fs, () => app.go('home'));
      final bad = <String>[];
      var pages = 0;
      for (final id in ids) {
        app.go('home');
        await _st(t, 3);
        final day = app.lm.today();
        app.note['sl'] = {id: (LessonMark(st: LessonMarks.steps, d: day - 3, rv: day, q: 90)..s6 = 63).toJson()};
        await t.runAsync(() => loadLesson(app, id, revisit: true));
        LessonNav.open(app, id, revisit: true);
        await _st(t, 6);
        app.toastV.value = null;
        final go = find.text(app.mapc.rvGo);
        await t.ensureVisible(go.last);
        await _st(t, 2);
        await t.tap(go.last);
        await _st(t, 5);
        final l = LessonBuilder.build(app, lessonChapter(app, id)!, book: LessonBook.cur, revisit: true)!;
        for (final (k, turn) in l.role.where((d) => d.learner).take(roleMost).indexed) {
          final at = '$lang $id ${k + 1}';
          pages++;
          final box = find.byType(AnswerBox);
          if (box.evaluate().isEmpty) {
            final n = find.byType(LChoice).evaluate().length;
            for (var c = n - 1; c >= 0; c--) {
              final e = await _reach(t, find.byType(LChoice).at(c), _size.height);
              if (e.isNotEmpty) bad.add('$at choice ${c + 1}: $e');
            }
            t.widget<LChoice>(find.byType(LChoice).first).onTap();
            await _st(t, 3);
          }
          final f = find.descendant(of: box, matching: find.byType(EditableText));
          final field = await _reach(t, f, _size.height);
          if (field.isNotEmpty) bad.add('$at field: $field');
          final check = await _reach(t, find.descendant(of: box, matching: find.text(app.t.lsCheck)), _size.height, taps: false); // (it takes no tap while nothing is typed)
          if (check.isNotEmpty) bad.add('$at check: $check');

          // the keyboard, step by step: it stays, and the field stands over it
          await t.showKeyboard(f);
          for (var z = 1; z <= 4; z++) {
            t.view.viewInsets = FakeViewPadding(bottom: _kb * z / 4 * 2);
            await t.pump(const Duration(milliseconds: 40));
          }
          await _st(t, 3);
          final r = f.evaluate().isEmpty ? Rect.zero : t.getRect(f);
          if (!t.testTextInput.isVisible || r.top < 60 || r.bottom > _size.height - _kb) bad.add('$at keyboard: ${t.testTextInput.isVisible} $r');
          if (!_all && k == 0) await expectLater(find.byType(MaterialApp).first, matchesGoldenFile('goldens/role-$lang-$id-${k + 1}-kb.png'));
          t.testTextInput.enterText(turn.zh);
          await t.pump();
          t.view.viewInsets = FakeViewPadding.zero;
          FocusManager.instance.primaryFocus?.unfocus();
          await _st(t, 3);
          if (!_all && k == 0) await expectLater(find.byType(MaterialApp).first, matchesGoldenFile('goldens/role-$lang-$id-${k + 1}.png'));

          // sent with the button itself, as a learner does
          final b = find.descendant(of: box, matching: find.text(app.t.lsCheck));
          final again = await _reach(t, b, _size.height);
          if (again.isEmpty) await t.tap(b.first);
          await _st(t, 5);
          if (box.evaluate().isNotEmpty) {
            bad.add('$at not sent');
            break;
          }
          final next = find.text(app.t.lsNext);
          final e = await _reach(t, next, _size.height);
          if (e.isNotEmpty) bad.add('$at next: $e');
          await t.tap(next.last, warnIfMissed: false);
          await _st(t, 5);
        }
        final x = t.takeException();
        if (x != null) bad.add('$lang $id: ${'$x'.split('\n').first}');
      }
      debugPrint('$lang: ${ids.length} chapters, $pages pages');
      expect(bad, isEmpty, reason: bad.join('\n'));
      await close(t);
    }, timeout: const Timeout(Duration(minutes: 20)));
  }
}
