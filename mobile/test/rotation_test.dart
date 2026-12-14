import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/backup.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/app/hskk.dart';

import 'deep_audit_test.dart' show boot;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('HSKK practice and mock cursors at the first wrap', () async {
    Native.off = true;
    final a = await boot();
    final bank = await a.loadSpk();
    int checks = 0, repeats = 0, controls = 0;
    for (final lv in hkLevels) {
      for (final mock in [false, true]) {
        final groups = mock
            ? hkPaper(lv)
            : [
                for (final k in hkKinds(lv))
                  (
                    k,
                    switch (k) {
                      'r' || 'x' || 'a' || 'p' => 5,
                      's' || 'q' => 2,
                      _ => 1,
                    },
                  ),
              ];
        for (final (k, step) in groups) {
          final items = bank.of(lv, k);
          if (items.length <= step) continue;
          a.setSpkLog({});
          final rounds = (items.length - 1) ~/ step;
          for (int i = 0; i < rounds; i++) {
            a.spkLog.take(items, step, mock: mock);
          }
          a.saveSpk();
          a.store.flush();
          final remote = await readBackupBytes(
            a,
            makeBackupBytes(a, includeLogs: true),
          );
          final ids = a.spkLog
              .take(items, step, mock: mock)
              .map((x) => x.id)
              .join(',');
          a.saveSpk();
          a.store.flush();
          final copy = SpkLog(a.spkLog.j);
          final normal = copy
              .take(items, step, mock: mock)
              .map((x) => x.id)
              .join(',');
          if (normal != ids) controls++;
          expect(
            await applyRestore(
              a,
              remote!,
              mode: RestoreMode.merge,
              saveUndo: false,
            ),
            true,
          );
          final actual = a.spkLog
              .take(items, step, mock: mock)
              .map((x) => x.id)
              .join(',');
          if (actual == ids) repeats++;
          checks++;
          debugPrint(
            'ROT level=$lv mock=$mock kind=$k bank=${items.length} step=$step noSyncRepeat=${normal == ids} mergeRepeat=${actual == ids}',
          );
        }
      }
    }
    debugPrint(
      'ROT checks=$checks differentWithoutMerge=$controls repeatAfterMerge=$repeats',
    );
    expect(controls, checks);
    expect(repeats, 0);
  });
}
