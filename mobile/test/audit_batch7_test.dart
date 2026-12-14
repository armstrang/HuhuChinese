// Audit 14 Dec, batch 7 (the designer's findings that are data and state, not looks):
// C3 Replace asks first and a failed Undo is said; I11 start-up asks and toasts wait their turn; I12 the mock paper
// shows a loading state and says when a level has no paper.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/backup.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/app/paper.dart';
import 'package:xueci/app/speaking_i18n.dart';
import 'package:xueci/data/store.dart';
import 'package:xueci/ui/backup_sheet.dart';
import 'package:xueci/ui/sheet.dart' show openSheet;
import 'package:xueci/ui/shell.dart';
import 'package:xueci/ui/start_queue.dart';

import 'deep_audit_test.dart' show boot, payload;

void main() {
  late SpeakingCopy c;

  Future<void> start(WidgetTester t) async {
    t.view.physicalSize = const Size(412, 950);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    Native.off = true;
    c = SpeakingCopy('id');
    await t.runAsync(() async {
      await clearUndoSnapshot();
      app = await boot(MemoryBackend({'xc_onb': '1'}));
      await app.setLang('id', silent: true);
      app.bprog.answer('发票', true);
      app.store.flush();
    });
  }

  Future<void> spin(WidgetTester t, [int n = 10]) async {
    for (int i = 0; i < n; i++) {
      await t.pump(const Duration(milliseconds: 100));
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
    }
  }

  Future<void> press(WidgetTester t, String label) async {
    final btn = find.text(label);
    await t.ensureVisible(btn);
    await t.pump();
    await t.tap(btn);
    await spin(t);
  }

  Future<void> finish(WidgetTester t) async {
    Native.callTest = null;
    await t.pumpWidget(const SizedBox());
    app.store.flush();
    app.driveSync.dispose();
    await t.pump(const Duration(seconds: 35));
    await t.runAsync(clearUndoSnapshot);
  }

  testWidgets('C3: Replace asks first with both counts; Cancel keeps progress; Replace all replaces it', (t) async {
    await start(t);
    await t.pumpWidget(const XueCiApp());
    await spin(t);
    Native.callTest = (m, v) async => m == 'pickBackupFile'
        ? payload({
            'bct': {
              '公司': [3, 2, 10, 3, 3],
            },
          })
        : null;
    openBackup(navKey.currentContext!);
    await spin(t);
    await press(t, c.bkRestoreFile);
    expect(find.text(c.bkReplaceBtn), findsOneWidget);

    await press(t, c.bkReplaceBtn);
    expect(find.text(c.bkReplaceYes), findsOneWidget);
    expect(find.textContaining('Ganti semua progres di HP ini'), findsOneWidget);
    expect(app.bprog.n('公司'), 0, reason: 'nothing is replaced before the answer');
    expect(app.bprog.n('发票'), 1);

    await press(t, app.t.cancel);
    expect(find.text(c.bkReplaceYes), findsNothing);
    expect(find.text(c.bkReplaceBtn), findsOneWidget);
    expect(app.bprog.n('发票'), 1);

    await press(t, c.bkReplaceBtn);
    await press(t, c.bkReplaceYes);
    await spin(t, 20);
    expect(app.bprog.n('公司'), greaterThan(0));
    expect(app.bprog.n('发票'), 0, reason: 'a full replace takes the backup as it is');
    await finish(t);
  });

  testWidgets('C3: a failed Undo says so and changes nothing', (t) async {
    await start(t);
    await t.pumpWidget(const XueCiApp());
    await spin(t);
    final ok = await t.runAsync(() => restoreUndoSnapshot(app));
    expect(ok, isFalse); // no snapshot
    expect(app.bprog.n('发票'), 1);
    expect(c.bkUndoFail, contains('tidak berubah'));
    for (final l in ['id', 'en', 'th', 'vi']) {
      final s = SpeakingCopy(l);
      expect({s.bkUndoFail, s.bkReplaceYes, s.bkReplaceWhy, s.ppMissing, s.ppLoading}.every((x) => x.isNotEmpty), isTrue);
      expect(s.bkReplaceAsk('1.200', '800'), allOf(contains('1.200'), contains('800')));
    }
    await finish(t);
  });

  testWidgets('I11: a start-up ask waits for the open sheet, then opens alone and in order', (t) async {
    await start(t);
    await t.pumpWidget(const XueCiApp());
    await spin(t);
    final opened = <String>[];
    final ctx = navKey.currentContext!;
    openSheet(ctx, (c) => const SizedBox(height: 200, child: Text('first sheet')));
    await t.pump(const Duration(milliseconds: 400));
    startAsk(const Duration(milliseconds: 100), (c) {
      opened.add('a');
      openSheet(c, (c) => const SizedBox(height: 200, child: Text('sheet a')));
    });
    startAsk(const Duration(milliseconds: 100), (c) => opened.add('b'));
    await t.pump(const Duration(seconds: 2));
    expect(opened, isEmpty, reason: 'a sheet is open: the asks wait');
    navKey.currentState!.pop();
    await t.pump(const Duration(milliseconds: 300));
    expect(opened, isEmpty, reason: 'a short pause after the sheet closed');
    await t.pump(const Duration(milliseconds: 500));
    expect(opened, ['a']);
    await t.pump(const Duration(seconds: 2));
    expect(opened, ['a'], reason: 'b waits for sheet a');
    navKey.currentState!.pop();
    await t.pump(const Duration(seconds: 1));
    expect(opened, ['a', 'b']);
    expect(startAsksWaiting, 0);
    await finish(t);
  });

  testWidgets('I11: a toast no longer wipes the one showing; the next follows after it has been read', (t) async {
    await start(t);
    app.toast('welcome back', 6500);
    app.toast('the tabs moved', 7000);
    app.toast('the tabs moved', 7000); // the same line is not queued twice
    expect(app.toastV.value?.msg, 'welcome back');
    await t.pump(const Duration(milliseconds: 2400));
    expect(app.toastV.value?.msg, 'welcome back');
    await t.pump(const Duration(milliseconds: 200));
    expect(app.toastV.value?.msg, 'the tabs moved');
    await t.pump(const Duration(milliseconds: 7100));
    expect(app.toastV.value, isNull);
    // a lone toast keeps its own time
    app.toast('saved', 2000);
    await t.pump(const Duration(milliseconds: 2100));
    expect(app.toastV.value, isNull);
    await finish(t);
  });

  testWidgets('I12: a level with no paper says so and offers a way back', (t) async {
    await start(t);
    MockBank.testBank = const MockBank({});
    app.startPaper(3);
    await t.pumpWidget(const XueCiApp());
    await spin(t, 15);
    expect(find.text(c.ppMissing), findsOneWidget);
    expect(find.text(app.t.back), findsWidgets);
    expect(find.text(app.t.mkNoTts), findsNothing);
    await finish(t);
  });
}
