// The flat design's sheets and the pages of a round (27 Dec 2026): the quiz's settings, the goal, the realm, a reward,
// a new reward; an answer judged, a card's back, the end of a round, the break. Shots: test/goldens/sh-*
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/data/words.dart';
import 'package:xueci/ui/goal.dart';
import 'package:xueci/ui/rewards.dart';
import 'package:xueci/ui/run_view.dart';
import 'package:xueci/ui/shell.dart';
import 'package:xueci/ui/tune.dart';

import 'dna_test.dart' show close, open, steps;
import 'flat_screens_test.dart' show allLooks;
import 'peta_bab_test.dart' show boot;
import 'screens_test.dart' show loadFonts;

Future<void> snap(WidgetTester t, String n) async {
  await t.runAsync(() => Future.delayed(const Duration(milliseconds: 80)));
  await steps(t, 14);
  app.toastV.value = null;
  await steps(t, 8);
  expect(t.takeException(), isNull);
  await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/sh-$n.png'));
}

void main() {
  setUpAll(loadFonts);
  for (final (name, ui, size, scale) in allLooks) {
    final lang = switch (name) { 'small' => 'vi', 'dark' => 'th', 'tablet' => 'en', _ => 'id' };
    Future<BuildContext> go(WidgetTester t, String to) async {
      await boot(t, ui: ui, lang: lang);
      await open(t, size, scale, () => app.go(to));
      await steps(t, 8);
      return navKey.currentContext!;
    }

    testWidgets('sheets $name', (t) async {
      final c = await go(t, 'home');
      for (final (n, f) in <(String, void Function())>[
        ('tune', () => openTune(c, 'quiz')),
        ('tunec', () => openTune(c, 'card')),
        ('goal', () => openGoal(c, false)),
        ('realm', () => app.openRealm?.call(c)),
        ('reward', () => openReward(c, 'w500')),
        ('new', () {
          (app.rw.j['p'] = ['start']);
          openNewRewards(c);
        }),
      ]) {
        f();
        await steps(t, 14);
        await snap(t, '$n-$name');
        Navigator.of(c).pop();
        await steps(t, 16);
      }
      await close(t);
    });

    testWidgets('round $name', (t) async {
      final c = await go(t, 'quiz');
      expect(c.mounted, isTrue);
      var it = app.runner.run!.cur!;
      Word d = it.d;
      // a wrong pick
      final wrong = it.words!.indexWhere((w) => w != d);
      await t.tap(find.byType(OptBtn).at(wrong));
      await steps(t, 20);
      await snap(t, 'wrong-$name');
      await close(t);
    });
    testWidgets('end $name', (t) async {
      await go(t, 'quiz');
      final r = app.runner.run!;
      for (var k = 0; k < 40 && r.cur != null; k++) {
        final it = r.cur!;
        final i = k == 2 || k == 4 ? it.words!.indexWhere((w) => w != it.d) : it.words!.indexOf(it.d);
        app.runner.qAnswer(it, i);
        app.runner.next();
        await steps(t, 3);
      }
      r.t1 = r.t0 + 95000; // the time it shows is not this machine's
      app.changed();
      await steps(t, 12);
      for (var i = 0; i < 10; i++) {
        await t.pump(const Duration(milliseconds: 200)); // the words that fly to the seal have landed
      }
      await snap(t, 'end-$name');
      await close(t);
    });
    testWidgets('card $name', (t) async {
      await go(t, 'card');
      app.runner.cardDont(app.runner.run!.cur!);
      await steps(t, 12);
      await snap(t, 'card-$name');
      await close(t);
    });
  }
}
