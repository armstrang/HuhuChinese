/// Pasangan nada / Tone Pairs inside Sharp Ear (app/tone_pairs.dart): the 20 pairs as a grid that shows the weak
/// ones, then a round of ten: hear a word, pick its pair of four, see the word, say it (when the phone can listen).
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/haptics.dart';
import '../app/tone_pairs.dart';
import '../data/pinyin.dart';
import 'glass.dart';
import 'calm_kit.dart';
import 'kit.dart';
import 'lesson/stage_flow.dart' show TiruMic;
import 'live.dart';
import 'motion.dart' show fadeThrough, throughIn, throughOut, topStack;
import 'practice_kit.dart';
import 'theme.dart';
import 'word_ui.dart' show speak;

/// the pair as the learner reads it: "2 + 4", "3 + ringan"
String pairLabel(String k) => '${k[0]} + ${k[1] == '5' ? app.t.tpNeu : k[1]}';

/// the pair sung on "ma": "má mà", "mǎ ma"
String pairMa(String k) => '${markTone('ma', int.parse(k[0]))} ${markTone('ma', int.parse(k[1]))}';

class TonePairsView extends StatefulWidget {
  final int upTo;
  final ValueChanged<PracticeHead> onHead;
  const TonePairsView({super.key, required this.upTo, required this.onHead});
  @override
  State<TonePairsView> createState() => _TonePairsState();
}

class _TonePairsState extends State<TonePairsView> {
  late final tp = TonePairs(app);
  List<TpQ>? run;
  int i = 0, right = 0, t0 = 0;

  void _head() => widget.onHead(
    run != null && i < run!.length
        ? PracticeHead(null, _leave, marks: [for (final q in run!) q.picked == null ? null : q.ok], i: i)
        : PracticeHead(app.t.tpSub, null),
  );

  void _leave() {
    app.stopSpeaking();
    setState(() => run = null);
    _head();
  }

  @override
  void dispose() {
    app.stopSpeaking();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _head();
    });
  }

  void _start() {
    final r = tp.round(widget.upTo);
    if (r.isEmpty) return;
    setState(() {
      run = r;
      i = 0;
      right = 0;
    });
    _head();
    unawaited(_say());
  }

  Future<void> _say() async {
    final q = run![i];
    t0 = DateTime.now().millisecondsSinceEpoch;
    await speak(q.word.h, pinyin: q.word.p, id: 'tp$i');
  }

  void _pick(String k) {
    final q = run![i];
    if (q.picked != null) return;
    tp.answer(q, k, DateTime.now().millisecondsSinceEpoch - t0);
    q.ok ? Hx.ok() : Hx.no();
    setState(() {
      if (q.ok) right++;
    });
    _head();
  }

  int? _said; // the score of the word said after its answer

  void _next() {
    app.stopSpeaking();
    setState(() {
      i++;
      _said = null;
    });
    _head();
    if (i >= run!.length) {
      Hx.win();
      return;
    }
    unawaited(_say());
  }

  @override
  Widget build(BuildContext context) {
    final String key;
    final Widget body;
    if (run == null) {
      key = 'intro';
      body = _intro(context);
    } else if (i >= run!.length) {
      key = 'end';
      body = _end(context);
    } else {
      key = 'q$i';
      body = _q(context, run![i]);
    }
    final live = run != null && i < run!.length;
    return AnimatedSwitcher(
      // a round fills the screen, the opening and the end stand in the page: two switchers, never one between them
      key: ValueKey(live),
      duration: throughIn(context),
      reverseDuration: throughOut(context),
      layoutBuilder: live ? (cur, prev) => Stack(fit: StackFit.expand, children: [...prev, ?cur]) : topStack,
      transitionBuilder: fadeThrough,
      child: RepaintBoundary(key: ValueKey(key), child: body),
    );
  }

  Widget _intro(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final av = tp.available(widget.upTo);
    final weak = tp.weak().where(av.contains).length;
    return Paper(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text('声', style: F.s(44, family: F.brush, c: th.acc, h: 1)),
              const SizedBox(width: 14),
              Expanded(child: Text(t.tpIntro, style: F.s(14.5, c: p.fg, h: 1.45))),
            ],
          ),
          const SizedBox(height: 16),
          TonePairGrid(tp: tp, upTo: widget.upTo),
          const SizedBox(height: 10),
          Text(t.tpRows, style: F.s(12.5, c: p.soft, h: 1.4)),
          Text(t.tpLegend, style: F.s(12.5, c: p.soft, h: 1.4)),
          const SizedBox(height: 12),
          Text(t.tpWeakN(weak), style: F.s(13.5, w: FontWeight.w700, c: p.soft, h: 1.4)),
          const SizedBox(height: 16),
          if (!app.canSpeak())
            Text(t.earNoTts, style: F.s(14, c: p.bad, h: 1.4))
          else if (av.isEmpty)
            Text(t.tpNoWords, style: F.s(14.5, c: p.fg, h: 1.4))
          else
            GoBtn(label: t.earGo, wide: true, onTap: _start),
        ],
      ),
    );
  }

  Widget _q(BuildContext context, TpQ q) {
    final p = Th.of(context).p;
    final t = app.t, d = app.dna;
    final done = q.picked != null;
    final w = q.word;
    Widget opt(String k) {
      final isAns = k == q.key, isPick = k == q.picked;
      return HearTile(
        label: pairLabel(k),
        onTap: done ? null : () => _pick(k),
        state: !done ? null : (isAns ? true : (isPick ? false : null)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(pairMa(k), style: F.s(25, w: FontWeight.w800, c: done && !isAns && !isPick ? p.soft : p.fg, h: 1.2)),
            const SizedBox(height: 2),
            Text(t.tpPair(k[0], k[1] == '5' ? t.tpNeu : k[1]), textAlign: TextAlign.center, style: F.s(16, c: p.soft)),
          ],
        ),
      );
    }

    return LiveFit(
      prompt: HearPrompt(ask: d.whichTone, onPlay: _say, word: done ? HeardWord(w.h, w.p, app.m1(w)) : null),
      answers: [
        for (var row = 0; row < 2; row++) ...[
          if (row == 1) const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: opt(q.opts[row * 2])),
                const SizedBox(width: 12),
                Expanded(child: opt(q.opts[row * 2 + 1])),
              ],
            ),
          ),
        ],
      ],
      foot: HearFoot(
        onSkip: () => _pick(''),
        after: !done
            ? null
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      // say it too: only where the phone can listen (the offline model, or its recognizer)
                      if (app.canListen) ...[
                        TiruMic(
                          key: ValueKey('say$i'),
                          target: w.h,
                          small: true,
                          onScore: (sc, _) {
                            tp.spoken(q, sc);
                            setState(() => _said = sc);
                          },
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(child: GoBtn(label: t.earNext, wide: true, onTap: _next)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _said != null ? t.lsLineScore(_said!) : (q.key == '33' ? t.tp33 : (app.canListen ? d.tryIt : (q.ok ? t.earRight : t.tpWrong))),
                    style: F.s(14, c: p.soft, h: 1.35),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _end(BuildContext context) {
    final t = app.t, d = app.dna;
    final n = run!.length;
    final weak = tp.weak().where(tp.available(widget.upTo).contains).toList();
    // no pair is weak on the record yet: the ones missed just now
    if (weak.isEmpty) weak.addAll({for (final q in run!) if (!q.ok) q.key});
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScoreHero(value: right, max: n, verdict: d.outOf(n)),
        LaoshiAdvice(
          head: weak.isEmpty ? d.headAll : d.headOpen(pairMa(weak.first)),
          items: [
            for (final k in weak.take(3))
              (
                han: '声',
                title: pairMa(k),
                sub: t.tpPair(k[0], k[1] == '5' ? t.tpNeu : k[1]),
                onTap: null,
              ),
          ],
        ),
        const SizedBox(height: 18),
        GoBtn(label: weak.isEmpty ? t.earAgain : t.tpWeakNow, wide: true, onTap: _start),
        QuietLink(t.wrFinish, onTap: _leave),
      ],
    );
  }
}

/// the 20 pairs: rows = the first tone, columns = the second; a cell shows how often the pair was heard right
/// (weak in the bad colour, steady in the good one, not tried plain, no word at the level dimmed)
class TonePairGrid extends StatelessWidget {
  final TonePairs tp;
  final int upTo;
  const TonePairGrid({super.key, required this.tp, required this.upTo});

  static const _cellH = 40.0, _headW = 34.0, _gap = 5.0;
  static const _steady = .85; // a pair heard right this often (and asked enough) counts as steady

  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final av = tp.available(upTo).toSet();
    Widget head(String s) => SizedBox(
      height: 24,
      child: Center(child: Text(s, style: F.s(13, w: FontWeight.w700, c: p.soft))),
    );
    Widget cell(String k) {
      final sh = tp.share(k);
      final n = tp.asked(k);
      final weak = tp.isWeak(k);
      final steady = sh != null && n >= weakMinAsked && sh >= _steady;
      final tint = weak ? p.bad : (steady ? p.good : null);
      return Semantics(
        label: '${pairLabel(k)}${sh == null ? '' : ', ${(sh * 100).round()}%'}',
        child: Opacity(
          opacity: av.contains(k) ? 1 : .4,
          child: Container(
            height: _cellH,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: tint == null ? p.sunk : Color.alphaBlend(tint.withValues(alpha: .18), p.surface),
              borderRadius: BorderRadius.circular(10),
              border: tint == null ? null : Border.all(color: tint, width: 1.5),
            ),
            child: Text(
              !av.contains(k) ? '–' : (sh == null ? '' : '${(sh * 100).round()}%'),
              style: F.s(12.5, w: FontWeight.w700, c: p.fg),
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        Row(
          children: [
            const SizedBox(width: _headW),
            for (var b = 1; b <= 5; b++) Expanded(child: head(markTone('ma', b))),
          ],
        ),
        for (var a = 1; a <= 4; a++)
          Padding(
            padding: const EdgeInsets.only(top: _gap),
            child: Row(
              children: [
                SizedBox(width: _headW, child: head(markTone('ma', a))),
                for (var b = 1; b <= 5; b++)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(left: b == 1 ? 0 : _gap),
                      child: cell('$a$b'),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
