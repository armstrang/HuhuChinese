/// QA round 2 of the 29 Dec 2026 audit: a phone with neither the speech model nor the internet, the next question read from
/// its top, time words before or after the person, the smallest phones lying down.
library;

import 'dart:async' show Completer;
import 'package:flutter/material.dart' show MaterialPageRoute;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/bct_engine.dart' show BctQuizKind;
import 'package:xueci/app/chapter_quiz.dart' show ChapterQuiz, LStage, QKind;
import 'package:xueci/app/distinct.dart';
import 'package:xueci/app/lesson.dart' show LessonBuilder, LessonNav, ReviewQueue;
import 'package:xueci/app/lesson/marks.dart';
import 'package:xueci/app/lesson/reading.dart' show sameOrder;
import 'package:xueci/app/native.dart';
import 'package:xueci/app/shadow.dart';
import 'package:xueci/ui/glass.dart' show Press;
import 'package:xueci/ui/bct_study.dart';
import 'package:xueci/ui/daily_talk.dart' show dailyStart;
import 'package:xueci/ui/hskk.dart' show HkAnswers;
import 'package:xueci/ui/lesson/shadow_talk.dart';
import 'package:xueci/ui/word_ui.dart' show BigMic;
import 'package:xueci/ui/lesson/stage_flow.dart';
import 'package:xueci/ui/shell.dart' show XueCiApp, navKey;

import 'dna_test.dart' show close, open, steps;
import 'lesson_shots_test.dart' show openLesson;
import 'lesson_test.dart' show chapter, fixtureBook;
import 'peta_bab_test.dart' show boot;
import 'screens_test.dart' show loadFonts, sample;

void main() {
  setUpAll(loadFonts);
  tearDown(() {
    Native.off = true;
    Native.androidTest = null;
    Native.callTest = null;
    Native.I.ttsTest = 'missing';
    app
      ..ttsTest = false
      ..listenBroke = false;
  });

  /// what can be wrong with speaking on a phone (QA's list, 29 Dec 2026)
  const troubles = ['offline', 'damaged', 'stopped', 'window', 'refused', 'silent', 'none'];

  /// offline = the recognizer needs the internet and the speech model never came; damaged = the model is there and does not
  /// load; stopped = the model is still on its way and the learner stops the wait; window = the phone's own window hears
  /// nothing; refused, silent, none = no microphone, nothing heard, no recognizer at all
  void trouble(String what) {
    Native.androidTest = true;
    Native.callTest = (m, a) async => switch (m) {
      'asrPrepare' => what == 'stopped' ? await Completer<Object?>().future : (what == 'damaged' ? 'fail' : 'none'),
      'listenStart' => switch (what) { 'refused' => 'denied', 'silent' => '[]', _ => '!' },
      'listen' => switch (what) { 'window' => '[]', 'none' => '!', _ => null },
      'voicePlay' => true,
      _ => null,
    };
  }

  void offline() => trouble('offline');

  Future<void> tapMic(WidgetTester t) async {
    await t.tap(find.descendant(of: find.byType(TiruMic), matching: find.byType(Press)).last, warnIfMissed: false);
    await steps(t, 6);
    // (while the model is on its way the second tap ends the wait)
    if (t.widget<Press>(find.descendant(of: find.byType(TiruMic), matching: find.byType(Press)).last).label == app.t.lsRecording) {
      await t.tap(find.descendant(of: find.byType(TiruMic), matching: find.byType(Press)).last, warnIfMissed: false);
      await steps(t, 6);
    }
    app.toastV.value = null;
  }

  Future<void> tapText(WidgetTester t, String s) async {
    app.toastV.value = null;
    await steps(t, 2);
    await t.ensureVisible(find.text(s).first);
    await t.tap(find.text(s).first);
    await steps(t, 8);
  }

  Future<void> stage(WidgetTester t, String ch, Size size, int passed, double fs) async {
    t.view.physicalSize = size * 2;
    t.view.devicePixelRatio = 2;
    t.platformDispatcher.textScaleFactorTestValue = fs;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await openLesson(t, ch, 0, {...sample(), 'hsk16_theme': '"light"', 'xc_onb': '1'});
    app.canListen = true;
    app.note['sl'] = {ch: (LessonMark(d: app.lm.today(), st: 4)..s6 = passed).toJson()};
    app.go('lesson');
    await t.pumpWidget(const XueCiApp());
    await steps(t, 30);
    await tapText(t, app.t.lsStStart);
  }

  StageScreenState st(WidgetTester t) => t.state<StageScreenState>(find.byType(StageScreen));

  for (final what in troubles) {
    testWidgets('Tiru can be finished: $what (R1, O3)', (t) async {
      trouble(what);
      await stage(t, 'h1-01', const Size(412, 892), 15, 1);
      expect(st(t).s, LStage.tiru);
      final n = st(t).quiz.items.length;
      for (var k = 0; k < n; k++) {
        await t.pump(const Duration(milliseconds: StageScreenState.typingMs + 100));
        await steps(t, 4);
        for (var x = 0; x < 3 && find.text(app.t.lsFollowNoScore).evaluate().isEmpty; x++) {
          if (k == 0) expect(st(t).canFollow, isFalse, reason: 'try $x is only a try');
          await tapMic(t);
        }
        await tapText(t, app.t.lsFollowNoScore);
      }
      await steps(t, 20);
      expect(st(t).phase, StagePhase.result);
      expect(st(t).passed, isTrue);
      expect(st(t).best, isEmpty, reason: 'no score is made up');
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 7));
    });
  }

  // (what rests at the bottom of a page has a limit since K-M1: the way on without a score stays within reach)
  for (final (size, fs) in const [(Size(360, 640), 1.6), (Size(780, 360), 1.0), (Size(780, 360), 1.6)]) {
    for (final ch in const ['h1-01', 'h4-05', 'h6-11']) {
      testWidgets('Tiru can be finished without a score on a small page: $ch ${size.width.round()}x${size.height.round()} $fs (R1, K-M1)', (t) async {
        offline();
        await stage(t, ch, size, 15, fs);
        expect(st(t).s, LStage.tiru);
        final n = st(t).quiz.items.length;
        Future<void> reach(Finder f, String what) async {
          app.toastV.value = null;
          await t.ensureVisible(f);
          await steps(t, 4);
          final r = t.getRect(f);
          expect(r.top >= 0 && r.bottom <= size.height, isTrue, reason: '$what at $r');
          expect(f.hitTestable(), findsOneWidget, reason: '$what is covered');
        }

        for (var k = 0; k < n; k++) {
          await t.pump(const Duration(milliseconds: StageScreenState.typingMs + 100));
          await steps(t, 4);
          for (var x = 0; x < 3 && find.text(app.t.lsFollowNoScore).evaluate().isEmpty; x++) {
            await reach(find.descendant(of: find.byType(TiruMic), matching: find.byType(Press)).last, 'the microphone');
            await tapMic(t);
          }
          await reach(find.text(app.t.lsFollowNoScore).first, 'the way on');
          await tapText(t, app.t.lsFollowNoScore);
        }
        await steps(t, 20);
        expect(st(t).phase, StagePhase.result);
        expect(t.takeException(), isNull);
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 7));
      });
    }
  }

  testWidgets('a try ended because the app went out of sight says nothing about the microphone (O3)', (t) async {
    trouble('silent');
    await stage(t, 'h1-01', const Size(412, 892), 15, 1);
    final gone = Completer<Object?>();
    Native.callTest = (m, a) async => switch (m) { 'listenStart' => await gone.future, 'asrPrepare' => 'none', _ => null };
    await t.pump(const Duration(milliseconds: StageScreenState.typingMs + 100));
    await steps(t, 4);
    await t.tap(find.descendant(of: find.byType(TiruMic), matching: find.byType(Press)).last, warnIfMissed: false);
    await steps(t, 6);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    gone.complete(null);
    await steps(t, 4);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await steps(t, 4);
    expect(app.listenBroke, isFalse);
    expect(st(t).lineFails, isEmpty);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 7));
  });

  testWidgets('a try that is heard again after the internet is back scores as ever (R1)', (t) async {
    offline();
    await stage(t, 'h1-01', const Size(412, 892), 15, 1);
    await t.pump(const Duration(milliseconds: StageScreenState.typingMs + 100));
    await steps(t, 4);
    await tapMic(t);
    expect(app.listenBroke, isTrue);
    Native.callTest = (m, a) async => switch (m) { 'listenStart' => '[]', 'asrPrepare' => 'none', _ => null };
    await tapMic(t);
    expect(app.listenBroke, isFalse);
    expect(find.text(app.t.lsFollowNoScore), findsNothing, reason: 'one failure and one silent try are no broken microphone');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 7));
  });

  for (final what in troubles) {
    testWidgets('HSKK mock and practice can be finished: $what (O1, O3, O6)', (t) async {
      await boot(t);
      Native.I.ttsTest = 'ready';
      app.ttsTest = true;
      trouble(what);
      await t.runAsync(() => app.loadSpk());
      final before = app.spkLog.mocks.length;
      await open(t, const Size(412, 892), 1, () => app.startHk(1, mock: true));
      Native.off = false;
      app.canListen = what != 'none';
      for (var k = 0; k < 400 && find.byType(HkAnswers).evaluate().isEmpty; k++) {
        app.toastV.value = null;
        for (final s in [app.t.next, app.t.hkStart, app.t.hkReady, app.t.hkSpeak]) {
          final f = find.text(s);
          if (f.evaluate().isNotEmpty) {
            await t.tap(f.last, warnIfMissed: false);
            break;
          }
        }
        await steps(t, 20);
        final mic = find.byType(BigMic);
        if (mic.evaluate().isNotEmpty && find.text(app.t.hkListening).evaluate().isNotEmpty && what == 'stopped') {
          await t.tap(mic.last, warnIfMissed: false);
          await steps(t, 6);
        }
      }
      expect(find.byType(HkAnswers), findsOneWidget, reason: 'the end is reached');
      final heard = what == 'silent' || what == 'window';
      expect(app.spkLog.mocks.length, heard ? before + 1 : before, reason: 'no result of 0 where nothing could listen');
      expect(find.text(app.t.lsNoScore), heard ? findsNothing : findsWidgets);
      Native.off = true;
      await close(t);
      await t.pump(const Duration(seconds: 9));
    });
  }

  for (final (ch, fs) in const [('h1-03', 1.0), ('h1-03', 1.6), ('h4-09', 1.0), ('h4-09', 1.6)]) {
    testWidgets('$ch at 360x640, text $fs: each question starts at its top, the way on comes into view (R2)', (t) async {
      await stage(t, ch, const Size(360, 640), 7, fs);
      ScrollPosition at() => Scrollable.of(t.element(find.byType(StageScreen))).position;
      var low = 0;
      for (var k = 0; st(t).phase == StagePhase.run; k++) {
        expect(at().pixels, 0, reason: 'question $k opens at its top');
        await tapText(t, app.t.lsSkipQ);
        await steps(t, 20);
        if (at().pixels > 0) low++;
        app.toastV.value = null;
        final r = t.getRect(find.text(app.t.lsNext).last);
        expect(r.top >= 0 && r.bottom <= 640, isTrue, reason: 'question $k: Next at $r');
        await t.tap(find.text(app.t.lsNext).last);
        await steps(t, 20);
      }
      expect(st(t).phase, StagePhase.result);
      if (fs > 1) expect(low, greaterThan(0), reason: 'the pages are long enough to tell');
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 7));
    });
  }

  for (final what in troubles) {
    testWidgets('Latihan bicara goes on without a score: $what (O4)', (t) async {
    trouble(what);
    t.view.physicalSize = const Size(412, 892) * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await openLesson(t, 'h1-01', 0, {...sample(), 'hsk16_theme': '"light"', 'xc_onb': '1'});
    app.canListen = true;
    await t.pumpWidget(const XueCiApp());
    await steps(t, 30);
    final talk = ShadowBook.cur!.forChapter('h1-01').first;
    navKey.currentState!.push(MaterialPageRoute<void>(builder: (_) => ShadowTalkScreen(ch: chapter(app, 'h1-01'), talk: talk)));
    await steps(t, 30);
    final s = t.state<ShadowTalkScreenState>(find.byType(ShadowTalkScreen));
    for (var k = 0; k < talk.lines.length; k++) {
      expect(s.i, k);
      for (var x = 0; x < 3 && find.text(app.t.lsFollowNoScore).evaluate().isEmpty; x++) {
        await tapMic(t);
      }
      await tapText(t, app.t.lsFollowNoScore);
      await t.pump(const Duration(milliseconds: ShadowTalkScreenState.autoNextMs + 100));
      await steps(t, 10);
    }
    expect(s.done, isTrue);
    expect(s.best, isEmpty);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 7));
    });
  }

  test('a time word stands before or after the person, and is never cut (R3)', () {
    for (final (x, y) in const [
      ('我今年八岁。', '今年我八岁'),
      ('去年我去了北京。', '我去年去了北京'),
      ('我们星期三见面。', '星期三我们见面'),
      ('他下个月回国。', '下个月他回国'),
      ('我下周一出差。', '下周一我出差'),
      ('下周我们考试。', '我们下周考试'),
      ('我小时候住在上海。', '小时候我住在上海'),
      ('以前他是老师。', '他以前是老师'),
      ('我最近很忙。', '最近我很忙'),
      ('他们前天到了。', '前天他们到了'),
      ('我星期天早上跑步。', '星期天早上我跑步'),
    ]) {
      expect(sameOrder(y, x), isTrue, reason: '$x $y');
    }
    for (final (x, y) in const [
      ('我下周一出差。', '下周我一出差'),
      ('他今年年底结婚。', '今年他年底结婚的'),
      ('我们下个月底搬家。', '下个月我们底搬家'),
      ('我最近几天很忙。', '最近我几天很忙'),
      ('我下周一的会议取消了。', '下周我一的会议取消了'),
      ('我去年的手机坏了。', '去年我的手机坏了'),
      ('我们下个星期天气会好吗？', '下个星期天我们气会好吗'),
      ('这是我以前的学校。', '这是以前我的学校'),
    ]) {
      expect(sameOrder(y, x), isFalse, reason: '$x $y');
    }
  });

  for (final what in troubles) {
    testWidgets('a mixed BCT quiz can be finished without speaking: $what (O2)', (t) async {
      await boot(t);
      trouble(what);
      app.setStudy('bct');
      app.canListen = what != 'none';
      Native.off = false;
      await open(t, const Size(412, 892), 1, () => app.go('home'));
      final s = t.state<BctStudyState>(find.byType(BctStudyScreen));
      var spoken = 0;
      for (var round = 0; round < 6; round++) {
        s.quizForTest();
        await steps(t, 10);
        for (var k = 0; k < 12 && s.mode == 'quiz'; k++) {
          final q = s.qs[s.i];
          if (q.kind == BctQuizKind.speak) {
            spoken++;
            final n = s.qs.length;
            if (round == 0) {
              final mic = find.byType(BigMic);
              await t.tap(mic.last, warnIfMissed: false);
              await steps(t, 6);
              if (what == 'stopped') await t.tap(mic.last, warnIfMissed: false);
              await steps(t, 6);
              app.toastV.value = null;
            }
            await t.ensureVisible(find.text(app.calm.skipFree));
            await t.tap(find.text(app.calm.skipFree));
            await steps(t, 10);
            expect(s.qs.length, lessThan(n));
          } else {
            s.answerForTest(q.ans);
            await steps(t, 10);
          }
        }
        expect(s.mode, 'done');
        expect(s.right, s.qs.length, reason: 'a skipped word counts for nothing');
      }
      expect(spoken, what == 'none' ? 0 : (what == 'silent' || what == 'window' ? greaterThan(3) : 1), reason: 'none is asked once speaking has failed');
      Native.off = true;
      await close(t);
      await t.pump(const Duration(seconds: 9));
    });
  }

  for (final what in troubles) {
    testWidgets('the daily talk says what is missing: $what (O7)', (t) async {
      await boot(t);
      trouble(what);
      Native.off = false;
      app.canListen = true;
      dailyStart = app.dailyTalk!.byLevel(1).first.id;
      await open(t, const Size(412, 892), 1, () => app.go('dailytalk'));
      await steps(t, 60);
      app.toastV.value = null;
      final mic = find.byType(BigMic).hitTestable();
      await t.tap(mic);
      await steps(t, 4);
      if (what == 'stopped') await t.tap(mic);
      await steps(t, 4);
      final said = '${app.toastV.value}';
      final want = switch (what) { 'refused' => app.t.spkDenied, 'none' => app.t.spkNone, 'silent' || 'window' => app.t.talkNoHear, _ => app.calm.noEars };
      expect(find.text(want).evaluate().isNotEmpty || said.contains(want), isTrue, reason: '$what: $said');
      Native.off = true;
      await close(t);
      await t.pump(const Duration(seconds: 30));
    });
  }

  testWidgets('review round: a line nothing could listen to is no mistake (O5)', (t) async {
    trouble('offline');
    addTearDown(() => LessonNav.review = false);
    t.view.physicalSize = const Size(412, 892) * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await openLesson(t, 'h1-01', 0, {...sample(), 'hsk16_theme': '"light"', 'xc_onb': '1'});
    app.canListen = true;
    app.note['sl'] = {'h1-01': (LessonMark(d: app.lm.today(), st: 4)..s6 = 15).toJson()};
    app.note.remove(ReviewQueue.key);
    final l = LessonBuilder.build(app, chapter(app, 'h1-01'), book: fixtureBook())!;
    for (final x in ChapterQuiz.stage(app, l, LStage.tiru, seed: 2).items.where((x) => x.kind == QKind.shadow)) {
      ReviewQueue.later(app, l, x, days: 0);
    }
    final before = {for (final e in (app.note[ReviewQueue.key] as Map).entries) e.key: Map.of(e.value as Map)};
    LessonNav.open(app, 'h1-01', review: true);
    await t.pumpWidget(const XueCiApp());
    await steps(t, 30);
    await tapText(t, app.t.lsReviewGo);
    expect(st(t).reviewing, isTrue);
    for (var k = 0; k < st(t).quiz.items.length; k++) {
      await t.pump(const Duration(milliseconds: StageScreenState.typingMs + 100));
      await steps(t, 4);
      for (var x = 0; x < 2 && find.text(app.t.lsFollowNoScore).evaluate().isEmpty; x++) {
        await tapMic(t);
        expect(find.text(app.t.lsSkipQ), findsNothing, reason: 'the way on after a broken try is not the one that counts as wrong');
      }
      await tapText(t, app.t.lsFollowNoScore);
    }
    await steps(t, 20);
    expect(st(t).phase, StagePhase.result);
    final after = app.note[ReviewQueue.key] as Map;
    for (final k in before.keys) {
      expect(after[k]['m'], before[k]!['m'], reason: 'not counted wrong');
    }
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 7));
  });

  testWidgets('Home on the smallest phones lying down fits its bar (R5)', (t) async {
    for (final bct in [false, true]) {
      await boot(t);
      if (bct) app.setStudy('bct');
      await open(t, const Size(568, 320), 1.6, () => app.go('home'));
      expect(t.takeException(), isNull);
      await close(t);
    }
  });

  test('words too near to stand together (R6, R7)', () {
    for (final (x, y) in const [('增长', '增加'), ('以前', '尽量'), ('按时', '将要')]) {
      expect(Distinct.near(x, y) || Distinct.alike(x, y), isTrue, reason: '$x $y');
    }
  });
}
