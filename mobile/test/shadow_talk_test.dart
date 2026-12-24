// Latihan bicara (plan v10.4, mockup approved by Josh 21 Dec 2026): the talks and their chapters, the chapter sheet's
// section (locked until 仿 Tiru passes), the conversation screen (play, mic, 80+ moves on, under 80 into 回, aids,
// the mic card and no score), the end card and the best average, the review round, the backup section `sh`.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/backup.dart';
import 'package:xueci/app/chapter_quiz.dart';
import 'package:xueci/app/lesson.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/app/shadow.dart';
import 'package:xueci/app/syllabus.dart';
import 'package:xueci/app/syllabus_i18n.dart';
import 'package:xueci/data/progress_marks.dart';
import 'package:xueci/ui/glass.dart' show noBlur, Press;
import 'package:xueci/ui/lesson/shadow_section.dart';
import 'package:xueci/ui/lesson/shadow_talk.dart';
import 'package:xueci/ui/lesson/stage_flow.dart' show TiruMic;
import 'package:xueci/ui/shell.dart' show XueCiApp, navKey;

import 'lesson_shots_test.dart' show openLesson;
import 'lesson_test.dart' show chapter;
import 'screens_test.dart' show loadFonts, sample;

ShadowBook _book() => ShadowBook.parse(json.decode(File('assets/data/shadow.json').readAsStringSync()));

void _phone(WidgetTester t, [Size size = const Size(412, 1000)]) {
  t.view.physicalSize = size * 2.625;
  t.view.devicePixelRatio = 2.625;
  addTearDown(t.view.reset);
}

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

Future<void> _mic(WidgetTester t) async {
  await t.ensureVisible(find.byType(TiruMic).last);
  await t.pump();
  await t.tap(find.descendant(of: find.byType(TiruMic), matching: find.byType(Press)).last, warnIfMissed: false);
  await _pumps(t, 2);
  app.toastV.value = null;
}

/// boots on [chapterId] with its lesson's 仿 Tiru passed (or not), and the app on screen
Future<void> _boot(WidgetTester t, String chapterId, {bool tiru = true}) async {
  _phone(t);
  await openLesson(t, chapterId, 0, {...sample(), 'hsk16_theme': '"light"', 'xc_onb': '1'});
  final m = LessonMarks.of(app, chapterId)!..s6 = tiru ? (1 << LStage.tiru.index) : 0;
  app.note['sl'] = {chapterId: m.toJson()};
  app.note.remove(ReviewQueue.key);
  app.note.remove(ShadowMarks.key);
  app.note['back'] = app.lm.today();
  app.go('syllabus');
  await t.pumpWidget(const XueCiApp());
  await _pumps(t);
}

ShadowTalkScreenState _sh(WidgetTester t) => t.state<ShadowTalkScreenState>(find.byType(ShadowTalkScreen));

Future<void> _openTalk(WidgetTester t, String chapterId, ShadowTalk talk) async {
  navKey.currentState!.push(MaterialPageRoute<void>(builder: (_) => ShadowTalkScreen(ch: chapter(app, chapterId), talk: talk)));
  await _pumps(t);
}

void main() {
  setUpAll(() async {
    noBlur = true;
    await loadFonts();
  });

  test('every talk has a chapter of its level; the lesson pattern talks lead; the samples of the mockup', () async {
    final b = _book();
    expect(b.talks.length, 120);
    final per = <String, int>{};
    for (final x in b.talks) {
      expect(x.chapter, matches(RegExp('^h${x.level}-\\d\\d\$')), reason: x.id);
      per[x.chapter] = (per[x.chapter] ?? 0) + 1;
      expect(x.lines.length, x.level == 1 ? 6 : (x.level == 2 ? 8 : 10), reason: x.id);
    }
    // a chapter takes at most ceil(talks of the level / its chapters): 40 / 10, 40 / 10, 40 / 16
    for (final e in per.entries) {
      expect(e.value, lessThanOrEqualTo(e.key.startsWith('h3') ? 3 : 4), reason: e.key);
      expect(e.value, greaterThanOrEqualTo(1), reason: e.key);
    }
    expect(per.length, 36, reason: 'every HSK 1–3 chapter has a talk');
    // the mockup's samples (Bab 1 of HSK 1, Bab 10 of HSK 2, HSK 3 Bab 15)
    expect(b.forChapter('h1-01').first.id, 'sh1-11');
    expect(b.forChapter('h2-10').take(2).map((x) => x.id), ['sh2-13', 'sh2-37']);
    expect(b.forChapter('h3-15').first.id, 'sh3-09');
    expect(b.forChapter('h4-01'), isEmpty);
    // every hanzi in the bundled fonts
    final cs = File('assets/fonts/charset.txt').readAsStringSync().runes.toSet();
    final miss = {
      for (final x in b.talks)
        for (final l in x.lines)
          for (final r in l.zh.runes)
            if (r >= 0x4e00 && r <= 0x9fff && !cs.contains(r)) String.fromCharCode(r),
    };
    expect(miss, isEmpty);
    // a tip names its word, and its text is there in all four languages
    for (final x in b.talks) {
      for (final l in x.lines.where((l) => l.tipKind.isNotEmpty)) {
        for (final lang in ['id', 'en', 'th', 'vi']) {
          expect(b.tipFor(l, lang), isNotEmpty, reason: '${x.id} ${l.tipKind} $lang');
        }
      }
    }
  });

  testWidgets('the talks of a chapter fit its grammar: the pattern talks have the lesson pattern', (t) async {
    await _boot(t, 'h1-01');
    final b = ShadowBook.cur!;
    // the lesson blocks as the app reads them (the other tests use a small fixture book)
    final blocks = LessonBook.parseBlocks(json.decode(File('assets/data/lesson.json').readAsStringSync()));
    var p = 0, g = 0;
    for (var lv = 1; lv <= 3; lv++) {
      for (final ch in SyllabusEngine.chaptersFor(app, lv)) {
        for (final x in b.forChapter(ch.id)) {
          if (x.why == 'g') {
            g++;
            expect(ch.grammar.map((g) => g.id), contains(x.gram), reason: '${x.id} in ${ch.id}');
          }
          if (x.why == 'p') {
            p++;
            expect(blocks[ch.id]?.pat, x.gram, reason: '${x.id} in ${ch.id}');
          }
        }
      }
    }
    expect(p, greaterThan(20));
    expect(g, greaterThan(20));
    await t.pump(const Duration(seconds: 6));
  });

  testWidgets('the chapter sheet section: locked until 仿 Tiru passes, then New, then the best average', (t) async {
    // the sample learner stands at HSK 2 (realm 2): HSK 1 is credited on the map, so its section is open (QA N4)
    await _boot(t, 'h2-01', tiru: false);
    final ch = chapter(app, 'h2-01');
    final talks = ShadowBook.cur!.forChapter(ch.id);
    var rebuilt = 0;
    navKey.currentState!.push(MaterialPageRoute<void>(
      builder: (_) => StatefulBuilder(
        builder: (c, set) => Scaffold(
          body: SingleChildScrollView(child: ShadowSection(ch: ch, book: ShadowBook.cur, onChanged: () => set(() => rebuilt++))),
        ),
      ),
    ));
    await _pumps(t);
    expect(find.text(app.t.shTitle), findsOneWidget);
    // locked: one row for all of them, which says what opens them (22 Dec 2026)
    final locked = SyllabusCopy(app.lang).shadowLocked(talks.length);
    expect(find.text(locked), findsOneWidget);
    expect(find.text(talks.first.titleIn(app.lang)), findsNothing);
    app.toastV.value = null;
    await t.tap(find.text(locked));
    await t.pump();
    expect(app.toastV.value?.msg, app.t.shLockedMsg);
    expect(find.byType(ShadowTalkScreen), findsNothing, reason: 'a locked talk does not open');
    // 仿 Tiru passed: the rows open, each New
    final m = LessonMarks.of(app, ch.id)!..s6 = 1 << LStage.tiru.index;
    app.note['sl'] = {ch.id: m.toJson()};
    navKey.currentState!.pop();
    await _pumps(t, 2);
    navKey.currentState!.push(MaterialPageRoute<void>(
      builder: (_) => StatefulBuilder(
        builder: (c, set) => Scaffold(
          body: SingleChildScrollView(child: ShadowSection(ch: ch, book: ShadowBook.cur, onChanged: () => set(() => rebuilt++))),
        ),
      ),
    ));
    await _pumps(t);
    expect(find.text(locked), findsNothing);
    expect(find.text(app.t.shNew), findsNWidgets(talks.length));
    ShadowMarks.finished(app, talks.first.id, 87);
    navKey.currentState!.pop();
    await _pumps(t, 2);
    navKey.currentState!.push(MaterialPageRoute<void>(builder: (_) => Scaffold(body: ShadowSection(ch: ch, book: ShadowBook.cur))));
    await _pumps(t);
    expect(find.text(app.t.shBest(87)), findsOneWidget);
    // a chapter without talks says so; HSK 4 has no section
    navKey.currentState!.push(MaterialPageRoute<void>(
      builder: (_) => Scaffold(body: ShadowSection(ch: ch, book: ShadowBook(const [], const {}))),
    ));
    await _pumps(t);
    expect(find.text(app.t.shNone), findsOneWidget);
    navKey.currentState!.push(MaterialPageRoute<void>(
      builder: (_) => Scaffold(body: ShadowSection(ch: chapter(app, 'h4-01'), book: ShadowBook.cur)),
    ));
    await _pumps(t);
    expect(find.text(app.t.shTitle), findsNothing);
    await t.pump(const Duration(seconds: 6));
  });

  testWidgets('a talk said well: every line moves on at 80+, the end card, the best average, nothing in 回', (t) async {
    var say = '';
    Native.callTest = (method, args) async => method == 'listenStart' ? json.encode([say]) : null;
    addTearDown(() => Native.callTest = null);
    await _boot(t, 'h1-01');
    app.canListen = true;
    addTearDown(() => app.canListen = false);
    final talk = ShadowBook.cur!.forChapter('h1-01').first;
    await _openTalk(t, 'h1-01', talk);
    final s = _sh(t);
    for (var k = 0; k < talk.lines.length; k++) {
      expect(s.i, k);
      final who = app.dna.repeatAfter(talk.roleIn(talk.lines[k].by, app.lang));
      expect(find.text(k == talk.lines.length - 1 ? '$who · ${app.t.shLastLine}' : who), findsOneWidget);
      say = talk.lines[k].zh;
      await _mic(t);
      expect(s.best[k], 100);
      await t.pump(const Duration(milliseconds: ShadowTalkScreenState.autoNextMs + 100));
      await _pumps(t, 2);
    }
    expect(s.done, isTrue);
    expect(find.text(app.t.shDone), findsOneWidget);
    expect(find.text(app.t.shAllPass), findsOneWidget);
    expect(ShadowMarks.best(app, talk.id), 100);
    expect(ReviewQueue.dueByChapter(app), isEmpty);
    expect(app.note[ReviewQueue.key], isNull, reason: 'no line comes back');
    // played again the same day: the day counts once
    await _tapText(t, app.t.shAgain);
    expect(s.done, isFalse);
    expect(s.i, 0);
    expect((app.note[ShadowMarks.key] as Map)[talk.id][1], 1);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  });

  testWidgets('a line under 80: try again or go on; it comes back in 回, and the round finds it', (t) async {
    var say = '我';
    Native.callTest = (method, args) async => method == 'listenStart' ? json.encode([say]) : null;
    addTearDown(() => Native.callTest = null);
    await _boot(t, 'h1-01');
    app.canListen = true;
    addTearDown(() => app.canListen = false);
    final talk = ShadowBook.cur!.forChapter('h1-01').first;
    await _openTalk(t, 'h1-01', talk);
    final s = _sh(t);
    await _mic(t);
    expect(s.best[0], lessThan(ChapterQuiz.shadowPass));
    expect(find.byType(TiruMic), findsOneWidget, reason: 'the microphone stays to try again');
    expect(find.text(app.t.shNextLater), findsOneWidget);
    await t.pump(const Duration(milliseconds: ShadowTalkScreenState.autoNextMs + 100));
    expect(s.i, 0, reason: 'under 80 does not move on by itself');
    // a tip and the characters to say again show only after a try
    if (talk.lines[0].tipKind.isNotEmpty) expect(find.text(app.t.shTip), findsOneWidget);
    await _tapText(t, app.t.shNextLater);
    expect(s.i, 1);
    final q = app.note[ReviewQueue.key] as Map;
    expect(q.length, 1);
    final e = q.values.first as Map;
    expect(e['c'], 'h1-01');
    expect((e['i'] as Map)['k'], QKind.shadow.name);
    expect((e['i'] as Map)['a'], talk.lines[0].zh);
    expect(e['d'], app.lm.today() + 1);
    // the chapter's review round keeps it and reads it as a line of the chapter
    e['d'] = app.lm.today();
    final l = LessonBuilder.build(app, chapter(app, 'h1-01'), book: LessonBook.cur)!;
    expect(l.lineOf(talk.lines[0].zh), isNotNull);
    final round = ReviewQueue.round(app, (_) => l);
    expect(round.map((r) => r.$2.ask), [talk.lines[0].zh]);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  });

  testWidgets('HSK 3: a tap on pinyin is help: the line stays and comes back in 回 even at 100', (t) async {
    var say = '';
    Native.callTest = (method, args) async => method == 'listenStart' ? json.encode([say]) : null;
    addTearDown(() => Native.callTest = null);
    await _boot(t, 'h3-15');
    app.canListen = true;
    addTearDown(() => app.canListen = false);
    final talk = ShadowBook.cur!.forChapter('h3-15').first;
    await _openTalk(t, 'h3-15', talk);
    final s = _sh(t);
    expect(find.text(talk.lines[0].py), findsNothing, reason: 'HSK 3: pinyin behind a tap');
    await _tapText(t, app.t.lsAidPy);
    expect(find.text(talk.lines[0].py), findsOneWidget);
    expect(s.helped, contains(0));
    say = talk.lines[0].zh;
    await _mic(t);
    expect(s.best[0], 100);
    await t.pump(const Duration(milliseconds: ShadowTalkScreenState.autoNextMs + 100));
    expect(s.i, 0, reason: 'helped: it does not move on by itself');
    expect(find.text(app.t.shHelped), findsOneWidget);
    await _tapText(t, app.t.shNextLater);
    expect((app.note[ReviewQueue.key] as Map).length, 1);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  });

  testWidgets('HSK 1 shows pinyin always; the mic is shut until the line was played', (t) async {
    await _boot(t, 'h1-01');
    final talk = ShadowBook.cur!.forChapter('h1-01').first;
    await _openTalk(t, 'h1-01', talk);
    expect(find.text(talk.lines[0].py), findsOneWidget);
    expect(_sh(t).heard, contains(0), reason: 'no voice in tests: the line counts as heard');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  });

  testWidgets('a refused microphone: the card, then no score; the average leaves those lines out', (t) async {
    Native.androidTest = true;
    Native.callTest = (method, args) async => switch (method) {
          'listenStart' => 'denied',
          'listen' => '!',
          'asrPrepare' => 'none',
          _ => null,
        };
    addTearDown(() {
      Native.androidTest = null;
      Native.callTest = null;
    });
    await _boot(t, 'h1-01');
    app.canListen = true;
    addTearDown(() => app.canListen = false);
    final talk = ShadowBook.cur!.forChapter('h1-01').first;
    await _openTalk(t, 'h1-01', talk);
    final s = _sh(t);
    await _mic(t);
    expect(find.text(app.t.lsMicTrouble), findsOneWidget);
    expect(find.text(app.t.lsFollowNoScore), findsNothing, reason: 'one failure: try again first');
    await _tapText(t, app.t.lsMicAllow);
    expect(find.text(app.t.lsFollowNoScore), findsOneWidget);
    for (var k = 0; k < talk.lines.length; k++) {
      await _tapText(t, app.t.lsFollowNoScore);
    }
    expect(s.done, isTrue);
    expect(s.average, isNull);
    expect(find.text(app.t.shAvgNone), findsOneWidget);
    expect(ShadowMarks.best(app, talk.id), isNull, reason: 'no score: no best to show');
    final due = [for (final e in (app.note[ReviewQueue.key] as Map).values) e['d']];
    expect(due.length, talk.lines.toSet().length);
    expect(due.every((d) => d == app.lm.today() + LessonMarks.revisitAfter), isTrue);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  });

  testWidgets('QA N4: a chapter the map counts as finished opens Latihan bicara; reading it saves nothing', (t) async {
    await _boot(t, 'h2-01', tiru: false);
    Map<String, dynamic> sy() => app.note['sy'] is Map ? Map<String, dynamic>.from(app.note['sy'] as Map) : {};
    void setSy(Map<String, dynamic> v) => app.note['sy'] = v;
    // a level the realm credits (the sample learner stands at HSK 2): open without any lesson
    expect(SyllabusEngine.progressFor(app, 1).first.state, ChapterState.credited);
    expect(shadowOpen(app, 'h1-05'), isTrue);
    // unfinished: the first chapter is the active one, the second waits behind it: both stay locked
    expect(shadowOpen(app, 'h2-01'), isFalse);
    expect(shadowOpen(app, 'h2-02'), isFalse);
    // finished before the update: a seal kept in sy.dn by the freezes (no lesson marks at all)
    setSy({...sy(), 'dn': ['h2-02']});
    expect(LessonMarks.of(app, 'h2-02'), isNull);
    expect(shadowOpen(app, 'h2-02'), isTrue);
    // finished by the chapter test: open
    setSy({...sy(), 'dn': <String>[], 'to': ['h2-03']});
    expect(shadowOpen(app, 'h2-03'), isTrue);
    expect(shadowOpen(app, 'h2-02'), isFalse, reason: 'the seal taken away: locked again');
    // finished through the new lesson (played to the end, 仿 bit not set): open
    final m = LessonMarks.of(app, 'h2-01')!
      ..s6 = 0
      ..st = LessonMarks.steps;
    app.note['sl'] = {'h2-01': m.toJson()};
    expect(shadowOpen(app, 'h2-01'), isTrue);
    // reading it changes nothing saved: progress, seals, marks, the review queue
    SyllabusEngine.progressFor(app, 2); // the map has drawn this level already when the sheet opens
    final before = jsonEncode(app.note);
    final memBefore = app.lm.mem.length;
    for (final id in ['h1-01', 'h2-01', 'h2-02', 'h2-03', 'h2-04', 'h3-01']) {
      shadowOpen(app, id);
    }
    expect(jsonEncode(app.note), before);
    expect(app.lm.mem.length, memBefore);
    expect(app.note[ReviewQueue.key], isNull);
    // the sheet shows the rows open for a sealed chapter, each New
    setSy({...sy(), 'dn': ['h2-02']});
    final ch = chapter(app, 'h2-02');
    final talks = ShadowBook.cur!.forChapter(ch.id);
    navKey.currentState!.push(MaterialPageRoute<void>(
      builder: (_) => Scaffold(body: SingleChildScrollView(child: ShadowSection(ch: ch, book: ShadowBook.cur))),
    ));
    await _pumps(t);
    expect(find.text(app.t.shLocked), findsNothing);
    expect(find.text(app.t.shNew), findsNWidgets(talks.length));
    await t.pump(const Duration(seconds: 6));
  });

  testWidgets('QA N4: a restored backup with a finished chapter opens its Latihan bicara', (t) async {
    await _boot(t, 'h2-01', tiru: false);
    app.note['sy'] = {
      ...(app.note['sy'] is Map ? Map<String, dynamic>.from(app.note['sy'] as Map) : <String, dynamic>{}),
      'dn': ['h2-02'],
    };
    final bytes = makeBackupBytes(app, includeLogs: true);
    // a phone with nothing finished
    app.note['sy'] = <String, dynamic>{};
    expect(shadowOpen(app, 'h2-02'), isFalse);
    final r = (await t.runAsync(() => readBackupBytes(app, bytes)))!;
    await t.runAsync(() => applyRestore(app, r, mode: RestoreMode.replace, saveUndo: false));
    expect(shadowOpen(app, 'h2-02'), isTrue);
    expect(shadowOpen(app, 'h2-03'), isFalse, reason: 'the next chapter is not finished');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 30));
  });

  testWidgets('the backup carries `sh`: replace sets it, merge keeps the better score', (t) async {
    await _boot(t, 'h1-01');
    ShadowMarks.finished(app, 'sh1-11', 72);
    final bytes = makeBackupBytes(app, includeLogs: true);
    final r = (await t.runAsync(() => readBackupBytes(app, bytes)))!;
    expect(r.sh, isA<Map>());
    expect((r.sh as Map)['sh1-11'][0], 72);
    app.note[ShadowMarks.key] = {
      'sh1-11': [90, 3, app.lm.today() - 5],
      'sh1-15': [60, 1, app.lm.today() - 9],
    };
    await t.runAsync(() => applyRestore(app, r, mode: RestoreMode.merge, saveUndo: false));
    expect((app.note[ShadowMarks.key] as Map)['sh1-11'], [90, 3, app.lm.today()]);
    expect((app.note[ShadowMarks.key] as Map)['sh1-15'][0], 60);
    await t.runAsync(() => applyRestore(app, r, mode: RestoreMode.replace, saveUndo: false));
    expect((app.note[ShadowMarks.key] as Map).keys, ['sh1-11']);
    expect(ShadowMarks.best(app, 'sh1-11'), 72);
    // a malformed section is refused (an older version never sees it: it ignores sections it does not know)
    expect(validMarks('sh', {'sh1-11': [101, 1, 1]}), isFalse);
    expect(validMarks('sh', {'x': [10, 1, 1]}), isFalse);
    expect(validMarks('sh', {'sh3-40': [10, 1, 1]}), isTrue);
    await t.pump(const Duration(seconds: 6));
  });

  // pictures to look at (not compared in CI): the section locked and open, a line under 80, the end card
  for (final (name, theme) in [('light', '"light"'), ('dark', '"dark"')]) {
    testWidgets('shots, $name', (t) async {
      var say = '我';
      Native.callTest = (method, args) async => method == 'listenStart' ? json.encode([say]) : null;
      addTearDown(() => Native.callTest = null);
      _phone(t, const Size(412, 892));
      await openLesson(t, 'h2-10', 0, {...sample(), 'hsk16_theme': theme, 'xc_onb': '1'});
      app.note['back'] = app.lm.today();
      app.note.remove(ReviewQueue.key);
      app.go('syllabus');
      await t.pumpWidget(const XueCiApp());
      await _pumps(t);
      app.canListen = true;
      addTearDown(() => app.canListen = false);
      final ch = chapter(app, 'h2-10');
      Widget sheet() => Scaffold(
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(18),
                child: ShadowSection(ch: ch, book: ShadowBook.cur),
              ),
            ),
          );
      final m = LessonMarks.of(app, ch.id)!..s6 = 0;
      app.note['sl'] = {ch.id: m.toJson()};
      navKey.currentState!.push(MaterialPageRoute<void>(builder: (_) => sheet()));
      await _pumps(t);
      app.toastV.value = null;
      await t.pump();
      await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/shadow/section-locked-$name.png'));
      m.s6 = 1 << LStage.tiru.index;
      app.note['sl'] = {ch.id: m.toJson()};
      final talk = ShadowBook.cur!.forChapter(ch.id).first;
      ShadowMarks.finished(app, ShadowBook.cur!.forChapter(ch.id)[1].id, 86);
      navKey.currentState!.push(MaterialPageRoute<void>(builder: (_) => sheet()));
      await _pumps(t);
      await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/shadow/section-open-$name.png'));
      await _openTalk(t, ch.id, talk);
      final s = _sh(t);
      for (var k = 0; k < 2; k++) {
        say = talk.lines[k].zh;
        await _mic(t);
        await t.pump(const Duration(milliseconds: ShadowTalkScreenState.autoNextMs + 100));
        await _pumps(t, 2);
      }
      say = talk.lines[2].zh.substring(0, 2);
      await _mic(t);
      await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/shadow/talk-under80-$name.png'));
      await _tapText(t, app.t.shNextLater);
      while (!s.done) {
        say = talk.lines[s.i].zh;
        await _mic(t);
        await t.pump(const Duration(milliseconds: ShadowTalkScreenState.autoNextMs + 100));
        await _pumps(t, 2);
      }
      await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/shadow/talk-end-$name.png'));
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 6));
    });
  }

  test('ShadowBook.tipFor substitutes {c} and {u} with zero raw placeholders across all languages', () {
    final book = ShadowBook.parse(json.decode(File('assets/data/shadow.json').readAsStringSync()));
    var checked = 0;
    for (final talk in book.talks) {
      for (final line in talk.lines) {
        if (line.tipKind.isEmpty) continue;
        for (final lang in const ['id', 'en', 'th', 'vi']) {
          final tip = book.tipFor(line, lang);
          expect(tip, isNot(contains('{c}')), reason: '${talk.id} $lang: $tip');
          expect(tip, isNot(contains('{u}')), reason: '${talk.id} $lang: $tip');
          expect(tip, isNot(contains('{w}')), reason: '${talk.id} $lang: $tip');
          expect(tip, isNot(contains('{p}')), reason: '${talk.id} $lang: $tip');
          checked++;
        }
      }
    }
    expect(checked, greaterThan(0));
  });
}
