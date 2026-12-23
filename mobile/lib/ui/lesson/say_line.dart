/// A line to say back, alone on its page (Josh, 23 Dec 2026, mock a1): the line large and near the middle, what the try
/// scored under it with the characters to say again, one big microphone at the thumb and the speaker beside it. 仿 Tiru
/// and Latihan bicara use the same pieces.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/app.dart';
import '../../app/chapter_quiz.dart';
import '../../app/haptics.dart';
import '../../app/lesson.dart';
import '../../app/speech.dart' show isHan;
import '../../data/words.dart';
import '../calm_kit.dart';
import '../glass.dart';
import '../icons.dart';
import '../kit.dart' show Hit48, Paper;
import '../peek.dart';
import '../theme.dart';
import 'common.dart';
import 'stage_flow.dart' show TiruScore;

/// the characters of [zh] to say again after a try, each once: true = only its tone was off
Map<String, bool> sayAgain(String zh, List<bool>? ok, List<bool>? tone) {
  final chs = zh.runes.map(String.fromCharCode).toList();
  final again = <String, bool>{};
  if (ok == null) return again;
  for (var k = 0; k < chs.length && k < ok.length; k++) {
    if (ok[k] || !isHan(chs[k])) continue;
    again[chs[k]] = (again[chs[k]] ?? true) && tone != null && k < tone.length && tone[k];
  }
  return again;
}

/// the line itself: who says it, the hanzi (what went wrong in the accent, underlined), pinyin and meaning as the
/// level allows; [null] zh = the other person is still "typing"
class SayLine extends StatelessWidget {
  final String seal, ask;
  final String? zh, py, tr;
  final List<bool>? ok;
  final Widget? reveal, before;
  final void Function(Word w)? onWord;
  const SayLine({
    super.key,
    required this.seal,
    required this.ask,
    required this.zh,
    this.py,
    this.tr,
    this.ok,
    this.reveal,
    this.before,
    this.onWord,
  });

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final x = zh;
    final n = x?.runes.length ?? 0;
    final size = n > 26 ? 25.0 : (n > 16 ? 30.0 : 35.0);
    final st = F.s(size, raw: true, family: F.hz, w: FontWeight.w700, c: p.fg, h: 1.35);
    final off = st.copyWith(
      color: th.acc,
      decoration: TextDecoration.underline,
      decorationColor: th.acc,
      decorationThickness: 1.5,
    );
    var at = 0;
    return SkyBlock(
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 20),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ?before,
            Row(
              children: [
                ExcludeSemantics(
                  child: Text(seal, textScaler: TextScaler.noScaling, style: F.s(20, family: F.brush, c: th.acc, h: 1)),
                ),
                const SizedBox(width: 9),
                Expanded(child: Text(ask, style: F.s(16, c: p.soft, h: 1.3))),
              ],
            ),
            const SizedBox(height: 8),
            if (x == null)
              Semantics(label: app.t.lsTyping, excludeSemantics: true, child: Text('…', style: st))
            else
              Semantics(
                label: x,
                child: Wrap(
                  children: [
                    for (final (s, w) in LessonLex.of(app).cut(x))
                      () {
                        final from = at;
                        at += s.runes.length;
                        final text = Text.rich(
                          TextSpan(
                            children: [
                              for (final (k, r) in s.runes.indexed)
                                TextSpan(
                                  text: String.fromCharCode(r),
                                  style: ok != null && from + k < ok!.length && !ok![from + k] && isHan(String.fromCharCode(r)) ? off : null,
                                ),
                            ],
                          ),
                          locale: const Locale('zh', 'CN'),
                          style: st,
                        );
                        if (w == null || onWord == null) return ExcludeSemantics(child: text);
                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          excludeFromSemantics: true,
                          onTap: () {
                            Hx.tick();
                            onWord!(w);
                            Peek.show(context, w);
                          },
                          child: ExcludeSemantics(child: text),
                        );
                      }(),
                  ],
                ),
              ),
            if (py != null && py!.isNotEmpty) ...[const SizedBox(height: 6), Text(py!, style: F.s(17, c: p.fg, h: 1.35))],
            if (tr != null && tr!.isNotEmpty) ...[const SizedBox(height: 2), Text(tr!, style: F.s(16, c: p.soft, h: 1.4))],
            ?reveal,
          ],
        ),
      ),
    );
  }
}

/// what the best try scored: the number in its ring, how far it is from 80, the characters to say again (a tap says
/// one; "nada" under one said in another tone)
class SayScore extends StatelessWidget {
  final int score;
  final bool passed;
  final Map<String, bool> again;
  final String? note, tip;

  /// this many characters are named one by one
  static const most = 6;
  const SayScore({super.key, required this.score, required this.passed, this.again = const {}, this.note, this.tip});
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t, d = app.dna;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Paper(
        padding: const EdgeInsets.fromLTRB(18, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                TiruScore(score),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    passed ? t.lsGoodLbl : (score >= 60 ? d.nearly(ChapterQuiz.shadowPass) : t.lsNotYetLbl),
                    style: F.s(17, w: FontWeight.w800, c: passed ? p.good : p.fg, h: 1.3),
                  ),
                ),
              ],
            ),
            // nearly all of it: the line shows them already, one long row of characters would only repeat it
            if (again.length > most && !passed)
              Padding(padding: const EdgeInsets.only(top: 6), child: Text(d.wholeAgain, style: F.s(16, c: p.soft, h: 1.4)))
            else if (again.isNotEmpty && !passed)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Wrap(
                  spacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Padding(padding: const EdgeInsets.only(right: 4), child: Text(t.lsAgainHan, style: F.s(16, c: p.soft))),
                    for (final h in again.keys)
                      Press(
                        onTap: lessonCanHear() ? () => lessonSay(h) : null,
                        label: again[h]! ? '$h, ${t.lsToneOff}' : h,
                        child: Hit48(
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(h, locale: const Locale('zh', 'CN'), style: F.s(25, family: F.hz, w: FontWeight.w700, c: p.fg, h: 1.2)),
                              if (again[h]!)
                                ExcludeSemantics(child: Text(t.lsToneOff, style: F.s(14, w: FontWeight.w700, c: th.acc, h: 1.1))),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            if (note != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text(note!, style: F.s(14, c: p.soft, h: 1.4))),
            if (tip != null && tip!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.shTip, style: F.s(14, w: FontWeight.w700, c: p.soft)),
                    Text(tip!, style: F.s(16, c: p.fg, h: 1.4)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// the big microphone in the middle of the bottom edge, the speaker at its left
class MicBar extends StatelessWidget {
  /// a big [TiruMic] (its own line of text is under it)
  final Widget mic;
  final VoidCallback? onHear;
  const MicBar({super.key, required this.mic, this.onHear});
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    return LayoutBuilder(
      builder: (context, box) => Stack(
        children: [
          Center(child: mic),
          if (onHear != null)
            Positioned(
              left: math.max(0, box.maxWidth / 2 - 134),
              top: 18,
              child: Press(
                onTap: onHear,
                scale: .92,
                label: app.t.lsAskPlay,
                child: Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: p.sky.pc, shape: BoxShape.circle),
                  child: Icon2(I.speaker, size: 23, color: p.sky.onPc),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
