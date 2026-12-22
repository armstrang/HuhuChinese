// Laoshi's way of working: the finding, its proof, the round and whether it helped
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/laoshi.dart';
import 'package:xueci/app/laoshi_coach.dart';
import 'package:xueci/data/words.dart';
import 'package:xueci/ui/shell.dart';

import 'redesign_test.dart' show mixUp;
import 'screens_test.dart' show bootApp, loadFonts, sample;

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
