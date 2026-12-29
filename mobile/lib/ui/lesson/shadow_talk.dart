/// "Latihan bicara" (plan v10.4, mockup approved by Josh 21 Dec 2026): one HSK 1–3 conversation shadowed line by
/// line, both speakers, with the parts of 仿 Tiru: the line plays (slower), then the microphone; a plain score
/// 1–100; 80 and up moves on by itself after 1.4 s (not with TalkBack); under 80 the learner tries again or goes on,
/// and the line comes back in the review queue (回). The tone mark and the sound tip show only after a try. A
/// microphone that cannot be used shows the card of plan v10.3 and, from its second failure on a line, the line can
/// be said without a score. Aids by level as in the lesson (HSK 3: a tap on pinyin or meaning is help, so the line
/// comes back in 回 even at 80+). The end card gives the average (lines without a score left out) and the lines that
/// come back, and the best average is kept for the chapter sheet (`note['sh']`).
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/app.dart';
import '../../app/chapter_quiz.dart';
import '../../app/haptics.dart';
import '../../app/lesson/aids.dart';
import '../../app/lesson/grade.dart';
import '../../app/lesson/review_queue.dart';
import '../../app/shadow.dart';
import '../../app/speech.dart' show SpeakResult;
import '../../app/voice_pack.dart';
import '../../app/syllabus.dart' show SyllabusChapter;
import '../../data/words.dart';
import '../calm_kit.dart';
import '../glass.dart';
import '../icons.dart';
import '../kit.dart' show RoundBtn;
import '../lesson.dart' show StageHead;
import '../live.dart' show askLeave, lowRoom;
import '../sky.dart' show PaintedSky;
import '../theme.dart';
import '../py_scope.dart';
import 'common.dart';
import 'say_line.dart';
import 'stage_flow.dart' show RestPage, StageScreenState, StageView, TiruMic, TiruScore;

/// opens [talk] of [ch] over the chapter sheet; [onDone] runs when it is closed (the sheet shows the new best)
Future<void> openShadowTalk(BuildContext context, SyllabusChapter ch, ShadowTalk talk, {VoidCallback? onDone}) async {
  await Navigator.of(context).push<void>(
    MaterialPageRoute(
      settings: const RouteSettings(name: 'shadow_talk'),
      builder: (_) => ShadowTalkScreen(ch: ch, talk: talk),
    ),
  );
  onDone?.call();
}

class ShadowTalkScreen extends StatefulWidget {
  final SyllabusChapter ch;
  final ShadowTalk talk;
  const ShadowTalkScreen({super.key, required this.ch, required this.talk});
  @override
  State<ShadowTalkScreen> createState() => ShadowTalkScreenState();
}

@visibleForTesting
class ShadowTalkScreenState extends State<ShadowTalkScreen> {
  ShadowTalk get talk => widget.talk;
  int get level => widget.ch.level;

  /// the line being said; [done] once every line is through (the end card)
  int i = 0;
  bool done = false;

  /// per line: the best score, the tries, said without a score, help opened (HSK 3), aids opened, played
  final best = <int, int>{}, said = <int, int>{};
  final followed = <int>{}, helped = <int>{}, shownPy = <int>{}, shownTr = <int>{}, heard = <int>{};

  /// the lines that come back in 回 (said under 80, helped, or without a score)
  final back = <int>{};

  /// the microphone could not be used (plan v10.3, QA R-M1: per line; while it stays refused, every line)
  final lineFails = <int, int>{};
  int micDown = 0, micPoke = 0;

  /// tries in a row in which nothing was heard: from [silentMost] on, a line may be said without a score (a phone whose
  /// microphone or recognizer stays silent without an error held the learner here for good, QA M6, 29 Dec 2026)
  int silent = 0;
  bool playing = false;

  /// the last try: per character heard right, and heard in its syllable with another tone
  List<bool>? lastOk, lastTone;
  Timer? _auto;
  int _pace = 0;

  /// the words graded on the first try of each line, once a day per talk (as 仿 Tiru)
  late final bool grading = !ShadowMarks.practisedToday(app, talk.id);

  static const autoNextMs = 1400;
  static const failsToFollow = 2;

  ShadowLine get line => talk.lines[i];
  Aid get pyAid => pinyinAid(level);
  Aid get trAid => meaningAid(level);

  bool get _micGone => app.micBlocked || !app.canListen || app.listenBroke;
  bool get micCard => (lineFails[i] ?? 0) > 0 || _micGone && micDown > 0;
  bool get canFollow =>
      !lessonCanTalk() || (lineFails[i] ?? 0) >= failsToFollow || _micGone && micDown >= failsToFollow;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _play());
  }

  @override
  void dispose() {
    _pace++;
    _auto?.cancel();
    lessonStopAudio();
    super.dispose();
  }

  /// a line's recording, time-stretched when slow, never pitch-shifted
  Future<void> _say(ShadowLine l, {bool slow = true}) => VoicePack.instance.playClip(l.clip, slow: slow);

  bool _canHear(ShadowLine l) => app.canSpeak() && VoicePack.instance.hasClip(l.clip);

  /// plays the line (slower), then the microphone opens
  Future<void> _play() async {
    if (!mounted || done || talk.lines.isEmpty || i >= talk.lines.length) return;
    final run = ++_pace;
    if (!_canHear(line)) {
      setState(() => heard.add(i));
      return;
    }
    setState(() => playing = true);
    try {
      await _say(line);
    } finally {
      if (mounted && run == _pace) {
        setState(() {
          playing = false;
          heard.add(i);
        });
      }
    }
  }

  void _micTrouble() => setState(() {
        lineFails[i] = (lineFails[i] ?? 0) + 1;
        micDown++;
      });

  /// a try: the first one of the line grades its words (once a day per talk); the best counts; 80+ moves on
  void _said(int score, SpeakResult r) {
    if (done || talk.lines.isEmpty || i >= talk.lines.length) return;
    lastOk = r.ok;
    lastTone = r.toneOff;
    silent = 0;
    final n = (said[i] ?? 0) + 1;
    said[i] = n;
    if (n == 1) ReviewQueue.micWorks(app);
    if (n == 1 && grading) LessonGrader(app).shadow(_wordsIn(line.zh), score);
    best[i] = (best[i] ?? 0) > score ? best[i]! : score;
    setState(() {});
    if (score >= ChapterQuiz.shadowPass && !helped.contains(i) && !MediaQuery.accessibleNavigationOf(context)) {
      final at = i;
      _auto?.cancel();
      _auto = Timer(const Duration(milliseconds: autoNextMs), () {
        if (mounted && !done && i == at && !helped.contains(at)) _next();
      });
    }
  }

  /// the chapter's words said in [zh] (longest first, no word inside a longer one)
  List<Word> _wordsIn(String zh) {
    final out = <Word>[];
    for (final w in [...widget.ch.words]..sort((x, y) => y.h.length - x.h.length)) {
      if (zh.contains(w.h) && !out.any((o) => o.h.contains(w.h))) out.add(w);
    }
    return out;
  }

  bool _following = false;

  /// said without a score (no microphone): it goes on and comes back in three days
  Future<void> _follow() async {
    if (_following || done || talk.lines.isEmpty || i >= talk.lines.length) return;
    final at = i;
    setState(() => _following = true);
    try {
      if (_canHear(line)) await _say(line);
      if (!mounted || done || i != at) return;
      followed.add(i);
      _next();
    } finally {
      if (mounted) setState(() => _following = false);
    }
  }

  /// the line is through: under 80 or helped, it comes back in 回 tomorrow; without a score, in three days
  void _next() {
    if (done || talk.lines.isEmpty || i >= talk.lines.length) return;
    _auto?.cancel();
    final k = i;
    if (followed.contains(k)) {
      back.add(k);
      shadowLater(app, widget.ch.id, line);
    } else if ((best[k] ?? 0) < ChapterQuiz.shadowPass || helped.contains(k)) {
      back.add(k);
      shadowMissed(app, widget.ch.id, line);
    }
    lastOk = lastTone = null;
    if (k + 1 >= talk.lines.length) {
      final scored = [for (var x = 0; x < talk.lines.length; x++) if (!followed.contains(x) && best[x] != null) best[x]!];
      ShadowMarks.finished(app, talk.id, average);
      if (scored.isNotEmpty && back.isEmpty) Hx.seal();
      setState(() => done = true);
      return;
    }
    setState(() => i = k + 1);
    _play();
  }

  /// the average of the lines said with a score (null: none)
  int? get average {
    final s = [for (var x = 0; x < talk.lines.length; x++) if (!followed.contains(x) && best[x] != null) best[x]!];
    return s.isEmpty ? null : (s.reduce((a, b) => a + b) / s.length).round();
  }

  void _again() {
    _auto?.cancel();
    setState(() {
      i = 0;
      done = false;
      best.clear();
      said.clear();
      followed.clear();
      helped.clear();
      shownPy.clear();
      shownTr.clear();
      heard.clear();
      back.clear();
      lineFails.clear();
      micDown = silent = 0;
      lastOk = lastTone = null;
    });
    _play();
  }

  bool _visible(Aid a, Set<int> opened, int k) => switch (a) {
        Aid.always => true,
        Aid.afterHeard => heard.contains(k) || !_canHear(talk.lines[k]),
        Aid.tapFree || Aid.tapHelp => opened.contains(k),
        Aid.none => false,
      };

  void _open(Set<int> opened, int k, Aid a) => setState(() {
        opened.add(k);
        if (aidCosts(a, marked: true)) {
          _auto?.cancel();
          helped.add(k);
        }
      });

  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final t = app.t;
    final mq = MediaQuery.of(context);
    final hp = math.max(16.0, (mq.size.width - 680) / 2);
    final low = mq.padding.bottom + 16;
    // on the way with lines said: leaving asks first (the average would be lost)
    final asks = !done && (said.isNotEmpty || followed.isNotEmpty);
    return PyScope.forLevel(level, child: Builder(builder: (context) => PopScope(
      canPop: !asks,
      onPopInvokedWithResult: (did, _) {
        if (!did) askLeave(context, talk.lines.length - i, () => Navigator.of(this.context).pop());
      },
      child: Scaffold(
      backgroundColor: p.bg,
      body: Stack(
        children: [
          const Positioned.fill(child: PaintedSky(ask: true)),
          PaleSky(on: true, child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(hp, mq.padding.top + 10, hp, 0),
                child: done
                    ? Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: RoundBtn(icon: I.back, onTap: () => Navigator.of(context).maybePop(), label: t.shBack),
                      )
                    : StageHead(
                        view: StageView(slim: true, i: i + 1, n: talk.lines.length, part: i / talk.lines.length),
                        stages: const [],
                        passed: 0,
                        at: 0,
                        title: talk.titleIn(app.lang),
                        onClose: () => Navigator.of(context).maybePop(),
                        onOpen: (_) {},
                      ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) => HeadScroll(
                    padding: EdgeInsets.fromLTRB(hp, 8, hp, low),
                    child: done ? _end(context, box.maxHeight - 8 - low) : _run(context, box.maxHeight - 8 - low),
                  ),
                ),
              ),
            ],
          )),
        ],
      ),
      ),
    )));
  }

  bool _tapAid(Aid a) => a == Aid.tapFree || a == Aid.tapHelp;

  Widget _page(double room, List<Widget> top, List<Widget> low, {bool speak = false}) => room < 300 && !(speak && lowRoom(context))
      ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [...top, const SizedBox(height: 12), ...low])
      : RestPage(room: room, top: top, low: low, speak: speak);

  /// one line at a time, large, as 仿 Tiru (mock a1)
  Widget _run(BuildContext context, double room) {
    final t = app.t, d = app.dna;
    final n = said[i] ?? 0;
    final b = best[i];
    final help = helped.contains(i);
    final passedNow = b != null && b >= ChapterQuiz.shadowPass && !help;
    final last = i == talk.lines.length - 1;
    final tr = line.trIn(app.lang);
    final py2 = line.py.isNotEmpty && _tapAid(pyAid) && !shownPy.contains(i);
    final tr2 = tr.isNotEmpty && _tapAid(trAid) && !shownTr.contains(i);
    final can = _canHear(line);
    return _page(
      room,
      [
        SizedBox(height: ((room - 620) * .3).clamp(8.0, 72.0)),
        SpringIn(
          key: ValueKey('shl$i'),
          child: SayLine(
            mine: line.by != talk.lines.first.by,
            ask: last ? '${d.repeatAfter(talk.roleIn(line.by, app.lang))} · ${t.shLastLine}' : d.repeatAfter(talk.roleIn(line.by, app.lang)),
            zh: line.zh,
            py: _visible(pyAid, shownPy, i) ? line.py : null,
            tr: _visible(trAid, shownTr, i) ? tr : null,
            ok: passedNow ? null : lastOk,
            reveal: py2 || tr2
                ? Wrap(
                    spacing: 18,
                    children: [
                      if (py2) QuietLink(t.lsAidPy, left: true, onTap: () => _open(shownPy, i, pyAid)),
                      if (tr2) QuietLink(t.lsAidMean, left: true, onTap: () => _open(shownTr, i, trAid)),
                    ],
                  )
                : null,
          ),
        ),
        if (b != null)
          SayScore(
            score: b,
            passed: passedNow,
            again: sayAgain(line.zh, lastOk, lastTone),
            zh: line.zh,
            note: help ? t.shHelped : null,
            tip: n > 0 ? ShadowBook.cur?.tipFor(line, app.lang) : null,
          ),
      ],
      [
        if (!lessonCanTalk())
          LMain(label: t.lsFollowed, onTap: playing || _following ? null : _follow)
        else if (passedNow)
          LMain(label: t.lsNext, onTap: _next)
        else ...[
          MicBar(
            mic: TiruMic(
              key: ValueKey('shmic$i'),
              target: line.zh,
              big: true,
              enabled: !playing && heard.contains(i),
              onScore: _said,
              onTrouble: _micTrouble,
              onSilence: () => setState(() => silent++),
              poke: micPoke,
              note: playing ? t.shListen : null,
            ),
            onHear: can ? (playing ? () {} : _play) : null,
          ),
          if (micCard) ...[
            MicNote(t.lsMicTrouble),
            if (canFollow) ...[
              LMain(label: t.lsFollowNoScore, onTap: playing ? null : _follow),
              QuietLink(t.lsMicOnceMore, onTap: playing ? null : () => setState(() => micPoke++)),
            ] else
              LMain(label: t.lsMicAllow, onTap: playing ? null : () => setState(() => micPoke++)),
          ] else
            // under 80, or helped: the microphone is there to try again; going on meets the line again in 回
            SizedBox(
              height: 48,
              child: n > 0
                  ? QuietLink(t.shNextLater, onTap: _next)
                  : silent >= StageScreenState.silentMost
                  ? QuietLink(t.lsFollowNoScore, onTap: playing || _following ? null : _follow)
                  : null,
            ),
        ],
      ],
      speak: true,
    );
  }

  Widget _end(BuildContext context, double room) {
    final p = Th.of(context).p;
    final t = app.t;
    final avg = average;
    final backs = back.toList()..sort();
    return _page(
      room,
      [
        SkySay(t.shDone, sub: talk.titleIn(app.lang)),
        CalmList([
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Row(
              children: [
                TiruScore(avg),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(avg == null ? t.shAvgNone : t.shAvg, style: F.s(17, w: FontWeight.w800, c: p.fg, h: 1.3)),
                      Text(backs.isEmpty ? t.shAllPass : t.shToReview(backs.length), style: F.s(16, c: p.soft, h: 1.4)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          for (final k in backs)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 11, 16, 11),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          talk.lines[k].zh,
                          locale: const Locale('zh', 'CN'),
                          style: F.s(20, family: F.hz, w: FontWeight.w600, c: p.fg, h: 1.35),
                        ),
                        PyLine(talk.lines[k].zh, py: talk.lines[k].py),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  TiruScore(followed.contains(k) ? null : (best[k] ?? 1), small: true),
                ],
              ),
            ),
        ]),
      ],
      [
        LMain(label: t.shBack, onTap: () => Navigator.of(context).maybePop()),
        QuietLink(t.shAgain, onTap: _again),
      ],
    );
  }
}
