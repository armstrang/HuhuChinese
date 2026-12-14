import 'dart:io';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/backup.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/app/tone_pairs.dart' show tonePairKeys;
import 'package:xueci/data/store.dart';

import 'deep_audit_test.dart' show boot, payload, sample;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  Native.off = true;
  final stage = Platform.environment['XC_PHASE'];
  if (stage == 'save' || stage == 'reopen') {
    test('R6 separate process $stage', () async {
      final dir = Directory(Platform.environment['XC_TMP']!);
      final store = Directory('${dir.path}/store')..createSync(recursive: true);
      Native.callTest = (m, v) async => m == 'filesDir' ? dir.path : null;
      final a = await boot(FileBackend(store));
      if (stage == 'save') {
        a.bprog.answer('发票', true);
        a.store.flush();
        expect(await applyRestore(a, sample(3)), true);
        expect(undoNotSaved, false);
        final obstacle = Directory('${dir.path}/pre-restore.huhulingo.tmp')
          ..createSync();
        expect(await applyRestore(a, sample(9)), true);
        a.store.flush();
        obstacle.deleteSync();
        debugPrint('R6-save company=${a.bprog.n("公司")} warning=$undoNotSaved');
        expect(undoNotSaved, true);
      } else {
        final before = a.bprog.n('公司');
        final visible = await hasUndoSnapshot();
        final result = await restoreUndoSnapshot(a);
        a.store.flush();
        debugPrint(
          'R6-reopen before=$before visible=$visible undo=$result company=${a.bprog.n("公司")} invoice=${a.bprog.n("发票")}',
        );
        expect(before, 9);
        expect(!visible || a.bprog.n('公司') == 3, true);
      }
    });
    return;
  }
  final valid = {
    'sy': {
      's0': ['0', '1'],
    },
    'sl': {
      'h1-01': {'st': 9, 'd': 300, 'rv': 303, 'q': 90},
    },
    'sp': {
      '1-036': [300],
    },
    'tp': {
      tonePairKeys.first: [4, 5],
    },
  };
  for (final k in valid.keys) {
    test('R3 broken $k rejected, absent key preserves, valid key restores', () async {
      final dir = Directory.systemTemp.createTempSync('xc_marks_');
      addTearDown(() async {
        await clearUndoSnapshot();
        dir.deleteSync(recursive: true);
      });
      final a = await boot(FileBackend(dir));
      Future<bool> replace(Map<String, dynamic> extra) async {
        final b = await readBackupBytes(a, payload({'syv': 3, ...extra}));
        return b != null && await applyRestore(a, b, confirmedFileImport: true);
      }

      expect(await replace({k: valid[k]}), true);
      final good = a.note[k] != null;
      expect(await replace({}), true);
      final absent = a.note[k] != null;
      final applied = await replace({
        k: ['broken'],
      });
      a.store.flush();
      final b = await boot(FileBackend(dir));
      debugPrint(
        'R3-matrix key=$k valid=$good absent=$absent damagedApplied=$applied keptAfterRestart=${b.note[k] != null}',
      );
      expect(
        [good, absent, applied, b.note[k] != null],
        [true, true, false, true],
      );
    });
  }
}
