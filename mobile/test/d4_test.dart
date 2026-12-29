// D4 (designer, round two, 29 Dec 2026): the word whose pinyin is typed stays in sight over the open keyboard, in the
// placement test and in the breakthrough.
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/ui/shell.dart';
import 'package:xueci/ui/tests.dart' show btJump, ptJump;
import 'package:xueci/ui/widgets.dart' show Hz;
import 'screens_test.dart' show bootApp, loadFonts, sample;

const dpr = 2.0;
Future<void> steps(WidgetTester t, int n) async {
  for (var i = 0; i < n; i++) {
    await t.pump(const Duration(milliseconds: 50));
  }
}

/// how much of the word is in sight, 0..1: its box cut by the page's own scrolling window, over the keyboard
var what = '';
double seen(WidgetTester t, Size size, double kb) {
  final card = find.byWidgetPredicate((w) => '${w.runtimeType}' == '_QCard').last;
  // the placement test shows the word; the breakthrough its meaning, the largest line of the question
  final hz = find.descendant(of: card, matching: find.byType(Hz));
  final texts = find.descendant(of: card, matching: find.byType(Text)).evaluate().where((e) => (e.widget as Text).style?.fontSize != null).toList()
    ..sort((a, b) => (b.widget as Text).style!.fontSize!.compareTo((a.widget as Text).style!.fontSize!));
  final word = hz.evaluate().isNotEmpty ? hz : find.byWidget(texts.first.widget);
  what = hz.evaluate().isNotEmpty ? 'word' : '"${(texts.first.widget as Text).data}"';
  expect(word, findsWidgets, reason: 'the word');
  var box = Rect.fromLTRB(0, 0, size.width, size.height - kb);
  t.element(word.first).visitAncestorElements((e) {
    if (e.widget is Viewport || e.widget is SingleChildScrollView || e.widget is ClipRect) {
      final r = e.renderObject! as RenderBox;
      box = box.intersect(r.localToGlobal(Offset.zero) & r.size);
    }
    return true;
  });
  final w = t.getRect(word.first), i = w.intersect(box);
  return i.height <= 0 || i.width <= 0 ? 0 : i.height / w.height;
}

void main() {
  setUpAll(loadFonts);
  final out = <String>[];
  for (final (name, size, kb, fs) in const [
    ('low', Size(780, 360), 200.0, 1.0),
    ('low160', Size(780, 360), 200.0, 1.6),
    ('360x640', Size(360, 640), 300.0, 1.0),
    ('360x640-160', Size(360, 640), 300.0, 1.6),
    ('360x680', Size(360, 680), 300.0, 1.0),
    ('low892', Size(892, 412), 200.0, 1.0),
    ('412x892', Size(412, 892), 320.0, 1.0),
  ]) {
    for (final q in const ['p', 'pm', 'bt']) {
      testWidgets('$q $name', (t) async {
        await t.runAsync(() => bootApp(q == 'bt' ? {...sample(strong: true), 'hsk16_theme': '"light"', 'xc_onb': '1'} : {'hsk16_theme': '"light"', 'xc_onb': '1'}, lang: 'id'));
        app.ttsTest = true;
        Native.I.ttsTest = 'ready';
        addTearDown(() { app.ttsTest = false; Native.I.ttsTest = 'missing'; t.view.reset(); t.platformDispatcher.clearTextScaleFactorTestValue(); });
        // (the breakthrough is opened on a tall phone, then the phone gets its size)
        t.view.physicalSize = (q == 'bt' ? const Size(412, 1400) : size) * dpr;
        t.view.devicePixelRatio = dpr;
        t.view.padding = const FakeViewPadding(top: 24 * dpr);
        t.platformDispatcher.textScaleFactorTestValue = fs;
        app.go(q == 'bt' ? 'bt' : 'placement');
        if (q != 'bt') ptJump((it) => it.q == q, right: (it) => it.l! <= 4);
        await t.pumpWidget(const XueCiApp());
        await steps(t, 14);
        if (q == 'bt') {
          await t.tap(find.text(app.t.btBegin).last);
          await steps(t, 14);
          t.view.physicalSize = size * dpr;
          btJump('yi');
          await steps(t, 14);
        }
        final open = t.testTextInput.isVisible;
        for (final k in [.2, .5, .8, 1.0]) {
          t.view.viewInsets = FakeViewPadding(bottom: kb * k * dpr);
          await t.pump(const Duration(milliseconds: 16));
        }
        await steps(t, 14);
        final s = seen(t, size, kb);
        out.add('$q $name: keyboard opens by itself $open, ${(s * 100).round()} % of $what in sight');
        await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/d4-$q-$name.png'));
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 40));
        if (!Platform.environment.containsKey('SHOW')) expect(s, greaterThan(.99), reason: out.last);
      });
    }
  }
  tearDownAll(() => stdout.writeln(out.join('\n')));
}
