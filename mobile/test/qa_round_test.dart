// QA audit, 14 Dec 2026 (qa-huhu/audit-qa-2026-12-14.md): fixes made in the engineer's second local round.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/backup.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/app/speaking_i18n.dart';
import 'package:xueci/data/progress_rows.dart';
import 'package:xueci/data/store.dart';
import 'package:xueci/engine/learn.dart';

import 'deep_audit_test.dart' show boot, connect;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  Native.off = true;

  group('B1: an answer timed while the clock went back', () {
    final bad = [1765700000000, '1:爱', 'm', 3, -42, 0, 0];
    final ok1 = [1765600000000, '1:你', 'm', 3, 12, 0, 0];
    final ok2 = [1765800000000, '1:好', 'f', 1, 30, 0, 0];
    final later = [1765900000000, '1:我', 's', 3, 8, 0, 0];

    test('a row with a negative time is kept as 0', () {
      final rows = [ok1, bad];
      final fixed = repairLogRows(rows);
      expect(fixed, isNot(same(rows)));
      expect((fixed[1] as List)[4], 0);
      expect(bad[4], -42, reason: 'the original row is not changed in place');
      expect(validProgressRows('xc_log', fixed), isTrue);
      expect(repairLogRows([ok1, ok2]), isA<List>());
      final clean = [ok1, ok2];
      expect(repairLogRows(clean), same(clean));
    });

    test('a grade outside 1..4 becomes the nearest one, so 2.0.9 progress never locks (audit, 29 Dec 2026)', () {
      final dir = Directory.systemTemp.createTempSync('xc_grade_');
      addTearDown(() => dir.deleteSync(recursive: true));
      File('${dir.path}/xc_log.json').writeAsStringSync(
        jsonEncode([ok1, [1765700000000, '1:爱', 'm', 0, 5, 0, 0], [1765700000001, '1:爱', 'm', 5, 5, 0, 0]]),
      );
      final s = Store(FileBackend(dir))..open();
      expect([for (final r in s.get('xc_log') as List) (r as List)[3]], [3, 1, 4]);
      expect(s.canPersist, isTrue);
      expect(s.protectedKeys, isEmpty);
    });

    test('a saved log with such a row opens, saves again and does not lock backups', () {
      final dir = Directory.systemTemp.createTempSync('xc_b1_');
      addTearDown(() => dir.deleteSync(recursive: true));
      File('${dir.path}/xc_log.json').writeAsStringSync(jsonEncode([ok1, bad, ok2]));
      final s = Store(FileBackend(dir))..open();
      final rows = s.get('xc_log') as List;
      expect(rows.length, 3);
      expect((rows[1] as List)[4], 0);
      expect(s.canPersist, isTrue);
      expect(s.protectedKeys, isEmpty);
      s.flush();
      final again = Store(FileBackend(dir))..open();
      expect(jsonDecode(File('${dir.path}/xc_log.json').readAsStringSync())[1][4], 0);
      expect((again.get('xc_log') as List).length, 3);
      expect(again.canPersist, isTrue);
    });

    test('a log locked by an earlier session gets its rows back in front of the answers given since', () {
      final dir = Directory.systemTemp.createTempSync('xc_b1w_');
      addTearDown(() => dir.deleteSync(recursive: true));
      File('${dir.path}/xc_log.json').writeAsStringSync(jsonEncode([ok1, bad, ok2]));
      // what that session wrote aside: the healthy rows, then a new answer
      File('${dir.path}/recovery_xc_log.json').writeAsStringSync(jsonEncode([ok1, ok2, later]));
      final s = Store(FileBackend(dir))..open();
      final rows = (s.get('xc_log') as List).map((r) => (r as List)[1]).toList();
      expect(rows, ['1:你', '1:爱', '1:好', '1:我']);
      expect(s.canPersist, isTrue);
      s.flush();
      expect(File('${dir.path}/recovery_xc_log.json').existsSync(), isFalse);
      final again = Store(FileBackend(dir))..open();
      expect((again.get('xc_log') as List).length, 4);
    });

    test('a working copy built from something else still wins, as the newest answers', () {
      final dir = Directory.systemTemp.createTempSync('xc_b1x_');
      addTearDown(() => dir.deleteSync(recursive: true));
      File('${dir.path}/xc_log.json').writeAsStringSync(jsonEncode([ok1, bad, ok2]));
      File('${dir.path}/recovery_xc_log.json').writeAsStringSync(jsonEncode([later]));
      final s = Store(FileBackend(dir))..open();
      expect((s.get('xc_log') as List).map((r) => (r as List)[1]).toList(), ['1:我']);
      expect(s.canPersist, isTrue);
    });

    test('the engine logs a negative time as 0 and never calls it easy', () async {
      final a = await App.boot(backend: MemoryBackend(), sysLang: 'id');
      final d = a.by(1).first;
      a.lm.answer(d, Ans('m', true, ms: 1500));
      final r = a.lm.answer(d, Ans('m', true, ms: -60000));
      expect(a.lm.logR.last.ms, 0);
      expect(r.g, lessThan(4));
    });

    test('a backup that carries such a row opens', () async {
      final a = await App.boot(backend: MemoryBackend(), sysLang: 'id');
      final d = a.by(1).first;
      a.lm.answer(d, Ans('m', true, ms: 1500));
      final bytes = makeBackupBytes(a);
      final o = jsonDecode(utf8.decode(ZLibCodec(raw: true).decode(bytes.sublist(6)))) as Map;
      (o['log'] as List).add([...(o['log'] as List).first as List]..[4] = -7);
      final back = Uint8List.fromList([...utf8.encode('HUHU2\n'), ...ZLibCodec(raw: true).encode(utf8.encode(jsonEncode(o)))]);
      final b = await readBackupBytes(a, back);
      expect(b, isNotNull);
      expect(b!.logs!.any((e) => e.ms == 0), isTrue);
    });
  });

  group('Undo and Drive', () {
    tearDown(() async {
      Native.callTest = null;
      await clearUndoSnapshot();
    });

    test('the next sync does not merge back what Undo took away, then uploads', () async {
      final a = await boot();
      a.bprog.answer('公司', true);
      await saveUndoSnapshot(a);
      a.bprog.answer('公司', true);
      a.bprog.answer('公司', true);
      final cloud = makeBackupBytes(a);
      expect(await restoreUndoSnapshot(a), isTrue);
      expect(a.bprog.n('公司'), 1);
      connect(a);
      addTearDown(a.driveSync.dispose);
      var uploads = 0;
      Native.callTest = (m, v) async {
        if (m == 'driveDownload') return {'bytes': cloud};
        if (m == 'driveUpload') {
          uploads++;
          return {'ok': true, 'syncedAt': 1};
        }
        return null;
      };
      expect(await a.driveSync.syncNow(a), isTrue);
      expect(a.bprog.n('公司'), 1);
      expect(uploads, 1);
      expect(a.note.containsKey(undoneKey), isFalse);
    });

    test('a Drive copy made after the Undo, by another phone, is still merged', () async {
      final a = await boot();
      a.bprog.answer('公司', true);
      await saveUndoSnapshot(a);
      a.bprog.answer('公司', true);
      expect(await restoreUndoSnapshot(a), isTrue);
      a.note[undoneKey] = (a.note[undoneKey] as num) - 60000;
      final other = await boot();
      other.bprog.answer('发票', true);
      final cloud = makeBackupBytes(other);
      connect(a);
      addTearDown(a.driveSync.dispose);
      Native.callTest = (m, v) async {
        if (m == 'driveDownload') return {'bytes': cloud};
        if (m == 'driveUpload') return {'ok': true, 'syncedAt': 1};
        return null;
      };
      expect(await a.driveSync.syncNow(a), isTrue);
      expect(a.bprog.n('发票'), 1);
    });
  });

  test('a damaged settings or rewards file is moved aside, and backups and Drive keep working', () async {
    for (final key in ['hsk16_ui', 'xc_rw']) {
      final dir = Directory.systemTemp.createTempSync('xc_set_');
      addTearDown(() => dir.deleteSync(recursive: true));
      File('${dir.path}/$key.json').writeAsStringSync('{"broken": ');
      File('${dir.path}/xc_mem.json').writeAsStringSync('{}');
      final s = Store(FileBackend(dir))..open();
      expect(s.checkForBackup(), isTrue, reason: key);
      expect(s.get(key, 'fresh'), 'fresh');
      expect(File('${dir.path}/$key.json').existsSync(), isFalse);
      expect(dir.listSync().whereType<File>().any((f) => f.path.contains('$key.json.') && f.path.endsWith('.damaged')),
          isTrue, reason: 'the damaged bytes are kept');
      s.set(key, {'ok': 1});
      s.flush();
      expect(jsonDecode(File('${dir.path}/$key.json').readAsStringSync()), {'ok': 1});
    }
  });

  test('a damaged learning file still stays protected', () {
    final dir = Directory.systemTemp.createTempSync('xc_mem_');
    addTearDown(() => dir.deleteSync(recursive: true));
    File('${dir.path}/xc_mem.json').writeAsStringSync('{"broken": ');
    final s = Store(FileBackend(dir))..open();
    expect(s.checkForBackup(), isFalse);
    expect(File('${dir.path}/xc_mem.json').existsSync(), isTrue);
  });

  test('a full phone keeps the answers and saves them once there is space again', () async {
    final disk = _FullDisk();
    final a = await App.boot(backend: disk, sysLang: 'id');
    a.store.flush();
    disk.full = true;
    a.bprog.answer('发票', true);
    for (var i = 0; i < 3; i++) {
      a.store.put('xc_probe', '$i');
      a.store.flush();
    }
    expect(a.store.stalled, isTrue);
    expect(a.store.mode, 'file', reason: 'it keeps trying');
    expect(a.toastV.value?.msg, SpeakingCopy('id').storeFull);
    final told = a.store.onPersistOk;
    var savedAgain = 0;
    a.store.onPersistOk = () {
      savedAgain++;
      told?.call();
    };
    disk.full = false;
    a.store.flush();
    expect(a.store.stalled, isFalse);
    expect(savedAgain, 1);
    expect(jsonDecode(disk.box['xc_bct']!), contains('发票'));
  });
}

class _FullDisk extends MemoryBackend {
  bool full = false;
  @override
  void write(Map<String, String?> changes) {
    if (full) throw const FileSystemException('No space left on device');
    super.write(changes);
  }
}
