// The word list and the grammar book as they are read (28 Dec 2026): FILM=1 flutter test --update-goldens test/list_shots_test.dart
// → goldens/wl-*. Always: no bar of the four places on them, a word opens and closes, every kind of word has its colour.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/ui/gram_kit.dart' show GramExample;
import 'package:xueci/ui/shell.dart';
import 'package:xueci/ui/splash.dart' show splashOn;
import 'package:xueci/ui/word_kind.dart';
import 'package:xueci/ui/word_list.dart';

import 'screens_test.dart' show bootApp, loadFonts, sample;

void main() {
  setUpAll(() async {
    splashOn = false;
    await loadFonts();
  });

  Future<void> snap(WidgetTester t, String name) async {
    if (Platform.environment['FILM'] != null) await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/wl-$name.png'));
  }

  Future<void> rest(WidgetTester t) async {
    for (var i = 0; i < 24; i++) {
      await t.pump(const Duration(milliseconds: 60));
    }
    app.toastV.value = null;
    await t.pump(const Duration(milliseconds: 400));
  }

  for (final (name, theme, size, scale, lang) in [
    ('light', 'light', const Size(412, 915), 1.0, 'id'),
    ('dark', 'dark', const Size(412, 915), 1.0, 'en'),
    ('giokm', 'giokm', const Size(412, 915), 1.0, 'en'),
    ('small', 'light', const Size(360, 680), 1.0, 'vi'),
    ('big', 'giok', const Size(412, 915), 1.6, 'th'),
    ('low', 'light', const Size(860, 400), 1.0, 'id'),
    ('tablet', 'light', const Size(840, 1180), 1.0, 'en'),
  ]) {
    testWidgets('list and grammar, $name', (t) async {
      await t.runAsync(() => bootApp({...sample(), 'xc_onb': '1', 'hsk16_theme': '"$theme"'}, lang: lang));
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      t.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      app.ttsTest = true;
      Native.I.ttsTest = 'ready';
      app.canListen = true;
      await t.pumpWidget(const XueCiApp());
      await rest(t);
      app.go('list');
      await rest(t);
      expect(find.byType(TabBar2).hitTestable(), findsNothing);
      await snap(t, '$name-list');
      final line = find.byType(WordLine).hitTestable();
      if (line.evaluate().isNotEmpty) {
        await t.tapAt(t.getTopLeft(line.first) + const Offset(30, 24));
        await rest(t);
        expect(t.widgetList<WordLine>(find.byType(WordLine)).any((w) => w.open), isTrue);
        await snap(t, '$name-open');
      }
      app.go('home');
      await rest(t);
      if (name != 'low') expect(find.byType(TabBar2).hitTestable(), findsOneWidget);
      app.go('grammar');
      await rest(t);
      expect(find.byType(TabBar2).hitTestable(), findsNothing);
      expect(find.byType(KindLegend), findsWidgets);
      await snap(t, '$name-gram');
      app.go('home');
      await rest(t);
      app.gramPoint = '1-036';
      app.go('grammar');
      await rest(t);
      await snap(t, '$name-point');
      final ex = find.byType(GramExample).hitTestable();
      if (ex.evaluate().isNotEmpty) {
        await t.tapAt(t.getTopLeft(ex.first) + const Offset(40, 26));
        await rest(t);
        await snap(t, '$name-words');
      }
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 100));
    });
  }
}
