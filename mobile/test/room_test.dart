// questions with answers to pick fill the page (Josh, 23 Dec 2026: "menyisakan ruang kosong banyak banget"): every kind
// of round, light / dark / 360×680 / 160 % text: look at test/goldens/rm-*
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/ui/bct_study.dart' show bctStudySeed;
import 'package:xueci/ui/run_view.dart' show OptBtn;
import 'package:xueci/ui/shell.dart';
import 'package:xueci/ui/tests.dart' show btJump, ptJump;

import 'dna_test.dart' show close, looks, open, steps;
import 'screens_test.dart' show bootApp, loadFonts, sample;

Future<void> snap(WidgetTester t, String n) async {
  await t.runAsync(() => Future.delayed(const Duration(milliseconds: 60)));
  await steps(t, 14);
  await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/rm-$n.png'));
}

/// how much of the page the answers take, and that none of them is cut or under 48 dp
void filled(WidgetTester t, String name, {double least = .3}) {
  final opts = [for (final e in find.byType(OptBtn).evaluate()) t.getRect(find.byWidget(e.widget))];
  expect(opts, isNotEmpty);
  final h = t.view.physicalSize.height / t.view.devicePixelRatio;
  final top = opts.map((r) => r.top).reduce((a, b) => a < b ? a : b), end = opts.map((r) => r.bottom).reduce((a, b) => a > b ? a : b);
  for (final r in opts) {
    expect(r.height, greaterThanOrEqualTo(48));
  }
  if (name == 'light' || name == 'dark') expect((end - top) / h, greaterThan(least));
  if (name != 'big') expect(end, lessThanOrEqualTo(h), reason: 'the last answer is on the screen');
}

void main() {
  setUpAll(loadFonts);
  for (final (name, ui, size, scale) in looks) {
    Map<String, String> kv() => {...sample(), 'hsk16_theme': ui, 'xc_onb': '1'};
    void voice() {
      app.ttsTest = true;
      Native.I.ttsTest = 'ready';
      addTearDown(() {
        app.ttsTest = false;
        Native.I.ttsTest = 'missing';
      });
    }

    testWidgets('quiz kinds $name', (t) async {
      await t.runAsync(() => bootApp(kv(), lang: 'id'));
      voice();
      for (final q in const ['m', 'f', 's', 'l', 'c', 't']) {
        app.qType = q;
        await open(t, size, scale, () => app.go('quiz'));
        await snap(t, 'q-$q-$name');
        filled(t, name);
        app.go('home');
        await steps(t, 30);
      }
      await close(t);
    });

    testWidgets('card check $name', (t) async {
      await t.runAsync(() => bootApp(kv(), lang: 'id'));
      await open(t, size, scale, () => app.go('card'));
      final R = app.runner;
      R.cardKnow(R.run!.cur!);
      app.changed();
      await steps(t, 24);
      await snap(t, 'check-$name');
      expect(find.byType(OptBtn), findsWidgets);
      await close(t);
    });

    testWidgets('bct $name', (t) async {
      await t.runAsync(() async {
        await bootApp({...kv(), 'hsk16_ui': '{"level":2,"sm":"bct"}'}, lang: 'id');
        await app.ensureBct();
      });
      bctStudySeed = 3;
      addTearDown(() => bctStudySeed = null);
      app.bctPendingAct = 'new';
      await open(t, size, scale, () => app.go('home'));
      await t.tap(find.text(app.t.fcKnow).last);
      await steps(t, 24);
      if (find.byType(OptBtn).evaluate().isNotEmpty) await snap(t, 'bctcheck-$name');
      await close(t);
    });

    testWidgets('bct practice $name', (t) async {
      await t.runAsync(() async {
        await bootApp(kv(), lang: 'id');
        await app.ensureBct();
      });
      voice();
      await open(t, size, scale, () {
        app.mockBook = 'a';
        app.mockShort = false;
        app.mockMode = true;
        app.go('quiz');
      });
      app.runner.mockStart();
      app.changed();
      final r = app.runner.run!;
      final seen = <String>{};
      for (var k = 0; k < r.items.length; k++) {
        final it = r.items[k];
        if (it.k == 'part' || it.q == null || !seen.add(it.q!)) continue;
        r.i = k;
        if (seen.length == 1) await snap(t, 'mockpart-$name');
        app.runner.mockPart(it.part!);
        r.i = k;
        app.changed();
        await steps(t, 24);
        await snap(t, 'mock-${it.q}-$name');
      }
      app.go('home');
      await steps(t, 30);
      await close(t);
    });

    testWidgets('placement $name', (t) async {
      await t.runAsync(() => bootApp({'hsk16_theme': ui, 'xc_onb': '1'}, lang: 'id'));
      voice();
      await open(t, size, scale, () => app.go('placement'));
      for (final (n, q) in const [('m', 'm'), ('wo', 'wo'), ('p', 'p'), ('lm', 'lm'), ('pm', 'pm')]) {
        ptJump((it) => it.q == q, right: (it) => it.l! <= 4);
        app.changed();
        await steps(t, 14);
        await snap(t, 'pt-$n-$name');
        // (six meanings on a low phone scroll)
        if (n == 'm' || n == 'lm' && name != 'small') filled(t, name);
      }
      await close(t);
    });

    testWidgets('breakthrough $name', (t) async {
      await t.runAsync(() => bootApp({...sample(strong: true), 'hsk16_theme': ui, 'xc_onb': '1'}, lang: 'id'));
      voice();
      await open(t, size, scale, () => app.go('bt'));
      await t.tap(find.text(app.t.btBegin));
      await steps(t, 24);
      await snap(t, 'bt-shi-$name');
      filled(t, name);
      for (final k in const ['ting', 'du', 'yu', 'su']) {
        btJump(k);
        await steps(t, 24);
        await snap(t, 'bt-$k-$name');
        if (k != 'yu') filled(t, name);
      }
      await close(t);
    });

    testWidgets('grammar $name', (t) async {
      await t.runAsync(() async {
        await bootApp(kv(), lang: 'id');
        await app.ensureGram();
      });
      app.gramPoint = app.gram!.byId.keys.firstWhere((k) => k.startsWith('2-'));
      await open(t, size, scale, () => app.go('grammar'));
      await t.scrollUntilVisible(find.text(app.t.gramPractice), 300, scrollable: find.byType(Scrollable).last);
      await steps(t, 6);
      await t.tap(find.text(app.t.gramPractice));
      await steps(t, 24);
      await snap(t, 'gram-$name');
      await close(t);
    });
  }
}
