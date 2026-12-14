import 'dart:typed_data';
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/app/backup.dart';
import 'package:xueci/data/store.dart';
import 'package:flutter/foundation.dart' show debugPrint;

import 'deep_audit_test.dart' show boot, connect, payload, sample, Barrier;

void speak(App a) {
  a.spkLog.spoke(a.lm.today(), 80);
  a.saveSpk();
}

int answers(App a) => a.spkLog.days(a.lm.today(), n: 1).first.$1;
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  setUp(() {
    Native.off = true;
    dir = Directory.systemTemp.createTempSync('xc_extended_');
  });
  tearDown(() async {
    Native.callTest = null;
    await clearUndoSnapshot();
    dir.deleteSync(recursive: true);
  });
  test('D1 rollback preserves speaking and BCT answers', () async {
    final disk = Barrier();
    final a = await boot(disk);
    speak(a);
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
    speak(a);
    final during = answers(a);
    disk.release.complete();
    final ok = await sync;
    a.store.flush();
    final b = await boot(MemoryBackend(Map.of(disk.box)));
    debugPrint(
      'D1 sync=$ok speaking=1->$during->${answers(b)} BCT=${b.bprog.n("发票")} remote=${b.bprog.n("公司")}',
    );
    a.driveSync.dispose();
    expect(ok, false);
    expect(b.bprog.n('公司'), 0);
    expect(b.bprog.n('发票'), 1);
    expect(answers(b), 2);
  });
  test('D2 invalid speaking day must not replace local history', () async {
    final disk = FileBackend(dir);
    final a = await boot(disk);
    speak(a);
    a.store.flush();
    final parsed = await readBackupBytes(
      a,
      payload({
        'spk': {
          'd': {
            '${a.lm.today()}': [5],
          },
        },
      }),
    );
    final ok =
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
      'D2 parsed=${parsed != null} applied=$ok afterRestart=${answers(b)} undo=${await hasUndoSnapshot()}',
    );
    expect([ok, answers(b)], [false, 1]);
  });
  test('D3 invalid cloud speaking data must not trigger an upload', () async {
    final a = await boot();
    connect(a);
    int uploads = 0;
    Object? outgoing;
    Native.callTest = (m, v) async {
      if (m == 'driveDownload') {
        return {
          'bytes': payload({
            'spk': {
              'd': {
                '123': [4, 340],
                '124': [8],
              },
            },
            'bct': {
              '公司': [3, 2, 10, 3, 3],
            },
          }),
        };
      }
      if (m == 'driveUpload') {
        uploads++;
        outgoing = (await readBackupBytes(a, v as Uint8List))?.spk;
        return {'ok': true};
      }
      return null;
    };
    final ok = await a.driveSync.syncNow(a);
    debugPrint(
      'D3 sync=$ok uploads=$uploads sent=$outgoing spk=${a.spkLog.j} company=${a.bprog.n("公司")}',
    );
    a.driveSync.dispose();
    expect([ok, uploads], [false, 0]);
  });
  test('D4 malformed local day does not crash next answer', () async {
    final a = await boot();
    final f = File('${dir.path}/xc_spk.json');
    f.writeAsStringSync(
      jsonEncode({
        'd': {
          '${a.lm.today()}': [5],
        },
      }),
    );
    final b = await boot(FileBackend(dir));
    debugPrint('D4 protected=${b.store.hasProtectedFiles}');
    speak(b);
    b.store.flush();
    expect(answers(b), 1);
  });
  test('D5 same minute and count converge regardless of merge order', () async {
    Future<List<num>> merge(List<num> x, List<num> y) async {
      final a = await boot();
      a.bprog.restore({'公司': x});
      final r = await readBackupBytes(
        a,
        payload({
          'bct': {'公司': y},
        }),
      );
      expect(
        await applyRestore(a, r!, mode: RestoreMode.merge, saveUndo: false),
        true,
      );
      return a.bprog.j['公司']!;
    }

    final x = [3, 2, 20000, 10, 9], y = [7, 0.1, 20000, 10, 8];
    final left = await merge(x, y), right = await merge(y, x);
    debugPrint('D5 A+B=$left B+A=$right');
    expect(left, right);
  });
  test('D6 late cloud download must not overwrite pre-import Undo', () async {
    final a = await boot();
    a.bprog.answer('发票', true);
    a.store.flush();
    connect(a);
    final sent = Completer<void>(), reply = Completer<Object?>();
    Native.callTest = (m, v) async {
      if (m == 'driveDownload') {
        sent.complete();
        return reply.future;
      }
      if (m == 'driveUpload') return {'ok': true};
      return null;
    };
    final f = a.driveSync.syncNow(a, manual: true);
    await sent.future;
    final imported = await applyRestore(
      a,
      sample(),
      mode: RestoreMode.replace,
      confirmedFileImport: true,
    );
    reply.complete({
      'bytes': payload({
        'bct': {
          '订单': [3, 2, 10, 3, 3],
        },
      }),
    });
    final synced = await f;
    final restored = await restoreUndoSnapshot(a);
    debugPrint(
      'D6 imported=$imported synced=$synced undo=$restored original=${a.bprog.n("发票")} importedData=${a.bprog.n("公司")}',
    );
    a.driveSync.dispose();
    expect(imported, isFalse);
    expect(synced, isTrue);
    expect(restored, isTrue);
    expect(a.bprog.n('发票'), 1);
  });
  test('D7 healthy speaking data survives transfer', () async {
    final a = await boot();
    speak(a);
    a.store.flush();
    final b = await boot(FileBackend(dir));
    final incoming = await readBackupBytes(
      b,
      makeBackupBytes(a, includeLogs: true),
    );
    expect(await applyRestore(b, incoming!, confirmedFileImport: true), true);
    b.store.flush();
    final c = await boot(FileBackend(dir));
    debugPrint('D7 valid transfer after restart=${answers(c)}');
    expect(answers(c), 1);
  });

  test('D8 Undo after repair retains file protection or recovered progress', () async {
    final f = File('${dir.path}/xc_bct.json')
      ..writeAsStringSync('{"公司":[3,2,10,3],"订单":[3,2,10,2,2]}');
    final a = await boot(FileBackend(dir));
    expect(a.store.hasProtectedFiles, true);
    final restored = await applyRestore(
      a,
      sample(),
      mode: RestoreMode.merge,
      confirmedFileImport: true,
    );
    final repaired = a.bprog.n('公司');
    final undo = await restoreUndoSnapshot(a);
    a.store.flush();
    final b = await boot(FileBackend(dir));
    final archive = dir.listSync().any((x) => x.path.endsWith('.damaged'));
    final export = makeBackupBytes(b, includeLogs: true);
    debugPrint(
      'D8 path=${f.uri.pathSegments.last} restored=$restored repaired=$repaired undo=$undo restart=${b.bprog.n("公司")} protected=${b.store.hasProtectedFiles} archived=$archive export=${export.length}',
    );
    expect(restored, true);
    expect(repaired, 3);
    expect(b.store.hasProtectedFiles || b.bprog.n("公司") == 3, true);
  });

  test('D9 confirmed Merge retains the healthy rows in a damaged category', () async {
    final raw = '{"公司":[3,2,10,3],"订单":[3,2,10,2,2]}';
    File('${dir.path}/xc_bct.json').writeAsStringSync(raw);
    final a = await boot(FileBackend(dir));
    expect(a.store.hasProtectedFiles, true);
    a.bprog.answer('发票', true);
    a.store.flush();
    final restored = await applyRestore(
      a,
      sample(),
      mode: RestoreMode.merge,
      confirmedFileImport: true,
    );
    a.store.flush();
    final b = await boot(FileBackend(dir));
    final archive = dir.listSync().whereType<File>().any(
      (x) => x.path.endsWith('.damaged') && x.readAsStringSync() == raw,
    );
    final rows = [b.bprog.n('公司'), b.bprog.n('订单'), b.bprog.n('发票')];
    debugPrint(
      'D9 restored=$restored archiveExact=$archive protected=${b.store.hasProtectedFiles} [imported,healthyOriginal,new]=$rows',
    );
    expect(restored, true);
    expect(rows, [3, 2, 1]);
  });
}
