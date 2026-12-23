/// The top of a chapter's sheet (5.2, syllabus_screen.dart): the scene, the title, 6–8 core words (tap = peek), one
/// line of the dialogue, the chapter's pattern, the time it takes, how many words are already solid, and the one
/// main button: start the lesson, continue it, or come back to it (the revisit). The old pillars follow below it
/// as "Latihan bebas".
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/app.dart';
import '../../app/lesson.dart';
import '../../app/syllabus.dart';
import '../glass.dart';
import '../kit.dart';
import '../me_setup.dart';
import '../lesson.dart' show loadLesson;
import '../theme.dart';
import 'common.dart';

/// core words shown as chips
const sheetWordsMost = 8;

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
  for (var v = x; v != 0; v >>= 1) {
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

class LessonChapterHead extends StatefulWidget {
  final SyllabusChapter ch;

  /// closes the sheet before the lesson opens
  final VoidCallback onOpen;
  const LessonChapterHead({super.key, required this.ch, required this.onOpen});
  @override
  State<LessonChapterHead> createState() => _LessonChapterHeadState();
}

class _LessonChapterHeadState extends State<LessonChapterHead> {
  late Future<Lesson?> _l = loadLesson(app, widget.ch.id);

  @override
  void dispose() {
    lessonStopAudio();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final ch = widget.ch;
    final words = ch.pillarWords.take(sheetWordsMost).toList();
    final solid = ch.pillarWords.where((w) => app.lm.levelOf(app.lm.mem[w.id]) >= LessonMarks.knownLevel).length;
    final (label, revisit) = lessonCta(app, ch.id);
    return FutureBuilder<Lesson?>(
      future: _l,
      builder: (c, snap) {
        final l = snap.data;
        final ready = snap.connectionState == ConnectionState.done;
        final first = l?.dialogue.firstOrNull;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            if (l != null)
              LessonPic(sceneId: l.sceneId, place: l.place, height: lessonSmall(context) ? 96 : 130)
            else
              Container(height: lessonSmall(context) ? 96 : 130, decoration: BoxDecoration(color: p.fgA(.06), borderRadius: BorderRadius.circular(20))),
            const SizedBox(height: 10),
            Wrap(spacing: 6, runSpacing: 6, children: [for (final w in words) WordChip(w: w)]),
            if (first != null) ...[
              const SizedBox(height: 10),
              Bubble(
                who: l!.talkWhoFor(first.talkId),
                zh: first.zh,
                py: first.py,
                tr: first.tr,
                onPlay: lineCanHear(first) ? () => lessonSay(first.zh, py: first.py, talkId: first.talkId, turn: first.turn, part: first.part) : null,
              ),
            ],
            if (l?.pattern != null)
              Text.rich(
                TextSpan(children: [
                  TextSpan(text: '${t.lsPatT}  ', style: F.s(13, w: FontWeight.w700, c: p.soft)),
                  TextSpan(text: l!.pattern!.formula, style: F.s(16, family: F.hz, w: FontWeight.w700, c: th.acc)),
                ]),
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => openMeSheet(context).then((_) {
                  if (mounted) {
                    setState(() {
                      _l = loadLesson(app, widget.ch.id);
                    });
                  }
                }),
                child: Text(t.meEdit(castLabel(app, 'ni')), style: F.s(13, w: FontWeight.w700, c: th.acc)),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              [if (l != null) t.lsMin(l.minutes), t.lsSolid(solid, ch.pillarWords.length)].join(' · '),
              style: F.s(13, c: p.soft),
            ),
            const SizedBox(height: 4),
            if (!ready || l != null)
              LMain(
                label: label,
                onTap: l == null
                    ? null
                    : () {
                        widget.onOpen();
                        LessonNav.open(app, ch.id, revisit: revisit);
                      },
              )
            else
              Text(t.lsNoLesson, style: F.s(13.5, c: p.soft, h: 1.4)),
            const SizedBox(height: 14),
            Text(t.lsFree, style: F.s(14, w: FontWeight.w800, c: p.fg)),
            const SizedBox(height: 8),
          ],
        );
      },
    );
  }
}
