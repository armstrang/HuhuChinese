import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/backup.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/data/store.dart';
import 'package:xueci/engine/learn.dart' show Ans;

import 'deep_audit_test.dart' show boot, payload, sample, Barrier;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  setUp(() {
    Native.off = true;
    dir = Directory.systemTemp.createTempSync('xc_invariants_');
    Native.callTest = (m, v) async => m == 'filesDir' ? dir.path : null;
  });
  tearDown(() async {
    await clearUndoSnapshot();
    Native.callTest = null;
    dir.deleteSync(recursive: true);
  });

  test(
    'A failed second restore preserves the last committed Undo on disk',
    () async {
      final disk = Barrier();
      final a = await boot(disk);
      a.bprog.answer('发票', true);
      a.store.flush();
      expect(await applyRestore(a, sample(3)), isTrue);
      final snapshot = File('${dir.path}/pre-restore.huhulingo');
      final old = snapshot.readAsBytesSync();
      disk.pause = true;
      final restore = applyRestore(a, sample(9));
      await disk.entered.future;
      disk.release.complete();
      expect(await restore, isFalse);
      expect(snapshot.readAsBytesSync(), old);
      expect(a.bprog.n('公司'), 3);
      expect(await restoreUndoSnapshot(a), isTrue);
      expect(a.bprog.n('发票'), 1);
    },
  );
  test('A repair retains new speaking practice across restart and rejects incomplete input', () async {
    final storeDir = Directory('${dir.path}/store')..createSync();
    final raw = File('${storeDir.path}/xc_spk.json')
      ..writeAsStringSync('{"d":{"123":[4]}}');
    final a = await boot(FileBackend(storeDir));
    final day = a.lm.today();
    expect(a.store.hasProtectedFiles, isTrue);
    a.spkLog.spoke(day, 80);
    a.saveSpk();
    a.store.flush();
    expect(makeBackupBytes(a, includeLogs: true), isEmpty);
    expect(
      await applyRestore(
        a,
        sample(),
        mode: RestoreMode.merge,
        confirmedFileImport: true,
      ),
      isFalse,
    );
    expect(raw.readAsStringSync(), '{"d":{"123":[4]}}');
    final b = await boot(FileBackend(storeDir));
    expect(b.spkLog.days(day, n: 1).single, (1, 80));
    final good = await readBackupBytes(
      b,
      payload({
        'spk': {
          'd': {
            '${day - 1}': [2, 140],
          },
        },
      }),
    );
    expect(
      await applyRestore(
        b,
        good!,
        mode: RestoreMode.merge,
        confirmedFileImport: true,
      ),
      isTrue,
    );
    b.store.flush();
    final c = await boot(FileBackend(storeDir));
    expect(c.spkLog.days(day, n: 2), [(2, 70), (1, 80)]);
    expect(c.store.hasProtectedFiles, isFalse);
    expect(await hasUndoSnapshot(), isFalse);
    expect(
      storeDir
          .listSync()
          .whereType<File>()
          .singleWhere((file) => file.path.endsWith('.damaged'))
          .readAsStringSync(),
      '{"d":{"123":[4]}}',
    );
  });
  test(
    'Repeated merges retain identical HSK attempts without inflating the log',
    () async {
      final a = await boot();
      final w = a.by(1).first;
      for (int i = 0; i < 2; i++) {
        a.lm.answer(w, Ans('m', false, ms: 1200, x: a.by(1)[1].id));
      }
      a.store.flush();
      final copy = await readBackupBytes(
        a,
        makeBackupBytes(a, includeLogs: true),
      );
      for (int i = 0; i < 3; i++) {
        expect(
          await applyRestore(
            a,
            copy!,
            mode: RestoreMode.merge,
            saveUndo: false,
          ),
          isTrue,
        );
        expect(a.lm.allLog().length, 2);
      }
    },
  );
  test('Invalid speaking counters, scores and partial rows are rejected before mutation', () async {
    final a = await boot();
    for (final raw in [
      {
        'd': {
          '123': [1, 101],
        },
      },
      {
        'd': {
          '123': [1, 80],
          '124': [3],
        },
      },
      {
        'c': {'1r': -1},
      },
      {
        'n': {'p1r': 0.5},
      },
      {
        'm': [
          [
            42,
            1,
            98,
            {'q': 120},
          ],
        ],
      },
    ]) {
      expect(
        await readBackupBytes(a, payload({'spk': raw})),
        isNull,
        reason: '$raw',
      );
    }
  });
}
