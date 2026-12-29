import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/backup.dart';
import 'package:xueci/app/chapter_test.dart';
import 'package:xueci/app/clock_mend.dart';
import 'package:xueci/app/laoshi.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/app/paper.dart';
import 'package:xueci/app/shadow.dart';
import 'package:xueci/app/syllabus.dart';
import 'package:xueci/app/talk/dialog.dart';
import 'package:xueci/app/talk/nlu.dart';
import 'package:xueci/data/progress_rows.dart';
import 'package:xueci/data/store.dart';
import 'package:xueci/data/word_moves.dart';
import 'package:xueci/engine/fsrs.dart' as fsrs;
import 'package:xueci/engine/learn.dart' show Ans;
import 'package:xueci/engine/model.dart';

import 'screens_test.dart' show bootApp;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() => Native.callTest = null);

  test('validLogRow rejects out-of-range grades and LogE/fsrs clamp cleanly', () {
    expect(validLogRow([1000, '1:你', 'm', 0, 500]), isFalse);
    expect(validLogRow([1000, '1:你', 'm', 5, 500]), isFalse);
    expect(validLogRow([1000, '1:你', 'm', 1, 500]), isTrue);
    expect(validLogRow([1000, '1:你', 'm', 4, 500]), isTrue);

    final low = LogE.fromJson([1000, '1:你', 'm', 0, 500])!;
    final high = LogE.fromJson([1000, '1:你', 'm', 99, 500])!;
    expect(low.g, 1);
    expect(high.g, 4);

    final st0 = fsrs.step(fsrs.w0, null, 0, 1000, 0);
    final st9 = fsrs.step(fsrs.w0, null, 9, 1000, 0);
    expect(st0[1].isFinite, isTrue);
    expect(st9[1].isFinite, isTrue);
  });

  test('TalkNlu.readPct and TalkDialog handle fractional discounts rounding to 0%', () {
    expect(TalkNlu.readPct('我们给您打9.96折'), isNull);
    expect(TalkNlu.readPct('我们可以便宜0.4%'), isNull);
    expect(TalkNlu.readPct('打9.5折'), 5);
    expect(TalkNlu.readPct('便宜5%'), 5);

    final dlg = TalkDialog(lateDelivery, seed: 1);
    dlg.open();
    const msg = '我们给您打9.96折';
    final res = dlg.reply(msg, TalkNlu().parse([msg]));
    expect(res.zh, isNotEmpty);
  });

  Uint8List huhu2(Map<String, Object?> payload) {
    final raw = ZLibCodec(raw: true).encode(utf8.encode(jsonEncode(payload)));
    return Uint8List.fromList([0x48, 0x55, 0x48, 0x55, 0x32, 0x0A, ...raw]);
  }

  test('stripped-gate backup clamps r/lv/m and never crashes Laoshi or widget sync', () async {
    await bootApp({});
    final a = app;
    final payload = {
      'app': 'xueci',
      'v': 3,
      'w25': 1,
      'at': a.nowMs(),
      'stats': <String, Object?>{},
      'lvl': {
        'r': 9,
        'lv': 8,
        'm': 6,
        'src': 'bt',
        'at': a.lm.now(),
        'gate': 1,
        'gs': 1,
        'hist': [
          [7, a.lm.now() - 10, 'bt'],
        ],
      },
    };
    final parsed = await readBackupBytes(a, huhu2(payload));
    expect(parsed, isNotNull);
    expect(await applyRestore(a, parsed!, mode: RestoreMode.replace, saveUndo: false), isTrue);
    expect(a.band, isFalse);
    expect(a.lm.realm(), lessThanOrEqualTo(7));
    expect(() => LaoshiEngine.compute(a), returnsNormally);
    expect(() => a.syncWidget('today'), returnsNormally);
  });

  test('tiny restored placement SD clamps >= 0.15 so testP and stage never produce NaN', () async {
    await bootApp({});
    final a = app;
    a.lm.restoreLevel({
      'lv': 3,
      'r': 3,
      'src': 'test',
      'at': a.lm.now(),
      'th': [3.55, 1e-6],
      'pt': [a.lm.now()],
    });
    final p = a.lm.testP(3);
    expect(p, isNotNull);
    expect(p!.every((x) => x.isFinite), isTrue);
    final st = a.lm.stage(3);
    expect(st, isNotNull);
    expect(st!.need, greaterThanOrEqualTo(0));
  });

  test('unreadable _resettable file is set aside on Store.open without locking persistence', () async {
    final dir = await Directory.systemTemp.createTemp('xueci_store_test_');
    addTearDown(() => dir.delete(recursive: true));
    File('${dir.path}/xc_bk.json').writeAsBytesSync([0xFF, 0xFE, 0x00, 0x80]);
    final store = Store(FileBackend(dir));
    store.open();
    expect(store.canPersist, isTrue);
    expect(store.hasProtectedFiles, isFalse);
    store.set('xc_bk', 12345);
    expect(await store.persist(), isTrue);
  });

  test('mendClock mends all kept future date fields including m.k, lq rested l, lh, xc_bk, xc_rw, xc_lvl, xc_w, xc_fit', () async {
    Native.off = true;
    const right = 400 * 1440;
    final a = app = await App.boot(
      backend: MemoryBackend({'xc_onb': '1'}),
      clock: () => right,
      tzOffset: 0,
      sysLang: 'id',
    );
    final now = a.lm.now();
    final today = a.lm.today();
    final farMin = now + 400 * 1440;
    final farDay = today + 400;

    final w = a.lm.data.first;
    a.lm.mem[w.id] = Mem(w: [5.0, 12.0, now.toDouble()], i: now, k: farMin);
    a.note['lq'] = {
      'rested-1': {'d': 1 << 30, 'n': 3, 'l': farDay, 'x': 'ok', 'i': {'k': 'm', 'ch': 'h1-01'}},
    };
    a.note['lh'] = {
      'cp': {'k': 'recovery', 't': '', 's': farDay, 'e': farDay + 2},
      'no': {'tone': farDay},
      'nob': {'tone': farDay},
      'ok': {'initial': farDay},
      'okb': {'initial': farDay},
      'snz': {'scroll1': farDay},
    };
    a.saveNote();
    a.store.set('xc_bk', a.nowMs() + 400 * 86400000);
    a.store.set('xc_fit', {'at': farMin, 'n': 10});
    a.store.set('xc_w', {'at': farMin, 'w': fsrs.w0});
    a.rw.j['f'] = [
      [2, farMin],
    ];
    a.rw.save();
    a.lm.lvInfo = {
      'lv': 2,
      'r': 2,
      'src': 'bt',
      'at': now,
      'stab': farMin,
      'pt': [farMin],
    };
    a.store.set('xc_lvl', a.lm.lvInfo);

    expect(mendClock(a), isTrue);
    expect(a.lm.mem[w.id]!.k, now);
    expect((a.note['lq'] as Map)['rested-1']['d'], 1 << 30);
    expect((a.note['lq'] as Map)['rested-1']['l'], today);
    final lh = a.note['lh'] as Map;
    expect(lh.containsKey('cp'), isFalse);
    expect((lh['no'] as Map), isEmpty);
    expect((lh['snz'] as Map), isEmpty);
    expect((a.store.get('xc_bk', 0) as num), lessThanOrEqualTo(a.nowMs() + 60000));
    expect((a.store.get('xc_fit', {}) as Map)['at'], now);
    expect((a.store.get('xc_w', {}) as Map)['at'], now);
    expect((a.rw.j['f'] as List).first[1], now);
    expect(a.lm.lvInfo!['stab'], now);
    expect((a.lm.lvInfo!['pt'] as List).first, now);

    // Also verify xc_fit alone makes mendClock return true
    a.store.set('xc_fit', {'at': farMin, 'n': 10});
    expect(mendClock(a), isTrue);
  });

  test('SkipTest.pass records missed unseen HSK words into FSRS memory', () async {
    await bootApp({});
    final a = app;
    final ch = SyllabusEngine.chaptersFor(a, 1).first;
    final missedW = ch.words.first;
    final rightW = ch.words[1];
    final asked = [
      SkipQuestion(
        kind: SkipKind.meaning,
        prompt: missedW.h,
        options: [missedW.m['en'] ?? 'a'],
        answer: 0,
        han: missedW.h,
        mean: missedW.m['en'] ?? 'a',
        word: missedW,
      ),
      SkipQuestion(
        kind: SkipKind.meaning,
        prompt: rightW.h,
        options: [rightW.m['en'] ?? 'b'],
        answer: 0,
        han: rightW.h,
        mean: rightW.m['en'] ?? 'b',
        word: rightW,
      ),
    ];
    expect(a.lm.mem.containsKey(missedW.id), isFalse);
    SkipTest.chapter(ch).pass(a, asked, [asked.first]);
    expect(a.lm.mem.containsKey(missedW.id), isTrue);
  });

  test('Smart Merge preserves local WrapBook seen, RewardBook pending, and legacy/stab lvl', () async {
    await bootApp({});
    final a = app;
    a.wraps.j = {'w': {'10': {'d': 2, 'm': 10, 'a': 20, 'ok': 18, 'nw': 5, 'so': 2}}, 'seen': 10};
    a.wraps.save();
    a.rw.j = {'v': 1, 'g': {'first': a.lm.now()}, 'p': ['first']};
    a.rw.save();
    a.lm.lvInfo = {'lv': 6, 'm': 6, 'src': 'test', 'at': a.lm.now()};
    a.store.set('xc_lvl', a.lm.lvInfo);

    final inc = {
      'app': 'xueci',
      'v': 3,
      'w25': 1,
      'at': a.nowMs(),
      'stats': <String, Object?>{},
      'wrap': {'w': {'17': {'d': 3, 'm': 15, 'a': 30, 'ok': 28, 'nw': 6, 'so': 4}}},
      'rw': {'v': 1, 'g': {'first': a.lm.now()}},
      'lvl': {'lv': 2, 'r': 2, 'src': 'bt', 'at': a.lm.now(), 'stab': a.lm.now() - 5},
    };
    final parsed = await readBackupBytes(a, huhu2(inc));
    expect(parsed, isNotNull);
    expect(await applyRestore(a, parsed!, mode: RestoreMode.merge, saveUndo: false), isTrue);

    expect(a.wraps.j['seen'], 10);
    expect(a.rw.pending, contains('first'));
    expect(a.lm.realm(), 7);
    expect(a.lm.lvInfo!['stab'], isNotNull);
  });

  test('LaoshiEngine BCT mode isolates forensic accuracy and reviewCount from HSK logs', () async {
    await bootApp({});
    final a = app;
    await a.ensureBct();
    a.setStudy('bct');
    final hskWord = a.lm.data.first;
    for (var i = 0; i < 12; i++) {
      a.lm.answer(hskWord, Ans('m', false, ms: 2000));
    }
    final bctWords = a.lm.bct!.wordsOf('a').take(10).toList();
    for (final w in bctWords) {
      a.bprog.answer(w.h, true);
    }
    final snap = LaoshiEngine.compute(a);
    expect(snap.bct, isTrue);
    expect(snap.fsrsReviewCount, 10);
    expect(snap.forensic.kind, ForensicKind.quadSharp);
    expect(snap.peakHour, isNull);
  });

  test('empty mock/paper never passes with 0/0', () {
    const ps = PaperScore([], 0, 0);
    expect(ps.pass, isFalse);
  });

  test('malformed ShadowMarks/remapEar entries do not throw', () async {
    await bootApp({});
    final a = app;
    a.note[ShadowMarks.key] = {'t1': ['bad', null, 'x']};
    expect(() => ShadowMarks.finished(a, 't1', 90), returnsNormally);

    final remapped = remapEar(
      {'p': {'oldA|x': [1, 3], 'oldB|x': [2, 3]}},
      {'oldA': 'same', 'oldB': 'same'},
    );
    expect(remapped, isNotNull);
    expect((remapped!['p'] as Map)['same|x'], [1, 2, 3]);
  });

  test('i18n lsRec and lsRecording are distinct across all 4 languages', () async {
    await bootApp({});
    final a = app;
    for (final lang in const ['id', 'en', 'th', 'vi']) {
      await a.setLang(lang, silent: true);
      expect(a.t.lsRec, isNotEmpty);
      expect(a.t.lsRecording, isNotEmpty);
      expect(a.t.lsRec, isNot(equals(a.t.lsRecording)), reason: 'lang $lang');
    }
  });

  test('DriveSyncController.syncNow aborts cleanly when disconnect() runs mid-download', () async {
    await bootApp({});
    final a = app;
    final dlCompleter = Completer<Map<String, Object?>?>();
    Native.callTest = (m, args) async {
      if (m == 'driveStatus') return {'connected': true, 'email': 'u@example.com'};
      if (m == 'driveDownload') return dlCompleter.future;
      if (m == 'driveSignOut') return null;
      return null;
    };
    await a.driveSync.refreshStatus();
    expect(a.driveSync.state.connected, isTrue);
    final syncFut = a.driveSync.syncNow(a, manual: true);
    await Future<void>.delayed(Duration.zero);
    await a.driveSync.disconnect();
    dlCompleter.complete({'bytes': null});
    expect(await syncFut, isFalse);
    expect(a.driveSync.state.connected, isFalse);
    expect(a.driveSync.state.errorCode, isNull);
  });

  test('rapid back-to-back App.setLang calls settle on the last requested language', () async {
    await bootApp({}, lang: 'id');
    final a = app;
    final results = await Future.wait([
      a.setLang('th', silent: true),
      a.setLang('vi', silent: true),
      a.setLang('en', silent: true),
    ]);
    expect(a.lang, 'en');
    expect(a.langPref, 'en');
    expect(results, [false, false, true]);
  });
}
