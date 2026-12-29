// The deep audit of 24 Dec 2026, evening: a Drive sync in the middle of a round, progress deleted on purpose, a widget's
// button during a test, BCT Home's way on, the look back opened before the last week is over. Shots: goldens/bh-*
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/backup.dart';
import 'package:xueci/app/deletions.dart';
import 'package:xueci/app/drive_sync.dart';
import 'package:xueci/app/lesson.dart' show LessonMarks, LessonNav;
import 'package:xueci/app/native.dart';
import 'package:xueci/app/syllabus.dart';
import 'package:xueci/data/bct.dart' show BctW;
import 'package:xueci/data/store.dart';
import 'package:xueci/engine/learn.dart';
import 'package:xueci/ui/bct_study.dart' show BctStudyScreen;
import 'package:xueci/ui/screens.dart' show askBusyLeave;
import 'package:xueci/ui/shell.dart';

import 'dna_test.dart' show close, looks, open, steps;
import 'peta_bab_test.dart' show boot;
import 'screens_test.dart' show loadFonts;

const _phone = Size(412, 892);

/// a Drive folder with one file; two phones may share it
class Cloud {
  Uint8List? file;
  int reads = 0;
  Future<Object?> call(String m, Object? v) async {
    if (m == 'driveDownload') {
      reads++;
      return <Object?, Object?>{'bytes': file, 'previous': false};
    }
    if (m == 'driveUpload') {
      file = v as Uint8List;
      return <Object?, Object?>{'ok': true, 'syncedAt': 1};
    }
    return null;
  }
}

const _on = DriveSyncStatus(available: true, connected: true, lastSyncMs: 1);

void main() {
  setUpAll(loadFonts);
  tearDown(() => Native.callTest = null);

  for (final scr in ['quiz', 'session', 'card']) {
    testWidgets('half a minute of thinking in a $scr with Drive on keeps the round', (t) async {
      await boot(t);
      final cloud = Cloud();
      await t.runAsync(() async => cloud.file = await prepareBackupBytes(app));
      Native.callTest = cloud.call;
      app.driveSync.debugState(_on);
      await open(t, _phone, 1, () => app.go(scr));
      app.q = '爱';
      final r = app.runner.ensure(scr);
      for (var k = 0; k < 4; k++) {
        final it = r.cur!;
        if (it.k == 'card') {
          app.runner.cardStart(it);
          app.runner.cardDont(it);
        } else {
          app.runner.qPrepare(it);
          app.runner.qAnswer(it, -2);
        }
        app.runner.next();
        await steps(t, 4);
      }
      final words = app.lm.mem.length;
      await t.pump(const Duration(seconds: 26));
      await t.runAsync(() => Future.delayed(const Duration(seconds: 2)));
      await steps(t, 6);
      expect(cloud.reads, 1);
      expect(app.driveSync.state.errorCode, isNull);
      expect(identical(app.runner.run, r), isTrue);
      expect(r.i, 4);
      expect(app.q, '爱');
      expect(app.lm.mem.length, words);
      app.driveSync.debugState(const DriveSyncStatus());
      await close(t);
    });
  }

  group('deleted on purpose', () {
    late Cloud cloud;
    late int now;
    Future<App> phone() async {
      final a = await App.boot(backend: MemoryBackend(), sysLang: 'id', clock: () => now, tzOffset: -420);
      a.driveSync.debugState(_on);
      return a;
    }

    void learn(App a, int lv, int n, {int from = 0}) {
      for (final w in a.by(lv).skip(from).take(n)) {
        a.lm.answer(w, Ans('m', true, ms: 2000));
      }
    }

    int known(App a, int lv) => a.by(lv).where((w) => a.lm.mem.containsKey(w.id)).length;
    int counted(App a, int lv) => a.by(lv).where((w) => a.lm.stats.containsKey(w.id)).length;

    setUp(() {
      TestWidgetsFlutterBinding.ensureInitialized();
      Native.off = true;
      cloud = Cloud();
      Native.callTest = cloud.call;
      now = 500000;
    });

    test('a level and the history stay deleted on both phones', () async {
      final a = await phone(), b = await phone();
      learn(a, 1, 30);
      learn(a, 2, 10);
      expect(await a.driveSync.syncNow(a), isTrue);
      expect(await b.driveSync.syncNow(b), isTrue);
      expect(known(b, 1), 30);

      now += 60;
      Deletions.level(a, 1);
      Deletions.history(a);
      expect(await a.driveSync.syncNow(a), isTrue);
      expect((known(a, 1), counted(a, 1), known(a, 2), a.lm.allLog().length), (0, 0, 10, 0));
      expect(a.lm.studyDays(), isEmpty);

      // the other phone learned two of those words again before it heard of it: those stay
      now += 60;
      learn(b, 1, 2);
      expect(await b.driveSync.syncNow(b), isTrue);
      expect((known(b, 1), known(b, 2), b.lm.allLog().length), (2, 10, 2));
      expect(await a.driveSync.syncNow(a), isTrue);
      expect((known(a, 1), a.lm.allLog().length), (2, 2));

      // and what is learned afterwards is kept like anything else
      now += 1440;
      learn(a, 1, 5, from: 10);
      expect(await a.driveSync.syncNow(a), isTrue);
      expect(await b.driveSync.syncNow(b), isTrue);
      expect((known(a, 1), known(b, 1)), (7, 7));
    });

    // QA B2, 29 Dec 2026: business words, grammar and speaking stand in no log, so the day of the deletion was lost
    test('practice after the deletion, on the same day, keeps its day on both phones', () async {
      final a = await phone(), b = await phone();
      learn(a, 1, 5);
      expect(await a.driveSync.syncNow(a), isTrue);
      expect(await b.driveSync.syncNow(b), isTrue);
      now += 20;
      Deletions.history(a);
      expect(a.lm.studyDays(), isEmpty);
      now += 20;
      a.lm.addDay();
      final day = a.lm.today();
      for (var k = 0; k < 2; k++) {
        expect(await a.driveSync.syncNow(a), isTrue);
        expect(await b.driveSync.syncNow(b), isTrue);
        expect(a.lm.studyDays(), {day});
        expect(b.lm.studyDays(), {day});
      }
    });

    test('a copy an older version uploaded brings nothing back', () async {
      final a = await phone();
      learn(a, 1, 30);
      final old = makeBackupBytes(a);
      now += 60;
      Deletions.level(a, 1);
      cloud.file = old;
      for (var k = 0; k < 2; k++) {
        expect(await a.driveSync.syncNow(a), isTrue);
        expect(known(a, 1), 0);
        cloud.file = old;
      }
    });

    test('a file opened by hand does bring it back, and Drive leaves it', () async {
      for (final mode in RestoreMode.values) {
        cloud.file = null;
        final a = await phone();
        learn(a, 1, 30);
        final file = makeBackupBytes(a);
        now += 60;
        Deletions.level(a, 1);
        Deletions.history(a);
        expect(await a.driveSync.syncNow(a), isTrue);
        now += 60;
        expect(await applyRestore(a, (await readBackupBytes(a, file))!, mode: mode, saveUndo: false), isTrue);
        expect((known(a, 1), a.lm.allLog().length), (30, 30), reason: '$mode');
        expect(await a.driveSync.syncNow(a), isTrue);
        expect((known(a, 1), a.lm.allLog().length), (30, 30), reason: '$mode');
      }
    });

    test('an undone restore keeps the deletion', () async {
      final a = await phone();
      learn(a, 1, 30);
      final file = makeBackupBytes(a);
      now += 60;
      Deletions.level(a, 1);
      now += 1;
      expect(await applyRestore(a, (await readBackupBytes(a, file))!, mode: RestoreMode.merge), isTrue);
      expect(known(a, 1), 30);
      now += 1;
      expect(await restoreUndoSnapshot(a), isTrue);
      expect(known(a, 1), 0);
      cloud.file = file;
      expect(await a.driveSync.syncNow(a), isTrue);
      expect(known(a, 1), 0);
    });

    test('same-minute local practice after a deletion survives Drive sync on both phones', () async {
      final a = await phone(), b = await phone();
      learn(a, 1, 30);
      expect(await a.driveSync.syncNow(a), isTrue);
      expect(await b.driveSync.syncNow(b), isTrue);
      now += 60;
      Deletions.level(a, 1);
      Deletions.history(a);
      // Practice in the very same minute as the local deletion
      learn(a, 1, 2);
      expect(await a.driveSync.syncNow(a), isTrue);
      expect((known(a, 1), a.lm.allLog().length), (2, 2));
      expect(await b.driveSync.syncNow(b), isTrue);
      expect((known(b, 1), b.lm.allLog().length), (2, 2));
    });

    test('restoreUndoSnapshot persists drivePending after releasing restoring lock', () async {
      final a = await phone();
      learn(a, 1, 10);
      final file = makeBackupBytes(a);
      now += 60;
      learn(a, 1, 5, from: 10);
      expect(await applyRestore(a, (await readBackupBytes(a, file))!, mode: RestoreMode.replace), isTrue);
      a.setPendingDriveWrite(false);
      expect(a.pendingDriveWrite, isFalse);
      now += 1;
      expect(await restoreUndoSnapshot(a), isTrue);
      expect(a.restoring, isFalse);
      expect(a.pendingDriveWrite, isTrue);
      expect(a.note['drivePending'], isTrue);
    });

    test('BCT-only progress keeps local UI prefs during Drive merge', () async {
      final a = await phone(), b = await phone();
      // Phone b has cloud progress with English UI pref
      learn(b, 1, 5);
      await b.setLang('en');
      expect(await b.driveSync.syncNow(b), isTrue);
      // Phone a has only BCT progress (isNewbie == true, hasAnyProgress == true) and Indonesian UI pref
      await a.setLang('id');
      a.bprog.answer('你好', true);
      expect(a.isNewbie(), isTrue);
      expect(a.hasAnyProgress(), isTrue);
      expect(await a.driveSync.syncNow(a), isTrue);
      expect(a.lang, 'id');
    });

    test('stale local FSRS fit resets when another phone deletes history', () async {
      final a = await phone(), b = await phone();
      final w = List<double>.of(a.lm.W);
      a.lm.replace(a.lm.mem, w: w, wm: {'w': w, 'n': 100, 'at': now});
      expect(a.lm.wMeta, isNotNull);
      expect(await a.driveSync.syncNow(a), isTrue);
      expect(await b.driveSync.syncNow(b), isTrue);
      now += 60;
      Deletions.history(b);
      expect(await b.driveSync.syncNow(b), isTrue);
      expect(await a.driveSync.syncNow(a), isTrue);
      expect(a.lm.wMeta, isNull);
    });
  });

  for (final scr in ['paper', 'placement', 'lesson']) {
    testWidgets('a widget\'s Start asks during $scr', (t) async {
      await boot(t, fresh: scr == 'placement');
      app.askBusy = askBusyLeave;
      await open(t, _phone, 1, () {
        if (scr == 'paper') {
          app.startPaper(3);
        } else if (scr == 'lesson') {
          LessonNav.open(app, 'h1-01');
        } else {
          app.go(scr);
        }
      });
      if (scr == 'paper') app.inExam = true;
      if (scr == 'placement') {
        await t.tap(find.text(app.t.ptBegin));
        await steps(t, 8);
      }
      app.openWidgetWord('!session');
      await steps(t, 12);
      expect(app.screen, scr);
      expect(find.text(scr == 'paper' ? app.pap.leaveD : app.calm.leaveBusy), findsOneWidget);
      // a second tap does not stack a second question
      app.openWidgetWord('!session');
      await steps(t, 12);
      expect(find.text(scr == 'paper' ? app.pap.leaveD : app.calm.leaveBusy), findsOneWidget);
      await t.tap(find.text(app.calm.leaveStay));
      await steps(t, 12);
      expect(app.screen, scr);
      app.openWidgetWord('!session');
      await steps(t, 12);
      await t.tap(find.text(app.calm.leaveGo));
      await steps(t, 20);
      expect(app.screen, 'session');
      app.inExam = false;
      app.askBusy = null;
      await close(t);
    });
  }

  testWidgets('a widget\'s Start goes straight on when nothing is under way, and never restarts today\'s practice', (t) async {
    await boot(t);
    app.askBusy = askBusyLeave;
    await open(t, _phone, 1, () => app.go('home'));
    app.openWidgetWord('!session');
    await steps(t, 12);
    expect(app.screen, 'session');
    final r = app.runner.run;
    app.openWidgetWord('!session');
    await steps(t, 8);
    expect(identical(app.runner.run, r), isTrue);
    app.askBusy = null;
    await close(t);
  });

  Future<void> snap(WidgetTester t, String n) async {
    await t.runAsync(() => Future.delayed(const Duration(milliseconds: 80)));
    await steps(t, 10);
    app.toastV.value = null;
    await steps(t, 8);
    expect(t.takeException(), isNull);
    await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/bh-$n.png'));
  }

  for (final (name, ui, size, scale) in looks) {
    final lang = switch (name) { 'small' => 'vi', 'dark' => 'th', _ => 'id' };
    for (final state in ['new', 'due', 'known', 'all']) {
      testWidgets('BCT Home $state $name', (t) async {
        await boot(t, ui: ui, lang: lang);
        app.setStudy('bct');
        final all = app.lm.bct!.wordsOf(app.bctBook);
        final mod = SyllabusEngine.activeSnapshot(app).bctModule!;
        final then = app.lm.now() - 20 * 1440;
        if (state == 'due') {
          // words of other modules met long ago, the open one half met
          for (final w in all.reversed.take(30)) {
            app.bprog.j[w.h] = [5, 3, then, 2, 2];
          }
        }
        if (state == 'known') {
          for (final w in mod.core) {
            app.bprog.answer(w.h, true);
          }
        }
        if (state == 'all') {
          for (final m in SyllabusEngine.bctModulesFor(app, app.bctBook)) {
            LessonMarks.finish(app, m.id, quizPct: 90, speakAvg: 0);
          }
        }
        app.store.ver++;
        await open(t, size, scale, () => app.go('home'));
        expect(find.textContaining('595'), findsNothing);
        if (state != 'all') {
          expect(find.text(app.t.lsStart).hitTestable(), findsOneWidget);
          expect(find.text(state == 'known' ? app.mapc.wordsDone : app.mapc.wordsToday), findsOneWidget);
        }
        // the last of the four practices stands over the tab bar
        if (name != 'big') expect(t.getRect(find.text(app.t.gram)).bottom, lessThan(size.height - 92));
        await snap(t, '$state-$name');
        if (state == 'due') {
          await t.ensureVisible(find.text(app.mapc.wordsToday));
          await t.tap(find.text(app.mapc.wordsToday));
          await steps(t, 14);
          final deck = (t.state(find.byType(BctStudyScreen)) as dynamic).deck as List<BctW>;
          expect(deck, hasLength(12));
          expect(deck.where((w) => app.bprog.seen(w.h)), hasLength(8)); // what fades from any module, and four new
        } else if (state != 'all') {
          await t.tap(find.text(app.t.lsStart));
          await steps(t, 14);
          expect(app.screen, 'lesson');
          expect(LessonNav.chapterId, mod.id);
        }
        await close(t);
      });
    }
  }

  test('the look back is whole although its last week is still running', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    Native.off = true;
    var now = 0;
    final a = await App.boot(backend: MemoryBackend(), sysLang: 'id', clock: () => now, tzOffset: -420);
    final w = a.by(1);
    final jan = DateTime.utc(2027, 1, 1).difference(DateTime.utc(2026, 1, 1)).inDays;
    for (var d = jan - 40; d < jan; d++) {
      now = d * 1440 + 180;
      for (var k = 0; k < 5; k++) {
        a.lm.answer(w[(d * 5 + k) % w.length], Ans('m', true, ms: 2000));
      }
      a.wraps.keep();
    }
    for (var x = 0; x < 7; x++) {
      now = (jan + x) * 1440 + 180;
      a.wraps.keep();
      final r = a.wraps.due()!;
      expect((r.key, r.now['d'], r.now['a']), ('y2026', 40, 200), reason: 'January ${x + 1}');
    }
  });
}
