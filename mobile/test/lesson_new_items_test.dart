// The three item types put back before release (plan v10.4, Josh approved mockup v10.4): Cari di adegan (识, find
// the chapter's things in its place picture), Pesan singkat (懂, a phone message from the cast, what it says, then
// 你's reply) and Kejutan (懂, the new moment's line heard first, then answered). Built from what the lesson files
// have today (`spot:`, `msg:`/`reply:`, `new:`/`nkw:`), counted over every chapter.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/chapter_quiz.dart';
import 'package:xueci/app/lesson.dart';
import 'package:xueci/app/me.dart' show Me;
import 'package:xueci/app/native.dart';
import 'package:xueci/app/syllabus.dart';
import 'package:xueci/ui/art_img.dart';
import 'package:xueci/ui/glass.dart' show noBlur, Press;
import 'package:xueci/ui/lesson/answers.dart';
import 'package:xueci/ui/lesson/common.dart' show Bubble, PhoneMsg, LessonPic, lessonCanHear;
import 'package:xueci/ui/lesson/scene_find.dart';
import 'package:xueci/ui/lesson/stage_flow.dart';
import 'package:xueci/ui/shell.dart' show XueCiApp;

import 'lesson_shots_test.dart' show openLesson;
import 'lesson_test.dart' show bootLesson, chapter;
import 'screens_test.dart' show loadFonts, sample;

final _scene = File('test/fixtures/art/scene-h1-01.webp').readAsBytesSync();

/// the lesson file as the app reads it: 你's tokens filled
LessonBook _realBook() => LessonBook(
      LessonBook.parseBlocks(Me.filler(app).fillTree(json.decode(File('assets/data/lesson.json').readAsStringSync()))),
      const {},
    );

StageScreenState _st(WidgetTester t) => t.state<StageScreenState>(find.byType(StageScreen));

Future<void> _pumps(WidgetTester t, [int n = 6]) async {
  for (var k = 0; k < n; k++) {
    await t.pump(const Duration(milliseconds: 200));
  }
}

Future<void> _tapText(WidgetTester t, String s) async {
  app.toastV.value = null;
  await t.pump();
  final f = find.text(s);
  await t.ensureVisible(f.first);
  await t.pump();
  await t.tap(f.first, warnIfMissed: false);
  await _pumps(t, 3);
}

void main() {
  setUpAll(() async {
    noBlur = true;
    await loadFonts();
  });
  tearDown(() {
    ArtStore.testIndex = null;
    ArtStore.testRead = null;
  });

  test('every chapter: where each new item is built, and what it holds', () async {
    final a = await bootLesson();
    final book = LessonBook.cur = _realBook();
    final no = <String, List<String>>{'scene': [], 'msg': [], 'surprise': []};
    var chapters = 0;
    for (var lv = 1; lv <= 6; lv++) {
      for (final ch in SyllabusEngine.chaptersFor(a, lv)) {
        final l = LessonBuilder.build(a, ch, book: book);
        if (l == null) continue;
        chapters++;
        // 识: the find in the picture comes first, and only with the picture there
        final kata = ChapterQuiz.stage(a, l, LStage.kata, seed: 3, canSee: true);
        final sc = kata.items.where((x) => x.kind == QKind.scene).firstOrNull;
        expect(ChapterQuiz.stage(a, l, LStage.kata, seed: 3).items.any((x) => x.kind == QKind.scene), isFalse,
            reason: '${ch.id}: no picture, no find');
        if (sc == null) {
          no['scene']!.add(ch.id);
          expect(l.spots.length, lessThan(ChapterQuiz.sceneLeast), reason: ch.id);
        } else {
          expect(kata.items.first.kind, QKind.scene, reason: '${ch.id}: the quick win first');
          expect(sc.pieces.length, inInclusiveRange(ChapterQuiz.sceneLeast, ChapterQuiz.sceneMost));
          expect(l.spots.keys, containsAll(sc.pieces), reason: ch.id);
          expect(sc.pieces.toSet().length, sc.pieces.length);
          expect(kata.items.length, lessThanOrEqualTo(ChapterQuiz.kataMost + 1));
        }
        // 懂: a message on the phone and a surprise to answer
        final paham = ChapterQuiz.stage(a, l, LStage.paham, seed: 3);
        final m = paham.items.where((x) => x.kind == QKind.msg).firstOrNull;
        if (m == null) {
          no['msg']!.add(ch.id);
        } else {
          expect(m.ask, l.block.msg!.zh);
          expect(m.opts.length, 3);
          expect(m.opts[m.ans], l.block.msg!.trIn(a.lang));
          expect(m.opts.toSet().length, 3, reason: '${ch.id}: three different messages');
          expect(m.claim, l.block.reply?.zh ?? '');
        }
        final s = paham.items.where((x) => x.kind == QKind.surprise).firstOrNull;
        if (s == null) {
          no['surprise']!.add(ch.id);
        } else {
          expect(s.ask, l.situation.prompt.zh);
          expect(s.task, same(l.situation));
          expect(s.opts, isEmpty);
          // the example answer (nreply) says every keyword and is right
          final model = l.situation.model.zh;
          expect(model, isNotEmpty, reason: '${ch.id}: nreply');
          if (lv <= 2) {
            // HSK 1–2: built from tiles (27 Dec 2026), in any order that says the same
            expect(s.pieces.length, greaterThan(1), reason: ch.id);
            expect(paham.isRight(s, text: s.pieces.join()), isTrue, reason: ch.id);
            expect(paham.isRight(s, text: s.pieces.first), isFalse, reason: ch.id);
          } else {
            expect(s.pieces, isEmpty, reason: ch.id);
            expect(paham.isRight(s, text: model), isTrue, reason: ch.id);
            // its keywords answer it
            expect(paham.isRight(s, text: l.situation.kw.join()), isTrue, reason: ch.id);
          }
          // 写 no longer asks the same moment again
          final rk = ChapterQuiz.stage(a, l, LStage.rangkai, seed: 3);
          expect(rk.items.where((x) => x.task == l.situation || x.sub == l.situation.prompt.zh), isEmpty, reason: ch.id);
        }
        expect(paham.items.length, lessThanOrEqualTo(ChapterQuiz.pahamMostOf(l)));
      }
    }
    // counted for the report: chapters where the content is too thin today
    // ignore: avoid_print
    print('new items: $chapters chapters; no scene ${no['scene']}; no msg ${no['msg']}; no surprise ${no['surprise']}');
    expect(chapters, greaterThanOrEqualTo(96));
    expect(no['msg'], isEmpty);
    expect(no['surprise'], isEmpty);
    expect(no['scene'], isEmpty, reason: 'every chapter has three drawn spots (content 93e5b08)');
  });

  test('a find is right with one miss at most; its words are graded by meaning', () async {
    final a = await bootLesson();
    final l = LessonBuilder.build(a, chapter(a, 'h1-01'), book: _realBook())!;
    final q = ChapterQuiz.stage(a, l, LStage.kata, seed: 3, canSee: true);
    final sc = q.items.first;
    expect(sc.kind, QKind.scene);
    expect(q.isRight(sc, text: '1' * sc.pieces.length), isTrue);
    expect(q.isRight(sc, text: '0${'1' * (sc.pieces.length - 1)}'), isTrue);
    expect(q.isRight(sc, text: '00${'1' * (sc.pieces.length - 2)}'), isFalse);
    final before = a.lm.allLog().length;
    q.answer(0, text: ChapterQuiz.marks([for (final _ in sc.pieces) true]));
    expect(a.lm.allLog().length, greaterThan(before), reason: 'the found words are graded');
    // a review round keeps it whole
    final back = QItem.fromJson(a, l, sc.toJson(l))!;
    expect(back.kind, QKind.scene);
    expect(back.pieces, sc.pieces);
  });

  testWidgets('Cari di adegan on screen: the word, the picture, a tap per word; the marks', (t) async {
    final l = await _open(t, 'h1-01', 0, art: true);
    final s = _st(t);
    expect(s.q.kind, QKind.scene, reason: 'the find comes first');
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await _pumps(t, 4);
    expect(find.byType(LessonPic), findsOneWidget);
    await _shot(t, 'scene-find');
    final box = t.state<SceneFindBoxState>(find.byType(SceneFindBox));
    final targets = s.q.pieces;
    expect(l.spots.keys, containsAll(targets));
    // the first word found, the second missed, the rest found
    for (var k = 0; k < targets.length; k++) {
      box.tap(k == 1 ? targets.firstWhere((h) => h != targets[k]) : targets[k]);
      await t.pump();
    }
    await _pumps(t, 2);
    expect(box.right, [for (var k = 0; k < targets.length; k++) k != 1]);
    expect(s.ok, isTrue, reason: 'one miss is allowed');
    expect(s.quiz.first[0], isTrue);
    await _close(t);
  });

  testWidgets('no picture on the phone: no find, the stage starts with the words', (t) async {
    await _open(t, 'h1-01', 0);
    expect(_st(t).quiz.items.any((x) => x.kind == QKind.scene), isFalse);
    await _close(t);
  });

  testWidgets('Pesan singkat: the phone message, three meanings; 你\'s reply shows after the answer', (t) async {
    final l = await _open(t, 'h1-01', 7);
    final s = _st(t);
    expect(s.s, LStage.paham);
    await _skipTo(t, QKind.msg);
    expect(find.byType(PhoneMsg), findsOneWidget);
    expect(find.textContaining('{'), findsNothing, reason: "你's tokens are filled");
    // HSK 1: the pinyin always, once (in the phone, not again under it)
    expect(find.text(s.q.sub), findsOneWidget);
    expect(find.text(app.t.lsMsgReply), findsNothing, reason: 'the reply comes after the answer');
    await _shot(t, 'msg');
    final opts = find.descendant(of: find.byType(Choices), matching: find.byType(Press));
    expect(opts, findsNWidgets(3));
    await t.ensureVisible(opts.at(s.q.ans));
    await t.tap(opts.at(s.q.ans), warnIfMissed: false);
    await _pumps(t, 2);
    expect(s.ok, isTrue);
    expect(find.text(app.t.lsMsgReply), findsOneWidget);
    expect(find.text(l.block.reply!.zh), findsWidgets);
    await _shot(t, 'msg-reply');
    await _close(t);
  });

  testWidgets('Kejutan: the new moment\'s line, then an answer with its words', (t) async {
    final l = await _open(t, 'h1-01', 7);
    final s = _st(t);
    // the phone has a Mandarin voice
    Native.I.ttsTest = 'ready';
    app.ttsTest = true;
    addTearDown(() {
      app.ttsTest = false;
      Native.I.ttsTest = 'missing';
    });
    await _skipTo(t, QKind.surprise);
    expect(lessonCanHear(), isTrue);
    Finder line() => find.byWidgetPredicate((w) => w is Bubble && w.zh == l.situation.prompt.zh);
    // heard first: the line and its meaning stay hidden until the speaker is pressed
    expect(line(), findsNothing);
    expect(find.text(s.q.sub), findsNothing);
    await _shot(t, 'surprise');
    final play = find.byWidgetPredicate((w) => w is Press && w.label == app.t.lsSurpriseHear);
    await t.tap(play.first, warnIfMissed: false);
    await _pumps(t, 2);
    expect(line(), findsOneWidget);
    expect(find.text(s.q.sub), findsOneWidget, reason: 'its meaning once, in the bubble');
    await _shot(t, 'surprise-heard');
    // HSK 1: what to say is given, and it is built from tiles
    expect(find.text(app.t.lsClaimIs(l.situation.model.trIn(app.lang))), findsOneWidget);
    for (final piece in s.q.pieces) {
      final f = find.descendant(
        of: find.byType(PiecesBox),
        matching: find.byWidgetPredicate((w) => w is Press && w.label == piece && w.onTap != null),
      );
      await t.ensureVisible(f.last);
      await t.tap(f.last, warnIfMissed: false);
      await t.pump(const Duration(milliseconds: 60));
    }
    await _pumps(t, 2);
    expect(s.ok, isTrue, reason: 'its words answer the surprise');
    // the example answer shows in the feedback
    expect(find.textContaining(l.situation.model.zh), findsWidgets);
    await _shot(t, 'surprise-answered');
    await _close(t);
  });
}

Future<Lesson> _open(WidgetTester t, String id, int s6, {bool art = false}) async {
  t.view.physicalSize = const Size(412, 892) * 2.625;
  t.view.devicePixelRatio = 2.625;
  addTearDown(t.view.reset);
  if (art) {
    // the chapter's painting, as the APK carries it
    ArtStore.testIndex = {ArtImg.scenePath(id)};
    ArtStore.testRead = (p) async => p == ArtImg.scenePath(id) ? _scene : null;
  }
  await openLesson(t, id, 0, {...sample(), 'hsk16_theme': '"light"'}, book: _realBook);
  app.note['back'] = app.lm.today();
  app.note['sl'] = {id: (LessonMark(d: app.lm.today(), st: 0)..s6 = s6).toJson()};
  app.go('lesson');
  await t.pumpWidget(const XueCiApp());
  await _pumps(t);
  await _tapText(t, app.t.lsStStart);
  if (find.text(app.t.lsPolaGo).evaluate().isNotEmpty) await _tapText(t, app.t.lsPolaGo);
  return LessonBuilder.build(app, chapter(app, id), book: LessonBook.cur)!;
}

/// passes over the questions before one of [kind] (skipped, so wrong: only the screen is looked at)
Future<void> _skipTo(WidgetTester t, QKind kind) async {
  for (var k = 0; k < 12 && _st(t).q.kind != kind; k++) {
    await t.pump(const Duration(milliseconds: StageScreenState.typingMs + 100));
    await _tapText(t, app.t.lsSkipQ);
    await _tapText(t, app.t.lsNext);
  }
  expect(_st(t).q.kind, kind);
}

Future<void> _shot(WidgetTester t, String name) async {
  await t.pump(const Duration(milliseconds: 1000));
  app.toastV.value = null;
  await t.pump(const Duration(milliseconds: 700));
  await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/lesson-v104/$name.png'));
}

Future<void> _close(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 8));
}
