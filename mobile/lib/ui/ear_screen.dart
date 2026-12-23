/// Telinga tajam / Sharp Ear (app/ear.dart): pairs of words that sound alike. An intro with how far the level's pairs
/// are, then a round of ten: hear, pick; the answer shows at once with both words and their pinyin to hear again.
/// Phase 3 (Bab Hidup): the screen is the place for listening practice, with two more modes picked under the title:
/// Tone Pairs (tone_pairs_view.dart) and Dictation (dikte_view.dart).
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/ear.dart';
import '../app/haptics.dart';
import '../data/words.dart' show Word;
import 'calm_kit.dart';
import 'focus.dart';
import 'glass.dart';
import 'icons.dart';
import 'kit.dart';
import 'dikte_view.dart';
import 'motion.dart' show fadeThrough, throughIn, throughOut, topStack;
import 'live.dart';
import 'practice_kit.dart';
import 'theme.dart';
import 'tone_pairs_view.dart';
import 'word_ui.dart' show speak;

/// the mode shown: 0 sound-alike words, 1 Tone Pairs, 2 Dictation (kept while the app runs, not stored)
int earMode = 0;

class EarScreen extends StatefulWidget {
  const EarScreen({super.key});
  @override
  State<EarScreen> createState() => _EarState();
}

class _EarState extends State<EarScreen> {
  List<EarQ>? run;
  int i = 0, right = 0;
  int? picked; // 0/1 the hanzi picked (forms 1 and 3), or 0 same / 1 different (form 2)
  int t0 = 0;
  PracticeHead? _head; // what the Tone Pairs or Dictation mode shows in the capsule
  final _scroll = ScrollController();

  int get upTo => math.max(1, math.min(6, app.lm.realm() >= 1 ? app.lm.baseLevel() : app.level));

  @override
  void initState() {
    super.initState();
    app.ear.load(app.bundle).then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    app.stopSpeaking();
    if (app.backHook == _back) app.backHook = null;
    dropLive('ear');
    _scroll.dispose();
    super.dispose();
  }

  void _start() {
    final r = app.ear.round(upTo);
    if (r.isEmpty) return;
    setState(() {
      run = r;
      i = 0;
      right = 0;
      picked = null;
    });
    _say();
  }

  Future<void> _say() async {
    final q = run![i];
    t0 = DateTime.now().millisecondsSinceEpoch;
    if (q.form == 2) {
      await app.sayScript([TtsLine(q.said.h, gapMs: 700), TtsLine(q.second!.h)], id: 'ear$i');
    } else if (q.form == 3) {
      await speak(q.said.z, id: 'ear$i');
    } else {
      await speak(q.said.h, pinyin: q.said.p, id: 'ear$i');
    }
  }

  /// the sound once more after the answer: the clock of the question stays as it was
  void _replay() {
    final keep = t0;
    unawaited(_say());
    t0 = keep;
  }

  String _heard(EarQ q) {
    String w(Word d) => '${d.h} (${d.p})';
    final s = q.second;
    return s == null || s.id == q.said.id ? w(q.said) : '${w(q.said)} ${app.dna.and2} ${w(s)}';
  }

  /// 0 or 1 = the option picked, -1 = passed over (counts as wrong)
  void _pick(int k) {
    if (picked != null) return;
    final q = run![i];
    final ok = k >= 0 && (q.form == 2 ? (k == 0) == q.same : (k == 0 ? q.pair.a : q.pair.b).id == q.said.id);
    app.ear.answer(q, ok, DateTime.now().millisecondsSinceEpoch - t0);
    ok ? Hx.ok() : Hx.no();
    setState(() {
      picked = k;
      if (ok) right++;
    });
  }

  void _next() {
    if (i + 1 >= run!.length) {
      Hx.win();
      app.rewardsCheck();
      setState(() => i++);
      return;
    }
    setState(() {
      i++;
      picked = null;
    });
    unawaited(_say());
  }

  bool get _own => run != null && i < run!.length;
  bool get _live => earMode == 0 ? _own : _head?.marks != null;

  void _close() {
    if (earMode == 0) {
      app.stopSpeaking();
      setState(() => run = null);
    } else {
      _head?.onBack?.call();
    }
  }

  /// leaving a round on its way asks once there are answers in it
  bool _back() {
    if (!_live) return false;
    final marks = earMode == 0 ? [for (final q in run!) q.ok] : _head!.marks!;
    final open = marks.where((x) => x == null).length;
    if (open == marks.length || open == 0) {
      _close();
    } else {
      askLeave(context, open, () {
        if (mounted) _close();
      });
    }
    return true;
  }

  final _tone = GlobalKey(), _dikte = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final t = app.t;
    if (app.screen == 'ear') app.backHook = _back;
    syncLive(this, 'ear', _live);
    final pad = MediaQuery.paddingOf(context);
    final hp = math.max(16.0, (MediaQuery.sizeOf(context).width - 680) / 2);
    final String key;
    final Widget body;
    void head(PracticeHead h) => setState(() => _head = h);
    if (earMode == 1) {
      key = 'tp';
      body = TonePairsView(key: _tone, upTo: upTo, onHead: head);
    } else if (earMode == 2) {
      key = 'dk';
      body = DikteView(key: _dikte, upTo: upTo, onHead: head);
    } else if (run == null) {
      key = 'intro';
      body = _intro(context);
    } else if (i >= run!.length) {
      key = 'end';
      body = _end(context);
    } else {
      key = 'q$i';
      body = _q(context, run![i]);
    }
    // a round has the screen to itself, like every other round in the app
    if (_live) {
      return LiveFrame(
        head: LiveHead(
          marks: earMode == 0 ? [for (final q in run!) q.ok] : _head!.marks!,
          i: earMode == 0 ? i : _head!.i,
          title: t.earT,
          onClose: _back,
        ),
        child: earMode != 0
            ? body
            : AnimatedSwitcher(
                duration: throughIn(context),
                reverseDuration: throughOut(context),
                layoutBuilder: (cur, prev) => Stack(fit: StackFit.expand, children: [...prev, ?cur]),
                transitionBuilder: fadeThrough,
                child: RepaintBoundary(key: ValueKey(key), child: body),
              ),
      );
    }
    return Stack(
      children: [
        SingleChildScrollView(
          controller: _scroll,
          padding: EdgeInsets.fromLTRB(hp, pad.top + 10, hp, pad.bottom + 98),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Capsule(title: t.earT, sub: earMode != 0 ? _head?.sub : t.earSub),
              const SizedBox(height: 12),
              // the three listening practices
              SegPill(
                wide: true,
                height: 48,
                items: [t.earModeEar, t.earModeTone, t.earModeDk],
                selected: earMode,
                onSky: true,
                onSelect: (k) => setState(() {
                  app.stopSpeaking();
                  earMode = k;
                  _head = null;
                }),
              ),
              const SizedBox(height: 14),
              earMode != 0
                  ? body
                  : AnimatedSwitcher(
                      duration: throughIn(context),
                      reverseDuration: throughOut(context),
                      layoutBuilder: topStack,
                      transitionBuilder: fadeThrough,
                      child: RepaintBoundary(key: ValueKey(key), child: body),
                    ),
            ],
          ),
        ),
        FloatTitle(controller: _scroll, title: t.earT),
      ],
    );
  }

  Widget _intro(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final ear = app.ear;
    if (ear.loading) return const PracticeSkeleton();
    final total = ear.total(upTo), done = ear.passedUpTo(upTo);
    final own = ear.own().where((x) => !ear.isPassed(x.key)).length;
    final due = ear.due(upTo);
    return Paper(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                '耳',
                style: F.s(44, family: F.brush, c: th.acc, h: 1),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(t.earIntro, style: F.s(14.5, c: p.fg, h: 1.45)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            t.earPassed(done, total, 'HSK $upTo'),
            style: F.s(13.5, w: FontWeight.w700, c: p.soft),
          ),
          const SizedBox(height: 6),
          FillBar(value: total == 0 ? 0 : done / total, color: th.acc, height: 6),
          if (own > 0) ...[const SizedBox(height: 10), Text(t.earOwnN(own), style: F.s(13.5, c: p.soft, h: 1.4))],
          const SizedBox(height: 18),
          if (!app.canSpeak())
            Text(t.earNoTts, style: F.s(14, c: p.bad, h: 1.4))
          else if (due.isEmpty)
            Text(t.earNone, style: F.s(14.5, c: p.fg, h: 1.4))
          else
            GoBtn(label: t.earGo, wide: true, onTap: _start),
        ],
      ),
    );
  }

  Widget _q(BuildContext context, EarQ q) {
    final p = Th.of(context).p;
    final t = app.t;
    final ask = switch (q.form) {
      2 => t.earQ2,
      3 => t.earQ3,
      _ => t.earQ1,
    };
    final done = picked != null;
    final ans = q.form == 2 ? (q.same ? 0 : 1) : (q.pair.a.id == q.said.id ? 0 : 1);
    Widget option(int k) {
      final d = k == 0 ? q.pair.a : q.pair.b;
      final word = q.form == 2 ? (k == 0 ? t.earSame : t.earDiff) : d.h;
      return HearTile(
        label: word,
        height: 116,
        onTap: done ? null : () => _pick(k),
        state: !done ? null : (k == ans ? true : (k == picked ? false : null)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(word, style: q.form == 2 ? F.s(20, w: FontWeight.w800, c: p.fg) : F.s(35, family: F.hz, w: FontWeight.w600, c: p.fg, h: 1.15)),
            ),
            // both words are told apart by their sound: the pinyin and meaning come with the answer
            if (done && q.form != 2) ...[
              Text(d.p, style: F.s(16, w: FontWeight.w700, c: p.fg)),
              Text(app.m1(d), maxLines: 1, overflow: TextOverflow.ellipsis, style: F.s(14, c: p.soft)),
            ],
          ],
        ),
      );
    }

    return LiveFit(
      prompt: HearPrompt(
        ask: ask,
        onPlay: _say,
        word: !done
            ? null
            : q.form == 2
            ? Row(
                children: [
                  for (final d in [q.said, q.second!]) Expanded(child: HeardWord(d.h, d.p, app.m1(d), size: 60)),
                ],
              )
            : HeardWord(q.said.h, q.said.p, app.m1(q.said)),
      ),
      answers: [
        Row(
          children: [
            Expanded(child: option(0)),
            const SizedBox(width: 12),
            Expanded(child: option(1)),
          ],
        ),
      ],
      foot: HearFoot(
        onSkip: () => _pick(-1),
        after: !done
            ? null
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // what it was, over the buttons; the sound can be had again (Josh, 23 Dec 2026, mock s2)
                  Semantics(
                    liveRegion: true,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(picked == ans ? t.earRight : t.earWrong, style: F.s(18, w: FontWeight.w800, c: picked == ans ? p.good : p.bad)),
                          if (picked != ans) Text(app.dna.heardWas(_heard(q)), style: F.s(16, c: p.fg, h: 1.35)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Press(
                        onTap: _replay,
                        scale: .96,
                        label: t.earPlay,
                        child: Container(
                          height: 56,
                          constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .46),
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          decoration: BoxDecoration(color: p.sky.pc, borderRadius: BorderRadius.circular(999)),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon2(I.speaker, size: 22, color: p.sky.onPc),
                              const SizedBox(width: 9),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(t.earPlay, style: F.s(16, w: FontWeight.w700, c: p.sky.onPc)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: GoBtn(label: t.earNext, wide: true, onTap: _next)),
                    ],
                  ),
                ],
              ),
      ),
    );
  }

  Widget _end(BuildContext context) {
    final t = app.t, d = app.dna;
    final n = run!.length;
    // the pairs missed in this round, the first ones to hear again
    final miss = <String, EarQ>{
      for (final q in run!)
        if (q.ok != true) q.pair.key: q,
    }.values.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScoreHero(value: right, max: n, verdict: d.outOf(n), sub: t.earPassed(app.ear.passedUpTo(upTo), app.ear.total(upTo), 'HSK $upTo')),
        LaoshiAdvice(
          head: miss.isEmpty ? d.headAll : d.headOpen('${miss.first.pair.a.h} / ${miss.first.pair.b.h}'),
          items: [
            for (final q in miss.take(3))
              (
                han: '听',
                title: '${q.pair.a.h} ${q.pair.a.p} / ${q.pair.b.h} ${q.pair.b.p}',
                sub: t.earPlay,
                onTap: () => app.sayScript([TtsLine(q.pair.a.h, gapMs: 700), TtsLine(q.pair.b.h)], id: 'earend'),
              ),
          ],
        ),
        const SizedBox(height: 18),
        GoBtn(label: t.earAgain, wide: true, onTap: _start),
        QuietLink(t.wrFinish, onTap: () => backFrom(context)),
      ],
    );
  }
}
