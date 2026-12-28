// The deep audit of 26 Dec 2026: the HSKK mock goes on after "stay", a paused test hides its question, Laoshi counts only
// what can be shown.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/chapter_quiz.dart';
import 'package:xueci/app/laoshi.dart' show LaoshiEnergy, LaoshiEngine;
import 'package:xueci/app/laoshi_coach.dart';
import 'package:xueci/app/lesson.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/app/syllabus.dart';
import 'package:xueci/ui/art_img.dart';
import 'package:xueci/ui/live.dart' show HiddenWhileAsked, testHidden;
import 'package:xueci/ui/screens.dart' show wireSheets;
import 'package:xueci/ui/shell.dart' show XueCiApp;

import 'dna_test.dart' show close, open, steps;
import 'peta_bab_test.dart' show boot, realm;
import 'screens_test.dart' show loadFonts;

const _phone = Size(412, 892);

void main() {
  setUpAll(loadFonts);
  tearDown(() {
    Native.off = true;
    Native.androidTest = null;
    Native.callTest = null;
    Native.I.ttsTest = 'missing';
    app.ttsTest = false;
    ArtStore.testIndex = null;
  });

  testWidgets('HSKK mock: leave, then stay: the question is read again and the microphone follows', (t) async {
    await boot(t);
    Native.androidTest = true;
    Native.I.ttsTest = 'ready';
    app.ttsTest = true;
    var spoken = 0, listened = 0;
    var playing = Completer<bool>()..complete(true);
    Native.callTest = (m, a) async {
      if (m == 'listenStart') listened++;
      if (m == 'stopSpeaking' && !playing.isCompleted) playing.complete(true);
      if (m != 'voicePlay') return null;
      // it is heard until the test lets it end, or it is stopped
      spoken++;
      return (playing = Completer<bool>()).future;
    };
    await t.runAsync(() => app.loadSpk());
    await open(t, _phone, 1, () => app.startHk(1, mock: true));
    await t.tap(find.textContaining(app.t.hkStart).last);
    await steps(t, 30);
    Native.off = false;
    app.canListen = true;
    await t.tap(find.text(app.t.next).last);
    await steps(t, 30);
    expect(spoken, 1);
    app.backHook!();
    await steps(t, 20);
    expect(testHidden.value, isTrue);
    await t.tap(find.text(app.t.testLeaveStay));
    await steps(t, 30);
    expect(testHidden.value, isFalse);
    expect(spoken, 2, reason: 'the cut-off question is read again');
    expect(listened, 0);
    playing.complete(true);
    await steps(t, 30);
    expect(listened, greaterThan(0), reason: 'then the learner speaks');
    Native.off = true;
    await close(t);
  });

  testWidgets('a question is hidden while its clock waits, and keeps its place', (t) async {
    await t.pumpWidget(const MaterialApp(home: Center(child: HiddenWhileAsked(child: Text('问题')))));
    final size = t.getSize(find.byType(HiddenWhileAsked));
    bool shown() => t.widget<Visibility>(find.byType(Visibility)).visible;
    expect(shown(), isTrue);
    testHidden.value = true;
    await t.pump();
    expect(shown(), isFalse);
    expect(t.getSize(find.byType(HiddenWhileAsked)), size);
    testHidden.value = false;
    await t.pump();
    expect(shown(), isTrue);
  });

  testWidgets('Laoshi offers no round of pictures that are not on the phone', (t) async {
    await boot(t);
    realm(2);
    wireSheets();
    await t.runAsync(() => LessonBook.ensure(app.bundle));
    final c = SyllabusEngine.chaptersFor(app, 2).first;
    final l = LessonBuilder.build(app, c, book: LessonBook.cur)!;
    app.note.remove(ReviewQueue.key);
    for (final st in LStage.values) {
      ArtStore.testIndex = {for (var i = 1; i <= 8; i++) ArtImg.panelPath('${c.id}-$i'), for (var i = 1; i <= 3; i++) ArtImg.panelPath('${c.id}-p$i')};
      for (final q in ChapterQuiz.stage(app, l, st, seed: 1, pics: true).items) {
        if (q.kind == QKind.see) ReviewQueue.missed(app, l, q);
      }
    }
    final kept = app.note[ReviewQueue.key] as Map;
    expect(kept, isNotEmpty);
    for (final e in kept.values) {
      e['d'] = app.lm.today() - 1;
    }
    List<CoachPart> parts() =>
        LaoshiCoach.plan(app, LaoshiEngine.compute(app, bctMode: false, budgetMin: 20), 20).parts;
    int missed() => [for (final x in parts()) if (x.kind == CoachPartKind.missed) x.words].fold(0, (a, b) => a + b);
    LaoshiEngine.setEnergy(app, LaoshiEnergy.fresh);
    final withPics = missed();
    ArtStore.testIndex = {};
    expect(ReviewQueue.dueCount(app, canShow: ReviewQueue.shows), 0);
    expect(missed(), 0);
    expect(withPics, greaterThan(0));
    await t.pump(const Duration(seconds: 1));
  });

  // Josh, 26 Dec 2026: HSK has its grammar page and BCT has its own
  for (final (n, th, size, scale, bct) in [
    ('hsk', 'light', _phone, 1.0, false),
    ('bct', 'light', _phone, 1.0, true),
    ('hsk-dark', 'dark', _phone, 1.0, false),
    ('bct-dark', 'dark', _phone, 1.0, true),
    ('hsk-big', 'light', const Size(360, 680), 1.6, false),
    ('bct-big', 'light', const Size(360, 680), 1.6, true),
    ('hsk-low', 'light', const Size(892, 412), 1.0, false),
  ]) {
    testWidgets('the grammar page of its own world: $n', (t) async {
      await boot(t, ui: '"$th"');
      realm(3);
      app.setStudy(bct ? 'bct' : 'hsk');
      if (bct) app.bctBook = 'b';
      await open(t, size, scale, () => app.go('grammar'));
      await steps(t, 20);
      expect(app.gramBook, bct ? 'bct' : 'hsk');
      final row = find.byKey(const ValueKey('gram_levels'));
      final said = [for (final x in t.widgetList<Text>(find.descendant(of: row, matching: find.byType(Text)))) x.data];
      expect(said, bct ? ['BCT', 'A', 'B'] : ['HSK', '1', '2', '3', '4', '5', '6']);
      await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/ga-$n.png'));
      if (!bct) expect(app.gramLvBy['hsk'], 3, reason: "it opens at the learner's own level");
      if (!bct) {
        await t.tap(find.descendant(of: row, matching: find.text('4')));
        await steps(t, 10);
        expect(app.gramLvBy['hsk'], 4);
      }
      expect(t.takeException(), isNull);
      await close(t);
    });
  }

  testWidgets('a link opens the book it names, whatever the world', (t) async {
    await boot(t);
    realm(3);
    app.setStudy('bct');
    final p = app.gram!.inBook('bct', 1).first;
    await open(t, _phone, 1, () {
      app.gramLink = 'bct';
      app.gramLevel = 1;
      app.gramPoint = p.id;
      app.go('grammar');
    });
    expect(app.gramBook, 'bct', reason: "a BCT module's pattern");
    expect(find.textContaining('BCT A'), findsOneWidget);
    expect(find.textContaining('HSK 1 ·'), findsNothing);
    app.go('home');
    await steps(t, 30);
    app.gramLevel = 2;
    app.go('grammar');
    await steps(t, 30);
    expect(app.gramBook, 'hsk', reason: 'an HSK level from a test');
    await close(t);
  });
}
