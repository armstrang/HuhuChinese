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

import 'package:flutter/material.dart';

import '../../app/app.dart';
import '../../app/chapter_quiz.dart';
import '../../app/haptics.dart';
import '../../app/lesson/aids.dart';
import '../../app/lesson/grade.dart';
import '../../app/shadow.dart';
import '../../app/speech.dart' show isHan, SpeakResult;
import '../../app/voice_pack.dart';
import '../../app/syllabus.dart' show SyllabusChapter;
import '../../data/words.dart';
import '../glass.dart';
import '../icons.dart';
import '../motion.dart' show MD, calmOf;
import '../theme.dart';
import '../word_ui.dart' show speak;
import 'common.dart';
import 'stage_flow.dart' show TiruMic, TiruScore;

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
  bool playing = false;

  /// the last try: per character heard right, and heard in its syllable with another tone
  List<bool>? lastOk, lastTone;
  Timer? _auto;
  int _pace = 0;

  /// the page follows the line being said to the bottom (the lines said stay above it)
  final _scroll = ScrollController();

  /// the words graded on the first try of each line, once a day per talk (as 仿 Tiru)
  late final bool grading = !ShadowMarks.practisedToday(app, talk.id);

  static const autoNextMs = 1400;
  static const failsToFollow = 2;

  ShadowLine get line => talk.lines[i];
  Aid get pyAid => pinyinAid(level);
  Aid get trAid => meaningAid(level);

  bool get _micGone => app.micBlocked || !app.canListen;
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
    _auto?.cancel();
    _scroll.dispose();
    lessonStopAudio();
    super.dispose();
  }

  /// a line's recording when the voice pack has it (time-stretched when slow, never pitch-shifted), else the phone's
  /// voice: the six lines shadow-pack-v1 left out, a Play install before the pack is down, tests
  Future<void> _say(ShadowLine l, {bool slow = true}) async {
    if (await VoicePack.instance.playClip(l.clip, slow: slow)) return;
    await speak(l.zh, pinyin: l.py, slow: slow);
  }

  /// the phone's voice, or the line's recording when the phone has no Mandarin voice
  bool _canHear(ShadowLine l) => lessonCanHear() || app.canSpeak() && VoicePack.instance.hasClip(l.clip);

  /// plays the line (slower), then the microphone opens
  Future<void> _play() async {
    if (!mounted || done) return;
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
    lastOk = r.ok;
    lastTone = r.toneOff;
    final n = (said[i] ?? 0) + 1;
    said[i] = n;
    if (n == 1 && grading) LessonGrader(app).shadow(_wordsIn(line.zh), score);
    best[i] = (best[i] ?? 0) > score ? best[i]! : score;
    setState(() {});
    if (score >= ChapterQuiz.shadowPass && !helped.contains(i) && !MediaQuery.accessibleNavigationOf(context)) {
      final at = i;
      _auto?.cancel();
      _auto = Timer(const Duration(milliseconds: autoNextMs), () {
        if (mounted && !done && i == at) _next();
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

  /// said without a score (no microphone): it goes on and comes back in three days
  Future<void> _follow() async {
    if (_canHear(line)) await _say(line);
    if (!mounted || done) return;
    followed.add(i);
    _next();
  }

  /// the line is through: under 80 or helped, it comes back in 回 tomorrow; without a score, in three days
  void _next() {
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
    _toCurrent();
    _play();
  }

  /// brings the line being said into view once it is laid out
  void _toCurrent() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_scroll.hasClients) return;
        final to = _scroll.position.maxScrollExtent;
        calmOf(context) ? _scroll.jumpTo(to) : _scroll.animateTo(to, duration: motion(context, MD.step), curve: Curves.easeOutCubic);
      });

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
        if (aidCosts(a, marked: true)) helped.add(k);
      });

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 6, 16, 0),
              child: Row(
                children: [
                  Press(
                    onTap: () => Navigator.of(context).maybePop(),
                    label: t.shBack,
                    child: SizedBox(width: lessonTap, height: lessonTap, child: Center(child: Icon2(I.back, size: 20, color: p.fg))),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t.shTitle, style: F.s(12.5, w: FontWeight.w700, c: p.soft)),
                        Text(
                          talk.titleIn(app.lang),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: F.s(19, w: FontWeight.w800, c: p.fg, h: 1.2),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (!done) _progress(p),
            Expanded(
              child: SingleChildScrollView(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                child: done ? _end(context) : _run(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// one part per line: through, the one being said, still to come
  Widget _progress(Pal p) => Semantics(
        label: '${i + 1} / ${talk.lines.length}',
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Row(
            children: [
              for (var k = 0; k < talk.lines.length; k++) ...[
                if (k > 0) const SizedBox(width: 4),
                Expanded(
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: k < i ? p.good : (k == i ? p.sky.primary : p.line),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      );

  Widget _bubble(BuildContext context, int k, {bool current = false, Widget? below}) {
    final l = talk.lines[k];
    final th = Th.of(context);
    final t = app.t;
    Widget btn(String label, VoidCallback onTap) => TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(minimumSize: const Size(lessonTap, lessonTap), padding: const EdgeInsets.symmetric(horizontal: 8)),
          child: Text(label, style: F.s(13.5, w: FontWeight.w700, c: th.acc)),
        );
    final tap = {Aid.tapFree, Aid.tapHelp};
    final py = current && l.py.isNotEmpty && tap.contains(pyAid) && !shownPy.contains(k);
    final tr = current && l.trIn(app.lang).isNotEmpty && tap.contains(trAid) && !shownTr.contains(k);
    final reveal = py || tr
        ? Wrap(spacing: 4, children: [
            if (py) btn(t.lsAidPy, () => _open(shownPy, k, pyAid)),
            if (tr) btn(t.lsAidMean, () => _open(shownTr, k, trAid)),
          ])
        : null;
    return Bubble(
      dashed: current,
      who: talk.roleIn(l.by, app.lang),
      zh: l.zh,
      py: l.py,
      tr: l.trIn(app.lang),
      mine: l.by == 'b',
      showPy: _visible(pyAid, shownPy, k),
      showTr: _visible(trAid, shownTr, k),
      onPlay: _canHear(l) ? () => _say(l, slow: current) : null,
      below: switch ((reveal, below)) {
        (final r?, final b?) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [r, b]),
        (final r?, null) => r,
        (null, final b) => b,
      },
    );
  }

  Widget _run(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final n = said[i] ?? 0;
    final b = best[i];
    final passedNow = b != null && b >= ChapterQuiz.shadowPass && !helped.contains(i);
    final last = i == talk.lines.length - 1;
    // the characters to say again: each once, a tone slip apart (as 仿 Tiru)
    final chs = line.zh.runes.map(String.fromCharCode).toList();
    final again = <String, bool>{};
    if (lastOk != null) {
      for (var k = 0; k < chs.length && k < lastOk!.length; k++) {
        if (lastOk![k] || !isHan(chs[k])) continue;
        final tone = lastTone != null && k < lastTone!.length && lastTone![k];
        again[chs[k]] = (again[chs[k]] ?? true) && tone;
      }
    }
    final tip = n > 0 ? ShadowBook.cur?.tipFor(line, app.lang) ?? '' : '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(t.shSub, style: F.s(14, c: p.soft, h: 1.4)),
        const SizedBox(height: 12),
        for (var k = 0; k < i; k++)
          _bubble(
            context,
            k,
            below: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  if (followed.contains(k)) ...[
                    const TiruScore(null, small: true),
                    const SizedBox(width: 8),
                    Text(t.lsNoScore, style: F.s(12.5, w: FontWeight.w700, c: p.soft)),
                  ] else
                    TiruScore(best[k] ?? 1, small: true),
                ],
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(
            last ? '${t.shYourTurn} · ${t.shLastLine}' : t.shYourTurn,
            style: F.s(13, w: FontWeight.w800, c: th.acc),
          ),
        ),
        _bubble(
          context,
          i,
          current: true,
          below: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (lessonCanTalk())
                  TiruMic(
                    key: ValueKey('shmic$i'),
                    target: line.zh,
                    enabled: !playing && heard.contains(i),
                    onScore: _said,
                    onTrouble: _micTrouble,
                    poke: micPoke,
                  ),
                if (b != null) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      TiruScore(b),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          passedNow ? t.lsGoodLbl : t.lsNotYetLbl,
                          style: F.s(15, w: FontWeight.w800, c: passedNow ? p.good : p.fg),
                        ),
                      ),
                    ],
                  ),
                ],
                if (again.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(t.lsAgainHan, style: F.s(13, w: FontWeight.w700, c: p.soft)),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final h in again.keys)
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(h, style: F.s(20, family: F.hz, c: p.fg, h: 1.2)),
                            if (again[h]!) Text(t.lsToneOff, style: F.s(11, w: FontWeight.w700, c: th.acc, h: 1.1)),
                          ],
                        ),
                    ],
                  ),
                ],
                if (tip.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(t.shTip, style: F.s(12.5, w: FontWeight.w800, c: p.soft)),
                  Text(tip, style: F.s(13.5, c: p.fg, h: 1.4)),
                ],
              ],
            ),
          ),
        ),
        if (!heard.contains(i)) Text(t.shListen, textAlign: TextAlign.center, style: F.s(13, c: p.soft, h: 1.4)),
        if (helped.contains(i)) Text(t.shHelped, textAlign: TextAlign.center, style: F.s(13, c: p.soft, h: 1.4)),
        ..._actions(context, n: n, passedNow: passedNow),
      ],
    );
  }

  List<Widget> _actions(BuildContext context, {required int n, required bool passedNow}) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    Widget quiet(String label, VoidCallback? onTap, {Color? c}) => Center(
          child: TextButton(
            onPressed: onTap,
            style: TextButton.styleFrom(minimumSize: const Size(lessonTap * 2, lessonTap)),
            child: Text(label, textAlign: TextAlign.center, style: F.s(14, w: FontWeight.w700, c: c ?? th.acc)),
          ),
        );
    if (!lessonCanTalk()) return [LMain(label: t.lsFollowed, onTap: playing ? null : _follow)];
    if (micCard && !passedNow) {
      return [
        Semantics(
          liveRegion: true,
          container: true,
          child: LCard(child: Text(t.lsMicTrouble, style: F.s(15, w: FontWeight.w800, c: p.fg, h: 1.35))),
        ),
        if (canFollow) ...[
          LMain(label: t.lsFollowNoScore, onTap: playing ? null : _follow),
          quiet(t.lsMicOnceMore, playing ? null : () => setState(() => micPoke++)),
        ] else
          LMain(label: t.lsMicAllow, onTap: playing ? null : () => setState(() => micPoke++)),
      ];
    }
    if (passedNow) return [LMain(label: t.lsNext, onTap: _next)];
    if (n == 0) return [quiet(t.shPlay, playing ? null : _play)];
    // under 80, or helped: try again, or go on and meet it again in 回
    return [
      LMain(label: t.shTryAgain, onTap: playing ? null : () => setState(() => micPoke++)),
      quiet(t.shNextLater, _next, c: p.soft),
    ];
  }

  Widget _end(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final avg = average;
    final backs = back.toList()..sort();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t.shDone, style: F.s(19, w: FontWeight.w800, c: p.fg)),
              const SizedBox(height: 10),
              Row(
                children: [
                  TiruScore(avg),
                  const SizedBox(width: 12),
                  Expanded(child: Text(avg == null ? t.shAvgNone : t.shAvg, style: F.s(15, w: FontWeight.w700, c: p.fg, h: 1.35))),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                backs.isEmpty ? t.shAllPass : t.shToReview(backs.length),
                style: F.s(14.5, w: FontWeight.w700, c: backs.isEmpty ? p.good : p.fg, h: 1.4),
              ),
              for (final k in backs)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Row(
                    children: [
                      TiruScore(followed.contains(k) ? null : (best[k] ?? 1), small: true),
                      const SizedBox(width: 10),
                      Expanded(child: Text(talk.lines[k].zh, style: F.s(16, family: F.hz, c: p.fg, h: 1.3))),
                    ],
                  ),
                ),
            ],
          ),
        ),
        LMain(label: t.shBack, onTap: () => Navigator.of(context).maybePop()),
        Center(
          child: TextButton(
            onPressed: _again,
            style: TextButton.styleFrom(minimumSize: const Size(lessonTap * 2, lessonTap)),
            child: Text(t.shAgain, style: F.s(14, w: FontWeight.w700, c: th.acc)),
          ),
        ),
      ],
    );
  }
}
