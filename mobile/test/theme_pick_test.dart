// 27 Dec 2026: a colour and "dark" tapped quickly one after the other, both kept (the theme changes only once the sun is down)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/ui/settings.dart' show ThemeSwatches;
import 'package:xueci/ui/shell.dart' show XueCiApp;

import 'screens_test.dart' show bootApp, sample;

void main() {
  testWidgets('two picks while the sun sets: both count', (t) async {
    await t.runAsync(() => bootApp({...sample(), 'xc_onb': '1', 'hsk16_theme': '"light"'}));
    await t.pumpWidget(const XueCiApp());
    await t.pump(const Duration(seconds: 1));
    final c = t.element(find.byType(Scaffold).first);
    expect(themeJade(app.theme), isFalse);
    ThemeSwatches.pick(c, themeOf(jade: true, time: themeTime(ThemeSwatches.chosen), black: themeBlack(ThemeSwatches.chosen)));
    await t.pump(const Duration(milliseconds: 60));
    expect(themeJade(app.theme), isFalse, reason: 'the sun is still setting');
    ThemeSwatches.pick(c, themeOf(jade: themeJade(ThemeSwatches.chosen), time: 'dark', black: false));
    for (var k = 0; k < 80; k++) {
      await t.pump(const Duration(milliseconds: 50));
    }
    expect((themeJade(app.theme), themeTime(app.theme)), (true, 'dark'));
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 30));
  });
}
