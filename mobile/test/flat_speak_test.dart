// The pages to speak on (27 Dec 2026): what is asked and said stands on the sky as bubbles, the microphone on the ground
// at the bottom of the window. Shots: test/goldens/sp-*
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/ui/calm_kit.dart' show SpeakGround;
import 'package:xueci/ui/daily_talk.dart' show dailyStart;
import 'package:xueci/ui/shell.dart';
import 'package:xueci/ui/sky.dart' show sky;
import 'package:xueci/ui/talk.dart' show talkListen;
import 'package:xueci/ui/word_ui.dart' show openSpeakPhrase;

import 'dna_test.dart' show close, looks, open, steps;
import 'peta_bab_test.dart' show boot;
import 'screens_test.dart' show loadFonts;

Future<void> snap(WidgetTester t, String n) async {
  await t.runAsync(() => Future.delayed(const Duration(milliseconds: 80)));
  await steps(t, 10);
  app.toastV.value = null;
  await steps(t, 8);
  expect(t.takeException(), isNull);
  await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/sp-$n.png'));
}

/// the ground reaches the window's edges and the hills rest on it
void onGround(WidgetTester t, Size size) {
  final r = t.getRect(find.byType(SpeakGround).last);
  expect(r.right, size.width);
  expect(r.bottom, closeTo(size.height, .5));
  if (size.height < 500) return;
  expect(r.left, 0);
  expect(sky.open.value, closeTo(r.height, .5));
}

void main() {
  setUpAll(loadFonts);

  for (final (name, ui, size, scale) in [...looks, ('side', '"light"', const Size(892, 412), 1.0), ('tablet', '"sore"', const Size(840, 1180), 1.0)]) {
    final lang = switch (name) { 'small' => 'vi', 'dark' => 'th', 'tablet' => 'en', _ => 'id' };

    testWidgets('daily talk $name', (t) async {
      await boot(t, ui: ui, lang: lang);
      await t.runAsync(() => app.ensureDailyTalk());
      dailyStart = 'h1-01';
      await open(t, size, scale, () => app.go('dailytalk'));
      onGround(t, size);
      await snap(t, 'daily-$name');
      app.go('home');
      await steps(t, 14);
      expect(sky.open.value, 0);
      await close(t);
    });

    for (final (k, lv) in [('q', 1), ('p', 1), ('g', 2), ('t', 2)]) {
      testWidgets('HSKK $k $name', (t) async {
        await boot(t, ui: ui, lang: lang);
        await t.runAsync(() => app.loadSpk());
        await open(t, size, scale, () => app.startHk(lv, k: k));
        await t.runAsync(() => Future.delayed(const Duration(milliseconds: 150)));
        await steps(t, 16);
        onGround(t, size);
        await snap(t, 'hk-$k-$name');
        await close(t);
      });
    }

    testWidgets('a client on the phone $name', (t) async {
      await boot(t, ui: ui, lang: lang);
      app.study = 'bct';
      talkListen = ({onEvent, int? limitMs}) async => null;
      addTearDown(() => talkListen = null);
      await open(t, size, scale, () => app.go('talk'));
      await t.ensureVisible(find.text(app.mapc.clientGo));
      await t.tap(find.text(app.mapc.clientGo));
      await steps(t, 24);
      onGround(t, size);
      await snap(t, 'client-$name');
      await close(t);
    });

    testWidgets('saying a word $name', (t) async {
      await boot(t, ui: ui, lang: lang);
      await open(t, size, scale, () => app.go('list'));
      openSpeakPhrase(navKey.currentContext!, target: '补偿', pinyin: 'bǔcháng', translation: 'kompensasi', sentence: false);
      await steps(t, 16);
      await snap(t, 'say-$name');
      await close(t);
    });
  }
}
