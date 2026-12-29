// D5 (designer, round two, 29 Dec 2026): on the revisit's role page the keyboard stays open when it comes up, and the
// line can be typed and checked. (The page was laid out by another widget once the keyboard took its room, so the field was built again and
// lost the keyboard.)
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/lesson.dart';
import 'package:xueci/app/me.dart' show Me;
import 'package:xueci/ui/lesson/answers.dart';
import 'package:xueci/ui/lesson/role_step.dart';
import 'package:xueci/ui/shell.dart';
import 'lesson_shots_test.dart' show openLesson;
import 'screens_test.dart' show loadFonts, sample;

const dpr = 2.0;
Future<void> steps(WidgetTester t, int n) async {
  for (var i = 0; i < n; i++) {
    await t.pump(const Duration(milliseconds: 50));
  }
}

Future<bool> tapText(WidgetTester t, String s) async {
  app.toastV.value = null;
  await t.pump();
  final f = find.text(s);
  if (f.evaluate().isEmpty) return false;
  await t.ensureVisible(f.last);
  await steps(t, 4);
  await t.tap(f.last, warnIfMissed: false);
  await steps(t, 26);
  return true;
}

void main() {
  setUpAll(loadFonts);
  final out = <String>[];
  for (final (name, size, kb) in const [
    ('360x640', Size(360, 640), 300.0),
    ('393x851', Size(393, 851), 310.0),
    ('412x892', Size(412, 892), 336.0),
    ('low', Size(780, 360), 200.0),
  ]) {
    for (final id in const ['h1-05', 'h2-05', 'h3-05', 'h4-05', 'h5-05', 'h6-05']) {
      testWidgets('$id $name', (t) async {
        final show = Platform.environment.containsKey('SHOW');
        await openLesson(t, id, 0, {...sample(), 'hsk16_theme': '"light"', 'xc_onb': '1'}, revisit: true);
        LessonBook.cur = LessonBook(LessonBook.parseBlocks(Me.filler(app).fillTree(json.decode(File('assets/data/lesson.json').readAsStringSync()))), const {});
        app.note['sl'] = {id: LessonMark(d: app.lm.today() - 4, st: LessonMarks.steps, rv: app.lm.today(), q: 90).toJson()};
        t.view.physicalSize = size * dpr;
        t.view.devicePixelRatio = dpr;
        // the status and gesture bars of a real phone
        t.view.padding = t.view.viewPadding = const FakeViewPadding(top: 28 * dpr, bottom: 20 * dpr);
        addTearDown(t.view.reset);
        app.go('lesson');
        await t.pumpWidget(const XueCiApp());
        await t.runAsync(() => Future.delayed(const Duration(milliseconds: 300)));
        await steps(t, 20);
        if (find.byType(RoleStep).evaluate().isEmpty) {
          var go = '';
          try {
            go = '${(app as dynamic).mapc.rvGo}';
          } catch (_) {} // 2.0.9 opens on the scene, with nothing to press but its own button
          if (go.isEmpty || !await tapText(t, go)) {
            if (!await tapText(t, app.t.lsSkipNow)) await tapText(t, app.t.lsNext);
          }
        }
        expect(find.byType(RoleStep), findsOneWidget);
        if (find.byType(AnswerBox).evaluate().isEmpty) {
          final c = t.widgetList(find.byWidgetPredicate((w) => '${w.runtimeType}' == 'LChoice')).first as dynamic;
          await tapText(t, '${c.tr}');
        }
        final field = find.descendant(of: find.byType(AnswerBox), matching: find.byType(TextField));
        await t.ensureVisible(field);
        await steps(t, 4);
        await t.tap(field);
        await t.pump();
        expect(t.testTextInput.isVisible, isTrue, reason: 'a tap opens the keyboard');
        var closed = false;
        for (final k in [.2, .5, .8, 1.0]) {
          t.view.viewInsets = FakeViewPadding(bottom: kb * k * dpr);
          await t.pump(const Duration(milliseconds: 16));
          await t.pump(const Duration(milliseconds: 16));
          closed = closed || !t.testTextInput.isVisible;
        }
        await steps(t, 8);
        closed = closed || !t.testTextInput.isVisible;
        final r = closed ? Rect.zero : t.getRect(field);
        out.add('$id $name: keyboard ${closed ? 'CLOSED by itself' : 'stays, field at ${r.top.round()}–${r.bottom.round()} of ${(size.height - kb).round()}'}');
        if (!show) {
          expect(closed, isFalse, reason: out.last);
          expect(r.bottom, lessThanOrEqualTo(size.height - kb));
          t.testTextInput.enterText('不知道');
          await steps(t, 6);
          expect(t.widget<TextField>(field).controller!.text, '不知道');
        }
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 8));
      });
    }
  }
  tearDownAll(() => stdout.writeln(out.join('\n')));
}
