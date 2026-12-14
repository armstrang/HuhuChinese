import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/backup.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/app/speaking_i18n.dart';
import 'package:xueci/ui/backup_sheet.dart';
import 'package:xueci/ui/shell.dart';
import 'package:xueci/data/store.dart';

import 'deep_audit_test.dart' show boot, connect, payload;

void main() {
  testWidgets('U3 manual Drive download and import cannot overwrite Undo', (
    t,
  ) async {
    t.view.physicalSize = const Size(412, 950);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    Native.off = true;
    final c = SpeakingCopy('id');
    await t.runAsync(() async {
      await clearUndoSnapshot();
      app = await boot(MemoryBackend({'xc_onb': '1'}));
      await app.setLang('id', silent: true);
      app.bprog.answer('发票', true);
      app.store.flush();
    });
    final reply = Completer<Object?>();
    var picked = 0, uploads = 0;
    Future<void> spin([int n = 10]) async {
      for (int i = 0; i < n; i++) {
        await t.pump(const Duration(milliseconds: 100));
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 15)),
        );
      }
    }

    Future<void> press(String label) async {
      final btn = find.text(label);
      await t.ensureVisible(btn);
      await t.pump();
      await t.tap(btn);
      await spin();
    }

    await t.pumpWidget(const XueCiApp());
    await spin();
    connect(app);
    openBackup(navKey.currentContext!);
    await spin();
    Native.callTest = (m, v) async {
      if (m == 'driveDownload') return reply.future;
      if (m == 'pickBackupFile') {
        picked++;
        return payload({
          'bct': {
            '公司': [3, 2, 10, 3, 3],
          },
        });
      }
      if (m == 'driveUpload') {
        uploads++;
        return {'ok': true};
      }
      return null;
    };
    await press(c.bkDriveSyncNow);
    final syncing = app.driveSync.state.syncing;
    await press(c.bkRestoreFile);
    if (find.text(c.bkReplaceBtn).evaluate().isNotEmpty) {
      await press(c.bkReplaceBtn);
    }
    final imported = app.bprog.n('公司');
    final ready = await hasUndoSnapshot();
    reply.complete({
      'bytes': payload({
        'bct': {
          '订单': [3, 2, 10, 3, 3],
        },
      }),
    });
    await spin(20);
    final merged = app.bprog.n('订单');
    final undo = await t.runAsync(() => restoreUndoSnapshot(app));
    final original = app.bprog.n('发票');
    debugPrint(
      'U3 syncing=$syncing picked=$picked imported=$imported undoReady=$ready merged=$merged uploads=$uploads undo=$undo original=$original afterUndoCompany=${app.bprog.n("公司")}',
    );
    Native.callTest = null;
    await t.pumpWidget(const SizedBox());
    app.store.flush();
    app.driveSync.dispose();
    await t.pump(const Duration(seconds: 35));
    await t.runAsync(clearUndoSnapshot);
    expect(syncing, true);
    expect(picked, 0);
    expect(imported, 0);
    expect(undo, true);
    expect(original, 1);
  });
}
