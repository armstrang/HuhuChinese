// One level after the other (Josh, 31 Dec 2026, his video: a phone with nothing learnt could open every chapter of HSK
// 2–6). Only the Chapter Map goes level by level and chapter by chapter; every other page is open at every level (Josh,
// 1 Jan 2027: "semuanya jangan dikunci kecuali di peta bab"). Shots: test/goldens/ll-*
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/syllabus.dart';
import 'package:xueci/app/syllabus_i18n.dart' show SyllabusCopy;
import 'package:xueci/engine/model.dart' show Mem;
import 'package:xueci/ui/kit.dart' show SegPill;
import 'package:xueci/ui/shell.dart';
import 'package:xueci/ui/tune.dart' show openTune;

import 'dna_test.dart' show close, looks, open, steps;
import 'peta_bab_test.dart' show boot, realm, tapText;
import 'screens_test.dart' show loadFonts;

Future<void> snap(WidgetTester t, String n) async {
  await t.runAsync(() => Future.delayed(const Duration(milliseconds: 80)));
  await steps(t, 12);
  await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/ll-$n.png'));
}

/// Josh's phone: HSK 6 picked from the list older test builds had, nothing learnt
Future<void> hand(WidgetTester t, {String ui = '"light"', String lang = 'id'}) async {
  await boot(t, fresh: true, ui: ui, lang: lang);
  app.lm.lvInfo = {'lv': 6, 'src': 'manual', 't': app.lm.now()};
  app.level = 6;
  SyllabusEngine.clearCache();
}

void main() {
  setUpAll(loadFonts);

  testWidgets('the map, from nothing: the first chapter of HSK 1 alone is open', (t) async {
    await hand(t);
    expect(app.lm.baseLevel(), 1);
    expect(app.runPool().every((d) => d.l == 6), isTrue); // (a round is about the level picked)
    for (var l = 1; l <= 6; l++) {
      final open = [for (final c in SyllabusEngine.progressFor(app, l)) if (c.state != ChapterState.locked) c.ch.id];
      expect(open, l == 1 ? ['h1-01'] : isEmpty, reason: 'HSK $l');
    }
    // words only met (the word list is open) do not open a level
    for (final w in app.by(5).take(60)) {
      app.lm.mem[w.id] = Mem(w: [5, 1, app.lm.now().toDouble()], i: 1);
    }
    expect(app.lm.studied(5), isFalse);
    // who studied a level in the word list before keeps it, and only it
    for (final w in app.by(4).take(30)) {
      app.lm.mem[w.id] = Mem(w: [5, 5, app.lm.now().toDouble()], i: 1);
    }
    expect(app.lm.studied(4), isTrue);
    expect(app.lm.studied(5), isFalse);
    expect(app.lm.baseLevel(), 1);
    // a realm opens its own level and what is under it
    app.lm.mem.clear();
    realm(3);
    expect(app.lm.baseLevel(), 3);
    SyllabusEngine.clearCache();
    expect(SyllabusEngine.progressFor(app, 4).every((c) => c.state == ChapterState.locked), isTrue);
    expect(SyllabusEngine.progressFor(app, 3).any((c) => c.state != ChapterState.locked), isTrue);
    await t.pump(const Duration(seconds: 1));
  });

  for (final (name, ui, size, scale) in looks) {
    final lang = switch (name) { 'small' => 'vi', 'dark' => 'th', _ => 'id' };
    testWidgets('only the map has locks, every practice is open at every level $name', (t) async {
      await hand(t, ui: ui, lang: lang);
      final m = app.mapc;
      await open(t, size, scale, () {
        app.mapLv = 3;
        app.go('syllabus');
      });
      expect(find.text(m.levelLocked(3)), findsOneWidget);
      await snap(t, 'map-$name');
      void noLock(String why) {
        expect(find.byWidgetPredicate((w) => w is SegPill && w.locked.isNotEmpty), findsNothing, reason: why);
        expect(find.bySemanticsLabel(RegExp(RegExp.escape(m.lockWord))), findsNothing, reason: why);
      }

      // words, cards, quiz: the level picked
      app.go('list');
      await steps(t, 30);
      noLock('list');
      await t.tap(find.text(app.dna.practise));
      await steps(t, 30);
      expect(app.screen, 'card');
      expect(app.runner.run!.items.every((x) => x.d.l == 6), isTrue);
      app.go('home');
      await steps(t, 30);
      app.go('quiz');
      await steps(t, 30);
      expect(app.runner.run!.items.every((x) => x.d.l == 6), isTrue);
      openTune(t.element(find.byType(Navigator).first), 'quiz').ignore();
      await steps(t, 30);
      final pill = t.widget<SegPill>(find.byWidgetPredicate((w) => w is SegPill && w.label == app.t.tuneLv));
      expect(pill.selected, 5);
      noLock('tune');
      pill.onSelect(3);
      await steps(t, 20);
      expect(t.widget<SegPill>(find.byWidgetPredicate((w) => w is SegPill && w.label == app.t.tuneLv)).selected, 3);
      await t.binding.handlePopRoute();
      await steps(t, 30);

      // the grammar book
      await t.runAsync(app.ensureGram);
      app.gramLevel = 4;
      app.go('grammar');
      await steps(t, 30);
      noLock('grammar');
      await t.tap(find.text(app.dna.practise));
      await steps(t, 30);
      expect(find.text(app.dna.practise).hitTestable(), findsNothing);

      // the simulation, shadowing and the daily talk
      app.simLv = 5;
      app.go('exam');
      await steps(t, 30);
      expect(find.text(app.t.exSim(5)), findsOneWidget);
      noLock('exam');
      app.go('shadowing');
      await steps(t, 30);
      noLock('shadowing');
      await t.runAsync(app.ensureDailyTalk);
      app.go('dailytalk');
      await steps(t, 30);
      noLock('daily talk');
      expect(t.takeException(), isNull);
      await close(t);
    });
  }

  testWidgets('Stage 0 goes step by step too', (t) async {
    await hand(t);
    await open(t, const Size(412, 892), 1, () {
      app.mapLv = 0;
      app.go('syllabus');
    });
    await snap(t, 'stage0');
    await tapText(t, SyllabusCopy(app.lang).stage0Lesson(2).$1);
    expect(find.textContaining(app.mapc.locked(SyllabusCopy(app.lang).stage0Lesson(1).$1)), findsOneWidget);
    await snap(t, 'stage0-shut');
    await tapText(t, app.mapc.toOpenStep);
    expect(find.text(app.mapc.toOpenStep), findsNothing);
    for (var i = 0; i < SyllabusEngine.stage0Total; i++) {
      SyllabusEngine.completeStage0Lesson(app, i);
    }
    expect(SyllabusEngine.stage0DoneCount(app), SyllabusEngine.stage0Total);
    await close(t);
  });
}
