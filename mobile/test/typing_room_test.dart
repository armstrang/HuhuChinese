// D4 (29 Dec 2026): the keyboard opens by itself when a test asks for a word's pinyin, and the time runs. The word (or its
// meaning) must stand whole over it, with the field, without scrolling: on a small phone upright and lying down, at the
// usual and the largest text. Placement test (pinyin; pinyin then meaning), breakthrough, quiz.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/ui/keyboard.dart';
import 'package:xueci/ui/shell.dart';
import 'package:xueci/ui/splash.dart';
import 'package:xueci/ui/tests.dart' show btJump, ptJump;
import 'package:xueci/ui/widgets.dart' show Hz;

import 'screens_test.dart' show bootApp, loadFonts, sample;

Future<void> _st(WidgetTester t, [int n = 6]) async {
  for (var i = 0; i < n; i++) {
    await t.pump(const Duration(milliseconds: 200));
  }
}

void main() {
  setUpAll(() async {
    splashOn = false;
    await loadFonts();
  });

  // (the bar at the top of the phone, the keyboard: a tall one for each way of holding it)
  for (final (n, size, top, kb) in [('up', const Size(360, 640), 24.0, 290.0), ('lying', const Size(800, 360), 24.0, 200.0)]) {
    for (final fs in [1.0, 1.6]) {
      for (final kind in ['p', 'pm', 'bt', 'quiz']) {
        for (final lang in ['id', 'th']) {
          testWidgets('$kind $n text $fs $lang: what is asked and the field stand over the keyboard', (t) async {
            final test = kind == 'p' || kind == 'pm';
            await t.runAsync(() => bootApp({if (!test) ...sample(strong: kind == 'bt'), 'xc_onb': '1', 'hsk16_theme': '"light"'}, lang: lang));
            app.ttsTest = true;
            app.note['back'] = app.lm.today(); // no "welcome back" over it
            Native.I.ttsTest = 'ready';
            addTearDown(() {
              t.view.reset();
              t.platformDispatcher.clearAllTestValues();
            });
            t.view.devicePixelRatio = 2;
            t.view.physicalSize = size * 2;
            t.view.padding = FakeViewPadding(top: top * 2);
            t.platformDispatcher.textScaleFactorTestValue = fs;
            await t.pumpWidget(const XueCiApp());
            await _st(t);
            switch (kind) {
              case 'bt':
                app.go('bt');
                await _st(t);
                await t.tap(find.text(app.t.btBegin).last, warnIfMissed: false);
                await _st(t);
                btJump('yi');
              case 'quiz':
                app.qType = 'p';
                app.go('quiz');
              default:
                app.go('placement');
                ptJump((it) => it.q == kind, right: (it) => it.l! <= 4);
            }
            await _st(t);
            final f = find.byType(EditableText);
            expect(f, findsOneWidget);
            // it opens by itself
            expect(t.testTextInput.isVisible, isTrue);
            t.view.viewInsets = FakeViewPadding(bottom: kb * 2);
            await _st(t);
            expect(t.testTextInput.isVisible, isTrue, reason: 'the keyboard stays');

            final end = size.height - kb;
            bool inside(Rect r) => r.top >= top && r.bottom <= end + .5 && r.left >= 0 && r.right <= size.width;
            final box = t.getRect(f);
            expect(inside(box), isTrue, reason: 'field $box, room $top–$end');
            final word = test ? find.byType(Hz) : find.descendant(of: find.descendant(of: find.byType(TypeTight), matching: find.byType(FittedBox)), matching: find.byType(Text));
            expect(word, findsWidgets);
            final w = t.getRect(word.first);
            expect(inside(w), isTrue, reason: 'word $w, room $top–$end');
            expect(w.height, greaterThan(16));
            // nothing had to scroll, and nothing of the page's head lies on it
            for (final s in t.stateList<ScrollableState>(find.ancestor(of: word.first, matching: find.byType(Scrollable)))) {
              expect(s.position.pixels, 0);
            }
            expect(word.first.hitTestable(), findsWidgets);
            expect(t.takeException(), isNull);
            await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/type-$kind-$n-${fs == 1 ? 'usual' : 'big'}-$lang.png'));

            // what was typed is still there when the keyboard closes
            await t.enterText(f, 'xue2');
            t.view.viewInsets = FakeViewPadding.zero;
            await _st(t);
            expect(find.text('xue2'), findsOneWidget);
            await t.pumpWidget(const SizedBox());
            await t.pump(const Duration(seconds: 40));
          });
        }
      }
    }
  }
}
