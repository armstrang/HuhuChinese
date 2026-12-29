/// The guided lesson's shared pieces (ui/lesson.dart): the scene picture (art, else the scroll's ink drawing), the
/// cast, a dialogue bubble whose words can be tapped, the answer box (type, or speak where the phone listens), the
/// pieces to put in order, a list of options, the verdict card and the one main button.
library;

export 'answers.dart';

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/app.dart';
import '../../app/chapter_quiz.dart' show QItem, QKind;
import '../../app/haptics.dart';
import '../../app/lesson.dart';
import '../../app/me.dart';
import '../../app/native.dart';
import '../../app/syllabus_content.dart';
import '../../app/voice_pack.dart';
import '../../data/words.dart';
import '../art_img.dart';
import '../glass.dart';
import '../icons.dart';
import '../kit.dart';
import '../motion.dart';
import '../peek.dart';
import '../py_scope.dart';
import '../flat.dart' show drawPlace, groundWave, horizon, placeCols;
import '../theme.dart';
import '../widgets.dart' show gluePieces;
import 'motion_fx.dart' show Burst;

/// buttons and options keep this height even on small phones
const lessonTap = 48.0;

/// a phone this short gets the compact layout (smaller picture, tighter gaps)
const lessonSmallH = 560.0;

bool lessonSmall(BuildContext c) => MediaQuery.sizeOf(c).height < lessonSmallH;

/// the words' recordings are there (a sentence is asked for on its own: `app.canSay`)
bool lessonCanHear() => app.canSpeak() && app.ttsOK;

/// a word asked by ear is heard here; one without a recording shows its pinyin instead (HSK 3 up)
bool lessonHears(QItem q) => lessonCanHear() && app.lm.said(q.say, q.sayPy ?? '');

/// a dialogue line can be heard: the other person's recording, or the model answer's
bool lineCanHear(DLine d) => app.canSpeak() && d.voice.available || app.canSay(d.zh, pinyin: d.py);

/// the microphone with the offline recognizer (Android); elsewhere answers are typed
bool lessonCanTalk() => Native.I.isAndroid || app.canListen;

int _lessonSaySeq = 0;

/// whether a picture-based review item's art is already on the phone
bool lessonCanShowItem(String kind, String claim, String chId) {
  if (kind == QKind.see.name) return ArtStore.I.has(ArtImg.panelPath(claim));
  if (kind == QKind.scene.name) {
    final sceneId = LessonBook.cur?.block(chId).scene ?? chId;
    return ArtImg.hasScene(sceneId);
  }
  return true;
}

/// says a dialogue line, a word or a sentence of the lesson and ends when it was heard
Future<void> lessonSay(String zh, {String? py, VoiceLine? voice, String clip = ''}) async {
  if (zh.isEmpty) return;
  final seq = ++_lessonSaySeq;
  if (clip.isNotEmpty && await VoicePack.instance.playClip(clip)) return;
  if (seq != _lessonSaySeq) return;
  if (voice != null && await voice.play()) return;
  if (seq != _lessonSaySeq) return;
  final own = app.canSpeak() ? VoicePack.instance.find(zh, pinyin: py) : null;
  if (own != null) await VoicePack.instance.playClip(own);
}

/// a line of the chapter's dialogue with its own recording (the closing line and the lines with slots too)
Future<void> sayLine(DLine d) => lessonSay(d.zh, py: d.py, voice: d.voice);

/// the lines one after another, each in its own voice; anything else that is said, or [lessonStopAudio], ends it
Future<void> sayLines(Iterable<DLine> lines) async {
  lessonStopAudio();
  var mine = _lessonSaySeq;
  for (final d in lines) {
    if (!lineCanHear(d)) continue;
    final said = sayLine(d);
    mine = _lessonSaySeq;
    await said;
    if (mine != _lessonSaySeq) return;
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (mine != _lessonSaySeq) return;
  }
}

/// stops what is said on exit
void lessonStopAudio() {
  _lessonSaySeq++;
  app.stopSpeaking();
  unawaited(VoicePack.instance.stop());
}

/// a step's title and line under it (round 2: the step's seal moved into the step bar above, so it shows once)
class StepHead extends StatelessWidget {
  final String seal, title;
  final String? sub;
  const StepHead(this.seal, this.title, {super.key, this.sub});
  @override
  Widget build(BuildContext context) {
    final p = skyInkOf(context); // it stands on the painting
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: F.s(18, w: FontWeight.w800, c: p.fg)),
                if (sub != null && sub!.isNotEmpty) Text(sub!, style: F.s(13.5, c: p.soft, h: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// the scene: its picture, or the ink drawing of the chapter's place on silk when the art isn't there
class LessonPic extends StatelessWidget {
  final String sceneId;
  final Scene place;
  final double height;
  final List<LSpot> spots;
  final void Function(String h)? onSpot;

  /// the place's name on a pill at the picture's lower left (the 景 step, round 2)
  final String? label;

  /// the corners (0 inside a paper that rounds its own)
  final double radius;
  const LessonPic({
    super.key,
    required this.sceneId,
    required this.place,
    this.height = 150,
    this.spots = const [],
    this.onSpot,
    this.label,
    this.radius = 20,
  });
  /// the widest the picture's box gets (width : height). The scene is 3 : 2 and fills the box by cropping (BoxFit.cover),
  /// so a wider box cuts its top and bottom; make_art.py keeps every thing to find inside the band a 2 : 1 box still
  /// shows (UI audit round 2, batch I, QA UR2-2), so a picture with things to find grows taller on a wide screen
  /// instead of thinner.
  static const maxAspect = 2.0;

  /// the box's height for [width]: [height], or taller when the box would be wider than [maxAspect]
  static double heightFor(double width, double height) => math.max(height, width / maxAspect);

  /// where a point of the scene (x, y as 0..1) lands in a [w] × [h] box that shows the 3 : 2 picture with BoxFit.cover,
  /// centred: the cropped part is left out, so the dot sits on the thing at any box size
  static Offset scenePoint(double x, double y, double w, double h) {
    const a = ArtImg.sceneAspect;
    final (dw, dh) = w / h > a ? (w, w / a) : (h * a, h);
    return Offset((w - dw) / 2 + x * dw, (h - dh) / 2 + y * dh);
  }

  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final art = ArtImg.hasScene(sceneId);
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: LayoutBuilder(
        builder: (c, box) {
          final w = box.maxWidth;
          // with things to find the box keeps them all in view; a picture with none keeps its given height
          final h = w.isFinite && spots.isNotEmpty ? heightFor(w, height) : height;
          return SizedBox(
            height: h,
            child: Stack(
              children: [
                Positioned.fill(
                  child: art
                      ? ArtImg.scene(sceneId, width: w, height: h, flat: radius == 0)
                      : DecoratedBox(
                          decoration: BoxDecoration(color: p.flat.sky3, border: Border.all(color: p.line)),
                          child: CustomPaint(painter: _ScenePaint(place, p)),
                        ),
                ),
                if (art)
                  for (final (i, s, at) in [
                    for (final (i, s) in spots.indexed) (i, s, scenePoint(s.x, s.y, w, h)),
                  ].where((e) => e.$3.dx >= 8 && e.$3.dx <= w - 8 && e.$3.dy >= 8 && e.$3.dy <= h - 8))
                    Positioned(
                      left: (at.dx - lessonTap / 2).clamp(0.0, math.max(0.0, w - lessonTap)),
                      top: (at.dy - lessonTap / 2).clamp(0.0, math.max(0.0, h - lessonTap)),
                      child: Press(
                        onTap: () => onSpot?.call(s.h),
                        label: s.h,
                        child: SizedBox(
                          width: lessonTap,
                          height: lessonTap,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // round 2 (R6b): each thing to find calls once as the picture opens, then rests
                              if (onSpot != null) _Pulse(delay: MD.slow + i * 80, color: p.sky.primary),
                              Container(
                                width: 16,
                                height: 16,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: p.sky.primary,
                                  border: Border.all(color: p.cardC, width: 2),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                if (label != null && label!.isNotEmpty)
                  Positioned(
                    left: 10,
                    bottom: 10,
                    right: 10,
                    child: Align(
                      alignment: Alignment.bottomLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          // a near-solid paper pill: the picture under it can be any colour, so the name keeps its contrast
                          color: p.cardC.withValues(alpha: .92),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: p.line),
                        ),
                        child: Text(
                          label!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: F.s(13, w: FontWeight.w600, c: p.fg, h: 1.25),
                        ),
                      ),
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

/// the key words for a first try (the 景 step, round 2): hanzi, reading and meaning; a tap says the word and puts it
/// in the answer box. [compact] = hanzi and reading on one line (the dock over the keyboard)
class KeyChips extends StatelessWidget {
  final List<LKey> keys;
  final void Function(LKey k) onTap;
  final bool compact;
  const KeyChips({super.key, required this.keys, required this.onTap, this.compact = false});
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [for (final k in keys) _KeyChip(k: k, onTap: () => onTap(k), compact: compact)],
  );
}

class _KeyChip extends StatefulWidget {
  final LKey k;
  final VoidCallback onTap;
  final bool compact;
  const _KeyChip({required this.k, required this.onTap, required this.compact});
  @override
  State<_KeyChip> createState() => _KeyChipState();
}

class _KeyChipState extends State<_KeyChip> {
  bool lit = false;
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final k = widget.k;
    final soft = F.s(12.5, c: p.soft, h: 1.25);
    return Press(
      onTap: () {
        Hx.tick();
        widget.onTap();
        setState(() => lit = true);
        Future.delayed(const Duration(milliseconds: 160), () {
          if (mounted) setState(() => lit = false);
        });
      },
      label: [k.h, k.py, k.mean].where((x) => x.isNotEmpty).join(', '),
      child: AnimatedContainer(
        duration: motion(context, MD.tap),
        constraints: const BoxConstraints(minHeight: lessonTap, minWidth: lessonTap),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: lit ? Color.alphaBlend(th.acc.withValues(alpha: .12), p.surface) : p.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: lit ? th.acc : p.line),
        ),
        child: widget.compact
            ? Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(k.h, style: F.s(19, family: F.hz, c: p.fg, h: 1.2)),
                  if (k.py.isNotEmpty) ...[const SizedBox(width: 6), Text(k.py, style: soft)],
                ],
              )
            : ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 180),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(k.h, style: F.s(20, family: F.hz, c: p.fg, h: 1.2)),
                    if (k.py.isNotEmpty || k.mean.isNotEmpty)
                      Text(
                        [k.py, k.mean].where((x) => x.isNotEmpty).join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: soft,
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _ScenePaint extends CustomPainter {
  final Scene s;
  final Pal p;
  _ScenePaint(this.s, this.p);
  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height * .8, bct = p.sky.bct;
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    horizon(canvas, p, y - 6, size.width, bct: bct);
    canvas.drawPath(groundWave(y, size.width, size.height + 4), Paint()..color = bct ? p.flat.city3 : p.flat.hill3);
    drawPlace(canvas, s.name, size.width / 2, y + 8, math.min(size.width * .5, size.height * .9) / 64, placeCols(p, bct));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ScenePaint o) => o.s != s || !identical(o.p, p);
}

/// the two people of the chapter: picture (when there is one) over the first character of the name, and the name
class CastRow extends StatelessWidget {
  final List<String> cast;
  const CastRow(this.cast, {super.key});
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    return Wrap(
      spacing: 14,
      runSpacing: 8,
      children: [
        for (final id in cast)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Avatar(id),
              const SizedBox(width: 8),
              Text(castNamed(context, id), style: F.s(16, family: F.hz, w: FontWeight.w600, c: p.fg)),
            ],
          ),
      ],
    );
  }
}

class Avatar extends StatelessWidget {
  final String id;
  final double size;
  const Avatar(this.id, {super.key, this.size = 40});

  /// 你 has their own look; the flatmate (室友) is drawn with 你's gender
  static String _art(String id) => switch (id) {
        'ni' => Me.filler(app).art,
        'shiyou' => 'shiyou-${Me.filler(app).g}',
        _ => id,
      };
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final name = castLabel(app, id);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            decoration: BoxDecoration(color: p.sky.pc, shape: BoxShape.circle),
            alignment: Alignment.center,
            // a beginner sees a letter: a hanzi beside a line reads as its first word (路 你好…)
            child: Text(
              () {
                final label = PyScope.of(context) ? pyOf(name) : name;
                final src = label.isNotEmpty ? label : name;
                return src.isEmpty ? '' : src.characters.first.toUpperCase();
              }(),
              textScaler: TextScaler.noScaling,
              style: F.s(size * .45, family: PyScope.of(context) ? F.ui : F.hz, w: FontWeight.w700, c: p.sky.onPc),
            ),
          ),
          // an unnamed stranger (a doctor, a clerk) has no picture: the first hanzi of the role shows
          if (roleName(id) == null) ClipOval(child: ArtImg.person(_art(id), size: size)),
        ],
      ),
    );
  }
}

/// a Chinese line whose words can be tapped (the word's card opens; [onWord] tells the lesson)
class TapText extends StatelessWidget {
  final String zh;
  final double size;
  final Color? color;
  final void Function(Word w)? onWord;
  const TapText(this.zh, {super.key, this.size = 21, this.color, this.onWord});
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final st = F.s(size, family: F.hz, w: FontWeight.w500, c: color ?? p.fg, h: 1.35);
    final toks = LessonLex.of(app).cut(zh);
    return Wrap(
      children: gluePieces([
        for (final (t, w) in toks)
          (
            t,
            w == null || onWord == null
                ? Text(t, style: st)
                : GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      Hx.tick();
                      onWord!(w);
                      Peek.show(context, w);
                    },
                    child: Text(t, style: st),
                  ),
          ),
      ]),
    );
  }
}

/// one line of the dialogue: who says it, the line (words tappable), pinyin and translation, a play button
class Bubble extends StatelessWidget {
  final String who, zh, py, tr;
  final bool mine, showPy, showTr;

  final VoidCallback? onPlay;
  final void Function(Word w)? onWord;
  final Widget? below;
  const Bubble({
    super.key,
    required this.who,
    required this.zh,
    this.py = '',
    this.tr = '',
    this.mine = false,
    this.showPy = true,
    this.showTr = true,
    this.onPlay,
    this.onWord,
    this.below,
  });
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final bg = mine ? Color.alphaBlend(th.acc.withValues(alpha: p.dark ? .22 : .12), p.cardC) : p.cardC;
    final radius = BorderRadius.only(
      topLeft: Radius.circular(mine ? 18 : 6),
      topRight: Radius.circular(mine ? 6 : 18),
      bottomLeft: const Radius.circular(18),
      bottomRight: const Radius.circular(18),
    );
    final box = Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: radius,
        border: Border.all(color: p.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TapText(zh, onWord: onWord),
                if (showPy && py.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(py, style: F.s(13, c: p.soft, h: 1.3)),
                ],
                if (showTr && tr.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(tr, style: F.s(13.5, c: p.fg.withValues(alpha: .8), h: 1.35)),
                ],
                ?below,
              ],
            ),
          ),
          if (onPlay != null)
            Press(
              onTap: onPlay!,
              label: zh,
              child: SizedBox(
                width: lessonTap,
                height: lessonTap,
                child: Center(child: Icon2(I.speaker, size: 20, color: th.acc)),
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
          Flexible(child: box),
          if (mine) ...[const SizedBox(width: 8), Avatar(who, size: 34)],
        ],
      ),
    );
  }
}

/// the verdict after an answer: right or not, and what fits (a model line), springing in
class Verdict extends StatelessWidget {
  final bool ok;
  final String title;
  /// [label] names the line under the title when it is an example, not the one right answer ("Contoh jawaban")
  final String? zh, py, tr, note, label;
  const Verdict({super.key, required this.ok, required this.title, this.zh, this.py, this.tr, this.note, this.label});
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    return SpringIn(
      child: Container(
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: BoxDecoration(
          color: Color.alphaBlend((ok ? p.good : p.gold).withValues(alpha: .12), p.cardC),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: ok ? p.good : p.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Text(title, style: F.s(15, w: FontWeight.w800, c: ok ? p.good : p.fg)),
                // a right answer's check bursts once (plan v8 E)
                if (ok) Positioned(left: -14, top: -12, child: Burst(color: p.good)),
              ],
            ),
            if (zh != null && zh!.isNotEmpty) ...[
              const SizedBox(height: 6),
              if (label != null) Text(label!, style: F.s(12.5, w: FontWeight.w700, c: p.soft)),
              Text(zh!, style: F.s(20, family: F.hz, c: p.fg, h: 1.35)),
            ],
            if (py != null && py!.isNotEmpty) Text(py!, style: F.s(14, c: p.soft, h: 1.35))
            // (a list like "书 = buku" has its readings in it)
            else if (zh != null && !zh!.contains(RegExp('[a-zA-Z=·]'))) PyLine(zh!, size: 14),
            if (tr != null && tr!.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(tr!, style: F.s(13.5, c: p.soft, h: 1.35)),
            ],
            if (note != null && note!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(note!, style: F.s(13.5, c: p.fg, h: 1.4)),
            ],
          ],
        ),
      ),
    );
  }
}

/// a card rising into place on the sheet spring (still when animations are off)
class SpringIn extends StatefulWidget {
  final Widget child;
  const SpringIn({super.key, required this.child});
  @override
  State<SpringIn> createState() => _SpringInState();
}

class _SpringInState extends State<SpringIn> {
  final _v = SpringValue(0);

  /// how far the card rises, in dp
  static const _rise = 18.0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_v.value == 0 && !_v.moving) _v.to(1, Spr.sheet, calm: calmOf(context));
  }

  @override
  void dispose() {
    _v.dispose();
    super.dispose();
  }

  // round 2 (m2): the fade is the render object's own (FadeTransition); a frame rebuilds only the transform
  late final _a = ValueAnimation(_v);

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _a,
    child: AnimatedBuilder(
      animation: _v,
      child: widget.child,
      builder: (c, child) => Transform.translate(offset: Offset(0, (1 - _v.value) * _rise), child: child),
    ),
  );
}

/// the screen's one main button (full width, at least 48 dp high)
class LMain extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool wait;
  const LMain({super.key, required this.label, required this.onTap, this.wait = false});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: IgnorePointer(ignoring: onTap == null, child: GoBtn(label: label, wide: true, fit: true, wait: wait, onTap: onTap)),
  );
}

/// a soft card around a step's content
class LCard extends StatelessWidget {
  final Widget child;
  const LCard({super.key, required this.child});
  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.only(bottom: 12), child: Paper(child: child));
}

/// one answer to pick (the role-play's choices): its meaning, and its Chinese when the help shows it
class LChoice extends StatelessWidget {
  final String tr;
  final String? zh;
  final VoidCallback onTap;
  const LChoice({super.key, required this.tr, this.zh, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    return Press(
      onTap: onTap,
      label: tr,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(
          color: p.cardC,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: p.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr, style: F.s(15.5, w: FontWeight.w600, c: p.fg, h: 1.35)),
            if (zh != null) ...[Text(zh!, style: F.s(19, family: F.hz, c: p.soft, h: 1.3)), PyLine(zh!, size: 14)],
          ],
        ),
      ),
    );
  }
}

/// one ring that grows from the spot (1 → 1.8) and fades, once ([MD.ceremony] ms); nothing with light motion
class _Pulse extends StatefulWidget {
  final int delay;
  final Color color;
  const _Pulse({required this.delay, required this.color});
  @override
  State<_Pulse> createState() => _PulseState();
}

class _PulseState extends State<_Pulse> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final d = motion(context, MD.ceremony);
    if (d == Duration.zero) return;
    _c.duration = d;
    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: AnimatedBuilder(
      animation: _c,
      builder: (c, _) {
        final t = Curves.easeOutCubic.transform(_c.value);
        final on = _c.isAnimating;
        return Transform.scale(
          scale: 1 + .8 * t,
          child: Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: widget.color.withValues(alpha: on ? .7 * (1 - t) : 0), width: 2),
            ),
          ),
        );
      },
    ),
  );
}

/// Pesan singkat (plan v10.4): a message on a phone, from a cast member ([who], their id), its time "just now";
/// once answered, 你's reply ([reply]) comes in under it as the story goes on
class PhoneMsg extends StatelessWidget {
  final String who, zh, py;
  final bool showPy;
  final String? reply;
  final String replyWho;
  const PhoneMsg({
    super.key,
    required this.who,
    required this.zh,
    this.py = '',
    this.showPy = false,
    this.reply,
    this.replyWho = 'ni',
  });
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: p.bg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.line, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // the phone's top: who wrote, and when
          Row(
            children: [
              Avatar(who, size: 30),
              const SizedBox(width: 8),
              Expanded(
                child: Text(castNamed(context, who), style: F.s(14, w: FontWeight.w800, c: p.fg)),
              ),
              Text(t.lsMsgNow, style: F.s(12, c: p.soft)),
            ],
          ),
          Divider(height: 18, color: p.line),
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              decoration: BoxDecoration(
                color: p.cardC,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(4),
                  topRight: Radius.circular(18),
                  bottomLeft: Radius.circular(18),
                  bottomRight: Radius.circular(18),
                ),
                border: Border.all(color: p.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(zh, style: F.s(18, family: F.hz, c: p.fg, h: 1.4)),
                  if (showPy && py.isNotEmpty) Text(py, style: F.s(14, c: p.soft, h: 1.3)),
                ],
              ),
            ),
          ),
          if (reply != null && reply!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                decoration: BoxDecoration(
                  color: Color.alphaBlend(th.acc.withValues(alpha: p.dark ? .22 : .12), p.cardC),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(18),
                    topRight: Radius.circular(4),
                    bottomLeft: Radius.circular(18),
                    bottomRight: Radius.circular(18),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(t.lsMsgReply, style: F.s(11.5, w: FontWeight.w700, c: p.soft)),
                    Text(reply!, style: F.s(16, family: F.hz, c: p.fg, h: 1.4)),
                    PyLine(reply!, size: 14, align: TextAlign.end),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
