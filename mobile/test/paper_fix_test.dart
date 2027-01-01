// The simulations' audit of 27 Dec 2026 (docs/history/audit-simulasi-27des.md): what was put right stays right.
// Shots: goldens/px-* (`--update-goldens`; look at them).
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/app/paper.dart';
import 'package:xueci/app/paper_i18n.dart';
import 'package:xueci/ui/paper.dart' show PaperScreen, paperNow, paperSeed;
import 'package:xueci/ui/shell.dart';
import 'package:xueci/ui/splash.dart' show splashOn;

import 'screens_test.dart' show bootApp, loadFonts, sample;

MockBank bank() => MockBank.parse(File('assets/data/mock.json').readAsStringSync());

int _now = 0;

PaperRun runOf(WidgetTester t) => (t.state(find.byType(PaperScreen)) as dynamic).run as PaperRun;

Future<void> st(WidgetTester t, [int n = 4]) async {
  for (var i = 0; i < n; i++) {
    await t.pump(const Duration(milliseconds: 200));
  }
}

Future<void> tap(WidgetTester t, String s) async {
  await t.tap(find.text(s).last, warnIfMissed: false);
  await st(t);
}

/// opens the paper of [L] as the Tests page does
Future<void> open(WidgetTester t, int L, {bool short = false, bool voice = true, Size size = const Size(412, 892), double text = 1, String lang = 'id', String theme = 'light'}) async {
  await t.runAsync(() => bootApp({...sample(), 'hsk16_theme': '"$theme"', 'xc_onb': '1'}, lang: lang));
  app.ttsTest = voice;
  Native.I.ttsTest = voice ? 'ready' : 'missing';
  app.note['back'] = app.lm.today();
  MockBank.testBank = bank();
  t.view.devicePixelRatio = 2;
  t.view.physicalSize = size * 2;
  t.platformDispatcher.textScaleFactorTestValue = text;
  app.deviceCores = 8;
  app.startPaper(L, short: short);
  await t.pumpWidget(const XueCiApp());
  await st(t, 6);
}

Future<void> close(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 8));
  t.platformDispatcher.clearAllTestValues();
  t.view.reset();
}

Future<void> shot(WidgetTester t, String n) async {
  await t.runAsync(() => Future.delayed(const Duration(milliseconds: 120)));
  await st(t, 3);
  await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/px-$n.png'));
}

/// the screen's own state
dynamic state(WidgetTester t) => t.state(find.byType(PaperScreen));

/// goes to the first page of kind [k], wherever it is
Future<void> goKind(WidgetTester t, String k) async {
  final r = runOf(t);
  for (final (si, s) in r.secs.indexed) {
    for (final (pi, p) in s.pages.indexed) {
      if (p.u.k != k) continue;
      while (r.si < si) {
        if (find.text(app.t.mkPartGo).evaluate().isNotEmpty) await tap(t, app.t.mkPartGo);
        _now += r.sec.sec * 1000 + 1000; // the section's time runs out
        await t.pump(const Duration(seconds: 1));
        await st(t);
      }
      if (find.text(app.t.mkPartGo).evaluate().isNotEmpty) await tap(t, app.t.mkPartGo);
      while (r.pi < pi) {
        final b = find.text(app.t.ppNext);
        await t.tap(b.last, warnIfMissed: false);
        await st(t, 3);
      }
      return;
    }
  }
  fail('no page of kind $k');
}

void main() {
  setUpAll(() async {
    splashOn = false;
    paperSeed = 7;
    paperNow = () => _now;
    await loadFonts();
  });
  setUp(() => _now = 1000000);

  test('every picture and every instruction has its words in four languages', () {
    final files = {for (final f in Directory('assets/scenes').listSync()) f.path.split('/').last.replaceAll('.webp', '')};
    expect(sceneNames.keys.toSet(), files);
    for (final e in sceneNames.entries) {
      expect(e.value.split('|').where((x) => x.trim().isNotEmpty).length, 4, reason: e.key);
    }
    for (final parts in paperPlan.values) {
      for (final p in parts) {
        for (final l in const ['id', 'en', 'th', 'vi']) {
          expect(PaperCopy(l).how(p.zh), isNotEmpty, reason: '${p.zh} $l');
        }
      }
    }
  });

  testWidgets('no sentence or word twice in one paper', (t) async {
    await t.runAsync(() => bootApp(sample(), lang: 'id'));
    final b = bank();
    String han(String s) => s.replaceAll(RegExp('[^\u4e00-\u9fff]'), '');
    for (final L in paperPlan.keys) {
      app.note.remove('mku');
      var twice = 0;
      final what = <String>{};
      for (var k = 0; k < 40; k++) {
        final r = buildPaper(b, L);
        if (k.isEven) paperSeen(r);
        final seen = <String>{};
        for (final s in r.secs) {
          for (final p in s.pages) {
            final here = <String>{
              for (final l in p.u.say) if (l.w != '问') han(l.z),
              if (p.u.word.isNotEmpty) p.u.word,
              for (final i in p.qi)
                if (p.u.qs.isNotEmpty && !const {'ins', 'form'}.contains(p.u.k)) ...[
                  for (final l in splitTalk(p.u.qs[i].z)) han(l),
                  p.u.qs[i].hz,
                ],
            }..removeWhere((x) => x.length < 4 && !const {'mk', 'py', 'tf'}.contains(p.u.k) || x.isEmpty);
            for (final x in here) {
              if (!seen.add(x)) {
                twice++;
                what.add(x);
              }
            }
          }
        }
      }
      expect(twice, 0, reason: 'level $L: $what');
    }
    await t.pump(const Duration(seconds: 2));
  });

  testWidgets('an essay: part marks, and no gift for words alone or for the same line over and over', (t) async {
    await t.runAsync(() => bootApp(sample(), lang: 'id'));
    final u = bank().of(5, 'es').first;
    double m(String x) => paperEssayMark(u, x).mark;
    expect(m(u.ex.first), 1);
    expect(m(u.words.join('，')), lessThan(.15), reason: 'the words alone');
    expect(m('${u.words.join()}。' * 20), lessThan(.2), reason: 'one line twenty times');
    expect(m('好' * 200), lessThan(.2));
    final halfway = u.ex.first.substring(0, u.ex.first.length ~/ 2);
    expect(m(halfway), inInclusiveRange(.25, .8));
    expect(m(''), 0);
    // BCT: the letter copied out of the task is not an answer
    final l = bank().of(102, 'el').first;
    expect(paperEssayMark(l, l.text.replaceAll('/', '。')).mark, lessThan(.3));
    expect(paperEssayMark(l, l.ex.first).mark, 1);
  });

  testWidgets('the short paper opens short, asks one essay and takes about half an hour', (t) async {
    await open(t, 5, short: true);
    var r = runOf(t);
    expect(r.short, isTrue);
    for (final L in const [5, 6, 102]) {
      r = buildPaper(bank(), L, short: true);
      expect(r.secs.last.n, 1, reason: '$L');
      final min = r.secs.fold(0, (a, s) => a + s.sec) / 60;
      expect(min, inInclusiveRange(20, 55), reason: '$L: $min');
    }
    await close(t);
  });

  testWidgets('no Chinese voice: no listening section, a score of the others', (t) async {
    await open(t, 1, voice: false);
    final r = runOf(t);
    expect([for (final s in r.secs) s.k], ['read']);
    expect(find.text(app.pap.noEar), findsOneWidget);
    for (final p in r.secs.first.pages) {
      for (final i in p.qi) {
        r.ans[p.key(i)] = paperAnswer(p, i);
      }
    }
    expect(paperScore(r).total, 100);
    expect(paperScore(r).max, 100);
    await shot(t, 'novoice');
    // the voice arrives while the page is open
    app.ttsTest = true;
    Native.I.ttsTest = 'ready';
    app.changed();
    await st(t);
    expect([for (final s in runOf(t).secs) s.k], ['listen', 'read']);
    await close(t);
  });

  testWidgets('leaving keeps the paper: the same page, answers, plays and time', (t) async {
    await open(t, 3);
    await tap(t, app.t.mkStart);
    expect(Native.I.awake, isTrue);
    await tap(t, app.t.mkPartGo);
    await tap(t, 'A');
    final r = runOf(t);
    final first = r.page.u.id;
    expect(r.plays[first], 1);
    await tap(t, app.t.ppNext);
    _now += 90 * 1000;
    // the way back asks; "keep going" changes nothing
    app.backHook!();
    await st(t);
    expect(find.text(app.pap.leaveT), findsOneWidget);
    await shot(t, 'leave');
    await tap(t, app.pap.leaveStay);
    expect(app.screen, 'paper');
    app.backHook!();
    await st(t);
    await tap(t, app.pap.leaveGo);
    expect(app.screen, 'exam');
    expect(Native.I.awake, isFalse);
    expect(app.lm.mocks.where((m) => m[1] == 3 && m[0] == app.lm.now()), isEmpty);
    await st(t, 6);
    await shot(t, 'half-row');
    // an hour later
    _now += 3600 * 1000;
    await t.tap(find.textContaining('${app.pap.halfT}: HSK 3'));
    await st(t, 6);
    await shot(t, 'half-intro');
    await tap(t, app.pap.goOn);
    final b = runOf(t);
    expect(b.pi, 1);
    expect(b.ans, r.ans);
    expect(b.done(), 1);
    expect((state(t).left as int), closeTo(b.sec.sec - 90, 1));
    // back on the first page: its recording does not start again by itself, and the play is spent
    await t.tap(find.text(app.t.ppPrev));
    await st(t);
    expect(b.page.u.id, first);
    expect(b.plays[first], 1);
    await close(t);
  });

  testWidgets('out of sight: the clock stands still and a cut recording is given back', (t) async {
    await open(t, 4);
    await tap(t, app.t.mkStart);
    await tap(t, app.t.mkPartGo);
    final r = runOf(t);
    final id = r.page.u.id;
    expect(r.plays[id], 1);
    (state(t) as dynamic).playingForTest();
    _now += 10 * 1000;
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await t.pump();
    expect(PaperKeep.half(4)!['t'], 10);
    _now += 600 * 1000;
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pump(const Duration(seconds: 1));
    expect((state(t).left as int), closeTo(r.sec.sec - 10, 1));
    expect(r.plays[id], 0, reason: 'the play cut off does not count');
    await close(t);
  });

  testWidgets('the end of a section asks while something is open; two quick taps do not end it', (t) async {
    await open(t, 1);
    await tap(t, app.t.mkStart);
    await tap(t, app.t.mkPartGo);
    final r = runOf(t);
    final n = r.sec.pages.length;
    while (r.pi < n - 2) {
      await tap(t, app.t.ppNext);
    }
    // everything answered but the last page: a double tap on Next only turns the page
    final b = t.getCenter(find.text(app.t.ppNext).last);
    await t.tapAt(b);
    await t.pump(const Duration(milliseconds: 60));
    await t.tapAt(b);
    await st(t);
    expect(r.pi, n - 1);
    expect(find.text(app.pap.endT), findsNothing);
    await tap(t, app.t.ppEndSec);
    expect(find.text(app.pap.endT), findsOneWidget);
    expect(r.si, 0);
    await shot(t, 'end-ask');
    await tap(t, app.pap.endSee);
    expect(find.text(app.t.ppSheet), findsOneWidget);
    await t.tap(find.text('1').first);
    await st(t);
    expect(r.pi, 0);
    // all answered: it ends at once
    for (final p in r.sec.pages) {
      for (final i in p.qi) {
        r.ans[p.key(i)] = paperAnswer(p, i);
      }
    }
    while (r.pi < n - 1) {
      await tap(t, app.t.ppNext);
    }
    await tap(t, app.t.ppEndSec);
    expect(r.si, 1);
    await close(t);
  });

  testWidgets('a blank paper is not recorded; one with answers is, and its review opens again', (t) async {
    await open(t, 1);
    final before = app.lm.mocks.length;
    await tap(t, app.t.mkStart);
    Future<void> runOut() async {
      final r = runOf(t);
      while (!r.finished) {
        await tap(t, app.t.mkPartGo);
        _now += r.sec.sec * 1000 + 1000;
        await t.pump(const Duration(seconds: 1));
        await st(t);
      }
    }

    await runOut();
    expect(app.lm.mocks.length, before);
    expect(find.text(app.pap.blank), findsOneWidget);
    expect(PaperKeep.half(1), isNull);
    await tap(t, app.dna.again);
    await tap(t, app.t.mkStart);
    final r = runOf(t);
    final pg = r.secs.first.pages.first;
    r.ans[pg.key(pg.qi.first)] = paperAnswer(pg, pg.qi.first);
    await runOut();
    expect(app.lm.mocks.length, before + 1);
    // the reading left blank is no weak kind
    expect((app.lm.mocks.last[7] as Map).keys, isNot(contains('rq')));
    // the redo is numbered 1–n
    await t.tap(find.text(app.dna.redo(r.total - 1)));
    await st(t);
    expect(runOf(t).redo, isTrue);
    expect(runOf(t).secs.first.pages.first.first, 1);
    app.go('exam');
    await st(t, 6);
    final row = '${app.lm.mocks.last[2]}/${app.lm.mocks.last[3]}';
    await t.ensureVisible(find.text(row).last);
    await st(t);
    await t.tap(find.text(row).last);
    await st(t, 6);
    expect(app.screen, 'paper');
    expect(find.text(app.dna.adviceT), findsOneWidget);
    expect(runOf(t).ans, r.ans);
    expect(app.lm.mocks.length, before + 1, reason: 'reading it again saves nothing');
    await close(t);
  });

  testWidgets('choosing a simulation level leaves the word list where it is', (t) async {
    await open(t, 1);
    final was = app.level;
    app.simLv = was == 1 ? 2 : 1; // (one of theirs: what is above is closed)
    expect(app.levelOpen(app.simLv), isTrue);
    app.go('exam');
    await st(t, 6);
    expect(find.text(app.t.exSim(app.simLv)), findsOneWidget);
    expect(app.level, was);
    await close(t);
  });

  testWidgets('TalkBack: a picture says what it shows, true-or-false can be answered', (t) async {
    final h = t.ensureSemantics();
    await open(t, 101);
    await tap(t, app.t.mkStart);
    await tap(t, app.t.mkPartGo);
    final pg = runOf(t).page;
    expect(pg.u.k, 'tf');
    expect(find.bySemanticsLabel(RegExp(RegExp.escape(app.pap.scene(pg.u.qs[pg.qi[0]].img)))), findsWidgets);
    expect(find.bySemanticsLabel(RegExp('^${pg.first}, ${RegExp.escape(app.t.ppTrue)}')), findsOneWidget);
    await goKind(t, 'pq');
    final q = runOf(t).page.u;
    for (final o in q.img) {
      expect(find.bySemanticsLabel(app.pap.pic(o.a, app.pap.scene(o.z))), findsOneWidget);
    }
    h.dispose();
    await close(t);
  });

  // every writing field above the keyboard, on a small phone, a phone lying down and a usual one
  for (final (n, size, kb, text) in [
    ('small', const Size(360, 640), 300.0, 1.3),
    ('lying', const Size(800, 360), 190.0, 1.0),
    ('usual', const Size(412, 892), 300.0, 1.0),
  ]) {
    for (final (L, k) in [(3, 'py'), (3, 'mk'), (5, 'es'), (5, 'el'), (102, 'es'), (102, 'el')]) {
      testWidgets('typing $n $L $k', (t) async {
        await open(t, L, size: size, text: text);
        await tap(t, app.t.mkStart);
        await goKind(t, k);
        final f = find.byType(EditableText).first;
        await t.showKeyboard(f);
        t.view.viewInsets = FakeViewPadding(bottom: kb * 2);
        await st(t);
        await t.enterText(f, '我觉得今天很好');
        await st(t, 6);
        final box = t.getRect(f);
        final top = n == 'lying' ? 56.0 : 60.0, end = size.height - kb;
        final seen = box.intersect(Rect.fromLTRB(0, top, size.width, end));
        expect(seen.height, greaterThan(24), reason: '$box in $top–$end');
        expect(FocusManager.instance.primaryFocus?.context, isNotNull);
        expect(runOf(t).ans.values, contains('我觉得今天很好'));
        await shot(t, 'kb-$n-$L-$k');
        // the keyboard away: the buttons are back
        t.view.viewInsets = FakeViewPadding.zero;
        await st(t);
        expect(find.text(app.t.ppNext).evaluate().isNotEmpty || find.text(app.t.ppEndAll).evaluate().isNotEmpty, isTrue);
        await close(t);
      });
    }
  }

  // the pages that were cut: a phone lying down, and 160 % text on a small one
  for (final (n, size, text, lang) in [
    ('lying', const Size(800, 360), 1.0, 'id'),
    ('big', const Size(360, 640), 1.6, 'vi'),
    ('usual', const Size(412, 892), 1.0, 'id'),
  ]) {
    for (final (L, k) in [(1, 'pq'), (1, 'pic'), (1, 'dq'), (1, 'picr'), (1, 'pair'), (3, 'mq'), (6, 'ins'), (102, 'ins'), (102, 'mt'), (101, 'tf'), (4, 'ord'), (4, 'rq')]) {
      testWidgets('page $n $L $k', (t) async {
        await open(t, L, size: size, text: text, lang: lang);
        await tap(t, app.t.mkStart);
        await goKind(t, k);
        final r = runOf(t), pg = r.page;
        if (k == 'ins') {
          // the first two gaps filled, the third is next
          for (final a in ['A', 'B']) {
            await t.ensureVisible(find.text(a).last);
            await st(t, 2);
            await t.tap(find.text(a).last);
            await st(t, 2);
          }
          expect(r.ans[pg.key(0)], 'A');
          expect(r.ans[pg.key(1)], 'B');
          expect(state(t).active, 2);
        }
        if (n == 'lying' && (k == 'pq' || k == 'dq')) {
          for (final a in ['A', 'B', 'C']) {
            expect(t.getRect(find.text(a).last).bottom, lessThan(360), reason: 'choice $a is on the page');
          }
        }
        if (n == 'lying' && k == 'pic') expect(t.getRect(find.text('E').last).bottom, lessThan(360));
        await shot(t, '$n-$L-$k');
        expect(t.takeException(), isNull);
        await close(t);
      });
    }
  }

  testWidgets('the result says what an essay\'s mark stands on', (t) async {
    await open(t, 5, voice: false);
    await tap(t, app.t.mkStart);
    final r = runOf(t);
    final pg = r.secs.last.pages.firstWhere((p) => p.u.k == 'es');
    final ex = pg.u.ex.first;
    r.ans[pg.key(0)] = ex.substring(0, ex.length ~/ 2);
    while (!r.finished) {
      await tap(t, app.t.mkPartGo);
      _now += r.sec.sec * 1000 + 1000;
      await t.pump(const Duration(seconds: 1));
      await st(t);
    }
    final m = paperEssayMark(pg.u, r.ans[pg.key(0)]!);
    final line = find.text(app.pap.essay((m.mark * 100).round(), m.used, m.of, m.han, m.min, m.sents));
    // the writing's own missed questions: its row opens them
    final head = find.text('Menulis').last;
    await t.ensureVisible(head);
    await st(t);
    if (line.evaluate().isEmpty) await t.tap(head);
    await st(t);
    await t.ensureVisible(line);
    await st(t);
    expect(line, findsOneWidget);
    await shot(t, 'essay-result');
    await close(t);
  });

  testWidgets('a group page brings the next open question into view', (t) async {
    await open(t, 2, size: const Size(360, 640), text: 1.3);
    await tap(t, app.t.mkStart);
    await goKind(t, 'gap');
    final r = runOf(t), pg = r.page;
    for (final a in ['A', 'B', 'C', 'D']) {
      await t.ensureVisible(find.text(a).last);
      await st(t, 2);
      await t.tap(find.text(a).last);
      await st(t, 3);
    }
    expect(state(t).active, 4);
    final row = t.getRect(find.text('${pg.first + 4}').last);
    expect(row.top, greaterThan(60));
    expect(row.bottom, lessThan(420), reason: '$row');
    await shot(t, 'group-next');
    await close(t);
  });
}
