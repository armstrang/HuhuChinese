/// QA round 2 of the 29 Dec 2026 audit: a phone with neither the speech model nor the internet, the next question read from
/// its top, time words before or after the person, the smallest phones lying down.
library;

import 'package:flutter/material.dart' show MaterialPageRoute;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/chapter_quiz.dart' show LStage;
import 'package:xueci/app/distinct.dart';
import 'package:xueci/app/lesson/marks.dart';
import 'package:xueci/app/lesson/reading.dart' show sameOrder;
import 'package:xueci/app/native.dart';
import 'package:xueci/app/shadow.dart';
import 'package:xueci/ui/glass.dart' show Press;
import 'package:xueci/ui/lesson/shadow_talk.dart';
import 'package:xueci/ui/lesson/stage_flow.dart';
import 'package:xueci/ui/shell.dart' show XueCiApp, navKey;

import 'dna_test.dart' show close, open, steps;
import 'lesson_shots_test.dart' show openLesson;
import 'lesson_test.dart' show chapter;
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

  /// Android whose recognizer needs the internet, offline, before the speech model came (R1): the app listens and the
  /// recognizer breaks at once, the phone's own window too
  void offline() {
    Native.androidTest = true;
    Native.callTest = (m, a) async => switch (m) { 'listenStart' => '!', 'asrPrepare' => 'none', 'voicePlay' => true, _ => null };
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

  testWidgets('Tiru offline and without the speech model can be finished (R1)', (t) async {
    offline();
    await stage(t, 'h1-01', const Size(412, 892), 15, 1);
    expect(st(t).s, LStage.tiru);
    final n = st(t).quiz.items.length;
    for (var k = 0; k < n; k++) {
      await t.pump(const Duration(milliseconds: StageScreenState.typingMs + 100));
      await steps(t, 4);
      // (the second failure on a line opens the way on)
      for (var x = 0; x < 2; x++) {
        expect(find.text(app.t.lsFollowNoScore), findsNothing, reason: 'line $k, try $x');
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

  testWidgets('HSKK mock offline: every question can be left behind (R1)', (t) async {
    await boot(t);
    Native.androidTest = true;
    Native.I.ttsTest = 'ready';
    app.ttsTest = true;
    offline();
    await t.runAsync(() => app.loadSpk());
    await open(t, const Size(412, 892), 1, () => app.startHk(1, mock: true));
    await t.tap(find.textContaining(app.t.hkStart).last);
    await steps(t, 30);
    Native.off = false;
    app.canListen = true;
    for (var k = 0; k < 3; k++) {
      await t.tap(find.text(app.t.next).last);
      await steps(t, 60);
      app.toastV.value = null;
      expect(find.text(app.t.hkNoListen), findsWidgets, reason: 'question $k says why');
      expect(find.text(app.t.next), findsOneWidget, reason: 'question $k has a way on');
    }
    Native.off = true;
    await close(t);
  });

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

  testWidgets('Latihan bicara offline goes on without a score (R1)', (t) async {
    offline();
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
      for (var x = 0; x < 2 && find.text(app.t.lsFollowNoScore).evaluate().isEmpty; x++) {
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
