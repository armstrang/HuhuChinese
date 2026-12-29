/// The top of a chapter's sheet (5.2, syllabus_screen.dart): the scene, the title, 6–8 core words (tap = peek), one
/// line of the dialogue, the chapter's pattern, the time it takes, how many words are already solid, and the one
/// main button: start the lesson, continue it, or come back to it (the revisit). The old pillars follow below it
/// as "Latihan bebas".
library;

import 'dart:math' as math;


import '../../app/app.dart';
import '../../app/lesson.dart';
import '../../app/syllabus.dart';

/// the label of a chapter's main button and whether it opens the revisit
(String, bool) lessonCta(App a, String chapterId) {
  final t = a.t;
  if (LessonMarks.revisitDue(a, chapterId)) return (t.lsRevisit, true);
  final m = LessonMarks.of(a, chapterId);
  // plan v10: where the stages stand (a half-done chapter of the nine steps counts through stagesFromStep)
  final done = m == null ? 0 : _bits(m.passed);
  if (m != null && !m.finished && done > 0) {
    return (t.lsResume(math.min(done + 1, LessonMarks.stages), LessonMarks.stages), false);
  }
  return (t.lsStart, false);
}

int _bits(int x) {
  var n = 0;
  for (var v = x; v != 0; v >>>= 1) {
    n += v & 1;
  }
  return n;
}

/// the chapter whose lesson Home's Today card and the syllabus's next step open (its lesson not finished yet)
SyllabusChapter? lessonNext(App a, ActivePathSnapshot snap) {
  final ch = snap.hskChapter;
  if (snap.isBct || snap.inStage0 || ch == null || snap.nextKind == NextPillarKind.realmExam) return null;
  return LessonMarks.finished(a, ch.id) ? null : ch;
}

