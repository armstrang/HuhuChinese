// The HSK 2025 word changes (QA final retest of 4574b1c, F1): progress learned on an id whose meaning changed moves
// to the id that now carries that meaning, or starts again; old backups and Drive copies from v2.0.7 follow on
// restore, and this phone's own new-meaning progress is never touched.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/backup.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/data/store.dart';
import 'package:xueci/data/pinyin.dart' show tone;
import 'package:xueci/data/word_moves.dart';
import 'package:xueci/engine/fsrs.dart' as fsrs;
import 'package:xueci/engine/js.dart';
import 'package:xueci/engine/model.dart';

final clockMin = jsRound((DateTime.utc(2026, 12, 16, 9).millisecondsSinceEpoch - fsrs.epochMs) / 6e4);

Future<App> boot(Map<String, String> saved) async {
  Native.off = true;
  return App.boot(backend: MemoryBackend(Map.of(saved)), random: LcgRandom(3), clock: () => clockMin, tzOffset: -420, sysLang: 'en');
}

/// a `.huhulingo` file holding this JSON text, as backup.dart writes it
Uint8List huhu(String jsonText) =>
    Uint8List.fromList([...utf8.encode('HUHU2\n'), ...ZLibCodec(raw: true).encode(utf8.encode(jsonText))]);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the lists: every moved and cleared id is a word of the HSK 2025 list, and every move keeps its hanzi', () async {
    final a = await boot({});
    for (final e in wordMoves2025.entries) {
      expect(a.vocab.idx.containsKey(e.key), isTrue, reason: e.key);
      expect(a.vocab.idx.containsKey(e.value), isTrue, reason: e.value);
      expect(e.key.split(':')[1], e.value.split(':')[1]);
    }
    // 4:背 is bēi (carry) now, 5:背 bèi (memorize): the meaning learned before
    expect(a.vocab.idx['4:背']!.p, 'bēi');
    expect(a.vocab.idx['5:背']!.p, 'bèi');
    // the cleared ids that are open before the gate are words; the rest live in the sealed band
    for (final id in wordResets2025.where((id) => int.parse(id.split(':')[0]) <= 6)) {
      expect(a.vocab.idx.containsKey(id), isTrue, reason: id);
    }
  });

  test('remap helpers: rows move or go, log rows keep their place, ear pairs keep their order', () {
    final moves = movesFor([
      {'4:背': 1},
    ]);
    expect(moves, wordMoves2025);
    expect(movesFor([
      {'4:背': 1, '5:背': 1},
    ]).containsKey('4:背'), isFalse); // data that already follows the new ids
    expect(remapRows({'4:背': [3, 1, 8], '6:盛': [2, 0, 5], '1:爱': [1, 0, 1]}, moves), {'5:背': [3, 1, 8], '1:爱': [1, 0, 1]});
    expect(remapRows({'1:爱': [1, 0, 1]}, moves), isNull);
    final log = remapLog([
      [100, '4:背', 'm', 3, 20, 0, 0],
      [110, '6:盛', 'l', 1, 20, '4:背', 0],
      [120, '1:爱', 'm', 3, 20, 0, 0],
    ], moves)!;
    expect(log.map((r) => (r as List)[1]), ['5:背', '6:盛~', '1:爱']);
    expect((log[1] as List)[5], '5:背');
    expect(remapLog([
      [120, '1:爱', 'm', 3, 20, 0, 0],
    ], moves), isNull);
    final ear = remapEar({
      'p': {'4:背|4:杯': 2, '6:盛|6:剩': 1},
      'w': {'4:北|4:背': 3},
    }, moves)!;
    // 5:背 sorts after 4:杯, so the key turns round, as EarPair.keyOf would build it
    expect(ear['p'], {'4:杯|5:背': 2});
    expect(ear['w'], {'4:北|5:背': 3});
  });

  test('this phone: schema 4 moves 4:背 to 5:背 and clears 6:盛 once, keeping practice days', () async {
    final be = MemoryBackend({
      'xc_schema': '3',
      'xc_mem': jsJson({
        '4:背': {'w': [5, 20, 100]},
        '6:盛': {'w': [5, 9, 110]},
        '1:爱': {'w': [5, 3, 90]},
      }),
      'mm_stats': jsJson({'4:背': [3, 1, 8], '6:盛': [2, 0, 5], '1:爱': [1, 0, 1]}),
      'xc_log': jsJson([
        [100, '4:背', 'm', 3, 20, 0, 0],
        [110, '6:盛', 'm', 3, 20, 0, 0],
      ]),
      'xc_ear': jsJson({
        'p': {'4:背|4:杯': 2},
      }),
      'xc_note': jsJson({'nav14': 1}),
    });
    final s = Store(be)..open();
    s.migrate({'4:背', '5:背', '6:盛', '1:爱'});
    expect(s.get('xc_schema', 0), 4);
    final mem = s.get('xc_mem', {}) as Map;
    expect(mem.keys.toSet(), {'5:背', '1:爱'});
    expect((mem['5:背'] as Map)['w'], [5, 20, 100]);
    expect((s.get('mm_stats', {}) as Map).keys.toSet(), {'5:背', '1:爱'});
    final log = s.get('xc_log', []) as List;
    expect(log.map((r) => (r as List)[1]), ['5:背', '6:盛~']);
    expect((s.get('xc_ear', {}) as Map)['p'], {'4:杯|5:背': 2});
    final note = s.get('xc_note', {}) as Map;
    expect(note['w25'], 1);
    expect(note['nav14'], 1);

    // learning goes on with the new meanings; a damaged schema (version falls back to 2) never runs the step again
    final mem2 = Map<String, dynamic>.from(mem)..['6:盛'] = {'w': [5, 4, 200]};
    s.put('xc_mem', jsJson(mem2));
    s.put('xc_schema', null);
    expect(s.version(), 2);
    s.migrate({'4:背', '5:背', '6:盛', '1:爱'});
    expect((s.get('xc_mem', {}) as Map).containsKey('6:盛'), isTrue);
    expect(s.get('xc_schema', 0), 4);
  });

  test('a store without those words is not decoded or changed; an empty store gets no key', () {
    final st = jsJson({'1:爱': [1, 0, 1]});
    final s = Store(MemoryBackend({'xc_schema': '3', 'mm_stats': st}))..open();
    s.migrate({'1:爱'});
    expect(s.raw('mm_stats'), st);
    expect((s.get('xc_note', {}) as Map)['w25'], 1);
    final e = Store(MemoryBackend({}))..open();
    e.migrate({'1:爱'});
    expect(e.raw('xc_note'), isNull);
  });

  test('a phone that learned 4:背 as bēi keeps it; an old backup or v2.0.7 Drive copy brings bèi to 5:背', () async {
    await clearUndoSnapshot();
    // the old phone (v2.0.7): 4:背 learned as "memorize", 6:盛 as chéng, an answer log
    final old = await boot({});
    app = old;
    old.lm.replace({
      '4:背': Mem(w: [5.0, 30.0, 300.0], i: 100),
      '6:盛': Mem(w: [5.0, 9.0, 280.0], i: 120),
    });
    old.lm.stats = {'4:背': [6, 1, 12], '6:盛': [2, 0, 6]};
    old.lm.saveStats();
    old.lm.restoreLogs([LogE(300, '4:背', 'm', 3, 20, null, 0), LogE(280, '6:盛', 'm', 3, 20, null, 0)]);
    final o = json.decode(debugPayloadJson(old)) as Map<String, dynamic>;
    o.remove('w25');
    o['syv'] = 3; // as v2.0.7 writes it
    final oldBytes = huhu(jsJson(o));

    // this phone, already on the new list: 4:背 learned as bēi (carry)
    final dev = await boot({});
    app = dev;
    dev.lm.replace({'4:背': Mem(w: [5.0, 4.0, 200.0], i: 150)});
    dev.lm.stats = {'4:背': [1, 0, 3]};
    dev.lm.saveStats();
    final b = (await readBackupBytes(dev, oldBytes))!;
    expect(b.mem!.keys.toSet(), {'5:背'});
    expect(b.stats.keys.toSet(), {'5:背'});
    expect(await applyRestore(dev, b, mode: RestoreMode.merge, saveUndo: false), isTrue);
    expect(dev.lm.mem['4:背']!.w[1], 4.0); // its own bēi
    expect(dev.lm.mem['5:背']!.w[1], 30.0); // the old phone's bèi
    expect(dev.lm.mem.containsKey('6:盛'), isFalse);
    final ids = dev.lm.allLog().map((e) => e.id).toSet();
    expect(ids, containsAll(['5:背', '6:盛~']));
    expect(ids.contains('4:背'), isFalse);
    // the old phone's day with only 6:盛 answers still counts
    expect(dev.lm.allLog().length, 2);

    // a backup this version made (w25) is read as it is: its 4:背 stays bēi
    final again = (await readBackupBytes(dev, makeBackupBytes(dev, includeLogs: true)))!;
    expect(again.mem!['4:背']!.w[1], 4.0);
    expect(again.mem!['5:背']!.w[1], 30.0);
  });

  test('嗯 ǹg: typed as ng4, ǹg or with a combining grave is right; ng2 is a wrong tone (QA final F2)', () async {
    final a = await boot({});
    final d = a.vocab.idx['4:嗯']!;
    expect(d.s, ['ǹg']);
    expect(tone('ǹg'), 4);
    expect((tone('ńg'), tone('ňg'), tone('ḿ')), (2, 3, 2));
    for (final typed in ['ng4', 'ǹg', 'n\u0300g', 'NG4']) {
      expect(a.lm.pyCheck(d, typed).ok, isTrue, reason: typed);
    }
    expect(a.lm.pyCheck(d, 'ng2').ok, isFalse);
    expect(a.lm.pyCheck(d, 'ńg').ok, isFalse);
  });
}
