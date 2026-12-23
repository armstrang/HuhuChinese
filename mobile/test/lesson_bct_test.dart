// plan v10 (Josh, 21 Dec 2026: "BCT now, with HSK"): every BCT module is a guided lesson in the same stages. Its
// words keep their own progress (App.bprog), never the HSK memory; its marks travel in their own backup section
// `slb`, because an older version refuses the whole backup when `sl` holds an id that is not an HSK chapter.
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/backup.dart';
import 'package:xueci/app/chapter_quiz.dart';
import 'package:xueci/app/lesson.dart';
import 'package:xueci/app/syllabus.dart';
import 'package:xueci/data/bct.dart';
import 'package:xueci/data/progress_marks.dart';
import 'package:xueci/ui/glass.dart' show noBlur;
import 'package:xueci/ui/lesson.dart';
import 'package:xueci/ui/lesson/stage_flow.dart';

import 'lesson_test.dart' show bootLesson;
import 'screens_test.dart' show loadFonts, sample, shot;

Future<App> _boot() async {
  final a = await bootLesson();
  await a.ensureBct();
  return a;
}

void main() {
  setUpAll(() async {
    noBlur = true;
    await loadFonts();
  });

  test('every BCT module builds a lesson in stages; 仿 says every line; aids go as HSK 1–2', () async {
    final a = await _boot();
    var n = 0;
    for (final book in ['a', 'b']) {
      for (final mod in SyllabusEngine.bctModulesFor(a, book)) {
        final ch = lessonChapter(a, mod.id);
        expect(ch, isNotNull, reason: mod.id);
        final l = LessonBuilder.build(a, ch!)!;
        expect(l.isBct, isTrue);
        expect(l.core.every((w) => isBct(w.l)), isTrue, reason: '${mod.id}: BCT words, never HSK ids');
        expect(l.due, isEmpty, reason: 'no HSK reviews slipped into a BCT module');
        final st = ChapterQuiz.present(a, l);
        expect(st, containsAll([LStage.kata, LStage.dengar, LStage.paham, LStage.tiru, LStage.rangkai]), reason: mod.id);
        final tiru = ChapterQuiz.stage(a, l, LStage.tiru, seed: 1).items.length;
        expect(tiru, l.dialogue.where((d) => d.zh.isNotEmpty).length, reason: '${mod.id}: every line, as HSK 1–3');
        expect(pinyinAid(l.ch.level, bct: l.isBct), Aid.always);
        n++;
      }
    }
    expect(n, 16);
  });

  test('a BCT word answered in the lesson moves its own progress, not the HSK memory', () async {
    final a = await _boot();
    final mod = SyllabusEngine.bctModulesFor(a, 'a').first;
    final l = LessonBuilder.build(a, lessonChapter(a, mod.id)!)!;
    final w = l.core.first;
    final memBefore = a.lm.mem.length;
    final before = a.bprog.j[w.h]?.toList();
    LessonGrader(a).quiz(w, ok: true, q: 'm');
    expect(a.bprog.j[w.h], isNotNull);
    expect(a.bprog.j[w.h], isNot(equals(before)));
    expect(a.lm.mem.length, memBefore);
    expect(a.lm.mem.containsKey(w.id), isFalse);
  });

  test('BCT marks live in slb (never sl), travel in backups, merge, and an old reader still takes the backup', () async {
    final a = await _boot();
    a.note['sl'] = <String, dynamic>{};
    a.note.remove('slb');
    LessonMarks.stageTry(a, 'ba-02', 0);
    LessonMarks.stagePassed(a, 'ba-02', 0, inRow: 1);
    expect((a.note['sl'] as Map).containsKey('ba-02'), isFalse);
    expect((a.note['slb'] as Map).containsKey('ba-02'), isTrue);
    expect(LessonMarks.passedStages(a, 'ba-02'), 1);
    // finished: no revisit, no seal
    LessonMarks.finish(a, 'ba-02', quizPct: 90, speakAvg: 85);
    expect(LessonMarks.of(a, 'ba-02')!.finished, isTrue);
    expect(LessonMarks.of(a, 'ba-02')!.rv, isNull);
    expect(LessonMarks.dueRevisit(a), isNull);
    // and the module counts as done on its path, as a finished HSK chapter does
    final mod = SyllabusEngine.bctProgressFor(a, 'a').firstWhere((m) => m.mod.id == 'ba-02');
    expect(mod.state, ChapterState.done);
    // the section an older version reads stays HSK only; the BCT one is its own and checked on its own
    expect(validMarks('sl', {'ba-02': {'st': 9, 'd': 1}}), isFalse);
    expect(validMarks('slb', {'ba-02': {'st': 9, 'd': 1}}), isTrue);
    expect(validMarks('slb', {'h1-01': {'st': 9, 'd': 1}}), isFalse);
    final bytes = makeBackupBytes(a, includeLogs: false);
    final fresh = await _boot();
    fresh.note.remove('slb');
    final snap = (await readBackupBytes(fresh, bytes))!;
    expect((snap.sl as Map).containsKey('ba-02'), isFalse);
    expect((snap.slb as Map).containsKey('ba-02'), isTrue);
    LessonMarks.restore(fresh, snap.sl, snap.sp, slb: snap.slb, merge: true);
    expect(LessonMarks.of(fresh, 'ba-02')!.finished, isTrue);
    // a backup from an older version (no slb) leaves this phone's BCT marks alone
    LessonMarks.restore(fresh, const <String, dynamic>{}, null, slb: null, merge: true);
    expect(LessonMarks.of(fresh, 'ba-02')!.finished, isTrue);
  });

  testWidgets('a BCT module opens as a lesson on its first stage, with the stage path', (t) async {
    await t.runAsync(() async {
      await bootLesson(saved: {...sample(), 'hsk16_theme': '"light"', 'xc_onb': '1'});
      await app.ensureBct();
      await loadLesson(app, 'ba-01');
    });
    app.note.remove('slb');
    LessonNav.chapterId = 'ba-01';
    LessonNav.revisit = false;
    await shot(t, 'stage-bct-intro-light', before: () => app.go('lesson'), act: () async {
      for (var k = 0; k < 8; k++) {
        await t.pump(const Duration(milliseconds: 250));
      }
      expect(find.byType(StageHead), findsOneWidget);
      expect(t.widget<StageScreen>(find.byType(StageScreen)).s, LStage.kata);
    });
  });
}
