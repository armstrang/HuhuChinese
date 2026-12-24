// The chapter's story pictures (Josh, 23 Dec 2026: "maksimalkan di silabus"): the dialogue as a story, the new words
// met in it, the pattern seen, questions on the pictures. A level shows them only when all its chapters have the whole
// set; without the pictures each screen stays as it was. Screenshots: goldens/story/ (look at them), with the real
// pictures when `python3 mobile/tool/make_art.py --render` was run, else the fixture's.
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
import 'package:xueci/ui/art_img.dart';
import 'package:xueci/ui/glass.dart' show Press, noBlur;
import 'package:xueci/ui/lesson/common.dart' show Choices;
import 'package:xueci/ui/lesson/stage_flow.dart';
import 'package:xueci/ui/lesson/story_pics.dart';
import 'package:xueci/ui/shell.dart' show XueCiApp;

import 'lesson_shots_test.dart' show openLesson;
import 'lesson_test.dart' show bootLesson, chapter;
import 'screens_test.dart' show loadFonts, sample;

const _art = 'android/art_pack/src/main/assets/art';
final _stand = File('test/fixtures/art/scene-h1-01.webp').readAsBytesSync();
Uint8List panelBytes(String p) => _pic(p);
Uint8List _pic(String p) => File('$_art/$p').existsSync() ? File('$_art/$p').readAsBytesSync() : _stand;

Set<String> _paths(String id) => {
  for (final k in ['1', '2', '3', '4', '5', '6', '7', '8', 'p1', 'p2', 'p3'])
    if (File('../content/art/panels/$id-$k.svg').existsSync()) ArtImg.panelPath('$id-$k'),
  ArtImg.scenePath(id),
};

Map _raw() => json.decode(File('assets/data/lesson.json').readAsStringSync()) as Map;
/// the chapter's drawings for another test's screens
void storyArt(String id) {
  ArtStore.testIndex = _paths(id);
  ArtStore.testRead = (p) async => _pic(p);
}

LessonBook storyBook([Set<int> pics = const {}]) => _book(pics);
LessonBook _book([Set<int> pics = const {}]) => LessonBook(LessonBook.parseBlocks(Me.filler(app).fillTree(_raw())), const {}, pics);

StageScreenState _st(WidgetTester t) => t.state<StageScreenState>(find.byType(StageScreen));

Future<void> _pumps(WidgetTester t, [int n = 6]) async {
  for (var k = 0; k < n; k++) {
    await t.pump(const Duration(milliseconds: 200));
  }
}

Future<void> _tap(WidgetTester t, String s) async {
  app.toastV.value = null;
  await t.pump();
  final f = find.text(s);
  await t.ensureVisible(f.first);
  await t.pump();
  await t.tap(f.first, warnIfMissed: false);
  await _pumps(t, 3);
}

typedef _Look = (String name, String theme, Size size, double text);
const _looks = <_Look>[
  ('light', 'light', Size(412, 892), 1),
  ('dark', 'dark', Size(412, 892), 1),
  ('small', 'light', Size(360, 680), 1),
  ('big', 'giok', Size(412, 892), 1.6),
];

Future<void> _open(WidgetTester t, _Look k, int s6, {bool voice = false, bool sheet = false, bool revisit = false, String id = 'h2-01'}) async {
  t.view.physicalSize = k.$3 * 2.625;
  t.view.devicePixelRatio = 2.625;
  t.platformDispatcher.textScaleFactorTestValue = k.$4;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
  StoryPics.preview = true;
  ArtStore.testIndex = _paths(id);
  ArtStore.testRead = (p) async => _pic(p);
  if (voice) {
    Native.I.ttsTest = 'ready';
    addTearDown(() {
      app.ttsTest = false;
      Native.I.ttsTest = 'missing';
    });
  }
  await openLesson(t, id, 0, {if (id == 'h2-01') ...sample(), if (sheet && id != 'h2-01') 'xc_lvl': '{"r":3,"lv":3,"src":"test","at":1,"m":2,"pt":[1],"hist":[[3,1,"test"]]}', 'hsk16_theme': '"${k.$2}"', 'xc_onb': '1'}, book: _book, revisit: revisit);
  if (voice) app.ttsTest = true;
  app.note['back'] = app.lm.today();
  if (!revisit) app.note['sl'] = {id: (LessonMark(d: app.lm.today(), st: 0)..s6 = s6).toJson()};
  app.mapLv = int.parse(id[1]);
  app.go(sheet ? 'syllabus' : 'lesson');
  await t.pumpWidget(const XueCiApp());
  await _pumps(t);
}

Future<void> _shot(WidgetTester t, String name) async {
  await t.pump(const Duration(milliseconds: 900));
  app.toastV.value = null;
  // the pictures are decoded outside the test's clock
  for (var k = 0; k < 3; k++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
    await t.pump(const Duration(milliseconds: 300));
  }
  await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/story/$name.png'));
}

Future<void> _close(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 8));
}

void main() {
  setUpAll(() async {
    noBlur = true;
    await loadFonts();
  });
  tearDown(() {
    StoryPics.preview = false;
    ArtStore.testIndex = null;
    ArtStore.testRead = null;
  });

  test('a level is listed only when every one of its chapters has the whole set', () {
    final raw = _raw();
    final ch = raw['ch'] as Map;
    for (var lv = 1; lv <= 6; lv++) {
      final all = ch.keys.where((k) => '$k'.startsWith('h$lv-')).every((k) => (ch[k] as Map)['patpic'] is List);
      expect((raw['pics'] as List).contains(lv), all, reason: 'HSK $lv');
    }
  });

  test('every word of a chapter with pictures is seen in one; its questions have one right answer', () async {
    final a = await bootLesson();
    final book = LessonBook.cur = _book();
    var n = 0;
    for (final e in book.blocks.entries.where((e) => e.value.patPics.isNotEmpty)) {
      n++;
      final l = LessonBuilder.build(a, chapter(a, e.key), book: book)!;
      for (final w in l.core) {
        expect(StoryPics.of(l, w), isNotNull, reason: '${e.key}: ${w.h}');
        expect(StoryPics.sentence(l, w).$1.contains(w.h), isTrue, reason: '${e.key}: ${w.h} in its sentence');
      }
      // the second dialogue (HSK 3 up) has its own four
      for (final k in ['1', '2', '3', '4', if (l.second.isNotEmpty) ...['5', '6', '7', '8'], 'p1', 'p2', 'p3']) {
        expect(File('../content/art/panels/${e.key}-$k.svg').existsSync(), isTrue);
      }
      final pola = ChapterQuiz.stage(a, l, LStage.pola, seed: 3, pics: true);
      final paham = ChapterQuiz.stage(a, l, LStage.paham, seed: 3, pics: true);
      expect(pola.items.first.kind, QKind.see);
      expect(paham.items.where((x) => x.kind == QKind.see).length, ChapterQuiz.seeMost);
      expect(pola.items.length, lessThanOrEqualTo(ChapterQuiz.polaMost));
      expect(paham.items.length, ChapterQuiz.pahamMostOf(l));
      for (final x in [...pola.items, ...paham.items].where((x) => x.kind == QKind.see)) {
        expect(x.opts.toSet().length, 3);
        expect(x.why, isNotEmpty);
        // the review queue gives the same question back
        final y = QItem.fromJson(a, l, json.decode(json.encode(x.toJson(l))))!;
        expect((y.kind, y.claim, y.opts.join(), y.ans), (x.kind, x.claim, x.opts.join(), x.ans));
      }
      // without the pictures nothing asks for one
      for (final s in LStage.values) {
        expect(ChapterQuiz.stage(a, l, s, seed: 3).items.any((x) => x.kind == QKind.see), isFalse);
      }
    }
    expect(n, greaterThan(0));
  });

  testWidgets('a level that is not complete keeps its pages as they were', (t) async {
    await _open(t, _looks.first, 0);
    StoryPics.preview = false;
    LessonBook.cur = _book();
    final l = LessonBuilder.build(app, chapter(app, 'h2-01'), book: LessonBook.cur)!;
    expect(StoryPics.on(l), isFalse);
    LessonBook.cur = _book({2});
    expect(StoryPics.on(l), isTrue);
    ArtStore.testIndex = {};
    expect(StoryPics.on(l), isFalse, reason: 'the pack is not on the phone yet');
    await _close(t);
  });

  for (final k in _looks) {
    final n = k.$1;
    testWidgets('the chapter page, $n', (t) async {
      await _open(t, k, 0, sheet: true);
      await t.tap(find.bySemanticsLabel(RegExp(app.calm.openChapter)).first);
      await _pumps(t);
      expect(find.byType(StoryDialogue), findsOneWidget);
      await _shot(t, 'chapter-$n');
      final list = find.descendant(of: find.byType(StoryDialogue), matching: find.byType(StoryPic));
      expect(list, findsNWidgets(StoryPics.turns));
      await t.ensureVisible(list.at(2));
      await _shot(t, 'chapter2-$n');
      await t.ensureVisible(find.text(app.lang == 'id' ? 'Kosakata' : 'Vocabulary').first);
      await _tap(t, 'Kosakata');
      await _shot(t, 'vocab-$n');
      await _close(t);
    });

    testWidgets('识: the new words met in the story, then the questions, $n', (t) async {
      await _open(t, k, 0, voice: true);
      await _tap(t, app.t.lsStStart);
      expect(_st(t).phase, StagePhase.seen);
      final all = _st(t).seenWords.length;
      expect(all, greaterThan(2));
      await _shot(t, 'word1-$n');
      for (var i = 1; i < all; i++) {
        await _tap(t, app.t.lsNext);
        if (i <= 5 && n == 'light' || i == 2) await _shot(t, 'word${i + 1}-$n');
      }
      await _tap(t, app.t.lsNext);
      expect(_st(t).phase, StagePhase.run);
      await _close(t);
    });

    testWidgets('听: a picture comes in with its exchange, $n', (t) async {
      await _open(t, k, 1);
      await _tap(t, app.t.lsStStart);
      expect(find.byType(StoryPic), findsOneWidget);
      await _shot(t, 'listen-$n');
      await _tap(t, app.t.lsListenNext);
      expect(find.byType(StoryPic), findsOneWidget);
      await _shot(t, 'listen2-$n');
      await _tap(t, app.t.lsListenNext);
      expect(find.byType(StoryPic), findsOneWidget, reason: 'the next exchange takes the page');
      await _shot(t, 'listen3-$n');
      await _close(t);
    });

    testWidgets('法: what the pattern means, seen, $n', (t) async {
      await _open(t, k, 3);
      await _tap(t, app.t.lsStStart);
      expect(find.byType(PatternPics), findsOneWidget);
      await _shot(t, 'pattern-$n');
      await _tap(t, app.t.lsPolaGo);
      expect(_st(t).q.kind, QKind.see);
      await _shot(t, 'pattern-q-$n');
      await _close(t);
    });

    testWidgets('懂: a question on a picture, $n', (t) async {
      await _open(t, k, 7);
      await _tap(t, app.t.lsStStart);
      final s = _st(t);
      expect(s.q.kind, QKind.see);
      await _shot(t, 'see-$n');
      final opts = find.descendant(of: find.byType(Choices), matching: find.byType(Press));
      expect(opts, findsNWidgets(3));
      await t.ensureVisible(opts.at(s.q.ans));
      await t.tap(opts.at(s.q.ans), warnIfMissed: false);
      await _pumps(t, 2);
      expect(s.ok, isTrue);
      await _shot(t, 'see-right-$n');
      await _close(t);
    });
  }

  for (final k in _looks) {
    final n = k.$1;
    testWidgets('the second conversation has its own pictures on the chapter page, $n', (t) async {
      await _open(t, k, 0, sheet: true, id: 'h3-01');
      await t.tap(find.bySemanticsLabel(RegExp(app.calm.openChapter)).first);
      await _pumps(t);
      expect(find.byType(StoryDialogue), findsNWidgets(2));
      expect(find.descendant(of: find.byType(StoryDialogue), matching: find.byType(StoryPic)), findsNWidgets(StoryPics.turns * 2));
      final second = find.descendant(of: find.byType(StoryDialogue).last, matching: find.byType(StoryPic));
      await t.ensureVisible(second.first);
      await _shot(t, 'second-$n');
      await _close(t);
    });

    testWidgets('回: the role play stands under its picture, $n', (t) async {
      await _open(t, k, 0, id: 'h3-01', revisit: true);
      // past the opening
      await _tap(t, app.mapc.rvGo);
      expect(find.byType(StoryPic), findsOneWidget);
      await _shot(t, 'role-$n');
      await _close(t);
    });
  }

  // every chapter of the finished levels, in the app (look at them: goldens/story/<chapter>-…)
  for (final id in [
    for (final k in (_raw()['ch'] as Map).keys)
      if ((_raw()['pics'] as List).contains(int.parse('$k'[1]))) '$k',
  ]) {
    for (final k in [_looks.first, _looks.last]) {
      final n = k.$1;
      testWidgets('$id: its words, pattern and questions, $n', (t) async {
        await _open(t, k, 0, voice: true, id: id);
        await _tap(t, app.t.lsStStart);
        expect(_st(t).phase, StagePhase.seen);
        await _shot(t, '$id-word-$n');
        await _close(t);
        await _open(t, k, 3, id: id);
        await _tap(t, app.t.lsStStart);
        expect(find.byType(PatternPics), findsOneWidget);
        await _shot(t, '$id-pattern-$n');
        await _tap(t, app.t.lsPolaGo);
        expect(_st(t).q.kind, QKind.see);
        await _shot(t, '$id-q-$n');
        await _close(t);
        await _open(t, k, 7, id: id);
        await _tap(t, app.t.lsStStart);
        expect(_st(t).q.kind, QKind.see);
        await _shot(t, '$id-see-$n');
        await _close(t);
      });
    }
  }
}
