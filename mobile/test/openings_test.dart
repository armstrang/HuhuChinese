// the design audit of 23 Dec 2026 (mocks a1–a4): the openings of the exams, a chapter's words, the data page, Sharp
// Ear, the help sheet and the small things made alike: look at test/goldens/au-*
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/app/paper.dart';
import 'package:xueci/app/syllabus_i18n.dart';
import 'package:xueci/ui/calm_kit.dart';
import 'package:xueci/ui/ear_screen.dart' show earMode;
import 'package:xueci/ui/info.dart' show openInfo;
import 'package:xueci/ui/paper.dart' show PaperScreen, paperSeed;
import 'package:xueci/ui/run_view.dart' show CardAnswers;
import 'package:xueci/ui/shell.dart';
import 'package:xueci/ui/syllabus_screen.dart' show WordRows;

import 'dna_test.dart' show close, looks, open, steps;
import 'paper_test.dart' show bankFromDisk;
import 'screens_test.dart' show bootApp, loadFonts, sample;

Future<void> snap(WidgetTester t, String n) async {
  await t.runAsync(() => Future.delayed(const Duration(milliseconds: 80)));
  await steps(t, 10);
  await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/au-$n.png'));
}

Future<void> tapText(WidgetTester t, String s) async {
  await t.ensureVisible(find.text(s).last);
  await steps(t, 4);
  await t.tap(find.text(s).hitTestable().last);
  await steps(t, 24);
}

void main() {
  setUpAll(loadFonts);
  for (final (name, ui, size, scale) in looks) {
    final lang = switch (name) { 'small' => 'vi', 'dark' => 'th', _ => 'id' };
    Map<String, String> kv() => {...sample(), 'hsk16_theme': ui, 'xc_onb': '1'};

    for (final L in [2, 5, 102]) {
      testWidgets('paper opening $L $name', (t) async {
        paperSeed = 7;
        addTearDown(() => paperSeed = null);
        await t.runAsync(() => bootApp(kv(), lang: lang));
        app.ttsTest = L != 5;
        Native.I.ttsTest = L != 5 ? 'ready' : 'missing';
        addTearDown(() => Native.I.ttsTest = 'missing');
        MockBank.testBank = bankFromDisk();
        await open(t, size, scale, () => app.startPaper(L));
        await snap(t, 'paper$L-$name');
        final st = t.state(find.byType(PaperScreen)) as dynamic;
        final full = (st.run as PaperRun).total;
        await tapText(t, app.dna.toShort);
        expect((st.run as PaperRun).total, lessThan(full));
        expect(find.text(app.dna.toFull), findsOneWidget);
        await tapText(t, app.t.mkStart);
        await snap(t, 'sec$L-$name');
        expect(find.text(app.t.mkPartGo), findsOneWidget);
        await close(t);
      });
    }

    testWidgets('tests opening $name', (t) async {
      await t.runAsync(() => bootApp({'hsk16_theme': ui, 'xc_onb': '1'}, lang: lang));
      app.ttsTest = name != 'light';
      addTearDown(() => app.ttsTest = false);
      await open(t, size, scale, () => app.go('placement'));
      expect(find.byType(CalmPage), findsOneWidget);
      await snap(t, 'pt-$name');
      await close(t);
      await t.runAsync(() => bootApp({...sample(strong: true), 'hsk16_theme': ui, 'xc_onb': '1'}, lang: lang));
      app.ttsTest = true;
      await open(t, size, scale, () => app.go('bt'));
      expect(find.text(app.dna.passRule(75)), findsOneWidget);
      await snap(t, 'bt-$name');
      await close(t);
    });

    testWidgets('chapter words $name', (t) async {
      await t.runAsync(() async {
        await bootApp(kv(), lang: lang);
        await app.ensureGram();
        await app.ensureDailyTalk();
      });
      app.ttsTest = true;
      addTearDown(() => app.ttsTest = false);
      await open(t, size, scale, () => app.go('syllabus'));
      await snap(t, 'map-$name');
      await t.tap(find.bySemanticsLabel(RegExp(app.calm.openChapter)).first);
      await steps(t, 24);
      await t.runAsync(() => Future.delayed(const Duration(milliseconds: 600)));
      await steps(t, 20);
      await tapText(t, SyllabusCopy(app.lang).tabVocab);
      final rows = t.widget<WordRows>(find.byType(WordRows));
      // the first word stands open; another one takes its place
      expect(find.text(rows.words.first.z), findsOneWidget);
      await snap(t, 'words-$name');
      await t.tap(find.text(rows.words[1].m).first);
      await steps(t, 20);
      expect(find.text(rows.words.first.z), findsNothing);
      expect(find.text(rows.words[1].z), findsOneWidget);
      await close(t);
    });

    testWidgets('data, help $name', (t) async {
      await t.runAsync(() => bootApp(kv(), lang: lang));
      await open(t, size, scale, () {
        app.go('stats');
        app.soulTab = 1;
        app.changed();
      });
      await t.scrollUntilVisible(find.text(app.calm.dataT), 200, scrollable: find.byType(Scrollable).last);
      await tapText(t, app.calm.dataT);
      await snap(t, 'data-$name');
      await tapText(t, app.dna.redoLevel);
      expect(find.text(app.t.rsYes), findsOneWidget);
      await snap(t, 'redo-$name');
      final before = app.lm.stats.length;
      await tapText(t, app.t.cancel);
      expect(app.lm.stats.length, before);
      await tapText(t, app.t.histDel);
      await tapText(t, app.t.histYes);
      expect(find.text(app.t.histDone), findsOneWidget);
      app.go('home');
      await steps(t, 40);
      openInfo(navKey.currentContext!);
      await steps(t, 24);
      await snap(t, 'help-$name');
      Navigator.of(navKey.currentContext!).pop();
      await steps(t, 24);
      openInfo(navKey.currentContext!, 'realm');
      await steps(t, 24);
      await snap(t, 'helprealm-$name');
      await close(t);
    });

    testWidgets('sharp ear $name', (t) async {
      await t.runAsync(() async {
        await bootApp(kv(), lang: lang);
        await app.ear.load(app.bundle);
        await app.ensureDailyTalk();
      });
      app.ttsTest = true;
      Native.I.ttsTest = 'ready';
      earMode = 0;
      addTearDown(() {
        earMode = 0;
        app.ttsTest = false;
        Native.I.ttsTest = 'missing';
      });
      await open(t, size, scale, () => app.go('ear'));
      await snap(t, 'ear0-$name');
      await tapText(t, app.t.earModeTone);
      await snap(t, 'ear1-$name');
      await tapText(t, app.t.earModeDk);
      await t.runAsync(() => Future.delayed(const Duration(milliseconds: 300)));
      await steps(t, 20);
      await snap(t, 'ear2-$name');
      expect(find.byType(PickRow), findsNWidgets(3));
      await close(t);
    });

    testWidgets('home toast $name', (t) async {
      await t.runAsync(() => bootApp(kv(), lang: lang));
      await open(t, size, scale, () => app.go('home'));
      app.toastV.value = null;
      await steps(t, 10);
      app.toast(app.t.histDone, 6000);
      await steps(t, 14);
      await snap(t, 'toast-$name');
      // the message leaves the practice tiles free
      final msg = t.getRect(find.text(app.t.histDone).last);
      expect(msg.overlaps(t.getRect(find.text(app.t.gram).last)), isFalse);
      await close(t);
    });

    testWidgets('bct $name', (t) async {
      await t.runAsync(() => bootApp({...kv(), 'hsk16_ui': '{"level":2,"sm":"bct"}'}, lang: lang));
      await open(t, size, scale, () => app.go('home'));
      app.go('syllabus');
      await steps(t, 40);
      await snap(t, 'bctmap-$name');
      app.go('home');
      await steps(t, 40);
      app.bctPendingAct = 'new';
      app.changed();
      await steps(t, 30);
      expect(find.byType(CardAnswers), findsOneWidget);
      await snap(t, 'bctcard-$name');
      await close(t);
    });
  }
}
