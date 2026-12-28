// The app of a learner who has every level (28 Dec 2026, Josh: it must not crash there): each screen is opened at each of the
// last levels, in four languages, day and night, small and large, and nothing may go wrong. Its pictures name what lies past
// the gate: only with GATE=1, into test/gate/ (never committed, never made in CI).
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/engine/learn.dart' show LM;
import 'package:xueci/ui/kit.dart' show GoBtn;
import 'package:xueci/ui/shell.dart';
import 'package:xueci/ui/splash.dart' show splashOn;
import 'package:xueci/ui/tests.dart' show btEnd, btJump;
import 'package:xueci/ui/word_list.dart';

import 'monkey_test.dart' show pastGate;
import 'screens_test.dart' show bootApp, loadFonts;

void main() {
  setUpAll(() async {
    splashOn = false;
    await loadFonts();
  });

  for (final (lv, lang, theme, size, fs) in [
    (7, 'id', 'light', const Size(412, 915), 1.0),
    (8, 'en', 'dark', const Size(360, 680), 1.0),
    (9, 'th', 'giokm', const Size(412, 915), 1.6),
    (7, 'vi', 'giok', const Size(860, 400), 1.0),
  ]) {
    testWidgets('every screen at level $lv, $lang $theme ${size.width.round()}', (t) async {
      await t.runAsync(() async {
        await bootApp({...pastGate(size.width == 860 ? 10 : lv), 'hsk16_theme': '"$theme"'}, lang: lang);
        await app.ensureGram();
        await app.ensureDailyTalk();
      });
      Native.callTest = (m, a) async => switch (m) { 'voicePlay' || 'speak' => true, _ => null };
      addTearDown(() => Native.callTest = null);
      Native.I.ttsTest = 'ready';
      app.ttsTest = true;
      expect(app.band, isTrue);
      expect(app.lm.realm(), size.width == 860 ? 10 : lv);
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      t.platformDispatcher.textScaleFactorTestValue = fs;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await t.pumpWidget(const XueCiApp());
      Future<void> rest() async {
        for (var i = 0; i < 20; i++) {
          await t.pump(const Duration(milliseconds: 70));
        }
        app.toastV.value = null;
        await t.pump(const Duration(milliseconds: 300));
      }

      await rest();
      app.setLevel(lv);
      app.gramLevel = 7;
      for (final s in ['home', 'list', 'grammar', 'syllabus', 'card', 'quiz', 'session', 'soul', 'stats', 'laoshi', 'exam', 'hskk', 'shadowing', 'dailytalk', 'koleksi', 'recap', 'bt', 'settings']) {
        if (s == 'grammar') app.gramLevel = 7;
        app.go('home');
        await rest();
        app.go(s);
        await rest();
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
        await rest();
        expect(t.takeException(), isNull, reason: '$s at $lv');
        if (s == 'list') {
          final line = find.byType(WordLine).hitTestable();
          expect(find.byType(WordLine), findsWidgets);
          if (line.evaluate().isNotEmpty) await t.tapAt(t.getTopLeft(line.first) + const Offset(30, 22));
          await rest();
          expect(t.takeException(), isNull, reason: 'a word at $lv');
        }
        if (Platform.environment['GATE'] == '1') {
          await expectLater(find.byType(XueCiApp), matchesGoldenFile('gate/lv$lv-$lang-$s.png'));
        }
      }
      // the map has no chapter past the sixth level: its button leads on to the words
      app.go('syllabus');
      await rest();
      final go = find.byType(GoBtn).hitTestable();
      if (go.evaluate().isNotEmpty) {
        await t.tap(go.last);
        await rest();
        expect(app.screen, isNot('syllabus'), reason: 'a button that does nothing');
      }
      // the level's own test, a question of every kind, and its end
      if (!app.lm.isFinal(app.lm.realm())) {
        app.go('home');
        await rest();
        // every word of the level held, as somebody who comes to its test
        final strong = app.lm.mem.values.firstWhere(app.lm.solid);
        for (final w in app.by(lv)) {
          app.lm.mem[w.id] = strong;
          app.lm.stats[w.id] = [12, 1, 18];
        }
        app.lm.tests.clear();
        app.store.progressVer++;
        app.changed();
        expect(app.lm.btOpen(), isTrue, reason: 'the test at $lv is open');
        app.go('bt');
        await rest();
        await t.tap(find.text(app.t.btBegin).hitTestable());
        await rest();
        final kinds = <String>{};
        for (final s in LM.strikes) {
          btJump(s.k);
          app.changed();
          await rest();
          kinds.add(s.k);
          final bad = t.takeException();
          if (bad is Error) debugPrintStack(stackTrace: bad.stackTrace, maxFrames: 14);
          expect(bad, isNull, reason: 'test part ${s.k} at $lv');
          if (Platform.environment['GATE'] == '1') await expectLater(find.byType(XueCiApp), matchesGoldenFile('gate/lv$lv-$lang-bt-${s.k}.png'));
        }
        expect(kinds, hasLength(LM.strikes.length));
        btEnd((it, i) => i.isEven);
        app.changed();
        await rest();
        expect(t.takeException(), isNull, reason: 'the result at $lv');
      }
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 100));
    });
  }
}
