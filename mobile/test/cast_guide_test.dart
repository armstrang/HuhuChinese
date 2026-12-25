// Verifies the `?` recurring-character guide button on the Syllabus Map and its bottom sheet
// across 4 languages, small 360×640 1.6× text scale, light/dark themes, and 48 dp touch targets.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/ui/cast_sheet.dart';
import 'package:xueci/ui/qi.dart';
import 'package:xueci/ui/shell.dart';

import 'screens_test.dart' show bootApp, loadFonts, sample;

void main() {
  setUpAll(() async {
    qiOn = false;
    await loadFonts();
  });

  Future<void> settle(WidgetTester t) async {
    await t.pump();
    await t.pump(const Duration(milliseconds: 450));
    await t.pump(const Duration(milliseconds: 250));
  }

  testWidgets('Syllabus Map shows 48dp ? cast button and opens clean 8-character sheet', (t) async {
    await t.runAsync(() => bootApp({...sample(), 'hsk16_theme': '"light"', 'xc_onb': '1'}, lang: 'id'));
    t.view.physicalSize = const Size(412, 892) * 2.0;
    t.view.devicePixelRatio = 2.0;
    addTearDown(t.view.reset);

    app.go('syllabus');
    await t.pumpWidget(const XueCiApp());
    await settle(t);

    final btn = find.byKey(const ValueKey('syllabus_cast_help_btn'));
    expect(btn, findsOneWidget);
    final sz = t.getSize(btn);
    expect(sz.width, greaterThanOrEqualTo(48));
    expect(sz.height, greaterThanOrEqualTo(48));

    await t.tap(btn);
    await settle(t);

    expect(find.text(app.t.castGuideT), findsOneWidget);
    expect(find.text(app.t.castGuideSub), findsOneWidget);
    for (final hz in ['你', '虎虎', '王丹', '刘晓露', '苏海蜜', '艾娜', '郑西莫', '室友']) {
      expect(find.textContaining(hz), findsWidgets, reason: 'cast member $hz visible');
    }
    expect(find.text(app.t.castGuideFoot), findsOneWidget);
    expect(find.text(app.t.meHelpGo), findsOneWidget);
    expect(t.takeException(), isNull);

    // Tapping "Atur tokohmu" on 你 opens the profile sheet cleanly
    await t.tap(find.text(app.t.meHelpGo));
    await settle(t);
    expect(find.text(app.t.meTitle), findsOneWidget);
    expect(t.takeException(), isNull);
    await t.pump(const Duration(seconds: 8));
  });

  testWidgets('Cast guide button hidden in BCT mode, visible on HSK Stage 0, zero overflow at 360x680 1.6x in 4 langs', (t) async {
    await t.runAsync(() => bootApp({'hsk16_theme': '"dark"', 'xc_onb': '1'}, lang: 'id'));
    t.view.physicalSize = const Size(360, 680);
    t.view.devicePixelRatio = 1.0;
    addTearDown(t.view.reset);

    app.go('syllabus');
    await t.pumpWidget(MediaQuery(
      data: const MediaQueryData(size: Size(360, 680), textScaler: TextScaler.linear(1.6)),
      child: const XueCiApp(),
    ));
    await settle(t);

    // Visible on Stage 0 (fresh user)
    expect(find.byType(CastGuideBtn), findsOneWidget);

    for (final lang in ['id', 'en', 'th', 'vi']) {
      await t.runAsync(() => app.setLang(lang));
      await settle(t);
      final pre = t.takeException();
      expect(pre, isNull, reason: 'pre-tap overflow in $lang: $pre');

      await t.tap(find.byKey(const ValueKey('syllabus_cast_help_btn')));
      await settle(t);
      expect(find.text(app.t.castGuideT), findsOneWidget, reason: 'lang $lang title');
      expect(find.textContaining('郑西莫'), findsWidgets, reason: 'lang $lang cast');
      final post = t.takeException();
      expect(post, isNull, reason: 'no overflow in $lang at 1.6x: $post');

      // Close sheet before switching language
      await t.binding.handlePopRoute();
      await settle(t);
    }

    // Hidden in BCT mode
    app.setStudy('bct');
    await settle(t);
    expect(find.byType(CastGuideBtn), findsNothing);
    expect(t.takeException(), isNull);
    await t.pump(const Duration(seconds: 8));
  });
}
