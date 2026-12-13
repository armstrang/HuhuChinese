import 'dart:io';
import 'dart:typed_data';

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
  TestWidgetsFlutterBinding.ensureInitialized();
  final c = SpeakingCopy('id');
  Future<void> prepare(WidgetTester t, {bool damaged = false}) async {
    t.view.physicalSize = const Size(412, 950);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    Native.off = true;
    final dir = Directory.systemTemp.createTempSync('xc_ui_test_');
    addTearDown(() => dir.deleteSync(recursive: true));
    if (damaged) File('${dir.path}/xc_bct.json').writeAsStringSync('{');
    await t.runAsync(() async {
      await clearUndoSnapshot();
      app = await boot(damaged ? FileBackend(dir) : MemoryBackend({'xc_onb': '1'}));
      await app.setLang('id', silent: true);
    });
    await t.pumpWidget(const XueCiApp());
    await t.pump(const Duration(milliseconds: 600));
    if (!damaged) connect(app);
    openBackup(navKey.currentContext!);
    await t.pump();
    await t.pump(const Duration(milliseconds: 700));
  }

  Future<void> done(WidgetTester t) async {
    Native.callTest = null;
    await t.pumpWidget(const SizedBox());
    app.store.flush();
    app.driveSync.dispose();
    await t.pump(const Duration(seconds: 35));
    await t.runAsync(clearUndoSnapshot);
  }

  testWidgets('U1 manual previous backup recovery should reveal Undo immediately', (t) async {
    await prepare(t);
    Native.callTest = (m, v) async {
      if (m == 'driveDownload') return {'bytes': Uint8List(0)};
      if (m == 'drivePrevious') {
        return {
          'bytes': payload({
            'bct': {
              '公司': [3, 2, 10, 3, 3],
            },
          }),
        };
      }
      return null;
    };
    final btn = find.text(c.bkDriveSyncNow);
    await t.ensureVisible(btn);
    await t.pump();
    await t.tap(btn);
    for (int i = 0; i < 35; i++) {
      await t.pump(const Duration(milliseconds: 100));
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      if (app.driveSync.state.errorCode != null) break;
    }
    await t.pump(const Duration(milliseconds: 500));
    final error = app.driveSync.state.errorCode;
    final n = app.bprog.n('公司');
    final stored = await hasUndoSnapshot();
    final shown = find.text(c.bkUndoTitle).evaluate().length;
    navKey.currentState!.pop();
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    openBackup(navKey.currentContext!);
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    final reopened = find.text(c.bkUndoTitle).evaluate().length;
    debugPrint('U1 result=$error count=$n undoReady=$stored visible=$shown reopened=$reopened');
    await done(t);
    expect(error, 'previous_recovered');
    expect(stored, true);
    expect(n, 3);
    expect(reopened, 1);
    expect(shown, 1);
  });
  testWidgets('U2 prevent unqualified success for saving an incomplete backup', (t) async {
    await prepare(t, damaged: true);
    expect(app.store.hasProtectedFiles, true);
    Uint8List? file;
    Native.callTest = (m, v) async {
      if (m == 'saveBackupFile') {
        file = (v as Map)['bytes'] as Uint8List;
        return true;
      }
      return null;
    };
    final btn = find.text(c.bkSaveFile);
    await t.ensureVisible(btn);
    await t.pump();
    await t.tap(btn);
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    final ok = find.text(c.bkSavedOk).evaluate().length;
    final at = app.bkLastAt();
    final decoded = file == null ? null : await t.runAsync(() => readBackupBytes(app, file!));
    debugPrint(
      'U2 protected=${app.store.hasProtectedFiles} sent=${file != null} valid=${decoded != null} bct=${decoded?.bct} successLabels=$ok noted=${at > 0}',
    );
    await done(t);
    expect(file, isNull);
    expect(ok, 0);
    expect(at, 0);
  });
}
