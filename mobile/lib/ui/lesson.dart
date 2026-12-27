/// The guided lesson's screen (route `lesson`; app/lesson.dart): one chapter in nine steps 景 识 仿 法 演 写 用 验 结,
/// one screen each with one main button, opened where it was left; or the revisit 回 (scene, role, reply, a quiz of
/// five, the seal). Which chapter: `LessonNav` (set before `app.go('lesson')`).
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/voice_pack.dart';
import '../app/chapter_quiz.dart';
import '../app/dikte.dart' show Dikte;
import '../app/lesson.dart';
import '../app/me.dart';
import '../app/shadow.dart' show ShadowBook;
import '../app/native.dart';
import '../app/syllabus.dart';
import '../data/words.dart';
import 'calm_kit.dart' show CalmList, CalmRow, HeadScroll, SkySay;
import 'focus.dart';
import 'live.dart' show askLeave;
import 'glass.dart';
import 'icons.dart';
import 'kit.dart' show FillBar, Paper, RoundBtn;
import 'lesson/close_step.dart';
import 'lesson/common.dart' show LMain, LessonPic, StepHead, lessonCanHear, lessonCanShowItem, lessonCanTalk, lessonSmall, lessonStopAudio;
import 'lesson/pattern_step.dart';
import 'lesson/quiz_step.dart';
import 'lesson/reply_step.dart';
import 'lesson/role_step.dart';
import 'lesson/scene_step.dart';
import 'lesson/shadow_step.dart';
import 'lesson/stage_flow.dart';
import 'lesson/use_step.dart';
import 'lesson/words_step.dart';
import 'motion.dart' show Enter, stepAxis, stepAxisIn, stepAxisOut, topStack;
import 'sheet.dart' show SheetBody, openSheet;
import 'theme.dart';

/// the revisit's steps, as steps of the lesson
const revisitSteps = [LStep.scene, LStep.role, LStep.reply, LStep.quiz, LStep.close];

/// a fixed quiz (screenshots and tests)
int? lessonQuizSeed;

/// tests only: the nine steps of v2.0.6 in place of the stages (the steps the revisit still uses are tested this way)
bool lessonNineSteps = false;

/// the chapter of [id] at its level (null when there is none)
SyllabusChapter? lessonChapter(App a, String id) {
  // a BCT module (plan v10): read as a chapter, its words keep their own progress
  if (isBctLesson(id)) {
    final mod = bctModuleOf(a, id);
    return mod == null ? null : bctLessonChapter(mod);
  }
  final m = RegExp(r'^h(\d)-').firstMatch(id);
  if (m == null) return null;
  return SyllabusEngine.chaptersFor(a, int.parse(m.group(1)!)).where((c) => c.id == id).firstOrNull;
}

/// loads what a lesson needs (dialogues, grammar, the blocks) and builds it
Future<Lesson?> loadLesson(App a, String chapterId, {bool revisit = false}) async {
  await Future.wait([
    a.ensureDailyTalk(),
    a.ensureGram(),
    LessonBook.ensure(a.bundle, fill: Me.filler(a).fillTree, names: LessonLex.of(a).lettersFor),
    if (isBctLesson(chapterId)) a.ensureBct(),
    // the short lines the 写 dictation takes
    Dikte.load(a.bundle),
    // the chapter's Latihan bicara lines, which its review round may hold (plan v10.4)
    ShadowBook.ensure(a.bundle),
    // which lines have a recording: they are heard also on a phone without a Mandarin voice
    VoicePack.instance.prepare(),
  ]);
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

  /// a review round (回 Ulang) of the chapter's questions from the review queue
  bool get reviewing => LessonNav.review;

  /// the round's questions, taken once when the lesson loads
  List<(String, QItem, Lesson)> round = const [];

  /// plan v10: a first lesson goes by stages; the revisit keeps its five steps (it grants the 好 seal)
  bool get staged => !revisit && !reviewing && !lessonNineSteps;

  /// the revisit (24 Dec 2026, redrawn like the lesson): its opening, the role, one quiz, the end with the seal
  int rv = 0;
  ChapterQuiz? rvQuiz;
  bool get returning => revisit && !lessonNineSteps;

  Widget _revisitBody(Lesson x, double room) {
    final t = app.t, m = app.mapc;
    final turns = RoleStep.turnsOf(x);
    final q = rvQuiz ??= ChapterQuiz.build(app, x, seed: lessonQuizSeed, canHear: lessonCanHear());
    final n = q.items.length;
    void on() {
      setState(() => rv++);
      _toTopAfterExit();
    }

    switch (rv) {
      case 0:
        final top = <Widget>[
          SkySay(t.lsBackTo(x.ch.titleOf(app.lang)), sub: m.rvSub(math.max(2, ((turns * 40 + n * 20) / 60).round()))),
          CalmList([
            LessonPic(sceneId: x.sceneId, place: x.place, height: lessonSmall(context) ? 110 : 150, radius: 0),
            CalmRow(han: '演', title: m.rvRole, sub: m.rvRoleD(turns)),
            CalmRow(han: '问', title: m.rvQuiz, sub: m.rvQuizD(n)),
          ]),
          const SizedBox(height: 12),
          CalmList([CalmRow(han: '好', title: m.rvSeal, sub: m.rvSealD(LessonMarks.sealQuiz, LessonMarks.sealSpeak))]),
        ];
        final low = <Widget>[LMain(label: m.rvGo, onTap: on)];
        return room < 300
            ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [...top, const SizedBox(height: 12), ...low])
            : RestPage(room: room, top: top, low: low);
      case 1:
        return RoleStep(l: x, onNext: on, room: room, view: _view, after: n);
      case 2:
        return StageScreen(
          key: const ValueKey('revisit'),
          l: x,
          s: LStage.paham,
          index: 0,
          count: 1,
          given: q,
          before: turns,
          room: room,
          view: _view,
          onPassed: (_) {},
          onGiven: (q) {
            quizPct = q.score;
            missed = q.missed;
            parts = q.byPart;
            sealed = LessonMarks.revisitDone(app, x.ch, quizPct: quizPct, speakAvg: x.evidence.speakAvg, patternId: x.pattern?.id);
            if (sealed == true) _askReview();
          },
          onNext: () {
            _view.value = const StageView(slim: true);
            on();
          },
        );
      default:
        return CloseStep(l: x, room: room, quizPct: quizPct, missed: missed, sealed: sealed, parts: parts);
    }
  }
  List<LStep> get steps => revisit ? revisitSteps : LStep.values;

  /// the quiz per part, for the close (lost when the lesson is reopened at the close)
  List<(int, int)>? parts;

  // ---- plan v10: the lesson in locked stages (not the revisit, which keeps its five steps and grants the seal)

  /// the stages this lesson has, and the place among them (stages.length = the close)
  List<LStage> stages = const [];
  int si = 0;

  /// the stages passed (LessonMark.passed), the role-play bonus open, a finished lesson played again
  int passedBits = 0;
  bool bonus = false, replay = false;

  /// stages already tried in this session (the words are graded on the first try only)
  final tried = <LStage>{};

  /// what the stages passed in this session came to (for the close)
  final outcomes = <LStage, StageOutcome>{};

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
          if (x != null && reviewing) _openRound(x);
          if (x != null && staged) _openStages(x);
          if (x != null && !revisit && !staged && !reviewing) {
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

  /// a review round: the longest waiting questions of every chapter (HSK or BCT, as the one it opened on)
  void _openRound(Lesson x) {
    round = ReviewQueue.round(app, (id) {
      if (id == x.ch.id) return x;
      final ch = lessonChapter(app, id);
      return ch == null ? null : LessonBuilder.build(app, ch, book: LessonBook.cur);
    }, talk: lessonCanTalk(), hear: lessonCanHear(), canShow: lessonCanShowItem, bct: x.isBct);
    rounds++;
  }

  /// rounds opened in a row (each is a page of its own)
  int rounds = 0;

  /// the lesson's stages and where it opens: the first stage not passed (half-done chapters of the nine steps come
  /// in through LessonMarks.stagesFromStep), or the first one when the lesson is played again
  void _openStages(Lesson x) {
    stages = ChapterQuiz.present(app, x);
    passedBits = LessonMarks.passedStages(app, x.ch.id);
    replay = LessonMarks.finished(app, x.ch.id);
    quizPct = LessonMarks.of(app, x.ch.id)?.q ?? 0;
    si = replay ? 0 : _firstOpen();
    if (si >= stages.length && !replay) _finishStages(x);
  }

  bool _isPassed(LStage s) => passedBits & (1 << s.index) != 0;

  /// the first stage not passed yet (stages.length when all are)
  int _firstOpen() {
    final k = stages.indexWhere((s) => !_isPassed(s));
    return k < 0 ? stages.length : k;
  }

  /// the stages passed in a row from the start, absent ones counted (moves the old step on for older versions)
  int _inRow() {
    var n = 0;
    for (final s in LStage.values) {
      if (stages.contains(s) && !_isPassed(s)) break;
      n++;
    }
    return n;
  }

  void _stagePassed(Lesson x, StageOutcome o) {
    passedBits |= 1 << o.s.index;
    outcomes[o.s] = o;
    LessonMarks.stagePassed(app, x.ch.id, o.s.index, inRow: _inRow());
  }

  void _stageNext(Lesson x) {
    final n = replay ? si + 1 : math.max(si + 1, _firstOpen());
    if (n >= stages.length) _finishStages(x);
    setState(() => si = math.min(n, stages.length));
    _toTopAfterExit();
  }

  /// every stage passed: the lesson is finished (its mark, the revisit in three days). The score is what the marked
  /// stages passed with in this session; stages passed in an earlier session passed with 80 % or more.
  void _finishStages(Lesson x) {
    var r = 0, n = 0, sp = 0;
    final ps = List.filled(ChapterQuiz.parts, (0, 0));
    final miss = <Word>[];
    for (final o in outcomes.values) {
      r += o.right;
      n += o.asked;
      if (o.s == LStage.tiru) sp = o.speak;
      for (var k = 0; k < o.parts.length && k < ps.length; k++) {
        ps[k] = (ps[k].$1 + o.parts[k].$1, ps[k].$2 + o.parts[k].$2);
      }
      miss.addAll(o.missed.where((w) => !miss.contains(w)));
    }
    quizPct = n == 0 ? math.max(quizPct, LessonMarks.sealQuiz) : (r * 100 / n).round();
    parts = n == 0 ? null : ps;
    missed = miss;
    LessonMarks.finish(app, x.ch.id, quizPct: quizPct, speakAvg: sp > 0 ? sp : x.evidence.speakAvg);
  }

  /// a passed stage opened again from the path
  void _openStage(LStage s) {
    final k = stages.indexOf(s);
    if (k < 0) return;
    setState(() {
      si = k;
      bonus = false;
    });
    _toTopAfterExit();
  }

  /// what the open stage shows in the head
  final _view = ValueNotifier<StageView>(const StageView(slim: true));

  /// leaving a stage on its way asks first (its answers are not kept)
  bool _back() {
    final v = _view.value;
    if (_leave || !v.slim || v.left <= 0) return false;
    askLeave(context, v.left, () {
      if (!mounted) return;
      _leave = true;
      backFrom(context);
    });
    return true;
  }

  bool _leave = false;

  Widget _stageBody(Lesson x, double room) {
    if (bonus) return RoleStep(l: x, onNext: () => setState(() => bonus = false));
    if (si >= stages.length) {
      return CloseStep(
        l: x,
        room: room,
        quizPct: quizPct,
        missed: missed,
        parts: parts,
        onBonus: x.dialogue.any((d) => d.learner) ? () => setState(() => bonus = true) : null,
        onNextChapter: switch (_nextChapter) {
          final n? => () => _openNext(n),
          null => null,
        },
      );
    }
    final s = stages[si];
    final first = tried.add(s);
    return StageScreen(
      key: ValueKey('stage-${x.ch.id}-${s.name}'),
      l: x,
      s: s,
      index: si,
      count: stages.length,
      grade: first,
      last: !replay && stages.skip(si + 1).every(_isPassed) || si == stages.length - 1,
      seed: lessonQuizSeed,
      room: room,
      view: _view,
      onPassed: (o) => _stagePassed(x, o),
      onNext: () => _stageNext(x),
    );
  }

  /// 回 Ulang: the due questions in one round; nothing due (done elsewhere meanwhile) says so
  Widget _reviewBody(Lesson x, double room) {
    final t = app.t;
    if (round.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StepHead('回', t.lsReview, sub: x.ch.titleOf(app.lang)),
          Text(t.lsReviewNone, style: F.s(15.5, c: Th.of(context).p.fg, h: 1.45)),
          const SizedBox(height: 14),
          LMain(label: t.lsReviewDone, onTap: () => backFrom(context)),
        ],
      );
    }
    return StageScreen(
      key: ValueKey('review-$rounds'),
      l: x,
      s: LStage.paham,
      index: 0,
      count: 1,
      review: round,
      seed: lessonQuizSeed,
      room: room,
      view: _view,
      onPassed: (_) {},
      onNext: () => backFrom(context),
      // more waiting: another round from its end, never an endless one by itself
      onMore: () => setState(() => _openRound(x)),
      moreLeft: () => ReviewQueue.dueCount(app, talk: lessonCanTalk(), hear: lessonCanHear(), canShow: lessonCanShowItem, bct: x.isBct),
    );
  }

  /// where the path goes on after this chapter: the open one of its level (null when none is left); on a level below
  /// the learner's own, the next chapter whose lesson was not played yet
  SyllabusChapter? get _nextChapter {
    final x = l;
    if (x == null || revisit) return null;
    final id = x.ch.id;
    if (x.isBct) {
      final m = SyllabusEngine.bctProgressFor(app, id[1]).where((m) => m.state == ChapterState.active && m.mod.id != id).firstOrNull;
      return m == null ? null : bctLessonChapter(m.mod);
    }
    final all = SyllabusEngine.progressFor(app, x.ch.level);
    final open = all.where((c) => c.state == ChapterState.active && c.ch.id != id).firstOrNull;
    if (open != null) return open.ch;
    return all
        .skipWhile((c) => c.ch.id != id)
        .skip(1)
        .where((c) => c.state == ChapterState.credited && !LessonMarks.finished(app, c.ch.id))
        .firstOrNull
        ?.ch;
  }

  /// "Bab berikutnya": the next chapter's lesson in this same screen
  void _openNext(SyllabusChapter ch) {
    LessonNav.chapterId = ch.id;
    LessonNav.revisit = false;
    LessonNav.review = false;
    setState(() {
      l = null;
      loading = true;
      at = 0;
      quizPct = 0;
      missed = const [];
      parts = null;
      sealed = null;
      stages = const [];
      si = 0;
      passedBits = 0;
      bonus = false;
      replay = false;
      tried.clear();
      outcomes.clear();
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
    _load();
  }

  @override
  void dispose() {
    lessonStopAudio();
    if (app.backHook == _back) app.backHook = null;
    _view.dispose();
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

  Widget _step(Lesson x, double room) => switch (steps[at]) {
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
      room: room,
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
    if (app.screen == 'lesson') app.backHook = _back;
    Widget page(double room) => loading
        ? const _Skeleton()
        : x == null
        ? const _Empty()
        // 你's profile no longer stands in front of the first lesson: until it is set, the lines use the default
        // (Me.filler). It is set from the Chapter Map (Josh, Dec 2026, UI/UX audit).
        : reviewing
        ? _reviewBody(x, room)
        : staged
        ? _stageBody(x, room)
        : returning
        ? _revisitBody(x, room)
        : _step(x, room);
    final onStage = x != null && (reviewing ? round.isNotEmpty : returning ? rv < 3 : staged && si < stages.length && !bonus);
    final ended = x != null && !reviewing && (staged ? si >= stages.length && !bonus : returning ? rv >= 3 : steps[at] == LStep.close);
    return ValueListenableBuilder<StageView>(
      valueListenable: _view,
      builder: (context, v, _) {
        // a stage on its way: ✕, the steps as a line and the count; the page belongs to the question (mock p1)
        final stage = v.slim && onStage;
        // the chapter's end has only its way back; its own words are the title (mock a1)
        final slim = stage || ended;
        final low = pad.bottom + (slim ? 16 : 40);
        return Column(
          children: [
            ended
                ? Padding(
                    padding: EdgeInsets.fromLTRB(hp, pad.top + 10, hp, 0),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: RoundBtn(icon: I.back, onTap: () => backFrom(context), label: '${t.back}, $title'),
                    ),
                  )
                : stage
                ? Padding(
                    padding: EdgeInsets.fromLTRB(hp, pad.top + 10, hp, 0),
                    child: StageHead(
                      view: v,
                      stages: reviewing || returning ? const [] : stages,
                      passed: passedBits,
                      at: si,
                      title: title,
                      onClose: () {
                        if (!_back()) backFrom(context);
                      },
                      onOpen: _openStage,
                    ),
                  )
                : const SizedBox.shrink(),
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) => Stack(
                  children: [
                    HeadScroll(
                      controller: _scroll,
                      padding: EdgeInsets.fromLTRB(hp, slim ? 8 : pad.top + 10, hp, low),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // round 2 (Josh, Dec 2026): the chapter's title alone in the capsule; the steps are a line of
                          // segments with the step's seal and name under it (nine brush boxes read as faded buttons)
                          slim ? const SizedBox.shrink() : Capsule(title: title, onBack: () => backFrom(context)),
                          if (x == null || reviewing || slim)
                            const SizedBox.shrink()
                          else if (!staged && !returning)
                            StepBar(seals: seals, names: stepNames([for (final n in t.lsSteps) '$n'], revisit), at: at),
                          // round 2 (P6): the steps move on the forward axis: the old one leaves left, then the page goes
                          // to the top and the new one comes in from the right (no cut, no jump that can be seen)
                          AnimatedSwitcher(
                            duration: stepAxisIn(context),
                            reverseDuration: stepAxisOut(context),
                            layoutBuilder: topStack,
                            transitionBuilder: stepAxis(),
                            child: KeyedSubtree(
                              key: ValueKey(staged ? 'sg$si$bonus$loading' : 'st$at-$rv$loading'),
                              child: page(slim ? math.max(0, box.maxHeight - 8 - low) : 0),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!slim) FloatTitle(controller: _scroll, title: title),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// the head of a stage on its way: ✕, a segment per step (this one fills as its questions go), where the question
/// stands; a tap on the line names the steps and opens a passed one again
class StageHead extends StatelessWidget {
  final StageView view;
  final List<LStage> stages;
  final int passed, at;
  final String title;
  final VoidCallback onClose;
  final void Function(LStage s) onOpen;
  const StageHead({
    super.key,
    required this.view,
    required this.stages,
    required this.passed,
    required this.at,
    required this.title,
    required this.onClose,
    required this.onOpen,
  });

  String _nameOf(LStage s) => s.index < app.t.lsSt.length ? '${app.t.lsSt[s.index]}' : '';
  bool _done(int k) => passed & (1 << stages[k].index) != 0;

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final pk = skyInkOf(context);
    final t = app.t;
    final n = math.max(1, stages.length);
    final name = stages.isEmpty ? t.lsReview : '${t.lsStepOf(at + 1, n)}, ${_nameOf(stages[at])}';
    final line = Row(
      children: [
        for (var k = 0; k < n; k++) ...[
          if (k > 0) const SizedBox(width: 6),
          Expanded(
            child: FillBar(
              value: k == at || stages.isEmpty ? view.part : (_done(k) || k < at ? 1 : 0),
              color: p.dark || pk.fg == p.fg ? p.sky.primary : pk.fg,
              track: pk.fg.withValues(alpha: .2),
            ),
          ),
        ],
      ],
    );
    return SkyZone(
      child: Compact(
        child: Row(
          children: [
            RoundBtn(icon: I.close, onTap: onClose, label: '${t.back}, $title'),
            const SizedBox(width: 10),
            Expanded(
              child: Press(
                onTap: stages.isEmpty ? null : () => _steps(context),
                label: name,
                child: SizedBox(height: 48, child: Center(child: line)),
              ),
            ),
            if (view.n > 0) ...[
              const SizedBox(width: 12),
              Semantics(
                label: t.qN(view.i, view.n),
                excludeSemantics: true,
                child: Text('${view.i}/${view.n}', style: F.s(16, w: FontWeight.w800, c: pk.fg, feat: F.tab)),
              ),
            ],
            const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }

  void _steps(BuildContext context) => openSheet(context, name: 'steps', (c) {
    final th = Th.of(c);
    final p = th.p;
    final t = app.t;
    return SheetBody(
      title: app.dna.stepsT,
      children: [
        for (final (k, s) in stages.indexed)
          Press(
            onTap: _done(k) && k != at
                ? () {
                    Navigator.of(c).pop();
                    onOpen(s);
                  }
                : null,
            label: '${_nameOf(s)}, ${k == at ? t.lsStNow : (_done(k) ? t.lsStPassed : t.lsStLocked)}',
            child: SizedBox(
              height: 56,
              child: Row(
                children: [
                  SizedBox(
                    width: 40,
                    child: Text(
                      stageSeals[s.index],
                      textScaler: TextScaler.noScaling,
                      style: F.s(25, family: F.brush, c: _done(k) || k == at ? th.acc : p.soft, h: 1),
                    ),
                  ),
                  Expanded(child: Text(_nameOf(s), style: F.s(17, w: k == at ? FontWeight.w800 : FontWeight.w600, c: p.fg))),
                  if (k == at)
                    Text(t.lsStNow, style: F.s(14, w: FontWeight.w700, c: th.acc))
                  else if (_done(k))
                    Icon2(I.check, size: 18, color: p.good, width: 2.8)
                  else
                    Icon2(I.lock, size: 17, color: p.soft),
                ],
              ),
            ),
          ),
      ],
    );
  });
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
    // written on the painting: its own ink (a dark sky over a light page hid the names on the jade themes)
    final p = skyInkOf(context);
    final acc = p.fg == th.p.fg ? th.acc : p.fg;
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
                            color: k == at ? acc : (k < at ? acc.withValues(alpha: .5) : p.fgA(.14)),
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
                      child: Text(seals[at], textScaler: TextScaler.noScaling, style: F.s(20, family: F.brush, c: acc, h: 1)),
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
