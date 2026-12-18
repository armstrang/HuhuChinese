/// The guided lesson's screen (route `lesson`; app/lesson.dart): one chapter in nine steps 景 识 仿 法 演 写 用 验 结,
/// one screen each with one main button, opened where it was left; or the revisit 回 (scene, role, reply, a quiz of
/// five, the seal). Which chapter: `LessonNav` (set before `app.go('lesson')`).
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/chapter_quiz.dart';
import '../app/lesson.dart';
import '../app/me.dart';
import '../app/native.dart';
import '../app/syllabus.dart';
import '../data/words.dart';
import 'focus.dart';
import 'glass.dart';
import 'kit.dart' show Paper;
import 'lesson/close_step.dart';
import 'lesson/common.dart' show LMain, lessonStopAudio;
import 'lesson/pattern_step.dart';
import 'lesson/quiz_step.dart';
import 'lesson/reply_step.dart';
import 'lesson/role_step.dart';
import 'lesson/scene_step.dart';
import 'lesson/shadow_step.dart';
import 'lesson/use_step.dart';
import 'lesson/words_step.dart';
import 'motion.dart' show Enter, stepAxis, stepAxisIn, stepAxisOut, topStack;
import 'sheet.dart' show SheetBody, openSheet;
import 'theme.dart';

/// the revisit's steps, as steps of the lesson
const revisitSteps = [LStep.scene, LStep.role, LStep.reply, LStep.quiz, LStep.close];

/// a fixed quiz (screenshots and tests)
int? lessonQuizSeed;

/// the chapter of [id] at its level (null when there is none)
SyllabusChapter? lessonChapter(App a, String id) {
  final m = RegExp(r'^h(\d)-').firstMatch(id);
  if (m == null) return null;
  return SyllabusEngine.chaptersFor(a, int.parse(m.group(1)!)).where((c) => c.id == id).firstOrNull;
}

/// loads what a lesson needs (dialogues, grammar, the blocks) and builds it
Future<Lesson?> loadLesson(App a, String chapterId, {bool revisit = false}) async {
  await Future.wait([a.ensureDailyTalk(), a.ensureGram(), LessonBook.ensure(a.bundle, fill: Me.filler(a).fillTree)]);
  final ch = lessonChapter(a, chapterId);
  if (ch == null) return null;
  return LessonBuilder.build(a, ch, book: LessonBook.cur, revisit: revisit);
}

class LessonScreen extends StatefulWidget {
  const LessonScreen({super.key});
  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  Lesson? l;
  bool loading = true;

  /// the place in [steps]
  int at = 0;
  int quizPct = 0;
  List<Word> missed = const [];
  bool? sealed;
  final _scroll = ScrollController();

  bool get revisit => LessonNav.revisit;
  List<LStep> get steps => revisit ? revisitSteps : LStep.values;

  /// the quiz per part, for the close (lost when the lesson is reopened at the close)
  List<(int, int)>? parts;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// loads the chapter in [LessonNav]; a lesson that cannot be built (a broken asset) shows the empty state
  void _load() {
    final id = LessonNav.chapterId;
    if (id == null) {
      loading = false;
      return;
    }
    unawaited(
      loadLesson(app, id, revisit: revisit).then<Lesson?>((x) => x, onError: (Object e) {
        debugPrint('lesson $id: $e');
        return null;
      }).then((x) {
        if (!mounted) return;
        setState(() {
          l = x;
          loading = false;
          if (x != null && !revisit) {
            var s = LessonMarks.resumeStep(app, x.ch.id);
            if (x.skips(s)) s = x.nextStep(s);
            at = math.min(s, LessonMarks.steps - 1);
            quizPct = LessonMarks.of(app, x.ch.id)?.q ?? 0;
            LessonMarks.reach(app, x.ch.id, at);
          }
        });
      }),
    );
  }

  /// the chapter after this one at its level (null at the level's end)
  SyllabusChapter? get _nextChapter {
    final x = l;
    if (x == null || revisit) return null;
    final chs = SyllabusEngine.chaptersFor(app, x.ch.level);
    final i = chs.indexWhere((c) => c.id == x.ch.id);
    return i < 0 || i + 1 >= chs.length ? null : chs[i + 1];
  }

  /// "Bab berikutnya": the next chapter's lesson in this same screen
  void _openNext(SyllabusChapter ch) {
    LessonNav.chapterId = ch.id;
    LessonNav.revisit = false;
    setState(() {
      l = null;
      loading = true;
      at = 0;
      quizPct = 0;
      missed = const [];
      parts = null;
      sealed = null;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
    _load();
  }

  @override
  void dispose() {
    lessonStopAudio();
    _scroll.dispose();
    super.dispose();
  }

  void _next() {
    final x = l!;
    var n = at + 1;
    if (!revisit) {
      n = x.nextStep(at);
      if (n < LessonMarks.steps) LessonMarks.reach(app, x.ch.id, n);
    }
    setState(() => at = math.min(n, steps.length - 1));
    _toTopAfterExit();
  }

  /// the page goes to the top once the old step has faded (its way out), so the jump is never seen
  void _toTopAfterExit() {
    final d = stepAxisOut(context);
    if (d == Duration.zero) {
      if (_scroll.hasClients) _scroll.jumpTo(0);
      return;
    }
    Future.delayed(d, () {
      if (mounted && _scroll.hasClients) _scroll.jumpTo(0);
    });
  }

  void _quizDone(ChapterQuiz q) {
    final x = l!;
    quizPct = q.score;
    missed = q.missed;
    parts = q.byPart;
    if (revisit) {
      sealed = LessonMarks.revisitDone(app, x.ch, quizPct: quizPct, speakAvg: x.evidence.speakAvg, patternId: x.pattern?.id);
      if (sealed == true) _askReview();
    } else {
      LessonMarks.finish(app, x.ch.id, quizPct: quizPct, speakAvg: x.evidence.speakAvg);
    }
    _next();
  }

  /// Google Play's review sheet, a moment after the close step shows: once after the first 好 seal and once more
  /// after the fifth sealed chapter, never more (Josh, Dec 2026, marketing audit). No reward, no question first,
  /// nothing filtered. `note['ar']` counts the asks whose Play flow completed; Play never says whether the sheet
  /// showed or what the person did, so a failed request (no Play, an install from GitHub) leaves the count as it was.
  static bool _reviewBusy = false;
  void _askReview() {
    final asked = reviewAsks(app.note['ar']);
    final want = reviewDue(asked, LessonMarks.sealedCount(app));
    if (!want || _reviewBusy) return;
    _reviewBusy = true;
    Future.delayed(const Duration(milliseconds: 1800), () async {
      try {
        if (!mounted) return;
        if (await Native.I.askReview()) {
          app.note['ar'] = asked + 1;
          app.saveNote();
        }
      } finally {
        _reviewBusy = false;
      }
    });
  }

  Widget _step(Lesson x) => switch (steps[at]) {
    LStep.scene => SceneStep(l: x, onNext: _next),
    LStep.words => WordsStep(l: x, onNext: _next),
    LStep.shadow => ShadowStep(l: x, onNext: _next),
    LStep.pattern => PatternStep(l: x, onNext: _next),
    LStep.role => RoleStep(l: x, onNext: _next),
    LStep.reply => ReplyStep(l: x, onNext: _next),
    LStep.use => UseStep(l: x, onNext: _next),
    LStep.quiz => QuizStep(l: x, onDone: _quizDone, seed: lessonQuizSeed),
    LStep.close => CloseStep(
      l: x,
      quizPct: quizPct,
      missed: missed,
      sealed: revisit ? sealed : null,
      parts: parts,
      onNextChapter: switch (_nextChapter) {
        final n? => () => _openNext(n),
        null => null,
      },
    ),
  };

  @override
  Widget build(BuildContext context) {
    final t = app.t;
    final pad = MediaQuery.paddingOf(context);
    final hp = math.max(16.0, (MediaQuery.sizeOf(context).width - 680) / 2);
    final x = l;
    final title = x?.ch.titleOf(app.lang) ?? '';
    final seals = revisit ? revisitSeals : lessonSeals;
    final Widget body = loading
        ? const _Skeleton()
        : x == null
        ? const _Empty()
        // 你's profile no longer stands in front of the first lesson: until it is set, the lines use the default
        // (Me.filler). It is set from the Chapter Map (Josh, Dec 2026, UI/UX audit).
        : _step(x);
    return Stack(
      children: [
        SingleChildScrollView(
          controller: _scroll,
          padding: EdgeInsets.fromLTRB(hp, pad.top + 10, hp, pad.bottom + 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // round 2 (Josh, Dec 2026): the chapter's title alone in the capsule; the steps are a line of segments
              // with the step's seal and name under it (the nine brush boxes read as faded buttons)
              Capsule(title: title, onBack: () => backFrom(context)),
              if (x != null) StepBar(seals: seals, names: stepNames([for (final n in t.lsSteps) '$n'], revisit), at: at),
              // round 2 (P6): the steps move on the forward axis: the old one leaves left, then the page goes to the
              // top and the new one comes in from the right (no cut, no jump that can be seen)
              AnimatedSwitcher(
                duration: stepAxisIn(context),
                reverseDuration: stepAxisOut(context),
                layoutBuilder: topStack,
                transitionBuilder: stepAxis(),
                child: KeyedSubtree(key: ValueKey('st$at$loading'), child: body),
              ),
            ],
          ),
        ),
        FloatTitle(controller: _scroll, title: title),
      ],
    );
  }
}

/// the names of the steps shown: the nine, or the revisit's five (景 演 写 验 回)
List<String> stepNames(List<String> nine, bool revisit) =>
    revisit ? [for (final k in revisitStepOf) k < nine.length ? nine[k] : ''] : nine;

/// which of the nine steps each revisit step is (回 closes like 结)
const revisitStepOf = [0, 4, 5, 7, 8];

/// the steps as a line of segments (4 dp, done and this one in the accent), and under it this step's seal, its name
/// and where it stands ("景 Adegan · 1/9"); a tap opens the list of steps (round 2, Dec 2026)
class StepBar extends StatelessWidget {
  final List<String> seals, names;
  final int at;
  const StepBar({super.key, required this.seals, required this.names, required this.at});

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final n = seals.length;
    final name = at < names.length ? names[at] : '';
    return Semantics(
      button: true,
      label: '${t.lsStepOf(at + 1, n)}, $name',
      hint: t.lsStepsHint,
      excludeSemantics: true,
      // round 8: the excluded Press took its tap action with it
      onTap: () => _openSteps(context),
      child: Press(
        onTap: () => _openSteps(context),
        label: name,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.only(top: 2, bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    for (var k = 0; k < n; k++) ...[
                      if (k > 0) const SizedBox(width: 3),
                      Expanded(
                        child: AnimatedContainer(
                          duration: motion(context, MD.slow),
                          curve: Curves.easeOutCubic,
                          height: 4,
                          decoration: BoxDecoration(
                            color: k == at ? th.acc : (k < at ? th.acc.withValues(alpha: .5) : p.fgA(.14)),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    // round 2 (R6d): a new step's seal lands like a stamp (1.15 → 1)
                    Enter(
                      key: ValueKey('seal$at'),
                      ms: MD.step,
                      scale: 1.15,
                      child: Text(seals[at], textScaler: TextScaler.noScaling, style: F.s(20, family: F.brush, c: th.acc, h: 1)),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: F.s(14, w: FontWeight.w700, c: p.fg),
                      ),
                    ),
                    Text('  ·  ${at + 1}/$n', style: F.s(14, w: FontWeight.w600, c: p.soft)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openSteps(BuildContext context) => openSheet(context, (c) {
    final th = Th.of(c);
    final p = th.p;
    final t = app.t;
    return SheetBody(
      title: t.lsStepsT,
      children: [
        for (var k = 0; k < seals.length; k++)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Container(
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: k == at ? Color.alphaBlend(th.acc.withValues(alpha: .1), p.cardC) : null,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 32,
                    child: Text(
                      seals[k],
                      textScaler: TextScaler.noScaling,
                      style: F.s(22, family: F.brush, c: k <= at ? th.acc : p.soft, h: 1),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      k < names.length ? names[k] : '',
                      style: F.s(15.5, w: k == at ? FontWeight.w800 : FontWeight.w600, c: p.fg),
                    ),
                  ),
                  if (k < at)
                    Text(t.lsStepDone, style: F.s(13, c: p.soft))
                  else if (k == at)
                    Text(t.lsStepNow, style: F.s(13, w: FontWeight.w700, c: th.acc)),
                ],
              ),
            ),
          ),
      ],
    );
  });
}

/// the shape of a step while it loads (no spinner)
class _Skeleton extends StatelessWidget {
  const _Skeleton();
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    Widget bar(double w, double h) => Container(
      width: w,
      height: h,
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(color: p.fgA(.07), borderRadius: BorderRadius.circular(12)),
    );
    return LayoutBuilder(
      builder: (c, box) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          bar(box.maxWidth * .6, 28),
          bar(box.maxWidth, 150),
          bar(box.maxWidth * .45, 18),
          bar(box.maxWidth, 18),
          bar(box.maxWidth * .8, 18),
          bar(box.maxWidth, 64),
        ],
      ),
    );
  }
}

/// a chapter with no lesson yet: say so, and offer the free practice (the old pillars, on the syllabus map)
class _Empty extends StatelessWidget {
  const _Empty();
  @override
  Widget build(BuildContext context) {
    final t = app.t;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Paper(child: Text(t.lsNoLesson, style: F.s(15, c: Th.of(context).p.fg, h: 1.45))),
        const SizedBox(height: 12),
        LMain(
          label: t.lsFree,
          onTap: () => app.go('syllabus'),
        ),
      ],
    );
  }
}
