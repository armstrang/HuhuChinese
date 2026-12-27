// The audit of 27 Dec 2026: a swipe that goes back to where it began, Home's bar on a narrow phone lying down, where a
// note stands, the goal's choices for TalkBack, rewards earned on the way, words that are never cut.
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/flat_i18n.dart';
import 'package:xueci/app/laoshi.dart';
import 'package:xueci/app/laoshi_coach_i18n.dart';
import 'package:xueci/app/laoshi_counsel.dart';
import 'package:xueci/ui/first_lesson.dart';
import 'package:xueci/ui/goal.dart' show openGoal;
import 'package:xueci/ui/live.dart' show quizAutoOn;
import 'package:xueci/ui/motion.dart' show fadeSwap;
import 'package:xueci/ui/run_view.dart' show OptBtn;
import 'package:xueci/ui/shell.dart' show navKey;
import 'package:xueci/ui/stage.dart' show pagerPos;
import 'package:xueci/ui/widgets.dart' show gluePieces;
import 'package:xueci/ui/write_sheet.dart' show openWriteSheet;

import 'dna_test.dart' show close, open, steps;
import 'peta_bab_test.dart' show boot;
import 'screens_test.dart' show loadFonts;

const _phone = Size(412, 892);

/// every line of text on the screen that ends in "…"
Iterable<String> cut(WidgetTester t) sync* {
  for (final e in find.byType(RichText).evaluate()) {
    final r = e.renderObject;
    if (r is RenderParagraph && r.attached && r.hasSize && r.didExceedMaxLines) yield r.text.toPlainText();
  }
}

void main() {
  setUpAll(loadFonts);

  testWidgets('a switcher whose child goes, comes back and goes again before the fade is over', (t) async {
    final on = ValueNotifier(true);
    await t.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: ValueListenableBuilder(
        valueListenable: on,
        builder: (c, v, _) => AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          transitionBuilder: fadeSwap,
          child: v ? const SizedBox(key: ValueKey('float'), width: 20, height: 20) : const SizedBox.shrink(),
        ),
      ),
    ));
    for (final v in [false, true, false, true, false]) {
      on.value = v;
      await t.pump(const Duration(milliseconds: 30));
      expect(t.takeException(), isNull);
    }
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const ValueKey('float')), findsNothing);
  });

  group('swiping between the tabs', () {
    Future<void> alive(WidgetTester t, String why) async {
      expect(pagerPos.value, -1, reason: '$why: nothing is held any more');
      quizAutoOn = true;
      addTearDown(() => quizAutoOn = false);
      app.go('quiz');
      await steps(t, 40);
      final it = app.runner.run!.cur!;
      app.runner.qAnswer(it, it.words!.indexOf(it.d));
      await steps(t, 100);
      expect(identical(app.runner.run!.cur, it), isFalse, reason: '$why: the next question comes by itself');
      expect(TickerMode.valuesOf(t.element(find.byType(OptBtn).first)).enabled, isTrue, reason: why);
      quizAutoOn = false;
      await close(t);
    }

    testWidgets('back to where it began, the pages move on as before', (t) async {
      await boot(t);
      await open(t, _phone, 1, () => app.go('hskk'));
      final g = await t.startGesture(const Offset(200, 300));
      for (final d in const [-30.0, -32.0, 32.0, 30.0]) {
        await g.moveBy(Offset(d, 0));
        await t.pump(const Duration(milliseconds: 16));
      }
      await g.up();
      await steps(t, 40);
      expect(app.screen, 'hskk');
      await alive(t, 'back to zero');
    });

    testWidgets('a tap while the pages still move is not lost', (t) async {
      await boot(t);
      await open(t, _phone, 1, () => app.go('home'));
      final g = await t.startGesture(const Offset(300, 300));
      for (var i = 0; i < 3; i++) {
        await g.moveBy(const Offset(-24, 0));
        await t.pump(const Duration(milliseconds: 16));
      }
      await g.up();
      await t.pump(const Duration(milliseconds: 32));
      app.go('quiz');
      await steps(t, 40);
      expect(app.screen, 'quiz');
      await alive(t, 'a page opened in the middle of a swipe');
    });
  });

  testWidgets('a phone lying down: everything in Home\'s bar stays inside its half', (t) async {
    await boot(t);
    for (final size in const [Size(640, 360), Size(672, 360), Size(740, 360), Size(892, 412)]) {
      await open(t, size, 1, () => app.go('home'));
      expect(t.takeException(), isNull, reason: '$size');
      final gear = t.getRect(find.bySemanticsLabel(app.t.setT).first);
      expect(gear.right, lessThanOrEqualTo(size.width * .54), reason: '$size: the settings stay in the scenery\'s half');
      expect(gear.width, greaterThanOrEqualTo(40), reason: '$size');
      await close(t);
    }
  });

  testWidgets('a note never covers the question of the first lessons', (t) async {
    await boot(t);
    await open(t, _phone, 1, () => app.go('home'));
    openStage0Lesson(navKey.currentContext!, 0);
    await steps(t, 24);
    app.toastV.value = (msg: 'Catatan singkat', id: 9000, ms: 2000);
    await steps(t, 12);
    // (the page has a host of its own; the shell's stands under it)
    final top = t.getRect(find.text('Catatan singkat').last);
    expect(top.top, lessThan(90), reason: 'over the head of the page');
    app.toastV.value = null;
    await close(t);
  });

  testWidgets('the goal\'s choices: the name, the tap and what is chosen are one thing for TalkBack', (t) async {
    final sem = t.ensureSemantics();
    await boot(t);
    await open(t, _phone, 1, () => app.go('home'));
    openGoal(navKey.currentContext!, false);
    await steps(t, 24);
    // (a button without a name stood beside each name)
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
    sem.dispose();
    await close(t);
  });

  testWidgets('the Collection gives what is already earned when it opens', (t) async {
    await boot(t);
    await open(t, _phone, 1, () => app.go('home'));
    final before = app.rw.got.length;
    app.go('koleksi');
    await steps(t, 24);
    expect(app.rw.got.length, greaterThan(before), reason: 'the sample has practised for weeks');
    await close(t);
  });

  testWidgets('writing practice: no tool is cut, in any language, with large text', (t) async {
    for (final lang in const ['id', 'en', 'th', 'vi']) {
      for (final (size, scale) in const [(Size(360, 680), 1.0), (Size(360, 680), 1.6), (Size(780, 360), 1.3)]) {
        await boot(t, lang: lang);
        await open(t, size, scale, () => app.go('home'));
        openWriteSheet(navKey.currentContext!, hanzi: '学习', pinyin: 'xuéxí', meaning: 'belajar');
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
        await steps(t, 24);
        expect(t.takeException(), isNull, reason: '$lang $size $scale');
        for (final w in [app.t.wrPlay, app.t.wrOutline, app.t.wrClear]) {
          expect(find.text(w), findsOneWidget, reason: '$lang $size $scale: $w');
          expect(cut(t), isNot(contains(w)), reason: '$lang $size $scale');
        }
        await close(t);
      }
    }
  });

  testWidgets('a phone lying down: an answered question never runs over its half', (t) async {
    for (final lang in const ['th', 'vi']) {
      for (final type in const ['m', 'f', 's', 'c', 't']) {
        await boot(t, lang: lang);
        await open(t, const Size(740, 360), 1, () {
          app.qType = type;
          app.go('quiz');
        });
        for (var k = 0; k < 3; k++) {
          final it = app.runner.run!.cur!;
          final n = it.words?.length ?? it.tones?.length ?? 0;
          if (n > 0) app.runner.qAnswer(it, it.words == null ? k % n : (it.words!.indexOf(it.d) + 1) % n);
          await steps(t, 14);
          expect(t.takeException(), isNull, reason: '$lang $type $k');
          app.runner.next();
          await steps(t, 14);
        }
        await close(t);
      }
    }
  });

  testWidgets('BCT Home with large text on a small phone keeps its four practices over the tab bar', (t) async {
    await boot(t, lang: 'vi');
    app.study = 'bct';
    await open(t, const Size(360, 680), 1.6, () => app.go('home'));
    final last = t.getRect(find.text(app.t.gram).last);
    expect(last.bottom, lessThan(680 - 10 - 54), reason: 'the last row of tiles');
    app.study = 'hsk';
    await close(t);
  });

  test('a closing mark never starts a line, an opening one never ends it', () {
    Widget w(String s) => Text(s, textDirection: TextDirection.ltr);
    List<int> sizes(String line) => [
      for (final x in gluePieces([for (final c in line.characters) (c, w(c))])) x is Row ? x.children.length : 1,
    ];
    expect(sizes('你好吗？'), [1, 1, 2]);
    expect(sizes('他说：“好。”'), [1, 2, 4]);
    expect(sizes('你好'), [1, 1]);
  });

  testWidgets('what is new has its five pages in every language', (t) async {
    for (final lang in const ['id', 'en', 'th', 'vi']) {
      await boot(t, lang: lang);
      expect(app.t.news.length, 5, reason: lang);
      expect(FlatCopy(lang).map, isNotEmpty);
    }
  });

  testWidgets('a problem talked over with Huhu Laoshi: real percentages, one page back at a time', (t) async {
    await boot(t);
    for (final lang in const ['id', 'en', 'th', 'vi']) {
      app.lang = lang;
      final snap = LaoshiEngine.compute(app);
      for (final x in LaoshiCounsel.topics(app, snap, bct: false)) {
        final c = LaoshiCounsel.clarify(app, snap, x.id);
        for (final text in [c.dataMirror, for (final o in c.options) LaoshiCounsel.prescribe(app, snap, x.id, o.id).diagnosis]) {
          for (final m in RegExp(r'(\d+)%').allMatches(text)) {
            expect(int.parse(m.group(1)!), lessThanOrEqualTo(100), reason: '$lang ${x.id}: $text');
          }
        }
      }
    }
    app.lang = 'id';
    await open(t, _phone, 1, () => app.go('laoshi'));
    await steps(t, 14);
    final first = LaoshiCounsel.topics(app, LaoshiEngine.compute(app), bct: false).firstWhere((x) => x.suggested);
    final cc = CounselCopy('id');
    Future<void> tap(Finder f) async {
      await t.ensureVisible(f);
      await steps(t, 4);
      await t.tap(f);
      await steps(t, 20);
    }

    await tap(find.text(CoachCopy('id').qMore));
    expect(find.text(cc.fitsNow), findsOneWidget);
    await tap(find.text(first.title));
    final c = LaoshiCounsel.clarify(app, LaoshiEngine.compute(app), first.id);
    expect(find.text(c.question), findsOneWidget);
    await tap(find.text(c.options.first.label));
    expect(find.text(cc.tryThis), findsOneWidget);
    // the phone's back goes one page at a time
    await t.binding.handlePopRoute();
    await steps(t, 20);
    expect(find.text(c.question), findsOneWidget);
    await t.binding.handlePopRoute();
    await steps(t, 20);
    expect(find.text(cc.fitsNow), findsOneWidget);
    await t.binding.handlePopRoute();
    await steps(t, 20);
    expect(find.text(cc.fitsNow), findsNothing);
    expect(LaoshiCounsel.activePact(app), isNull, reason: 'looking changes nothing');
    await close(t);
  });
}
