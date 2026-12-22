// Less at once (Josh, 22 Dec 2026): Home's wide Chapter Map button, the Soul Sea's skill bars that fill, the collection
// with its groups in sheets, the chapter page with one bar and a practice row per tab.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/syllabus_i18n.dart';
import 'package:xueci/ui/kit.dart' show FillBar;
import 'package:xueci/ui/rewards.dart' show UnitSeal;
import 'package:xueci/ui/shell.dart';
import 'package:xueci/ui/syllabus_screen.dart' show SkillBars;

import 'screens_test.dart' show bootApp, loadFonts, sample;

Future<void> _open(WidgetTester t, String screen, {String lang = 'id', Size size = const Size(412, 892), double text = 1}) async {
  await t.runAsync(() => bootApp({...sample(), 'xc_onb': '1'}, lang: lang));
  t.view.physicalSize = size * 2;
  t.view.devicePixelRatio = 2;
  t.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearAllTestValues);
  app.go(screen);
  await t.pumpWidget(const XueCiApp());
  for (var k = 0; k < 8; k++) {
    await t.pump(const Duration(milliseconds: 250));
  }
}

/// the app's own timers (toast, idle clocks) end with it
Future<void> _close(WidgetTester t) async {
  await t.pump(const Duration(seconds: 6));
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 100));
}

void main() {
  setUpAll(loadFonts);

  for (final lang in const ['id', 'en', 'th', 'vi']) {
    for (final text in const [1.0, 1.6]) {
      testWidgets('Home 360 wide, $lang, text $text: the Chapter Map button is as wide as the card and on one line', (t) async {
        await _open(t, 'home', lang: lang, size: const Size(360, 740), text: text);
        final name = find.text(SyllabusCopy(lang).mapBtn);
        expect(name, findsOneWidget);
        final btn = find.bySemanticsLabel(RegExp('^${RegExp.escape(SyllabusCopy(lang).titleHsk)} · '));
        expect(btn, findsOneWidget);
        expect(t.getSize(btn).width, greaterThan(320));
        expect(t.getSize(btn).height, inInclusiveRange(52, 76));
        expect(find.text('2′'), findsNothing);
        await t.tap(name);
        await t.pump(const Duration(milliseconds: 600));
        expect(app.screen, 'syllabus');
        await _close(t);
      });
    }
  }

  testWidgets('the five skill bars are as long as their numbers', (t) async {
    await _open(t, 'soul', size: const Size(412, 1800));
    final bars = find.descendant(of: find.byType(SkillBars), matching: find.byType(FillBar));
    expect(bars, findsNWidgets(5));
    var filled = 0;
    for (var i = 0; i < 5; i++) {
      final v = t.widget<FillBar>(bars.at(i)).value;
      final fill = find.descendant(of: bars.at(i), matching: find.byType(DecoratedBox)).last;
      expect(t.getSize(fill).height, 7);
      expect(t.getSize(fill).width, closeTo(t.getSize(bars.at(i)).width * v, 1));
      if (v > 0) filled++;
    }
    expect(filled, greaterThan(2));
    await _close(t);
  });

  testWidgets('Koleksi: groups open as sheets, the unit seals are not on the page', (t) async {
    await _open(t, 'koleksi', size: const Size(412, 1400));
    expect(find.text(app.t.rwNear), findsOneWidget);
    expect(find.byType(UnitSeal), findsNothing);
    await t.tap(find.text(app.t.rwSeals));
    for (var k = 0; k < 6; k++) {
      await t.pump(const Duration(milliseconds: 200));
    }
    expect(find.byType(UnitSeal), findsWidgets);
    await _close(t);
  });
}
