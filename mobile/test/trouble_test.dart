// What a learner sees when something breaks (audit 27 Dec 2026): words and a way back, never an empty box.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/ui/shell.dart';
import 'package:xueci/ui/trouble.dart';

import 'screens_test.dart' show bootApp, loadFonts, sample;

void main() {
  setUpAll(loadFonts);

  for (final (w, h, scale) in [(360.0, 640.0, 1.0), (412.0, 892.0, 1.6), (892.0, 412.0, 1.6)]) {
    testWidgets('the start page of a failed start tries again: ${w.toInt()}×${h.toInt()} at $scale', (t) async {
      t.view.physicalSize = Size(w, h) * 2;
      t.view.devicePixelRatio = 2;
      t.platformDispatcher.textScaleFactorTestValue = scale;
      t.platformDispatcher.localesTestValue = const [Locale('id')];
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearAllTestValues);
      var n = 0;
      final gate = Completer<void>();
      await t.pumpWidget(
        BootFail(
          retry: () {
            n++;
            return gate.future;
          },
        ),
      );
      expect(find.text('Huhu Chinese gagal dibuka'), findsOneWidget);
      await expectLater(find.byType(BootFail), matchesGoldenFile('goldens/tr-boot-${w.toInt()}.png'), skip: !autoUpdateGoldenFiles);
      await t.ensureVisible(find.text('Coba lagi'));
      await t.pump();
      await t.tap(find.text('Coba lagi'));
      await t.pump();
      expect(find.text('Membuka…'), findsOneWidget);
      await t.tap(find.text('Membuka…')); // (busy: once is enough)
      expect(n, 1);
      gate.complete();
      await t.pump();
      await t.pump();
      expect(find.text('Coba lagi'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('a broken page says so and leads home; small rooms and lists do not break it', (t) async {
    await t.runAsync(() => bootApp({...sample(), 'xc_onb': '1'}, lang: 'id'));
    t.view.physicalSize = const Size(412, 892) * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(const XueCiApp());
    await t.pump(const Duration(seconds: 2));
    app.go('settings');
    await t.pump(const Duration(seconds: 2));
    unawaited(
      navKey.currentState!.push(
        PageRouteBuilder<void>(
          pageBuilder: (_, _, _) => ListView(
            children: const [
              SizedBox(height: 40, child: TroubleBox()),
              IntrinsicHeight(child: Row(children: [Expanded(child: TroubleBox())])),
              TroubleBox(),
            ],
          ),
        ),
      ),
    );
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(t.takeException(), isNull);
    expect(find.text('Bagian ini gagal dibuka'), findsNWidgets(3));
    await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/tr-box.png'), skip: !autoUpdateGoldenFiles);
    await t.tap(find.text('Ke beranda').last);
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(app.screen, 'home');
    expect(find.byType(TroubleBox), findsNothing);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 100));
  });
}
