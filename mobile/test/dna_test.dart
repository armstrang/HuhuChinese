// the screens polished on 23 Dec 2026 (mocks n0–n9, p1–p8, r01–r12, v1–v2): look at test/goldens/dna-*
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/hskk.dart';
import 'package:xueci/app/laoshi_coach_i18n.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/app/paper.dart';
import 'package:xueci/app/syllabus_i18n.dart';
import 'package:xueci/app/talk/dialog.dart';
import 'package:xueci/ui/paper.dart' show PaperScreen, paperNow, paperSeed;
import 'package:xueci/ui/ear_screen.dart' show earMode;
import 'package:xueci/ui/gram_kit.dart' show GramExample;
import 'package:xueci/ui/hskk.dart' show hkTestMock;
import 'package:xueci/ui/practice_kit.dart';
import 'package:xueci/ui/settings.dart' show openNews, whatsNewId;
import 'package:xueci/ui/shell.dart';
import 'package:xueci/ui/tests.dart' show btEnd, ptJump;
import 'package:xueci/ui/talk.dart';
import 'package:xueci/ui/word_ui.dart' show BigMic;

import 'paper_test.dart' show bankFromDisk;
import 'redesign_test.dart' show mixUp, troubles;
import 'screens_test.dart' show bootApp, loadFonts, sample;

const small = Size(360, 680);
const phone = Size(412, 892);
const looks = [
  ('light', '"light"', phone, 1.0),
  ('dark', '"dark"', phone, 1.0),
  ('small', '"light"', small, 1.0),
  ('big', '"giok"', phone, 1.6),
];

Future<void> steps(WidgetTester t, [int n = 14]) async {
  for (var i = 0; i < n; i++) {
    await t.pump(const Duration(milliseconds: 40));
  }
}

Future<void> snap(WidgetTester t, String n) async {
  await t.runAsync(() => Future.delayed(const Duration(milliseconds: 80)));
  await steps(t, 10);
  await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/dna-$n.png'));
}

/// answers for a whole paper: right but for one in [every]
void fillPaper(PaperRun r, {int every = 3}) {
  var k = 0;
  for (final s in r.secs) {
    for (final pg in s.pages) {
      for (final i in pg.qi) {
        k++;
        if (k % (every * 4) == 0) continue;
        final a = paperAnswer(pg, i);
        r.ans[pg.key(i)] = k % every == 0 ? (a == '√' ? '×' : a == '×' ? '√' : a == 'A' ? 'B' : 'A') : a;
      }
    }
  }
}

/// the app on a phone of [size], after [go]
Future<void> open(WidgetTester t, Size size, double scale, void Function() go) async {
  t.view.physicalSize = size * 2.0;
  t.view.devicePixelRatio = 2.0;
  t.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
  addTearDown(t.view.reset);
  app.deviceCores = 8;
  go();
  await t.pumpWidget(const XueCiApp());
  await steps(t, 24);
}

Future<void> close(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 8));
}

void main() {
  setUpAll(loadFonts);

  for (final (name, ui, size, scale) in looks) {
    for (final L in [3, 101]) {
      if (L == 101 && name == 'small') continue;
      testWidgets('paper result $L $name', (t) async {
        paperSeed = 7;
        var clock = 1000000;
        final real = paperNow;
        paperNow = () => clock;
        addTearDown(() {
          paperSeed = null;
          paperNow = real;
        });
        await t.runAsync(() => bootApp({...sample(), 'hsk16_theme': ui, 'xc_onb': '1'}, lang: name == 'small' ? 'vi' : 'id'));
        app.ttsTest = true;
        Native.I.ttsTest = 'ready';
        addTearDown(() => Native.I.ttsTest = 'missing');
        MockBank.testBank = bankFromDisk();
        t.view.physicalSize = size * 2.0;
        t.view.devicePixelRatio = 2.0;
        t.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        addTearDown(t.view.reset);
        app.deviceCores = 8;
        app.startPaper(L);
        await t.pumpWidget(const XueCiApp());
        await steps(t, 20);
        final st = t.state(find.byType(PaperScreen)) as dynamic;
        fillPaper(st.run as PaperRun);
        await t.tap(find.text(app.t.mkStart).last);
        await steps(t, 25);
        for (var s = 0; s < (st.run as PaperRun).secs.length; s++) {
          await t.tap(find.text(app.t.mkPartGo).hitTestable().last);
          await steps(t, 20);
          clock += 3600 * 1000;
          await t.pump(const Duration(seconds: 1));
          await t.pump(const Duration(seconds: 5));
          await steps(t, 20);
        }
        expect(find.text(app.dna.adviceT), findsOneWidget);
        await snap(t, 'paper$L-$name');
        await t.drag(find.byType(SingleChildScrollView).last, const Offset(0, -620));
        await snap(t, 'paper$L-$name-2');
        final n = app.lm.mocks.length;
        // the wrong ones again: their own pages, and nothing is saved
        final wrong = paperRedo(st.run as PaperRun)!.total;
        await t.ensureVisible(find.text(app.dna.redo(wrong)));
        await steps(t, 4);
        await t.tap(find.text(app.dna.redo(wrong)));
        await steps(t, 25);
        expect((st.run as PaperRun).total, wrong);
        for (var s = 0; s < (st.run as PaperRun).secs.length; s++) {
          await t.tap(find.text(app.t.mkPartGo).hitTestable().last);
          await steps(t, 20);
          clock += 3600 * 1000;
          await t.pump(const Duration(seconds: 1));
          await t.pump(const Duration(seconds: 5));
          await steps(t, 20);
        }
        expect(app.lm.mocks.length, n);
        expect(find.text(app.dna.redoRound), findsOneWidget);
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 8));
      });
    }
  }

  for (final (name, ui, size, scale) in looks) {
    testWidgets('mock $name', (t) async {
      await t.runAsync(() async {
        await bootApp({...sample(), 'hsk16_theme': ui, 'xc_onb': '1'}, lang: name == 'small' ? 'en' : 'id');
        await app.ensureBct();
      });
      await open(t, size, scale, () {
        app.mockBook = 'a';
        app.mockShort = false;
        app.mockMode = true;
        app.go('quiz');
      });
      await snap(t, 'bctintro-$name');
      final R = app.runner;
      R.mockStart();
      final m = R.run!.mock!;
      for (final (k, it) in m.m.items.indexed) {
        it.done = true;
        it.ok = k % 3 != 0;
        if (it.words != null) it.pick = it.ok! ? it.ans : (it.ans + 1) % 4 % it.words!.length;
      }
      m.used = 600;
      R.run!.i = R.run!.items.length;
      app.changed();
      await steps(t, 20);
      expect(find.text(app.dna.adviceT), findsOneWidget);
      await snap(t, 'bctres-$name');
      await t.drag(find.byType(SingleChildScrollView).last, const Offset(0, -560));
      await snap(t, 'bctres-$name-2');
      final n = app.lm.mocks.length;
      final wrong = m.m.items.where((x) => x.ok != true).length;
      R.mockRedo(m);
      await steps(t, 20);
      expect(R.run!.items.length, wrong);
      for (final it in R.run!.items) {
        it.done = true;
        it.ok = true;
      }
      R.run!.i = R.run!.items.length;
      app.changed();
      await steps(t, 20);
      expect(app.lm.mocks.length, n);
      expect(find.text(app.dna.headAll), findsOneWidget);
      await close(t);
    });
  }

  for (final (name, ui, size, scale) in looks) {
    testWidgets('hskk $name', (t) async {
      await t.runAsync(() async {
        await bootApp({...sample(), 'hsk16_theme': ui, 'xc_onb': '1'}, lang: name == 'small' ? 'th' : 'id');
        await app.loadSpk();
      });
      await open(t, size, scale, () => app.startHk(2, mock: true));
      await snap(t, 'hkintro-$name');
      final b = app.spkBank!;
      final ts = [
        for (final (k, n) in hkPaper(2))
          for (final x in b.of(2, k).take(n)) HkTask(x)
            ..score = k == 'q' ? 48 : (k == 's' ? 82 : 75)
            ..heard = x.zh.substring(0, x.zh.length ~/ 2),
      ];
      hkTestMock = HkMock(2, ts, 0);
      addTearDown(() => hkTestMock = null);
      app.go('exam');
      await steps(t, 24);
      app.startHk(2, mock: true);
      await steps(t, 24);
      expect(find.text(app.dna.adviceT), findsOneWidget);
      await snap(t, 'hkres-$name');
      await t.drag(find.byType(SingleChildScrollView).last, const Offset(0, -500));
      await snap(t, 'hkres-$name-2');
      hkTestMock = null;
      await close(t);
    });
    testWidgets('talk $name', (t) async {
      await t.runAsync(() => bootApp({...sample(), 'hsk16_theme': ui, 'xc_onb': '1'}, lang: name == 'small' ? 'en' : 'id'));
      talkScenarioOverride = lateDelivery;
      addTearDown(() => talkScenarioOverride = null);
      app.setStudy('bct');
      app.canListen = false;
      await open(t, size, scale, () => app.go('talk'));
      await snap(t, 'talkgate-$name');
      expect(find.text(app.dna.noMicOther), findsOneWidget);
      app.go('home');
      await steps(t, 20);
      app.canListen = true;
      app.go('talk');
      await steps(t, 24);
      for (final x in name == 'dark'
          ? ['不知道。', '不行。', '没办法。', '你自己看吧。', '不可能。', '算了。', '再见。']
          : ['真的非常抱歉，给您添麻烦了。', '因为海关查验，所以晚了三天。', '我们今天重新发货，星期四之前送到。', '这次给您打九折，作为补偿。', '谢谢您的理解，期待我们继续合作。']) {
        talkListen = ({onEvent, limitMs = 0}) async => [x];
        if (find.byType(BigMic).evaluate().isEmpty) break;
        await t.tap(find.byType(BigMic));
        await steps(t, 12);
        await t.tap(find.text(app.t.talkSend));
        await steps(t, 16);
      }
      talkListen = null;
      expect(find.text(app.dna.adviceT), findsOneWidget);
      await snap(t, 'talkres-$name');
      await close(t);
    });
  }

  for (final (name, ui, size, scale) in looks) {
    testWidgets('ear $name', (t) async {
      await t.runAsync(() async {
        await bootApp({...sample(), 'hsk16_theme': ui, 'xc_onb': '1'}, lang: name == 'small' ? 'th' : 'id');
        await app.ear.load(app.bundle);
      });
      app.canListen = true;
      app.ttsTest = true;
      Native.I.ttsTest = 'ready';
      addTearDown(() {
        earMode = 0;
        app.ttsTest = false;
        Native.I.ttsTest = 'missing';
      });
      for (final m in [0, 1]) {
        earMode = m;
        await open(t, size, scale, () => app.go('ear'));
        await snap(t, 'ear$m-intro-$name');
        await t.ensureVisible(find.text(app.t.earGo));
        await t.tap(find.text(app.t.earGo));
        await steps(t, 24);
        await snap(t, 'ear$m-q-$name');
        // a right answer, then a skip, to the end
        for (var k = 0; k < 12 && find.byType(HearFoot).evaluate().isNotEmpty; k++) {
          if (k == 0) {
            await t.tap(find.byType(HearTile).first);
          } else {
            await t.tap(find.text(app.t.lsSkipQ).hitTestable().last);
          }
          await steps(t, 12);
          if (k == 0) await snap(t, 'ear$m-done-$name');
          await t.tap(find.text(app.t.earNext).hitTestable().last);
          await steps(t, 16);
        }
        expect(find.text(app.dna.adviceT), findsOneWidget);
        await snap(t, 'ear$m-end-$name');
        app.go('home');
        await steps(t, 40);
        await close(t);
      }
    });
    testWidgets('quiz $name', (t) async {
      await t.runAsync(() => bootApp({...sample(), 'hsk16_theme': ui, 'xc_onb': '1', 'hsk16_ui': '{"level":2,"qt":"f"}'}, lang: name == 'small' ? 'vi' : 'id'));
      await open(t, size, scale, () => app.go('quiz'));
      await snap(t, 'quizf-$name');
      final it = app.runner.run!.cur!;
      app.runner.qAnswer(it, (it.ans + 1) % 4);
      await steps(t, 20);
      await snap(t, 'quizf-wrong-$name');
      app.go('home');
      app.qType = 'c';
      app.runner.reset();
      await steps(t);
      app.go('quiz');
      await steps(t, 24);
      await snap(t, 'quizc-$name');
      await close(t);
    });
  }

  Future<void> tapText(WidgetTester t, String x, {bool last = false}) async {
    final f = last ? find.text(x).last : find.text(x).first;
    await t.ensureVisible(f);
    await steps(t, 6);
    await t.tap(f);
    await steps(t, 24);
  }

  for (final (name, ui, size, scale) in looks) {
    testWidgets('laoshi $name', (t) async {
      await t.runAsync(() async {
        await bootApp({...sample(), 'hsk16_theme': ui, 'xc_onb': '1'}, lang: name == 'small' ? 'en' : 'id');
        await app.ensureGram();
      });
      mixUp(app);
      troubles(app, exam: 133);
      app.changed();
      final cc = CoachCopy(app.lang);
      await open(t, size, scale, () => app.go('laoshi'));
      await tapText(t, cc.toolsT);
      await snap(t, 'tools-$name');
      expect(app.backHook!(), isTrue);
      await steps(t, 20);
      await tapText(t, cc.mirrorT);
      await snap(t, 'mirror-$name');
      app.backHook!();
      await steps(t, 20);
      await tapText(t, cc.wordsT);
      await snap(t, 'words-$name');
      app.backHook!();
      await steps(t, 20);
      await tapText(t, cc.qReady(3));
      await snap(t, 'ready-$name');
      await tapText(t, app.dna.askOther);
      await snap(t, 'askother-$name');
      await close(t);
    });

    testWidgets('laoshi bct $name', (t) async {
      await t.runAsync(() async {
        await bootApp({...sample(), 'hsk16_theme': ui, 'xc_onb': '1'}, lang: name == 'small' ? 'th' : 'id');
        app.setStudy('bct');
        await app.ensureBct();
      });
      app.changed();
      await open(t, size, scale, () => app.go('laoshi'));
      await snap(t, 'lhbct-$name');
      await tapText(t, app.dna.readyBct('A'));
      await snap(t, 'readybct-$name');
      await close(t);
    });
  }

  for (final (name, ui, size, scale) in looks) {
    testWidgets('history $name', (t) async {
      await t.runAsync(() async {
        await bootApp({...sample(), 'hsk16_theme': ui, 'xc_onb': '1'}, lang: name == 'small' ? 'vi' : 'id');
      });
      app.rw.check();
      app.wraps.keep();
      await open(t, size, scale, () {
        app.go('stats');
        app.soulTab = 1;
      });
      await tapText(t, app.dna.historyT);
      await snap(t, 'history-$name');
      await tapText(t, app.dna.wordMap);
      await snap(t, 'wordmap-$name');
      app.go('home');
      await steps(t, 30);
      app.recapOpen = app.wraps.archive().where((x) => x.kind == 'week' && !x.empty).firstOrNull;
      app.go('recap');
      await steps(t, 30);
      await snap(t, 'recap-$name');
      app.go('home');
      await steps(t, 30);
      app.recapOpen = app.wraps.archive().where((x) => x.kind != 'week' && !x.empty).firstOrNull;
      app.go('recap');
      await steps(t, 30);
      await snap(t, 'recapm-$name');
      await close(t);
    });
  }

  for (final (name, ui, size, scale) in looks) {
    testWidgets('gram $name', (t) async {
      await t.runAsync(() async {
        await bootApp({...sample(), 'hsk16_theme': ui, 'xc_onb': '1'}, lang: name == 'small' ? 'en' : 'id');
        await app.ensureGram();
        await app.ensureDailyTalk();
      });
      final two = app.gram!.inBook('h3', 2);
      for (final (i, x) in two.indexed) {
        if (i % 4 == 3) continue;
        app.gprog.j[x.id] = [5, i % 3 == 0 ? 14 : 3, app.lm.now() - 1440, 4, 4];
      }
      app.gramLevel = 2;
      await open(t, size, scale, () => app.go('grammar'));
      await snap(t, 'gram-$name');
      app.go('home');
      await steps(t, 40);
      app.gramPoint = '1-037';
      app.go('grammar');
      await steps(t, 40);
      await snap(t, 'point-$name');
      await t.tap(find.byType(GramExample).first, warnIfMissed: false);
      app.go('home');
      await steps(t, 40);
      app.go('syllabus');
      await steps(t, 40);
      await snap(t, 'map-$name');
      await close(t);
    });
    testWidgets('chapter $name', (t) async {
      await t.runAsync(() async {
        await bootApp({...sample(), 'hsk16_theme': ui, 'xc_onb': '1'}, lang: name == 'small' ? 'vi' : 'id');
        await app.ensureGram();
        await app.ensureDailyTalk();
      });
      await open(t, size, scale, () => app.go('syllabus'));
      await t.tap(find.bySemanticsLabel(RegExp(app.calm.openChapter)).first);
      await steps(t, 24);
      await t.runAsync(() => Future.delayed(const Duration(milliseconds: 600)));
      await steps(t, 20);
      await snap(t, 'chapter-$name');
      await tapText(t, SyllabusCopy(app.lang).tabGrammar);
      await snap(t, 'chgram-$name');
      await tapText(t, SyllabusCopy(app.lang).tabVocab);
      await snap(t, 'chwords-$name');
      await close(t);
    });
  }

  for (final (name, ui, size, scale) in looks) {
    final lang = name == 'small' ? 'en' : 'id';
    testWidgets('start $name', (t) async {
      await t.runAsync(() => bootApp({'hsk16_theme': ui, 'xc_onb': '1'}, lang: lang));
      app.note['wn'] = whatsNewId;
      await open(t, size, scale, () => app.go('home'));
      await snap(t, 'new-$name');
      app.go('placement');
      final rnd = math.Random(3);
      ptJump(null, right: (it) => rnd.nextDouble() < const [0, .98, .97, .95, .9, .5, .2][it.l!]);
      await steps(t, 40);
      await snap(t, 'placed-$name');
      await tapText(t, app.dna.details);
      await snap(t, 'placed-more-$name');
      await close(t);
    });
    testWidgets('homes $name', (t) async {
      await t.runAsync(() async {
        await bootApp({...sample(), 'hsk16_theme': ui, 'xc_onb': '1'}, lang: lang);
      });
      troubles(app, exam: 133);
      app.note['wn'] = whatsNewId;
      await open(t, size, scale, () => app.go('home'));
      await snap(t, 'home-$name');
      openNews(navKey.currentContext!);
      await steps(t, 24);
      await snap(t, 'news-$name');
      Navigator.of(navKey.currentContext!).pop();
      await steps(t, 20);
      app.openSettings!(navKey.currentContext!);
      await steps(t, 24);
      await snap(t, 'set-$name');
      await t.drag(find.text(app.dna.sQuiz), const Offset(0, -600));
      await steps(t, 20);
      await snap(t, 'set-2-$name');
      Future<void> sheet(String row, String shot) async {
        await t.ensureVisible(find.text(row).first);
        await steps(t, 4);
        await t.tap(find.text(row).first);
        await steps(t, 24);
        await snap(t, shot);
        Navigator.of(navKey.currentContext!).pop();
        await steps(t, 20);
      }

      await sheet(app.t.ttsSpeedT, 'set-voice-$name');
      await sheet(app.t.fxT, 'set-fx-$name');
      await sheet(app.dna.sLang, 'set-lang-$name');
      await sheet(app.dna.sGuides, 'set-guides-$name');
      app.go('home');
      await steps(t, 24);
      app.go('exam');
      await steps(t, 40);
      await tapText(t, app.t.btT);
      await snap(t, 'break-$name');
      await close(t);
    });
    testWidgets('trib $name', (t) async {
      await t.runAsync(() => bootApp({...sample(strong: true), 'hsk16_theme': ui, 'xc_onb': '1'}, lang: lang));
      app.ttsTest = true;
      await open(t, size, scale, () => app.go('bt'));
      await tapText(t, app.t.btBegin);
      btEnd((it, i) => it.strike != 'yi' && (it.strike != 'su' || i % 2 == 0));
      await steps(t, 20);
      await snap(t, 'fail-$name');
      await close(t);
    });
  }
}
