// End-to-end simulation & stress suite (v2.1.0):
// 1. Multi-language user journey: Home -> HSK/BCT toggle -> Syllabus -> HSKK -> Exam -> Laoshi -> Soul -> List.
// 2. Layout & overflow stress sweep across small phone (360x640), portrait (412x892), landscape (780x360),
//    and 1.6x text scale on all primary screens.
// 3. Binary backup (HUHU2) round-trip, Smart Merge idempotency, and corrupted payload resilience.
// 4. VoicePack fallback/gender/variant/speed-clamp edge cases and BCT TalkNlu cold-start rules-only edge cases.
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/backup.dart';
import 'package:xueci/app/talk/nlu.dart';
import 'package:xueci/app/voice_pack.dart';
import 'package:xueci/engine/learn.dart' show Ans;
import 'package:xueci/ui/glass.dart';
import 'package:xueci/ui/shell.dart';

import 'screens_test.dart' show bootApp, loadFonts, sample;

void main() {
  setUpAll(() async {
    noBlur = true;
    await loadFonts();
  });

  tearDown(() {
    VoicePack.debugClips = null;
    VoicePack.gender = () => '';
    VoicePack.rate = () => 1;
  });

  testWidgets('E2E journey: boot -> switch worlds -> visit all tabs -> widget payload updates cleanly', (t) async {
    await t.runAsync(() async {
      await bootApp({...sample(), 'hsk16_theme': '"light"', 'xc_onb': '1'}, lang: 'id');
      await app.loadSpk();
      await app.ensureBct();
    });
    t.view.physicalSize = const Size(412, 892) * 2.0;
    t.view.devicePixelRatio = 2.0;
    addTearDown(t.view.reset);

    app.go('home');
    await t.pumpWidget(const XueCiApp());
    await t.pump(const Duration(milliseconds: 700));
    expect(t.takeException(), isNull);

    // Record a fresh answer and verify progress + Android widget payload stay coherent
    final w = app.by(1).first;
    app.lm.answer(w, Ans('m', true, ms: 1600));
    app.changed();
    await t.pump(const Duration(milliseconds: 200));
    final wp = app.wordsPayload();
    expect(wp['w'], isA<List>());
    expect((wp['w'] as List), isNotEmpty);

    // Navigate across every primary tab & hub screen in both HSK and BCT worlds
    for (final screen in const ['syllabus', 'hskk', 'exam', 'laoshi', 'soul', 'stats', 'list', 'ear', 'grammar']) {
      app.go(screen);
      await t.pump(const Duration(milliseconds: 500));
      expect(t.takeException(), isNull, reason: 'No exception when navigating to $screen');
    }

    // Switch to BCT world, verify Home & Talk/Exam, then return to HSK Home
    app.setStudy('bct');
    app.go('home');
    await t.pump(const Duration(milliseconds: 500));
    expect(t.takeException(), isNull);
    app.go('exam');
    await t.pump(const Duration(milliseconds: 400));
    expect(t.takeException(), isNull);
    app.setStudy('hsk');
    app.go('home');
    await t.pump(const Duration(milliseconds: 400));
    expect(t.takeException(), isNull);

    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 8));
  });

  testWidgets('Stress sweep: small phone (360x640) at 1.6x text scale across 4 languages without overflow', (t) async {
    for (final lang in const ['id', 'en', 'th', 'vi']) {
      await t.runAsync(() async {
        await bootApp({...sample(), 'hsk16_theme': '"light"', 'xc_onb': '1'}, lang: lang);
        await app.loadSpk();
      });
      t.view.physicalSize = const Size(360, 640) * 2.0;
      t.view.devicePixelRatio = 2.0;
      t.platformDispatcher.textScaleFactorTestValue = 1.6;

      app.go('home');
      await t.pumpWidget(const XueCiApp());
      await t.pump(const Duration(milliseconds: 600));
      expect(t.takeException(), isNull, reason: 'home 360x640 1.6x ($lang) must not overflow');

      for (final screen in const ['exam', 'hskk', 'laoshi', 'soul']) {
        app.go(screen);
        await t.pump(const Duration(milliseconds: 500));
        expect(t.takeException(), isNull, reason: '$screen 360x640 1.6x ($lang) must not overflow');
      }

      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 8));
      t.view.reset();
      t.platformDispatcher.clearTextScaleFactorTestValue();
    }
  });

  test('Backup & Smart Merge stress: HUHU2 round-trip is lossless, idempotent, and rejects corrupt bytes', () async {
    await bootApp({...sample(), 'xc_onb': '1'}, lang: 'id');
    // Answer 15 words across levels and stamp lesson/speaking state
    for (final w in app.by(1).take(10)) {
      app.lm.answer(w, Ans('m', true, ms: 1200));
      app.lm.answer(w, Ans('s', true, ms: 1400));
    }
    for (final w in app.by(2).take(5)) {
      app.lm.answer(w, Ans('f', false, ms: 2100));
    }
    final memCountBefore = app.lm.mem.length;
    final logCountBefore = app.lm.allLog().length;
    expect(memCountBefore, greaterThanOrEqualTo(15));

    final bytes = makeBackupBytes(app);
    expect(bytes.length, greaterThan(64));

    // Corrupted/truncated payloads are safely rejected
    final truncated = Uint8List.sublistView(bytes, 0, 12);
    expect(await readBackupBytes(app, truncated), isNull);
    expect(await readBackupBytes(app, Uint8List.fromList([0, 1, 2, 3, 4, 5])), isNull);

    // Restore into a clean app instance (replace)
    await bootApp({'xc_onb': '1'}, lang: 'id');
    expect(app.lm.mem.length, 0);
    final parsed = await readBackupBytes(app, bytes);
    expect(parsed, isNotNull);
    final ok = await applyRestore(app, parsed!, mode: RestoreMode.replace, saveUndo: false);
    expect(ok, isTrue);
    expect(app.lm.mem.length, memCountBefore);
    expect(app.lm.allLog().length, logCountBefore);

    // Re-applying Smart Merge on identical backup is strictly idempotent (no duplicated logs)
    final parsed2 = await readBackupBytes(app, bytes);
    expect(parsed2, isNotNull);
    final okMerge = await applyRestore(app, parsed2!, mode: RestoreMode.merge, saveUndo: false);
    expect(okMerge, isTrue);
    expect(app.lm.mem.length, memCountBefore);
    expect(app.lm.allLog().length, logCountBefore);
  });

  test('VoicePack edge cases: missing pack fallback, gender/variant resolution, and speed clamp', () async {
    VoicePack.debugClips = const {};
    expect(await VoicePack.instance.play('h1-01', 0), isFalse);
    expect(await VoicePack.instance.playClip(''), isFalse);

    // Shadow clip formatting & gender/variant resolution
    expect(VoicePack.shadowClip('sh1-01', 3), 'sh1-01-03');
    VoicePack.debugClips = const {
      'sh1-01-03',
      'h3-04-1-zh-f',
      'h3-04-1-zh-m',
      'h1-02-0-zh-2',
      'h1-02-0-zh',
    };
    expect(VoicePack.instance.clipFor('sh1-01', 3), 'sh1-01-03');
    expect(VoicePack.instance.clipFor('sh1-01', 3, part: 'ex'), isNull);

    VoicePack.gender = () => 'f';
    expect(VoicePack.instance.clipFor('h3-04', 1), 'h3-04-1-zh-f');
    VoicePack.gender = () => 'm';
    expect(VoicePack.instance.clipFor('h3-04', 1), 'h3-04-1-zh-m');
    expect(VoicePack.instance.clipFor('h1-02', 0, variant: 2), 'h1-02-0-zh-2');
    expect(VoicePack.instance.clipFor('h1-02', 0, variant: 9), 'h1-02-0-zh');

    // Speed clamping prevents out-of-range playback params
    VoicePack.rate = () => 0.2;
    expect(VoicePack.speed(slow: true), 0.6);
    VoicePack.rate = () => 3.0;
    expect(VoicePack.speed(slow: false), 1.25);
  });

  test('BCT TalkNlu cold-start edge cases: rules-only mode handles empty, punctuation, and real Mandarin', () {
    final nlu = TalkNlu(model: null); // simulates slow phone before talk_model.json finishes loading
    expect(nlu.parse(const []), isEmpty);
    expect(nlu.parse(const ['']), isEmpty);
    expect(nlu.parse(const ['。。。？！   ']), isEmpty);

    // Common business confirmation/discount/schedule lines parse cleanly without throwing
    final confirm = nlu.parse(const ['好的，没问题，我们明天下午三点见。']);
    expect(confirm, isA<List<Frame>>());
    final reject = nlu.parse(const ['不好意思，这个价格太贵了，不能再便宜一点吗？']);
    expect(reject, isA<List<Frame>>());
    expect(nlu.honestyLog, isA<List>());
  });
}
