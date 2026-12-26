import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/backup.dart';
import 'package:xueci/app/drive_sync.dart';
import 'package:xueci/app/lesson/marks.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/app/syllabus.dart';
import 'package:xueci/data/store.dart';

import 'deep_audit_test.dart' show Barrier, boot, connect, payload;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  setUp(() {
    Native.off = true;
    dir = Directory.systemTemp.createTempSync('xc_progress_');
  });
  tearDown(() async {
    Native.callTest = null;
    await clearUndoSnapshot();
    dir.deleteSync(recursive: true);
  });

  for (final section in ['sy', 'sl', 'sp', 'tp']) {
    test('M1 invalid local $section blocks export, snapshot and Drive', () async {
      final raw = jsonEncode({
        section: ['broken'],
      });
      final file = File('${dir.path}/xc_note.json')..writeAsStringSync(raw);
      final a = await boot(FileBackend(dir));
      expect(a.store.protectedKeys, contains('xc_note'));
      expect(makeBackupBytes(a), isEmpty);
      expect(makeCode(a), isEmpty);
      expect(await saveUndoSnapshot(a), isFalse);
      connect(a);
      addTearDown(a.driveSync.dispose);
      int calls = 0;
      Native.callTest = (m, v) async {
        if (m.startsWith('drive')) calls++;
        return null;
      };
      expect(await a.driveSync.syncNow(a), isFalse);
      expect(calls, 0);
      a.store.flush();
      expect(file.readAsStringSync(), raw);
    });
  }

  test('M1 partial progress survives restart and confirmed repair archives the original', () async {
    final raw = jsonEncode({
      'sy': {
        's0': ['0'],
        'm': 'broken',
      },
      'sl': {
        'h1-01': {'st': 3},
        'h1-02': {'st': 'bad'},
      },
      'sp': {
        '1-036': [100],
      },
      'tp': {
        '12': [1, 2],
      },
      'hint': true,
    });
    final file = File('${dir.path}/xc_note.json')..writeAsStringSync(raw);
    final a = await boot(FileBackend(dir));
    expect(a.store.hasProtectedFiles, isTrue);
    expect(LessonMarks.resumeStep(a, 'h1-01'), 3);
    LessonMarks.reach(a, 'h1-01', 4);
    a.store.flush();
    expect(file.readAsStringSync(), raw);
    final b = await boot(FileBackend(dir));
    expect(LessonMarks.resumeStep(b, 'h1-01'), 4);
    expect(makeBackupBytes(b), isEmpty);
    final old = await readBackupBytes(b, payload({}));
    expect(await applyRestore(b, old!, confirmedFileImport: true), false);
    final good = await boot();
    LessonMarks.reach(good, 'h1-02', 5);
    final snapshot = await readBackupBytes(b, makeBackupBytes(good));
    expect(await applyRestore(b, snapshot!, confirmedFileImport: true, mode: RestoreMode.merge), true);
    b.store.flush();
    final c = await boot(FileBackend(dir));
    expect(c.store.hasProtectedFiles, isFalse);
    expect(c.note['hint'], true);
    expect(c.note['sy']['s0'], ['0']);
    expect(c.note['tp']['12'], [1, 2]);
    expect(LessonMarks.patternDaysOf(c, '1-036'), [100]);
    expect(LessonMarks.resumeStep(c, 'h1-01'), 4);
    expect(LessonMarks.resumeStep(c, 'h1-02'), 5);
    expect(makeBackupBytes(c), isNotEmpty);
    final archive = dir.listSync().whereType<File>().singleWhere((f) => f.path.endsWith('.damaged'));
    expect(archive.readAsStringSync(), raw);
  });

  test('M1 validate live notes before cleaning, accept explicit empty maps', () async {
    final a = await boot();
    a.note['tp'] = {
      '12': [4, 2],
    };
    expect(makeBackupBytes(a), isEmpty);
    expect(makeCode(a), isEmpty);
    a.note['tp'] = {};
    expect(await readBackupBytes(a, makeBackupBytes(a)), isNotNull);
  });

  test('M2 same-day speaking ties converge and repeated backups do not inflate counts', () async {
    for (final (first, second) in [(20, 90), (90, 20)]) {
      final disk = MemoryBackend();
      final a = await boot(disk);
      final day = a.lm.today();
      a.spkLog.spoke(day, first);
      a.saveSpk();
      final r = await readBackupBytes(
        a,
        payload({
          'spk': {
            'd': {
              '$day': [1, second],
            },
          },
        }),
      );
      for (var i = 0; i < 2; i++) {
        expect(await applyRestore(a, r!, mode: RestoreMode.merge, saveUndo: false), true);
      }
      a.store.flush();
      final b = await boot(MemoryBackend(Map.of(disk.box)));
      expect(b.spkLog.j['d']['$day'], [1, 90]);
    }
  });

  final donor = {
    'dn': {
      'n': 3,
      'r': [1],
    },
    'bct': {
      '公司': [3, 2, 10, 3, 3],
    },
  };
  test('M3 Undo restores the absence of a local donor badge after a restart', () async {
    final a = await boot(FileBackend(dir));
    expect(a.donN, 0);
    final incoming = await readBackupBytes(a, payload(donor));
    expect(await applyRestore(a, incoming!, confirmedFileImport: true), true);
    expect(a.donN, 3);
    expect(await restoreUndoSnapshot(a), true);
    a.store.flush();
    final b = await boot(FileBackend(dir));
    expect(b.store.get('xc_dn'), isNull);
    expect(b.bprog.n('公司'), 0);
  });

  test('M3 rollback keeps a local donation recorded during the failed write', () async {
    final disk = Barrier();
    final a = await boot(disk);
    a.donAdd(1);
    a.store.flush();
    final incoming = await readBackupBytes(a, payload(donor));
    disk.pause = true;
    final applying = applyRestore(a, incoming!, mode: RestoreMode.merge);
    await disk.entered.future.timeout(const Duration(seconds: 10));
    a.donAdd(1);
    disk.release.complete();
    expect(await applying, false);
    a.store.flush();
    final b = await boot(MemoryBackend(Map.of(disk.box)));
    expect(b.donN, 2);
    expect(b.bprog.n('公司'), 0);
  });

  test('M3 failed sync rolls back remote counters but retains local actions during the write', () async {
    final disk = Barrier();
    final a = await boot(disk);
    connect(a);
    addTearDown(a.driveSync.dispose);
    Native.callTest = (m, v) async => m == 'driveDownload'
        ? {
            'bytes': payload({
              ...donor,
              'sy': {
                's0': ['0'],
              },
              'syv': 3,
            }),
          }
        : null;
    disk.pause = true;
    final syncing = a.driveSync.syncNow(a);
    await disk.entered.future.timeout(const Duration(seconds: 10));
    LessonMarks.reach(a, 'h1-01', 4);
    LessonMarks.saveTry(a, 'h1-01', '你好');
    LessonMarks.patternUsed(a, '1-036');
    SyllabusEngine.completeStage0Lesson(a, 1);
    disk.release.complete();
    expect(await syncing, false);
    a.store.flush();
    final b = await boot(MemoryBackend(Map.of(disk.box)));
    expect(b.donN, 0);
    expect(b.bprog.n('公司'), 0);
    expect(b.note['sy']['s0'], ['n1']);
    expect(LessonMarks.resumeStep(b, 'h1-01'), 4);
    expect(LessonMarks.of(b, 'h1-01')!.tryText, '你好');
    expect(LessonMarks.patternDaysOf(b, '1-036'), [a.lm.today()]);
  });

  for (final change in ['lesson', 'try', 'pattern', 'tone', 'control']) {
    test('M4 $change saved mid-upload queues exactly one fresh upload', () async {
      final a = await boot();
      connect(a);
      addTearDown(a.driveSync.dispose);
      int uploads = 0;
      Uint8List? cloud;
      Native.callTest = (m, v) async {
        if (m == 'driveDownload') return {'bytes': cloud};
        if (m != 'driveUpload') return null;
        cloud = v as Uint8List;
        if (++uploads == 3) {
          switch (change) {
            case 'lesson':
              LessonMarks.reach(a, 'h1-01', 4);
            case 'try':
              LessonMarks.saveTry(a, 'h1-01', '你好');
            case 'pattern':
              LessonMarks.patternUsed(a, '1-036');
            case 'tone':
              a.note['tp'] = {
                '14': [2, 3],
              };
              a.saveNote();
            case 'control':
              a.bprog.answer('公司', true);
              a.changed();
          }
        }
        return {'ok': true};
      };
      for (int i = 0; i < 3; i++) {
        expect(await a.driveSync.syncNow(a), true);
      }
      expect(a.driveSync.state.pendingUpload, true);
      await a.driveSync.syncIfDue(a, onBackground: true);
      expect(uploads, 4);
      expect(a.driveSync.state.pendingUpload, false);
      final remote = (await readBackupBytes(a, cloud!))!;
      final local = (await readBackupBytes(a, makeBackupBytes(a)))!;
      expect(remote.sl, local.sl);
      expect(remote.sp, local.sp);
      expect(remote.tp, local.tp);
      expect(remote.bct, local.bct);
      a.note['hint'] = true;
      a.saveNote();
      await a.driveSync.syncIfDue(a, onBackground: true);
      expect(uploads, 4);
    });
  }

  test('M4 background sync and retry after restart never leave a lesson at step 2', () async {
    final a = await boot(FileBackend(dir));
    connect(a);
    Uint8List? cloud;
    var uploads = 0;
    var offline = false;
    Native.callTest = (m, v) async {
      if (m == 'driveDownload') return offline ? {'error': 'offline'} : {'bytes': cloud};
      if (m == 'driveUpload') {
        uploads++;
        cloud = v as Uint8List;
        return {'ok': true};
      }
      return null;
    };
    LessonMarks.reach(a, 'h1-01', 2);
    expect(a.hasAnyProgress(), isTrue);
    expect(await a.driveSync.syncNow(a), true);
    LessonMarks.reach(a, 'h1-01', 4);
    await a.driveSync.syncIfDue(a, onBackground: true);
    expect(uploads, 2);
    expect(((await readBackupBytes(a, cloud!))!.sl as Map)['h1-01']['st'], 4);
    offline = true;
    LessonMarks.reach(a, 'h1-01', 6);
    await a.driveSync.syncIfDue(a, onBackground: true);
    expect(uploads, 2);
    a.store.flush();
    a.driveSync.dispose();
    final b = await boot(FileBackend(dir));
    addTearDown(b.driveSync.dispose);
    b.driveSync.debugState(DriveSyncStatus(available: true, connected: true, lastSyncMs: b.nowMs()));
    offline = false;
    await b.driveSync.syncIfDue(b);
    expect(uploads, 3);
    expect(((await readBackupBytes(b, cloud!))!.sl as Map)['h1-01']['st'], 6);
    b.store.flush();
    expect((await boot(FileBackend(dir))).pendingDriveWrite, false);
  });
}
