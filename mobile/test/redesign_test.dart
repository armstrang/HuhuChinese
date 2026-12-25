// the seven screens redrawn in Dec 2026, in light and dark, at 360 dp and at 160 % text (look at test/goldens/rd-*)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/laoshi.dart';
import 'package:xueci/app/laoshi_coach.dart';
import 'package:xueci/app/laoshi_coach_i18n.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/data/words.dart';
import 'package:xueci/engine/learn.dart' show LM, LMRealms, LMPlan;
import 'package:xueci/engine/model.dart' show LogE;
import 'package:xueci/ui/hskk.dart' show hskkHubMode;
import 'package:xueci/ui/bct_study.dart';
import 'package:xueci/ui/live.dart';
import 'package:xueci/ui/run_view.dart' show OptBtn;
import 'package:xueci/ui/shell.dart';

import 'screens_test.dart' show bootApp, loadFonts, sample, shot;

const _small = Size(360, 680);
const phone = Size(412, 892);

const _looks = [
  ('light', '"light"', phone, 1.0),
  ('dark', '"dark"', phone, 1.0),
  ('small', '"light"', _small, 1.0),
  ('big', '"giok"', phone, 1.6),
];

/// answers of this week that mix up tones (买 / 卖, 有 / 又), one look-alike, one without a pattern
void mixUp(App a) {
  Word w(String h) => a.vocab.data.firstWhere((x) => x.h == h && x.l <= 6);
  final now = a.lm.now();
  var k = 0;
  void miss(String h, String x, int n) {
    for (var i = 0; i < n; i++) {
      a.lm.logR.add(LogE(now - 1440 - 60 + k++, w(h).id, 'l', 1, 32, w(x).id, 0));
    }
  }

  miss('买', '卖', 3);
  miss('有', '又', 2);
  miss('哪', '那', 1);
  miss('大', '太', 1);
  miss('出', '出国', 2);
  a.store.progressVer++;
}

/// everything Laoshi's advice reads: an exam in 20 days, listening weak in two simulations, a pattern that keeps going
/// wrong, lesson questions missed yesterday
void troubles(App a, {int exam = 20, bool gram = true, bool queue = true, bool weak = true}) {
  final lm = a.lm, now = lm.now();
  Native.I.ttsTest = 'ready'; // a phone with a voice: listening can be practised
  addTearDown(() => Native.I.ttsTest = 'missing');
  lm.goal = {'t': 'exam', 'lv': 3, 'date': LM.isoDay(lm.dayAfter(exam)), 'pace': 'auto'};
  if (weak) {
    lm.mocks = [
      for (final k in [9, 2])
        [now - k * 1440, 3, 180, 300, [48, 70, 62], 3000, 0, {'dq': [9, 20], 'rq': [16, 20], 'py': [9, 10]}],
    ];
  }
  if (gram) {
    final p = a.gram!.pts.firstWhere((x) => x.l == 3 && !x.nh && x.practisable && x.keys.contains('把'));
    a.gprog.j[p.id] = [6, 1.2, now - 2 * 1440, 6, 2];
  }
  if (queue) {
    final t = lm.today();
    a.note['lq'] = {
      for (var i = 0; i < 4; i++)
        'h2-01|mean|q$i||': {'c': 'h2-01', 'i': {'k': 'mean', 'a': 'q$i'}, 'n': 0, 'd': t, 'l': t - 1, 'm': 1},
    };
  }
  a.store.progressVer++;
}

void main() {
  setUpAll(loadFonts);

  for (final (name, ui, size, scale) in _looks) {
    testWidgets('advice $name', (t) async {
      await t.runAsync(() async {
        await bootApp({...sample(), 'hsk16_theme': ui, 'xc_onb': '1'}, lang: name == 'small' ? 'th' : 'id');
        await app.ensureGram();
      });
      mixUp(app);
      troubles(app);
      app.changed();
      await shot(t, 'rd-adv-$name', size: size, fs: scale, before: () => app.go('laoshi'));
      app.note.remove('lq');
      troubles(app, queue: false, weak: false);
      app.lm.mocks = [];
      app.store.progressVer++;
      app.changed();
      await shot(t, 'rd-adv-gram-$name', size: size, fs: scale, before: () => app.go('laoshi'));
      app.go('home');
      await shot(t, 'rd-realm-$name', size: size, fs: scale, act: () async {
        app.openRealm!(navKey.currentContext!);
        for (var i = 0; i < 20; i++) {
          await t.pump(const Duration(milliseconds: 40));
        }
      });
    });
  }

  for (final (name, ui, size, scale) in _looks) {
    testWidgets('quiz $name', (t) async {
      await t.runAsync(
        () => bootApp({...sample(), 'hsk16_theme': ui, 'hsk16_ui': '{"level":2,"qt":"m"}'}, lang: 'id'),
      );
      await shot(t, 'rd-quiz-$name', size: size, fs: scale, before: () => app.go('quiz'));
      await shot(t, 'rd-quiz-wrong-$name', size: size, fs: scale, before: () {
        final it = app.runner.run!.cur!;
        app.runner.qAnswer(it, (it.ans + 1) % 4);
      });
    });
  }

  for (final (name, ui, size, scale) in _looks) {
    testWidgets('chapter map $name', (t) async {
      await t.runAsync(() => bootApp({...sample(), 'hsk16_theme': ui}, lang: 'id'));
      await shot(t, 'rd-map-$name', size: size, fs: scale, before: () => app.go('syllabus'));
      if (name == 'big') return;
      await shot(t, 'rd-map2-$name', size: size, fs: scale, before: () => app.go('home'), after: () {
        app.mapLv = name == 'dark' ? 5 : 0;
        app.go('syllabus');
      });
      if (name == 'dark') return;
      app.setStudy('bct');
      await shot(t, 'rd-map-bct-$name', size: size, fs: scale, before: () => app.go('home'), after: () => app.go('syllabus'));
    });
  }

  for (final (name, ui, size, scale) in _looks) {
    testWidgets('hskk $name', (t) async {
      await t.runAsync(() async {
        await bootApp({...sample(), 'hsk16_theme': ui}, lang: 'id');
        await app.loadSpk();
        await app.ensureDailyTalk();
      });
      addTearDown(() => hskkHubMode = 0);
      for (final m in [0, 1, 2]) {
        hskkHubMode = m;
        await shot(t, 'rd-hskk$m-$name', size: size, fs: scale, before: () => app.go('hskk'));
      }
    });
  }

  for (final (name, ui, size, scale) in _looks) {
    testWidgets('bct home $name', (t) async {
      await t.runAsync(() => bootApp({...sample(), 'hsk16_theme': ui, 'xc_onb': '1'}, lang: 'id'));
      app.setStudy('bct');
      await shot(t, 'rd-bct-a-$name', size: size, fs: scale, before: () => app.go('home'));
      await shot(t, 'rd-bct-b-$name', size: size, fs: scale, act: () async {
        await t.tap(find.text('B').first);
        for (var i = 0; i < 12; i++) {
          await t.pump(const Duration(milliseconds: 40));
        }
      });
      expect(app.bctBook, 'b');
      app.setStudy('hsk');
      await shot(t, 'rd-home-$name', size: size, fs: scale, before: () => app.go('home'));
    });
  }

  Future<void> steps(WidgetTester t, [int n = 14]) async {
    for (var i = 0; i < n; i++) {
      await t.pump(const Duration(milliseconds: 40));
    }
  }

  for (final (name, ui, size, scale) in _looks) {
    testWidgets('laoshi $name', (t) async {
      await t.runAsync(() => bootApp({...sample(), 'hsk16_theme': ui, 'xc_onb': '1'}, lang: 'id'));
      final cc = CoachCopy('id');
      await shot(t, 'rd-lh-back-$name', size: size, fs: scale, before: () => app.go('laoshi'));
      mixUp(app);
      app.changed();
      await shot(t, 'rd-lh-main-$name', size: size, fs: scale, before: () => app.go('laoshi'));
      await shot(t, 'rd-lh-proof-$name', size: size, fs: scale, act: () async {
        // the pair is a row of today's advice; a tap shows its proof
        final pair = LaoshiCoach.find(app)!.pairs.first;
        final row = find.text(cc.tellApart(pair.a.h, pair.b.h));
        await t.ensureVisible(row);
        await steps(t, 4);
        await t.tap(row);
        await steps(t);
      });
      await shot(t, 'rd-lh-ready-$name', size: size, fs: scale, before: () => app.go('laoshi'), act: () async {
        await t.ensureVisible(find.text(cc.qReady(3)));
        await steps(t, 4);
        await t.tap(find.text(cc.qReady(3)));
        await steps(t);
      });
      await shot(t, 'rd-lh-forget-$name', size: size, fs: scale, before: () => app.go('laoshi'), act: () async {
        await t.ensureVisible(find.text(cc.qForget));
        await steps(t, 4);
        await t.tap(find.text(cc.qForget));
        await steps(t);
      });
      await shot(t, 'rd-lh-five-$name', size: size, fs: scale, before: () => app.go('laoshi'), act: () async {
        await t.ensureVisible(find.text(cc.qForget));
        await steps(t, 4);
        await t.tap(find.text(cc.qForget));
        await steps(t);
        await t.tap(find.text(app.dna.askOther));
        await steps(t, 20);
        await t.tap(find.text(cc.qFive));
        await steps(t);
      });
      // the round and its end
      final plan = LaoshiCoach.plan(app, LaoshiEngine.compute(app, bctMode: false, budgetMin: 20), 10);
      expect(LaoshiCoach.start(app, plan), isTrue);
      await shot(t, 'rd-lh-done-$name', size: size, fs: scale, act: () async {
        final r = app.runner.run!;
        while (r.cur != null) {
          final it = r.cur!;
          app.runner.qPrepare(it);
          if (it.typed) {
            app.runner.qTyped(it, 'x');
          } else {
            app.runner.qAnswer(it, r.i % 6 == 5 ? (it.ans + 1) % 4 : it.ans);
          }
          app.runner.next();
        }
        await steps(t);
      });
      app.setStudy('bct');
      await t.runAsync(() => app.ensureBct());
      await shot(t, 'rd-lh-bct-$name', size: size, fs: scale, before: () => app.go('laoshi'));
      if (scale > 1) return;
      app.setStudy('hsk');
      for (final (i, k) in ['mirror', 'words', 'tools'].indexed) {
        await shot(t, 'rd-lh-$k-$name', size: size, before: () {
          app.laoshiInitTab = i + 1;
          app.go('laoshi');
        });
      }
    });
  }

  for (final (name, ui, size, scale) in _looks) {
    testWidgets('statistics $name', (t) async {
      await t.runAsync(() => bootApp({...sample(), 'hsk16_theme': ui, 'xc_onb': '1'}, lang: 'id'));
      Future<void> open(String label) async {
        await t.scrollUntilVisible(find.text(label), 200, scrollable: find.byType(Scrollable).last);
        await steps(t, 4);
        await t.tap(find.text(label));
        await steps(t);
      }

      void stats() {
        app.go('stats');
        app.soulTab = 1;
        app.changed();
      }

      await shot(t, 'rd-stats-$name', size: size, fs: scale, before: stats);
      await shot(t, 'rd-stats-more-$name', size: size, fs: scale, before: stats, act: () => open(app.dna.historyT));
      app.go('home');
      await shot(t, 'rd-stats-data-$name', size: size, fs: scale, before: stats, act: () async {
        await open(app.calm.dataT);
        expect(find.text(app.dna.redoLevel), findsOneWidget);
      });
    });

    testWidgets('goal $name', (t) async {
      await t.runAsync(() => bootApp({...sample(), 'hsk16_theme': ui, 'xc_onb': '1'}, lang: 'id'));
      Future<void> open() async {
        app.openGoal!(navKey.currentContext!, false);
        await steps(t, 20);
      }

      await shot(t, 'rd-goal-$name', size: size, fs: scale, before: () => app.go('home'), act: open);
      await shot(t, 'rd-goal-more-$name', size: size, fs: scale, before: () => app.go('home'), act: () async {
        await open();
        await t.ensureVisible(find.text(app.calm.paceRest));
        await steps(t, 4);
        await t.tap(find.text(app.calm.paceRest));
        await steps(t);
      });
    });
  }

  // the same screens on a phone lying down and on tablets
  for (final (n, size) in const [('land', Size(892, 412)), ('tab', Size(800, 1280)), ('tabland', Size(1280, 800))]) {
    for (final s in const ['quiz', 'wrong', 'syllabus', 'hskk', 'laoshi']) {
      testWidgets('wide $n $s', (t) async {
        await t.runAsync(() async {
          await bootApp({...sample(), 'hsk16_theme': '"light"', 'xc_onb': '1'}, lang: 'id');
          await app.loadSpk();
        });
        if (s == 'laoshi') mixUp(app);
        await shot(t, 'rd-$n-$s', size: size, before: () => app.go(s == 'wrong' ? 'quiz' : s), act: () async {
          if (s != 'wrong') return;
          final it = app.runner.run!.cur!;
          app.runner.qAnswer(it, (it.ans + 1) % 4);
          await steps(t);
        });
      });
    }
  }

  for (final (name, ui, size, scale) in _looks) {
    testWidgets('rounds $name', (t) async {
      await t.runAsync(() async {
        await bootApp({...sample(), 'hsk16_theme': ui, 'xc_onb': '1'}, lang: 'id');
        await app.ensureBct();
        await app.ensureGram();
      });
      bctStudySeed = 3;
      addTearDown(() => bctStudySeed = null);
      for (final q in const ['s', 'c', 'l']) {
        app.qType = q;
        await shot(t, 'rd-q-$q-$name', size: size, fs: scale, before: () => app.go('quiz'), act: () async {
          final it = app.runner.run!.cur!;
          app.runner.qAnswer(it, (it.ans + 1) % 4);
          await steps(t);
        });
        app.go('home');
      }
      app.setStudy('bct');
      await shot(t, 'rd-bctq-$name', size: size, fs: scale, before: () {
        app.go('home');
        app.bctPendingAct = 'quiz';
      }, act: () => steps(t, 20));
      await shot(t, 'rd-bctq-wrong-$name', size: size, fs: scale, before: () => app.bctPendingAct = 'quiz', act: () async {
        await steps(t, 20);
        final o = find.byKey(const ValueKey('bct-quiz-option-0'));
        await t.tap(o);
        await steps(t);
        // this one may have been right: the next is answered too
      });
      await shot(t, 'rd-bctcard-$name', size: size, fs: scale, before: () => app.bctPendingAct = 'new', act: () => steps(t, 20));
      app.setStudy('hsk');
      app.gramPoint = app.gram!.byId.keys.firstWhere((k) => k.startsWith('2-'));
      await shot(t, 'rd-gram-$name', size: size, fs: scale, before: () => app.go('grammar'), act: () async {
        Scrollable.ensureVisible(t.element(find.text(app.t.gramPractice)), alignment: .4);
        await steps(t, 10);
        await t.tap(find.text(app.t.gramPractice));
        await steps(t, 20);
        if (find.byType(OptBtn).evaluate().isNotEmpty) await t.tap(find.byType(OptBtn).first);
        await steps(t);
      });
    });
  }

  testWidgets('a right answer goes on by itself; a touch keeps the page', (t) async {
    quizAutoOn = true;
    addTearDown(() => quizAutoOn = false);
    await t.runAsync(
      () => bootApp({...sample(), 'hsk16_theme': '"light"', 'hsk16_ui': '{"level":2,"qt":"m"}'}, lang: 'id'),
    );
    t.view.physicalSize = phone * 2;
    t.view.devicePixelRatio = 2;
    app.go('quiz');
    await t.pumpWidget(const XueCiApp());
    await t.pump(const Duration(milliseconds: 900));
    final r = app.runner.run!;
    app.runner.qAnswer(r.cur!, r.cur!.ans);
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text(app.calm.quizHold), findsOneWidget);
    expect(r.i, 0);
    await t.pump(const Duration(milliseconds: 1300));
    await t.pump(const Duration(milliseconds: 300));
    expect(r.i, 1);
    await t.pump(const Duration(milliseconds: 400));
    app.runner.qAnswer(r.cur!, r.cur!.ans);
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    await t.tapAt(const Offset(200, 300));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text(app.t.next), findsOneWidget);
    await t.pump(const Duration(seconds: 3));
    expect(r.i, 1, reason: 'held: it waits for Next');
    app.quizAuto = false;
    await t.tap(find.text(app.t.next));
    await t.pump(const Duration(milliseconds: 500));
    app.runner.qAnswer(r.cur!, r.cur!.ans);
    await t.pump(const Duration(seconds: 3));
    expect(r.i, 2, reason: 'switched off in Settings');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 8));
  });
}
