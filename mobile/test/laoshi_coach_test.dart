// Laoshi's way of working: the finding, its proof, the round and whether it helped
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/bct_engine.dart';
import 'package:xueci/app/laoshi.dart';
import 'package:xueci/app/laoshi_coach.dart';
import 'package:xueci/app/laoshi_coach_i18n.dart';
import 'package:xueci/app/syllabus.dart';
import 'package:xueci/data/bct.dart';
import 'package:xueci/data/words.dart';
import 'package:xueci/engine/model.dart' show LogE;
import 'package:xueci/ui/bct_study.dart';
import 'package:xueci/ui/shell.dart';

import 'redesign_test.dart' show mixUp;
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
    await t.tap(find.text(app.calm.startPractice));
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
