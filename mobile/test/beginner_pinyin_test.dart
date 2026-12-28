// Josh, 28 Dec 2026: "HSK 1 dan 2 seharusnya ada pinyinnya semua, bukan hanzi aja atau double hanzi". Every page and
// every question of every HSK 1–2 chapter is opened: each hanzi on it has its pinyin on the same page, and no hanzi
// stands there twice. Shots of each kind of question: goldens/py/ (look at them).
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/chapter_quiz.dart';
import 'package:xueci/app/lesson.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/app/chapter_test.dart';
import 'package:xueci/app/syllabus.dart';
import 'package:xueci/ui/art_img.dart';
import 'package:xueci/ui/chapter_test.dart';
import 'package:xueci/ui/syllabus_screen.dart' show chapterPageOf, modulePageOf;
import 'package:xueci/ui/lesson.dart' show loadLesson;
import 'package:xueci/ui/lesson/common.dart' show Verdict;
import 'package:xueci/ui/lesson/stage_flow.dart';
import 'package:xueci/ui/lesson/story_pics.dart';
import 'package:xueci/ui/py_scope.dart';
import 'package:xueci/ui/shell.dart' show SoulOrbButton, TabBar2, XueCiApp;
import 'package:xueci/ui/theme.dart' show F;

import 'lesson_shots_test.dart' show openLesson;
import 'screens_test.dart' show loadFonts, sample;
import 'story_pics_test.dart' show storyArt, storyBook;

String _norm(String s) => s.toLowerCase().replaceAll('shuí', 'shéi').replaceAll(RegExp(r"[\s'’,.?!:;、，。？！：；＿_…·]"), '');
/// 一 and 不 change their tone inside a sentence, 儿 becomes an r
String _toneless(String s) {
  const m = {'ā': 'a', 'á': 'a', 'ǎ': 'a', 'à': 'a', 'ē': 'e', 'é': 'e', 'ě': 'e', 'è': 'e', 'ī': 'i', 'í': 'i', 'ǐ': 'i', 'ì': 'i', 'ō': 'o', 'ó': 'o', 'ǒ': 'o', 'ò': 'o', 'ū': 'u', 'ú': 'u', 'ǔ': 'u', 'ù': 'u', 'ǖ': 'ü', 'ǘ': 'ü', 'ǚ': 'ü', 'ǜ': 'ü'};
  return s == 'ér' ? 'r' : s.split('').map((c) => m[c] ?? c).join();
}

final _run = RegExp(r'[\u4E00-\u9FFF＿]+');

typedef _Txt = (String text, String? font, Element at);

List<_Txt> _texts(WidgetTester t) => [
  for (final e in find.byType(RichText).evaluate())
    // the tab bar's seals are the app's, not the chapter's
    if (e.findAncestorWidgetOfExactType<TabBar2>() == null && e.findAncestorWidgetOfExactType<SoulOrbButton>() == null)
    if ((e.widget as RichText).text.toPlainText(includeSemanticsLabels: false) case final s when s.trim().isNotEmpty)
      (s, _font((e.widget as RichText).text), e),
];
String? _font(InlineSpan s) {
  String? f;
  s.visitChildren((x) {
    if (x is TextSpan && x.style?.fontFamily != null) f ??= x.style!.fontFamily;
    return true;
  });
  return f;
}

/// what of the page has no pinyin, and what stands on it twice
List<String> _faults(WidgetTester t, {String bare = ''}) {
  final all = _texts(t);
  final page = _norm([for (final x in all) if (x.$2 != F.brush) x.$1].join(' '));
  final out = <String>[];
  final loose = _toneless(page);
  final seen = <String, Set<Element?>>{};
  for (final (s, font, at) in all) {
    // (好, the seal of a chapter: the app's own mark)
    if (font == F.brush || !hasHan(s) || s == bare || s.startsWith('Cap 好')) continue;
    final whole = _norm(pyOf(s));
    final ok = page.contains(whole) || _run.allMatches(s).every((m) => !hasHan(m[0]!) || page.contains(_norm(pyOf(m[0]!))) || loose.contains(_toneless(_norm(pyOf(m[0]!)))));
    if (!ok) out.add('no pinyin: $s ($whole) in ${s.length > 1 ? [for (final x in all) x.$1].join(' | ') : ''}');
    // a sentence cut into pieces says a word as often as it stands in it; an answer may name the option it means
    if (at.findAncestorWidgetOfExactType<Wrap>() == null && at.findAncestorWidgetOfExactType<Verdict>() == null) (seen[s] ??= {}).add(at);
  }
  for (final e in seen.entries) {
    if (e.value.length > 1 && _run.stringMatch(e.key) == e.key) out.add('twice: ${e.key}');
  }
  return out;
}

Future<void> _pumps(WidgetTester t, [int n = 4]) async {
  for (var k = 0; k < n; k++) {
    await t.pump(const Duration(milliseconds: 250));
  }
}

StageScreenState _st(WidgetTester t) => t.state<StageScreenState>(find.byType(StageScreen));

Future<void> _open(WidgetTester t, String id, {int s6 = 0, bool sheet = false, Size size = const Size(412, 1400), double text = 1, String lang = 'id', bool revisit = false}) async {
  t.view.physicalSize = size * 2;
  t.view.devicePixelRatio = 2;
  t.platformDispatcher.textScaleFactorTestValue = text;
  StoryPics.preview = true;
  storyArt(id);
  ArtStore.testIndex = {...ArtStore.testIndex!};
  Native.I.ttsTest = 'ready';
  await openLesson(t, id, 0, {...sample(), if (sheet) 'xc_lvl': '{"r":3,"lv":3,"src":"test","at":1,"m":2,"pt":[1],"hist":[[3,1,"test"]]}', 'hsk16_theme': '"light"', 'xc_onb': '1'}, book: () => storyBook(const {1, 2}), lang: lang, revisit: revisit);
  // the book as the app reads it (names in letters in the translations)
  await t.runAsync(() async {
    LessonBook.cur = null;
    await loadLesson(app, id, revisit: revisit);
  });
  expect(LessonBook.cur, isNotNull);
  app.ttsTest = true;
  app.note['back'] = app.lm.today();
  app.note[id.startsWith('b') ? 'slb' : 'sl'] = {id: (revisit ? (LessonMark(st: LessonMarks.steps, d: app.lm.today() - 3, rv: app.lm.today(), q: 90)..s6 = 63) : (LessonMark(d: app.lm.today(), st: 0)..s6 = s6)).toJson()};
  app.go(sheet ? 'syllabus' : 'lesson');
  await t.pumpWidget(const XueCiApp());
  await _pumps(t, 6);
}

Future<void> _close(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 8));
  t.view.reset();
  t.platformDispatcher.clearTextScaleFactorTestValue();
}

Future<void> _shot(WidgetTester t, String name) async {
  if (!autoUpdateGoldenFiles) return;
  for (var k = 0; k < 2; k++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
    await t.pump(const Duration(milliseconds: 300));
  }
  await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/py/$name.png'));
}

final shots = <String>{};

/// every stage of a lesson: its opening, what it shows, each question before and after its answer, its result
Future<void> _walk(WidgetTester t, String id, Set<String> faults, {Size size = const Size(412, 1400), double text = 1, String lang = 'id', String as = ''}) async {
  final one = as.isNotEmpty || id.endsWith('01');
  for (final s in LStage.values) {
    await _open(t, id, s6: (1 << s.index) - 1, size: size, text: text, lang: lang);
    void look(String at, {String bare = ''}) => faults.addAll([for (final f in _faults(t, bare: bare)) '$id ${s.name} $at: $f']);
    look('intro');
    await t.tap(find.text(app.t.lsStStart).first, warnIfMissed: false);
    await _pumps(t);
    final st = _st(t);
    for (final ph in [StagePhase.seen, StagePhase.card, StagePhase.listen]) {
      if (st.phase != ph) continue;
      final n = ph == StagePhase.seen ? st.seenWords.length : 1;
      for (var k = 0; k < n; k++) {
        // ignore: invalid_use_of_protected_member
        if (ph == StagePhase.seen) st.setState(() => st.seenAt = k);
        await _pumps(t);
        look('${ph.name} $k');
        if (one && k == 0) await _shot(t, '$as$id-${ph.name}');
      }
    }
    if (s != LStage.dengar) {
      // ignore: invalid_use_of_protected_member
      st.setState(() => st.phase = StagePhase.run);
      for (var k = 0; k < st.quiz.items.length; k++) {
        for (final after in [false, true]) {
          if (after && s == LStage.tiru) continue;
          // ignore: invalid_use_of_protected_member
          st.setState(() {
            st.i = k;
            st.ok = after ? false : null;
            st.picked = after ? (st.quiz.items[k].ans == 0 ? 1 : 0) : -1;
            if (after) st.quiz.first[k] = false;
          });
          await _pumps(t);
          final q = st.q;
          look('${q.kind.name}${after ? ' answered' : ''}', bare: q.kind == QKind.tone ? q.ask : '');
          if (shots.add('$as${id.substring(0, 2)}${q.kind.name}$after')) await _shot(t, '$as${id.substring(0, 2)}-${q.kind.name}${after ? '-after' : ''}');
        }
      }
      // ignore: invalid_use_of_protected_member
      st.setState(() => st.phase = StagePhase.result);
      await _pumps(t);
      // (two questions may ask about one word)
      faults.addAll([for (final f in _faults(t)) if (!f.startsWith('twice')) '$id ${s.name} result: $f']);
      if (one) await _shot(t, '$as$id-result-${s.name}');
    }
    await _close(t);
  }
}

/// a page on its own over the app
Future<void> _put(WidgetTester t, Widget w, Size size) async {
  t.view.physicalSize = size * 2;
  Navigator.of(t.element(find.byType(StageScreen, skipOffstage: false).first), rootNavigator: true).push(MaterialPageRoute<void>(builder: (_) => w));
  await _pumps(t, 6);
}

Future<void> _page(WidgetTester t, Widget w, String id, Set<String> faults, {bool shot = false}) async {
  await _put(t, w, const Size(412, 2600));
  faults.addAll([for (final f in _faults(t)) '$id page: $f']);
  if (shot) await _shot(t, '$id-page');
  for (final tab in [app.lang == 'id' ? 'Dialog' : '', 'Kosakata', 'Tata']) {
    final f = find.textContaining(RegExp('^$tab'));
    if (f.evaluate().isEmpty) continue;
    await t.tap(f.first, warnIfMissed: false);
    await _pumps(t);
    // (过 guo and 过 guò are two words of one list)
    faults.addAll([for (final f in _faults(t)) if (tab != 'Kosakata' || !f.startsWith('twice')) '$id page $tab: $f']);
    if (shot) await _shot(t, '$id-page-${tab[0]}');
  }
}

Future<void> _skip(WidgetTester t, SkipTest test, String id, Set<String> faults, {bool shot = false}) async {
  if (test.level > 2) return;
  await _put(t, SkipTestPage(test: test, passed: () {}), const Size(412, 892));
  final st = t.state<SkipTestPageState>(find.byType(SkipTestPage));
  final seen = <String>{};
  for (var k = 0; k <= st.qs.length; k++) {
    // ignore: invalid_use_of_protected_member
    st.setState(() {
      st.at = k;
      if (k == st.qs.length) st.picks.addAll([for (final _ in st.qs) -1]);
    });
    await _pumps(t);
    final kind = k == st.qs.length ? 'result' : st.qs[k].kind.name;
    if (k == st.qs.length) t.view.physicalSize = const Size(412, 2000) * 2;
    await _pumps(t, 2);
    faults.addAll([for (final f in _faults(t)) '$id skip $kind: $f']);
    if (shot && seen.add(kind)) await _shot(t, '$id-skip-$kind');
  }
}

void main() {
  setUpAll(loadFonts);
  tearDown(() {
    StoryPics.preview = false;
    ArtStore.testIndex = null;
    ArtStore.testRead = null;
    Native.I.ttsTest = 'missing';
  });

  // {slot}你要去哪儿 once had no reading for its slot: 明天上午 stood there without pinyin
  test('a slot of a dialogue line is in its pinyin too', () {
    final talks = json.decode(File('../content/speak/daily_talk.json').readAsStringSync()) as List;
    for (final x in talks.cast<Map>()) {
      for (final t in [...(x['turns'] as List).cast<Map>(), x['close'] as Map]) {
        if (t['py'] == null) continue;
        expect('${t['py']}'.contains('{slot}'), '${t['zh']}'.contains('{slot}'), reason: '${x['id']}: ${t['zh']}');
      }
    }
  });

  for (final lv in [1, 2]) {
    for (var c = 1; c <= 10; c++) {
      final id = 'h$lv-${'$c'.padLeft(2, '0')}';
      testWidgets('$id: every stage and question has its pinyin, no hanzi twice', (t) async {
        final faults = <String>{};
        await _walk(t, id, faults);
        // the chapter's page: dialogue, words, grammar
        await _open(t, id);
        late final ChapterProgress cp;
        cp = SyllabusEngine.progressFor(app, lv).firstWhere((x) => x.ch.id == id);
        await _page(t, chapterPageOf(cp), id, faults, shot: c == 1);
        // the test that skips the chapter
        await _skip(t, SkipTest.chapter(cp.ch), id, faults, shot: c == 1);
        await _close(t);
        debugPrint(faults.join('\n'));
        expect(faults, isEmpty);
      });
    }
  }

  // small phone with large words, the other languages
  for (final (id, pre, size, text, lang) in [('h1-02', 'small-', const Size(360, 680), 1.0, 'vi'), ('h2-04', 'big-', const Size(412, 892), 1.6, 'th')]) {
    testWidgets('$id $pre$lang fits', (t) async {
      final faults = <String>{};
      await _walk(t, id, faults, size: size, text: text, lang: lang, as: pre);
      debugPrint(faults.join('\n'));
      expect(faults, isEmpty);
    });
  }

  for (var c = 1; c <= 8; c++) {
    testWidgets('ba-0$c, bb-0$c: a BCT module goes as HSK 1–2', (t) async {
      final faults = <String>{};
      for (final id in ['ba-0$c', 'bb-0$c']) {
        await _walk(t, id, faults);
        await _open(t, id);
        final mod = SyllabusEngine.bctProgressFor(app, id[1]).firstWhere((x) => x.mod.id == id);
        await _page(t, modulePageOf(mod), id, faults, shot: c == 1);
        await _skip(t, SkipTest.module(mod.mod), id, faults, shot: c == 1);
        await _close(t);
      }
      debugPrint(faults.join('\n'));
      expect(faults, isEmpty);
    });
  }

  for (final id in ['h1-02', 'h2-01']) {
    testWidgets('$id: the revisit', (t) async {
      final faults = <String>{};
      await _open(t, id, revisit: true);
      faults.addAll([for (final f in _faults(t)) '$id opening: $f']);
      await _shot(t, '$id-rv');
      await t.tap(find.text(app.mapc.rvGo).first, warnIfMissed: false);
      await _pumps(t, 6);
      faults.addAll([for (final f in _faults(t)) '$id role: $f']);
      await _shot(t, '$id-rv-role');
      await _close(t);
      debugPrint(faults.join('\n'));
      expect(faults, isEmpty);
    });
  }
}
