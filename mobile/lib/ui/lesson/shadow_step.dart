/// Step 2 仿 Echo (UI round 3, Josh, 20 Dec 2026: "shadowing voice recognition aja dan muncul satu satu, tidak
/// serempak"): the chapter's dialogue comes in one line at a time, like a chat. Each line appears and plays; a line
/// to echo then waits for the learner to say it back (one tap starts the mic, a second stops), every hanzi is marked
/// (heard right, tone not quite, not heard), and after a passed try the next line comes by itself. At HSK 1–3 every
/// line is echoed (short lines, more speaking: Josh "banyak soal ... hsk 1-3 shadowing conversation"); from HSK 4 only
/// 你's lines, the other person's just play. The first heard try of a line is its grade (Good ≥ 85, Hard ≥ 60, else
/// Again, on the sound of its words); later tries are practice. Words can be tapped for their meaning here without
/// counting as forgotten (Echo is listening practice). Without a microphone the learner says the line aloud and goes
/// on (no grade); without a Chinese voice the lines are read.
library;

import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';

import '../../app/app.dart';
import '../../app/haptics.dart';
import '../../app/lesson.dart';
import '../../app/native.dart';
import '../../app/own_voice.dart' show PlaybackLine, playBack;
import '../../app/speech.dart' show SpeakResult, isHan, scoreSpeech;
import '../../app/voice_pack.dart';
import '../../data/words.dart';
import '../../i18n/l10.dart' show L10;
import '../glass.dart';
import '../icons.dart';
import '../motion.dart' show Enter, calmOf;
import '../theme.dart';
import '../word_ui.dart' show BigMic, speak, speakErrText, speakScore;
import 'common.dart';

/// a word tapped for its meaning in a reading or role step (a known word tapped counts as forgotten)
void lessonTapped(Lesson l, Word w) {
  l.evidence.tapped.add(w.id);
  LessonGrader(app).tapped(w);
}

/// up to this HSK level every line of the dialogue is echoed; above it only 你's lines
const echoAllLevel = 3;

/// up to this level a line's translation is open; above it behind "Arti"
const echoMeanLevel = 2;

/// after a passed try the next line comes by itself after this long (not with TalkBack)
const echoAutoMs = 1400;

/// how long the mic listens to one line: 4 s and a little more per hanzi, at most 15 s
int echoLimitMs(String zh) => (4000 + 450 * zh.runes.where((r) => isHan(String.fromCharCode(r))).length).clamp(4000, 15000);

/// without a voice a line that is only read stays this long before the next (ms, by its length)
int echoReadMs(String zh) => (900 + 110 * zh.runes.length).clamp(900, 4000);

/// tests and screenshots only: what the microphone "hears" (null = the phone's recognizer)
String? echoTestHeard;

/// one line of the Echo step and whether the learner says it back
class EchoBeat {
  final DLine d;
  final bool echo;
  const EchoBeat(this.d, {required this.echo});
}

/// the lines of [l]'s dialogue in order, each with whether it is echoed (all at HSK 1–3, 你's alone above)
List<EchoBeat> echoBeats(Lesson l) => [
  for (final d in l.dialogue)
    if (d.zh.trim().isNotEmpty) EchoBeat(d, echo: d.learner || l.ch.level <= echoAllLevel),
];

/// what the learner's latest try at a line showed: per hanzi right, or only the tone off, and the score
class EchoTry {
  final int score;
  final List<bool> ok;

  /// per character: not right at the set strictness, but right in any tone (the tone was off)
  final List<bool> tone;
  final String heard;
  const EchoTry(this.score, this.ok, this.tone, this.heard);

  /// the hanzi of [zh] whose tone was off, and those not heard (at most [most] each)
  (List<String>, List<String>) marks(String zh, {int most = 6}) {
    final ch = zh.runes.map(String.fromCharCode).toList();
    final tones = <String>[], miss = <String>[];
    for (var i = 0; i < ch.length && i < ok.length; i++) {
      if (!isHan(ch[i]) || ok[i]) continue;
      final list = i < tone.length && tone[i] ? tones : miss;
      if (list.length < most && !list.contains(ch[i])) list.add(ch[i]);
    }
    return (tones, miss);
  }

  /// marks a heard try: [r] at the learner's strictness, and which misses were right in any tone
  static EchoTry of(SpeakResult r, String zh) {
    final score = speakScore(r, zh);
    var tone = List<bool>.filled(r.ok.length, false);
    if (app.spk != 'e' && r.heard.isNotEmpty) {
      final any = scoreSpeech(zh, [r.heard], 'e', app.sounds).ok;
      tone = [for (var i = 0; i < r.ok.length; i++) !r.ok[i] && i < any.length && any[i]];
    }
    return EchoTry(score, r.ok, tone, r.heard);
  }
}

class ShadowStep extends StatefulWidget {
  final Lesson l;
  final VoidCallback onNext;
  const ShadowStep({super.key, required this.l, required this.onNext});
  @override
  State<ShadowStep> createState() => _ShadowStepState();
}

class _ShadowStepState extends State<ShadowStep> {
  late final List<EchoBeat> beats = echoBeats(widget.l);

  /// the newest line shown (-1 before the first)
  int k = -1;

  /// the line playing now (-1: none)
  int playing = -1;
  bool busy = false, nothing = false, replaying = false;
  String partial = '', err = '';
  final tries = <int, EchoTry>{};
  final count = <int, int>{};
  final skipped = <int>{};
  final graded = <int>{};
  final meanOpen = <int>{};
  final level = ValueNotifier<double>(0);
  final _dock = GlobalKey();
  Timer? _timer;

  /// a running "next line by itself" (shown as a filling bar under the button)
  bool autoOn = false;
  int _seq = 0;

  bool get done => k >= beats.length;
  int get echoes => beats.where((b) => b.echo).length;

  /// the lines to echo already said back or passed over
  int get echoDone => [
    for (var i = 0; i < beats.length && i <= k; i++)
      if (beats[i].echo && (i < k || tries[i] != null || skipped.contains(i))) i,
  ].length;

  /// the place of line [i] among the lines to echo (1-based)
  int echoAt(int i) => beats.take(i + 1).where((b) => b.echo).length;

  bool get _a11y => MediaQuery.maybeAccessibleNavigationOf(context) ?? false;

  @override
  void initState() {
    super.initState();
    if (lessonCanTalk()) unawaited(app.prepareSpeech());
    // the step's own way in first, then the first line
    _timer = Timer(const Duration(milliseconds: MD.step), () => _reveal(0));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _seq++;
    if (busy) Native.I.listenStop();
    if (playing >= 0 || replaying) lessonStopAudio();
    level.dispose();
    super.dispose();
  }

  String _who(DLine d) => d.learner ? widget.l.learner : widget.l.talkWhoFor(d.talkId);

  /// shows line [i] (or the end), plays it, and goes on by itself where nothing is asked of the learner
  Future<void> _reveal(int i) async {
    _timer?.cancel();
    if (!mounted) return;
    setState(() {
      k = i;
      nothing = false;
      partial = '';
      autoOn = false;
    });
    _scrollToDock();
    if (i >= beats.length) return;
    final b = beats[i];
    final my = ++_seq;
    if (lessonCanHear()) {
      await _play(i);
    }
    if (!mounted || my != _seq || k != i || b.echo || _a11y) return;
    // a line that is only heard: the next comes after a short breath (read lines get time to be read)
    _timer = Timer(Duration(milliseconds: lessonCanHear() ? MD.slow : echoReadMs(b.d.zh)), () {
      if (mounted && k == i) _reveal(i + 1);
    });
  }

  /// plays line [i] (the voice pack's clip, else the phone's voice); slow = time-stretched, never pitch-shifted
  Future<void> _play(int i, {bool slow = false}) async {
    final d = beats[i].d;
    _timer?.cancel();
    if (mounted) setState(() => autoOn = false);
    if (busy) return;
    setState(() => playing = i);
    try {
      if (slow) {
        if (!d.learner && await VoicePack.instance.play(d.talkId, d.turn, part: d.part, slow: true)) return;
        await speak(d.zh, pinyin: d.py, slow: true);
      } else {
        await lessonSay(d.zh, py: d.py, talkId: d.talkId, turn: d.turn, part: d.part);
      }
    } finally {
      if (mounted && playing == i) setState(() => playing = -1);
    }
  }

  Future<void> _listen() async {
    if (busy) {
      Hx.tick();
      Native.I.listenStop();
      return;
    }
    final i = k;
    if (i < 0 || i >= beats.length) return;
    final d = beats[i].d;
    _timer?.cancel();
    _seq++;
    lessonStopAudio();
    Hx.sheet();
    setState(() {
      busy = true;
      nothing = false;
      partial = '';
      err = '';
      autoOn = false;
      playing = -1;
    });
    level.value = 0;
    final fake = echoTestHeard;
    final r = fake != null ? scoreSpeech(d.zh, [fake], app.spk, app.sounds) : await app.hear(d.zh, limitMs: echoLimitMs(d.zh), onEvent: (ev) {
      if (!mounted) return;
      switch (ev['t']) {
        case 'rms':
          level.value = (((ev['v'] as num).toDouble() + 2) / 12).clamp(0.0, 1.0);
        case 'partial':
          setState(() => partial = '${ev['v']}');
        case 'err':
          err = '${ev['v']}';
      }
    });
    if (!mounted) return;
    if (r == null) {
      setState(() => busy = false); // stopped or paused: nothing to mark
      return;
    }
    if (r.heard.isEmpty) {
      setState(() {
        busy = false;
        nothing = true;
      });
      return;
    }
    final x = EchoTry.of(r, d.zh);
    // the first heard try is the line's grade; later tries are practice
    if (graded.add(i)) LessonGrader(app).shadow(widget.l.wordsIn(d.zh), x.score);
    x.score >= LessonGrader.shadowHard ? Hx.ok() : Hx.no();
    final pass = x.score >= LessonGrader.shadowHard;
    setState(() {
      busy = false;
      tries[i] = x;
      count[i] = (count[i] ?? 0) + 1;
      autoOn = pass && !_a11y;
    });
    _scrollToDock();
    if (pass && !_a11y) {
      _timer = Timer(const Duration(milliseconds: echoAutoMs), () {
        if (mounted && k == i && !busy) _reveal(i + 1);
      });
    }
  }

  void _next() => _reveal(k + 1);

  void _skip() {
    skipped.add(k);
    _next();
  }

  /// keeps the newest line and the controls in view (the page scrolls, the controls sit at its end)
  void _scrollToDock() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final c = _dock.currentContext;
      if (!mounted || c == null) return;
      Scrollable.ensureVisible(
        c,
        alignment: 1,
        duration: motion(context, MD.step),
        curve: MD.enter,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
    });
  }

  Future<void> _replay() async {
    if (replaying) {
      setState(() => replaying = false);
      lessonStopAudio();
      return;
    }
    setState(() => replaying = true);
    await playBack(
      [for (final b in beats) PlaybackLine(b.d)],
      (d) => lessonSay(d.zh, py: d.py),
      () => !mounted || !replaying,
    );
    if (mounted) setState(() => replaying = false);
  }

  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final t = app.t;
    final l = widget.l;
    final lv = l.ch.level;
    final shown = k < 0 ? 0 : (k >= beats.length ? beats.length : k + 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StepHead(lessonSeals[2], t.lsShadowT, sub: t.lsShadowSub),
        if (!lessonCanHear())
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(t.lsNoVoice, style: F.s(13.5, c: p.soft, h: 1.4)),
          ),
        _Progress(done: echoDone, of: echoes),
        const SizedBox(height: 12),
        for (var i = 0; i < shown; i++)
          Enter(
            key: ValueKey('eb$i'),
            dy: 12,
            child: Semantics(
              liveRegion: i == k,
              child: _EchoBubble(
                d: beats[i].d,
                who: _who(beats[i].d),
                current: i == k && !done,
                echo: beats[i].echo,
                x: tries[i],
                skipped: skipped.contains(i),
                // pinyin: always up to HSK 3; from HSK 4 on the line being said only
                showPy: lv <= echoAllLevel || i == k,
                meanOpen: lv <= echoMeanLevel || meanOpen.contains(i),
                onMean: lv <= echoMeanLevel
                    ? null
                    : () => setState(() => meanOpen.contains(i) ? meanOpen.remove(i) : meanOpen.add(i)),
                playing: playing == i,
                onPlay: lessonCanHear() && !busy ? () => _play(i) : null,
              ),
            ),
          ),
        KeyedSubtree(key: _dock, child: k < 0 ? const SizedBox(height: 8) : _dockFor(context)),
      ],
    );
  }

  Widget _dockFor(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    if (done) {
      return LCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(t.lsEchoDone, style: F.s(15.5, w: FontWeight.w700, c: p.fg, h: 1.4)),
            if (lessonCanHear())
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _replay,
                  style: TextButton.styleFrom(minimumSize: const Size(lessonTap, lessonTap)),
                  icon: Icon(replaying ? Icons.stop_rounded : Icons.play_arrow_rounded, size: 20, color: th.acc),
                  label: Text(replaying ? t.lsPlayStop : t.lsEchoReplay, style: F.s(15, w: FontWeight.w700, c: th.acc)),
                ),
              ),
            LMain(label: t.lsNext, onTap: widget.onNext),
          ],
        ),
      );
    }
    final b = beats[k];
    if (!b.echo) {
      // a line that is only heard: it goes on by itself; the learner can go on sooner (and must with TalkBack)
      return Padding(
        padding: const EdgeInsets.only(top: 4),
        child: LSecond(label: t.lsEchoGo, onTap: _next),
      );
    }
    final x = tries[k];
    final talk = lessonCanTalk();
    final tried = (count[k] ?? 0) > 0;
    final passed = x != null && x.score >= LessonGrader.shadowHard;
    final status = busy
        ? (partial.isEmpty ? t.spkStop : partial)
        : nothing
        ? speakErrText(err)
        : playing == k
        ? t.lsEchoWait
        : t.lsEchoTap;
    return LCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${b.d.learner ? t.lsYourTurn : t.lsShadowNow} · ${t.lsEchoLine(echoAt(k), echoes)}',
                  style: F.s(14, w: FontWeight.w800, c: p.soft),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (talk) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (lessonCanHear()) ...[
                  _SoundBtn(icon: I.speaker, label: t.lsEchoListen, onTap: busy ? null : () => _play(k)),
                  const SizedBox(width: 8),
                  _SoundBtn(icon: I.speaker, label: t.lsEchoSlow, slow: true, onTap: busy ? null : () => _play(k, slow: true)),
                ],
              ],
            ),
            const SizedBox(height: 4),
            Center(child: _Mic(onTap: _listen, busy: busy, level: level, seconds: (echoLimitMs(b.d.zh) / 1000).ceil())),
            Text(
              status,
              textAlign: TextAlign.center,
              style: F.s(busy && partial.isNotEmpty ? 18 : 13.5, c: p.soft, family: busy && partial.isNotEmpty ? F.zh : F.ui, h: 1.35),
            ),
            const SizedBox(height: 8),
            if (tried)
              _GoButton(label: t.lsNext, auto: autoOn, primary: passed || (count[k] ?? 0) >= 2, onTap: _next)
            else
              LSecond(label: t.lsEchoSkip, onTap: busy ? null : _skip),
          ] else ...[
            if (lessonCanHear())
              Center(child: _SoundBtn(icon: I.speaker, label: t.lsEchoListen, onTap: () => _play(k))),
            Text(t.lsNoMic, style: F.s(13.5, c: p.soft, h: 1.4)),
            LMain(label: t.lsEchoSaid, onTap: _next),
          ],
        ],
      ),
    );
  }
}

/// the lines said back so far, as a thin bar (one segment per line to echo, up to 12; beyond that one fill)
class _Progress extends StatelessWidget {
  final int done, of;
  const _Progress({required this.done, required this.of});
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    if (of <= 0) return const SizedBox.shrink();
    return Semantics(
      label: app.t.lsEchoLine(done.clamp(0, of), of),
      excludeSemantics: true,
      child: Row(
        children: [
          for (var i = 0; i < of; i++) ...[
            if (i > 0) const SizedBox(width: 3),
            Expanded(
              child: AnimatedContainer(
                duration: motion(context, MD.base),
                height: 3,
                decoration: BoxDecoration(
                  color: i < done ? th.acc : p.fgA(.14),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// one line of the conversation: who, the line (marked hanzi by hanzi after a try), pinyin, meaning, the score
class _EchoBubble extends StatelessWidget {
  final DLine d;
  final String who;
  final bool current, echo, skipped, showPy, meanOpen, playing;
  final EchoTry? x;
  final VoidCallback? onMean, onPlay;
  const _EchoBubble({
    required this.d,
    required this.who,
    required this.current,
    required this.echo,
    required this.x,
    required this.skipped,
    required this.showPy,
    required this.meanOpen,
    required this.onMean,
    required this.playing,
    required this.onPlay,
  });

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final mine = d.learner;
    final bg = mine ? Color.alphaBlend(th.acc.withValues(alpha: p.dark ? .22 : .12), p.cardC) : p.cardC;
    final x = this.x;
    final hz = F.s(21, family: F.hz, w: FontWeight.w500, c: p.fg, h: 1.35);
    final (tones, miss) = x == null ? (const <String>[], const <String>[]) : x.marks(d.zh);
    final Widget line = x == null
        // the meaning of a word without counting it as forgotten (Echo is listening practice)
        ? TapText(d.zh, onWord: (_) {})
        : Semantics(
            label: d.zh,
            excludeSemantics: true,
            child: Text.rich(TextSpan(children: _marked(d.zh, x, p)), style: hz),
          );
    final band = x == null ? '' : _band(x.score);
    final body = Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(mine ? 18 : 6),
          topRight: Radius.circular(mine ? 6 : 18),
          bottomLeft: const Radius.circular(18),
          bottomRight: const Radius.circular(18),
        ),
        border: Border.all(color: current && echo ? th.acc : p.line, width: current && echo ? 1.5 : 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                line,
                if (showPy && d.py.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(d.py, style: F.s(13, c: p.soft, h: 1.3)),
                ],
                if (d.tr.isNotEmpty && meanOpen) ...[
                  const SizedBox(height: 4),
                  Text(d.tr, style: F.s(13.5, c: p.fg.withValues(alpha: .8), h: 1.35)),
                ],
                if (x != null || skipped || (d.tr.isNotEmpty && onMean != null))
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 10,
                    children: [
                      if (x != null) _ScorePill(score: x.score, band: band),
                      if (skipped && x == null) Text(t.lsEchoSkipped, style: F.s(13, w: FontWeight.w700, c: p.soft)),
                      if (d.tr.isNotEmpty && onMean != null)
                        TextButton(
                          onPressed: onMean,
                          style: TextButton.styleFrom(
                            minimumSize: const Size(lessonTap, lessonTap),
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                          ),
                          child: Text(meanOpen ? t.lsEchoHide : t.lsEchoMean, style: F.s(13.5, w: FontWeight.w700, c: th.acc)),
                        ),
                    ],
                  ),
                if (current && x != null && tones.isNotEmpty) _CharRow(label: t.lsEchoTone, chars: tones, tone: true),
                if (current && x != null && miss.isNotEmpty) _CharRow(label: t.lsEchoMiss, chars: miss),
              ],
            ),
          ),
          if (onPlay != null || playing)
            Press(
              onTap: onPlay ?? () {},
              label: '${t.lsAskPlay}: ${d.zh}',
              child: SizedBox(
                width: lessonTap,
                height: lessonTap,
                child: Center(
                  child: AnimatedContainer(
                    duration: motion(context, MD.fast),
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(color: playing ? th.acc : Colors.transparent, shape: BoxShape.circle),
                    alignment: Alignment.center,
                    child: Icon2(I.speaker, size: 20, color: playing ? p.onAcc : th.acc),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: mine ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!mine) ...[Avatar(who, size: 34), const SizedBox(width: 8)],
          Flexible(child: body),
          if (mine) ...[const SizedBox(width: 8), Avatar(who, size: 34)],
        ],
      ),
    );
  }

  static String _band(int s) {
    final w = app.t.spkBand;
    final b = s <= 50 ? 0 : (s <= 75 ? 1 : (s < 100 ? 2 : 3));
    return w.length > b ? L10.text(w[b]) : '';
  }

  /// the line hanzi by hanzi: right in green, tone off with a dotted underline, not heard in red underlined
  static List<TextSpan> _marked(String zh, EchoTry x, Pal p) {
    final ch = zh.runes.map(String.fromCharCode).toList();
    return [
      for (var i = 0; i < ch.length; i++)
        if (!isHan(ch[i]) || i >= x.ok.length)
          TextSpan(text: ch[i])
        else if (x.ok[i])
          TextSpan(text: ch[i], style: TextStyle(color: p.good))
        else if (i < x.tone.length && x.tone[i])
          TextSpan(
            text: ch[i],
            style: TextStyle(
              decoration: TextDecoration.underline,
              decorationStyle: TextDecorationStyle.dotted,
              decorationColor: p.sYellow,
              decorationThickness: 2.5,
            ),
          )
        else
          TextSpan(
            text: ch[i],
            style: TextStyle(
              color: p.bad,
              decoration: TextDecoration.underline,
              decorationColor: p.bad,
              decorationThickness: 2,
            ),
          ),
    ];
  }
}

/// "88 · Bagus" with a dot in the band's colour
class _ScorePill extends StatelessWidget {
  final int score;
  final String band;
  const _ScorePill({required this.score, required this.band});
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final b = score <= 50 ? 0 : (score <= 75 ? 1 : (score < 100 ? 2 : 3));
    final col = [p.bad, p.sYellow, p.good, p.gold][b];
    return Semantics(
      label: '$score. $band',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 10, height: 10, decoration: BoxDecoration(color: col, shape: BoxShape.circle)),
            const SizedBox(width: 6),
            Text('$score · $band', style: F.s(13.5, w: FontWeight.w800, c: p.fg, feat: F.tab)),
          ],
        ),
      ),
    );
  }
}

/// the hanzi to practise, each a button that says it
class _CharRow extends StatelessWidget {
  final String label;
  final List<String> chars;
  final bool tone;
  const _CharRow({required this.label, required this.chars, this.tone = false});
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 6,
        runSpacing: 4,
        children: [
          Text(label, style: F.s(13, w: FontWeight.w700, c: p.soft)),
          for (final c in chars)
            Press(
              onTap: () {
                final w = app.vocab.wordOf(c);
                speak(c, pinyin: w?.p);
              },
              label: c,
              child: Container(
                constraints: const BoxConstraints(minWidth: lessonTap, minHeight: lessonTap),
                padding: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: tone ? p.sYellow : p.bad, width: 1.5),
                ),
                // as wide as the hanzi (a Container's own alignment would stretch it over the row)
                child: Center(widthFactor: 1, heightFactor: 1, child: Text(c, style: F.s(20, family: F.hz, c: p.fg))),
              ),
            ),
        ],
      ),
    );
  }
}

/// a small pill with an icon and a word: hear the line, or hear it slowly
class _SoundBtn extends StatelessWidget {
  final Ic icon;
  final String label;
  final bool slow;
  final VoidCallback? onTap;
  const _SoundBtn({required this.icon, required this.label, this.slow = false, this.onTap});
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    return Opacity(
      opacity: onTap == null ? .45 : 1,
      child: Press(
        onTap: onTap,
        label: label,
        child: Container(
          constraints: const BoxConstraints(minHeight: lessonTap, minWidth: lessonTap * 2),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(lessonTap / 2),
            border: Border.all(color: p.line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon2(icon, size: 18, color: th.acc),
              const SizedBox(width: 6),
              Text(slow ? '$label 0.7×' : label, style: F.s(14.5, w: FontWeight.w700, c: th.acc)),
            ],
          ),
        ),
      ),
    );
  }
}

/// the app's big microphone, with the listening clock for this line
class _Mic extends StatelessWidget {
  final VoidCallback onTap;
  final bool busy;
  final ValueListenable<double> level;
  final int seconds;
  const _Mic({required this.onTap, required this.busy, required this.level, required this.seconds});
  @override
  Widget build(BuildContext context) =>
      BigMic(onTap: onTap, busy: busy, levelListenable: level, seconds: seconds);
}

/// the main button after a try; while the next line is about to come by itself, a bar fills under it
class _GoButton extends StatelessWidget {
  final String label;
  final bool auto, primary;
  final VoidCallback onTap;
  const _GoButton({required this.label, required this.auto, required this.primary, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final btn = primary ? LMain(label: label, onTap: onTap) : LSecond(label: label, onTap: onTap);
    if (!auto || calmOf(context)) return btn;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        btn,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: echoAutoMs),
              builder: (c, v, _) => LinearProgressIndicator(
                value: v,
                minHeight: 3,
                color: th.acc,
                backgroundColor: p.fgA(.12),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
