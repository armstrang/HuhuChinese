// Home after the whole-app audit (24 Dec 2026): the lesson and the day's words both stand on the Today card, whatever is
// left of either; the mixed quiz and its longer rounds. Shots: test/goldens/hw-*
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/engine/learn.dart';
import 'package:xueci/ui/glass.dart';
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
  await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/hw-$n.png'));
}

/// every word of the day answered right
void finishDay() {
  for (var k = 0; k < 8; k++) {
    for (final it in app.lm.session(false)) {
      app.lm.answer(it.d, Ans(it.k == 'card' ? 'm' : it.q!, true, ms: 2000));
    }
  }
}

void main() {
  setUpAll(loadFonts);

  for (final (name, ui, size, scale) in looks) {
    final lang = switch (name) { 'small' => 'vi', 'dark' => 'th', _ => 'id' };
    for (final state in ['todo', 'done', 'rest']) {
      testWidgets('Home $state $name', (t) async {
        await boot(t, ui: ui, lang: lang);
        if (state == 'done') finishDay();
        if (state == 'rest') app.lm.rest = [0, 1, 2, 3, 4, 5, 6];
        app.store.ver++;
        await open(t, size, scale, () => app.go('home'));
        final m = app.mapc;
        final words = switch (state) { 'todo' => m.wordsToday, 'done' => m.wordsDone, _ => app.t.planRestT };
        // the way to the lesson and the way to the words, both on the first screen above the tab bar
        expect(find.text(words).hitTestable(), findsOneWidget);
        expect(find.textContaining(RegExp(app.dna.stepOf(1, 6))), findsOneWidget);
        await snap(t, '$state-$name');
        await t.tap(find.text(words));
        await steps(t, 12);
        expect(app.screen, 'session');
        expect(app.runner.run!.items, isNotEmpty);
        expect(app.runner.run!.quick, state == 'rest');
        await close(t);
      });
    }
    testWidgets('setting up a mixed quiz $name', (t) async {
      await boot(t, ui: ui, lang: lang);
      await open(t, size, scale, () => app.go('quiz'));
      await t.tap(find.bySemanticsLabel(RegExp(app.t.tuneT)).first);
      await steps(t, 14);
      await snap(t, 'tune-$name');
      await close(t);
    });
  }

  // the speaking screens that had kept the old look: one thing on the painting, the action low
  for (final (name, ui, size, scale) in looks) {
    final lang = switch (name) { 'small' => 'vi', 'dark' => 'th', _ => 'id' };
    for (final (n, screen, bct) in [('daily', 'dailytalk', false), ('shadow', 'shadowing', false), ('client', 'talk', true)]) {
      testWidgets('$n $name', (t) async {
        await boot(t, ui: ui, lang: lang);
        if (bct) app.study = 'bct';
        await open(t, size, scale, () => app.go(screen));
        await snap(t, '$n-$name');
        await close(t);
      });
    }
  }

  testWidgets('a mixed round of 100 asks several kinds of question', (t) async {
    await boot(t);
    finishDay();
    app.setRun(type: qMix, n: 100);
    app.setLevel(1);
    await open(t, const Size(360, 680), 1, () => app.go('quiz'));
    final r = app.runner.run!;
    expect(r.items.length, 100);
    expect({for (final it in r.items) it.q}.length, greaterThan(2));
    await snap(t, 'mix-round');
    await close(t);
  });

  testWidgets('cards on a phone lying down with large text: the word stays whole', (t) async {
    await boot(t, lang: 'vi');
    await open(t, const Size(892, 412), 1.5, () => app.go('card'));
    expect(t.takeException(), isNull);
    app.runner.cardKnow(app.runner.run!.items.first);
    await steps(t, 14);
    expect(t.takeException(), isNull);
    await close(t);
  });

  testWidgets('a box that grows at once does not ask for a layout inside its own', (t) async {
    Widget box(double h) => MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Align(alignment: Alignment.topLeft, child: SoftSize(child: SizedBox(width: 50, height: h))),
      ),
    );
    await boot(t);
    await t.pumpWidget(box(20));
    for (final h in [60.0, 30.0, 90.0]) {
      await t.pumpWidget(box(h));
      await t.pump(const Duration(milliseconds: 16));
      await t.pump(const Duration(milliseconds: 16));
      expect(t.takeException(), isNull);
    }
    expect(t.getSize(find.byType(SoftSize)).height, 90);
  });

  testWidgets('a tap on a page that is sliding away does nothing', (t) async {
    await boot(t);
    app.setRun(type: 'm', n: 10);
    await open(t, const Size(412, 892), 1, () => app.go('quiz'));
    final it = app.runner.run!.items.first;
    app.runner.reset();
    app.runner.qAnswer(it, 0);
    app.runner.cardCheck(it, 0);
    expect(it.done, isFalse);
    await close(t);
  });
}
