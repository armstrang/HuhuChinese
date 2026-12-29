/// The chapter's story pictures (Josh, 23 Dec 2026: "maksimalkan di silabus"): what is said can be seen. Four pictures
/// follow the first dialogue (one per exchange), four more the second one (HSK 3 up), three show what the pattern means, and every word of the chapter has
/// its place in one of them (content/lesson `mark:`, artlib/story/). A level shows them once all its chapters have
/// the whole set ([StoryPics.on]), so no chapter looks half done; without the pictures on the phone each screen stays
/// as it was.
///
/// Sound goes where it teaches: the dialogue's lines and a new word are tapped to be heard; a picture question and the
/// pattern's phrases are read.
library;

import 'package:flutter/material.dart';

import '../../app/app.dart';
import '../../app/lesson.dart';
import '../../data/words.dart';
import '../art_img.dart';
import '../calm_kit.dart' show CalmList, RowAt;
import '../glass.dart';
import '../icons.dart';
import '../kit.dart' show Paper;
import '../motion.dart';
import '../theme.dart';
import '../py_scope.dart';
import 'common.dart';

class StoryPics {
  StoryPics._();

  /// tests and Josh's preview: show the pictures of a chapter before its level is complete
  static bool preview = false;

  /// one picture per exchange of a dialogue: 1–4 the first, 5–8 the second
  static const turns = 4;

  static String id(Lesson l, String pic) => '${l.ch.id}-$pic';

  /// the lesson has its set, its level is complete and the pictures are on the phone
  static bool on(Lesson l) =>
      l.block.patPics.isNotEmpty &&
      (preview || (LessonBook.cur?.pics.contains(l.ch.level) ?? false)) &&
      ArtStore.I.has(ArtImg.panelPath(id(l, '1')));

  /// the picture of a dialogue line: its exchange's, the farewell belongs to the last one
  static String ofTurn(Lesson l, DLine d) =>
      '${(d.turn < turns ? d.turn : turns - 1) + 1 + (l.second.isNotEmpty && d.talkId == l.second.first.talkId ? turns : 0)}';

  /// where a word is seen: its mark, else the picture of the first line that says it
  static PicMark? of(Lesson l, Word w) {
    final m = l.block.marks[w.h];
    if (m != null) return m;
    final d = said(l).where((d) => d.zh.contains(w.h)).firstOrNull;
    return d == null ? null : PicMark(ofTurn(l, d));
  }

  /// every line the pictures follow
  static Iterable<DLine> said(Lesson l) => [...first(l), ...l.second];

  /// the first dialogue's lines
  static List<DLine> first(Lesson l) =>
      l.dialogue.isEmpty ? const [] : [for (final d in l.dialogue) if (d.talkId == l.dialogue.first.talkId) d];

  /// how that sentence is read
  static String read(Lesson l, Word w, String zh) => zh == w.z && (w.zp ?? '').isNotEmpty
      ? w.zp!.replaceAll(RegExp('[{}]'), '')
      : [...said(l), ...l.block.patPics].where((d) => switch (d) { DLine x => x.zh, LLine x => x.zh, _ => '' } == zh).map((d) => switch (d) { DLine x => x.py, LLine x => x.py, _ => '' }).firstOrNull ?? '';

  /// the sentence to read with a word: what its picture says (the line of the exchange, or the pattern picture's phrase),
  /// else its own example
  static (String zh, String tr) sentence(Lesson l, Word w) {
    final m = of(l, w), at = m?.pic;
    if (m != null && m.own) return (w.z, app.tr(w));
    final p = m != null && m.pic.startsWith('p') ? l.block.patPics.elementAtOrNull((int.tryParse(m.pic.substring(1)) ?? 0) - 1) : null;
    if (p != null && p.zh.contains(w.h)) return (p.zh, p.trIn(app.lang));
    final lines = said(l).where((d) => d.zh.contains(w.h));
    final d = lines.where((d) => ofTurn(l, d) == at).firstOrNull ?? lines.firstOrNull;
    return d == null ? (w.z, app.tr(w)) : (d.zh, d.tr);
  }
}

/// one story picture as wide as its box (9 : 5, or [height] tall with its top and bottom cropped), a ring where to look
class StoryPic extends StatelessWidget {
  final String id;
  final double? height;
  final double radius;
  final PicMark? mark;

  /// read out by a screen reader (what the picture shows)
  final String label;
  const StoryPic(this.id, {super.key, this.height, this.radius = 0, this.mark, this.label = ''});

  @override
  Widget build(BuildContext context) {
    final m = mark;
    return Semantics(
      image: true,
      label: label,
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: LayoutBuilder(
          builder: (c, box) {
            final w = box.maxWidth, h = height ?? w / ArtImg.panelAspect;
            return SizedBox(
              height: h,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ArtImg.panel(id, width: w, height: h),
                  if (m != null && m.ring) _Ring(m, key: ValueKey('$id${m.x}${m.y}')),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// the ring drawn around the word's thing: it closes in once, then rests
class _Ring extends StatelessWidget {
  final PicMark m;
  const _Ring(this.m, {super.key});
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: calmOf(context) ? 1 : 0, end: 1),
    duration: motion(context, MD.slow),
    curve: Curves.easeOutCubic,
    builder: (_, v, _) => CustomPaint(painter: _RingPaint(m, v)),
  );
}

class _RingPaint extends CustomPainter {
  final PicMark m;
  final double v;
  const _RingPaint(this.m, this.v);
  @override
  void paint(Canvas cv, Size z) {
    if (v == 0) return;
    // the picture is 9 : 5 and fills the box by cropping
    const a = ArtImg.panelAspect;
    final (dw, dh) = z.width / z.height > a ? (z.width, z.width / a) : (z.height * a, z.height);
    final at = Offset((z.width - dw) / 2 + m.x * dw, (z.height - dh) / 2 + m.y * dh);
    final k = 1.35 - .35 * v;
    final o = Rect.fromCenter(center: at, width: m.rx * dw * 2 * k, height: m.ry * dw * 2 * k);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..isAntiAlias = true;
    cv.drawOval(o, paint..strokeWidth = 8 ..color = Colors.white.withValues(alpha: v));
    cv.drawOval(o, paint..strokeWidth = 4 ..color = const Color(0xFFA33B26).withValues(alpha: v));
  }

  @override
  bool shouldRepaint(_RingPaint o) => o.v != v || o.m != m;
}

/// a dialogue as a story (the first, or the [second]): each exchange its picture, then what the two say (a tap on a line says it)
class StoryDialogue extends StatelessWidget {
  final Lesson l;
  final bool py, tr;

  /// how many lines are shown (the 听 stage lets them in one by one); null = all
  final int? shown;
  final bool second;
  const StoryDialogue(this.l, {super.key, this.py = true, this.tr = true, this.shown, this.second = false});

  @override
  Widget build(BuildContext context) {
    final lines = second ? l.second : StoryPics.first(l);
    final n = shown == null ? lines.length : shown!.clamp(0, lines.length);
    final by = <String, List<DLine>>{};
    for (final d in lines.take(n)) {
      (by[StoryPics.ofTurn(l, d)] ??= []).add(d);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final e in by.entries)
          Padding(
            key: ValueKey('story${e.key}'),
            padding: const EdgeInsets.only(bottom: 14),
            child: Paper(
              padding: EdgeInsets.zero,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(17),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    StoryPic(StoryPics.id(l, e.key), label: e.value.first.tr),
                    for (final d in e.value) StoryLine(l, d, py: py, tr: tr),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// a line under its picture: 你's own on the warm ground, a tap says it
class StoryLine extends StatelessWidget {
  final Lesson l;
  final DLine d;
  final bool py, tr;
  const StoryLine(this.l, this.d, {super.key, this.py = true, this.tr = true});
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final me = d.learner;
    final ink = me ? p.sky.onPc : p.fg;
    final id = me ? l.learner : l.talkWhoFor(d.talkId);
    final who = castLabel(app, id);
    final easy = PyScope.of(context);
    return Press(
      onTap: lineCanHear(d) ? () => sayLine(d) : null,
      scale: .99,
      label: '$who: ${d.zh}',
      child: Container(
        color: me ? p.sky.pc : null,
        constraints: const BoxConstraints(minHeight: lessonTap),
        padding: const EdgeInsets.fromLTRB(16, 11, 16, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // a beginner sees the face: a lone hanzi before the line reads as its first word (你 你好)
            if (easy)
              Padding(padding: const EdgeInsets.only(top: 1, right: 12), child: Avatar(id, size: 32))
            else
            SizedBox(
              width: 30,
              child: Text(
                who.isEmpty ? '' : who.characters.first,
                textScaler: TextScaler.noScaling,
                locale: const Locale('zh', 'CN'),
                style: F.s(17, family: F.hz, w: FontWeight.w700, c: me ? ink : th.acc, h: 1.6),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(d.zh, locale: const Locale('zh', 'CN'), style: F.s(20, family: F.hz, w: FontWeight.w700, c: ink, h: 1.35)),
                  if (py && d.py.isNotEmpty) Text(d.py, style: F.s(14, c: ink, h: 1.4)),
                  if (tr && d.tr.isNotEmpty) Text(d.tr, style: F.s(16, c: me ? ink : p.soft, h: 1.4)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// what the pattern means, seen: its three pictures, each with its phrase (read, no sound)
class PatternPics extends StatelessWidget {
  final Lesson l;
  final bool py, tr;
  const PatternPics(this.l, {super.key, this.py = true, this.tr = true});
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final small = MediaQuery.sizeOf(context).width < 380 || MediaQuery.textScalerOf(context).scale(1) > 1.25;
    return CalmList([
      for (final (k, x) in l.block.patPics.indexed)
        RowAt(12 + (small ? 128 : 148) + 16, MergeSemantics(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
            child: Row(
              children: [
                SizedBox(width: small ? 128 : 148, child: StoryPic(StoryPics.id(l, 'p${k + 1}'), radius: 18, label: x.trIn(app.lang))),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(x.zh, locale: const Locale('zh', 'CN'), // a longer sentence a size smaller, so it does not leave one hanzi alone on its second line
                          style: F.s(x.zh.length > 7 ? 20 : 25, family: F.hz, w: FontWeight.w700, c: p.fg, h: 1.3)),
                      if (py) Text(x.py, style: F.s(14, c: p.soft, h: 1.35)),
                      if (tr) Text(x.trIn(app.lang), style: F.s(16, c: p.fg, h: 1.35)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        )),
    ]);
  }
}

/// a new word met in the story: where it is, how it sounds, what it means, the sentence it is in
class WordSeen extends StatelessWidget {
  final Lesson l;
  final Word w;

  /// the paper is at least this tall: the word stands in the room between its picture and its sentence
  final double tall;
  const WordSeen(this.l, this.w, {super.key, this.tall = 0});
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final m = StoryPics.of(l, w);
    final (zh, tr) = StoryPics.sentence(l, w);
    final at = zh.indexOf(w.h);
    final big = tall >= 540 && MediaQuery.textScalerOf(context).scale(1) <= 1.15;
    final hz = F.s(big ? 25 : 20, family: F.hz, w: FontWeight.w600, c: p.fg, h: 1.4);
    return Paper(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(17),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: tall),
          child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (m != null) StoryPic(StoryPics.id(l, m.pic), mark: m, label: app.m1(w)),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Column(
                children: [
                  Press(
                    onTap: app.canSay(w.h, pinyin: w.p) ? () => lessonSay(w.h, py: w.p) : null,
                    label: '${w.h}, ${w.p}, ${app.m1(w)}',
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(w.h, locale: const Locale('zh', 'CN'), style: F.s(big ? 84 : 64, raw: true, family: F.hz, w: FontWeight.w700, c: p.fg, h: 1.2)),
                          ),
                        ),
                        if (app.canSay(w.h, pinyin: w.p)) ...[
                          const SizedBox(width: 16),
                          Container(
                            width: 52,
                            height: 52,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(shape: BoxShape.circle, color: p.sky.pc),
                            child: Icon2(I.speaker, size: 24, color: p.sky.onPc),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Text(w.p, style: F.s(20, w: FontWeight.w600, c: p.fg, h: 1.35)),
                  Text(app.m(w), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: F.s(17, c: p.soft, h: 1.4)),
                ],
              ),
            ),
            if (zh.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Column(
                  children: [
                    Container(height: 1, color: p.line, margin: const EdgeInsets.only(bottom: 16)),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text.rich(
                        TextSpan(
                          children: at < 0
                              ? [TextSpan(text: zh)]
                              : [
                                  TextSpan(text: zh.substring(0, at)),
                                  TextSpan(text: w.h, style: TextStyle(color: th.acc)),
                                  TextSpan(text: zh.substring(at + w.h.length)),
                                ],
                        ),
                        locale: const Locale('zh', 'CN'),
                        style: hz,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Align(alignment: Alignment.centerLeft, child: PyLine(zh, py: StoryPics.read(l, w, zh))),
                    Align(alignment: Alignment.centerLeft, child: Text(tr, style: F.s(16, c: p.soft, h: 1.4))),
                  ],
                ),
              ),
          ],
          ),
        ),
      ),
    );
  }
}
