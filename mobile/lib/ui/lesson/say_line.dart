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
import '../glass.dart';
import '../icons.dart';
import '../kit.dart' show Hit48, Paper;
import '../peek.dart';
import '../theme.dart';
import '../py_scope.dart';
import '../widgets.dart' show gluePieces;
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

/// says the character [h] as it is read in the line [zh]; where its syllable alone has no recording, the word it stands in
Future<void> sayChar(String zh, String h) async {
  final i = zh.indexOf(h);
  final r = i < 0 ? null : LessonLex.of(app).readAt(zh, i);
  if (r == null) return lessonSay(h);
  if (r.syl.isNotEmpty && app.canSay(h, pinyin: r.syl)) return lessonSay(h, py: r.syl);
  return lessonSay(r.word, py: r.py);
}

/// the line itself: who says it, the hanzi (what went wrong in the accent, underlined), pinyin and meaning as the
/// level allows; [null] zh = the other person is still "typing"
class SayLine extends StatelessWidget {
  final String ask;
  final String? zh, py, tr;
  final List<bool>? ok;
  /// [before] stands over the bubble (what the other person said), [who] at its left (their picture); [mine] = your own
  /// part of the talk, at the right
  final Widget? reveal, before, who;
  final bool mine;
  final void Function(Word w)? onWord;
  const SayLine({
    super.key,
    required this.ask,
    required this.zh,
    this.py,
    this.tr,
    this.ok,
    this.reveal,
    this.before,
    this.who,
    this.mine = false,
    this.onWord,
  });

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final x = zh;
    final n = x?.runes.length ?? 0;
    final size = n > 26 ? 25.0 : 30.0;
    final st = F.s(size, raw: true, family: F.hz, w: FontWeight.w700, c: p.fg, h: 1.35);
    final off = st.copyWith(
      color: th.acc,
      decoration: TextDecoration.underline,
      decorationColor: th.acc,
      decorationThickness: 1.5,
    );
    var at = 0;
    const r = Radius.circular(24), tip = Radius.circular(7);
    final bubble = Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 16, 18, 18),
      decoration: BoxDecoration(
        color: p.cardC,
        borderRadius: BorderRadius.only(topLeft: mine ? r : tip, topRight: r, bottomLeft: r, bottomRight: mine ? tip : r),
        border: Border.all(color: p.line),
      ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(ask, style: F.s(16, w: FontWeight.w600, c: th.acc, h: 1.3)),
            const SizedBox(height: 4),
            if (x == null)
              Semantics(label: app.t.lsTyping, excludeSemantics: true, child: Text('…', style: st))
            else
              Semantics(
                label: x,
                child: Wrap(
                  children: gluePieces([
                    for (final (s, w) in LessonLex.of(app).cut(x))
                      (s, () {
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
                      }()),
                  ]),
                ),
              ),
            if (py != null && py!.isNotEmpty) ...[const SizedBox(height: 6), Text(py!, style: F.s(17, c: p.fg, h: 1.35))],
            if (tr != null && tr!.isNotEmpty) ...[const SizedBox(height: 2), Text(tr!, style: F.s(16, c: p.soft, h: 1.4))],
            ?reveal,
          ],
        ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ?before,
          if (who != null)
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [who!, const SizedBox(width: 10), Expanded(child: bubble)])
          else
            Padding(padding: EdgeInsets.only(left: mine ? 28 : 0, right: mine ? 0 : 28), child: bubble),
        ],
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

  /// the line that was said: its characters are heard as they are read there
  final String zh;
  final String? note, tip;

  /// this many characters are named one by one
  static const most = 6;
  const SayScore({super.key, required this.score, required this.passed, this.again = const {}, this.zh = '', this.note, this.tip});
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
                        onTap: lessonCanHear() ? () => sayChar(zh, h) : null,
                        label: again[h]! ? '$h, ${t.lsToneOff}' : h,
                        child: Hit48(
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(h, locale: const Locale('zh', 'CN'), style: F.s(25, family: F.hz, w: FontWeight.w700, c: p.fg, h: 1.2)),
                              PyLine(h, py: LessonLex.of(app).readAt(zh, math.max(0, zh.indexOf(h)))?.syl, size: 14),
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
    final p = Th.pal(context);
    return LayoutBuilder(
      builder: (context, box) => Stack(
        children: [
          Center(child: mic),
          if (onHear != null)
            Positioned(
              left: math.max(0, box.maxWidth / 2 - 138),
              top: 24,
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

/// what is wrong with the microphone, on the ground under it
class MicNote extends StatelessWidget {
  final String text;
  const MicNote(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    container: true,
    child: Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: Text(text, textAlign: TextAlign.center, style: F.s(16, w: FontWeight.w700, c: Th.pal(context).fg, h: 1.35)),
    ),
  );
}
