// Laoshi's way of working: the finding, its proof, the round and whether it helped
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/bct_engine.dart';
import 'package:xueci/app/laoshi.dart';
import 'package:xueci/app/laoshi_coach.dart';
import 'package:xueci/app/laoshi_coach_i18n.dart';
import 'package:xueci/app/lesson.dart' show ReviewQueue;
import 'package:xueci/app/native.dart';
import 'package:xueci/app/syllabus.dart';
import 'package:xueci/data/bct.dart';
import 'package:xueci/data/words.dart';
import 'package:xueci/engine/learn.dart' show LM, LMRealms, LMPlan;
import 'package:xueci/engine/model.dart' show LogE;
import 'package:xueci/ui/bct_study.dart';
import 'package:xueci/ui/shell.dart';

import 'redesign_test.dart' show mixUp, troubles;
import 'screens_test.dart' show bootApp, loadFonts, sample;

void phoneView(WidgetTester t) {
  t.view.physicalSize = const Size(412, 892) * 2;
  t.view.devicePixelRatio = 2;
  app.deviceCores = 8;
}

Word w(String h) => app.vocab.data.firstWhere((x) => x.h == h && x.l <= 6);

Future<void> boot() => bootApp({...sample(), 'xc_onb': '1'}, lang: 'id');

/// answers the round that is open; [right] = the share answered right on the words of the finding
CoachResult play(double right) {
  final r = app.runner.run!;
  final ids = {for (final p in r.coach!.found!.pairs) ...[p.a.id, p.b.id]};
  var k = 0;
  while (r.cur != null) {
    final it = r.cur!;
    app.runner.qPrepare(it);
    final good = !ids.contains(it.d.id) || k++ < right * ids.length;
    if (it.typed) {
      app.runner.qTyped(it, good ? it.d.p : 'x');
    } else {
      app.runner.qAnswer(it, good ? it.ans : (it.ans + 1) % 4);
    }
    app.runner.next();
  }
  return LaoshiCoach.finish(app, r);
}

CoachPlan planOf(int m) => LaoshiCoach.plan(app, LaoshiEngine.compute(app, bctMode: false, budgetMin: 20), m);

void main() {
  setUpAll(loadFonts);

  testWidgets('what two words have in common', (t) async {
    await t.runAsync(boot);
    expect(LaoshiCoach.causeOf(w('买'), w('卖')), CoachCause.tone);
    expect(LaoshiCoach.causeOf(w('出'), w('出国')), CoachCause.shape);
    expect(LaoshiCoach.causeOf(w('买'), w('学习')), isNull);
    expect(LaoshiCoach.causeOf(w('买'), w('买')), isNull);
  });

  testWidgets('no finding without enough wrong answers; a dismissed one rests', (t) async {
    await t.runAsync(boot);
    expect(LaoshiCoach.find(app), isNull);
    mixUp(app);
    final c = LaoshiCoach.find(app)!;
    expect(c.cause, CoachCause.tone);
    expect(c.pairs.first.n, 3);
    expect({c.pairs.first.a.h, c.pairs.first.b.h}, {'买', '卖'});
    LaoshiCoach.dismiss(app, c.cause);
    expect(LaoshiCoach.find(app)?.cause, isNot(CoachCause.tone));
    await t.pump(const Duration(seconds: 1));
  });

  testWidgets('the plan keeps to its minutes and starts one round', (t) async {
    await t.runAsync(boot);
    mixUp(app);
    for (final m in LaoshiCoach.minuteChoices) {
      final p = planOf(m);
      expect(p.items, isNotEmpty);
      expect(p.minutes, lessThanOrEqualTo(m + 3), reason: '$m minutes');
      expect({for (final it in p.items) it.d.id}.length, p.items.length, reason: 'a word asked twice');
    }
    expect(LaoshiCoach.start(app, planOf(5)), isTrue);
    await t.pumpWidget(const XueCiApp());
    await t.pump(const Duration(milliseconds: 600));
    expect(app.runner.run!.coach, isNotNull);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 8));
  });

  Future<CoachResult> round(WidgetTester t, double right) async {
    expect(LaoshiCoach.start(app, planOf(5)), isTrue);
    await t.pumpWidget(const XueCiApp());
    await t.pump(const Duration(milliseconds: 600));
    final r = play(right);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 8));
    app.go('home');
    return r;
  }

  /// yesterday's round, as if it was played then
  void aDayAgo() {
    final m = Map<String, dynamic>.from(app.note['lh'] as Map);
    m['tr'] = [
      for (final x in m['tr'] as List)
        [
          for (final (i, v) in (x as List).indexed)
            i == 1 || (i >= 5 && (i - 5) % 3 == 0) ? (v as num) - 1 : v,
        ],
    ];
    app.note['lh'] = m;
  }

  testWidgets('it helped: better, and solved after two days', (t) async {
    await t.runAsync(boot);
    mixUp(app);
    final a = await round(t, 1);
    expect(a.cause, CoachCause.tone);
    expect(a.better, isTrue);
    expect(a.solved, isFalse, reason: 'one day is no proof');
    aDayAgo();
    final b = await round(t, 1);
    expect(b.solved, isTrue);
    expect(LaoshiCoach.find(app)?.cause, isNot(CoachCause.tone), reason: 'solved: it rests');
    expect(LaoshiCoach.lastResult(app), isNotNull);
    expect(json.encode(app.note['lh']).length, lessThan(1000));
  });

  testWidgets('it did not help: another way next time', (t) async {
    await t.runAsync(boot);
    mixUp(app);
    expect((await round(t, 0)).changed, isFalse);
    aDayAgo();
    final b = await round(t, 0);
    expect(b.better, isFalse);
    expect(b.changed, isTrue);
    expect(LaoshiCoach.find(app)!.way, 1);
  });

  /// moves the answers and the notes [d] days back
  void age(int d) {
    for (final l in [app.lm.logR, app.lm.logA]) {
      for (var i = 0; i < l.length; i++) {
        final e = l[i];
        l[i] = LogE(e.t - d * 1440, e.id, e.q, e.g, e.ms, e.x, e.f);
      }
    }
    final m = Map<String, dynamic>.from(app.note['lh'] as Map);
    m['tr'] = [
      for (final x in m['tr'] as List)
        [
          for (final (i, v) in (x as List).indexed) i == 1 || (i >= 5 && (i - 5) % 3 == 0) ? (v as num) - d : v,
        ],
    ];
    if (m['ok'] is Map) m['ok'] = {for (final e in (m['ok'] as Map).entries) e.key: (e.value as num) - d};
    if (m['dt'] is List) m['dt'] = [((m['dt'] as List)[0] as num) - d, ...(m['dt'] as List).skip(1)];
    app.note['lh'] = m;
    app.store.progressVer++;
  }

  testWidgets('a round done today is remembered; the pair waits for tomorrow; solved stays solved', (t) async {
    await t.runAsync(boot);
    mixUp(app);
    expect(LaoshiCoach.doneToday(app), isNull);
    final before = {for (final it in planOf(5).items) it.d.id};
    await round(t, 1);
    final (right, n) = LaoshiCoach.doneToday(app)!;
    expect(right, n);
    expect(LaoshiCoach.restsToday(app, CoachCause.tone), isTrue);
    final again = planOf(5);
    expect(again.parts.where((p) => p.kind == CoachPartKind.cause), isEmpty);
    expect({for (final it in again.items) it.d.id}.intersection(before), isEmpty, reason: 'no word twice in one day');
    age(1);
    expect(LaoshiCoach.doneToday(app), isNull);
    expect(planOf(5).parts.first.kind, CoachPartKind.cause);
    expect((await round(t, 1)).solved, isTrue);
    age(8);
    expect(LaoshiCoach.find(app)?.cause, isNot(CoachCause.tone), reason: 'old mistakes do not bring it back');
    mixUp(app);
    expect(LaoshiCoach.find(app)?.cause, CoachCause.tone, reason: 'new ones do');
  });

  testWidgets('a lower result is told as one', (t) async {
    await t.runAsync(boot);
    mixUp(app);
    await round(t, 1);
    aDayAgo();
    final r = await round(t, 0);
    expect(r.worse, isTrue);
    expect(CoachCopy('id').doneOf(r), 'Hari ini lebih sulit');
  });

  testWidgets('BCT: mistakes are kept, found, practised and measured', (t) async {
    await t.runAsync(() async {
      await boot();
      app.setStudy('bct');
      await app.ensureBct();
    });
    // two words of the book that share a character or differ by tone alone
    final ws = app.lm.bct!.wordsOf('a');
    final (a, b) = [
      for (final x in ws)
        for (final y in ws)
          if (x.h.compareTo(y.h) < 0 && BctEngine.nearOf(x, y)) (x, y),
    ].first;
    expect(LaoshiCoach.find(app, bct: true), isNull);
    for (var i = 0; i < 3; i++) {
      app.bprog.note(a.h, 'm', false, b.h);
      app.bprog.note(b.h, 'm', false, a.h);
    }
    final c = LaoshiCoach.find(app, bct: true)!;
    expect({c.pairs.first.a.h, c.pairs.first.b.h}, {a.h, b.h});
    expect(c.pairs.first.n, 6);
    expect(LaoshiCoach.find(app), isNull, reason: 'HSK keeps its own');
    app.bctPendingCoach = c;
    app.go('home');
    phoneView(t);
    await t.pumpWidget(const XueCiApp());
    for (var i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(runLive, isTrue, reason: 'the tab bar steps aside');
    final st = t.state(find.byType(BctStudyScreen)) as dynamic;
    final qs = st.qs as List<BctQuizItem>;
    for (final q in qs.where((q) => {a.h, b.h}.contains(q.w.h) && q.words.isNotEmpty)) {
      expect({for (final w in q.words) w.h}, containsAll([a.h, b.h]), reason: 'the twin is among the choices');
    }
    final r = LaoshiCoach.finishBct(app, c, {a.h: true, b.h: true}, app.lm.now());
    expect(r.today, (2, 2));
    expect(r.better, isTrue);
    expect(LaoshiCoach.doneToday(app, bct: true), (2, 2));
    expect(LaoshiCoach.doneToday(app), isNull);
    app.lm.clearLog();
    expect(app.bprog.log, isEmpty);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 8));
  });

  testWidgets('BCT Home practises the chapter it names', (t) async {
    await t.runAsync(() async {
      await boot();
      app.setStudy('bct');
      await app.ensureBct();
    });
    app.go('home');
    phoneView(t);
    await t.pumpWidget(const XueCiApp());
    await t.pump(const Duration(milliseconds: 900));
    await t.tap(find.text(app.mapc.wordsToday));
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    final st = t.state(find.byType(BctStudyScreen)) as dynamic;
    final core = {for (final w in SyllabusEngine.activeSnapshot(app).bctModule!.core) w.h};
    final deck = st.deck as List<BctW>;
    expect(deck, hasLength(12));
    expect(deck.every((w) => core.contains(w.h)), isTrue);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 8));
  });

  testWidgets('leaving a round in the middle asks first', (t) async {
    await t.runAsync(boot);
    app.go('quiz');
    phoneView(t);
    await t.pumpWidget(const XueCiApp());
    await t.pump(const Duration(milliseconds: 900));
    final r = app.runner.run!;
    app.runner.qAnswer(r.cur!, r.cur!.ans);
    app.runner.next();
    await t.pump(const Duration(milliseconds: 500));
    Future<void> close() async {
      await t.tap(find.bySemanticsLabel(RegExp('^${app.t.back},')).first);
      for (var i = 0; i < 14; i++) {
        await t.pump(const Duration(milliseconds: 60));
      }
    }

    await close();
    expect(find.text(app.calm.leaveT), findsOneWidget);
    await t.tap(find.text(app.calm.leaveStay));
    for (var i = 0; i < 14; i++) {
      await t.pump(const Duration(milliseconds: 60));
    }
    expect(app.screen, 'quiz');
    expect(identical(app.runner.run, r), isTrue);
    await close();
    await t.tap(find.text(app.calm.leaveGo));
    for (var i = 0; i < 14; i++) {
      await t.pump(const Duration(milliseconds: 60));
    }
    expect(app.screen, 'home');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 8));
  });

  // ---- one brain for every piece of advice (23 Dec 2026)
  Future<void> bootG() async {
    await boot();
    await app.ensureGram();
  }

  List<CoachPartKind> kinds(int m) => [for (final p in planOf(m).parts) p.kind];

  testWidgets('three parts at most, words due always among them, one page at most', (t) async {
    await t.runAsync(bootG);
    mixUp(app);
    troubles(app);
    for (final m in LaoshiCoach.minuteChoices) {
      final p = planOf(m);
      expect(p.parts.length, lessThanOrEqualTo(m == 5 ? 2 : 3));
      expect(p.parts.any((x) => x.kind == CoachPartKind.due), isTrue);
      expect(p.parts.where((x) => !x.asks).length, lessThanOrEqualTo(1));
      expect(p.minutes, lessThanOrEqualTo(m + 4), reason: '$m minutes');
      expect({for (final it in p.items) it.d.id}.length, p.items.length, reason: 'a word asked twice');
    }
    await t.pump(const Duration(seconds: 1));
  });

  testWidgets('a kind weak in the simulations comes first when the exam is near', (t) async {
    await t.runAsync(bootG);
    mixUp(app);
    troubles(app, exam: 20);
    final p = planOf(10).parts.first;
    expect(p.kind, CoachPartKind.weak);
    expect(p.weak!.q, 'l');
    expect(p.weak!.pct, 45);
    expect(p.items.every((x) => x.q == 'l'), isTrue);
    expect(CoachCopy('id').headExam('HSK 3', 20, p), 'Ujian HSK 3 tinggal 20 hari. Kita kejar mendengar dulu.');
    // far away the pair mixed up most goes before it
    troubles(app, exam: 200);
    expect(planOf(10).parts.first.kind, CoachPartKind.cause);
    // practised today: it rests until tomorrow
    app.note['wk'] = app.lm.today();
    expect(kinds(10), isNot(contains(CoachPartKind.weak)));
    await t.pump(const Duration(seconds: 1));
  });

  testWidgets('a pattern that goes wrong, lesson questions missed; none of it without evidence', (t) async {
    await t.runAsync(bootG);
    expect(LaoshiCoach.gramOf(app), isNull);
    LaoshiEngine.setEnergy(app, LaoshiEnergy.fresh);
    expect(kinds(10), [CoachPartKind.due, CoachPartKind.lesson]);
    troubles(app, exam: 200, queue: false, weak: false);
    final g = LaoshiCoach.gramOf(app)!;
    expect((g.han, g.wrong, g.asked), ('把', 4, 6));
    expect(planOf(10).after!.kind, CoachPartKind.gram);
    // answered today: not again
    app.gprog.answer(g.p.id, false);
    expect(LaoshiCoach.gramOf(app), isNull);
    app.gprog.j.clear();
    troubles(app, exam: 200, gram: false, weak: false);
    final m = planOf(10).after!;
    expect((m.kind, m.chapter, m.words, m.lines), (CoachPartKind.missed, 'h2-01', 4, 0));
    await t.pump(const Duration(seconds: 1));
  });

  testWidgets('two weeks before the exam nothing new is advised over what went wrong; no voice, no listening', (t) async {
    await t.runAsync(bootG);
    LaoshiEngine.setEnergy(app, LaoshiEnergy.fresh);
    troubles(app, exam: 10);
    expect(kinds(20), isNot(contains(CoachPartKind.lesson)));
    Native.I.ttsTest = 'missing';
    expect(kinds(10), isNot(contains(CoachPartKind.weak)));
    await t.pump(const Duration(seconds: 1));
  });

  testWidgets('the end tells the weak kind apart and lets it rest', (t) async {
    await t.runAsync(bootG);
    LaoshiEngine.setEnergy(app, LaoshiEnergy.fresh);
    troubles(app);
    expect(LaoshiCoach.start(app, planOf(10)), isTrue);
    phoneView(t);
    await t.pumpWidget(const XueCiApp());
    await t.pump(const Duration(milliseconds: 600));
    final r = app.runner.run!;
    while (r.cur != null) {
      final it = r.cur!;
      app.runner.qPrepare(it);
      it.typed ? app.runner.qTyped(it, it.d.p) : app.runner.qAnswer(it, it.ans);
      app.runner.next();
    }
    final x = LaoshiCoach.finish(app, r);
    expect(x.weakQ, 'l');
    expect(x.weak.$1, x.weak.$2);
    expect(app.note['wk'], app.lm.today());
    expect(LaoshiCoach.weakToday(app), isNull);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 8));
  });

  // ---- audit 23 Dec 2026, 1–4, 8, 10
  Future<void> steps(WidgetTester t, [int n = 20]) async {
    for (var i = 0; i < n; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
  }

  testWidgets('back from what opens at the end of his round leads to Laoshi, not into a new quiz', (t) async {
    await t.runAsync(bootG);
    LaoshiEngine.setEnergy(app, LaoshiEnergy.fresh);
    troubles(app, exam: 200, queue: false, weak: false);
    phoneView(t);
    app.go('home');
    await t.pumpWidget(const XueCiApp());
    await steps(t);
    app.go('laoshi');
    LaoshiCoach.start(app, planOf(10));
    await steps(t);
    final r = app.runner.run!;
    while (r.cur != null) {
      final it = r.cur!;
      app.runner.qPrepare(it);
      it.typed ? app.runner.qTyped(it, it.d.p) : app.runner.qAnswer(it, it.ans);
      app.runner.next();
    }
    app.changed();
    await steps(t);
    await t.tap(find.text(CoachCopy('id').pattern('把')).last);
    await steps(t);
    expect(app.screen, 'grammar');
    expect(app.backTarget(), 'laoshi');
    app.go(app.backTarget());
    expect(app.backTarget(), 'home');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 8));
  });

  testWidgets('a weak kind is practised on words already met only', (t) async {
    await t.runAsync(bootG);
    LaoshiEngine.setEnergy(app, LaoshiEnergy.fresh);
    troubles(app);
    for (final m in LaoshiCoach.minuteChoices) {
      final x = planOf(m).parts.firstWhere((p) => p.kind == CoachPartKind.weak);
      expect(x.items.every((i) => app.lm.has(i.d.id)), isTrue);
    }
    await t.pump(const Duration(seconds: 1));
  });

  testWidgets('the exam day and a rest day ask for something light; the learner can still ask for more', (t) async {
    await t.runAsync(bootG);
    troubles(app, exam: 0);
    expect(LaoshiCoach.dayOff(app), 'exam');
    expect(kinds(10), [CoachPartKind.easy]);
    app.lm.goal = null;
    app.lm.rest = [for (var i = 0; i < 7; i++) i];
    app.store.progressVer++;
    expect(LaoshiCoach.dayOff(app), 'rest');
    expect(kinds(20), [CoachPartKind.easy]);
    LaoshiEngine.setEnergy(app, LaoshiEnergy.fresh);
    expect(LaoshiCoach.dayOff(app), isNull);
    expect(kinds(10).length, greaterThan(1));
    await t.pump(const Duration(seconds: 1));
  });

  Map<String, Map<String, Object>> queue(String ch, int n) => {
    for (var i = 0; i < n; i++)
      '$ch|mean|q$i||': {'c': ch, 'i': {'k': 'mean', 'a': 'q$i'}, 'n': 0, 'd': app.lm.today(), 'l': app.lm.today() - 1, 'm': 1},
  };

  testWidgets('HSK questions are not hidden behind a longer BCT list, and the other way round', (t) async {
    await t.runAsync(bootG);
    app.note['lq'] = {...queue('h2-01', 2), ...queue('ba-01', 9)};
    expect(ReviewQueue.nextChapter(app), 'h2-01');
    expect(ReviewQueue.nextChapter(app, bct: true), 'ba-01');
    app.note['lq'] = {...queue('ba-01', 9)};
    expect(ReviewQueue.nextChapter(app), 'ba-01');
    await t.pump(const Duration(seconds: 1));
  });

  testWidgets('BCT: the exam, the simulations and the missed questions are read', (t) async {
    await t.runAsync(() async {
      await boot();
      app.setStudy('bct');
      await app.ensureBct();
    });
    Native.I.ttsTest = 'ready';
    addTearDown(() => Native.I.ttsTest = 'missing');
    LaoshiSnapshot snap() => LaoshiEngine.compute(app, bctMode: true);
    expect(LaoshiCoach.bctPlan(app, snap()).parts, isEmpty, reason: 'a new learner keeps the first steps');
    for (final w in app.lm.bct!.wordsOf('a').take(30)) {
      app.bprog.j[w.h] = [5, 2.0, app.lm.now() - 9 * 1440, 3, 2];
    }
    final now = app.lm.now();
    app.lm.mocks = [
      for (final k in [9, 2]) [now - k * 1440, 101, 180, 300, [48, 70, 62], 3000, 0, {'dq': [9, 20], 'rq': [16, 20]}],
    ];
    app.setBctExam({'lv': 101, 'date': LM.isoDay(app.lm.dayAfter(20))});
    app.note['lq'] = queue('ba-01', 3);
    app.store.progressVer++;
    final p = LaoshiCoach.bctPlan(app, snap());
    expect(p.parts.length, 3);
    expect(p.parts.first.kind, CoachPartKind.weak);
    expect(p.parts.map((x) => x.kind), contains(CoachPartKind.missed));
    expect(p.parts.any((x) => x.step?.id == 'bct_rev'), isTrue);
    phoneView(t);
    app.go('laoshi');
    await t.pumpWidget(const XueCiApp());
    await steps(t);
    expect(find.text('Ujian BCT A tinggal 20 hari. Kita kejar mendengar dulu.'), findsOneWidget);
    await t.tap(find.text(CoachCopy('id').train('l')));
    await steps(t);
    final st = t.state(find.byType(BctStudyScreen)) as dynamic;
    final qs = st.qs as List<BctQuizItem>;
    expect(qs, hasLength(10));
    expect(qs.every((q) => q.kind == BctQuizKind.listen && app.bprog.seen(q.w.h)), isTrue);
    LaoshiCoach.bctWeakDone(app, 8, 10);
    expect(LaoshiCoach.bctWeakToday(app), isNull);
    app.setBctExam({'lv': 101, 'date': LM.isoDay(app.lm.dayAfter(0))});
    expect(LaoshiCoach.bctPlan(app, snap()).parts.length, 1);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 8));
  });

  testWidgets('the BCT level and the quiz switch are kept', (t) async {
    await t.runAsync(boot);
    app.setBctBook('b');
    app.quizAuto = false;
    app.saveUI();
    final ui = app.store.get('hsk16_ui', null) as Map;
    expect(ui['bb'], 'b');
    expect(ui['qa'], 0);
    await t.pump(const Duration(seconds: 1));
  });
}
