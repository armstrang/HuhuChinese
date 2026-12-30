// The speaking pages' recordings and their openings (Josh, 28 Dec 2026): HSKK, the BCT sentences and the clients of
// Bicara BCT are heard from recordings; an opening has a plain button, never the microphone that only opened a page.
// Shots: test/goldens/sv-*
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/hskk.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/app/talk/voice_lines.dart';
import 'package:xueci/app/voice_pack.dart';
import 'package:xueci/data/bct.dart' show BctBank;
import 'package:xueci/ui/hskk.dart' show hskkHubMode;
import 'package:xueci/ui/kit.dart' show GoBtn;
import 'package:xueci/ui/shell.dart';
import 'package:xueci/ui/talk.dart' show talkHubMode;
import 'package:xueci/ui/word_ui.dart' show BigMic, speak;

import 'dna_test.dart' show close, looks, open, steps;
import 'peta_bab_test.dart' show boot;
import 'screens_test.dart' show loadFonts;

Future<void> snap(WidgetTester t, String n) async {
  await t.runAsync(() => Future.delayed(const Duration(milliseconds: 80)));
  await steps(t, 10);
  app.toastV.value = null;
  await steps(t, 8);
  expect(t.takeException(), isNull);
  await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/sv-$n.png'));
}

/// content/speak/clips.tsv: the clip → its words
Map<String, String> clipList() {
  String un(String s) => s.startsWith('"') ? s.substring(1, s.length - 1).replaceAll('""', '"') : s;
  return {for (final ln in File('../content/speak/clips.tsv').readAsLinesSync().skip(1)) ln.split('\t').first: un(ln.split('\t').last)};
}

void main() {
  setUpAll(loadFonts);
  tearDown(() {
    VoicePack.debugClips = null;
    Native.callTest = null;
    hskkHubMode = 0;
    talkHubMode = 0;
  });

  test('every sentence of the speaking pages has its row in content/speak/clips.tsv, under the name the app asks for', () async {
    final rows = clipList();
    final want = <String, String>{};
    void add(String zh, [String who = '']) => want[VoicePack.lineClip(zh, who: who)] = zh;
    final sentences = <String, String>{
      for (final w in json.decode(File('../content/vocab.json').readAsStringSync()) as List) '${w['l']}:${w['h']}': '${w['z']}',
    };
    final bank = json.decode(File('assets/data/speak.json').readAsStringSync()) as Map;
    for (final lv in bank['L'] as List) {
      for (final k in const ['r', 'a', 's', 'q', 'p', 'g']) {
        for (final x in (lv as Map)[k] as List? ?? const []) {
          add('${x['zh'] ?? sentences['${x['w']}']}'.trim());
        }
      }
    }
    final bct = json.decode(File('../content/bct/bct.json').readAsStringSync()) as Map;
    for (final book in const ['a', 'b']) {
      for (final s in bct[book] as List) {
        if ((s as Map)['q'] != 1) add('${s['z']}'.trim());
      }
    }
    for (final x in talkVoiceLines()) {
      add(x.zh, x.who);
    }
    expect(want.length, greaterThan(1500));
    // BCT B: only the important ones are said, the others stay for the gap and order questions (Josh, 30 Dec 2026)
    final b = await BctBank.load(rootBundle);
    expect((b.of('a').length, b.saidOf('a').length, b.of('b').length, b.saidOf('b').length), (300, 300, 800, 300));
    expect({for (final e in want.entries) if (rows[e.key] != e.value) e.value}, isEmpty, reason: 'run make_speak_voice.py --list and make the pack again');
    expect(rows.keys.toSet().difference(want.keys.toSet()), isEmpty);
    final kotlin = RegExp(r'^[a-z0-9-]{1,40}$'); // VoicePack.kt plays only such names
    expect(rows.keys.every(kotlin.hasMatch), isTrue);
  });

  testWidgets('a sentence with a recording is played from it, else by the phone', (t) async {
    final asked = <(String, Object?)>[], said = <Object?>[];
    await boot(t, ui: '"light"', lang: 'id');
    app.ttsTest = true;
    Native.callTest = (m, a) async {
      if (m == 'voicePlay') asked.add(((a as Map)['name'] as String, a['speed']));
      if (m == 'speak') said.add(a);
      return m == 'voicePlay' ? true : null;
    };
    await t.runAsync(() => app.loadSpk());
    final it = app.spkBank!.of(1, 'r').first;
    VoicePack.debugClips = {VoicePack.lineClip(it.zh), VoicePack.lineClip('再见。', who: 'f')};
    await t.runAsync(() => speak(it.zh));
    expect(asked.single.$1, VoicePack.lineClip(it.zh));
    asked.clear();
    // a man's line has no recording here
    await t.runAsync(() => speak('再见。', who: 'm'));
    expect(asked, isEmpty);
    await t.runAsync(() => speak('再见。', who: 'f'));
    expect(asked.single.$1, VoicePack.lineClip('再见。', who: 'f'));

    // a task of HSKK, heard without a Mandarin voice on the phone
    asked.clear();
    VoicePack.debugClips = clipList().keys.toSet();
    await open(t, const Size(412, 892), 1, () => app.startHk(1, k: 'r'));
    await t.runAsync(() => Future.delayed(const Duration(milliseconds: 200)));
    await steps(t, 60);
    expect(asked, hasLength(1));
    expect(clipList(), contains(asked.single.$1));
    await close(t);
  });

  for (final (name, ui, size, scale) in [...looks, ('side', '"light"', const Size(892, 412), 1.0)]) {
    final lang = switch (name) { 'small' => 'vi', 'dark' => 'th', _ => 'id' };
    testWidgets('the openings of the speaking pages $name', (t) async {
      await boot(t, ui: ui, lang: lang);
      await t.runAsync(() async {
        await app.loadSpk();
        await app.ensureDailyTalk();
        await app.ensureBct();
      });
      void plain() {
        expect(find.byType(BigMic), findsNothing);
        expect(find.byType(GoBtn), findsOneWidget);
      }

      await open(t, size, scale, () => app.go('hskk'));
      plain();
      await snap(t, 'hskk-$name');
      for (final k in hkKinds(1)) {
        await t.ensureVisible(find.text(switch (k) { 'r' => app.t.hkSr, 'p' => app.t.hkSp, 'a' => app.t.hkSa, 'q' => app.t.hkSq, _ => app.t.hkSt }).last);
        await steps(t, 4);
        await t.tap(find.text(switch (k) { 'r' => app.t.hkSr, 'p' => app.t.hkSp, 'a' => app.t.hkSa, 'q' => app.t.hkSq, _ => app.t.hkSt }).last);
        await steps(t, 14);
        plain();
        expect(find.text(app.flat.kindHow(k)), findsOneWidget);
        // no sentence of the next task under the kinds
        final next = app.spkLog.peek(app.spkBank!.of(1, k))!;
        expect(find.textContaining(next.zh), findsNothing);
      }
      if (name == 'light') await snap(t, 'hskk-read-$name');
      for (final (mode, n) in [(1, 'shadow'), (2, 'talk')]) {
        hskkHubMode = mode;
        app.go('home');
        await steps(t, 14);
        app.go('hskk');
        await steps(t, 24);
        plain();
        await snap(t, '$n-$name');
      }
      app.setStudy('bct');
      for (final (mode, n) in [(0, 'client'), (1, 'bctshadow')]) {
        talkHubMode = mode;
        app.go('home');
        await steps(t, 14);
        app.go('talk');
        await steps(t, 24);
        plain();
        await snap(t, '$n-$name');
      }
      app.setStudy('hsk');
      await close(t);
    });
  }
}
