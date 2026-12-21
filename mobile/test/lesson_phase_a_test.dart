// Plan v8, phase A (Josh, 20 Dec 2026: "Kerjakan Tahap A"): fixes with no change to the look.
// - 写 Balas: "Bantu" makes only the words it showed count Hard; a rejected answer fails only the missing key words.
// - 仿 Echo: only the first heard try of a line is graded; looking a word up is not forgetting it.
// (The keyboard part is in lesson_keyboard_test.dart.)
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/lesson.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/engine/model.dart';
import 'package:xueci/ui/lesson.dart' show lessonNineSteps;
import 'package:xueci/ui/glass.dart' show noBlur;
import 'package:xueci/ui/lesson/common.dart' show Bubble, LMain;
import 'package:xueci/ui/lesson/reply_step.dart';
import 'package:xueci/ui/lesson/shadow_step.dart';
import 'package:xueci/ui/shell.dart' show XueCiApp;
import 'package:xueci/ui/word_ui.dart' show BigMic;

import 'lesson_shots_test.dart' show openLesson;
import 'lesson_test.dart' show bootLesson, chapter, fixtureBook;
import 'screens_test.dart' show loadFonts, sample;

/// opens the lesson on [step]; the lesson the screen built
Future<Lesson> _open(WidgetTester t, int step, {String id = 'h3-05', bool talk = false}) async {
  await openLesson(t, id, step, {...sample(), 'hsk16_theme': '"light"', 'xc_onb': '1'});
  app.canListen = talk;
  addTearDown(() => app.canListen = false);
  t.view.physicalSize = const Size(360, 640) * 2.625;
  t.view.devicePixelRatio = 2.625;
  addTearDown(() {
    t.view.resetPhysicalSize();
    t.view.resetDevicePixelRatio();
  });
  app.go('lesson');
  await t.pumpWidget(const XueCiApp());
  await t.pump(const Duration(milliseconds: 600));
  app.toastV.value = null;
  await t.pump(const Duration(milliseconds: 600));
  return step == LStep.shadow.index
      ? t.widget<ShadowStep>(find.byType(ShadowStep)).l
      : t.widget<ReplyStep>(find.byType(ReplyStep)).l;
}

/// taps [f] with no note lying over it (the sample's welcome-back note comes back now and then)
Future<void> _tap(WidgetTester t, Finder f) async {
  app.toastV.value = null;
  await t.pump(const Duration(milliseconds: 400));
  await t.ensureVisible(f);
  await t.pump(const Duration(milliseconds: 300));
  await t.tap(f);
  await t.pump(const Duration(milliseconds: 300));
}

Future<void> _leave(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 8));
}

List<LogE> _since(int n) => app.lm.allLog().sublist(n);

void main() {
  setUpAll(() async {
    noBlur = true;
    // these test the steps of v2.0.6 that the revisit still uses (a first lesson goes by stages since plan v10)
    lessonNineSteps = true;
    await loadFonts();
  });
  tearDownAll(() => lessonNineSteps = false);

  test('写: the words "Bantu" shows are the key words and the start of the model answer; missing = key words only',
      () async {
    final a = await bootLesson();
    final l = LessonBuilder.build(a, chapter(a, 'h3-05'), book: fixtureBook())!;
    final task = l.reply;
    final m = task.model.zh;
    expect(task.kw, isNotEmpty, reason: 'the fixture reply has key words');
    final shown = replyHelped(l, task);
    for (final k in task.kw) {
      for (final w in l.wordsIn(k)) {
        expect(shown, contains(w.id), reason: 'key word ${w.h} is shown by Bantu');
      }
    }
    for (final w in l.wordsIn(m)) {
      final i = m.indexOf(w.h);
      final isKey = task.kw.any((k) => k.contains(w.h));
      if (i >= replyHelpChars && !isKey) expect(shown, isNot(contains(w.id)), reason: '${w.h} was never shown');
    }
    // a rejected answer: only the key words it lacks
    final miss = replyMissing(l, task, '我不知道');
    expect(miss, {for (final k in task.kw) ...l.wordsIn(k).map((w) => w.id)});
    final withOne = replyMissing(l, task, '我${task.kw.first}');
    expect(withOne.intersection(l.wordsIn(task.kw.first).map((w) => w.id).toSet()), isEmpty);
    // not every model word: words of the model that are no key word never count as failed
    final others = {for (final w in l.wordsIn(m)) if (!task.kw.any((k) => k.contains(w.h))) w.id};
    expect(miss.intersection(others), isEmpty);
  });

  testWidgets('写: with Bantu only the shown words count Hard, the other words of the answer Good', (t) async {
    final l = await _open(t, LStep.reply.index);
    final task = l.reply;
    // a right answer (the model) plus a chapter word Bantu never shows: before phase A every chapter word in a helped
    // answer counted Hard
    final shown = replyHelped(l, task);
    final extra = l.core.firstWhere((w) => !shown.contains(w.id) && !task.model.zh.contains(w.h));
    final answer = '${task.model.zh}${extra.h}';
    expect(task.accepts(answer), isTrue);
    await _tap(t, find.text(app.t.lsHelp));
    await t.enterText(find.byType(TextField), answer);
    await t.pump();
    final n = app.lm.allLog().length;
    await _tap(t, find.descendant(of: find.byType(ReplyBody), matching: find.byType(LMain)).last);
    final got = _since(n);
    expect(got, isNotEmpty, reason: 'the answer was graded');
    final byId = {for (final e in got) e.id: e.g};
    for (final w in l.wordsIn(answer)) {
      expect(byId[w.id], shown.contains(w.id) ? LGrade.hard : LGrade.good, reason: w.h);
    }
    expect(byId[extra.id], LGrade.good, reason: 'a word Bantu did not show counts as usual');
    expect(got.every((e) => e.g != LGrade.again), isTrue, reason: 'help is never Again');
    await _leave(t);
  });

  testWidgets('仿: only the first heard try of a line is graded; a word looked up is not graded', (t) async {
    var say = '我不知道';
    Native.callTest = (method, args) async => method == 'listenStart' ? json.encode([say]) : null;
    addTearDown(() => Native.callTest = null);
    final l = await _open(t, LStep.shadow.index, id: 'h1-01', talk: true);
    final mine = l.dialogue.where((d) => d.learner).take(shadowMost).toList();
    final k0 = mine.indexWhere((d) => l.wordsIn(d.zh).isNotEmpty);
    expect(k0, greaterThanOrEqualTo(0), reason: 'an own line with chapter words');
    // the lines before it: said once, then Next
    for (var k = 0; k < k0; k++) {
      await _tap(t, find.byType(BigMic));
      await t.pump(const Duration(seconds: 1));
      await _tap(t, find.descendant(of: find.byType(ShadowStep), matching: find.byType(LMain)));
      await t.pump(const Duration(seconds: 1));
    }
    final line = mine[k0];
    final n = app.lm.allLog().length;
    await _tap(t, find.byType(BigMic));
    await t.pump(const Duration(seconds: 1));
    final first = _since(n);
    expect(first.length, l.wordsIn(line.zh).length, reason: 'the first try grades each word of the line once');
    expect(first.every((e) => e.q == 's' && e.g == LGrade.again), isTrue, reason: 'a wrong first try: Again');
    say = line.zh;
    // a second, right try only shows: nothing more is graded
    final n2 = app.lm.allLog().length;
    await _tap(t, find.byType(BigMic));
    await t.pump(const Duration(seconds: 1));
    expect(app.lm.allLog().length, n2, reason: 'later tries are not graded');
    // a known word tapped for its meaning in a bubble: no answer is logged
    final w = l.wordsIn(l.dialogue.first.zh).first;
    app.lm.mem[w.id] = Mem(w: [4, 40, app.lm.now().toDouble()], i: app.lm.now() - 10);
    final n3 = app.lm.allLog().length;
    // what a tap on the word in the first bubble calls (the word card opens on top of it)
    t.widget<Bubble>(find.byType(Bubble).first).onWord!(w);
    await t.pump();
    expect(app.lm.allLog().length, n3, reason: 'looking a word up in 仿 is not forgetting it');
    await _leave(t);
  });
}
