/// The chapter lesson in locked stages (plan v10, Josh Dec 2026; mockup v10): 识 Kenal kata · 听 Dengar · 法 Pola ·
/// 懂 Paham · 仿 Tiru · 写 Rangkai. Each stage opens with what it is and what passes it, over the chapter's scene; then
/// its questions one at a time with the right answer at once and the explanation kept for the end; then the result.
/// 80 % passes (听 is not marked, 仿 wants every line at 60+); a stage not passed is done again from its start. The
/// words are graded (FSRS) on the stage's first try of the session only; a try again only checks.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/app.dart';
import '../../app/chapter_quiz.dart';
import '../../app/haptics.dart';
import '../../app/lesson.dart';
import '../../data/words.dart';
import '../glass.dart';
import '../icons.dart';
import '../kit.dart' show ResultRing;
import '../theme.dart';
import '../word_ui.dart' show SpeakArea, SpokenText, speakScore;
import 'common.dart';
import 'pattern_step.dart' show KeyLine;
import 'shadow_step.dart' show lessonLooked;

/// how often one line of 仿 can be said before moving on (the best try counts; only the first is graded)
const tiruTries = 3;

/// how many lines of the dialogue the 法 card shows as its examples
const polaCasesMost = 2;

/// what one stage came to: right of asked on its passing try, the words missed on its first try, its parts
class StageOutcome {
  final LStage s;
  final int right, asked;

  /// 仿: the mean of the lines' best scores (0 otherwise)
  final int speak;
  final List<Word> missed;
  final List<(int, int)> parts;
  const StageOutcome(this.s, this.right, this.asked, {this.speak = 0, this.missed = const [], this.parts = const []});
}

/// the stages as a row of seals joined by a line: passed (filled), this one (ringed), locked (ink, a lock); a tap
/// on a passed one opens it again
class StagePath extends StatelessWidget {
  final List<LStage> stages;

  /// LessonMark.passed: one bit per LStage
  final int passed;

  /// the stage open now (null at the close)
  final LStage? now;
  final void Function(LStage s)? onTap;
  const StagePath({super.key, required this.stages, required this.passed, this.now, this.onTap});

  bool _done(LStage s) => passed & (1 << s.index) != 0;

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    // the names stand straight on the painting: its own ink
    final pk = p.skyInk();
    final t = app.t;
    final n = stages.length;
    return Padding(
      padding: const EdgeInsets.only(top: 2, bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var k = 0; k < n; k++)
            Expanded(
              child: Builder(
                builder: (c) {
                  final s = stages[k];
                  final done = _done(s), here = s == now;
                  final name = s.index < t.lsSt.length ? '${t.lsSt[s.index]}' : '';
                  final state = here ? t.lsStNow : (done ? t.lsStPassed : t.lsStLocked);
                  final fill = done && !here ? th.acc : Colors.transparent;
                  final ink = done && !here ? p.onAcc : (here ? th.acc : p.soft);
                  final node = Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: fill,
                      shape: BoxShape.circle,
                      border: Border.all(color: here || done ? th.acc : p.fgA(.22), width: here ? 2.5 : 1.5),
                    ),
                    child: !done && !here
                        ? Icon2(I.lock, size: 16, color: p.soft)
                        : Text(stageSeals[s.index], textScaler: TextScaler.noScaling, style: F.s(19, family: F.brush, c: ink, h: 1)),
                  );
                  return Semantics(
                    button: done && onTap != null,
                    label: '${t.lsStepOf(k + 1, n)}: $name, $state',
                    excludeSemantics: true,
                    onTap: done && onTap != null ? () => onTap!(s) : null,
                    child: Press(
                      onTap: done && onTap != null ? () => onTap!(s) : null,
                      label: name,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: lessonTap),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                Expanded(child: Container(height: 2, color: k == 0 ? Colors.transparent : p.fgA(.14))),
                                node,
                                Expanded(child: Container(height: 2, color: k == n - 1 ? Colors.transparent : p.fgA(.14))),
                              ],
                            ),
                            const SizedBox(height: 4),
                            _StageName(
                              name,
                              style: F.s(12, w: here ? FontWeight.w800 : FontWeight.w600, c: here ? pk.fg : pk.soft, h: 1.2),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

/// where a stage stands: its opening, the 法 card, the questions, the listening, the result
enum StagePhase { intro, card, run, listen, result }

/// a stage's name under its seal: two lines at most, never broken inside a word (a word too long for the column,
/// such as "Understand", is set smaller instead)
class _StageName extends StatelessWidget {
  final String name;
  final TextStyle style;
  const _StageName(this.name, {required this.style});
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (c, box) {
      final scaler = MediaQuery.textScalerOf(c);
      double width(String w) =>
          (TextPainter(text: TextSpan(text: w, style: style), textDirection: TextDirection.ltr, textScaler: scaler)
                ..layout())
              .width;
      final longest = name.split(' ').fold<double>(0, (m, w) => math.max(m, width(w)));
      final text = Text(name, maxLines: 2, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis, style: style);
      if (longest <= box.maxWidth - 2) return text;
      return FittedBox(fit: BoxFit.scaleDown, child: Text(name.replaceAll(' ', '\n'), textAlign: TextAlign.center, style: style));
    },
  );
}

/// one stage: its opening, (法: the pattern card), its questions or the listening, its result
class StageScreen extends StatefulWidget {
  final Lesson l;
  final LStage s;

  /// its place among the lesson's stages (from 0) and how many there are
  final int index, count;

  /// grade the words on the first try (the stage's first try in this session)
  final bool grade;

  /// the stage passed (called once per pass, before its result shows)
  final void Function(StageOutcome o) onPassed;

  /// on from the result (or the end of the listening)
  final VoidCallback onNext;

  /// the last stage: its result goes on to the chapter's end
  final bool last;

  /// a fixed order (screenshots and tests)
  final int? seed;
  const StageScreen({
    super.key,
    required this.l,
    required this.s,
    required this.index,
    required this.count,
    required this.onPassed,
    required this.onNext,
    this.grade = true,
    this.last = false,
    this.seed,
  });
  @override
  State<StageScreen> createState() => StageScreenState();
}

class StageScreenState extends State<StageScreen> {
  StagePhase phase = StagePhase.intro;
  int tries = 0;
  late ChapterQuiz quiz;
  int i = 0;

  /// this question's answer once given
  bool? ok;
  int picked = -1;
  String text = '';

  /// what was answered, per question (for the explanations)
  final answered = <int, String>{};

  /// 仿: best score and tries per line
  final best = <int, int>{}, said = <int, int>{};

  /// 听: lines shown so far
  int shown = 1;

  /// the aids (plan v10.1): what was opened, per line or question (听 lines are keyed from [dengarKey]), the lines
  /// that were played, and the marked questions where a costing aid was opened (they are not passed)
  final shownPy = <int>{}, shownTr = <int>{}, heard = <int>{}, helped = <int>{};
  static const dengarKey = 1000;

  /// the first try's missed words and parts (what the close shows)
  List<Word> firstMissed = const [];
  List<(int, int)> firstParts = const [];

  Lesson get l => widget.l;
  bool get bct => l.isBct;
  Aid get pyAid => pinyinAid(l.ch.level, bct: bct);
  Aid get trAid => meaningAid(l.ch.level, bct: bct);
  LStage get s => widget.s;
  /// taken once: the host's flag can change while this stage is open
  late final bool gradeFirst = widget.grade;
  bool get grading => gradeFirst && tries == 0;
  QItem get q => quiz.items[i];
  int get need => ChapterQuiz.needOf(s, quiz.items.length);

  @override
  void initState() {
    super.initState();
    gradeFirst;
    _build();
  }

  void _build() {
    final seed = widget.seed == null ? null : widget.seed! + tries;
    quiz = ChapterQuiz.stage(app, l, s, seed: seed, canHear: lessonCanHear());
  }

  void _start() {
    LessonMarks.stageTry(app, l.ch.id, s.index);
    setState(() {
      if (s == LStage.dengar) {
        phase = StagePhase.listen;
        shown = 1;
      } else if (s == LStage.pola && phase == StagePhase.intro && l.pattern != null) {
        phase = StagePhase.card;
      } else {
        phase = StagePhase.run;
      }
    });
    if (phase == StagePhase.listen) _playLine(0);
    if (phase == StagePhase.run) _play();
  }

  void _toRun() {
    setState(() => phase = StagePhase.run);
    _play();
  }

  DLine? _lineOf(String zh) => l.dialogue.where((d) => d.zh == zh).firstOrNull;

  void _playLine(int k) {
    if (k >= l.dialogue.length) return;
    heard.add(dengarKey + k);
    if (!lessonCanHear()) return;
    final d = l.dialogue[k];
    lessonSay(d.zh, py: d.py, talkId: d.talkId, turn: d.turn, part: d.part);
  }

  void _play() {
    if (!mounted || phase != StagePhase.run || i >= quiz.items.length || !lessonCanHear()) return;
    if (q.kind == QKind.listen) lessonSay(q.say);
    if (q.kind == QKind.shadow) {
      heard.add(i);
      final d = _lineOf(q.ask);
      d == null ? lessonSay(q.ask, py: q.sub) : lessonSay(d.zh, py: d.py, talkId: d.talkId, turn: d.turn, part: d.part);
    }
  }

  /// a question answered (or skipped: [skip]); graded only on the first try of the session
  void _answer({int pick = -1, String s = '', bool spoken = false, bool skip = false}) {
    final bool r;
    if (skip) {
      r = false;
      quiz.first[i] = false;
    } else if (grading) {
      r = quiz.answer(i, pick: pick, text: s, spoken: spoken);
    } else {
      r = quiz.isRight(q, pick: pick, text: s);
      quiz.first[i] = r;
    }
    r ? Hx.ok() : Hx.no();
    // a marked question where a costing aid was opened is not passed (its words are graded as answered)
    if (helped.contains(i)) quiz.first[i] = false;
    answered[i] = skip ? '' : (pick >= 0 && pick < q.opts.length ? q.opts[pick] : s);
    setState(() {
      ok = r;
      picked = pick;
      text = s;
    });
  }

  /// a line of 仿 said: the first heard try grades its words (on the first try of the stage); the best one counts
  void _said(int score) {
    final n = (said[i] ?? 0) + 1;
    said[i] = n;
    if (n == 1) {
      if (grading) LessonGrader(app).shadow(l.wordsIn(q.ask), score);
      l.evidence.speak.add(score);
    }
    best[i] = math.max(best[i] ?? 0, score);
    setState(() {});
  }

  void _lineDone({bool followed = false}) {
    final b = followed ? 100 : (best[i] ?? 0);
    best[i] = math.max(best[i] ?? 0, b);
    quiz.first[i] = b >= ChapterQuiz.shadowPass && !helped.contains(i);
    answered[i] = followed ? '' : '${best[i] ?? 0}';
    _next();
  }

  void _next() {
    if (i + 1 >= quiz.items.length) {
      _finish();
      return;
    }
    setState(() {
      i++;
      ok = null;
      picked = -1;
      text = '';
    });
    _play();
  }

  int get right => quiz.first.values.where((v) => v).length;
  bool get passed => right >= need;

  void _finish() {
    if (tries == 0) {
      firstMissed = quiz.missed;
      firstParts = quiz.byPart;
    }
    if (passed) widget.onPassed(_outcome());
    setState(() => phase = StagePhase.result);
  }

  StageOutcome _outcome() {
    final sp = s == LStage.tiru && best.isNotEmpty ? (best.values.reduce((a, b) => a + b) / best.length).round() : 0;
    return StageOutcome(s, right, quiz.items.length, speak: sp, missed: firstMissed, parts: firstParts);
  }

  void _retry() {
    tries++;
    _build();
    setState(() {
      i = 0;
      ok = null;
      picked = -1;
      text = '';
      answered.clear();
      best.clear();
      said.clear();
      shownPy.clear();
      shownTr.clear();
      heard.clear();
      helped.clear();
      phase = StagePhase.run;
    });
    LessonMarks.stageTry(app, l.ch.id, s.index);
    _play();
  }

  void _listenNext() {
    if (shown >= l.dialogue.length) {
      widget.onPassed(StageOutcome(s, 0, 0));
      widget.onNext();
      return;
    }
    setState(() => shown++);
    _playLine(shown - 1);
  }

  @override
  Widget build(BuildContext context) => switch (phase) {
    StagePhase.intro => _intro(context),
    StagePhase.card => _card(context),
    StagePhase.listen => _listen(context),
    StagePhase.run => _run(context),
    StagePhase.result => _result(context),
  };

  String get _name => s.index < app.t.lsSt.length ? '${app.t.lsSt[s.index]}' : '';

  Widget _head(BuildContext context, {String? sub}) =>
      StepHead(stageSeals[s.index], _name, sub: sub ?? app.t.lsStepOf(widget.index + 1, widget.count));

  // ---------------------------------------------------------------- the aids (plan v10.1)

  bool _visible(Aid a, Set<int> opened, int key) => switch (a) {
    Aid.always => true,
    Aid.afterHeard => heard.contains(key) || !lessonCanHear(),
    Aid.tapFree || Aid.tapHelp => opened.contains(key),
    Aid.none => false,
  };

  /// opens an aid; in a marked question a costing one marks it helped
  void _open(Set<int> opened, int key, Aid a, {int? item}) {
    setState(() {
      opened.add(key);
      if (item != null && aidCosts(a, marked: true)) helped.add(item);
    });
  }

  /// the buttons that open the pinyin and the meaning behind a tap (nothing when there is nothing to open)
  Widget? _reveal(BuildContext context, int key, {required bool hasPy, required bool hasTr, int? item}) {
    final th = Th.of(context);
    final t = app.t;
    Widget btn(String label, VoidCallback onTap) => TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        minimumSize: const Size(lessonTap, lessonTap),
        padding: const EdgeInsets.symmetric(horizontal: 8),
      ),
      child: Text(label, style: F.s(13.5, w: FontWeight.w700, c: th.acc)),
    );
    final tap = {Aid.tapFree, Aid.tapHelp};
    final py = hasPy && tap.contains(pyAid) && !shownPy.contains(key);
    final tr = hasTr && tap.contains(trAid) && !shownTr.contains(key);
    if (!py && !tr) return null;
    return Wrap(
      spacing: 4,
      children: [
        if (py) btn(t.lsAidPy, () => _open(shownPy, key, pyAid, item: item)),
        if (tr) btn(t.lsAidMean, () => _open(shownTr, key, trAid, item: item)),
      ],
    );
  }

  /// a line of the dialogue with the aids of this level; [item] = the marked line of 仿 it stands for
  Widget _line(BuildContext context, DLine d, int key, {int? item, VoidCallback? onPlay}) => Bubble(
    who: d.learner ? l.learner : l.talkWhoFor(d.talkId),
    zh: d.zh,
    py: d.py,
    tr: d.tr,
    mine: d.learner,
    showPy: _visible(pyAid, shownPy, key),
    showTr: _visible(trAid, shownTr, key),
    onPlay: onPlay,
    // a word looked up: free while listening; in a marked line it is help where help costs, and nothing to open
    // where the level has no meanings
    onWord: item == null
        ? (w) => lessonLooked(l, w)
        : switch (trAid) {
            Aid.none => null,
            Aid.tapHelp => (w) {
              lessonLooked(l, w);
              setState(() => helped.add(item));
            },
            _ => (w) => lessonLooked(l, w),
          },
    below: _reveal(context, key, hasPy: d.py.isNotEmpty, hasTr: d.tr.isNotEmpty, item: item),
  );

  /// the aid a question's second line is: the pinyin of a word (meaning questions), the meaning of a question
  /// (the story, a message); a missing character keeps its pinyin, which is the question's cue
  Aid? _subAid(QItem x) => switch (x.kind) {
    QKind.mean => pyAid,
    QKind.story || QKind.reply => trAid == Aid.afterHeard ? Aid.always : trAid,
    _ => null,
  };

  // ---------------------------------------------------------------- the stage's opening

  Widget _intro(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final (place, placeZh) = l.placeIn(app.lang);
    final what = s.index < t.lsStWhat.length ? '${t.lsStWhat[s.index]}' : '';
    final pass = switch (s) {
      LStage.dengar => t.lsPassListen,
      LStage.tiru => t.lsPassTiru,
      _ => t.lsPassNeed(need, quiz.items.length),
    };
    final first = l.dialogue.firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _head(context),
        Text(what, style: F.s(15.5, c: p.fg, h: 1.45)),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(padding: const EdgeInsets.only(top: 2, right: 8), child: Icon2(I.target, size: 18, color: th.acc)),
            Expanded(child: Text(pass, style: F.s(14.5, w: FontWeight.w700, c: p.fg, h: 1.4))),
          ],
        ),
        if (s != LStage.kata) ...[
          const SizedBox(height: 4),
          Text(
            '${t.lsAidLv[aidBand(l.ch.level, bct: bct)]}',
            style: F.s(13.5, c: p.soft, h: 1.4),
          ),
        ],
        const SizedBox(height: 14),
        // the chapter's scene on every stage: where we are, who is there, what happens
        LCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LessonPic(
                sceneId: l.sceneId,
                place: l.place,
                height: lessonSmall(context) ? 96 : 130,
                label: placeZh.isEmpty ? place : '$place · $placeZh',
              ),
              const SizedBox(height: 10),
              CastRow(l.cast),
              const SizedBox(height: 8),
              Text(l.narr.isNotEmpty ? l.narr : t.lsAt(place), style: F.s(14, c: p.fg, h: 1.45)),
              if (first != null && lessonCanHear())
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => lessonSay(first.zh, py: first.py, talkId: first.talkId, turn: first.turn, part: first.part),
                    style: TextButton.styleFrom(minimumSize: const Size(lessonTap, lessonTap)),
                    icon: Icon2(I.speaker, size: 18, color: th.acc),
                    label: Text(t.lsHearOpen, style: F.s(14, w: FontWeight.w700, c: th.acc)),
                  ),
                ),
            ],
          ),
        ),
        if (s == LStage.kata && l.newWords.isNotEmpty) ...[
          Text(t.lsNewWords, style: F.s(13.5, w: FontWeight.w700, c: p.soft)),
          const SizedBox(height: 6),
          LCard(
            child: Column(
              children: [
                for (final w in l.newWords.take(ChapterQuiz.kataMost * 2)) _WordRow(w: w),
              ],
            ),
          ),
        ],
        LMain(label: t.lsStStart, onTap: _start),
      ],
    );
  }

  // ---------------------------------------------------------------- 法: what the pattern is for, where it was said

  Widget _card(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final g = l.pattern!;
    final lang = app.lang;
    final cases = [
      if (l.patternLine != null) l.patternLine!,
      ...l.dialogue.where((d) => d != l.patternLine && g.fits(d.zh)),
    ].take(polaCasesMost).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _head(context, sub: g.title(lang)),
        LCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(g.formula, style: F.s(19, family: F.hz, w: FontWeight.w700, c: th.acc, h: 1.35)),
              const SizedBox(height: 10),
              Text(t.lsPolaUse, style: F.s(13, w: FontWeight.w700, c: p.soft)),
              const SizedBox(height: 2),
              Text(g.text(lang), style: F.s(14.5, c: p.fg, h: 1.45)),
              if (cases.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(t.lsPolaCases, style: F.s(13, w: FontWeight.w700, c: p.soft)),
                for (final d in cases) ...[
                  const SizedBox(height: 6),
                  KeyLine(d.zh, g, size: 19),
                  if (pyAid == Aid.always) Text(d.py, style: F.s(12.5, c: p.soft, h: 1.3)),
                  if (trAid != Aid.none) Text(d.tr, style: F.s(13.5, c: p.soft, h: 1.35)),
                ],
              ],
              if (l.trap case final trap?) ...[
                const SizedBox(height: 12),
                Text(t.lsPolaWatch, style: F.s(13, w: FontWeight.w700, c: p.bad)),
                const SizedBox(height: 4),
                Text(
                  trap.wrong,
                  style: F.s(18, family: F.hz, c: p.soft, h: 1.35).copyWith(decoration: TextDecoration.lineThrough),
                ),
                KeyLine(trap.right, g, size: 18),
                const SizedBox(height: 4),
                Text(trap.whyIn(lang), style: F.s(13.5, c: p.fg, h: 1.4)),
              ],
            ],
          ),
        ),
        LMain(label: t.lsPolaGo, onTap: _toRun),
      ],
    );
  }

  // ---------------------------------------------------------------- 听: the dialogue, one line at a time

  Widget _listen(BuildContext context) {
    final p = Th.of(context).p;
    final t = app.t;
    final all = shown >= l.dialogue.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _head(context, sub: t.lsLineOf(math.min(shown, l.dialogue.length), l.dialogue.length).split(' · ').first),
        if (!lessonCanHear())
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(t.lsNoVoice, style: F.s(13.5, c: p.soft, h: 1.4)),
          ),
        for (var k = 0; k < math.min(shown, l.dialogue.length); k++)
          SpringIn(
            key: ValueKey('ln$k'),
            child: _line(context, l.dialogue[k], dengarKey + k, onPlay: lessonCanHear() ? () => _playLine(k) : null),
          ),
        LMain(label: all ? t.lsListenDone : t.lsListenNext, onTap: _listenNext),
      ],
    );
  }

  // ---------------------------------------------------------------- the questions

  String _ask() {
    final t = app.t;
    return switch (q.kind) {
      QKind.listen => lessonCanHear() ? t.lsQListen : t.lsQRead,
      QKind.tone => t.lsQTone,
      QKind.char => t.lsQChar,
      QKind.word => t.lsQWord,
      QKind.mean => t.lsQMean,
      QKind.pattern => q.pieces.isNotEmpty ? t.lsQOrder : (q.ask.contains('＿') ? t.lsQPatKey : t.lsQPat),
      QKind.order => t.lsQOrder,
      QKind.story => t.lsQStory,
      QKind.reply => t.lsQReply,
      QKind.make => q.pieces.isNotEmpty ? t.lsQOrder : t.lsPatMake,
      QKind.shadow => t.lsShadowNow,
    };
  }

  /// the right answer of a question, as shown
  String rightOf(QItem x) => switch (x.kind) {
    QKind.shadow => x.ask,
    // a task with no model answer shows the words it wants
    QKind.reply => (x.task?.model.zh ?? '').isNotEmpty ? x.task!.model.zh : (x.task?.kw.join('、') ?? ''),
    QKind.make => x.pieces.isNotEmpty ? x.whole : (x.ok.firstOrNull ?? ''),
    _ when x.pieces.isNotEmpty => x.whole,
    _ => x.ans < x.opts.length ? x.opts[x.ans] : '',
  };

  Widget _run(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final n = quiz.items.length;
    final rights = quiz.first.values.where((v) => v).length;
    final wrongs = quiz.first.length - rights;
    final head = s == LStage.tiru ? t.lsLineOf(i + 1, n) : t.lsItemOf(i + 1, n, need);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _head(context, sub: tries > 0 ? t.lsRetry : null),
        Row(
          children: [
            Expanded(child: Text(head, style: F.s(13.5, w: FontWeight.w700, c: p.soft))),
            Semantics(
              label: '$rights ✓, $wrongs ✗',
              excludeSemantics: true,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon2(I.check, size: 15, color: p.good),
                  Text(' $rights   ', style: F.s(13.5, w: FontWeight.w800, c: p.soft)),
                  Icon2(I.close, size: 15, color: p.bad),
                  Text(' $wrongs', style: F.s(13.5, w: FontWeight.w800, c: p.soft)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (q.kind == QKind.shadow) _shadow(context) else ..._item(context),
      ],
    );
  }

  List<Widget> _item(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final hanziOpts = q.kind != QKind.mean && q.kind != QKind.tone;
    return [
      LCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(_ask(), style: F.s(15, w: FontWeight.w800, c: p.soft)),
            const SizedBox(height: 10),
            if (q.kind == QKind.listen && lessonCanHear())
              Center(
                child: Press(
                  onTap: () => lessonSay(q.say),
                  label: t.lsQListen,
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(color: p.sky.pc, shape: BoxShape.circle),
                    alignment: Alignment.center,
                    child: Icon2(I.speaker, size: 36, color: p.sky.onPc),
                  ),
                ),
              )
            else if (q.kind == QKind.reply)
              Bubble(
                who: q.task?.who ?? l.other,
                zh: q.ask,
                tr: q.sub,
                showPy: false,
                showTr: _subAid(q) == Aid.always || shownTr.contains(i),
              )
            else if (q.ask.isNotEmpty)
              Text(
                q.ask,
                textAlign: TextAlign.center,
                style: q.kind == QKind.word || q.kind == QKind.order || q.kind == QKind.make || q.pieces.isNotEmpty
                    ? F.s(18, w: FontWeight.w700, c: p.fg, h: 1.4)
                    : F.s(q.ask.length > 8 ? 21 : 34, family: F.hz, w: FontWeight.w600, c: p.fg, h: 1.35),
              ),
            ..._sub(context),
          ],
        ),
      ),
      if (!q.open)
        Choices(
          key: ValueKey('s$tries-$i'),
          opts: q.opts,
          ans: q.ans,
          picked: ok == null ? null : picked,
          hanzi: hanziOpts,
          onPick: (k) => _answer(pick: k),
        )
      else if (q.pieces.isNotEmpty)
        PiecesBox(
          key: ValueKey('s$tries-$i'),
          pieces: q.pieces,
          seed: i + 1 + tries,
          enabled: ok == null,
          onDone: (x) => _answer(s: x),
        )
      else if (ok == null)
        AnswerBox(
          key: ValueKey('s$tries-$i'),
          target: rightOf(q),
          hint: t.lsHint,
          talk: false,
          ask: q.ask.isEmpty
              ? null
              : AnswerAsk(q.ask, who: q.kind == QKind.reply ? (q.task?.who ?? l.other) : null, hanzi: q.kind == QKind.reply, sub: q.sub),
          onAnswer: (x, {spoken = false, score = 0}) => _answer(s: x, spoken: spoken),
        ),
      if (ok == null)
        Center(
          child: TextButton(
            onPressed: () => _answer(skip: true),
            style: TextButton.styleFrom(minimumSize: const Size(lessonTap * 2, lessonTap)),
            child: Text(t.lsSkipQ, style: F.s(14, w: FontWeight.w700, c: p.soft)),
          ),
        )
      else ...[
        Verdict(
          ok: ok!,
          title: ok! ? t.lsRight : t.lsRightIs,
          zh: ok! && q.open ? null : rightOf(q),
          py: q.w != null && q.kind != QKind.tone ? q.w!.p : null,
          tr: q.w != null ? app.m1(q.w!) : null,
          note: helped.contains(i) ? (ok! ? t.lsAidUsed : '${t.lsAidUsed} ${t.lsLater}') : (ok! ? null : t.lsLater),
        ),
        LMain(label: t.lsNext, onTap: _next),
      ],
    ];
  }

  /// the question's second line under its aid: shown, behind a tap, or left out
  List<Widget> _sub(BuildContext context) {
    final p = Th.of(context).p;
    final a = _subAid(q);
    if (q.sub.isEmpty) return const [];
    final text = Text(q.sub, textAlign: TextAlign.center, style: F.s(13.5, c: p.soft, h: 1.35));
    if (a == null) return q.kind == QKind.reply ? const [] : [text];
    final isPy = q.kind == QKind.mean;
    final opened = isPy ? shownPy : shownTr;
    if (a == Aid.always || opened.contains(i)) return q.kind == QKind.reply ? const [] : [text];
    if (a == Aid.none || ok != null) return const [];
    final r = _reveal(context, i, hasPy: isPy, hasTr: !isPy, item: i);
    return [if (r != null) Center(child: r)];
  }

  Widget _shadow(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final d = _lineOf(q.ask);
    final b = best[i];
    final n = said[i] ?? 0;
    final canTalk = lessonCanTalk();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (d != null) _line(context, d, i, item: i, onPlay: lessonCanHear() ? _play : null),
        LCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (canTalk)
                SpeakArea(
                  key: ValueKey('t$tries-$i'),
                  target: q.ask,
                  pinyin: q.sub,
                  top: (c, res, busy, heard) => Column(
                    children: [
                      SpokenText(q.ask, res?.ok, size: 24),
                      if (_visible(pyAid, shownPy, i)) ...[
                        const SizedBox(height: 4),
                        Text(q.sub, textAlign: TextAlign.center, style: F.s(13, c: p.soft)),
                      ],
                    ],
                  ),
                  onResult: (r) => _said(speakScore(r, q.ask)),
                )
              else ...[
                Text(q.ask, textAlign: TextAlign.center, style: F.s(22, family: F.hz, c: p.fg, h: 1.35)),
                if (_visible(pyAid, shownPy, i)) Text(q.sub, textAlign: TextAlign.center, style: F.s(13, c: p.soft)),
                const SizedBox(height: 8),
                Text(t.lsNoMic, style: F.s(13.5, c: p.soft, h: 1.4)),
              ],
              if (b != null) ...[
                const SizedBox(height: 8),
                Text(
                  t.lsLineScore(b),
                  textAlign: TextAlign.center,
                  style: F.s(15, w: FontWeight.w800, c: b >= ChapterQuiz.shadowPass && !helped.contains(i) ? p.good : p.bad),
                ),
                if (helped.contains(i))
                  Text(t.lsAidUsed, textAlign: TextAlign.center, style: F.s(13, c: p.soft, h: 1.35)),
              ],
            ],
          ),
        ),
        if (!canTalk)
          LMain(label: t.lsFollowed, onTap: () => _lineDone(followed: true))
        else ...[
          LMain(label: t.lsNext, onTap: n == 0 ? null : _lineDone),
          if (n > 0 && n < tiruTries && (b ?? 0) < ChapterQuiz.shadowPass)
            Text(t.lsPassTiru, textAlign: TextAlign.center, style: F.s(13, c: p.soft, h: 1.4)),
          if (n == 0)
            Center(
              child: TextButton(
                onPressed: () => _lineDone(),
                style: TextButton.styleFrom(minimumSize: const Size(lessonTap * 2, lessonTap)),
                child: Text(t.lsSkipQ, style: F.s(14, w: FontWeight.w700, c: p.soft)),
              ),
            ),
        ],
      ],
    );
  }

  // ---------------------------------------------------------------- the result and the explanations

  Widget _result(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final n = quiz.items.length;
    final pct = n == 0 ? 0 : (right * 100 / n).round();
    final wrong = [for (var k = 0; k < n; k++) if (quiz.first[k] != true) k];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _head(context),
        LCard(
          child: Row(
            children: [
              ResultRing(
                value: pct / 100,
                color: passed ? p.good : p.gold,
                size: 88,
                child: Text('$pct%', style: F.s(20, w: FontWeight.w800, c: p.fg)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(passed ? t.lsResPass : t.lsResFail, style: F.s(16, w: FontWeight.w800, c: p.fg, h: 1.3)),
                    const SizedBox(height: 4),
                    Text(t.lsResScore(right, n), style: F.s(14, c: p.soft)),
                    Text(s == LStage.tiru ? t.lsPassTiru : t.lsPassNeed(need, n), style: F.s(13, c: p.soft, h: 1.35)),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (wrong.isNotEmpty) ...[
          Text(t.lsRemember, style: F.s(13.5, w: FontWeight.w700, c: p.soft)),
          const SizedBox(height: 6),
          for (final k in wrong) _Why(x: quiz.items[k], yours: answered[k] ?? '', right: rightOf(quiz.items[k])),
        ],
        if (passed)
          LMain(label: widget.last ? t.lsToEnd : t.lsGoNext, onTap: widget.onNext)
        else
          LMain(label: t.lsRetry, onTap: _retry),
      ],
    );
  }
}

/// a word of the stage's opening: hanzi, pinyin, meaning; a tap says it
class _WordRow extends StatelessWidget {
  final Word w;
  const _WordRow({required this.w});
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    return Press(
      onTap: lessonCanHear() ? () => lessonSay(w.h, py: w.p) : null,
      label: '${w.h}, ${w.p}, ${app.m1(w)}',
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: lessonTap),
        child: Row(
          children: [
            SizedBox(width: 88, child: Text(w.h, style: F.s(22, family: F.hz, c: p.fg, h: 1.3))),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(w.p, style: F.s(13.5, w: FontWeight.w700, c: p.soft)),
                  Text(app.m1(w), maxLines: 2, overflow: TextOverflow.ellipsis, style: F.s(14, c: p.fg, h: 1.3)),
                ],
              ),
            ),
            if (lessonCanHear()) Icon2(I.speaker, size: 18, color: p.soft),
          ],
        ),
      ),
    );
  }
}

/// one wrong answer explained: the question, the learner's answer, the right one, why
class _Why extends StatelessWidget {
  final QItem x;
  final String yours, right;
  const _Why({required this.x, required this.yours, required this.right});
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final t = app.t;
    final k = x.kind == QKind.shadow ? 5 : ChapterQuiz.partOf(x.kind);
    final why = k < t.lsWhys.length ? '${t.lsWhys[k]}' : '';
    final ask = x.kind == QKind.listen ? (x.w?.h ?? x.say) : x.ask;
    final mine = x.kind == QKind.shadow
        ? (yours.isEmpty ? t.lsNoAns : t.lsLineScore(int.tryParse(yours) ?? 0))
        : (yours.isEmpty ? t.lsNoAns : yours);
    return LCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (ask.isNotEmpty && x.kind != QKind.shadow)
            Text(ask, style: F.s(16, family: F.hz, w: FontWeight.w600, c: p.fg, h: 1.35)),
          if (x.kind != QKind.shadow) ...[
            const SizedBox(height: 4),
            Text('${t.lsYouAns}: $mine', style: F.s(13.5, c: p.bad, h: 1.35)),
          ],
          const SizedBox(height: 2),
          Text('${t.lsRightIs}: $right', style: F.s(14.5, w: FontWeight.w700, c: p.good, h: 1.35)),
          if (x.kind == QKind.shadow) Text('${t.lsYouAns}: $mine', style: F.s(13.5, c: p.bad, h: 1.35)),
          if (x.w != null) Text('${x.w!.h} ${x.w!.p} · ${app.m1(x.w!)}', style: F.s(13, c: p.soft, h: 1.35)),
          const SizedBox(height: 4),
          Text('${t.lsWhy}: $why', style: F.s(13.5, c: p.fg, h: 1.4)),
        ],
      ),
    );
  }
}
