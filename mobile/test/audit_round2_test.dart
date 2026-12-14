// Audit a9b0d80, second round: a damaged Drive copy may be replaced on request (S2).
import 'dart:convert';
import 'dart:io' show ZLibCodec;
import 'dart:typed_data';

import 'package:flutter/painting.dart' show imageCache;
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/backup.dart';
import 'package:xueci/app/drive_sync.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/data/store.dart';
import 'package:xueci/ui/art_img.dart' show ArtStore;
import 'package:xueci/ui/memory_fit.dart';

Uint8List huhu(String body) =>
    Uint8List.fromList([...utf8.encode('HUHU2\n'), ...ZLibCodec(raw: true).encode(utf8.encode(body))]);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('S2: only bytes that are plainly no backup count as damaged', () async {
    expect(await backupFault(Uint8List.fromList([1, 2])), BackupFault.damaged);
    expect(await backupFault(Uint8List.fromList([...utf8.encode('HUHU2\n'), 1, 2, 3, 4, 5])), BackupFault.damaged);
    expect(await backupFault(huhu('not json')), BackupFault.damaged);
    expect(await backupFault(huhu('{"app":"other"}')), BackupFault.damaged);
    // a newer app's file is never called damaged
    expect(await backupFault(huhu('{"app":"xueci","v":9,"stats":{}}')), BackupFault.newer);
    expect(await backupFault(Uint8List.fromList([...utf8.encode('HUHU3\n'), 9, 9, 9])), BackupFault.newer);
    final future = utf8.encode('XUECI0:${base64Url.encode(utf8.encode('{"app":"xueci","v":4,"stats":{}}'))}');
    expect(await backupFault(Uint8List.fromList(future)), BackupFault.newer);
  });

  test('S2: replacing a damaged Drive copy merges the previous one first, then uploads once', () async {
    final a = await App.boot(backend: MemoryBackend(), sysLang: 'id');
    final remote = await App.boot(backend: MemoryBackend(), sysLang: 'id');
    remote.bprog.answer('公司', true);
    final previous = makeBackupBytes(remote);
    a.driveSync.debugState(const DriveSyncStatus(available: true, connected: true));
    Object? primary = Uint8List.fromList([...utf8.encode('HUHU2\n'), 1, 2, 3]);
    var uploads = 0;
    final calls = <String>[];
    Native.callTest = (m, args) async {
      calls.add(m);
      if (m == 'driveDownload') return {'bytes': primary};
      if (m == 'drivePrevious') return {'bytes': previous};
      if (m == 'driveUpload') {
        uploads++;
        return {'ok': true, 'syncedAt': 1};
      }
      return null;
    };
    addTearDown(() => Native.callTest = null);

    // an ordinary sync never writes over it
    expect(await a.driveSync.syncNow(a), isFalse);
    expect(a.driveSync.state.errorCode, 'cloud_damaged');
    expect(uploads, 0);

    // asked for: the previous copy comes in, then this phone's progress goes up in place of the damaged one
    calls.clear();
    expect(await a.driveSync.replaceDamaged(a), isTrue);
    expect(a.bprog.n('公司'), 1);
    expect(uploads, 1);
    expect(a.driveSync.state.errorCode, isNull);
    // the previous copy is read before the primary, whose download the upload rests on
    expect(calls.indexOf('drivePrevious') < calls.lastIndexOf('driveDownload'), isTrue);
    expect(calls.lastIndexOf('driveDownload') < calls.indexOf('driveUpload'), isTrue);

    // nothing to replace once the error is gone
    expect(await a.driveSync.replaceDamaged(a), isFalse);
    expect(uploads, 1);
    a.driveSync.dispose();
  });

  test('S2: a copy that changed into a newer app\'s backup is left alone', () async {
    final a = await App.boot(backend: MemoryBackend(), sysLang: 'id');
    a.driveSync.debugState(const DriveSyncStatus(available: true, connected: true));
    Object? primary = Uint8List.fromList([1, 2]);
    var uploads = 0;
    Native.callTest = (m, args) async {
      if (m == 'driveDownload') return {'bytes': primary};
      if (m == 'drivePrevious') return {'bytes': null};
      if (m == 'driveUpload') {
        uploads++;
        return {'ok': true, 'syncedAt': 1};
      }
      return null;
    };
    addTearDown(() => Native.callTest = null);
    expect(await a.driveSync.syncNow(a, manual: true), isFalse);
    expect(a.driveSync.state.errorCode, 'cloud_damaged');
    // another phone with a newer app uploaded meanwhile
    primary = huhu('{"app":"xueci","v":9,"stats":{}}');
    expect(await a.driveSync.replaceDamaged(a), isFalse);
    expect(uploads, 0);
    expect(a.driveSync.state.errorCode, 'cloud_unreadable');
    a.driveSync.dispose();
  });

  test('R9: the engine follows the phone\'s time zone on resume, a fixed one never moves', () async {
    final fixed = await App.boot(backend: MemoryBackend(), sysLang: 'id', tzOffset: 600);
    expect(fixed.lm.refreshTz(), isFalse);
    expect(fixed.lm.tz, 600);
    final phone = await App.boot(backend: MemoryBackend(), sysLang: 'id');
    expect(phone.lm.tz, -DateTime.now().timeZoneOffset.inMinutes);
    expect(phone.lm.refreshTz(), isFalse); // same zone: nothing to redo
    phone.followTimeZone();
    expect(phone.lm.tz, -DateTime.now().timeZoneOffset.inMinutes);
  });

  test('low-memory phones keep smaller caches; memory pressure empties the app\'s views', () async {
    expect(lowRamOf(null), isFalse);
    expect(lowRamOf({'low': true, 'total': 8 << 30}), isTrue);
    expect(lowRamOf({'low': false, 'total': 2 << 30}), isTrue);
    expect(lowRamOf({'low': false, 'total': 6 << 30}), isFalse);
    expect(lowRamOf({'low': false, 'total': 0}), isFalse); // unknown is not low

    final a = await App.boot(backend: MemoryBackend(), sysLang: 'id');
    final before = imageCache.maximumSizeBytes;
    final artBefore = ArtStore.I.cacheBytes;
    addTearDown(() {
      imageCache.maximumSizeBytes = before;
      ArtStore.I.cacheBytes = artBefore;
      Native.callTest = null;
    });
    Native.callTest = (m, args) async => m == 'memInfo' ? {'low': false, 'total': 6 << 30, 'heap': 512} : null;
    await fitMemory(a);
    expect(a.lowRam, isFalse);
    expect(imageCache.maximumSizeBytes, before);
    Native.callTest = (m, args) async => m == 'memInfo' ? {'low': false, 'total': 2 << 30, 'heap': 192} : null;
    await fitMemory(a);
    expect(a.lowRam, isTrue);
    expect(imageCache.maximumSizeBytes, lowRamImageCache);
    expect(ArtStore.I.cacheBytes, lowRamArtCache);

    var n = 0;
    a.memo('probe', () => ++n);
    a.memo('probe', () => ++n);
    expect(n, 1);
    memoryPressure(a);
    a.memo('probe', () => ++n);
    expect(n, 2);
  });
}
