import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart' show SizedBox;
import 'package:flutter/services.dart' show MethodCall, StandardMethodCodec;
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/backup.dart';
import 'package:xueci/app/drive_sync.dart';
import 'package:xueci/app/me.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/app/speaking_i18n.dart';
import 'package:xueci/data/store.dart';
import 'package:xueci/ui/shell.dart';

import 'screens_test.dart' show bootApp;

class _FullDisk extends MemoryBackend {
  bool full = false;
  @override
  void write(Map<String, String?> changes) {
    if (full) throw const FileSystemException('No space left on device');
    super.write(changes);
  }
}

class _FailedFolder extends MemoryBackend {
  @override
  Map<String, String> loadAll() => throw const FileSystemException('Read failed');
}

Restore _backup() => Restore(
  stats: {},
  at: 1,
  hasGoal: false,
  me: const Me(g: 'f', country: 'th', name: '明月').toJson(),
  bct: {
    '公司': [3, 2, 10, 3, 3],
  },
);

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  setUp(() {
    Native.off = true;
    dir = Directory.systemTemp.createTempSync('xc_recovery');
  });
  tearDown(() async {
    Native.callTest = null;
    Native.I.setBackupPreview(null);
    await clearUndoSnapshot();
    dir.deleteSync(recursive: true);
  });

  for (final item in {
    'bad UTF-8': [...utf8.encode('{"公司":[3,2,10,3,3]}'), 255],
    'truncated JSON': utf8.encode('{"公司":[3,2'),
    'wrong data type': utf8.encode('[]'),
  }.entries) {
    test('protect a category with ${item.key} without blocking healthy keys', () async {
      final f = File('${dir.path}/xc_bct.json')..writeAsBytesSync(item.value);
      final a = await App.boot(backend: FileBackend(dir), sysLang: 'id');
      expect(a.store.hasProtectedFiles, isTrue);
      expect(a.toastV.value?.msg, SpeakingCopy('id').storePartial);
      a.bprog.answer('发票', true);
      a.store.set('xc_onb', 1);
      a.store.flush();
      expect(f.readAsBytesSync(), item.value);
      expect(File('${dir.path}/xc_onb.json').readAsStringSync(), '1');
      expect(await applyRestore(a, _backup()), isFalse);
      a.driveSync.debugState(const DriveSyncStatus(available: true, connected: true));
      Native.callTest = (m, args) async => fail('Unexpected Drive access $m');
      expect(await a.driveSync.syncNow(a), isFalse);
      expect(f.readAsBytesSync(), item.value);
    });
  }

  test('a truncated optional file is protected even if its first operation is a write', () async {
    final file = File('${dir.path}/xc_spk.json')..writeAsStringSync('{"incomplete":');
    final store = Store(FileBackend(dir))..open();
    store.set('xc_spk', {});
    store.flush();
    expect(store.hasProtectedFiles, isTrue);
    expect(file.readAsStringSync(), '{"incomplete":');
  });

  test('legacy backup without a profile keeps the phone profile', () async {
    final a = await App.boot(backend: MemoryBackend(), sysLang: 'id');
    Me.save(a, const Me(g: 'm', country: 'id', name: '林'));
    expect(await applyCode(a, Restore(stats: {}, at: 1, hasGoal: false)), isTrue);
    expect(Me.of(a)?.name, '林');
  });

  test('a confirmed repair needs valid data for the damaged key and preserves the original bytes', () async {
    final original = File('${dir.path}/xc_bct.json')..writeAsBytesSync([0xff, 0xfe]);
    final a = await App.boot(backend: FileBackend(dir), sysLang: 'id');
    final incomplete = Restore(stats: {}, at: 1, hasGoal: false, bct: {'公司': []});
    expect(await applyRestore(a, incomplete, confirmedFileImport: true), isFalse);
    expect(original.readAsBytesSync(), [0xff, 0xfe]);
    a.bprog.answer('发票', true);
    expect(await applyRestore(a, _backup(), mode: RestoreMode.merge, confirmedFileImport: true), isTrue);
    final archived = dir.listSync().whereType<File>().singleWhere((file) => file.path.endsWith('.damaged'));
    expect(archived.readAsBytesSync(), [0xff, 0xfe]);
    final fresh = await App.boot(backend: FileBackend(dir), sysLang: 'id');
    expect(fresh.store.canPersist, isTrue);
    expect(fresh.bprog.n('公司'), 3);
    expect(fresh.bprog.n('发票'), 1);
    fresh.store.flush();
  });

  test('missing directory and unreadable folder reject restore before changing progress', () async {
    for (final backend in [null, _FailedFolder()]) {
      final a = await App.boot(backend: backend, sysLang: 'id');
      expect(a.store.mode, 'memory');
      expect(await applyRestore(a, _backup()), isFalse);
      expect(a.bprog.n('公司'), 0);
      expect(a.toastV.value?.msg, SpeakingCopy('id').storeUnreadable);
    }
  });

  test('a failed disk write never reports restore success', () async {
    final disk = _FullDisk();
    final a = await App.boot(backend: disk, sysLang: 'id');
    a.bprog.answer('发票', true);
    a.store.flush();
    disk.full = true;
    expect(await applyRestore(a, _backup(), saveUndo: false), isFalse);
    expect(a.toastV.value?.msg, SpeakingCopy('id').restoreWriteFailed);
    expect(Me.of(a), isNull);
    expect(a.bprog.n('发票'), 1);
    expect(a.bprog.n('公司'), 0);
    disk.full = false;
    a.store.flush();
    expect(jsonDecode(disk.box['xc_bct']!), contains('发票'));
  });

  for (final mode in RestoreMode.values) {
    test('$mode refreshes dialogue and persists profile before reporting success', () async {
      final be = FileBackend(dir);
      final a = await App.boot(backend: be, sysLang: 'id');
      final old = await a.ensureDailyTalk();
      expect(old, isNotNull);
      a.store.flush();
      final gate = Completer<void>();
      final entered = Completer<void>();
      be.beforeSettle = () {
        if (!entered.isCompleted) entered.complete();
        return gate.future;
      };
      var finished = false;
      final result = applyRestore(a, _backup(), mode: mode, saveUndo: false).whenComplete(() => finished = true);
      await entered.future;
      expect(finished, isFalse);
      gate.complete();
      expect(await result, isTrue);
      expect(await a.ensureDailyTalk(), isNot(same(old)));
      final fresh = await App.boot(backend: FileBackend(dir), sysLang: 'id');
      expect(Me.of(fresh)?.name, '明月');
      expect(fresh.bprog.n('公司'), 3);
      fresh.store.flush();
    });
  }

  test('Drive only uploads after an explicit absence or valid download', () async {
    final a = await App.boot(backend: MemoryBackend(), sysLang: 'id');
    final remote = await App.boot(backend: MemoryBackend(), sysLang: 'id');
    remote.bprog.answer('公司', true);
    final valid = makeBackupBytes(remote);
    a.driveSync.debugState(const DriveSyncStatus(available: true, connected: true));
    var response = <String, Object?>{'bytes': null};
    Uint8List? previous;
    var uploads = 0;
    Native.callTest = (m, args) async {
      if (m == 'driveDownload') return response;
      if (m == 'drivePrevious') return {'bytes': previous};
      if (m == 'driveUpload') {
        uploads++;
        return {'ok': true};
      }
      return null;
    };
    expect(await a.driveSync.syncNow(a), isTrue);
    final future = utf8.encode('XUECI0:${base64Url.encode(utf8.encode('{"app":"xueci","v":4,"stats":{},"extra":1}'))}');
    for (final bad in <Map<String, Object?>>[
      {},
      {'bytes': Uint8List(0)},
      {
        'bytes': Uint8List.fromList([1, 2]),
      },
      {'bytes': future},
      {'bytes': 'invalid'},
      {'error': 'cloud_unreadable'},
    ]) {
      response = bad;
      expect(await a.driveSync.syncNow(a, manual: true), isFalse);
      // bytes that plainly are no backup may be replaced on request (S2); anything else may be a newer app's
      final b = bad['bytes'];
      expect(a.driveSync.state.errorCode, b is Uint8List && b.length == 2 ? 'cloud_damaged' : 'cloud_unreadable');
      expect(uploads, 1);
    }
    previous = valid;
    expect(await a.driveSync.syncNow(a), isFalse);
    expect(a.bprog.n('公司'), 0);
    expect(await a.driveSync.syncNow(a, manual: true), isFalse);
    expect(a.bprog.n('公司'), 1);
    expect(a.driveSync.state.errorCode, 'previous_recovered');
    expect(uploads, 1);
    response = {'bytes': valid};
    expect(await a.driveSync.syncNow(a), isTrue);
    expect(uploads, 2);
    a.driveSync.dispose();
  });

  for (final cold in [true, false]) {
    testWidgets('Android Files opens one restore preview (cold=$cold)', (t) async {
      await t.runAsync(() => bootApp({'xc_onb': '1'}, lang: 'id'));
      final bytes = makeBackupBytes(app);
      Future<void> send() async {
        await binding.defaultBinaryMessenger.handlePlatformMessage(
          'xueci/native',
          const StandardMethodCodec().encodeMethodCall(MethodCall('openBackupFile', bytes)),
          (_) {},
        );
      }

      if (cold) await send();
      await t.pumpWidget(const XueCiApp());
      if (!cold) await send();
      final title = find.text(SpeakingCopy('id').bkPreviewTitle);
      for (var i = 0; i < 50 && title.evaluate().isEmpty; i++) {
        await t.pump(const Duration(milliseconds: 100));
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      }
      expect(title, findsOneWidget);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 8));
    });
  }

  test('Files received before and after UI readiness open once, in order', () async {
    final native = Native.I;
    final seen = <int>[];
    final dismissed = Completer<void>();
    Future<void> send(String method, [int? id]) async {
      await binding.defaultBinaryMessenger.handlePlatformMessage(
        'xueci/native',
        const StandardMethodCodec().encodeMethodCall(MethodCall(method, id == null ? null : Uint8List.fromList([id]))),
        (_) {},
      );
    }

    await send('openBackupFile', 1);
    expect(seen, isEmpty);
    native.setBackupPreview((bytes) async {
      seen.add(bytes.single);
      if (bytes.single == 1) await dismissed.future;
    });
    await send('openBackupFile', 2);
    expect(seen, [1]);
    dismissed.complete();
    await Future<void>.delayed(Duration.zero);
    final queued = [3, 4];
    Native.callTest = (m, arg) async =>
        m == 'takeBackupFile' && queued.isNotEmpty ? Uint8List.fromList([queued.removeAt(0)]) : null;
    await send('backupAvailable');
    await Future<void>.delayed(Duration.zero);
    expect(seen, [1, 2, 3, 4]);
  });
}
