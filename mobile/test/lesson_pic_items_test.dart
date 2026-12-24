// The content team's picture items (content v2, mockup v8; content commit dbdedfd): Dengar & pilih gambar (识, a
// dialogue line heard, the picture of the word it says picked among three), Baca email / pengumuman (懂, HSK 4–6, the
// chapter's notice or email and its questions) and Gambar + kata → kalimat (写, HSK 4–6, a word picture and a given
// word typed into one sentence). Counted over every chapter, then looked at on screen.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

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
import 'package:xueci/ui/lesson/common.dart' show lessonCanHear;
import 'package:xueci/ui/lesson/pic_items.dart';
import 'package:xueci/ui/lesson/stage_flow.dart';
import 'package:xueci/ui/paper.dart' show PaperDoc;
import 'package:xueci/ui/shell.dart' show XueCiApp;

import 'lesson_shots_test.dart' show openLesson;
import 'lesson_test.dart' show bootLesson, chapter;
import 'screens_test.dart' show loadFonts, sample;

final _word = File('test/fixtures/art/word.webp').readAsBytesSync();

/// word pictures for the screenshots: real ones from the folder in PICART (rendered from content/art/words), else the
/// fixture picture for every word
Uint8List? _pic(String path) {
  final dir = Platform.environment['PICART'];
  if (dir != null) {
    final f = File('$dir/${path.split('/').last}');
    if (f.existsSync()) return f.readAsBytesSync();
  }
  return _word;
}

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

  test('every chapter: where each picture item is built, and what it holds', () async {
    final a = await bootLesson();
    final book = LessonBook.cur = _realBook();
    var chapters = 0, heard = 0, notices = 0, builds = 0, nqs = 0;
    for (var lv = 1; lv <= 6; lv++) {
      for (final ch in SyllabusEngine.chaptersFor(a, lv)) {
        final l = LessonBuilder.build(a, ch, book: book);
        if (l == null) continue;
        chapters++;
        final b = l.block;
        // 识: the lines heard, only with a voice, at most 2 (HSK 1–3) or 1 (HSK 4–6)
        final kata = ChapterQuiz.stage(a, l, LStage.kata, seed: 3, canSee: true);
        final ph = kata.items.where((x) => x.kind == QKind.picHear).toList();
        expect(ChapterQuiz.stage(a, l, LStage.kata, seed: 3, canHear: false).items.any((x) => x.kind == QKind.picHear),
            isFalse, reason: '${ch.id}: no voice, no line to hear');
        final most = lv >= 4 ? ChapterQuiz.picHearMostHigh : ChapterQuiz.picHearMost;
        expect(ph.length, b.picHear.length.clamp(0, most), reason: ch.id);
        heard += ph.length;
        for (final x in ph) {
          expect(x.opts.length, 3);
          expect(x.say.contains(x.opts[x.ans]), isTrue, reason: '${ch.id}: the line says the answer');
          for (final o in x.opts) {
            if (o != x.opts[x.ans]) expect(x.say.contains(o), isFalse, reason: '${ch.id}: only the answer is said');
          }
          expect(x.why, isNotEmpty);
          expect(x.sub, isNotEmpty, reason: '${ch.id}: the line\'s meaning shows after');
          expect(kata.isRight(x, pick: x.ans), isTrue);
          expect(kata.isRight(x, pick: (x.ans + 1) % 3), isFalse);
        }
        expect(kata.items.length, lessThanOrEqualTo(ChapterQuiz.kataMost + 1), reason: ch.id);
        // 懂: the notice's questions (HSK 4–6)
        final paham = ChapterQuiz.stage(a, l, LStage.paham, seed: 3);
        final nq = paham.items.where((x) => x.kind == QKind.notice).toList();
        if (b.notice != null) {
          expect(lv, greaterThanOrEqualTo(4));
          notices++;
          expect(nq, isNotEmpty, reason: '${ch.id}: the notice is read');
          nqs += nq.length;
          for (final x in nq) {
            expect(x.opts.length, 3);
            expect(x.why, isNotEmpty);
          }
        } else {
          expect(nq, isEmpty);
        }
        expect(paham.items.length, lessThanOrEqualTo(ChapterQuiz.pahamMostOf(l)));
        // 写: the picture and the word (HSK 4–6); the model and every accepted sentence are right
        final rk = ChapterQuiz.stage(a, l, LStage.rangkai, seed: 3);
        final pb = rk.items.where((x) => x.kind == QKind.picBuild).firstOrNull;
        if (b.picBuild != null) {
          builds++;
          expect(pb, isNotNull, reason: ch.id);
          for (final s in b.picBuild!.ok) {
            expect(rk.isRight(pb!, text: s), isTrue, reason: '${ch.id}: $s');
          }
          expect(rk.isRight(pb!, text: pb.ask), isFalse, reason: '${ch.id}: the word alone is no sentence');
        } else {
          expect(pb, isNull);
        }
      }
    }
    // ignore: avoid_print
    print('picture items: $chapters chapters; heard $heard; notices $notices ($nqs questions); picture + word $builds');
    expect(chapters, greaterThanOrEqualTo(96));
    expect(notices, 60);
    expect(nqs, 100);
    expect(builds, 60);
    expect(heard, greaterThan(90));
  });

  test('a picture + word: the model, a sentence of its own with both, not the words alone or another script', () {
    expect(ChapterQuiz.picBuildFits('这双鞋很合适。', '鞋', '合适'), isTrue);
    expect(ChapterQuiz.picBuildFits('我觉得这双鞋穿起来很合适', '鞋', '合适'), isTrue);
    expect(ChapterQuiz.picBuildFits('鞋合适', '鞋', '合适'), isFalse);
    expect(ChapterQuiz.picBuildFits('这双鞋很好看。', '鞋', '合适'), isFalse);
    expect(ChapterQuiz.picBuildFits('this 鞋 is 合适', '鞋', '合适'), isFalse);
  });

  test('the review queue keeps them whole: words, why, clip; a notice gone with its chapter block comes back as null',
      () async {
    final a = await bootLesson();
    final l = LessonBuilder.build(a, chapter(a, 'h4-01'), book: LessonBook.cur = _realBook())!;
    final items = [
      ...ChapterQuiz.stage(a, l, LStage.kata, seed: 3).items.where((x) => x.kind == QKind.picHear),
      ...ChapterQuiz.stage(a, l, LStage.paham, seed: 3).items.where((x) => x.kind == QKind.notice),
      ...ChapterQuiz.stage(a, l, LStage.rangkai, seed: 3).items.where((x) => x.kind == QKind.picBuild),
    ];
    expect({for (final x in items) x.kind}, {QKind.picHear, QKind.notice, QKind.picBuild});
    for (final x in items) {
      final back = QItem.fromJson(a, l, json.decode(json.encode(x.toJson(l))))!;
      expect(back.kind, x.kind);
      expect(back.why, x.why);
      expect(back.clip, x.clip);
      expect(back.opts, x.opts);
      expect(back.ans, x.ans);
      expect(back.ok, x.ok);
      expect(back.claim, x.claim);
      expect(back.w?.id, x.w?.id);
    }
    expect(items.first.clip, 'h4-01-1-zh', reason: 'the clerk\'s line has its voice clip');
    // a chapter without a notice (HSK 1) cannot read one back
    final l1 = LessonBuilder.build(a, chapter(a, 'h1-01'), book: LessonBook.cur)!;
    final nt = items.firstWhere((x) => x.kind == QKind.notice);
    expect(QItem.fromJson(a, l1, nt.toJson(l)), isNull);
  });

  testWidgets('Dengar & pilih gambar (HSK 1): the speaker, three pictures; the line shows after the pick', (t) async {
    final l = await _open(t, 'h1-02', 0, voice: true, art: ['包子', '电视', '学校', '面条儿', '狗', '女儿', '茶', '歌', '朋友']);
    final s = _st(t);
    expect(lessonCanHear(), isTrue);
    await _skipTo(t, QKind.picHear);
    final x = s.q;
    expect(find.byType(PicChoices), findsOneWidget);
    expect(find.text(x.say), findsNothing, reason: 'the line is heard, not read, before the pick');
    expect(find.text(x.sub), findsNothing);
    await _shot(t, 'pic-hear');
    final tiles = find.descendant(of: find.byType(PicChoices), matching: find.byType(Press));
    expect(tiles, findsNWidgets(3));
    await t.tap(tiles.at((x.ans + 1) % 3), warnIfMissed: false);
    await _pumps(t, 2);
    expect(s.ok, isFalse);
    await _shot(t, 'pic-hear-wrong');
    expect(l.block.picHear, isNotEmpty);
    await _close(t);
  });

  testWidgets('Dengar & pilih gambar: right, the line and its meaning', (t) async {
    await _open(t, 'h1-02', 0, voice: true, art: ['包子', '电视', '学校', '面条儿', '狗', '女儿', '茶', '歌', '朋友']);
    final s = _st(t);
    await _skipTo(t, QKind.picHear);
    final tiles = find.descendant(of: find.byType(PicChoices), matching: find.byType(Press));
    await t.tap(tiles.at(s.q.ans), warnIfMissed: false);
    await _pumps(t, 2);
    expect(s.ok, isTrue);
    expect(find.text(s.q.say), findsWidgets);
    await _shot(t, 'pic-hear-right');
    await _close(t);
  });

  testWidgets('Baca pengumuman (HSK 4): the notice as printed, the question, three options', (t) async {
    final l = await _open(t, 'h4-01', 1 | 2 | 4);
    final s = _st(t);
    expect(s.s, LStage.paham);
    await _skipTo(t, QKind.notice);
    expect(find.byType(NoticeDoc), findsOneWidget);
    expect(find.byType(PaperDoc), findsOneWidget);
    expect(find.text(l.block.notice!.title), findsOneWidget);
    expect(find.text(s.q.sub), findsNothing, reason: 'HSK 4: no meaning before the answer');
    await _shot(t, 'notice');
    await _tapText(t, s.q.opts[s.q.ans]);
    expect(s.ok, isTrue);
    await _shot(t, 'notice-right');
    await _close(t);
  });

  testWidgets('Gambar + kata (HSK 4): the picture, the word; a sentence of its own is right and the model shows',
      (t) async {
    final l = await _open(t, 'h4-01', 1 | 2 | 4 | 8 | 16, art: ['鞋']);
    final s = _st(t);
    expect(s.s, LStage.rangkai);
    await _skipTo(t, QKind.picBuild);
    expect(find.byType(PicBuildCue), findsOneWidget);
    expect(find.text(l.block.picBuild!.model.zh), findsNothing, reason: 'the model shows after the answer');
    await _shot(t, 'pic-build');
    await t.enterText(find.byType(TextField).first, '我觉得这双鞋很合适');
    await t.pump();
    await _tapText(t, app.t.lsCheck);
    expect(s.ok, isTrue);
    expect(find.textContaining(l.block.picBuild!.model.zh), findsWidgets);
    await _shot(t, 'pic-build-right');
    await _close(t);
  });
}

void _voice() {
  Native.I.ttsTest = 'ready';
  app.ttsTest = true;
  addTearDown(() {
    app.ttsTest = false;
    Native.I.ttsTest = 'missing';
  });
}

Future<Lesson> _open(WidgetTester t, String id, int s6, {List<String> art = const [], bool voice = false}) async {
  t.view.physicalSize = const Size(412, 892) * 2.625;
  t.view.devicePixelRatio = 2.625;
  addTearDown(t.view.reset);
  if (art.isNotEmpty) {
    final paths = {for (final h in art) ArtImg.wordPath(h)};
    ArtStore.testIndex = paths;
    ArtStore.testRead = (p) async => paths.contains(p) ? _pic(p) : null;
  }
  await openLesson(t, id, 0, {...sample(), 'hsk16_theme': '"light"'}, book: _realBook);
  if (voice) _voice();
  app.note['back'] = app.lm.today();
  app.note['sl'] = {id: (LessonMark(d: app.lm.today(), st: 0)..s6 = s6).toJson()};
  app.go('lesson');
  await t.pumpWidget(const XueCiApp());
  await _pumps(t);
  await _tapText(t, app.t.lsStStart);
  if (find.text(app.t.lsPolaGo).evaluate().isNotEmpty) await _tapText(t, app.t.lsPolaGo);
  await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
  await _pumps(t, 2);
  return LessonBuilder.build(app, chapter(app, id), book: LessonBook.cur)!;
}

Future<void> _skipTo(WidgetTester t, QKind kind) async {
  for (var k = 0; k < 12 && _st(t).q.kind != kind; k++) {
    await t.pump(const Duration(milliseconds: StageScreenState.typingMs + 100));
    await _tapText(t, app.t.lsSkipQ);
    await _tapText(t, app.t.lsNext);
  }
  expect(_st(t).q.kind, kind);
  await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
  await _pumps(t, 2);
}

Future<void> _shot(WidgetTester t, String name) async {
  await t.pump(const Duration(milliseconds: 1000));
  app.toastV.value = null;
  await t.pump(const Duration(milliseconds: 700));
  await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/lesson-v105/$name.png'));
}

Future<void> _close(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 8));
}
