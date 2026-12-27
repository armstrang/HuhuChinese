/// Small pieces shared by the listening practices inside Sharp Ear (Tone Pairs, Dictation): what a practice tells the
/// screen's header, the round play button, the loading skeleton, a coloured mark under a syllable.
library;

import 'calm_kit.dart' show ScoreHero;
import 'ans_mark.dart';
import 'answer_room.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/app.dart';
import 'glass.dart';
import 'icons.dart';
import 'kit.dart';
import 'theme.dart';
import 'word_ui.dart' show speak;
import 'motion.dart' show fadeSwap;

/// what a practice shows in the screen's capsule: a progress line ("3 / 10") and how to leave its run (null: none)
class PracticeHead {
  final String? sub;
  final VoidCallback? onBack;

  /// a round on its way: per question right, wrong or not answered yet, and the one asked now
  final List<bool?>? marks;
  final int i;

  /// outside a round: its button (null: nothing to start), and whether the page is a round's result
  final VoidCallback? onStart;
  final String? start;
  final bool ended;

  /// the result's score, for the page's ground
  final ScoreHero? hero;
  const PracticeHead(this.sub, this.onBack, {this.marks, this.i = 0, this.onStart, this.start, this.ended = false, this.hero});
}

/// a question that is heard: the big button in the painting's middle, what is asked under it; once answered the word
/// itself takes its place ([word]), so the page stays one thing
class HearPrompt extends StatelessWidget {
  final String ask;
  final VoidCallback onPlay;
  final Widget? word;
  const HearPrompt({super.key, required this.ask, required this.onPlay, this.word});
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    // as tall as the word that follows, so nothing below it moves
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 172),
      child: AnimatedSwitcher(
        transitionBuilder: fadeSwap,
        duration: motion(context, MD.base),
        child: word != null
            ? Center(key: const ValueKey('w'), child: word)
            : Column(
                key: const ValueKey('q'),
                mainAxisSize: MainAxisSize.min,
                children: [
                  PlayDisc(onTap: onPlay),
                  const SizedBox(height: 18),
                  Text(ask, textAlign: TextAlign.center, style: F.s(25, w: FontWeight.w800, c: p.fg, h: 1.2, ls: -.3)),
                ],
              ),
      ),
    );
  }
}

/// the word that was heard: big, its pinyin, its meaning; a tap says it again
class HeardWord extends StatelessWidget {
  final String h, py, m;
  final double size;
  const HeardWord(this.h, this.py, this.m, {super.key, this.size = 80});
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    return Press(
      onTap: () => speak(h, pinyin: py),
      label: '$h, $py, $m, ${app.t.earPlay}',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              h,
              textScaler: TextScaler.noScaling,
              locale: const Locale('zh', 'CN'),
              style: F.s(size, family: F.hz, w: FontWeight.w700, c: p.fg, h: 1.15),
            ),
          ),
          Text(py, textAlign: TextAlign.center, style: F.s(20, w: FontWeight.w700, c: p.fg, h: 1.3)),
          Text(m, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: F.s(16, c: p.fg, h: 1.3)),
        ],
      ),
    );
  }
}

/// one answer of two or four, big enough for a thumb; right and wrong told by the edge, the fill and a mark
class HearTile extends StatelessWidget {
  final Widget child;
  final String label;
  final VoidCallback? onTap;

  /// null = not answered; true = the right one; false = the wrong pick; anything else stays plain ([dim])
  final bool? state;
  final bool dim;
  final double height;
  const HearTile({super.key, required this.child, required this.label, this.onTap, this.state, this.dim = false, this.height = 88});
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final c = state == null ? null : (state! ? p.good : p.bad);
    return Press(
      onTap: onTap,
      scale: .95,
      label: state == null ? label : '$label, ${state! ? app.t.earRight : app.t.earWrong}',
      child: Stack(
        children: [
      AnimatedContainer(
        duration: motion(context, MD.base),
        constraints: BoxConstraints(minHeight: math.max(height, AnsRoom.of(context) ?? 0)),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: state == null ? p.cardC : (state! ? p.sky.okBg : p.sky.badBg),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: c ?? p.line, width: c == null ? 1 : 1.5),
        ),
        child: AnsText(tile: true, child: child),
      ),
          if (state case final ok?) Positioned(right: 9, top: 9, child: AnsMark(ok: ok, size: 24)),
        ],
      ),
    );
  }
}

/// under the answers, always the same height: the way past the question, then [after] once it is answered
class HearFoot extends StatelessWidget {
  final VoidCallback onSkip;
  final Widget? after;
  const HearFoot({super.key, required this.onSkip, this.after});
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.paddingOf(context).bottom + 14),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 104),
      child: Align(
        alignment: Alignment.topCenter,
        heightFactor: 1,
        child:
            after ??
            Press(
              onTap: onSkip,
              label: app.t.lsSkipQ,
              child: Hit48(Text(app.t.lsSkipQ, style: F.s(16, c: Th.of(context).p.soft))),
            ),
      ),
    ),
  );
}

/// right or not, in words, and what there is to know about it; it stands over the button that goes on
class HearVerdict extends StatelessWidget {
  final bool ok;
  final String? note;
  const HearVerdict({super.key, required this.ok, this.note});
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(ok ? app.t.earRight : app.t.earWrong, style: F.s(17, w: FontWeight.w800, c: ok ? p.good : p.bad)),
            if (note case final n?) Text(n, style: F.s(16, c: p.fg, h: 1.35)),
          ],
        ),
      ),
    );
  }
}

/// the big round "hear it" button of a question, the same everywhere; a ring round it while the voice speaks
class PlayDisc extends StatelessWidget {
  final VoidCallback onTap;
  final String? label;
  const PlayDisc({super.key, required this.onTap, this.label});
  static const size = 104.0;
  @override
  Widget build(BuildContext context) {
    final s = Th.of(context).p.sky;
    return Press(
      onTap: onTap,
      scale: .94,
      label: label ?? app.t.earPlay,
      child: ValueListenableBuilder<String?>(
        valueListenable: app.activeTts,
        child: Icon2(I.speaker, size: 44, color: s.onPrimary),
        builder: (c, active, icon) => AnimatedContainer(
          duration: motion(c, MD.base),
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: s.primary,
            shape: BoxShape.circle,
            border: Border.all(color: s.onPrimary.withValues(alpha: active == null ? 0 : .7), width: 3),
          ),
          alignment: Alignment.center,
          child: icon,
        ),
      ),
    );
  }
}

/// the shape of a practice's first card while its data loads (no spinner): a title line, two text lines, a button
class PracticeSkeleton extends StatelessWidget {
  const PracticeSkeleton({super.key});
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    Widget bar(double w, double h) => Container(
      width: w,
      height: h,
      decoration: BoxDecoration(color: p.sunk, borderRadius: BorderRadius.circular(h / 2)),
    );
    return Paper(
      child: Semantics(
        label: app.t.pkLoading,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                bar(44, 44),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [bar(double.infinity, 12), const SizedBox(height: 8), bar(180, 12)],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            bar(140, 10),
            const SizedBox(height: 22),
            bar(double.infinity, 56),
          ],
        ),
      ),
    );
  }
}

/// a small legend dot with its word
class MarkKey extends StatelessWidget {
  final Color color;
  final String text;
  const MarkKey(this.color, this.text, {super.key});
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(text, style: F.s(12.5, c: p.soft)),
      ],
    );
  }
}
