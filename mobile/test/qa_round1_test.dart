/// QA round 1 of the 29 Dec 2026 audit: days with practice other than word answers, BCT modules finished in 2.0.9, a
/// microphone that hears nothing, the HSKK mock with a refused microphone, and "I don't know" as an answer.
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/backup.dart';
import 'package:xueci/app/chapter_quiz.dart' show LStage;
import 'package:xueci/app/daily_talk.dart';
import 'package:xueci/app/grammar.dart' show GItem, gOrderOk;
import 'package:xueci/app/hskk.dart' show HkMock, HkTask, hkPaper;
import 'package:xueci/app/lesson.dart';
import 'package:xueci/app/lesson/marks.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/app/runner.dart' show Pending;
import 'package:xueci/app/shadow.dart';
import 'package:xueci/app/syllabus.dart';
import 'package:xueci/data/store.dart';
import 'package:xueci/data/words.dart' show Word;
import 'package:xueci/engine/js.dart';
import 'package:xueci/engine/learn.dart';
import 'package:xueci/engine/model.dart';
import 'package:xueci/ui/glass.dart' show Press;
import 'package:xueci/ui/hskk.dart' show hkTestMock;
import 'package:xueci/ui/lesson/stage_flow.dart';
import 'package:xueci/ui/live.dart' show AutoNext, testHidden;
import 'package:xueci/ui/shell.dart' show XueCiApp;
import 'package:xueci/ui/tests.dart' show ptJump;
import 'package:xueci/ui/glass.dart' show Th;
import 'package:xueci/ui/theme.dart' show Pal;
import 'package:xueci/ui/word_ui.dart' show BigMic, Spk;

import 'dna_test.dart' show close, open, steps;
import 'lesson_shots_test.dart' show openLesson;
import 'peta_bab_test.dart' show boot;
import 'screens_test.dart' show clockMin, loadFonts, sample;

int _hash(List<String> l) {
  var x = 0x811c9dc5;
  for (final b in utf8.encode(l.join('|'))) {
    x = ((x ^ b) * 0x01000193) & 0xffffffff;
  }
  return x;
}

void main() {
  setUpAll(loadFonts);
  tearDown(() {
    Native.off = true;
    Native.androidTest = null;
    Native.callTest = null;
    Native.I.ttsTest = 'missing';
    app.ttsTest = false;
  });

  /// ten days of [practice] only, from an empty phone
  Future<App> tenDays(void Function(App a, int day) practice) async {
    var clock = clockMin;
    final a = app = await App.boot(backend: MemoryBackend(), random: LcgRandom(3), clock: () => clock, tzOffset: -420, sysLang: 'en');
    await a.ensureGram();
    await a.ensureBct();
    for (var d = 0; d < 10; d++) {
      practice(a, d);
      practice(a, d);
      if (d < 9) clock += 1440;
    }
    return a;
  }

  TestWidgetsFlutterBinding.ensureInitialized();
  for (final (name, practice) in <(String, void Function(App, int))>[
    ('business words', (a, d) => a.bprog.answer(a.lm.bct!.words[d].h, true)),
    ('grammar', (a, d) => a.gprog.answer(a.gram!.byId.keys.elementAt(d), true)),
    ('a stage of a lesson', (a, d) => LessonMarks.stagePassed(a, 'h1-01', d % 6, inRow: 1)),
    ('speaking practice', (a, d) => ShadowMarks.finished(a, 'sh1-0${d % 9 + 1}', 90)),
    ('a paper', (a, d) => a.lm.mockSaveRaw(1, 100, 200, [50, 50, null], 20, true)),
  ]) {
    test('ten days of only $name are ten days of practice (QA A-M1)', () async {
      final a = await tenDays(practice);
      expect(a.lm.streak().days, 10);
      expect(a.lm.studyDays().length, 10);
      // they travel in a backup, both ways of reading it
      final bytes = makeBackupBytes(a, includeLogs: true);
      for (final mode in RestoreMode.values) {
        final b = await App.boot(backend: MemoryBackend(), random: LcgRandom(3), clock: () => a.lm.now(), tzOffset: -420, sysLang: 'en');
        expect(await applyRestore(b, (await readBackupBytes(b, bytes))!, mode: mode), isTrue);
        expect(b.lm.studyDays().length, 10, reason: '$mode');
      }
      // and go with the answer history when that is deleted
      a.lm.clearLog();
      expect(a.lm.studyDays(), isEmpty);
    });
  }

  test('a learner of business words is not told they were away', () async {
    final a = await tenDays((a, d) => d == 0 ? a.lm.answer(a.lm.V.data[0], Ans('m', true, ms: 2000)) : a.bprog.answer(a.lm.bct!.words[d].h, true));
    expect(a.lm.sinceLast()!.gap, 0);
  });

  test('a placement test alone is no day of practice', () async {
    final a = await tenDays((a, d) => a.lm.answer(a.lm.V.data[d], Ans('m', true, ms: 2000, placement: true)));
    expect(a.lm.studyDays(), isEmpty);
  });

  test('a log that is full keeps the days of the answers it lets go', () async {
    var clock = clockMin;
    final a = await App.boot(backend: MemoryBackend(), random: LcgRandom(3), clock: () => clock, tzOffset: -420, sysLang: 'en');
    final first = a.lm.today();
    // 300 days of 100 answers: two thousand more than the log holds
    a.lm.logA = [
      for (var d = 0; d < 280; d++)
        for (var k = 0; k < 100; k++) LogE(clock + d * 1440 + k ~/ 10, a.lm.V.data[k].id, 'm', 3, 20, null, 0),
    ];
    clock += 280 * 1440;
    for (var d = 0; d < 20; d++) {
      for (var k = 0; k < 100; k++) {
        a.lm.answer(a.lm.V.data[k], Ans('m', true, ms: 2000));
      }
      if (d < 19) clock += 1440;
    }
    expect(a.lm.allLog().length, lessThanOrEqualTo(28000));
    expect(a.lm.studyDays().length, 300);
    expect(a.lm.studyDays(), contains(first));
    expect(a.lm.streak().days, 300);
  });

  // the modules of 2.0.9 (words, core words), taken from its own build
  const old = <String, (int, int, int)>{
    'ba-01': (111, 1585353212, 634038212),
    'ba-02': (185, 3494644073, 3705034155),
    'ba-03': (60, 3255601742, 2508240006),
    'ba-04': (82, 2950499000, 567348236),
    'ba-05': (39, 3164910870, 997729021),
    'ba-06': (57, 4235012682, 989203193),
    'ba-07': (31, 3645518335, 1927107025),
    'ba-08': (14, 777632597, 4142745730),
    'bb-01': (739, 2230645097, 2884225396),
    'bb-02': (446, 2105696237, 1618384371),
    'bb-03': (444, 2916343965, 3598190574),
    'bb-04': (523, 2788880086, 2275303368),
    'bb-05': (642, 3236293515, 3134967825),
    'bb-06': (345, 1602873378, 773129658),
    'bb-07': (357, 1811275470, 2156823111),
    'bb-08': (504, 787778334, 3021609546),
  };
  test('the BCT modules before the Content 3.0 package are those of 2.0.9 (QA A-m1)', () async {
    final a = app = await App.boot(backend: MemoryBackend(), clock: () => clockMin, tzOffset: -420, sysLang: 'en');
    await SyllabusEngine.loadExtras(a);
    final now = {
      for (final bk in const ['a', 'b'])
        for (final m in SyllabusEngine.bctModulesBefore(a, bk, 4))
          m.id: (
            m.words.length,
            _hash([for (final w in m.words) w.h]..sort()),
            _hash([for (final w in m.core) w.h]..sort()),
          ),
    };
    expect(now, old);
    // so a module finished there stays finished after the update
    for (final bk in const ['a', 'b']) {
      for (final m in SyllabusEngine.bctModulesBefore(a, bk, 4)) {
        a.note
          ..clear()
          ..addAll({'sy': {'m': [m.id], 'g': [m.id]}, 'sy2': 1, 'sy3': 1, 'sy4': 1});
        a.bprog.j = {for (final w in m.core.take((m.core.length * .7).ceil())) w.h: [5, 30, a.lm.now(), 3, 3]};
        SyllabusEngine.clearCache();
        final p = SyllabusEngine.bctProgressFor(a, bk).firstWhere((p) => p.mod.id == m.id);
        expect(p.state, ChapterState.done, reason: m.id);
      }
    }
  });

  test('a damaged list of the last BCT answers is moved aside: backup and Drive stay open (QA A-m2)', () {
    final dir = Directory.systemTemp.createTempSync('bctl');
    addTearDown(() => dir.deleteSync(recursive: true));
    File('${dir.path}/xc_schema.json').writeAsStringSync('4');
    File('${dir.path}/xc_bctl.json').writeAsStringSync('[[1,"x"');
    final s = Store(FileBackend(dir))..open();
    expect(s.get('xc_bctl', null), isNull);
    expect(s.hasProtectedFiles, isFalse);
  });

  test('a file the phone refuses to read at one start is left where it is: the realm is back at the next (QA B1)', () async {
    final dir = Directory.systemTemp.createTempSync('refused');
    addTearDown(() => dir.deleteSync(recursive: true));
    const realm = '{"r":3,"lv":3}';
    File('${dir.path}/xc_schema.json').writeAsStringSync('4');
    File('${dir.path}/xc_lvl.json').writeAsStringSync(realm);
    void refuse(File f) {
      if (f.path.endsWith('xc_lvl.json')) throw const FileSystemException('busy');
    }

    // one failed read is asked again
    var left = 1;
    var s = Store(FileBackend(dir)..beforeRead = (f) => left-- > 0 ? refuse(f) : null)..open();
    expect((s.get('xc_lvl', null) as Map?)?['r'], 3);
    // two: this run goes without it, says so and writes nothing over it
    s = Store(FileBackend(dir)..beforeRead = refuse)..open();
    expect(s.hasProtectedFiles, isTrue);
    s.set('xc_lvl', {'r': 0});
    await s.persist();
    expect(File('${dir.path}/xc_lvl.json').readAsStringSync(), realm);
    s = Store(FileBackend(dir))..open();
    expect((s.get('xc_lvl', null) as Map?)?['r'], 3);
    expect(s.hasProtectedFiles, isFalse);
    // refused at two starts in a row: moved aside, whole, or backup and Drive would stay closed for ever
    Store(FileBackend(dir)..beforeRead = refuse).open();
    s = Store(FileBackend(dir)..beforeRead = refuse)..open();
    expect(s.hasProtectedFiles, isFalse);
    final aside = dir.listSync().whereType<File>().where((f) => f.path.endsWith('.damaged')).single;
    expect(aside.readAsStringSync(), realm);
    // and brought back by the first start that can read it (QA round 2, B1)
    s = Store(FileBackend(dir))..open();
    expect((s.get('xc_lvl', null) as Map?)?['r'], 3);
    expect(dir.listSync().where((f) => f.path.endsWith('.damaged')), isEmpty);
    // never over what was written since, and never after the learner deleted it
    for (final wipe in [false, true]) {
      Store(FileBackend(dir)..beforeRead = refuse).open();
      s = Store(FileBackend(dir)..beforeRead = refuse)..open();
      s.set('xc_lvl', {'r': 1});
      await s.persist();
      if (wipe) {
        s.remove('xc_lvl');
        await s.persist();
      }
      s = Store(FileBackend(dir))..open();
      expect((s.get('xc_lvl', null) as Map?)?['r'], wipe ? null : 1);
      File('${dir.path}/xc_lvl.json').writeAsStringSync(realm);
    }
  });

  test('"I don\'t know" alone answers nothing, unless the talk names it (QA M9)', () async {
    final a = app = await App.boot(backend: MemoryBackend(), clock: () => clockMin, tzOffset: -420, sysLang: 'en');
    final all = await DailyBank.load(a.bundle);
    final open = <String>[];
    for (final s in all.all) {
      for (final (k, t) in s.turns.indexed) {
        for (final z in ['我不知道', '对不起，我也不知道。', '不太清楚', '我不明白。']) {
          if (t.accept.hasMatch(z)) open.add('${s.id} $k');
        }
        expect(t.accept.hasMatch(t.sampleZh.replaceAll(RegExp(r'\{\w+\}'), '三')), isTrue, reason: '${s.id} $k: its own model');
      }
    }
    expect(open.toSet(), {'h1-19 2', 'h3-05 3', 'h6-35 0'});
    expect(DailyTurn.isShrug('我不知道'), isTrue);
    for (final z in ['我知道了', '不知道，下次再去吧', '不', '我不去', '好']) {
      expect(DailyTurn.isShrug(z), isFalse, reason: z);
    }
  });

  /// Android with a microphone that works and hears nothing
  void silence() {
    Native.androidTest = true;
    Native.callTest = (method, args) async => switch (method) { 'listenStart' => '[]', 'asrPrepare' => 'none', _ => null };
  }

  Future<void> tapMic(WidgetTester t) async {
    await t.tap(find.descendant(of: find.byType(TiruMic), matching: find.byType(Press)).last, warnIfMissed: false);
    await steps(t, 6);
    app.toastV.value = null;
  }

  Future<void> tapText(WidgetTester t, String s) async {
    app.toastV.value = null;
    await steps(t, 2);
    await t.ensureVisible(find.text(s).first);
    await steps(t, 1);
    await t.tap(find.text(s).first, warnIfMissed: false);
    await steps(t, 8);
  }

  testWidgets('Tiru with a microphone that hears nothing can still be finished (QA M6)', (t) async {
    silence();
    t.view.physicalSize = const Size(412, 892) * 2.625;
    t.view.devicePixelRatio = 2.625;
    addTearDown(t.view.reset);
    await openLesson(t, 'h1-01', 0, {...sample(), 'hsk16_theme': '"light"', 'xc_onb': '1'});
    app.canListen = true;
    app.note['sl'] = {'h1-01': (LessonMark(d: app.lm.today(), st: 4)..s6 = 15).toJson()};
    app.go('lesson');
    await t.pumpWidget(const XueCiApp());
    await steps(t, 30);
    await tapText(t, app.t.lsStStart);
    StageScreenState st() => t.state<StageScreenState>(find.byType(StageScreen));
    expect(st().s, LStage.tiru);
    final n = st().quiz.items.length;
    for (var k = 0; k < n; k++) {
      await t.pump(const Duration(milliseconds: StageScreenState.typingMs + 100));
      await steps(t, 4);
      if (k == 0) {
        for (var x = 0; x < StageScreenState.silentMost; x++) {
          expect(find.text(app.t.lsFollowNoScore), findsNothing, reason: 'try ${x + 1} is only a try');
          await tapMic(t);
        }
      }
      await tapText(t, app.t.lsFollowNoScore);
    }
    await steps(t, 20);
    expect(st().phase, StagePhase.result);
    expect(st().passed, isTrue);
    expect(st().best, isEmpty);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 7));
  });

  testWidgets('HSKK mock: a refused microphone has a way on, and ✕ while speaking asks first (QA M7, M8)', (t) async {
    await boot(t);
    Native.androidTest = true;
    Native.I.ttsTest = 'ready';
    app.ttsTest = true;
    var mic = 'denied', stops = 0;
    Native.callTest = (m, a) async {
      if (m == 'voicePlay') return true;
      if (m == 'listenStop') stops++;
      if (m == 'listenStart') return mic == 'open' ? Future<Object?>.delayed(const Duration(seconds: 60), () => '[]') : mic;
      return null;
    };
    await t.runAsync(() => app.loadSpk());
    await open(t, const Size(412, 892), 1, () => app.startHk(1, mock: true));
    await t.tap(find.textContaining(app.t.hkStart).last);
    await steps(t, 30);
    Native.off = false;
    app.canListen = true;
    await t.tap(find.text(app.t.next).last);
    await steps(t, 60);
    app.toastV.value = null;
    expect(app.micBlocked, isTrue);
    expect(find.text(app.t.spkDenied), findsWidgets);
    expect(find.text(app.t.next), findsOneWidget, reason: 'the question can be left behind');
    mic = 'open';
    await t.tap(find.text(app.t.next));
    await steps(t, 60);
    expect(find.text(app.t.hkListening), findsOneWidget, reason: 'the second question listens');
    app.backHook!();
    await steps(t, 20);
    expect(testHidden.value, isTrue);
    expect(find.text(app.t.testLeaveStay), findsOneWidget, reason: 'the answer under way is not ended unasked');
    expect(stops, greaterThan(0));
    await t.tap(find.text(app.t.testLeaveStay));
    await steps(t, 30);
    expect(find.text(app.t.hkListening), findsOneWidget, reason: 'the same question is said again');
    Native.off = true;
    await close(t);
    await t.pump(const Duration(seconds: 61));
  });

  testWidgets('a card says its word in the reading it teaches: 长 zhǎng is not 长 cháng (designer D2)', (t) async {
    await boot(t);
    final d = app.lm.V.data.firstWhere((w) => w.h == '长' && w.p == 'zhǎng');
    app.runner.pending = Pending('card', [Item.card(d)]);
    app.go('card');
    await open(t, const Size(412, 892), 1, () {});
    final spk = [for (final s in t.widgetList<Spk>(find.byType(Spk))) if (s.text == '长') s];
    expect(spk, isNotEmpty);
    expect(spk.every((s) => s.pinyin == 'zhǎng'), isTrue);
    await close(t);
  });

  // a page that takes its margins from the window, put in a narrow box, left its words a column of a letter or two
  testWidgets('a tablet lying down: the HSKK pages and a BCT part\'s opening have room for their words (designer D3)', (t) async {
    const size = Size(1280, 800);
    List<String> squeezed() => [
      for (final x in t.renderObjectList<RenderParagraph>(find.byType(RichText)))
        if (x.text.toPlainText().length > 8 && x.size.width < 110 && x.size.height > 90) x.text.toPlainText(),
    ];
    await boot(t);
    await t.runAsync(() async {
      await app.loadSpk();
      await app.ensureBct();
    });
    await open(t, size, 1, () => app.startHk(2, mock: true));
    expect(find.textContaining(app.t.hkStart), findsWidgets);
    expect(squeezed(), isEmpty, reason: 'the opening');
    hkTestMock = HkMock(2, [
      for (final (k, n) in hkPaper(2))
        for (final x in app.spkBank!.of(2, k).take(n)) HkTask(x)..score = 70,
    ], 0);
    addTearDown(() => hkTestMock = null);
    app.go('exam');
    await steps(t, 24);
    app.startHk(2, mock: true);
    await steps(t, 24);
    expect(find.text(app.dna.adviceT), findsOneWidget);
    expect(squeezed(), isEmpty, reason: 'the result');
    app
      ..go('home')
      ..mockBook = 'a'
      ..mockShort = false
      ..mockMode = true
      ..go('quiz');
    await steps(t, 24);
    app.runner.mockStart();
    app.changed();
    await steps(t, 24);
    expect(squeezed(), isEmpty, reason: 'the part\'s opening');
    app.go('home');
    await steps(t, 24);
    await close(t);
  });

  testWidgets('with the phone\'s animations off the recording clock still counts seconds (QA S4)', (t) async {
    t.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await boot(t);
    Widget mic(bool busy) => Th(
      p: Pal.byKey('light'),
      acc: const Color(0xFF7A2233),
      rc: const Color(0xFF7A2233),
      low: true,
      full: false,
      fs: 1,
      child: Directionality(textDirection: TextDirection.ltr, child: MediaQuery(data: const MediaQueryData(disableAnimations: true), child: BigMic(busy: busy, seconds: 30, onTap: () {}))),
    );
    await t.pumpWidget(mic(false));
    await t.pumpWidget(mic(true));
    await t.pump(const Duration(milliseconds: 100));
    await t.pump(const Duration(seconds: 3));
    expect(find.text('0:27'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('with the phone\'s animations off, time is still time: the way on after a right answer, a question\'s clock', (t) async {
    t.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await boot(t);
    var on = 0;
    await t.pumpWidget(Th(
      p: Pal.byKey('light'),
      acc: const Color(0xFF7A2233),
      rc: const Color(0xFF7A2233),
      low: true,
      full: false,
      fs: 1,
      child: Directionality(textDirection: TextDirection.ltr, child: MediaQuery(data: const MediaQueryData(), child: AutoNext(onDone: () => on++))),
    ));
    await t.pump(const Duration(milliseconds: 1200));
    expect(on, 0, reason: 'the right answer stays in sight');
    await t.pump(const Duration(milliseconds: 400));
    expect(on, 1);

    // the placement test: a second into its first question the clock has not run out
    app.lm.setRealm(0, 'test', {'m': 0, 'per': const [0, 0, 0, 0, 0, 0], 'pt': const []});
    await open(t, const Size(412, 892), 1, () => app.go('placement'));
    ptJump((_) => true);
    await steps(t, 25);
    await steps(t, 50);
    final sec = [for (final x in t.widgetList<Text>(find.byType(Text))) ?int.tryParse(x.data ?? '')].single;
    expect(sec, inInclusiveRange(16, 19), reason: 'three seconds of its twenty are gone');
    await close(t);
  });

  test('grammar practice takes every order that says the same, and marks the pattern where it stands alone', () async {
    final a = await tenDays((_, _) {});
    final b = (await a.ensureGram())!;
    GItem item(String z, List<String> right) =>
        GItem(b.pts.first, 'order', Word(l: 1, n: 0, u: 0, h: '去', p: '', s: const [], z: z), right, -1, z, right);
    final it = item('我明天去学校。', const ['我', '明天', '去', '学校']);
    expect(gOrderOk(it, const ['我', '明天', '去', '学校']), isTrue);
    expect(gOrderOk(it, const ['明天', '我', '去', '学校']), isTrue, reason: 'the time may come first');
    expect(gOrderOk(it, const ['明天', '去', '我', '学校']), isFalse);
    final two = item('因为下雨，所以我没去。', const ['因为', '下雨，', '所以', '我', '没去']);
    expect(gOrderOk(two, const ['所以', '我', '没去', '因为', '下雨，']), isFalse);
    expect(gOrderOk(two, two.right), isTrue);
    // 他现在在家: the pattern's 在 is the second one, which is also the one that was the gap
    final at = b.pts.firstWhere((p) => p.keys.contains('在') && p.blk.contains('现在'));
    expect(at.keySpanIn('他现在在家。')?.$2, 3);
  });

  test('the year looked back on stays in the list once its week on Home is over', () async {
    final a = await tenDays((_, _) {});
    final now = a.lm.dayDate(a.lm.today());
    final y = now.year - 1, thu = a.lm.dayNumberOf(DateTime.utc(y, 6, 3));
    final ws = a.wraps.weekOf(thu);
    final had = a.wraps.exportJ();
    a.wraps.restore({
      'w': {
        ...?(had?['w'] as Map?),
        '$ws': {'d': 3, 'm': 20, 'a': 60, 'ok': 50, 'sk': <String, dynamic>{}, 'nw': 5, 'so': 1, 'from': ws, 'to': ws + 6},
      },
    });
    final years = a.wraps.archive().where((r) => r.kind == 'year').toList();
    expect([for (final r in years) r.key], ['y$y']);
    expect(years.single.now['a'], greaterThanOrEqualTo(60));
  });
}
