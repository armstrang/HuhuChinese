/// The chapter lesson in locked stages (plan v10, Josh Dec 2026; mockup v10): 识 Kenal kata · 听 Dengar · 法 Pola ·
/// 懂 Paham · 仿 Tiru · 写 Rangkai. Each stage opens with what it is and what passes it, over the chapter's scene; then
/// its questions one at a time with the right answer at once and the explanation kept for the end; then the result.
/// 80 % passes (听 is not marked; 仿 wants every line at 80+, or [tiruTries] tries of it); a stage not passed is done
/// again from its start, 仿 only its lines still open. The
/// words are graded (FSRS) on the stage's first try of the session only; a try again only checks.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/app.dart';
import '../../app/chapter_quiz.dart';
import '../../app/haptics.dart';
import '../../app/lesson.dart';
import '../../app/native.dart';
import '../../app/speech.dart' show isHan, SpeakResult;
import '../../data/words.dart';
import '../glass.dart';
import '../icons.dart';
import '../calm_kit.dart';
import '../gram_kit.dart' show gramName;
import '../kit.dart' show Hit48, Paper;
import '../answer_room.dart';
import '../live.dart' show PaperLight;
import '../../app/grammar.dart' show GPoint;
import '../theme.dart';
import '../motion.dart' show calmOf, fadeThrough, throughIn, throughOut, topStack;
import '../word_ui.dart' show speakErrText, speakScore;
import 'motion_fx.dart';
import 'common.dart';
import 'pattern_step.dart' show KeyLine;
import 'shadow_step.dart' show lessonLooked;
import 'say_line.dart';
import 'scene_find.dart';
import 'pic_items.dart';
import '../art_img.dart' show ArtImg, ArtStore;
import 'story_pics.dart';

/// after this many scored tries of a line of 仿 the learner may go on under 80 (audit 22 Dec 2026: one line under 80
/// locked the lesson for good); the line keeps its score and comes back in 回 the next day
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

/// where a stage stands: its opening, the 法 card, the questions, the listening, the result
/// (识 with story pictures: [seen], the new words one by one in the story)
enum StagePhase { intro, seen, card, run, listen, result }

/// what a stage tells its page: whether it is on its way (the head is then ✕, the steps as a line, the count), the
/// question it is at, and how much of the stage is done (0–1)
class StageView {
  final bool slim;
  final int i, n;
  final double part;

  /// questions still open after answers were given (leaving asks first)
  final int left;
  const StageView({this.slim = false, this.i = 0, this.n = 0, this.part = 0, this.left = 0});
  @override
  bool operator ==(Object other) =>
      other is StageView && other.slim == slim && other.i == i && other.n == n && other.part == part && other.left == left;
  @override
  int get hashCode => Object.hash(slim, i, n, part, left);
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

  /// a review round (回 Ulang): the review queue's questions, by key, each with its own chapter's lesson, in place of
  /// the stage's own;
  /// no stage mark, no retry: each first answer moves its question in the queue
  final List<(String, QItem, Lesson)>? review;

  /// the revisit's quiz (it grants 好): asked at once, no opening, no stage mark; [onGiven] gets it when it is done.
  /// [before]: what was already done of the revisit (the role's turns), counted in the head
  final ChapterQuiz? given;
  final void Function(ChapterQuiz q)? onGiven;
  final int before;

  /// after a round: how many questions still wait, and another round
  final int Function()? moreLeft;
  final VoidCallback? onMore;

  /// how tall the page is under its head (the question stands low, near the thumb), and what the head shows
  final double room;
  final ValueNotifier<StageView>? view;
  const StageScreen({
    this.review,
    this.given,
    this.onGiven,
    this.before = 0,
    this.moreLeft,
    this.onMore,
    this.room = 0,
    this.view,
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

  /// 仿: scored tries per line over the whole stage (a redo goes on counting), the lines left under 80 after
  /// [tiruTries] of them, and the lines a redo still asks (null = all)
  final triesOf = <int, int>{};
  final carried = <int>{};
  Set<int>? redo;
  bool get mayCarry => !reviewing && (triesOf[i] ?? 0) >= tiruTries;

  /// 听: lines shown so far
  int shown = 1;

  /// the aids (plan v10.1): what was opened, per line or question (听 lines are keyed from [dengarKey]), the lines
  /// that were played, and the marked questions where a costing aid was opened (they are not passed)
  final shownPy = <int>{}, shownTr = <int>{}, heard = <int>{}, helped = <int>{};
  static const dengarKey = 1000;

  /// Kejutan's line heard (plan v10.4), keyed from here by the item
  static const surpriseKey = 2000;

  /// 仿 (plan v8/v10, mockup): the other person's line "types" a moment before it comes in and plays; the mic waits
  /// while a line plays; the last try's characters said right; a pass moves on by itself after a moment
  bool typing = false, playing = false;
  List<bool>? lastOk;

  /// the last try's characters heard in the right syllable but another tone (shown apart, marked "nada")
  List<bool>? lastTone;

  /// QA LR-B1 / plan v10.3, QA R-M1: times the microphone could not be used on each line (refused, no recognizer,
  /// the recognizer failed; a silent try is not one: it only says "nothing heard, try again"). The first shows the
  /// mic card ("allow and try again"); from the second on that line it can be said without a score, which passes,
  /// is not graded, is left out of the speaking average and comes back in the review queue three days later. While
  /// the microphone stays refused, later lines open the card (and, after two such failures, the way out) at once.
  final lineFails = <int, int>{};
  int micDown = 0;
  final followedLines = <int>{};
  static const failsToFollow = 2;
  bool get _micGone => app.micBlocked || !app.canListen;
  bool get micCard => (lineFails[i] ?? 0) > 0 || _micGone && micDown > 0;
  bool get canFollow =>
      !lessonCanTalk() || (lineFails[i] ?? 0) >= failsToFollow || _micGone && micDown >= failsToFollow;

  void _micTrouble() => setState(() {
        lineFails[i] = (lineFails[i] ?? 0) + 1;
        micDown++;
      });

  /// a tap on the mic card's button starts the microphone again
  int micPoke = 0;
  Timer? _autoNext;
  int _pace = 0;
  static const typingMs = 720, autoNextMs = 1400;

  @override
  void dispose() {
    _autoNext?.cancel();
    lessonStopAudio();
    super.dispose();
  }

  /// the first try's missed words and parts (what the close shows)
  List<Word> firstMissed = const [];
  List<(int, int)> firstParts = const [];

  /// the lesson of the question at hand (a round mixes chapters)
  Lesson get l => reviewing && phase == StagePhase.run ? (_owner[quiz.items[i]] ?? widget.l) : widget.l;
  late final Map<QItem, Lesson> _owner = {for (final (_, x, own) in widget.review ?? const <(String, QItem, Lesson)>[]) x: own};
  bool get bct => l.isBct;
  Aid get pyAid => pinyinAid(l.ch.level, bct: bct);
  Aid get trAid => meaningAid(l.ch.level, bct: bct);
  LStage get s => widget.s;
  bool get reviewing => widget.review != null;
  bool get given => widget.given != null;
  /// taken once: the host's flag can change while this stage is open
  late final bool gradeFirst = widget.grade;
  bool get grading => gradeFirst && tries == 0;
  QItem get q => quiz.items[i];
  int get need => ChapterQuiz.needOf(reviewing || given ? LStage.paham : s, quiz.items.length);

  @override
  void initState() {
    super.initState();
    gradeFirst;
    _build();
    if (given) {
      phase = StagePhase.run;
      WidgetsBinding.instance.addPostFrameCallback((_) => _play());
    }
  }

  void _build() {
    if (widget.given case final g?) {
      quiz = g;
      return;
    }
    final seed = widget.seed == null ? null : widget.seed! + tries;
    final rv = widget.review;
    // a spoken line in a round needs a microphone; without one it waits in the queue for another day
    quiz = rv != null
        ? ChapterQuiz.review(app, l, [
            for (final (_, x, own) in rv)
              if ((x.kind != QKind.shadow || lessonCanTalk()) &&
                  (x.kind != QKind.dict || lessonCanHear()) &&
                  (x.kind != QKind.picHear || lessonCanHear()) &&
                  // a find in the picture needs the picture (Play may not have fetched it yet)
                  (x.kind != QKind.see || ArtStore.I.has(ArtImg.panelPath(x.claim))) &&
                  (x.kind != QKind.scene || ArtImg.hasScene(own.sceneId)))
                x,
          ], seed: seed, owner: _owner)
        : ChapterQuiz.stage(app, l, s, seed: seed, canHear: lessonCanHear(), canSee: ArtImg.hasScene(l.sceneId), pics: StoryPics.on(l));
  }

  void _start() {
    if (reviewing) {
      setState(() => phase = StagePhase.run);
      _play();
      return;
    }
    LessonMarks.stageTry(app, l.ch.id, s.index);
    setState(() {
      if (s == LStage.dengar) {
        phase = StagePhase.listen;
        shown = 1;
      } else if (s == LStage.kata && phase == StagePhase.intro && seenWords.isNotEmpty) {
        phase = StagePhase.seen;
        seenAt = 0;
      } else if (s == LStage.pola && phase == StagePhase.intro && l.pattern != null) {
        phase = StagePhase.card;
      } else {
        phase = StagePhase.run;
      }
    });
    if (phase == StagePhase.seen) _sayWord();
    if (phase == StagePhase.listen) _playLine(0);
    if (phase == StagePhase.run) _play();
  }

  /// the new words met in the story's pictures before they are asked (none without the pictures)
  late final List<Word> seenWords = [
    if (!reviewing && StoryPics.on(l)) ...l.newWords.where((w) => StoryPics.of(l, w) != null).take(ChapterQuiz.kataMost * 2),
  ];
  int seenAt = 0;
  void _sayWord() {
    if (lessonCanHear()) lessonSay(seenWords[seenAt].h, py: seenWords[seenAt].p);
  }

  void _seenNext() {
    if (seenAt + 1 >= seenWords.length) return _toRun();
    setState(() => seenAt++);
    _sayWord();
  }

  Widget _seen(BuildContext context) => _fixed(
    top: [
      const SizedBox(height: 4),
      AnimatedSwitcher(
        duration: throughIn(context),
        reverseDuration: throughOut(context),
        layoutBuilder: topStack,
        transitionBuilder: fadeThrough,
        child: WordSeen(l, seenWords[seenAt], key: ValueKey(seenAt), tall: math.max(0, widget.room - 104)),
      ),
    ],
    low: [LMain(label: app.t.lsNext, onTap: _seenNext)],
  );

  void _toRun() {
    setState(() => phase = StagePhase.run);
    _play();
  }

  DLine? _lineOf(String zh) => l.lineOf(zh);

  /// plan v10.3: at HSK 4–6 Tiru shadows only 你's lines; the other person's line before each is shown and played
  /// first (hanzi only, a listen button, not scored), so no line is said without what it answers
  DLine? _partnerOf(DLine d) {
    if (s != LStage.tiru || reviewing || bct || l.ch.level < 4 || !d.learner) return null;
    final k = l.dialogue.indexOf(d);
    if (k <= 0) return null;
    final p = l.dialogue[k - 1];
    return p.learner || p.zh.isEmpty ? null : p;
  }

  @visibleForTesting
  DLine? lineOf(String zh) => _lineOf(zh);

  void _playLine(int k) {
    if (k >= l.dialogue.length) return;
    heard.add(dengarKey + k);
    final d = l.dialogue[k];
    if (!lineCanHear(d)) return;
    lessonSay(d.zh, py: d.py, talkId: d.talkId, turn: d.turn, part: d.part);
  }

  /// the line of 仿 comes in: the other person's "types" first (not with calm motion), then it plays; the mic waits
  Future<void> _sayLine({bool replay = false}) async {
    final run = ++_pace;
    final d = _lineOf(q.ask);
    final partner = d == null ? null : _partnerOf(d);
    if (!replay && partner != null) {
      // the other person speaks first: typing dots, then their line
      if (!calmOf(context)) {
        setState(() => typing = true);
        await Future<void>.delayed(const Duration(milliseconds: typingMs));
        if (!mounted || run != _pace) return;
        setState(() => typing = false);
      }
      if (lineCanHear(partner)) {
        setState(() => playing = true);
        try {
          await lessonSay(partner.zh, py: partner.py, talkId: partner.talkId, turn: partner.turn, part: partner.part);
        } finally {
          if (mounted && run == _pace) setState(() => playing = false);
        }
        if (!mounted || run != _pace) return;
      }
    }
    if (!replay && d != null && !d.learner && !calmOf(context)) {
      setState(() => typing = true);
      await Future<void>.delayed(const Duration(milliseconds: typingMs));
      if (!mounted || run != _pace) return;
      setState(() => typing = false);
    }
    heard.add(i);
    if (!(d == null ? lessonCanHear() : lineCanHear(d))) {
      setState(() {});
      return;
    }
    setState(() => playing = true);
    try {
      d == null ? await lessonSay(q.ask, py: q.sub) : await lessonSay(d.zh, py: d.py, talkId: d.talkId, turn: d.turn, part: d.part);
    } finally {
      if (mounted && run == _pace) setState(() => playing = false);
    }
  }

  void _play() {
    if (!mounted || phase != StagePhase.run || i >= quiz.items.length) return;
    if (q.kind == QKind.shadow) {
      _sayLine();
      return;
    }
    if (!lessonCanHear()) return;
    if (q.kind == QKind.listen) lessonSay(q.say);
    if (q.kind == QKind.picHear) lessonSay(q.say, clip: q.clip);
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
    // a marked question where a costing aid was opened is not passed (its words are graded as answered)
    if (helped.contains(i)) quiz.first[i] = false;
    final st = streak;
    !r ? Hx.no() : (st == streakFrom || (st > streakFrom && st % 5 == 0) ? Hx.streak() : Hx.ok());
    answered[i] = skip
        ? ''
        : (q.kind == QKind.match || q.kind == QKind.speed)
        ? app.t.lsMatchOk('1'.allMatches(s).length)
        : (q.kind == QKind.drop ? q.pieces.take(pick).join() + q.ask + q.pieces.skip(pick).join() : (pick >= 0 && pick < q.opts.length ? q.opts[pick] : s));
    setState(() {
      ok = r;
      picked = pick;
      text = s;
    });
  }

  /// a line of 仿 said: the first heard try grades its words (on the first try of the stage); the best one counts;
  /// a pass moves on by itself after a moment (not with TalkBack, which reads the score first)
  void _said(int score, [SpeakResult? r]) {
    lastOk = r?.ok;
    lastTone = r?.toneOff;
    final n = (said[i] ?? 0) + 1;
    said[i] = n;
    triesOf[i] = (triesOf[i] ?? 0) + 1;
    if (n == 1) {
      if (grading) LessonGrader(app).shadow(l.wordsIn(q.ask), score);
      l.evidence.speak.add(score);
    }
    best[i] = math.max(best[i] ?? 0, score);
    setState(() {});
    if (score >= ChapterQuiz.shadowPass && !helped.contains(i) && !MediaQuery.accessibleNavigationOf(context)) {
      final at = i;
      _autoNext?.cancel();
      _autoNext = Timer(const Duration(milliseconds: autoNextMs), () {
        if (mounted && phase == StagePhase.run && i == at) _lineDone();
      });
    }
  }

  bool _following = false;

  /// plan v10.3: the line is played, the learner says it after it, and it passes without a score
  Future<void> _followNoScore() async {
    if (_following || phase != StagePhase.run) return;
    final at = i;
    _following = true;
    try {
      await _sayLine(replay: true);
      if (mounted && phase == StagePhase.run && i == at) _lineDone(followed: true);
    } finally {
      _following = false;
    }
  }

  void _lineDone({bool followed = false}) {
    _autoNext?.cancel();
    _pace++;
    typing = playing = false;
    lastOk = lastTone = null;
    if (followed) {
      // said without a microphone: it passes, carries no score and grades nothing (plan v6, QA LR-B1)
      // QA R-M1: in a review round it is not counted right and stays in the queue, unsaid
      followedLines.add(i);
      quiz.first[i] = !reviewing && !helped.contains(i);
      answered[i] = '';
      if (!reviewing) ReviewQueue.later(app, l, q, days: LessonMarks.revisitAfter);
    } else {
      final b = best[i] ?? 0;
      final ok = b >= ChapterQuiz.shadowPass && !helped.contains(i);
      quiz.first[i] = ok;
      answered[i] = '$b';
      // under 80 after enough tries: it does not hold the stage back; _finish puts it in the review queue
      if (!ok && mayCarry) carried.add(i);
    }
    _next();
  }

  void _next() {
    var n = i + 1;
    while (n < quiz.items.length && redo != null && !redo!.contains(n)) {
      n++;
    }
    if (n >= quiz.items.length) {
      _finish();
      return;
    }
    setState(() {
      i = n;
      ok = null;
      picked = -1;
      text = '';
    });
    _play();
  }

  int get right => quiz.first.values.where((v) => v).length;

  /// right first answers in a row, up to this question (plan v8 E: 连 n from three)
  int get streak {
    var n = 0;
    for (var k = i; k >= 0; k--) {
      if (quiz.first[k] != true) {
        if (k == i && !quiz.first.containsKey(k)) continue;
        break;
      }
      n++;
    }
    return n;
  }

  static const streakFrom = 3;

  /// how far the confetti falls over the result
  static const confettiDp = 320.0;
  bool get passed => right + carried.length >= need;

  void _finish() {
    if (tries == 0) {
      firstMissed = quiz.missed;
      firstParts = quiz.byPart;
    }
    final rv = widget.review;
    if (rv != null) {
      // each first answer moves its question: right a step on, wrong back to tomorrow
      final keyOf = {for (final (k, x, _) in rv) x: k};
      for (var k = 0; k < quiz.items.length; k++) {
        final key = keyOf[quiz.items[k]];
        if (key == null) continue;
        // a line followed without a score is neither right nor wrong; it rests after a few such rounds (QA N1)
        followedLines.contains(k) ? ReviewQueue.followed(app, key) : ReviewQueue.answered(app, key, quiz.first[k] == true);
      }
      setState(() => phase = StagePhase.result);
      return;
    }
    // every question missed on any try comes back in the review queue
    ReviewQueue.missedAll(app, l, [for (var k = 0; k < quiz.items.length; k++) if (quiz.first[k] == false) quiz.items[k]]);
    if (given) {
      widget.onGiven?.call(quiz);
      // nothing to explain: straight to the end
      right == quiz.items.length ? widget.onNext() : setState(() => phase = StagePhase.result);
      return;
    }
    if (passed) {
      Hx.seal();
      widget.onPassed(_outcome());
    }
    setState(() => phase = StagePhase.result);
  }

  StageOutcome _outcome() {
    final sp = s == LStage.tiru && best.isNotEmpty ? (best.values.reduce((a, b) => a + b) / best.length).round() : 0;
    // a carried line is marked by its speaking score, not once more in the lesson's quiz score
    return StageOutcome(s, right + carried.length, quiz.items.length, speak: sp, missed: firstMissed, parts: firstParts);
  }

  /// the lines of 仿 a redo asks again
  List<int> get open => [
    for (var k = 0; k < quiz.items.length; k++)
      if (quiz.first[k] != true && !carried.contains(k)) k,
  ];

  /// 仿 again: only the lines still open; the lines passed keep their scores
  void _redoLines() {
    final left = open;
    tries++;
    setState(() {
      redo = left.toSet();
      for (final k in left) {
        for (final m in <Map<int, Object>>[quiz.first, best, said, answered, lineFails]) {
          m.remove(k);
        }
        helped.remove(k);
        shownPy.remove(k);
        shownTr.remove(k);
      }
      i = left.first;
      ok = null;
      phase = StagePhase.run;
    });
    LessonMarks.stageTry(app, l.ch.id, s.index);
    _play();
  }

  void _retry() {
    if (s == LStage.tiru) return _redoLines();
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
      followedLines.clear();
      lineFails.clear();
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

  StageView get _view => switch (phase) {
    StagePhase.intro => const StageView(slim: true),
    StagePhase.card => const StageView(slim: true),
    StagePhase.seen => StageView(slim: true, i: seenAt + 1, n: seenWords.length),
    StagePhase.listen => StageView(
      slim: true,
      i: math.min(shown, l.dialogue.length),
      n: l.dialogue.length,
      part: shown / math.max(1, l.dialogue.length + 1),
    ),
    StagePhase.run => StageView(
      slim: true,
      i: widget.before + i + 1,
      n: widget.before + quiz.items.length,
      part: (widget.before + i + (ok == null ? 0 : 1)) / math.max(1, widget.before + quiz.items.length),
      left: answered.isEmpty && !given ? 0 : quiz.items.length - i - (ok == null ? 0 : 1),
    ),
    StagePhase.result => StageView(slim: true, part: right / math.max(1, quiz.items.length)),
  };

  @override
  Widget build(BuildContext context) {
    final v = widget.view;
    if (v != null && v.value != _view) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) v.value = _view;
      });
    }
    return switch (phase) {
      StagePhase.intro => _intro(context),
      StagePhase.seen => _seen(context),
      StagePhase.card => _card(context),
      StagePhase.listen => _listen(context),
      StagePhase.run => _run(context),
      StagePhase.result => _result(context),
    };
  }

  /// the page in its two parts: [top] from the top, [low] resting on the bottom edge
  Widget _page({required List<Widget> top, required List<Widget> low}) => ConstrainedBox(
    constraints: BoxConstraints(minHeight: widget.room),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: top),
        Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: low),
      ],
    ),
  );

  /// a page to read: [top] scrolls, [low] rests on the bottom edge whatever is above it (a very low window scrolls whole)
  Widget _fixed({required List<Widget> top, required List<Widget> low}) =>
      widget.room < 300 ? _page(top: top, low: low) : RestPage(room: widget.room, top: top, low: low);

  String get _name => reviewing ? app.t.lsReview : (s.index < app.t.lsSt.length ? '${app.t.lsSt[s.index]}' : '');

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

  /// a line of the dialogue with the aids of this level
  Widget _line(BuildContext context, DLine d, int key, {VoidCallback? onPlay}) => Bubble(
    who: d.learner ? l.learner : l.talkWhoFor(d.talkId),
    zh: d.zh,
    py: d.py,
    tr: d.tr,
    mine: d.learner,
    showPy: _visible(pyAid, shownPy, key),
    showTr: _visible(trAid, shownTr, key),
    onPlay: onPlay,
    onWord: (w) => lessonLooked(l, w),
    below: _reveal(context, key, hasPy: d.py.isNotEmpty, hasTr: d.tr.isNotEmpty),
  );

  /// a word of a marked line looked up: help where help costs, nothing to open where the level has no meanings
  void Function(Word w)? _wordHelp(int item) => switch (trAid) {
    Aid.none => null,
    Aid.tapHelp => (w) {
      lessonLooked(l, w);
      setState(() => helped.add(item));
    },
    _ => (w) => lessonLooked(l, w),
  };

  /// the aid a question's second line is: the pinyin of a word (meaning questions), the meaning of a question
  /// (the story, a message); a missing character keeps its pinyin, which is the question's cue
  Aid? _subAid(QItem x) => switch (x.kind) {
    QKind.mean => pyAid,
    QKind.story || QKind.reply || QKind.fill || QKind.tf || QKind.surprise => trAid == Aid.afterHeard ? Aid.always : trAid,
    QKind.msg => pyAid,
    // the notice's question is read like the story's; a line heard or a picture's model sentence would give the
    // answer away, so they show only after the answer
    QKind.notice => trAid == Aid.afterHeard ? Aid.always : trAid,
    QKind.picHear || QKind.picBuild => Aid.none,
    _ => null,
  };

  // ---------------------------------------------------------------- the stage's opening

  Widget _intro(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t, dn = app.dna;
    final aid = '${t.lsAidLv[aidBand(l.ch.level, bct: bct)]}';
    if (reviewing) {
      final n = quiz.items.length;
      return _fixed(
        top: [
          SkySay(_name, sub: t.lsReviewSub(n, ReviewQueue.minutes(n))),
          Paper(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: Text(app.mapc.roundWhat(n), style: F.s(16, c: p.fg, h: 1.45)),
          ),
          _line2(context, t.lsReviewHow),
        ],
        low: [
          if (quiz.items.isEmpty)
            LMain(label: t.back, onTap: () => widget.onNext())
          else
            LMain(label: t.lsReviewGo, onTap: _start),
        ],
      );
    }
    final (place, placeZh) = l.placeIn(app.lang);
    final pass = t.lsPassNeed(need, quiz.items.length);
    final say = switch (s) {
      LStage.kata => pass,
      LStage.dengar => t.lsStWhat[1],
      LStage.pola => '${dn.patOne} $pass',
      LStage.tiru => dn.tiruWhat,
      _ => '${t.lsStWhat[s.index]} $pass',
    };
    final first = l.dialogue.firstOrNull;
    final hear = first != null && lineCanHear(first);
    final words = s == LStage.kata && seenWords.isEmpty ? l.newWords.take(ChapterQuiz.kataMost * 2).toList() : const <Word>[];
    return _fixed(
      top: [
        SkySay(_name, sub: '$say'),
        // the chapter's scene on every stage: where we are and what happens
        CalmList([
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LessonPic(
                sceneId: l.sceneId,
                place: l.place,
                height: lessonSmall(context) ? 110 : 150,
                radius: 0,
                // the painting shows where we are; the ink drawing of a place says its name
                label: ArtImg.hasScene(l.sceneId) ? null : (placeZh.isEmpty ? place : '$place · $placeZh'),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20, 6, hear ? 6 : 20, 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(l.narr.isNotEmpty ? l.narr : t.lsAt(place), style: F.s(16, c: p.fg, h: 1.45)),
                      ),
                    ),
                    if (hear)
                      Press(
                        onTap: () => lessonSay(first.zh, py: first.py, talkId: first.talkId, turn: first.turn, part: first.part),
                        label: t.lsHearOpen,
                        child: Hit48(Icon2(I.speaker, size: 21, color: th.acc)),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ]),
        if (words.isNotEmpty) ...[
          CalmH(dn.nWords(words.length)),
          CalmList([for (final w in words) _WordRow(w: w)]),
        ],
        // how much help there is; 仿 says its way out when the microphone fails; 写 how its answers are given
        if (s != LStage.kata) _line2(context, aid),
        if (s == LStage.tiru || s == LStage.rangkai)
          _line2(context, s == LStage.tiru ? t.lsTiruWayOut : (ChapterQuiz.writeTiles(l) ? t.lsWriteTiles : t.lsWriteType)),
      ],
      low: [LMain(label: t.lsStStart, onTap: _start)],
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
    final n = g.formula.runes.length;
    final trap = l.trap;
    Widget side(Ic mark, Color c, Widget child) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(padding: const EdgeInsets.only(top: 6), child: Icon2(mark, size: 18, color: c, width: 2.5)),
        const SizedBox(width: 10),
        Expanded(child: child),
      ],
    );
    return _fixed(
      top: [
        SkyBlock(
          padding: const EdgeInsets.fromLTRB(4, 14, 4, 20),
          child: SizedBox(
            width: double.infinity,
            child: Column(
              children: [
                Text(
                  g.formula,
                  textAlign: TextAlign.center,
                  locale: const Locale('zh', 'CN'),
                  style: F.s(n > 20 ? 25 : (n > 11 ? 30 : 40), raw: true, family: F.hz, w: FontWeight.w700, c: th.acc, h: 1.25),
                ),
                const SizedBox(height: 6),
                Semantics(
                  header: true,
                  child: Text(gramName(g, lang), textAlign: TextAlign.center, style: F.s(17, w: FontWeight.w700, c: p.fg, h: 1.3)),
                ),
              ],
            ),
          ),
        ),
        if (StoryPics.on(l)) ...[
          PatternPics(l, py: pyAid == Aid.always || pyAid == Aid.tapFree, tr: trAid != Aid.none),
          const SizedBox(height: 14),
        ],
        Paper(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(g.text(lang), style: F.s(16, c: p.fg, h: 1.45)),
              if (trap != null) ...[
                Padding(padding: const EdgeInsets.symmetric(vertical: 14), child: Container(height: 1, color: p.line)),
                Semantics(label: '${t.lsRight} ', child: side(I.check, p.good, KeyLine(trap.right, g, size: 20))),
                const SizedBox(height: 6),
                Semantics(
                  label: '${t.lsPolaWatch} ',
                  child: side(I.close, p.bad, Text(trap.wrong, locale: const Locale('zh', 'CN'), style: F.s(20, family: F.hz, c: p.soft, h: 1.4))),
                ),
                const SizedBox(height: 8),
                Text(trap.whyIn(lang), style: F.s(16, c: p.soft, h: 1.4)),
              ],
            ],
          ),
        ),
        if (cases.isNotEmpty) ...[
          CalmH(app.dna.fromStory),
          CalmList([
            for (final d in cases)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 13, 8, 13),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          KeyLine(d.zh, g, size: 20),
                          if (pyAid == Aid.always) Text(d.py, style: F.s(16, c: th.acc, h: 1.4)),
                          if (trAid != Aid.none) Text(d.tr, style: F.s(16, c: p.soft, h: 1.4)),
                        ],
                      ),
                    ),
                    if (lineCanHear(d))
                      Press(
                        onTap: () => lessonSay(d.zh, py: d.py, talkId: d.talkId, turn: d.turn, part: d.part),
                        label: t.listen,
                        child: Hit48(Icon2(I.speaker, size: 21, color: th.acc)),
                      ),
                  ],
                ),
              ),
          ]),
        ],
      ],
      low: [LMain(label: t.lsPolaGo, onTap: _toRun)],
    );
  }

  // ---------------------------------------------------------------- 听: the dialogue, one line at a time

  /// with story pictures one exchange stands on the page at a time: its picture and its lines
  bool _with(int k) {
    if (!StoryPics.on(l)) return true;
    final d = l.dialogue[k], at = l.dialogue[math.min(shown, l.dialogue.length) - 1];
    if (d.talkId != at.talkId) return false;
    return d.talkId != l.dialogue.first.talkId || StoryPics.ofTurn(l, d) == StoryPics.ofTurn(l, at);
  }

  /// line [k] opens a new picture of the first dialogue's story
  bool _opens(int k) {
    final d = l.dialogue[k];
    if (d.talkId != l.dialogue.first.talkId) return false;
    return k == 0 || StoryPics.ofTurn(l, l.dialogue[k - 1]) != StoryPics.ofTurn(l, d);
  }

  Widget _listen(BuildContext context) {
    final t = app.t;
    final all = shown >= l.dialogue.length;
    return (StoryPics.on(l) ? _fixed : _page)(
      top: [
        // written on the painting: its own ink
        SkyZone(
          child: Builder(
            builder: (c) {
              final sk = Th.of(c).p;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      ExcludeSemantics(child: Text(stageSeals[s.index], textScaler: TextScaler.noScaling, style: F.s(20, family: F.brush, c: sk.fg, h: 1))),
                      const SizedBox(width: 9),
                      Expanded(child: Text(_name, style: F.s(16, c: sk.fg, h: 1.3))),
                    ],
                  ),
                  if (!l.dialogue.every(lineCanHear))
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(t.lsNoVoice, style: F.s(14, c: sk.fg, h: 1.4)),
                    ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        for (var k = 0; k < math.min(shown, l.dialogue.length); k++) if (_with(k)) ...[
          // the picture of an exchange comes in with its first line
          if (StoryPics.on(l) && _opens(k))
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SpringIn(
                key: ValueKey('pic$k'),
                child: StoryPic(StoryPics.id(l, StoryPics.ofTurn(l, l.dialogue[k])), radius: 24, label: l.dialogue[k].tr),
              ),
            ),
          SpringIn(
            key: ValueKey('ln$k'),
            child: _line(context, l.dialogue[k], dengarKey + k, onPlay: lineCanHear(l.dialogue[k]) ? () => _playLine(k) : null),
          ),
        ],
      ],
      low: [LMain(label: all ? t.lsListenDone : t.lsListenNext, onTap: _listenNext)],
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
      QKind.pinyin => t.lsQPy,
      QKind.match => t.lsQMatch,
      QKind.speed => t.lsQSpeed,
      QKind.gap => t.lsQGap,
      QKind.fill => t.lsQFill,
      QKind.drop => t.lsQDrop(q.ask),
      QKind.trans => t.lsQTrans,
      QKind.lines => t.lsQLines,
      QKind.tf => t.lsQTf,
      QKind.dict => t.lsQDict,
      QKind.scene => t.lsQScene,
      QKind.msg => t.lsQMsg,
      QKind.surprise => t.lsQSurprise,
      QKind.picHear => t.lsQPicHear,
      QKind.notice => t.lsQNotice,
      QKind.picBuild => t.lsQPicBuild,
      QKind.see => app.dna.seeWhat,
    };
  }

  /// the right answer of a question, as shown
  String rightOf(QItem x) => switch (x.kind) {
    QKind.shadow => x.ask,
    QKind.match => [for (final w in x.ws) '${w.h} = ${app.m1(w)}'].join(' · '),
    QKind.scene => x.pieces.join(' · '),
    QKind.speed => [for (final p in x.parts) '${p.ask} = ${p.opts[p.ans]}'].join(' · '),
    QKind.drop || QKind.fill => x.claim,
    QKind.gap => x.say,
    QKind.dict => '${x.say} · ${x.dk?.syl.join(' ') ?? ''}',
    // a task with no model answer shows the words it wants
    QKind.reply || QKind.surprise =>
      (x.task?.model.zh ?? '').isNotEmpty ? x.task!.model.zh : (x.task?.kw.join('、') ?? ''),
    QKind.make => x.pieces.isNotEmpty ? x.whole : (x.ok.firstOrNull ?? ''),
    QKind.picBuild => x.ok.firstOrNull ?? '',
    _ when x.pieces.isNotEmpty => x.whole,
    _ => x.ans < x.opts.length ? x.opts[x.ans] : '',
  };

  Widget _run(BuildContext context) {
    if (q.kind == QKind.shadow) {
      final (lines, act) = _shadow(context);
      return widget.room < 480 ? _page(top: lines, low: act) : RestPage(room: widget.room, top: lines, low: act);
    }
    final items = _item(context);
    // the question in the middle of the page, its answers below as large as the page allows; what follows an answer has
    // its room from the start ([_after]), so nothing moves
    final scene = q.kind == QKind.scene;
    final rows = q.kind == QKind.match
        ? q.ws.length
        : q.kind == QKind.order || q.open && q.pieces.isNotEmpty
        ? 2
        : q.kind == QKind.speed
        ? q.parts.first.opts.length
        : q.open || scene || q.kind == QKind.drop || q.kind == QKind.picHear || q.kind == QKind.surprise
        ? 0
        : q.opts.length;
    final up = scene ? 2 : 1;
    return AskPage(
      room: widget.room,
      rows: rows,
      extra: q.kind == QKind.speed ? 180 : 132,
      prompt: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: items.take(up).toList()),
      answers: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: items.skip(up).toList()),
    );
  }

  /// what to do with this question: the stage's character and one line, 连 n beside it
  Widget _askRow(BuildContext context, String text) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    return Row(
      children: [
        ExcludeSemantics(
          child: Text(
            reviewing || given ? '回' : stageSeals[s.index],
            textScaler: TextScaler.noScaling,
            style: F.s(20, family: F.brush, c: th.acc, h: 1),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(child: Text(text, style: F.s(16, c: p.soft, h: 1.3))),
        if (streak >= streakFrom && s != LStage.tiru)
          Kick(
            key: ValueKey('streak$streak'),
            kind: KickKind.pop,
            child: Semantics(
              label: t.lsStreak(streak),
              excludeSemantics: true,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(color: th.acc, borderRadius: BorderRadius.circular(999)),
                child: Text('连 $streak', style: F.s(14, w: FontWeight.w800, c: p.onAcc, family: F.hz)),
              ),
            ),
          ),
      ],
    );
  }

  List<Widget> _item(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final hanziOpts = !{QKind.mean, QKind.tone, QKind.trans, QKind.tf, QKind.msg}.contains(q.kind);
    final notice = q.kind == QKind.notice ? l.block.notice : null;
    final bigScale = MediaQuery.textScalerOf(context).scale(1) > 1.25;
    // its answers are choices on the page: they mark themselves, so one line under them is enough
    final choice = !q.open && !{QKind.scene, QKind.match, QKind.speed, QKind.drop, QKind.picHear}.contains(q.kind);
    TextStyle latin(String x) =>
        F.s(x.length > 60 || bigScale && x.length > 24 ? 20 : (x.length > 34 || bigScale ? 25 : 35), w: FontWeight.w800, c: p.fg, h: 1.2, ls: -.4);
    TextStyle han(String x) => F.s(
      x.runes.length > 14 ? 25 : (x.runes.length > 5 ? 30 : 46),
      raw: true,
      family: F.hz,
      w: FontWeight.w700,
      c: p.fg,
      h: 1.3,
    );
    final askIsHan = q.ask.runes.any((r) => isHan(String.fromCharCode(r)));
    return [
      // the question stands on the page itself; where the painting shows through, a light of paper is behind it
      CustomPaint(
        painter: PaperLight(p.bg),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 20),
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // a picture question is one card: the picture, the question on the paper under it (it reads on every sky)
            if (q.kind == QKind.see)
              Paper(
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                      child: StoryPic(q.claim, height: widget.room < 560 ? 130 : null),
                    ),
                    Padding(padding: const EdgeInsets.fromLTRB(16, 14, 16, 14), child: _askRow(context, _ask())),
                  ],
                ),
              )
            else if (q.ask.isNotEmpty || q.kind != QKind.pattern) _askRow(context, _ask()) else ...[_askRow(context, _name), const SizedBox(height: 6), Text(_ask(), style: latin(_ask()))],
            const SizedBox(height: 8),
            if ((q.kind == QKind.listen || q.kind == QKind.dict || q.kind == QKind.picHear) && lessonCanHear())
              Center(
                child: Press(
                  onTap: () => lessonSay(q.say, clip: q.clip),
                  label: t.lsQListen,
                  child: Container(
                    width: 104,
                    height: 104,
                    decoration: BoxDecoration(color: p.sky.primary, shape: BoxShape.circle),
                    alignment: Alignment.center,
                    child: Icon2(I.speaker, size: 44, color: p.sky.onPrimary),
                  ),
                ),
              )
            else if (q.kind == QKind.msg)
              PhoneMsg(
                who: l.msgWho,
                zh: q.ask,
                py: q.sub,
                showPy: _subAid(q) == Aid.always || shownPy.contains(i),
                reply: ok == null ? null : q.claim,
                replyWho: l.learner,
              )
            else if (q.kind == QKind.surprise)
              _surpriseLine(context)
            else if (notice != null) ...[
              NoticeDoc(notice),
              const SizedBox(height: 12),
              Text(q.ask, style: F.s(20, family: F.hz, w: FontWeight.w700, c: p.fg, h: 1.4)),
            ] else if (q.kind == QKind.see)
              const SizedBox.shrink()
            else if (q.kind == QKind.picBuild)
              PicBuildCue(pic: q.claim, word: q.ask)
            else if (q.kind == QKind.scene)
              const SizedBox.shrink()
            else if (q.kind == QKind.reply || q.kind == QKind.fill || q.kind == QKind.tf)
              Bubble(
                who: q.task?.who ?? l.other,
                zh: q.ask,
                tr: q.sub,
                showPy: false,
                showTr: _subAid(q) == Aid.always || shownTr.contains(i),
              )
            else if (q.kind == QKind.dict)
              Text(t.lsQRead, style: F.s(16, c: p.soft))
            else if (q.ask.isNotEmpty)
              Text(q.ask, locale: askIsHan ? const Locale('zh', 'CN') : null, style: askIsHan ? han(q.ask) : latin(q.ask)),
            ..._sub(context),
            if (q.kind == QKind.fill)
              Bubble(
                who: l.learner,
                zh: ok == null ? _blank(q.claim, q.w?.h ?? '') : q.claim,
                mine: true,
                showPy: false,
                showTr: false,
              ),
            if (q.kind == QKind.tf) ...[
              const SizedBox(height: 6),
              Text(t.lsClaimIs(q.claim), style: F.s(20, family: F.hz, w: FontWeight.w700, c: p.fg, h: 1.4)),
            ],
          ],
        ),
        ),
      ),
      if (q.kind == QKind.scene)
        SceneFindBox(
          key: ValueKey('s$tries-$i'),
          l: l,
          targets: q.pieces,
          showPy: pyAid == Aid.always,
          enabled: ok == null,
          onDone: (r) => _answer(s: ChapterQuiz.marks(r)),
        )
      else if (q.kind == QKind.surprise && ok == null && !heard.contains(surpriseKey + i) && lessonCanHear())
        const SizedBox.shrink()
      else if (q.kind == QKind.match)
        MatchBox(
          key: ValueKey('s$tries-$i'),
          words: q.ws,
          seed: i + 1 + tries,
          enabled: ok == null,
          onDone: (r) => _answer(s: ChapterQuiz.marks(r)),
        )
      else if (q.kind == QKind.speed)
        SpeedBox(
          key: ValueKey('s$tries-$i'),
          parts: q.parts,
          enabled: ok == null,
          onDone: (r) => _answer(s: ChapterQuiz.marks(r)),
        )
      else if (q.kind == QKind.drop)
        DropBox(
          key: ValueKey('s$tries-$i'),
          pieces: q.pieces,
          word: q.ask,
          picked: ok == null ? null : picked,
          right: q.ans,
          onPick: (k) => _answer(pick: k),
        )
      else if (q.kind == QKind.picHear)
        PicChoices(
          key: ValueKey('s$tries-$i'),
          opts: q.opts,
          ans: q.ans,
          picked: ok == null ? null : picked,
          onPick: (k) => _answer(pick: k),
        )
      else if (!q.open)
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
          hint: q.kind == QKind.dict ? t.lsDictHint : t.lsHint,
          talk: q.kind == QKind.surprise && lessonCanTalk(),
          ask: q.ask.isEmpty || q.kind == QKind.picBuild
              ? null
              : AnswerAsk(q.ask,
                  who: q.kind == QKind.reply || q.kind == QKind.surprise ? (q.task?.who ?? l.other) : null,
                  hanzi: q.kind == QKind.reply || q.kind == QKind.surprise,
                  sub: q.sub),
          onAnswer: (x, {spoken = false, score = 0}) => _answer(s: x, spoken: spoken),
        ),
      if (choice)
        // the room for what follows the answer is kept from the start: nothing on the page moves
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: 124 + 26 * (MediaQuery.textScalerOf(context).scale(1) - 1).clamp(0, 1)),
          child: ok == null ? Align(alignment: Alignment.bottomCenter, heightFactor: 1, child: _skip(context)) : _after(context),
        )
      else if (ok == null)
        _skip(context)
      else ...[
        if (_model(q) case final m?)
          // an open answer with an example (Kejutan's nreply): the example shows either way, named as one
          Verdict(
            ok: ok!,
            title: ok! ? t.lsRight : t.lsModel,
            label: ok! ? t.lsModel : null,
            zh: m.zh,
            py: _subAid(q) == Aid.always ? m.py : null,
            tr: m.trIn(app.lang),
            note: helped.contains(i) ? (ok! ? t.lsAidUsed : '${t.lsAidUsed} ${t.lsLater}') : (ok! ? null : t.lsLater),
          )
        else if (q.kind == QKind.picHear)
          // the line heard, now shown, with its meaning; the picked picture is already marked
          Verdict(
            ok: ok!,
            title: ok! ? t.lsRight : t.lsRightIs,
            zh: ok! ? q.say : rightOf(q),
            py: ok! || q.w == null ? null : q.w!.p,
            tr: ok! || q.w == null || app.m1(q.w!).isEmpty ? q.sub : app.m1(q.w!),
            note: ok! ? null : t.lsLater,
          )
        else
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

  Widget _skip(BuildContext context) => Center(
    child: Press(
      onTap: () => _answer(skip: true),
      label: app.t.lsSkipQ,
      child: Hit48(Text(app.t.lsSkipQ, style: F.s(16, c: Th.of(context).p.soft))),
    ),
  );

  /// under the choices once answered: right, or what is right and what it means; the way on
  Widget _after(BuildContext context) {
    final p = Th.of(context).p;
    final t = app.t;
    final w = q.w;
    final right = rightOf(q);
    final sub = helped.contains(i)
        ? (ok! ? t.lsAidUsed : '${t.lsAidUsed} ${t.lsLater}')
        : w != null
        ? '${w.h} ${w.p}, ${app.m1(w)}'
        : (ok! ? '' : app.dna.backLater);
    return SpringIn(
      child: Semantics(
        liveRegion: true,
        container: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 2, 6, 4),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(ok! ? t.lsRight : '${t.lsRightIs}: $right', style: F.s(17, w: FontWeight.w800, c: ok! ? p.good : p.fg, h: 1.3)),
                      if (sub.isNotEmpty) Text(sub, style: F.s(16, c: p.soft, h: 1.35)),
                    ],
                  ),
                  if (ok!) Positioned(left: -14, top: -12, child: Burst(color: p.good)),
                ],
              ),
            ),
            LMain(label: t.lsNext, onTap: _next),
          ],
        ),
      ),
    );
  }

  /// the example answer an open question shows after it was answered (Kejutan's `nreply:`), or null
  LLine? _model(QItem x) => switch (x.kind) {
    QKind.surprise when (x.task?.model.zh ?? '').isNotEmpty => x.task!.model,
    // a picture + word: any sentence of its own that says both is right, so the model shows as an example
    QKind.picBuild => l.block.picBuild?.model,
    _ => null,
  };

  /// Kejutan: a big play button first; the line (and the answer box) once it was heard, or at once without a voice
  Widget _surpriseLine(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final can = lessonCanHear();
    final shown = !can || heard.contains(surpriseKey + i) || ok != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (can)
          Center(
            child: Press(
              onTap: () {
                lessonSay(q.say);
                setState(() => heard.add(surpriseKey + i));
              },
              label: t.lsSurpriseHear,
              child: Container(
                width: 104,
                height: 104,
                decoration: BoxDecoration(color: p.sky.primary, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: Icon2(I.speaker, size: 44, color: p.sky.onPrimary),
              ),
            ),
          ),
        if (!shown) ...[
          const SizedBox(height: 6),
          Text(t.lsSurpriseHear, textAlign: TextAlign.center, style: F.s(13.5, c: p.soft)),
        ] else ...[
          const SizedBox(height: 10),
          Bubble(
            who: q.task?.who ?? l.other,
            zh: q.ask,
            tr: q.sub,
            showPy: false,
            showTr: _subAid(q) == Aid.always || shownTr.contains(i),
          ),
        ],
      ],
    );
  }

  /// [line] with [word] blanked
  String _blank(String line, String word) => word.isEmpty ? line : line.replaceFirst(word, '＿' * word.runes.length);

  /// the question's second line under its aid: shown, behind a tap, or left out
  List<Widget> _sub(BuildContext context) {
    final p = Th.of(context).p;
    final a = _subAid(q);
    if (q.sub.isEmpty) return const [];
    // a surprise is heard first: nothing of it shows before its line was played
    if (q.kind == QKind.surprise && ok == null && lessonCanHear() && !heard.contains(surpriseKey + i)) return const [];
    // these show the line's second line in their own bubble or phone, so only the tap to open it comes here
    final inBubble = q.kind == QKind.reply || q.kind == QKind.surprise || q.kind == QKind.msg;
    final text = Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(q.sub, style: F.s(17, c: p.soft, h: 1.35)),
    );
    if (a == null) return inBubble ? const [] : [text];
    final isPy = q.kind == QKind.mean || q.kind == QKind.msg;
    final opened = isPy ? shownPy : shownTr;
    if (a == Aid.always || opened.contains(i)) return inBubble ? const [] : [text];
    if (a == Aid.none || ok != null) return const [];
    final r = _reveal(context, i, hasPy: isPy, hasTr: !isPy, item: i);
    return [if (r != null) Align(alignment: Alignment.centerLeft, child: r)];
  }

  /// 仿: one line at a time, large (mock a1): who says it, the line with what went wrong marked in it, the score of the
  /// best try, and the microphone at the thumb. At HSK 4–6 the other person's line stands small above yours.
  /// (the line, and what stands on the bottom edge)
  (List<Widget>, List<Widget>) _shadow(BuildContext context) {
    final p = Th.of(context).p;
    final t = app.t, dn = app.dna;
    final d = _lineOf(q.ask);
    final b = best[i];
    final n = said[i] ?? 0;
    final canTalk = lessonCanTalk();
    final help = helped.contains(i);
    final passedNow = b != null && b >= ChapterQuiz.shadowPass && !help;
    final busy = typing || playing;
    final canHear = d == null ? lessonCanHear() : lineCanHear(d);
    final tries3 = triesOf[i] ?? 0;
    final mic = canTalk && !typing && !passedNow
        ? MicBar(
            mic: TiruMic(
              key: ValueKey('mic$tries-$i'),
              target: q.ask,
              big: true,
              note: n > 0 && !reviewing && tries3 <= tiruTries ? t.lsTryOf(tries3, tiruTries) : null,
              enabled: !busy,
              onScore: _said,
              poke: micPoke,
              onTrouble: _micTrouble,
            ),
            onHear: canHear ? () => _sayLine(replay: true) : null,
          )
        : null;
    final pd = d == null || typing ? null : _partnerOf(d);
    final gap = ((widget.room - 560) * .3).clamp(0.0, 96.0);
    return (
      [
        SizedBox(height: gap),
        SpringIn(
          key: ValueKey('cur$tries-$i-$typing'),
          child: SayLine(
            seal: reviewing || given ? '回' : stageSeals[s.index],
            ask: d == null
                ? _ask()
                : d.learner
                ? dn.yourPart
                : dn.repeatAfter(castLabel(app, l.talkWhoFor(d.talkId))),
            zh: typing ? null : q.ask,
            py: _visible(pyAid, shownPy, i) ? (d?.py ?? q.sub) : null,
            tr: _visible(trAid, shownTr, i) ? d?.tr : null,
            ok: passedNow ? null : lastOk,
            onWord: _wordHelp(i),
            reveal: typing || d == null ? null : _reveal(context, i, hasPy: d.py.isNotEmpty, hasTr: d.tr.isNotEmpty, item: i),
            before: pd == null
                ? null
                : Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: Row(
                      children: [
                        Avatar(l.talkWhoFor(pd.talkId), size: 34),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(pd.zh, locale: const Locale('zh', 'CN'), style: F.s(20, family: F.hz, c: p.fg, h: 1.35)),
                              Text(t.lsPartner, style: F.s(14, c: p.soft)),
                            ],
                          ),
                        ),
                        if (lineCanHear(pd))
                          Press(
                            onTap: () => lessonSay(pd.zh, py: pd.py, talkId: pd.talkId, turn: pd.turn, part: pd.part),
                            label: t.listen,
                            child: Hit48(Icon2(I.speaker, size: 20, color: Th.of(context).acc)),
                          ),
                      ],
                    ),
                  ),
          ),
        ),
        if (b != null)
          SayScore(
            score: b,
            passed: passedNow,
            again: sayAgain(q.ask, lastOk, lastTone),
            note: help ? t.lsAidUsed : (!passedNow && mayCarry ? t.lsCarryNote(b) : null),
          ),
      ],
      [
        if (!canTalk) ...[
          _line2(context, t.lsNoMic),
          LMain(label: t.lsFollowed, onTap: typing ? null : () => _lineDone(followed: true)),
        ] else if (passedNow)
          LMain(label: t.lsNext, onTap: _lineDone)
        else ...[
          ?mic,
          if (micCard) ...[
            // plan v10.3: the microphone does not work. First: allow it and try again; from the second failure the line
            // can be heard and repeated without a score (the microphone can still be tried once more)
            Semantics(
              liveRegion: true,
              container: true,
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(t.lsMicTrouble, textAlign: TextAlign.center, style: F.s(16, w: FontWeight.w800, c: p.fg, h: 1.35)),
              ),
            ),
            if (canFollow) ...[
              LMain(label: t.lsFollowNoScore, onTap: busy ? null : _followNoScore),
              QuietLink(t.lsMicOnceMore, onTap: busy ? null : () => setState(() => micPoke++)),
            ] else
              LMain(label: t.lsMicAllow, onTap: busy ? null : () => setState(() => micPoke++)),
          ] else if (mic != null)
            n == 0
                ? Center(
                    child: Press(
                      onTap: _lineDone,
                      label: t.lsSkipQ,
                      child: Hit48(Text(t.lsSkipQ, style: F.s(16, c: p.soft))),
                    ),
                  )
                : QuietLink(mayCarry ? t.lsCarry : t.lsNext, onTap: _lineDone),
        ],
      ],
    );
  }

  // ---------------------------------------------------------------- the result and the explanations

  Widget _result(BuildContext context) {
    final t = app.t, d = app.dna;
    final n = quiz.items.length;
    final tiru = s == LStage.tiru;
    final wrong = [for (var k = 0; k < n; k++) if (quiz.first[k] != true) k];
    final say = reviewing || given
        ? (passed ? t.lsReviewGood : t.lsReviewAgain)
        : passed
        ? t.lsResPass
        : tiru
        ? t.lsLinesLeft(open.length)
        : d.moreToPass(need - right);
    final sub = given
        ? t.lsResScore(right, n)
        : reviewing || passed
        ? '$_name: ${t.lsResScore(right, n)}'
        : tiru
        ? t.lsPassTiru
        : d.rightNeed(_name, right, n, need);
    LTrap? trapOf(int k) => (_owner[quiz.items[k]] ?? l).trap;
    final canRead = s == LStage.pola && !passed && !reviewing && l.pattern != null;
    final body = _fixed(
      top: [
        SkySay(say, sub: sub),
        if (tiru && followedLines.isNotEmpty) _line2(context, t.lsNoScoreN(followedLines.length)),
        if (tiru && passed && carried.isNotEmpty) _line2(context, t.lsCarriedN(carried.length)),
        if (wrong.isNotEmpty)
          CalmList([
            for (final k in wrong)
              _Why(
                x: quiz.items[k],
                yours: answered[k] ?? '',
                right: rightOf(quiz.items[k]),
                p: (_owner[quiz.items[k]] ?? l).pattern,
                // the chapter's own warning explains the question made from it
                why: switch (trapOf(k)) {
                  final x? when quiz.items[k].why.isEmpty && quiz.items[k].opts.contains(x.right) => x.whyIn(app.lang),
                  _ => quiz.items[k].why,
                },
              ),
          ]),
        if (wrong.isNotEmpty && !reviewing) _line2(context, d.backLater),
        const SizedBox(height: 16),
      ],
      low: [
        if (reviewing) ...[
          if ((widget.moreLeft?.call() ?? 0) case final m when m > 0 && widget.onMore != null) ...[
            LMain(label: app.mapc.moreRound(math.min(m, ReviewQueue.perRound)), onTap: widget.onMore!),
            QuietLink(t.lsReviewDone, onTap: widget.onNext),
          ] else
            LMain(label: t.lsReviewDone, onTap: widget.onNext),
        ]
        else if (given)
          LMain(label: t.lsToEnd, onTap: widget.onNext)
        else if (passed)
          LMain(label: widget.last ? t.lsToEnd : t.lsGoNext, onTap: widget.onNext)
        else
          LMain(label: tiru ? t.lsRedoLines(open.length) : d.redoStep, onTap: _retry),
        if (canRead) QuietLink(d.readAgain, onTap: _readAgain),
      ],
    );
    if (!passed || given) return body;
    // a passed stage rains a little paper over its result (plan v8 E); nothing with calm motion
    return Stack(
      clipBehavior: Clip.none,
      children: [
        body,
        Positioned(left: 0, right: 0, top: 0, height: confettiDp, child: Confetti(seed: s.index + tries)),
      ],
    );
  }

  Widget _line2(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.fromLTRB(6, 8, 6, 8),
    child: Text(text, style: F.s(14, c: Th.of(context).p.soft, h: 1.4)),
  );

  /// 法: back to the pattern's card; its button starts the questions again
  void _readAgain() {
    _retry();
    app.stopSpeaking();
    setState(() => phase = StagePhase.card);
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
      scale: .985,
      label: '${w.h}, ${w.p}, ${app.m1(w)}',
      child: Container(
        constraints: const BoxConstraints(minHeight: 60),
        padding: const EdgeInsets.fromLTRB(20, 8, 16, 8),
        child: Row(
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 68),
              child: Text(w.h, locale: const Locale('zh', 'CN'), style: F.s(25, family: F.hz, w: FontWeight.w700, c: p.fg, h: 1.3)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(app.m1(w), maxLines: 2, overflow: TextOverflow.ellipsis, style: F.s(16, w: FontWeight.w700, c: p.fg, h: 1.3)),
                  Text(w.p, style: F.s(14, c: p.soft, h: 1.35)),
                ],
              ),
            ),
            if (lessonCanHear()) Icon2(I.speaker, size: 20, color: p.soft),
          ],
        ),
      ),
    );
  }
}

/// one wrong answer explained: what was asked, the right sentence (the pattern's words in the accent), its own reason;
/// where there is no reason of its own nothing is said (no line that fits every question)
class _Why extends StatelessWidget {
  final QItem x;
  final String yours, right, why;
  final GPoint? p;
  const _Why({required this.x, required this.yours, required this.right, this.why = '', this.p});
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final t = app.t;
    final ask = x.kind == QKind.listen ? '' : (x.kind == QKind.picHear ? x.say : (x.kind == QKind.shadow ? '' : x.ask));
    final askHan = ask.runes.any((r) => isHan(String.fromCharCode(r)));
    final hanRight = right.runes.any((r) => isHan(String.fromCharCode(r)));
    final w = x.w;
    final lines = x.kind == QKind.shadow ? (yours.isEmpty ? t.lsNoAns : t.lsLineScore(int.tryParse(yours) ?? 0)) : '';
    // a word's own meaning is its reason; one already shown as the answer is not said twice
    final word = w == null || right.contains(app.m1(w)) ? '' : app.dna.meansThat('${w.h} (${w.p})', app.m1(w));
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 18, 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (x.kind == QKind.see)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: SizedBox(width: 160, child: StoryPic(x.claim, radius: 14)),
              ),
            if (ask.isNotEmpty) Text(ask, style: F.s(16, family: askHan ? F.hz : F.ui, c: p.soft, h: 1.4)),
            if (this.p != null && hanRight && ChapterQuiz.partOf(x.kind) == 3)
              KeyLine(right, this.p!, size: 20)
            else
              Text(right, style: F.s(hanRight ? 20 : 17, family: hanRight ? F.hz : F.ui, w: FontWeight.w700, c: p.fg, h: 1.4)),
            if (lines.isNotEmpty) Text(lines, style: F.s(14, c: p.soft, h: 1.4)),
            if (why.isNotEmpty || word.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(why.isNotEmpty ? why : word, style: F.s(16, c: p.fg, h: 1.4)),
              ),
          ],
        ),
      ),
    );
  }
}

/// the score of a line said back: a plain number out of 100 in a ring whose colour is its band (80+ good, 60+ near,
/// below not yet), nothing that moves (Josh, 20 Dec 2026: "langsung nilainya 1-100, tanpa ada animasi")
class TiruScore extends StatelessWidget {
  /// 1–100 (plan v10.3: never 0); null = said without a score ("–")
  final int? score;
  final bool small;
  const TiruScore(this.score, {super.key, this.small = false});
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final sc = score?.clamp(1, 100);
    final c = sc == null ? p.fgA(.3) : (sc >= ChapterQuiz.shadowPass ? p.good : (sc >= LessonGrader.shadowHard ? p.gold : p.bad));
    final d = small ? 36.0 : 64.0;
    return Semantics(
      label: sc == null ? app.t.lsNoScore : app.t.lsLineScore(sc),
      excludeSemantics: true,
      child: SizedBox(
        width: d,
        height: d,
        child: CustomPaint(
          painter: _ScoreRing(sc == null ? 1 : sc / 100, c, p.fgA(p.dark ? .2 : .1), small ? 3 : 6),
          child: Center(
            child: Text(sc == null ? '–' : '$sc', textScaler: TextScaler.noScaling, style: F.s(small ? 14 : 20, w: FontWeight.w800, c: p.fg)),
          ),
        ),
      ),
    );
  }
}

class _ScoreRing extends CustomPainter {
  final double v, w;
  final Color c, track;
  const _ScoreRing(this.v, this.c, this.track, this.w);
  @override
  void paint(Canvas cv, Size z) {
    final r = Rect.fromLTWH(w / 2, w / 2, z.width - w, z.height - w);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round;
    cv.drawArc(r, 0, math.pi * 2, false, paint..color = track);
    cv.drawArc(r, -math.pi / 2, math.pi * 2 * v, false, paint..color = c);
  }

  @override
  bool shouldRepaint(_ScoreRing o) => o.v != v || o.c != c || o.track != track || o.w != w;
}

/// a page that is read: [top] scrolls, [low] rests on the bottom edge. It goes to the edges of the window, so nothing
/// is cut at its sides
class RestPage extends StatelessWidget {
  final double room;
  final List<Widget> top, low;
  const RestPage({super.key, required this.room, required this.top, required this.low});
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final full = MediaQuery.sizeOf(context).width;
    return SizedBox(
      height: room,
      child: LayoutBuilder(
        builder: (context, box) {
          final side = math.max(0.0, (full - box.maxWidth) / 2);
          return OverflowBox(
            minWidth: full,
            maxWidth: full,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: HeadScroll(
                    padding: EdgeInsets.fromLTRB(side, 0, side, 28),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: top),
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: p.bg,
                    boxShadow: [BoxShadow(color: p.bg, blurRadius: 14, spreadRadius: 4, offset: const Offset(0, -4))],
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: side),
                    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: low),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// the microphone of a line: one tap listens, a second (or the pause at the end) stops; red while it listens with
/// one line of text, no sound level and no words appearing. Listens 4 s + 0.45 s a character, 30 s at most
/// (15 s cut the longest HSK 5–6 lines short, audit 22 Dec 2026).
class TiruMic extends StatefulWidget {
  final String target;
  final bool enabled, small;

  /// the page's own microphone (84 dp, its line of text under it); [note] stands there while nothing else is to say
  final bool big;
  final String? note;
  final void Function(int score, SpeakResult r) onScore;

  /// the microphone could not be used: refused, no recognizer, or the recognizer failed. A try where nothing was
  /// heard is not trouble (QA R-M1): it shows "nothing heard, try again" and stays a try
  final VoidCallback? onTrouble;

  /// recognizer errors after which nothing could be heard at all: the offline model failed (-1), the audio input
  /// failed (3, ERROR_AUDIO), the permission was taken away (9). No match (7), silence (6) and a stop (5) are not.
  static const brokenErrs = {'-1', '3', '9'};

  /// a new value starts listening (the mic card's "try again")
  final int poke;
  const TiruMic({
    super.key,
    required this.target,
    required this.onScore,
    this.onTrouble,
    this.poke = 0,
    this.enabled = true,
    this.small = false,
    this.big = false,
    this.note,
  });

  /// how long it listens for [target]
  static int limitMs(String target) => math.min(30000, 4000 + 450 * target.runes.where((r) => isHan(String.fromCharCode(r))).length);

  @override
  State<TiruMic> createState() => _TiruMicState();
}

class _TiruMicState extends State<TiruMic> {
  bool busy = false, nothing = false;
  String err = '';

  @override
  void initState() {
    super.initState();
    unawaited(app.prepareSpeech());
  }

  @override
  void didUpdateWidget(TiruMic old) {
    super.didUpdateWidget(old);
    if (widget.poke != old.poke && !busy) _tap();
  }

  @override
  void dispose() {
    if (busy) Native.I.listenStop();
    super.dispose();
  }

  Future<void> _tap() async {
    if (busy) {
      Hx.tick();
      Native.I.listenStop();
      return;
    }
    app.stopSpeaking();
    setState(() {
      busy = true;
      nothing = false;
      err = '';
    });
    final r = await app.hear(widget.target, limitMs: TiruMic.limitMs(widget.target), onEvent: (ev) {
      if (ev['t'] == 'err') err = '${ev['v']}';
    });
    if (!mounted) return;
    setState(() => busy = false);
    if (r == null) {
      // refused, or the phone cannot listen (a stop or a pause says nothing)
      if (app.micBlocked || !app.canListen) widget.onTrouble?.call();
      return;
    }
    if (r.heard.isEmpty) {
      setState(() => nothing = true);
      if (TiruMic.brokenErrs.contains(err)) widget.onTrouble?.call();
      return;
    }
    // something was heard: the plain score runs 1–100 (Josh, 20 Dec 2026)
    final sc = math.max(1, speakScore(r, widget.target));
    sc >= ChapterQuiz.shadowPass ? Hx.ok() : Hx.no();
    widget.onScore(sc, r);
  }

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final d = widget.small ? 44.0 : (widget.big ? 84.0 : 52.0);
    final on = widget.enabled || busy;
    final fill = widget.small ? Colors.transparent : (busy ? p.bad : (on ? p.sky.primary : p.fgA(.14)));
    final ink = widget.small ? (busy ? p.bad : th.acc) : (on ? p.sky.onPrimary : p.soft);
    final btn = Press(
      onTap: on ? _tap : null,
      label: busy ? t.lsRec : t.lsSay,
      child: SizedBox(
        width: d + (widget.big ? 16 : 4),
        height: d + (widget.big ? 16 : 4),
        child: Center(
          child: Container(
            width: d,
            height: d,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: fill,
              shape: BoxShape.circle,
              border: widget.small ? Border.all(color: busy ? p.bad : th.acc, width: 1.5) : null,
              // a ring of its own colour: the one thing to press on the page
              boxShadow: widget.big ? [BoxShadow(color: fill.withValues(alpha: fill.a * .16), spreadRadius: 8)] : null,
            ),
            child: Icon2(busy ? I.pause : I.mic, size: widget.small ? 20 : (widget.big ? 36 : 24), color: ink),
          ),
        ),
      ),
    );
    if (widget.small) return btn;
    if (widget.big) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          btn,
          const SizedBox(height: 8),
          Semantics(
            liveRegion: busy || nothing,
            child: Text(
              busy ? t.lsRec : (nothing ? speakErrText(err) : (widget.note ?? t.lsSay)),
              textAlign: TextAlign.center,
              style: F.s(16, w: busy || nothing ? FontWeight.w700 : FontWeight.w500, c: busy ? p.bad : p.soft, h: 1.35),
            ),
          ),
        ],
      );
    }
    return Row(
      children: [
        btn,
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            busy ? t.lsRec : (nothing ? speakErrText(err) : t.lsSay),
            style: F.s(13.5, w: busy || nothing ? FontWeight.w700 : FontWeight.w500, c: busy ? p.bad : p.soft, h: 1.35),
          ),
        ),
      ],
    );
  }
}

/// a pairing: the words on the left, their meanings mixed on the right; a tap on a word, then on a meaning, pairs
/// them (a tap on a paired word frees it). [onDone] gets, per word in order, whether its pair is right.
class MatchBox extends StatefulWidget {
  final List<Word> words;
  final int seed;
  final bool enabled;
  final void Function(List<bool> right) onDone;
  const MatchBox({super.key, required this.words, required this.onDone, this.seed = 0, this.enabled = true});
  @override
  State<MatchBox> createState() => _MatchBoxState();
}

class _MatchBoxState extends State<MatchBox> {
  late final List<int> order = List.generate(widget.words.length, (k) => k)..shuffle(math.Random(widget.seed));

  /// word index → meaning index (into [order]'s words)
  final pair = <int, int>{};
  int? left;

  void _tapLeft(int k) {
    if (!widget.enabled) return;
    Hx.tick();
    setState(() {
      if (pair.containsKey(k)) {
        pair.remove(k);
        left = null;
      } else {
        left = k;
      }
    });
  }

  void _tapRight(int m) {
    if (!widget.enabled || left == null || pair.containsValue(m)) return;
    Hx.tick();
    setState(() {
      pair[left!] = m;
      left = null;
    });
    if (pair.length == widget.words.length) {
      widget.onDone([for (var k = 0; k < widget.words.length; k++) pair[k] == k]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final done = !widget.enabled;
    Widget cell(String text, {required bool hz, required bool on, required bool used, Color? edge, VoidCallback? onTap}) =>
        Press(
          onTap: onTap,
          label: text,
          selected: on,
          child: Container(
            constraints: BoxConstraints(minHeight: math.max(lessonTap + 4, (AnsRoom.of(context) ?? 0) - 8)),
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            alignment: Alignment.centerLeft,
            decoration: BoxDecoration(
              color: on ? Color.alphaBlend(th.acc.withValues(alpha: .14), p.cardC) : p.cardC,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: edge ?? (on || used ? th.acc : p.line), width: on ? 2 : 1),
            ),
            child: Text(
              text,
              style: hz ? F.s(25, family: F.hz, w: FontWeight.w600, c: p.fg) : F.s(16, w: FontWeight.w600, c: p.fg, h: 1.3),
            ),
          ),
        );
    String tag(int k) => pair[k] == null ? '' : '${pair.keys.toList().indexOf(k) + 1}';
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            children: [
              for (var k = 0; k < widget.words.length; k++)
                cell(
                  pair[k] == null ? widget.words[k].h : '${widget.words[k].h}  ${tag(k)}',
                  hz: true,
                  on: left == k,
                  used: pair.containsKey(k),
                  edge: done ? (pair[k] == k ? p.good : p.bad) : null,
                  onTap: () => _tapLeft(k),
                ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            children: [
              for (final m in order)
                cell(
                  pair.containsValue(m)
                      ? '${app.m1(widget.words[m])}  ${tag(pair.entries.firstWhere((e) => e.value == m).key)}'
                      : app.m1(widget.words[m]),
                  hz: false,
                  on: false,
                  used: pair.containsValue(m),
                  onTap: () => _tapRight(m),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// a quick round: one meaning question after another, no feedback in between; [onDone] gets right/wrong per question
class SpeedBox extends StatefulWidget {
  final List<QItem> parts;
  final bool enabled;
  final void Function(List<bool> right) onDone;
  const SpeedBox({super.key, required this.parts, required this.onDone, this.enabled = true});
  @override
  State<SpeedBox> createState() => _SpeedBoxState();
}

class _SpeedBoxState extends State<SpeedBox> {
  int k = 0;
  final got = <bool>[];

  void _pick(int x) {
    if (!widget.enabled || k >= widget.parts.length) return;
    got.add(x == widget.parts[k].ans);
    if (got.length == widget.parts.length) {
      widget.onDone(List.of(got));
      setState(() {});
      return;
    }
    setState(() => k++);
  }

  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final at = math.min(k, widget.parts.length - 1);
    final q = widget.parts[at];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('${at + 1} / ${widget.parts.length}', textAlign: TextAlign.center, style: F.s(14, w: FontWeight.w700, c: p.soft)),
        Text(q.ask, textAlign: TextAlign.center, style: F.s(52, raw: true, family: F.hz, w: FontWeight.w700, c: p.fg, h: 1.3)),
        const SizedBox(height: 16),
        Choices(
          key: ValueKey('sp$at'),
          opts: q.opts,
          ans: q.ans,
          picked: null,
          hanzi: false,
          onPick: _pick,
        ),
      ],
    );
  }
}

/// the pattern's line in pieces with a gap before, between and after them: a tap on a gap puts the key word there
class DropBox extends StatelessWidget {
  final List<String> pieces;
  final String word;
  final int? picked;
  final int right;
  final void Function(int gap) onPick;
  const DropBox({super.key, required this.pieces, required this.word, required this.right, required this.onPick, this.picked});
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    Widget gap(int k) {
      final chosen = picked == k;
      final edge = picked == null ? th.acc : (k == right ? p.good : (chosen ? p.bad : p.line));
      return Press(
        onTap: picked == null ? () => onPick(k) : null,
        label: '${t.lsGapHere} ${k + 1}',
        child: Container(
          constraints: const BoxConstraints(minWidth: lessonTap, minHeight: lessonTap),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: chosen ? Color.alphaBlend(th.acc.withValues(alpha: .14), p.cardC) : null,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: edge, width: 1.5),
          ),
          child: Align(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              chosen || (picked != null && k == right) ? word : '＋',
              style: F.s(chosen || (picked != null && k == right) ? 20 : 16, family: F.hz, w: FontWeight.w700, c: th.acc),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Wrap(
        spacing: 6,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (var k = 0; k <= pieces.length; k++) ...[
            gap(k),
            if (k < pieces.length) Text(pieces[k], style: F.s(21, family: F.hz, c: p.fg)),
          ],
        ],
      ),
    );
  }
}
