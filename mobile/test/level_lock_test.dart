// One level after the other (Josh, 31 Dec 2026, his video: a phone with nothing learnt could open every chapter of HSK
// 2–6). A level above the learner's own can be looked at, never practised, on every page that has levels. Shots:
// test/goldens/ll-*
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

  testWidgets('from nothing: HSK 1 alone is open, its first chapter alone, and a round is about HSK 1', (t) async {
    await hand(t);
    expect(app.lm.baseLevel(), 1);
    expect(app.closedLevels, {2, 3, 4, 5, 6});
    expect(app.trainLevel, 1);
    expect(app.runPool().every((d) => d.l == 1), isTrue);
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
    expect(app.closedLevels, {4, 5, 6});
    await t.pump(const Duration(seconds: 1));
  });

  for (final (name, ui, size, scale) in looks) {
    final lang = switch (name) { 'small' => 'vi', 'dark' => 'th', _ => 'id' };
    testWidgets('every page with levels: seen, not practised $name', (t) async {
      await hand(t, ui: ui, lang: lang);
      final m = app.mapc;
      await open(t, size, scale, () {
        app.mapLv = 3;
        app.go('syllabus');
      });
      expect(find.text(m.levelLocked(3)), findsOneWidget);
      await snap(t, 'map-$name');

      // the word list is open at every level, with its cards (Josh, 31 Dec 2026: "daftar kosakata jangan dikunci")
      app.go('list');
      await steps(t, 30);
      expect(find.text(m.lockT(6)), findsNothing);
      await snap(t, 'list-$name');
      await t.tap(find.text(app.dna.practise));
      await steps(t, 30);
      expect(app.screen, 'card');
      expect(app.runner.run!.items.every((x) => x.d.l == 6), isTrue);
      // from Home the cards are about the learner's own level
      app.go('home');
      await steps(t, 30);
      app.go('card');
      await steps(t, 30);
      expect(app.runner.run!.items.every((x) => x.d.l == 1), isTrue);

      // the grammar book
      await t.runAsync(app.ensureGram);
      app.gramLevel = 4;
      app.go('grammar');
      await steps(t, 30);
      await snap(t, 'gram-$name');
      await t.tap(find.text(app.dna.practise));
      await steps(t, 30); // (open at every level too, with its practice)
      expect(find.text(m.lockT(4)), findsNothing);
      expect(find.text(app.dna.practise).hitTestable(), findsNothing);

      // the quiz: its sheet of choices
      app.go('quiz');
      await steps(t, 30);
      openTune(t.element(find.byType(Navigator).first), 'quiz').ignore();
      await steps(t, 30);
      final pill = t.widget<SegPill>(find.byWidgetPredicate((w) => w is SegPill && w.label == app.t.tuneLv));
      expect(pill.selected, 0);
      expect(pill.locked, {1, 2, 3, 4, 5});
      await t.ensureVisible(find.byWidget(pill));
      await steps(t, 20);
      await snap(t, 'tune-$name');
      pill.onSelect(3);
      await steps(t, 30);
      expect(find.text(m.lockT(4)), findsOneWidget);
      await snap(t, 'sheet-$name');
      await tapText(t, m.toLv(1));
      expect((app.screen, find.text(m.lockT(4)).evaluate().isEmpty), ('syllabus', true));

      // the simulation
      app.mockMode = true;
      app.mockPick = 'hsk';
      app.go('quiz');
      await steps(t, 30);
      await snap(t, 'sim-$name');
      await t.tap(find.text('5').last);
      await steps(t, 30);
      expect(find.text(m.lockT(5)), findsOneWidget);
      await tapText(t, m.jumpT);
      expect(app.screen, 'placement');

      // the daily talk
      await t.runAsync(app.ensureDailyTalk);
      app.go('dailytalk');
      await steps(t, 30);
      expect(t.widget<SegPill>(find.byType(SegPill).last).locked, {1, 2, 3, 4, 5});
      await snap(t, 'talk-$name');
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
