import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/backup.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/app/me.dart';
import 'package:xueci/data/store.dart';
import 'package:xueci/engine/learn.dart' show Ans;

import 'deep_audit_test.dart' show boot, connect, payload, Barrier, sample;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  setUp(() {
    Native.off = true;
    dir = Directory.systemTemp.createTempSync('xc_again_');
  });
  tearDown(() async {
    await clearUndoSnapshot();
    Native.callTest = null;
    dir.deleteSync(recursive: true);
  });
  test('R1 HSKK practice continues after wrapping and two automatic syncs', () async {
    final a = await boot();
    final bank = await a.loadSpk();
    final items = bank.of(1, 'r');
    expect(items.length, greaterThan(5));
    final step = 5;
    final rounds = (items.length - 1) ~/ step;
    for (int i = 0; i < rounds; i++) {
      a.spkLog.take(items, step);
    }
    a.saveSpk();
    a.store.flush();
    Uint8List cloud = makeBackupBytes(a, includeLogs: true);
    connect(a);
    Native.callTest = (m, v) async {
      if (m == 'driveDownload') {
        return {'bytes': cloud};
      }
      if (m == 'driveUpload') {
        cloud = v as Uint8List;
        return {'ok': true};
      }
      return null;
    };
    final batches = <String>[];
    for (int i = 0; i < 3; i++) {
      final batch = a.spkLog.take(items, step);
      batches.add(batch.map((x) => x.id).join(','));
      a.spkLog.spoke(a.lm.today(), 80);
      a.saveSpk();
      a.store.flush();
      final intended = a.spkLog.peek(items)!.id;
      final cursor = a.spkLog.j['n'];
      final ok = await a.driveSync.syncNow(a);
      final actual = a.spkLog.peek(items)!.id;
      debugPrint(
        'R1 n=${items.length} batch=${batches.last} nextBefore=$intended nextAfter=$actual cursor=$cursor->${a.spkLog.j["n"]} sync=$ok',
      );
      expect(ok, true);
    }
    a.driveSync.dispose();
    expect(batches[1], isNot(batches.first));
  });
  test('R2 preserve two HSK events during a merge with own backup', () async {
    final disk = MemoryBackend();
    final a = await App.boot(
      backend: disk,
      sysLang: 'id',
      clock: () => 2000000,
    );
    final w = a.by(1).first;
    a.lm.answer(w, Ans('m', false, ms: 1210, x: a.by(1)[1].id));
    a.lm.answer(w, Ans('m', false, ms: 1220, x: a.by(1)[2].id));
    a.store.flush();
    final before = a.lm.allLog().map((e) => e.toJson()).toList();
    final r = await readBackupBytes(a, makeBackupBytes(a, includeLogs: true));
    final serialized = r!.logs!.length;
    expect(await applyRestore(a, r, mode: RestoreMode.merge), true);
    a.store.flush();
    final b = await boot(MemoryBackend(Map.of(disk.box)));
    final after = b.lm.allLog().map((e) => e.toJson()).toList();
    debugPrint(
      'R2 before=$before serialized=$serialized after=$after stats=${b.lm.stats[w.id]}',
    );
    expect(before.length, 2);
    expect(after, before);
  });
  test('R3 malformed syllabus cannot turn into valid empty marks in Replace', () async {
    final a = await boot(FileBackend(dir));
    a.note['sy'] = {
      's0': ['0', '1'],
      'm': ['h1-03'],
    };
    a.saveNote();
    a.store.flush();
    final parsed = await readBackupBytes(
      a,
      payload({
        'sy': ['damaged'],
        'syv': 3,
      }),
    );
    final applied =
        parsed != null &&
        await applyRestore(
          a,
          parsed,
          mode: RestoreMode.replace,
          confirmedFileImport: true,
        );
    a.store.flush();
    final b = await boot(FileBackend(dir));
    debugPrint(
      'R3 parsed=${parsed != null} applied=$applied marksAfterRestart=${b.note["sy"]} undo=${await hasUndoSnapshot()}',
    );
    expect([applied, b.note['sy'] != null], [false, true]);
  });
  test('R4 failed sync does not revert profile edits during I/O', () async {
    final disk = Barrier();
    final a = await boot(disk);
    Me.save(a, const Me(g: 'm', country: 'id', name: '明月'));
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
    final f = a.driveSync.syncNow(a);
    await disk.entered.future;
    Me.save(a, const Me(g: 'm', country: 'id', name: '小龙'));
    final during = Me.of(a)?.name;
    disk.release.complete();
    final ok = await f;
    a.store.flush();
    final b = await boot(MemoryBackend(Map.of(disk.box)));
    debugPrint('R4 sync=$ok during=$during afterRestart=${Me.of(b)?.name}');
    a.driveSync.dispose();
    expect(ok, false);
    expect(Me.of(b)?.name, during);
  });
  test('R5 partial local HSK log retained on next save or archived', () async {
    final source = await boot();
    final id = source.by(1).first.id;
    final raw = jsonEncode([
      [1000, id, 'm', 3, 10, 0, 0],
      [1001, id, 'm', 1],
    ]);
    final f = File('${dir.path}/xc_log.json')..writeAsStringSync(raw);
    final a = await boot(FileBackend(dir));
    final len = a.lm.allLog().length;
    a.lm.answer(a.by(1)[1], Ans('m', true));
    a.store.flush();
    final contents = f.readAsStringSync();
    final archived = dir.listSync().whereType<File>().any(
      (f) => f.path.endsWith('.damaged') && f.readAsStringSync() == raw,
    );
    final partialKept = contents.contains('[1001,');
    debugPrint(
      'R5 loaded=$len protected=${a.store.hasProtectedFiles} malformedRetained=$partialKept archive=$archived disk=$contents',
    );
    expect(partialKept || archived, true);
  });
  test('R6 if the latest Undo cannot be saved, stale Undo must not masquerade as latest after restart', () async {
    Native.callTest = (m, v) async => m == 'filesDir' ? dir.path : null;
    final a = await boot();
    a.bprog.answer('发票', true);
    a.store.flush();
    expect(await applyRestore(a, sample(3)), true);
    expect(undoNotSaved, false);
    final tmp = Directory('${dir.path}/pre-restore.huhulingo.tmp')
      ..createSync();
    expect(await applyRestore(a, sample(9)), true);
    final failed = undoNotSaved;
    tmp.deleteSync();
    // Simulate loss of in-memory state without touching the saved snapshot.
    Native.callTest = null;
    await clearUndoSnapshot();
    Native.callTest = (m, v) async => m == 'filesDir' ? dir.path : null;
    final visible = await hasUndoSnapshot();
    final reverted = await restoreUndoSnapshot(a);
    debugPrint(
      'R6 failedToSaveLatest=$failed visible=$visible reverted=$reverted company=${a.bprog.n("公司")} originalInvoice=${a.bprog.n("发票")}',
    );
    expect(failed, true);
    expect(!visible || (reverted && a.bprog.n('公司') == 3), true);
  });
  test('R7 legacy file without sy preserves progress', () async {
    final a = await boot(FileBackend(dir));
    a.note['sy'] = {
      's0': ['0', '1'],
    };
    a.saveNote();
    a.store.flush();
    final parsed = await readBackupBytes(a, payload({}));
    expect(await applyRestore(a, parsed!, confirmedFileImport: true), true);
    a.store.flush();
    final b = await boot(FileBackend(dir));
    debugPrint('R7 retained=${b.note["sy"]}');
    expect(b.note['sy'], {
      's0': ['0', '1'],
    });
  });
  test('R8 normal Undo on disk survives empty RAM', () async {
    Native.callTest = (m, v) async => m == 'filesDir' ? dir.path : null;
    final a = await boot();
    expect(await applyRestore(a, sample(3)), true);
    expect(await applyRestore(a, sample(9)), true);
    expect(undoNotSaved, false);
    Native.callTest = null;
    await clearUndoSnapshot();
    Native.callTest = (m, v) async => m == 'filesDir' ? dir.path : null;
    expect(await restoreUndoSnapshot(a), true);
    debugPrint('R8 after undo company=${a.bprog.n("公司")}');
    expect(a.bprog.n('公司'), 3);
  });
}
