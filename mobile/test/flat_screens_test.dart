// The flat design's remaining pages (27 Dec 2026), each in the light, the dark, on a small phone, in jade with large text,
// on a phone lying down and on a tablet. Shots: test/goldens/fl-*
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/ui/shell.dart';

import 'dna_test.dart' show close, looks, open, steps;
import 'peta_bab_test.dart' show boot;
import 'screens_test.dart' show loadFonts;

Future<void> snap(WidgetTester t, String n) async {
  await t.runAsync(() => Future.delayed(const Duration(milliseconds: 80)));
  await steps(t, 10);
  app.toastV.value = null;
  await steps(t, 8);
  expect(t.takeException(), isNull);
  await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/fl-$n.png'));
}

const allLooks = [...looks, ('side', '"light"', Size(892, 412), 1.0), ('tablet', '"sore"', Size(840, 1180), 1.0)];

final pages = <(String, bool, void Function())>[
  ('soul', false, () => app.go('soul')),
  ('city', true, () => app.go('bctstats')),
  ('laoshi', false, () => app.go('laoshi')),
  ('laoshib', true, () => app.go('laoshi')),
  ('koleksi', false, () => app.go('koleksi')),
  ('history', false, () => app.go('stats')),
  ('recap', false, () => app.go('recap')),
];

void main() {
  setUpAll(loadFonts);
  for (final (name, ui, size, scale) in allLooks) {
    final lang = switch (name) { 'small' => 'vi', 'dark' => 'th', 'tablet' => 'en', _ => 'id' };
    for (final (n, bct, go) in pages) {
      testWidgets('$n $name', (t) async {
        await boot(t, ui: ui, lang: lang);
        if (bct) {
          app.study = 'bct';
          await t.runAsync(() => app.ensureBct());
        }
        await open(t, size, scale, go);
        await snap(t, '$n-$name');
        await close(t);
      });
    }
  }
}
