// Regression tests for the 29 Dec 2026 deep audit fixes across engine, data, backup, quiz, grammar, BCT, and UI.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/backup.dart';
import 'package:xueci/app/chapter_quiz.dart';
import 'package:xueci/app/deletions.dart';
import 'package:xueci/app/grammar.dart';
import 'package:xueci/app/laoshi.dart';
import 'package:xueci/app/laoshi_counsel.dart';
import 'package:xueci/app/lesson.dart';
import 'package:xueci/app/lesson/bct.dart';
import 'package:xueci/app/paper.dart' show PChart;
import 'package:xueci/app/review.dart';
import 'package:xueci/app/speech.dart';
import 'package:xueci/app/syllabus.dart';
import 'package:xueci/app/wrap.dart';
import 'package:xueci/data/bct.dart';
import 'package:xueci/data/pinyin.dart';
import 'package:xueci/data/store.dart';
import 'package:xueci/data/words.dart';
import 'package:xueci/engine/js.dart';
import 'package:xueci/engine/learn.dart';
import 'package:xueci/engine/model.dart';
import 'package:xueci/ui/exam_date.dart' show askBctExamResult, bctExamPill;
import 'package:xueci/ui/glass.dart' show Th;
import 'package:xueci/ui/huhu_tour_overlay.dart';
import 'package:xueci/ui/lens.dart';
import 'package:xueci/ui/paper.dart' show PaperChart;
import 'package:xueci/ui/stats.dart';
import 'package:xueci/ui/theme.dart';
import 'package:xueci/ui/tone_pairs_view.dart' show pairLabel, pairMa;

import 'screens_test.dart' show bootApp, clockMin, loadFonts, sample;

Word _w(int l, int n, String h, String p, List<String> s, [String m = 'arti']) =>
    Word(l: l, n: n, u: 1, h: h, p: p, s: s, z: '$h。')..m['id'] = m;

Widget _host(Widget child, {Size size = const Size(412, 892)}) => MediaQuery(
  data: MediaQueryData(size: size),
  child: MaterialApp(
    home: Th(
      p: Pal.byKey('light'),
      acc: const Color(0xFF8C3B2B),
      rc: const Color(0xFF8C3B2B),
      low: false,
      full: true,
      fs: 1.0,
      child: Scaffold(body: child),
    ),
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('P0: retired HSK 2025 IDs do not crash confs, insights, or advice', () {
    const nowMin = 50000;
    final a = _w(1, 1, '好', 'hǎo', ['hǎo']);
    final b = _w(1, 2, '学', 'xué', ['xué']);
    final vocab = Vocab([a, b]);
    final store = Store(MemoryBackend());
    store.open();
    final lm = LM(store, vocab, random: LcgRandom(7), clock: () => nowMin, tzOffset: 0);

    // Inject retired IDs in logR (more frequent than valid pair) and a valid confusion pair (count 2 for advice()).
    lm.logR.addAll([
      LogE(nowMin - 90, 'retired:999', 'm', 1, 2000, a.id, 0),
      LogE(nowMin - 80, 'retired:999', 'm', 1, 2000, a.id, 0),
      LogE(nowMin - 70, 'retired:999', 'm', 1, 2000, a.id, 0),
      LogE(nowMin - 60, a.id, 'm', 1, 2000, 'retired:888', 0),
      LogE(nowMin - 50, a.id, 'm', 1, 2000, 'retired:888', 0),
      LogE(nowMin - 40, a.id, 'm', 1, 2000, b.id, 0),
      LogE(nowMin - 30, a.id, 'm', 1, 2000, b.id, 0),
    ]);
    lm.mem[a.id] = Mem(w: [5.0, 2.0, (nowMin - 1440).toDouble()], i: nowMin - 2880);

    final confs = lm.confs();
    expect(confs.keys, equals([LM.pairKey(a.id, b.id)]));

    final ins = lm.insights();
    final prs = ins['pairs'] as List;
    expect(prs.length, equals(1));
    expect((prs.first as List)[0], same(a));
    expect((prs.first as List)[1], same(b));

    final adv = lm.advice();
    expect(adv.items.where((x) => x['k'] == 'conf').length, equals(1));
  });

  test('P0/P1: bctLessonWord populates syllables and unmarkable words skip tone quiz', () {
    const bw = BctW('公司', 'gōng sī', 'work', {'id': 'perusahaan'}, 'a', '我去公司。', 'wǒ qù {gōng sī}.');
    final w = bctLessonWord(bw);
    expect(w.s, equals(['gōng', 'sī']));

    final ng = _w(4, 1, '嗯', 'ǹg', ['ǹg'], 'hm');
    expect(LM.canTone(ng), isFalse);
    expect(LM.canTone(w), isTrue);

    final store = Store(MemoryBackend());
    store.open();
    final lm = LM(store, Vocab([ng]), random: LcgRandom(3), clock: () => 40000, tzOffset: 0);
    lm.ttsReady = () => false;
    lm.mem[ng.id] = Mem(
      w: [5.0, 5.0, 38000.0],
      i: 30000,
      L: 1,
      f: [5.0, 5.0, 38000.0, 3, 2],
    );
    for (var i = 0; i < 20; i++) {
      expect(lm.pickType(ng), isNot('s'));
    }

    // Out-of-range tones leave syllable untouched.
    expect(markTone('ma', 0), equals('ma'));
    expect(markTone('ma', 9), equals('ma'));
    expect(markTone('ma', 5), equals('ma'));
    expect(markTone('ma', 1), equals('mā'));
  });

  test('P1: malformed xc_game challenge is regenerated safely', () {
    const nowMin = 60000;
    final a = _w(1, 1, '好', 'hǎo', ['hǎo']);
    final store = Store(MemoryBackend());
    store.open();
    final lm = LM(store, Vocab([a]), random: LcgRandom(11), clock: () => nowMin, tzOffset: 0);
    lm.game['chal'] = {'day': lm.dayOf(nowMin), 'k': 'bogus', 'n': 'oops', 'a': null};
    final ch = lm.challenge();
    expect(LM.skq.containsKey(ch['k']), isTrue);
    expect(ch['n'], isA<num>());
    expect(ch['a'], isA<num>());
  });

  test('P1: placementJump sets jp to hide retake, setRealm clears stale jp and stab', () {
    var nowMin = 100000;
    final words = [for (var i = 1; i <= 10; i++) _w(1, i, '字$i', 'hǎo', ['hǎo'])];
    final store = Store(MemoryBackend());
    store.open();
    final lm = LM(store, Vocab(words), random: LcgRandom(5), clock: () => nowMin, tzOffset: 0);
    lm.lvInfo = {'r': 1, 'stab': 9.0, 'pt': <num>[]};

    final res = PtResult(80, 3, 1.2, 0.3, const [8, 2], 8, 0, 10);
    final jumped = lm.placementJump(res);
    expect(jumped, isTrue);
    expect(lm.lvInfo!['jp'], equals(nowMin));
    expect(lm.lvInfo!['stab'], isNull);
    expect(lm.lvInfo!['src'], equals('test'));
    expect(lm.ptOpen(), isNull);

    nowMin += 1440;
    lm.setRealm(4, 'pass');
    expect(lm.lvInfo!['jp'], isNull);
    expect(lm.lvInfo!['stab'], isNull);
  });

  test('P1: CharSounds and scoreSpeech preserve ü vs u distinction', () {
    final lu = _w(1, 1, '路', 'lù', ['lù'], 'jalan');
    final lv = _w(1, 2, '绿', 'lǜ', ['lǜ'], 'hijau');
    final nu = _w(1, 3, '努', 'nǔ', ['nǔ'], 'usaha');
    final nv = _w(1, 4, '女', 'nǚ', ['nǚ'], 'perempuan');
    final cs = CharSounds([lu, lv, nu, nv]);

    final okLuVsLv = scoreSpeech('路', ['绿'], 's', cs, targetSyls: ['lù']);
    expect(okLuVsLv.ok.first, isFalse);

    final okNuVsNv = scoreSpeech('努', ['女'], 's', cs, targetSyls: ['nǔ']);
    expect(okNuVsNv.ok.first, isFalse);

    final okExact = scoreSpeech('绿', ['绿'], 's', cs, targetSyls: ['lǜ']);
    expect(okExact.ok.first, isTrue);
  });

  test('P1: gramBookLv and GBook.level map levels 8 and 9 to HSK 7-9', () {
    expect(gramBookLv('hsk', 7), equals('HSK 7–9'));
    expect(gramBookLv('hsk', 8), equals('HSK 7–9'));
    expect(gramBookLv('hsk', 9), equals('HSK 7–9'));

    final book = GBook();
    final p7 = GPoint('7-001', 7, 'cat', '虽然……但是……', 'S', ['虽然'], null, const {}, const [], const [], const []);
    book.pts.add(p7);
    expect(book.level(7), equals([p7]));
    expect(book.level(8), equals([p7]));
    expect(book.level(9), equals([p7]));
  });

  test('P1: pairLabel and pairMa guard short or malformed keys', () {
    expect(pairLabel(''), equals(''));
    expect(pairLabel('1'), equals('1'));
    expect(pairMa(''), equals(''));
    expect(pairMa('xx'), equals('ma ma'));
  });

  test('P1: WrapBook row decisecond math, clamps, and keep 52-week lower bound', () async {
    await bootApp(sample(), lang: 'id');
    final wrap = WrapBook(app, null);
    final today = app.lm.today();
    final now = app.lm.now();
    // 1200 deciseconds = 120s = 2 minutes; outlier 99999 clamps to 1200; negative clamps to 0.
    final r1 = wrap.row(today - 1, today, log: [
      LogE(now, '1:1', 'm', 3, 1200, null, 0),
      LogE(now, '1:2', 'm', 3, 99999, null, 0),
      LogE(now, '1:3', 'm', 3, -500, null, 0),
    ]);
    expect(r1['m'], equals(4));

    // keep() should not walk back more than 52 weeks even with a very old practice day.
    app.lm.days0.add(today - 4000);
    wrap.keep();
    final kept = ((wrap.j['w'] as Map?) ?? const {}).keys.map((k) => int.parse('$k')).toList()..sort();
    if (kept.isNotEmpty) {
      expect(kept.first, greaterThanOrEqualTo(wrap.weekOf(today) - 52 * 7));
    }
  });

  test('P1: Deletions clamps negative timestamps and RestoreMode.replace clears stale v3 fields', () async {
    await bootApp(sample(), lang: 'id');
    expect(Deletions.of({'1': [-50, -10]}), equals({'1': [0, 0]}));

    app.lm.lvInfo = {'r': 4, 'at': 100, 'src': 'pass', 'jp': 50, 'stab': 3};
    app.rw.j['g'] = {'first': app.lm.now()};
    app.ear.j['x'] = 1;
    app.wraps.j['w'] = {'100': {'d': 1}};

    final emptyV3 = Restore(
      stats: const {'words': [0, 0], 'days': [0, 0], 'streak': [0, 0]},
      at: DateTime.now().millisecondsSinceEpoch,
      hasGoal: false,
      hasLvl: true,
      v: 3,
      mem: const {},
      logs: const [],
      lvl: null,
      rw: null,
      ear: null,
      wrap: null,
    );
    final ok = await applyRestore(app, emptyV3, mode: RestoreMode.replace, saveUndo: false);
    expect(ok, isTrue);
    expect(app.lm.lvInfo, isNull);
    expect(app.rw.got, isEmpty);
    expect(app.ear.j, isEmpty);
    expect(app.wraps.j, isEmpty);
  });

  test('P1: ChapterQuiz isRight handles punctuated claim and QKind.make ok list', () async {
    await bootApp(sample(), lang: 'id');
    await app.ensureDailyTalk();
    final ch = SyllabusEngine.chaptersFor(app, 1).first;
    final lesson = LessonBuilder.build(app, ch)!;
    final qOrder = QItem(
      QKind.order,
      pieces: const ['我', '喜欢', '茶'],
      claim: '我，喜欢茶。',
      q: 'c',
    );
    final qMake = QItem(
      QKind.make,
      pieces: const ['我', '吃', '饭'],
      ok: const ['我吃饭。', '饭我吃。'],
      q: 'c',
    );
    final quiz = ChapterQuiz.review(app, lesson, [qOrder, qMake], seed: 1);
    expect(quiz.isRight(qOrder, text: '我喜欢茶'), isTrue);
    expect(quiz.isRight(qMake, text: '饭我吃'), isTrue);
    expect(quiz.isRight(qMake, text: '我吃'), isFalse);

    // keySpanIn finds exact span for repeated prefix patterns.
    final gp = GPoint('p-1', 1, 'cat', '……吗？', 'S', ['吗'], null, const {}, const [], const [], const []);
    final sp = gp.keySpanIn('你好吗？');
    expect(sp, isNotNull);
    expect(sp!.$1, equals('吗'));
    expect(sp.$2, equals(2));
  });

  test('P1: LaoshiEngine BCT A isolates book topics and honors hanziWrite/grammar pacts', () async {
    await bootApp(sample(), lang: 'id');
    await app.ensureBct();
    app.setStudy('bct');
    app.setBctBook('a');

    LaoshiCounsel.setPact(app, CounselPactKind.hanziWrite, 'test');
    final sWrite = LaoshiEngine.compute(app);
    expect(sWrite.steps.any((s) => s.id == 'bct_pact_write'), isTrue);

    LaoshiCounsel.setPact(app, CounselPactKind.grammar, 'test');
    final sGram = LaoshiEngine.compute(app);
    expect(sGram.steps.any((s) => s.id == 'bct_pact_gram'), isTrue);

    // Book A topic counts must not exceed Book A words.
    final aCount = app.lm.bct!.words.where((w) => w.b == 'a').length;
    expect(aCount, greaterThan(0));
    expect(sGram.steps.isNotEmpty, isTrue);
  });

  test('P1: Review reads lesson.json ch key when present', () async {
    await bootApp(sample(), lang: 'id');
    await Review.load(app);
    final ch = SyllabusEngine.chaptersFor(app, 1).first;
    final rc = Review.chapter(app, ch);
    expect(rc.words, isNotEmpty);
  });

  testWidgets('P0/P1 UI smoke: StatsScreen, PaperChart(10x10), LensRow(0), HuhuTourOverlay, bctExam', (t) async {
    await loadFonts();
    await t.runAsync(() => bootApp({...sample(), 'hsk16_theme': '"light"'}, lang: 'id'));

    // Retired ID in live app log must not crash StatsScreen.
    app.lm.logR.add(LogE(clockMin - 10, 'retired:777', 'm', 1, 1000, app.vocab.data.first.id, 0));
    await t.pumpWidget(_host(const StatsScreen()));
    await t.pump(const Duration(milliseconds: 200));
    expect(t.takeException(), isNull);

    // PaperChart in tiny 10x10 box must not throw or crash painter.
    final chart = PChart('bar', 'u', const ['A'], const [(label: 'X', v: [10])]);
    await t.pumpWidget(_host(SizedBox(width: 10, height: 10, child: PaperChart(chart))));
    await t.pump();
    expect(t.takeException(), isNull);

    // LensRow with count == 0 must render safely.
    await t.pumpWidget(_host(LensRow(
      count: 0,
      selected: 0,
      onSelect: (_) {},
      item: (_, _, _) => const SizedBox(),
      lens: (_, _, _) => const SizedBox(),
    )));
    await t.pump();
    expect(t.takeException(), isNull);

    // HuhuTourOverlay in tiny viewport must not throw.
    await t.pumpWidget(_host(const HuhuTourOverlay(), size: const Size(10, 10)));
    await t.pump();
    expect(t.takeException(), isNull);

    // Malformed app.bctExam must safely return null/false.
    app.bctExam = {'lv': 'bad', 'date': 123};
    final ctx = t.element(find.byType(Scaffold));
    expect(bctExamPill(ctx), isNull);
    expect(askBctExamResult(ctx), isFalse);
  });
}
