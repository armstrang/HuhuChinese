// Landscape tab bar clearance & accessibility check across the 6 scrollable tab screens:
// Tests (exam), HSKK, Statistics (stats), Laoshi, Soul Sea (soul), and Word List (list).
// Verifies zero overlap with the floating TabBar2, zero layout overflow, and readable a11y
// at both 1.0x and 1.6x text scale on a 780x360 landscape phone.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/ui/glass.dart';
import 'package:xueci/ui/shell.dart';

import 'screens_test.dart' show bootApp, loadFonts, sample;

const _landscape = Size(780, 360);
const _screens = <String>['exam', 'hskk', 'stats', 'laoshi', 'soul', 'list'];

Future<void> _dumpShot(WidgetTester t, String name) async {
  final dir = Platform.environment['LANDSCAPE_SHOTS'];
  if (dir == null || dir.isEmpty) return;
  final b = t.renderObject<RenderRepaintBoundary>(find.byType(RepaintBoundary).first);
  final img = await t.runAsync(() => b.toImage(pixelRatio: 1.5));
  final bytes = await t.runAsync(() => img!.toByteData(format: ui.ImageByteFormat.png));
  img?.dispose();
  if (bytes == null) return;
  Directory(dir).createSync(recursive: true);
  File('$dir/$name.png').writeAsBytesSync(bytes.buffer.asUint8List());
}

void main() {
  setUpAll(() async {
    noBlur = true;
    await loadFonts();
  });

  for (final s in _screens) {
    testWidgets('landscape 1.0x: $s stays clear of TabBar2 with no overflow', (t) async {
      await t.runAsync(() async {
        await bootApp({...sample(), 'hsk16_theme': '"light"', 'xc_onb': '1'}, lang: 'id');
        if (s == 'hskk') await app.loadSpk();
      });
      t.view.physicalSize = _landscape * 2.0;
      t.view.devicePixelRatio = 2.0;
      t.platformDispatcher.textScaleFactorTestValue = 1.0;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);

      app.go(s);
      await t.pumpWidget(const RepaintBoundary(child: XueCiApp()));
      await t.pump(const Duration(milliseconds: 900));
      await _dumpShot(t, '$s-1x');

      expect(t.takeException(), isNull, reason: '$s landscape 1.0x must not overflow');
      final barFinder = find.byType(TabBar2);
      expect(barFinder, findsOneWidget);
      final barRect = t.getRect(barFinder);
      expect(barRect.height, greaterThanOrEqualTo(48), reason: 'TabBar2 touch height >= 48 dp');

      // ScreenStage's clipped viewport must end at or above TabBar2's top edge in landscape
      final stageFinder = find.byKey(const ValueKey('stage_viewport'));
      expect(stageFinder, findsOneWidget);
      final stageRect = t.getRect(stageFinder);
      expect(
        stageRect.bottom,
        lessThanOrEqualTo(barRect.top + 1.0),
        reason: '$s viewport bottom (${stageRect.bottom}) must stay above TabBar2 top (${barRect.top})',
      );

      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 8));
    });

    testWidgets('landscape 1.6x: $s stays clear of TabBar2 with no overflow', (t) async {
      await t.runAsync(() async {
        await bootApp({...sample(), 'hsk16_theme': '"dark"', 'xc_onb': '1'}, lang: 'id');
        if (s == 'hskk') await app.loadSpk();
      });
      t.view.physicalSize = _landscape * 2.0;
      t.view.devicePixelRatio = 2.0;
      t.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);

      app.go(s);
      await t.pumpWidget(const RepaintBoundary(child: XueCiApp()));
      await t.pump(const Duration(milliseconds: 900));
      await _dumpShot(t, '$s-16x');

      expect(t.takeException(), isNull, reason: '$s landscape 1.6x must not overflow');
      final barRect = t.getRect(find.byType(TabBar2));
      final stageRect = t.getRect(find.byKey(const ValueKey('stage_viewport')));
      expect(stageRect.bottom, lessThanOrEqualTo(barRect.top + 1.0));

      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 8));
    });
  }
}
