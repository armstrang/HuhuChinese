import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/backup.dart';
import 'package:xueci/app/drive_sync.dart';
import 'package:xueci/app/lesson/marks.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/app/syllabus.dart';
import 'package:xueci/data/store.dart';

import 'deep_audit_test.dart' show boot, connect;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final phase = Platform.environment['XC_PHASE'];
  test('M4 retry and transfer after reopening a saved lesson', () async {
    Native.off = true;
    if (phase == 'save' || phase == 'reopen') {
      await runPhase(Directory(Platform.environment['XC_TMP']!), phase!);
    } else {
      final root = Directory.systemTemp.createTempSync('xc_transfer_');
      addTearDown(() => root.deleteSync(recursive: true));
      await runPhase(root, 'save');
      await runPhase(root, 'reopen');
    }
  });
}

Future<void> runPhase(Directory root, String phase) async {
  final phone = Directory('${root.path}/lesson-phone')..createSync(recursive: true);
  final remote = File('${root.path}/lesson-cloud.huhulingo');
  final a = await boot(FileBackend(phone));
  addTearDown(() {
    a.driveSync.dispose();
    Native.callTest = null;
  });
  int uploads = 0;
  Native.callTest = (m, v) async {
    if (m == 'driveDownload') return {'bytes': remote.existsSync() ? remote.readAsBytesSync() : null};
    if (m == 'driveUpload') {
      uploads++;
      remote.writeAsBytesSync(v as Uint8List, flush: true);
      return {'ok': true};
    }
    return null;
  };
  if (phase == 'save') {
    connect(a);
    LessonMarks.reach(a, 'h1-01', 2);
    expect(await a.driveSync.syncNow(a), true);
    LessonMarks.reach(a, 'h1-01', 6);
    LessonMarks.saveTry(a, 'h1-01', '你好');
    LessonMarks.patternUsed(a, '1-036');
    SyllabusEngine.completeStage0Lesson(a, 0);
    a.note['tp'] = {
      '12': [2, 3],
    };
    a.saveNote();
    a.store.flush();
    expect(a.pendingDriveWrite, true);
    expect(uploads, 1);
    return;
  }
  expect(a.pendingDriveWrite, true);
  expect(LessonMarks.resumeStep(a, 'h1-01'), 6);
  final prior = await readBackupBytes(a, remote.readAsBytesSync());
  expect((prior!.sl as Map)['h1-01']['st'], 2);
  a.driveSync.debugState(DriveSyncStatus(available: true, connected: true, lastSyncMs: a.nowMs()));
  await a.driveSync.syncIfDue(a);
  expect(uploads, 1);
  expect(a.pendingDriveWrite, false);
  final other = Directory('${root.path}/lesson-second')..createSync();
  final b = await boot(FileBackend(other));
  final snapshot = await readBackupBytes(b, remote.readAsBytesSync());
  expect(await applyRestore(b, snapshot!, confirmedFileImport: true, saveUndo: false), true);
  b.store.flush();
  final reopened = await boot(FileBackend(other));
  expect(LessonMarks.resumeStep(reopened, 'h1-01'), 6);
  expect(LessonMarks.of(reopened, 'h1-01')!.tryText, '你好');
  expect(LessonMarks.patternDaysOf(reopened, '1-036'), [a.lm.today()]);
  expect(reopened.note['sy']['s0'], ['n0']);
  expect(reopened.note['tp']['12'], [2, 3]);
  expect(reopened.pendingDriveWrite, false);
}
