import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/app/backup.dart';

import 'deep_audit_test.dart' show boot, connect, sample;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    Native.off = true;
  });
  tearDown(() async {
    Native.callTest = null;
    await clearUndoSnapshot();
  });
  test(
    'Refuse an oversized UTF-8 backup, preserve the last valid Undo and never upload an unreadable snapshot',
    () async {
      final a = await boot();
      a.bprog.answer('公司', true);
      await saveUndoSnapshot(a);
      final key = '汉' * (6 * 1024 * 1024);
      a.lm.stats[key] = [3, 1, 2];
      expect(makeBackupBytes(a).length, 0);
      expect(makeCode(a).length, 0);
      expect((await prepareBackupBytes(a)).length, 0);
      expect(await applyRestore(a, sample(5)), false);
      expect(a.bprog.n('公司'), 1);
      expect(await hasUndoSnapshot(), true);
      connect(a);
      addTearDown(a.driveSync.dispose);
      var uploads = 0;
      Native.callTest = (m, v) async {
        if (m == 'driveDownload') return {'bytes': null};
        if (m == 'driveUpload') {
          uploads++;
          return {'ok': true};
        }
        return null;
      };
      expect(await a.driveSync.syncNow(a), false);
      expect(a.driveSync.state.errorCode, 'backup_too_large');
      expect(uploads, 0);
      a.lm.stats.remove(key);
      expect(await restoreUndoSnapshot(a), true);
      expect(a.bprog.n('公司'), 1);
    },
  );
  test('Large export keeps a point-in-time snapshot across the asynchronous compression boundary', () async {
    final a = await boot();
    final ids = a.vocab.idx.keys.take(4000).toList();
    for (final id in ids) {
      a.lm.stats[id] = [3, 1, 2];
    }
    final pending = prepareBackupBytes(a);
    a.lm.stats[ids.first]![0] = 99;
    final b = await boot();
    final result = await readBackupBytes(b, await pending);
    expect(result!.stats.length, ids.length);
    expect(result.stats[ids.first]![0], 3);
    expect(a.lm.stats[ids.first]![0], 99);
  });
  test('Changes during a large Drive upload stay pending until the next upload succeeds', () async {
    final a = await boot();
    connect(a);
    addTearDown(a.driveSync.dispose);
    for (final id in a.vocab.idx.keys.take(4000)) {
      a.lm.stats[id] = [3, 1, 2];
    }
    Uint8List? latest;
    int uploads = 0;
    Native.callTest = (m, v) async {
      if (m == 'driveDownload') return {'bytes': latest};
      if (m == 'driveUpload') {
        latest = v as Uint8List;
        if (++uploads == 1) {
          a.bprog.answer('发票', true);
          a.changed();
        }
        return {'ok': true};
      }
      return null;
    };
    expect(await a.driveSync.syncNow(a), true);
    expect(a.driveSync.state.pendingUpload, true);
    await a.driveSync.syncIfDue(a, onBackground: true);
    expect(uploads, 2);
    expect(a.driveSync.state.pendingUpload, false);
    final b = await boot();
    final other = await readBackupBytes(b, latest!);
    expect((other!.bct as Map)['发票'][3], 1);
  });
}
