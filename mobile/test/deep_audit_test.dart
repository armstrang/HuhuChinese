import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/app/me.dart';
import 'package:xueci/app/backup.dart';
import 'package:xueci/app/drive_sync.dart';
import 'package:xueci/app/talk/dialog.dart';
import 'package:xueci/app/talk/nlu.dart';
import 'package:xueci/app/talk/recognition.dart';
import 'package:xueci/app/talk/practice.dart';
import 'package:xueci/data/store.dart';
import 'package:xueci/engine/learn.dart' show Ans;
import 'package:flutter/foundation.dart' show debugPrint;

Future<App> boot([KvBackend? backend]) async => App.boot(backend: backend ?? MemoryBackend(), sysLang: 'id');
void connect(App a) => a.driveSync.debugState(const DriveSyncStatus(available: true, connected: true));
Uint8List payload(Map<String, dynamic> extra) => Uint8List.fromList([
  ...utf8.encode('HUHU2\n'),
  ...ZLibCodec(raw: true).encode(utf8.encode(jsonEncode({'app': 'xueci', 'v': 3, 'stats': {}, ...extra}))),
]);
Restore sample([int n = 3]) => Restore(
  stats: {},
  hasGoal: false,
  at: 1,
  me: const Me(g: 'f', country: 'th', name: '明月').toJson(),
  bct: {
    '公司': [3, 2, 10, n, n],
  },
);

class Barrier extends MemoryBackend {
  bool pause = false;
  final entered = Completer<void>(), release = Completer<void>();
  @override
  bool get prefersAsync => true;
  @override
  Future<void> writeAsync(Map<String, String?> changes) async {
    if (pause) {
      pause = false;
      entered.complete();
      await release.future;
      throw const FileSystemException('Simulated failed disk write');
    }
    write(changes);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  setUp(() {
    Native.off = true;
    dir = Directory.systemTemp.createTempSync('xc_audit_');
  });
  tearDown(() async {
    Native.callTest = null;
    await clearUndoSnapshot();
    dir.deleteSync(recursive: true);
  });
  test('A1 one bad row among valid BCT entries survives the next save', () async {
    final f = File('${dir.path}/xc_bct.json')..writeAsStringSync('{"公司":[3,2,10,3],"订单":[3,2,10,2,2]}');
    final a = await boot(FileBackend(dir));
    expect(a.bprog.n('订单'), 2);
    a.bprog.answer('发票', true);
    a.store.flush();
    final disk = jsonDecode(f.readAsStringSync()) as Map;
    debugPrint('A1 protected=${a.store.hasProtectedFiles} saved=${disk.keys}');
    expect(disk.containsKey('公司') || dir.listSync().any((f) => f.path.endsWith('.damaged')), true);
  });
  test('A2 Drive must reject a backup with one malformed progress row', () async {
    final a = await boot();
    connect(a);
    Uint8List? sent;
    Native.callTest = (m, v) async {
      if (m == 'driveDownload') {
        return {
          'bytes': payload({
            'bct': {
              '公司': [3, 2, 10, 3],
              '订单': [3, 2, 10, 2, 2],
            },
          }),
        };
      }
      if (m == 'driveUpload') {
        sent = v as Uint8List;
        return {'ok': true};
      }
      return null;
    };
    final ok = await a.driveSync.syncNow(a);
    final out = sent == null ? null : await readBackupBytes(a, sent!);
    debugPrint('A2 sync=$ok uploaded=${sent != null} output=${out?.bct}');
    a.driveSync.dispose();
    expect(ok, false);
    expect(sent, isNull);
  });
  test('A3 Undo must restore absence of profile after importing the first one', () async {
    final disk = FileBackend(dir);
    final a = await boot(disk);
    expect(Me.of(a), isNull);
    expect(await applyRestore(a, sample()), true);
    expect(Me.of(a)?.name, '明月');
    expect(await restoreUndoSnapshot(a), true);
    a.store.flush();
    final b = await boot(FileBackend(dir));
    b.store.flush();
    debugPrint('A3 after restart profile=${Me.of(b)?.name}, company=${b.bprog.n("公司")}, undo=${await hasUndoSnapshot()}');
    expect(Me.of(b), isNull);
  });
  test('A4 confirmed modern backup repairs damaged notes', () async {
    final file = File('${dir.path}/xc_note.json')..writeAsStringSync('{"me":');
    final a = await boot(FileBackend(dir));
    final valid = await readBackupBytes(a, makeBackupBytes(await boot()));
    expect(valid, isNotNull);
    final result = await applyRestore(a, valid!, confirmedFileImport: true);
    debugPrint('A4 protected=${a.store.info()} canRestore=$result original=${file.readAsStringSync()}');
    a.store.flush();
    expect(result, true);
    expect(a.store.canPersist, true);
    expect(dir.listSync().whereType<File>().singleWhere((f) => f.path.endsWith('.damaged')).readAsStringSync(), '{"me":');
  });
  test('A5 a second persistence confirmation waits for the same failed write', () async {
    final disk = Barrier();
    final s = Store(disk)..open();
    disk.pause = true;
    s.set('xc_bct', {
      '公司': [3, 2, 10, 3, 3],
    });
    final one = s.persist();
    bool? second;
    final two = s.persist().then((value) => second = value);
    await disk.entered.future;
    await Future<void>.delayed(Duration.zero);
    final early = second;
    final exists = disk.box.containsKey('xc_bct');
    disk.release.complete();
    final first = await one;
    await two;
    s.flush();
    debugPrint('A5 secondBeforeWrite=$early onDisk=$exists first=$first second=$second');
    expect(early, isNull);
    expect(first, false);
    expect(second, false);
  });
  test('A6 a failed automatic merge keeps an answer made during disk I/O', () async {
    final disk = Barrier();
    final a = await boot(disk);
    a.bprog.answer('订单', true);
    a.store.flush();
    connect(a);
    Native.callTest = (m, v) async => m == 'driveDownload'
        ? {
            'bytes': payload({
              'bct': {
                '公司': [3, 2, 10, 3, 3],
              },
            }),
          }
        : null;
    disk.pause = true;
    final sync = a.driveSync.syncNow(a);
    await disk.entered.future;
    a.bprog.answer('发票', true);
    expect(a.bprog.n('发票'), 1);
    disk.release.complete();
    final ok = await sync;
    a.store.flush();
    final b = await boot(MemoryBackend(Map.of(disk.box)));
    debugPrint('A6 sync=$ok old=${b.bprog.n("订单")} new=${b.bprog.n("发票")} remote=${b.bprog.n("公司")}');
    a.driveSync.dispose();
    expect(ok, false);
    expect(b.bprog.n('公司'), 0);
    expect(b.bprog.n('订单'), 1);
    expect(b.bprog.n('发票'), 1);
  });
  test('A7 the last valid undo survives a failed import', () async {
    final disk = Barrier();
    final a = await boot(disk);
    expect(await applyRestore(a, sample()), true);
    expect(a.bprog.n('公司'), 3);
    disk.pause = true;
    final restore = applyRestore(a, sample(8));
    await disk.entered.future;
    disk.release.complete();
    expect(await restore, false);
    expect(await restoreUndoSnapshot(a), true);
    debugPrint('A7 n after undo=${a.bprog.n("公司")}');
    expect(a.bprog.n('公司'), 0);
  });
  test('A8 mismatch outside two lesson details is symmetric', () {
    final s = practicePool(PracticeLevel.a, Random(1)).firstWhere((e) => e.$1.id == 'a-1').$1;
    final d = TalkDialog(s, forwardOnly: true);
    final good = s.practice!.example.zh;
    const wrong = '您好，四十箱有现货。';
    final nlu = TalkNlu();
    final x = readTalkSpeech(nlu, d, [good, wrong]);
    final y = readTalkSpeech(nlu, d, [wrong, good]);
    debugPrint('A8 target=$good other=$wrong flags=${x.alternative != null}/${y.alternative != null}');
    expect(x.alternative, isNotNull);
    expect(y.alternative, isNotNull);
  });
  test('A9 changing only the profile marks Drive dirty', () async {
    final a = await boot();
    connect(a);
    a.driveSynced(a.driveSig());
    Me.save(a, const Me(g: 'f', country: 'th', name: '明月'));
    a.changed();
    final pending = a.driveSync.state.pendingUpload;
    final encoded = await readBackupBytes(a, makeBackupBytes(a));
    debugPrint('A9 pending=$pending backup=${encoded?.me}');
    a.driveSync.dispose();
    expect(pending, true);
  });
  test('A10 merge cannot decrease number of recorded BCT reviews without a reset', () async {
    final a = await boot();
    expect(await applyRestore(a, sample(10), saveUndo: false), true);
    final newer = Restore(
      stats: {},
      at: 1,
      hasGoal: false,
      bct: {
        '公司': [3, 2, 11, 1, 1],
      },
    );
    expect(await applyRestore(a, newer, mode: RestoreMode.merge, saveUndo: false), true);
    debugPrint('A10 before=10 after=${a.bprog.n("公司")}');
    expect(a.bprog.j['公司'], [3, 2, 11, 10, 10]);
  });
  test('A11 malformed v3 row must block Full Replace', () async {
    final a = await boot(FileBackend(dir));
    a.bprog.answer('公司', true);
    a.store.flush();
    final parsed = await readBackupBytes(
      a,
      payload({
        'bct': {
          '公司': [3, 2, 10, 3],
          '订单': [3, 2, 10, 2, 2],
        },
      }),
    );
    final result = parsed != null && await applyRestore(a, parsed, confirmedFileImport: true);
    a.store.flush();
    final b = await boot(FileBackend(dir));
    b.store.flush();
    debugPrint('A11 restore=$result company=${b.bprog.n("公司")} orders=${b.bprog.n("订单")} undo=${await hasUndoSnapshot()}');
    expect(result, false);
    expect(b.bprog.n('公司'), 1);
  });
  test('A12 exported fallback file must not erase unreadable progress on a healthy phone', () async {
    File('${dir.path}/xc_bct.json').writeAsBytesSync([255]);
    final broken = await boot(FileBackend(dir));
    final healthy = await boot();
    healthy.bprog.answer('公司', true);
    final exported = makeBackupBytes(broken, includeLogs: true);
    final read = await readBackupBytes(healthy, exported);
    final result = read != null && await applyRestore(healthy, read, confirmedFileImport: true);
    broken.store.flush();
    debugPrint(
      'A12 protected=${broken.store.hasProtectedFiles} bct=${read?.bct} accepted=$result company=${healthy.bprog.n("公司")}',
    );
    expect(healthy.bprog.n('公司'), 1);
  });
  test('A13 stock counts outside catalog vs known, two orders', () {
    final variants = <String, Scenario>{};
    for (int i = 0; i < 30; i++) {
      final s = practicePool(PracticeLevel.a, Random(i)).firstWhere((e) => e.$1.id == 'a-1').$1;
      variants[s.practice!.example.zh] = s;
    }
    expect(variants.length, 2);
    final nlu = TalkNlu();
    int first = 0, second = 0, controls = 0;
    for (final entry in variants.entries) {
      final d = TalkDialog(entry.value, forwardOnly: true)..open();
      final t = entry.key;
      final o = variants.keys.firstWhere((x) => x != t);
      bool flag(String a, String b) => readTalkSpeech(nlu, d, [a, b]).alternative != null;
      if (flag(t, o)) controls++;
      if (flag(o, t)) controls++;
      for (final num in ['十', '四十', '五十', '六十', '七十', '八十', '九十', '一百']) {
        final wrong = '您好，$num箱有现货。';
        if (flag(t, wrong)) first++;
        if (flag(wrong, t)) second++;
      }
    }
    debugPrint('A13 known first=$first/16 known second=$second/16 controls=$controls/4');
    expect([first, second, controls], [16, 16, 4]);
  });
  test('A14 preserve malformed grammar row while practising another point', () async {
    final f = File('${dir.path}/xc_gram.json')..writeAsStringSync('{"g1":[3,2,10,3],"g2":[3,2,10,2,2]}');
    final a = await boot(FileBackend(dir));
    expect(a.gprog.j['g2']?[3], 2);
    a.gprog.answer('g3', true);
    a.store.flush();
    final disk = jsonDecode(f.readAsStringSync()) as Map;
    debugPrint('A14 keys=${disk.keys}');
    expect(disk.containsKey('g1') || dir.listSync().any((f) => f.path.endsWith('.damaged')), true);
  });
  test('A15 reject incomplete statistics for known HSK words', () async {
    final a = await boot(FileBackend(dir));
    a.lm.stats['1:爱'] = [5, 1, 4];
    a.lm.saveStats();
    a.store.flush();
    final parsed = await readBackupBytes(
      a,
      payload({
        'stats': {
          '1:爱': [5],
          '1:八': [2, 0, 2],
        },
        'goal': null,
        'mem': {},
      }),
    );
    final ok = parsed != null && await applyRestore(a, parsed, confirmedFileImport: true);
    a.store.flush();
    final b = await boot(FileBackend(dir));
    b.store.flush();
    debugPrint('A15 original=[5,1,4] replace=$ok after=${b.lm.stats["1:爱"]} valid=${b.lm.stats["1:八"]}');
    expect(ok, false);
    expect(b.lm.stats['1:爱']?.first, 5);
  });
  test('C1 explicit v4 and empty file do not cause any uploads', () async {
    final a = await boot();
    connect(a);
    int count = 0;
    for (final bytes in [
      payload({'v': 4}),
      Uint8List(0),
    ]) {
      Native.callTest = (m, v) async {
        if (m == 'driveDownload') return {'bytes': bytes};
        if (m == 'driveUpload') count++;
        return null;
      };
      expect(await a.driveSync.syncNow(a), false);
    }
    a.driveSync.dispose();
    expect(count, 0);
  });
  test('C2 successful file import repairs xc_bct and archives raw bytes', () async {
    File('${dir.path}/xc_bct.json').writeAsBytesSync([255]);
    final a = await boot(FileBackend(dir));
    expect(await applyRestore(a, sample(), confirmedFileImport: true), true);
    expect(dir.listSync().whereType<File>().singleWhere((f) => f.path.endsWith('.damaged')).readAsBytesSync(), [255]);
    final b = await boot(FileBackend(dir));
    b.store.flush();
    expect(b.bprog.n('公司'), 3);
  });
  test('a protected category keeps new reviews across restart and repair', () async {
    final original = File('${dir.path}/xc_bct.json')..writeAsBytesSync([255]);
    final a = await boot(FileBackend(dir));
    a.bprog.answer('发票', true);
    a.store.flush();
    expect(original.readAsBytesSync(), [255]);
    final b = await boot(FileBackend(dir));
    expect(b.bprog.n('发票'), 1);
    expect(makeBackupBytes(b), isEmpty);
    expect(makeCode(b), isEmpty);
    expect(await applyRestore(b, sample(), mode: RestoreMode.merge, confirmedFileImport: true), true);
    final c = await boot(FileBackend(dir));
    expect(c.bprog.n('发票'), 1);
    expect(c.bprog.n('公司'), 3);
    expect(c.store.canPersist, true);
    expect(makeBackupBytes(c), isNotEmpty);
    expect(File('${dir.path}/recovery_xc_bct.json').existsSync(), false);
    c.store.flush();
  });

  test('a failed merge replays HSK, grammar and BCT on their local histories only once', () async {
    final disk = Barrier();
    final a = await boot(disk);
    a.bprog.answer('公司', true);
    a.gprog.answer('g1', true);
    final word = a.by(1).first;
    a.lm.answer(word, Ans('m', true));
    a.lm.flush();
    a.store.flush();
    disk.pause = true;
    final task = applyRestore(
      a,
      Restore(
        stats: {
          word.id: [100, 0, 10],
        },
        at: 2,
        hasGoal: false,
        bct: {
          '公司': [3, 10, a.lm.now() + 1, 10, 10],
        },
        gram: {
          'g1': [3, 10, a.lm.now() + 1, 10, 10],
        },
      ),
      mode: RestoreMode.merge,
    );
    await disk.entered.future;
    expect(await applyRestore(a, sample()), false);
    a.bprog.answer('公司', true);
    a.bprog.answer('公司', false);
    a.gprog.answer('g1', false);
    a.lm.answer(word, Ans('m', false));
    disk.release.complete();
    expect(await task, false);
    a.store.flush();
    final b = await boot(MemoryBackend(Map.of(disk.box)));
    expect(b.bprog.j['公司']!.skip(3), [3, 2]);
    expect(b.gprog.j['g1']!.skip(3), [2, 1]);
    expect(b.lm.stats[word.id]!.take(2), [1, 1]);
    expect(b.lm.allLog(), hasLength(2));
  });

  test('valid legacy rows survive, malformed known HSK memory blocks cloud import', () async {
    final a = await boot();
    final current = a.by(1).first.id;
    expect(
      await readBackupBytes(
        a,
        payload({
          'stats': {
            current: [5, 1],
          },
          'mem': {
            current: {
              'w': [5, 3, 100],
            },
          },
        }),
      ),
      isNotNull,
    );
    for (final bad in [
      null,
      {
        'w': [5, 3],
      },
      {
        'w': [5, 3, 100],
        'f': [1],
      },
    ]) {
      expect(
        await readBackupBytes(
          a,
          payload({
            'mem': {current: bad},
          }),
        ),
        isNull,
      );
    }
    expect(
      await readBackupBytes(
        a,
        payload({
          'mem': {
            'defunct': {
              'w': [1],
            },
          },
        }),
      ),
      isNotNull,
    );
  });

  test('irrelevant units, questions and fragments do not create stock conflicts', () {
    final s = practicePool(PracticeLevel.a, Random(1)).firstWhere((v) => v.$1.id == 'a-1').$1;
    final d = TalkDialog(s, forwardOnly: true)..open();
    final nlu = TalkNlu();
    final good = s.practice!.example.zh;
    bool flags(String other) => readTalkSpeech(nlu, d, [good, other]).alternative != null;
    for (final other in ['有现货。', '四十箱', '四十箱有现货吗？', '您好，40元有现货。', '４０箱没有现货。']) {
      expect(flags(other), false, reason: other);
    }
    for (final other in ['您好，40箱有现货。', '您好，４０箱有现货。', '您好，一百二十箱有现货。']) {
      expect(flags(other), true, reason: other);
    }
  });
}
