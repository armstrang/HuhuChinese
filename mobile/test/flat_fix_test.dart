// What the design audit of 27 Dec 2026 found (32 points): the sheets and pages it touched, once by day, in the dark, with
// large text on a small phone, and lying down. Shots: test/goldens/ff-*
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/ui/art_img.dart';
import 'package:xueci/ui/backup_sheet.dart';
import 'package:xueci/ui/bct_words.dart';
import 'package:xueci/ui/cast_sheet.dart';
import 'package:xueci/ui/donate.dart';
import 'package:xueci/ui/me_setup.dart';
import 'package:xueci/ui/shell.dart';
import 'package:xueci/ui/stats.dart' show openResearch;
import 'package:xueci/ui/write_sheet.dart';

import 'dna_test.dart' show close, open, steps;
import 'peta_bab_test.dart' show boot;
import 'screens_test.dart' show loadFonts;

Future<void> snap(WidgetTester t, String n) async {
  await t.runAsync(() => Future.delayed(const Duration(milliseconds: 80)));
  await steps(t, 14);
  app.toastV.value = null;
  await steps(t, 8);
  expect(t.takeException(), isNull);
  await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/ff-$n.png'));
}

/// the portraits, when they are rendered here (tool/make_art.py --render); else the sheets show their stand-ins
const _art = 'android/art_pack/src/main/assets/art';

void main() {
  setUpAll(loadFonts);
  setUp(() {
    final idx = File('$_art/index.txt');
    if (!idx.existsSync()) return;
    ArtStore.testIndex = {for (final l in idx.readAsLinesSync()) if (l.startsWith('cast/')) l.trim()};
    ArtStore.testRead = (x) async => File('$_art/$x').readAsBytesSync();
  });
  tearDown(() {
    ArtStore.testIndex = null;
    ArtStore.testRead = null;
  });
  for (final (look, ui, size, scale, lang) in [
    ('light', '"light"', const Size(412, 892), 1.0, 'id'),
    ('dark', '"dark"', const Size(412, 892), 1.0, 'en'),
    ('big', '"giok"', const Size(360, 680), 1.6, 'vi'),
    ('land', '"light"', const Size(892, 412), 1.0, 'id'),
  ]) {
    Future<void> go(WidgetTester t, void Function() to) async {
      await boot(t, ui: ui, lang: lang);
      await open(t, size, scale, to);
      await steps(t, 10);
    }

    testWidgets('sheets $look', (t) async {
      await go(t, () => app.go('home'));
      final c = navKey.currentContext!;
      for (final (n, f) in <(String, void Function())>[
        ('me', () => openMeSheet(c)),
        ('cast', () => openCastSheet(c)),
        ('write', () => openWriteSheet(c, hanzi: '学习', pinyin: 'xuéxí', meaning: 'belajar')),
        ('donate', () => openDonate(c)),
        ('backup', () => openBackup(c)),
        ('bctwords', () => openBctWords(c)),
        ('research', openResearch),
      ]) {
        f();
        await steps(t, 14);
        await snap(t, '$n-$look');
        if (n == 'research') break;
        Navigator.of(c).pop();
        await steps(t, 16);
      }
      await close(t);
    });

    for (final (n, bct, to) in <(String, bool, String)>[
      ('home', false, 'home'),
      ('bcthome', true, 'home'),
      ('soul', false, 'soul'),
      ('city', true, 'bctstats'),
      ('talk', true, 'talk'),
      ('hskk', false, 'hskk'),
      ('exam', false, 'exam'),
      ('stats', false, 'stats'),
      ('recap', false, 'recap'),
      ('map', false, 'syllabus'),
      ('gram', false, 'grammar'),
    ]) {
      testWidgets('$n $look', (t) async {
        await go(t, () {
          if (bct) app.setStudy('bct');
          if (n == 'gram') app.gramLevel = 2;
          app.go(to);
        });
        await snap(t, '$n-$look');
        await close(t);
      });
    }
    testWidgets('end $look', (t) async {
      await go(t, () => app.go('quiz'));
      final r = app.runner.run!;
      for (var k = 0; k < 40 && r.cur != null; k++) {
        final it = r.cur!;
        app.runner.qAnswer(it, k == 2 ? it.words!.indexWhere((w) => w != it.d) : it.words!.indexOf(it.d));
        app.runner.next();
        await steps(t, 3);
      }
      r.t1 = r.t0 + 95000; // the time it shows is not this machine's
      app.changed();
      await steps(t, 12);
      for (var i = 0; i < 10; i++) {
        await t.pump(const Duration(milliseconds: 200)); // the words that fly to the seal have landed
      }
      await snap(t, 'end-$look');
      await close(t);
    });
  }
}
