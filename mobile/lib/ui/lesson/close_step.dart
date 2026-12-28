/// Step 8 结 (and the revisit's end 回): the quiz score, speaking, the chapter's words and the ones to go over again,
/// the first try beside what fits now; after the lesson, when to come back for the 好 seal; after the revisit,
/// the seal or the day it comes back.
library;

import 'package:flutter/material.dart';

import '../../app/app.dart';
import '../../app/lesson.dart';
import '../../data/words.dart';
import '../calm_kit.dart';
import '../focus.dart' show backFrom;
import '../glass.dart';
import '../kit.dart';
import '../peek.dart';
import '../theme.dart';
import '../py_scope.dart';
import 'common.dart';
import 'motion_fx.dart' show Confetti;
import 'stage_flow.dart' show RestPage;

/// chips of the chapter's words shown at the end
const closeWordsMost = 8;

class CloseStep extends StatelessWidget {
  final Lesson l;
  final int quizPct;
  final List<Word> missed;

  /// the revisit's verdict (null after the lesson)
  final bool? sealed;

  /// the quiz per part of the chapter (ChapterQuiz.byPart: right, asked); null when the lesson was reopened here
  final List<(int, int)>? parts;

  /// opens the next chapter's lesson (null at the end of a level, or after the revisit)
  final VoidCallback? onNextChapter;

  /// the role-play as a bonus after the stages (plan v10; null in the revisit)
  final VoidCallback? onBonus;

  /// how tall the page is under its head: the button rests on the bottom edge
  final double room;
  const CloseStep({
    super.key,
    this.room = 0,
    required this.l,
    required this.quizPct,
    this.missed = const [],
    this.sealed,
    this.parts,
    this.onNextChapter,
    this.onBonus,
  });

  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final t = app.t, d = app.dna;
    final ev = l.evidence;
    final tried = LessonMarks.of(app, l.ch.id)?.tryText ?? '';
    final words = {...l.newWords, ...l.core}.take(closeWordsMost).toList();
    var right = 0, asked = 0;
    for (final (r, n) in parts ?? const <(int, int)>[]) {
      right += r;
      asked += n;
    }
    Widget row(String name, String value, {bool? good}) => MergeSemantics(
      child: Container(
        constraints: const BoxConstraints(minHeight: 54),
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        child: Row(
          children: [
            Expanded(child: Text(name, style: F.s(16, w: FontWeight.w600, c: p.fg))),
            const SizedBox(width: 12),
            Text(value, style: F.s(17, w: FontWeight.w800, c: good == true ? p.good : p.fg, feat: F.tab)),
          ],
        ),
      ),
    );
    Widget lines(String name, List<Word> ws) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: F.s(16, w: FontWeight.w600, c: p.fg)),
          const SizedBox(height: 2),
          Wrap(
            spacing: 18,
            children: [
              for (final w in ws)
                Press(
                  onTap: () => Peek.show(context, w),
                  label: '${w.h}, ${app.m1(w)}',
                  child: Hit48(Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(w.h, locale: const Locale('zh', 'CN'), style: F.s(20, family: F.hz, w: FontWeight.w600, c: p.fg)),
                      PyLine(w.h, py: w.p, size: 14),
                    ],
                  )),
                ),
            ],
          ),
        ],
      ),
    );
    // the seal, the day to come back, or what the seal still wants: Laoshi says it
    final (head, sub) = switch (sealed) {
      true => (t.lsSealed, ''),
      false => (
        t.lsNotYet(LessonMarks.revisitRetry),
        [
          for (final x in LessonMarks.sealLacks(app, LessonMarks.of(app, l.ch.id),
              patternId: l.pattern?.id, revisitQuiz: quizPct, revisitSpeak: ev.speakAvg))
            switch (x) {
              SealPart.role => app.mapc.lackRole,
              SealPart.quiz => app.mapc.lackQuiz,
              SealPart.pattern => app.mapc.lackPattern,
            },
        ].join(' '),
      ),
      // a BCT module has no revisit and no seal
      null => l.isBct ? (d.moduleDone, '') : (d.backIn(LessonMarks.revisitAfter), d.backWhy),
    };
    final top = <Widget>[
      SkySay(
        l.revisit ? t.lsRevisitT : t.lsCloseT,
        sub: l.title,
        seal: sealed == true ? const Stamp(child: RealmMark('好', size: 64)) : null,
      ),
      CalmList([
        row(
          d.quizR,
          asked > 0 ? d.rightOfN(right, asked) : '$quizPct%',
          good: quizPct >= LessonMarks.sealQuiz,
        ),
        if (ev.speak.isNotEmpty) row(d.speakR, '${ev.speakAvg}', good: ev.speakAvg >= LessonMarks.sealSpeak),
        if (words.isNotEmpty) lines(d.wordsR, words),
        if (missed.isNotEmpty) lines(d.wordsAgain(missed.length), missed),
        if (!l.revisit && tried.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.lsYourTry, style: F.s(14, c: p.soft)),
                Text(tried, style: F.s(20, family: F.hz, c: p.fg, h: 1.4)),
                PyLine(tried),
                const SizedBox(height: 8),
                Text(t.lsNowFit, style: F.s(14, c: p.soft)),
                Text(l.tryTask.model.zh, style: F.s(20, family: F.hz, w: FontWeight.w700, c: p.fg, h: 1.4)),
                PyLine(l.tryTask.model.zh, py: l.tryTask.model.py),
              ],
            ),
          ),
      ]),
      const SizedBox(height: 12),
      CalmList([
        RowAt(16 + 56 + 14, Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
          child: Row(
            children: [
              const HuhuFace(56),
              const SizedBox(width: 14),
              Expanded(
                child: MergeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(d.adviceT, style: F.s(14, c: p.soft)),
                      Text(head, style: F.s(17, w: FontWeight.w800, c: p.fg, h: 1.3)),
                      if (sub.isNotEmpty) Text(sub, style: F.s(14, c: p.soft, h: 1.4)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        )),
        // plan v10.3: Tiru lines said without a score wait in 回
        if (sealed == null && ReviewQueue.tiruLater(app, l.ch.id)) CalmRow(han: '仿', title: t.lsTiruLater),
        if (onBonus != null) CalmRow(han: '演', title: d.rolePlay, sub: d.rolePlayD, onTap: onBonus),
      ]),
    ];
    // one main button: the next chapter when there is one, else back; leaving stays a quiet link
    final low = <Widget>[
      if (onNextChapter != null) ...[
        LMain(label: t.lsNextCh, onTap: onNextChapter),
        QuietLink(t.lsDone, onTap: () => backFrom(context)),
      ] else
        LMain(label: t.lsDone, onTap: () => backFrom(context)),
    ];
    final body = room < 300
        ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [...top, const SizedBox(height: 12), ...low])
        : RestPage(room: room, top: top, low: low);
    // a finished lesson (or a sealed revisit) rains paper once over its end (plan v8 E)
    if (l.revisit && sealed != true) return body;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        body,
        const Positioned(left: 0, right: 0, top: 0, height: confettiDp, child: Confetti(count: Confetti.lessonPieces, seed: 7)),
      ],
    );
  }

  /// how far the confetti falls over the end
  static const confettiDp = 420.0;
}
