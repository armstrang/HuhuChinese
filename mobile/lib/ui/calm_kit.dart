/// the pieces of the polished screens (Josh, 23 Dec 2026: "saya suka dna nya"): one big thing on the painting, one paper
/// list under it, one button at the bottom; Laoshi's advice stands on every result. Nothing here holds a box in a box.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderProxyBox;

import '../app/app.dart';
import 'flat.dart';
import 'focus.dart' show Capsule;
import 'glass.dart';
import 'huhu_art.dart';
import 'icons.dart';
import 'kit.dart';
import 'live.dart' show lowRoom;
import 'motion.dart' show fadeSwap;
import 'sky.dart' show sky;
import 'stage.dart' show NoPager;
import 'theme.dart';
import 'toast_floor.dart';
import 'widgets.dart' show asDrawn, textFits, textWidth;

/// Huhu in his round window
class HuhuFace extends StatelessWidget {
  final double size;
  final HuhuPose pose;
  const HuhuFace(this.size, {super.key, this.pose = HuhuPose.study});
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: Th.of(context).p.sky.mint),
      child: ClipOval(
        child: Center(child: HuhuMascot(pose: pose, bct: app.bctMode, size: size * .92)),
      ),
    ),
  );
}

/// what a page says first: [CalmPage] lays it on the world's ground
abstract interface class GroundPart {}

/// everything inside is written on the ground: white words, cream buttons and bars
class GroundZone extends StatelessWidget {
  final Widget child;
  const GroundZone({super.key, required this.child});
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    return Th(
      p: th.p.onGround(),
      acc: cream,
      rc: th.rc,
      low: th.low,
      full: th.full,
      fs: th.fs,
      tick: th.tick,
      child: OnSky(on: false, child: child),
    );
  }
}

/// a part of a page with its own colours: on the ground inside a [CalmPage], else a card of the ground's colour
class Ground extends StatelessWidget implements GroundPart {
  final Widget child;
  final EdgeInsets padding;
  const Ground({super.key, required this.child, this.padding = const EdgeInsets.fromLTRB(20, 20, 20, 20)});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    if (p.isGround) return child;
    return Container(
      padding: padding,
      decoration: BoxDecoration(color: p.sky.ground, borderRadius: BorderRadius.circular(24)),
      child: GroundZone(child: child),
    );
  }
}

/// the scenery at the head of a page, painted under [child] and scrolling with it: the sky, the hills or the town with
/// their feet at the child's lower edge
class SceneHead extends StatelessWidget {
  final Widget child;
  const SceneHead({super.key, required this.child});
  @override
  Widget build(BuildContext context) {
    final p = Th.themePal(context);
    // (its sky is the page's own, never the pale one of a question behind it)
    return PaleSky(on: false, child: CustomPaint(painter: _SceneP(p.paper ?? p), child: child));
  }
}

class _SceneP extends CustomPainter {
  final Pal p;
  _SceneP(this.p);
  @override
  void paint(Canvas c, Size z) {
    final f = p.flat, y = z.height;
    c.save();
    c.clipRect(Rect.fromLTWH(0, 0, z.width, y + 1));
    c.drawRect(
      Rect.fromLTWH(0, 0, z.width, y + 1),
      Paint()
        ..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: f.skyLow, stops: const [0, .42, .74, 1])
            .createShader(Rect.fromLTWH(0, 0, z.width, y)),
    );
    if (p.dark) {
      for (final (x, sy) in const [(.12, .30), (.34, .18), (.52, .44), (.71, .24), (.90, .40)]) {
        c.drawCircle(Offset(z.width * x, y * sy), 1, Paint()..color = const Color(0x8CFFFFFF));
      }
    }
    // (a short head, on a phone lying down: the roofs stay under the title's words, QA R4)
    horizon(c, p, y + 6, z.width, bct: p.sky.bct, k: p.sky.bct ? ((y - 60) / 49).clamp(.3, 1) : 1);
    c.restore();
  }

  @override
  bool shouldRepaint(_SceneP o) => o.p != p;
}

/// the top of a ground or a page: one wave across the screen, [color] below it
class WaveTop extends StatelessWidget {
  final Color color;
  final Widget child;

  /// under a [SceneHead]: the hills go on behind the wave's low side (else what the page paints itself shows there)
  final bool hills;
  const WaveTop({super.key, required this.color, required this.child, this.hills = false});
  @override
  Widget build(BuildContext context) {
    final p = Th.themePal(context), f = (p.paper ?? p).flat;
    return CustomPaint(painter: _WaveP(color, hills ? (p.sky.bct ? f.city2 : f.hill2) : null), child: child);
  }
}

class _WaveP extends CustomPainter {
  final Color c;
  final Color? back;
  _WaveP(this.c, this.back);
  @override
  void paint(Canvas canvas, Size z) {
    if (back != null) canvas.drawRect(Rect.fromLTWH(0, 0, z.width, math.min(18, z.height)), Paint()..color = back!);
    // (it reaches up over the hills' feet)
    canvas.drawPath(groundWave(-2, z.width, z.height + 1), Paint()..color = c);
  }

  @override
  bool shouldRepaint(_WaveP o) => o.c != c || o.back != back;
}

/// the top of a page, from edge to edge: the scenery with [head] on it, the ground when there is one, and the edge of
/// the paper that follows. For lists it is their first row; [ScenePage] puts its children under it
class SceneTop extends StatelessWidget {
  final Widget head;
  final Widget? ground;
  final String? mark;
  final double gap, side;

  /// the edge of the paper under the ground (none when the paper stands beside it)
  final bool paper;
  const SceneTop({super.key, required this.head, this.ground, this.mark, this.gap = 50, required this.side, this.paper = true});
  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final p = Th.pal(context);
    final low = lowRoom(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SceneHead(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Padding(padding: EdgeInsets.fromLTRB(side, mq.padding.top + 10, side, low ? gap * .5 : gap), child: head),
              if (mark != null && !low) Positioned(right: side + 8, bottom: 5, child: PlaceMark(mark!)),
            ],
          ),
        ),
        if (ground == null)
          WaveTop(color: p.bg, hills: true, child: const SizedBox(height: 14))
        else
          WaveTop(
            color: p.sky.ground,
            hills: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(side + 6, paper ? 24 : 14, side + 6, paper ? 18 : 8),
                  child: GroundZone(child: SizedBox(width: double.infinity, child: ground)),
                ),
                if (paper) Container(
                  height: 24,
                  decoration: BoxDecoration(
                    color: p.bg,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                    // (two rows over its foot, so no line of ground shows where the page starts on half a pixel)
                    boxShadow: [BoxShadow(color: p.bg, offset: const Offset(0, 2))],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// a page's scroll: scenery with [head] on it, then the ground with [ground], then a sheet of paper with [children];
/// without a ground the paper itself comes up in a wave
class ScenePage extends StatelessWidget {
  final Widget head;
  final Widget? ground;
  final String? mark;
  final List<Widget> children;
  final ScrollController? controller;
  final double end, gap;

  /// the content's side margin (a wide screen: the column stays narrow)
  final double? side;
  const ScenePage({
    super.key,
    required this.head,
    this.ground,
    this.mark,
    required this.children,
    this.controller,
    this.end = 24,
    this.gap = 50,
    this.side,
  });

  static double sideOf(BuildContext context) => math.max(14.0, (MediaQuery.sizeOf(context).width - 640) / 2);

  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final sd = side ?? sideOf(context);
    final rows = CalmH.lead(children);
    if (ground != null && lowRoom(context)) {
      final mq = MediaQuery.of(context);
      return LowHalves(
        head: head,
        ground: ground!,
        paper: SingleChildScrollView(
          controller: controller,
          padding: EdgeInsets.fromLTRB(14, mq.padding.top + 14, 14 + mq.padding.right, mq.padding.bottom + 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rows),
        ),
      );
    }
    return LayoutBuilder(
      builder: (c, bc) => SingleChildScrollView(
        controller: controller,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: bc.maxHeight.isFinite ? bc.maxHeight : 0),
          child: ColoredBox(
            color: p.bg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SceneTop(head: head, ground: ground, mark: mark, gap: gap, side: sd),
                // (the paper's round edge above is 24 high: the first card starts in it)
                Padding(
                  padding: EdgeInsets.fromLTRB(sd, 0, sd, end),
                  child: Transform.translate(
                    offset: Offset(0, ground == null ? 0 : -10),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rows),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// a page with a ground on a phone lying down: the scenery and the ground at the left, the paper at the right
class LowHalves extends StatelessWidget {
  final Widget head, ground, paper;
  const LowHalves({super.key, required this.head, required this.ground, required this.paper});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final mq = MediaQuery.of(context);
    final left = (mq.size.width * .5).roundToDouble();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: left,
          child: ColoredBox(
            color: p.sky.ground,
            child: MediaQuery(
              data: mq.copyWith(size: Size(left, mq.size.height), padding: mq.padding.copyWith(right: 0)),
              child: SingleChildScrollView(
                child: SceneTop(head: head, ground: ground, gap: 16, side: 14 + mq.padding.left, paper: false),
              ),
            ),
          ),
        ),
        Expanded(
          child: ColoredBox(
            color: p.bg,
            child: MediaQuery(
              data: mq.copyWith(size: Size(mq.size.width - left, mq.size.height), padding: mq.padding.copyWith(left: 0)),
              child: paper,
            ),
          ),
        ),
      ],
    );
  }
}

/// the main button and a smaller second one beside it, three parts to one (Josh: "porsinya 75:25"); a second label too
/// long for its part becomes a quiet line under the button
class TwoBtn extends StatelessWidget {
  final String label;
  final VoidCallback? onTap, onSecond;
  final String? second;
  final FShape? icon;

  /// a second label too long leaves its icon alone instead of going under the button
  final bool keep;
  final String? secondLabel;
  const TwoBtn({super.key, required this.label, required this.onTap, this.second, this.onSecond, this.icon, this.keep = false, this.secondLabel});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final main = GoBtn(label: label, wide: true, short: true, onTap: onTap);
    final s2 = second;
    if (s2 == null) return main;
    final st = F.s(16, w: FontWeight.w700, c: p.sky.onPc);
    // (the page's width, not a LayoutBuilder: Home measures its ground before it lays it out)
    final w = math.min(MediaQuery.sizeOf(context).width, 640.0) - 40;
    // a second label too long for its part, or one that would squeeze the main button's words, goes under it as a
    // quiet line (or leaves its icon alone: [keep])
    final least = math.min(w, 600.0) * .235;
    final lead = icon == null ? 0.0 : 28.0;
    bool both(double own) {
      final side = math.max(least, own + 28);
      return textFits(context, label, F.s(17, w: FontWeight.w700), w - 9 - side - 48);
    }

    final own = textWidth(context, s2, st) + lead;
    final fits = own <= math.min(w * .36, 150) && both(own);
    if (!fits && !keep) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [main, QuietLink(s2, onTap: onSecond)]);
    }
    return Row(
      children: [
        Expanded(child: main),
        const SizedBox(width: 9),
        Press(
          onTap: onSecond,
          scale: .955,
          label: secondLabel ?? s2,
          child: Container(
            height: 48,
            constraints: BoxConstraints(minWidth: fits ? least : 60),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            alignment: Alignment.center,
            decoration: BoxDecoration(color: p.sky.pc, borderRadius: BorderRadius.circular(999)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) FlatIcon(icon!, size: 22),
                if (icon != null && fits) const SizedBox(width: 6),
                if (fits) Text(s2, maxLines: 1, style: st),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// words that need a paper of their own among other things
class SkyBlock extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const SkyBlock({super.key, required this.child, this.padding = const EdgeInsets.fromLTRB(4, 14, 4, 18)});
  @override
  Widget build(BuildContext context) => Th.pal(context).isGround
      ? child
      : Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Paper(padding: const EdgeInsets.fromLTRB(16, 16, 16, 16), child: child),
        );
}

/// the second way on: words in the accent under the main button, 48 dp to tap
class QuietLink extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;

  /// at the left under a line, not in the middle under a button
  final bool left;
  const QuietLink(this.text, {super.key, required this.onTap, this.left = false});
  @override
  Widget build(BuildContext context) => Align(
    alignment: left ? AlignmentDirectional.centerStart : Alignment.center,
    widthFactor: left ? 1 : null,
    heightFactor: 1,
    child: Press(
      onTap: onTap,
      scale: .97,
      label: text,
      child: Hit48(
        Text(text, textAlign: TextAlign.center, style: F.s(16, w: FontWeight.w700, c: Th.of(context).acc)),
      ),
    ),
  );
}

/// a page of the new kind: the head with a way back, its content, the button(s) at rest on the bottom edge
class CalmPage extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;
  final List<Widget> trailing, children;
  final Widget? bottom;
  final ScrollController? controller;

  /// no head (the caller has one)
  final bool bare;

  /// the building that marks this page (one of the map's 13)
  final String? mark;

  /// a picture on the painting under the head (the page then says its words on paper)
  final Widget? art;
  final VoidCallback? onTitle;
  const CalmPage({
    this.art,
    this.onTitle,
    this.mark,
    super.key,
    required this.title,
    this.onBack,
    this.trailing = const [],
    required this.children,
    this.bottom,
    this.controller,
    this.bare = false,
  });
  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    var kids = children;
    Widget? says, first;
    if (kids.isNotEmpty && kids.first is HuhuSays) {
      says = kids.first;
      kids = kids.sublist(1);
    }
    if (kids.isNotEmpty && kids.first is GroundPart) {
      first = kids.first;
      kids = kids.sublist(1);
    }
    // the page's button stands with what the page says
    final act = bottom;
    final up = first != null && act is BottomAct;
    if (up) {
      first = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [first, const SizedBox(height: 14), TwoBtn(label: act.label, onTap: act.onTap, second: act.link, onSecond: act.onLink)],
      );
    }
    final foot = up ? null : bottom;
    return BottomRoom(
      bottom: foot,
      child: ScenePage(
        controller: controller,
        mark: mark,
        gap: art != null ? 18 : (says != null ? 34 : 50),
        head: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (bare) const SizedBox(height: 8) else Capsule(title: title, onBack: onBack, trailing: trailing, onTitle: onTitle),
            if (says != null) ...[const SizedBox(height: 10), says],
            if (art != null) ...[const SizedBox(height: 14), Center(child: art)],
          ],
        ),
        ground: first,
        end: foot == null ? mq.padding.bottom + 28 : 24,
        children: kids,
      ),
    );
  }
}

/// a scroll under a fixed head: at its top the light behind the first words may reach up behind the head (a straight cut
/// through it showed as a line); once it scrolls, it ends at the head as usual
class HeadScroll extends StatefulWidget {
  final ScrollController? controller;
  final EdgeInsetsGeometry padding;
  final Widget child;
  const HeadScroll({super.key, this.controller, this.padding = EdgeInsets.zero, required this.child});
  @override
  State<HeadScroll> createState() => _HeadScrollState();
}

class _HeadScrollState extends State<HeadScroll> {
  bool _top = true;
  @override
  Widget build(BuildContext context) => NotificationListener<ScrollNotification>(
    onNotification: (n) {
      final top = n.metrics.pixels <= 1;
      if (n.depth == 0 && top != _top) setState(() => _top = top);
      return false;
    },
    child: ClipRect(
      clipper: _HeadClip(_top),
      child: SingleChildScrollView(
        controller: widget.controller,
        clipBehavior: Clip.none,
        padding: widget.padding,
        child: widget.child,
      ),
    ),
  );
}

class _HeadClip extends CustomClipper<Rect> {
  final bool top;
  const _HeadClip(this.top);
  @override
  Rect getClip(Size s) => Rect.fromLTRB(0, top ? -160 : 0, s.width, s.height);
  @override
  bool shouldReclip(_HeadClip o) => o.top != top;
}

/// a page with its button(s) at rest on the bottom edge: the page runs out under them in a soft edge, no second sheet
class BottomRoom extends StatelessWidget {
  final Widget child;
  final Widget? bottom;

  /// the tab bar stays under it
  final bool tabs;
  const BottomRoom({super.key, required this.child, this.bottom, this.tabs = false});
  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final p = Th.pal(context);
    final side = math.max(16.0, (mq.size.width - 640) / 2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: bottom == null
              ? child
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    child,
                    // words that run on under the buttons fade out instead of being cut in half
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: 22,
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [p.bg.withValues(alpha: 0), p.bg],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
        if (bottom != null)
          ColoredBox(
            color: p.bg,
            child: Padding(
              padding: EdgeInsets.fromLTRB(side, 4, side, mq.padding.bottom + (tabs ? 96 : 14)),
              child: bottom,
            ),
          ),
      ],
    );
  }
}

/// a page under a head of its own (the lesson, a paper): low hills, the ground with what the page says and its buttons,
/// the rest on paper
class GroundScroll extends StatelessWidget {
  final Widget ground;
  final List<Widget> children;
  final double side, end;
  final ScrollController? controller;
  const GroundScroll({super.key, required this.ground, required this.children, required this.side, this.end = 28, this.controller});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    return LayoutBuilder(
      builder: (c, bc) => SingleChildScrollView(
        controller: controller,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: bc.maxHeight.isFinite ? bc.maxHeight : 0),
          child: CustomPaint(
            painter: _HillsP(p),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: _HillsP.high),
                WaveTop(
                  color: p.sky.ground,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(side + 6, 24, side + 6, 16),
                        child: GroundZone(child: SizedBox(width: double.infinity, child: ground)),
                      ),
                      Container(
                        height: 24,
                        decoration: BoxDecoration(
                          color: p.bg,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                          boxShadow: [BoxShadow(color: p.bg, offset: const Offset(0, 2))],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(side, 0, side, end),
                  child: Transform.translate(
                    offset: const Offset(0, -10),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: CalmH.lead(children)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// the low hills over a ground, on whatever sky stands behind, and the paper under everything
class _HillsP extends CustomPainter {
  final Pal p;
  _HillsP(this.p);
  static const high = 54.0;
  @override
  void paint(Canvas c, Size z) {
    horizon(c, p, high + 6, z.width, bct: p.sky.bct, k: .8);
    c.drawRect(Rect.fromLTRB(0, high + 30, z.width, z.height), Paint()..color = p.bg);
  }

  @override
  bool shouldRepaint(_HillsP o) => !identical(o.p, p);
}

/// a page told by a picture (the first days): the sky with the sun behind [art], the ground with the words and the button,
/// more on paper under it. A phone lying down has the picture at the left, the ground at the right
class SunScene extends StatelessWidget {
  final Widget art;

  /// how much of the page's height the picture takes
  final double share;

  /// over the picture: a greeting, a back button
  final Widget? head;
  final Widget ground;
  final List<Widget> children;
  final double sun;
  const SunScene({super.key, required this.art, required this.ground, this.head, this.children = const [], this.share = .5, this.sun = 116});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final mq = MediaQuery.of(context);
    final picture = CustomPaint(painter: SunBack(p, sun), child: Center(child: art));
    final words = GroundZone(child: SizedBox(width: double.infinity, child: ground));
    if (lowRoom(context)) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SceneHead(
              child: Padding(
                padding: EdgeInsets.fromLTRB(mq.padding.left + 12, mq.padding.top + 8, 12, 26),
                child: Stack(
                  children: [
                    Positioned.fill(child: picture),
                    if (head != null) Positioned(left: 0, right: 0, top: 0, child: head!),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: ColoredBox(
              color: p.sky.ground,
              child: Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(22, mq.padding.top + 14, mq.padding.right + 22, mq.padding.bottom + 14),
                  child: Column(children: [words, if (children.isNotEmpty) const SizedBox(height: 14), ...children]),
                ),
              ),
            ),
          ),
        ],
      );
    }
    final side = math.max(16.0, (mq.size.width - 520) / 2);
    return LayoutBuilder(
      builder: (c, bc) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: bc.maxHeight),
          child: ColoredBox(
            color: children.isEmpty ? p.sky.ground : p.bg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SceneHead(
                  child: SizedBox(
                    height: bc.maxHeight * share,
                    child: Stack(
                      children: [
                        Positioned.fill(top: mq.padding.top + 8, bottom: 14, child: picture),
                        if (head != null) Positioned(left: side, right: side, top: mq.padding.top + 12, child: head!),
                      ],
                    ),
                  ),
                ),
                WaveTop(
                  color: p.sky.ground,
                  hills: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(padding: EdgeInsets.fromLTRB(side + 6, 24, side + 6, 18 + (children.isEmpty ? mq.padding.bottom : 0)), child: words),
                      if (children.isNotEmpty)
                        Container(
                          height: 24,
                          decoration: BoxDecoration(
                            color: p.bg,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                            boxShadow: [BoxShadow(color: p.bg, offset: const Offset(0, 2))],
                          ),
                        ),
                    ],
                  ),
                ),
                if (children.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.fromLTRB(side, 0, side, mq.padding.bottom + 16),
                    child: Transform.translate(offset: const Offset(0, -10), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// the sun (or the moon) behind a picture, as big as [r] or as the room allows
class SunBack extends CustomPainter {
  final Pal p;
  final double r;
  SunBack(this.p, this.r);
  @override
  void paint(Canvas c, Size z) {
    final f = p.flat, rr = math.min(r, z.shortestSide * .5), o = Offset(z.width / 2, z.height / 2);
    c
      ..drawCircle(o, rr * 1.12, Paint()..color = f.ball.withValues(alpha: f.ring))
      ..drawCircle(o, rr, Paint()..color = f.ball);
  }

  @override
  bool shouldRepaint(SunBack o) => !identical(o.p, p) || o.r != r;
}

/// on the ground: how much is done ([words]) with the button that practises it beside it, or under it where the words would
/// be cut in the middle (a narrow phone with large text)
class CountAct extends StatelessWidget {
  final Widget words;
  final Widget? act;
  const CountAct({super.key, required this.words, this.act});
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (c, bc) {
      final a = act;
      if (a == null) return words;
      if (bc.maxWidth / MediaQuery.textScalerOf(c).scale(1) < 190) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [words, const SizedBox(height: 14), Align(alignment: Alignment.centerLeft, child: a)],
        );
      }
      return Row(children: [Expanded(child: words), const SizedBox(width: 16), a]);
    },
  );
}

/// where the learner speaks: the ground at the bottom of the window, from edge to edge, with what is pressed on it. The
/// painting's hills come to stand right above it ([SkyCtl.open]), and what is said stands on the sky as bubbles
class SpeakGround extends StatefulWidget {
  final Widget child;
  final double side;

  /// a phone lying down: the ground stands at the right of what is said, as tall as the page
  final bool beside;
  const SpeakGround({super.key, required this.child, this.side = 16, this.beside = false});
  @override
  State<SpeakGround> createState() => _SpeakGroundState();
}

class _SpeakGroundState extends State<SpeakGround> {
  static _SpeakGroundState? _own;

  void _tell(double h) => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted && _own == this) sky.open.value = h;
  });

  @override
  void initState() {
    super.initState();
    _own = this;
  }

  @override
  void dispose() {
    if (_own == this) {
      _own = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_own == null) sky.open.value = 0;
      });
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.beside) {
      final pad = MediaQuery.paddingOf(context);
      _tell(pad.bottom + 28);
      return ColoredBox(
        color: Th.pal(context).sky.ground,
        child: Padding(
          padding: EdgeInsets.fromLTRB(widget.side, 10, widget.side + pad.right, pad.bottom + 10),
          child: GroundZone(child: widget.child),
        ),
      );
    }
    return ToastFloor(child: _Tall(
    tell: _tell,
    child: WaveTop(
      color: Th.pal(context).sky.ground,
      child: Padding(
        padding: EdgeInsets.fromLTRB(widget.side, 30, widget.side, MediaQuery.paddingOf(context).bottom + 18),
        child: GroundZone(child: widget.child),
      ),
    ),
  ));
  }
}

/// says how tall its child came out
class _Tall extends SingleChildRenderObjectWidget {
  final void Function(double h) tell;
  const _Tall({required this.tell, required super.child});
  @override
  RenderObject createRenderObject(BuildContext context) => _RenderTall(tell);
  @override
  void updateRenderObject(BuildContext context, _RenderTall r) => r.tell = tell;
}

class _RenderTall extends RenderProxyBox {
  void Function(double h) tell;
  double _last = -1;
  _RenderTall(this.tell);
  @override
  void performLayout() {
    super.performLayout();
    if (size.height == _last) return;
    _last = size.height;
    tell(_last);
  }
}

/// words that help with an answer ("汉字 · pinyin · meaning | …"), each on its own white card; [more] = with the rest
class WordHints extends StatelessWidget {
  final String raw;
  final bool more;

  /// with the pinyin (word · pinyin · meaning); HSK 4–6 has none, so all its chapters look alike
  final bool py;
  const WordHints(this.raw, {super.key, this.more = true, this.py = true});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final parts = [
      for (final h in raw.split('|'))
        if (h.trim().isNotEmpty) [for (final x in h.split('·')) x.trim()],
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final x in parts)
          Container(
            padding: const EdgeInsets.fromLTRB(14, 7, 14, 8),
            decoration: BoxDecoration(color: p.cardC, borderRadius: BorderRadius.circular(18), border: Border.all(color: p.line)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(x.first, locale: const Locale('zh', 'CN'), style: F.s(17, family: F.hz, w: FontWeight.w700, c: p.fg)),
                if (more && x.length > 1) Text(x.skip(!py && x.length > 2 ? 2 : 1).join(' · '), style: F.s(14, c: p.soft)),
              ],
            ),
          ),
      ],
    );
  }
}

/// a page to speak on, as wide as the window whatever its parent is: [top] (given the page's side) scrolls on the sky,
/// [act] rests on the ground
class SpeakBody extends StatelessWidget {
  final Widget Function(double side) top;
  final Widget act;

  /// the room at each side inside the parent's width
  final double inset;
  const SpeakBody({super.key, required this.top, required this.act, this.inset = 16});
  @override
  Widget build(BuildContext context) {
    final win = MediaQuery.sizeOf(context);
    return LayoutBuilder(
      builder: (context, box) {
        final side = math.max(0.0, (win.width - box.maxWidth) / 2) + inset;
        // a phone lying down: what is said at the left, the ground beside it
        if (lowRoom(context)) {
          final pad = MediaQuery.paddingOf(context);
          return OverflowBox(
            minWidth: win.width,
            maxWidth: win.width,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Padding(padding: EdgeInsets.only(left: pad.left), child: top(16)),
                ),
                SizedBox(
                  width: win.width * .42,
                  child: SpeakGround(side: 18, beside: true, child: Center(child: SingleChildScrollView(child: act))),
                ),
              ],
            ),
          );
        }
        return OverflowBox(
          minWidth: win.width,
          maxWidth: win.width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: top(side)),
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: win.height * .66),
                child: SpeakGround(side: side, child: SingleChildScrollView(child: act)),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// the second way on the ground, as wide as the button over it
class GroundBtn extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  const GroundBtn(this.label, {super.key, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    return Press(
      onTap: onTap,
      scale: .97,
      label: label,
      child: Container(
        height: 48,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(color: p.sky.pc, borderRadius: BorderRadius.circular(999)),
        child: FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1, style: F.s(16, w: FontWeight.w700, c: p.sky.onPc))),
      ),
    );
  }
}

/// the button and, under it, the quiet second way
class BottomAct extends StatelessWidget {
  final String label;
  final VoidCallback? onTap, onLink;
  final String? link;
  const BottomAct({super.key, required this.label, required this.onTap, this.link, this.onLink});
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      GoBtn(label: label, wide: true, onTap: onTap),
      if (link != null) QuietLink(link!, onTap: onLink),
    ],
  );
}

/// what the page says, large, straight on the painting (a soft light of paper keeps it readable)
class SkySay extends StatelessWidget implements GroundPart {
  final String text;
  final String? sub, over;
  final TextAlign align;

  /// a seal at the right of the words
  final Widget? seal;
  const SkySay(this.text, {super.key, this.sub, this.over, this.align = TextAlign.start, this.seal});
  @override
  Widget build(BuildContext context) => Ground(
    child: Builder(
      builder: (c) => seal == null
          ? _body(c)
          : Row(
              children: [
                Expanded(child: _body(c)),
                const SizedBox(width: 16),
                seal!,
              ],
            ),
    ),
  );

  Widget _body(BuildContext context) {
    final p = Th.pal(context);
    final big = MediaQuery.textScalerOf(context).scale(1) > 1.25;
    return SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: align == TextAlign.center ? CrossAxisAlignment.center : CrossAxisAlignment.stretch,
          children: [
            if (over != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(over!, textAlign: align, style: F.s(14, w: FontWeight.w600, c: p.soft)),
              ),
            Semantics(
              header: true,
              child: Text(
                text,
                textAlign: align,
                style: F.s(big || text.length > 34 ? 25 : 35, w: FontWeight.w700, c: p.fg, h: 1.16, ls: -.5),
              ),
            ),
            if (sub != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(sub!, textAlign: align, style: F.s(16, c: p.soft, h: 1.4)),
              ),
          ],
        ),
    );
  }
}

/// Huhu says one thing at the top of a page
class HuhuSays extends StatelessWidget {
  final String text;
  const HuhuSays(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Row(
    children: [
      const HuhuFace(68),
      const SizedBox(width: 10),
      Expanded(
        child: Glass(
          radius: 18,
          inner: false,
          padding: const EdgeInsets.fromLTRB(16, 12, 14, 12),
          child: Builder(
            builder: (c) => Semantics(
              header: true,
              child: Text(text, style: F.s(17, w: FontWeight.w700, c: Th.pal(c).fg, h: 1.3)),
            ),
          ),
        ),
      ),
    ],
  );
}

/// a section's name between cards
class CalmH extends StatelessWidget {
  final String text;

  /// the first thing on its paper: it needs no air over it, the paper's edge gives it
  final bool first;
  const CalmH(this.text, {super.key, this.first = false});

  /// [rows] with the first heading set close to the paper's edge
  static List<Widget> lead(List<Widget> rows) => switch (rows) {
    [final CalmH h, ...final rest] when !h.first => [CalmH(h.text, key: h.key, first: true), ...rest],
    _ => rows,
  };

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(6, first ? 6 : 18, 6, 8),
    child: Semantics(header: true, child: Text(text, style: F.s(17, w: FontWeight.w700, c: Th.pal(context).fg))),
  );
}

/// words to choose from in one row that slides: a pill each, the chosen one filled (a building's words, the words that
/// keep going wrong)
class WordPills extends StatelessWidget {
  final int count, at;
  final String Function(int) han, label;
  final ValueChanged<int> onPick;

  /// the list whose place is kept
  final String place;
  const WordPills({super.key, required this.count, required this.at, required this.han, required this.label, required this.onPick, required this.place});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    return SizedBox(
      height: 48,
      child: NoPager(
        child: ListView.separated(
          key: PageStorageKey(place),
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          padding: EdgeInsets.zero,
          itemCount: count,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (c, i) {
            final on = i == at;
            return Press(
              onTap: () => onPick(i),
              scale: .94,
              selected: on,
              label: label(i),
              child: AnimatedContainer(
                duration: motion(c, MD.fast),
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: on ? p.pick : p.cardC,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: on ? p.pick : p.line),
                ),
                child: Text(han(i), locale: const Locale('zh', 'CN'), style: F.s(20, family: F.hz, w: FontWeight.w600, c: on ? p.onPick : p.fg)),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// the small paper over a point of the painting (a word of the orb, a window of the city): the hanzi and how it is said,
/// what it means (as wide as it needs, on two lines when it is long), and how it stands when there is something to say
/// about that. Nothing in it is ever cut
class WordTip extends StatelessWidget {
  final String han, py, mean;
  final String? state;

  /// its size before it is drawn ([sizeOf]), so it can be placed beside its point
  final Size size;
  const WordTip(this.han, this.py, this.mean, {super.key, this.state, required this.size});

  static TextStyle _hz(Color c) => F.s(22, family: F.hz, w: FontWeight.w800, c: c, h: 1.2);
  static TextStyle _mean(Color c) => F.s(14, w: FontWeight.w700, c: c, h: 1.25);
  static TextStyle _small(Color c) => F.s(14, c: c, h: 1.25);
  static const _side = 13.0, _ends = 8.0;

  static Size sizeOf(BuildContext context, String han, String py, String mean, {String? state, double most = 280}) {
    const k = Color(0xff000000);
    double w(String t, TextStyle st) => t.isEmpty ? 0 : textWidth(context, t, st);
    final one = w(mean, _mean(k));
    final room = most - _side * 2 - 2;
    // a meaning too long for one line asks for a bit more than its half: two lines, the second not longer than the first
    final need = [w(han, _hz(k)) + 8 + w(py, _small(k)), w(state ?? '', _small(k)), one <= math.min(room, 190) ? one : math.max(150.0, one * .6)];
    final inner = math.min(room, need.reduce(math.max) + 1);
    final sc = MediaQuery.textScalerOf(context);
    final tp = TextPainter(text: TextSpan(text: mean, style: asDrawn(context, _mean(k))), textDirection: TextDirection.ltr, textScaler: sc)..layout(maxWidth: inner);
    final said = tp.height;
    tp.dispose();
    return Size(inner + _side * 2 + 2, _ends * 2 + 3 + sc.scale(22) * 1.2 + said + (state == null ? 0 : sc.scale(14) * 1.25));
  }

  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    return Container(
      width: size.width,
      padding: const EdgeInsets.symmetric(horizontal: _side, vertical: _ends),
      decoration: BoxDecoration(color: p.cardC, borderRadius: BorderRadius.circular(14), border: Border.all(color: p.line)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(han, locale: const Locale('zh', 'CN'), style: _hz(p.fg)),
                const SizedBox(width: 8),
                Text(py, style: _small(p.soft)),
              ],
            ),
          ),
          Text(mean, style: _mean(p.fg)),
          if (state != null) Text(state!, maxLines: 1, style: _small(p.soft)),
        ],
      ),
    );
  }
}

/// the two lines beside the back button of a talk: the title gives way (20, then 17) before it takes a second line
class TalkHead extends StatelessWidget {
  final String title, sub;
  const TalkHead(this.title, this.sub, {super.key});
  @override
  Widget build(BuildContext context) {
    final ink = skyInkOf(context);
    return LayoutBuilder(
      builder: (c, bc) {
        final st = F.s(20, w: FontWeight.w700, c: ink.fg, h: 1.2);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              header: true,
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textFits(c, title, st, bc.maxWidth) ? st : F.s(17, w: FontWeight.w700, c: ink.fg, h: 1.2),
              ),
            ),
            Text(sub, maxLines: 2, overflow: TextOverflow.ellipsis, style: F.s(14, c: ink.fg, h: 1.3)),
          ],
        );
      },
    );
  }
}

/// a row that says where its words start (after its picture), so the lines around it start there too
abstract interface class RowEdge {
  double get edge;
}

/// a row of its own kind in a list, with where its words start
class RowAt extends StatelessWidget implements RowEdge {
  @override
  final double edge;
  final Widget child;
  const RowAt(this.edge, this.child, {super.key});
  @override
  Widget build(BuildContext context) => child;
}

/// one paper with its rows, a hairline between them that starts where the words start
class CalmList extends StatelessWidget {
  final List<Widget> rows;
  const CalmList(this.rows, {super.key});

  static double _edge(Widget w) => w is RowEdge ? (w as RowEdge).edge : 16;

  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    return Paper(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, w) in rows.indexed) ...[
              if (i > 0) Padding(padding: EdgeInsets.only(left: math.min(_edge(rows[i - 1]), _edge(w))), child: Container(height: 1, color: p.line)),
              w,
            ],
          ],
        ),
      ),
    );
  }
}

/// a row of a list: a hanzi, a name, a line under it, a value, a chevron when it opens something
class CalmRow extends StatelessWidget implements RowEdge {
  final String? han;
  final (Color, Color)? tone;

  /// the row's icon by its shape (else [han] names it)
  final (FShape, Pig)? icon;
  final String title;
  final String? sub, end;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// the list's own rows open downward: the chevron turns
  final bool? open;
  final bool hanTitle;

  /// where a row's words start when it has a picture (14 + 30 + 12)
  static const words = 56.0;
  @override
  double get edge => han == null && icon == null ? 16 : words;
  const CalmRow({
    super.key,
    this.han,
    this.tone,
    this.icon,
    required this.title,
    this.sub,
    this.end,
    this.trailing,
    this.onTap,
    this.open,
    this.hanTitle = false,
  });
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final row = Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: EdgeInsets.fromLTRB(han == null && icon == null ? 16 : 14, 9, 14, 9),
      child: Row(
        children: [
          if (icon case final x?) ...[
            FlatIcon(x.$1, pig: x.$2, size: 30),
            const SizedBox(width: 12),
          ] else if (han != null) ...[
            ExcludeSemantics(child: FlatMark(han!)),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                hanTitle
                    ? Text(title, locale: const Locale('zh', 'CN'), style: F.s(20, family: F.hz, w: FontWeight.w700, c: p.fg, h: 1.35))
                    : Text(title, style: F.s(16, w: FontWeight.w600, c: p.fg, h: 1.3)),
                if (sub != null) Text(sub!, style: F.s(14, c: p.soft, h: 1.35)),
              ],
            ),
          ),
          if (end != null) ...[const SizedBox(width: 10), Text(end!, style: F.s(16, c: p.soft, feat: F.tab))],
          if (trailing != null) ...[const SizedBox(width: 10), trailing!],
          if (onTap != null) ...[
            const SizedBox(width: 8),
            AnimatedRotation(
              turns: open == true ? .25 : 0,
              duration: motion(context, MD.fast),
              child: Icon2(I.chevRight, size: 17, color: p.soft),
            ),
          ],
        ],
      ),
    );
    if (onTap == null) return MergeSemantics(child: row);
    return Press(
      onTap: onTap,
      scale: .985,
      wash: true,
      selected: open ?? false,
      label: [title, ?sub, ?end].join(', '),
      child: row,
    );
  }
}

/// one of a few to choose from (a way to practise, a level, a voice, a language): its picture if it has one, its name,
/// a line, and a mark on the one chosen. The one look for every such list
class PickRow extends StatelessWidget implements RowEdge {
  final String? han, sub;
  final String title;
  final bool on;
  final VoidCallback onTap;

  /// what stands in the place of the empty ring (a loudspeaker: a tap lets the voice speak)
  final Ic? idle;
  const PickRow({super.key, this.han, required this.title, this.sub, required this.on, required this.onTap, this.idle});
  @override
  double get edge => han == null ? 16 : CalmRow.words;
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    return Press(
      onTap: onTap,
      scale: .985,
      wash: true,
      selected: on,
      label: [title, ?sub].join(', '),
      child: CalmRow(
        han: han,
        title: title,
        sub: sub,
        trailing: AnimatedSwitcher(
          transitionBuilder: fadeSwap,
          duration: motion(context, MD.base),
          reverseDuration: motion(context, MD.fast),
          child: !on && idle != null
              ? SizedBox(key: const ValueKey('idle'), width: 26, height: 26, child: Center(child: Icon2(idle!, size: 20, color: p.soft)))
              : Container(
                  key: ValueKey(on),
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: on ? p.pick : null,
                    border: on ? null : Border.all(color: p.soft.withValues(alpha: .7), width: 1.6),
                  ),
                  child: on ? Center(child: Icon2(I.check, size: 15, color: p.onPick, width: 3)) : null,
                ),
        ),
      ),
    );
  }
}

/// a quiet line under a list or an opening
class QuietLine extends StatelessWidget {
  final String text;
  final Color? color;
  const QuietLine(this.text, {super.key, this.color});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(6, 0, 6, 8),
    child: Text(text, style: F.s(16, c: color ?? Th.pal(context).soft, h: 1.45)),
  );
}

/// the result of a test: one large number, the verdict, a bar with the line to cross
class ScoreHero extends StatelessWidget implements GroundPart {
  final int value, max;
  final int? cut;
  final String? cutLabel, verdict, sub;
  final bool? good;
  const ScoreHero({super.key, required this.value, required this.max, this.cut, this.cutLabel, this.verdict, this.sub, this.good});
  @override
  Widget build(BuildContext context) => Ground(child: Builder(builder: _body));

  Widget _body(BuildContext context) {
    final p = Th.pal(context);
    return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MergeSemantics(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$value',
                    textScaler: TextScaler.noScaling,
                    style: F.s(72, w: FontWeight.w700, c: p.fg, h: .98, ls: -3, feat: F.tab),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          if (verdict != null)
                            Text(verdict!, textAlign: TextAlign.right, style: F.s(20, w: FontWeight.w800, c: p.fg, h: 1.2)),
                          if (sub != null) Text(sub!, textAlign: TextAlign.right, style: F.s(16, c: p.soft, h: 1.3)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            CutBar(value: value / math.max(1, max), cut: cut == null ? null : cut! / math.max(1, max), label: cutLabel, color: cream),
          ],
        );
  }
}

/// a realm's or a rank's seal on the ground: a flat cream seal, its hanzi top to bottom in the ground's colour
class RealmMark extends StatelessWidget {
  final String han;
  final double size;
  const RealmMark(this.han, {super.key, this.size = 58});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final on = p.isGround;
    return ExcludeSemantics(
      child: Transform.rotate(
        angle: -.07,
        child: Container(
          width: size,
          height: size * 1.12,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: on ? cream : p.sky.ground, borderRadius: BorderRadius.circular(size * .2)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final c in han.characters)
                Text(c, textScaler: TextScaler.noScaling, style: F.s(size * (han.length > 1 ? .43 : .6), raw: true, family: F.brush, c: on ? p.sky.ground : cream, h: 1.08)),
            ],
          ),
        ),
      ),
    );
  }
}

/// a bar with an upright mark where the line is, its name under the mark
class CutBar extends StatelessWidget {
  final double value;
  final double? cut;
  final String? label;
  final Color? color;
  const CutBar({super.key, required this.value, this.cut, this.label, this.color});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    // no LayoutBuilder: the bar also stands in pages that measure their own height
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 20,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 5,
                child: FillBar(value: value.clamp(0.0, 1.0), color: color ?? p.sky.primary, track: p.fgA(p.dark ? .20 : .12), height: 10),
              ),
              if (cut != null)
                Align(
                  alignment: Alignment((cut! * 2 - 1).clamp(-1.0, 1.0), 0),
                  child: Container(width: 3, decoration: BoxDecoration(color: p.fg, borderRadius: BorderRadius.circular(2))),
                ),
            ],
          ),
        ),
        if (cut != null && label != null)
          Align(
            alignment: Alignment((cut! * 2 - 1).clamp(-1.0, 1.0), 0),
            child: Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(label!, style: F.s(14, c: p.soft)),
            ),
          ),
      ],
    );
  }
}

/// the parts of a test side by side: how many right, the name under it
class PartRow extends StatelessWidget {
  final List<(String name, String value, String? of)> parts;
  const PartRow(this.parts, {super.key});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    return Paper(
      padding: const EdgeInsets.fromLTRB(16, 15, 12, 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (n, v, o) in parts)
            Expanded(
              child: MergeSemantics(
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(text: v, style: F.s(20, w: FontWeight.w800, c: p.fg, feat: F.tab)),
                              if (o != null) TextSpan(text: '/$o', style: F.s(16, c: p.soft, feat: F.tab)),
                            ],
                          ),
                          maxLines: 1,
                        ),
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(n, maxLines: 1, style: F.s(14, c: p.soft)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// one thing Laoshi advises; [onTap] null = a word of advice, nothing to open
typedef Advice = ({String han, String title, String sub, VoidCallback? onTap});

/// Laoshi's advice under a result (Josh, 23 Dec 2026: every result keeps its recommendations): one sentence, at most
/// three things, the most important first; what can be practised opens its practice
class LaoshiAdvice extends StatelessWidget {
  final String head;
  final List<Advice> items;
  const LaoshiAdvice({super.key, required this.head, required this.items});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: CalmList([
        RowAt(
          16 + 56 + 14,
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            child: Row(
              children: [
                const HuhuFace(56),
                const SizedBox(width: 14),
                Expanded(
                  child: MergeSemantics(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(app.dna.adviceT, style: F.s(14, c: p.soft)),
                        Text(head, style: F.s(17, w: FontWeight.w700, c: p.fg, h: 1.3)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        for (final x in items.take(3)) CalmRow(han: x.han, title: x.title, sub: x.sub.isEmpty ? null : x.sub, onTap: x.onTap),
      ]),
    );
  }
}

/// a level's number in a row of levels, with a tick (finished) or a lock (above the learner's own) beside it
class LevelMark extends StatelessWidget {
  final String text;
  final bool on;
  final Color ink;
  final Ic? mark;
  const LevelMark(this.text, {super.key, required this.on, required this.ink, this.mark});
  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(text, maxLines: 1, style: F.s(16, w: on ? FontWeight.w800 : FontWeight.w600, c: ink)),
        if (mark != null) ...[const SizedBox(width: 2), Icon2(mark!, size: 12, color: ink, width: mark == I.lock ? 2.4 : 3.2)],
      ],
    ),
  );
}

/// the levels of a book in one row on the sky, one tap each (the grammar book, the word list)
class LevelRow extends StatelessWidget {
  final String lead;

  /// the level, what stands in the row, what TalkBack says
  final List<(int, String, String)> items;
  final int at;
  final void Function(int l) onPick;

  /// levels that can be looked at but not practised yet: a small lock beside the number
  final Set<int> locked;
  const LevelRow({super.key, required this.lead, required this.items, required this.at, required this.onPick, this.locked = const {}});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    return Compact(
      max: 1.2,
      child: SkyZone(
        mist: true,
        child: Glass(
          radius: 999,
          padding: const EdgeInsets.fromLTRB(16, 3, 3, 3),
          child: Builder(
            builder: (c) {
              final pk = Th.pal(c);
              return Row(
                children: [
                  ExcludeSemantics(child: Text(lead, style: F.s(15, w: FontWeight.w800, c: pk.fg))),
                  const SizedBox(width: 8),
                  for (final (l, name, say) in items)
                    Expanded(
                      child: Press(
                        onTap: () => onPick(l),
                        scale: .92,
                        selected: l == at,
                        label: say,
                        child: Container(
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: l == at ? p.pick : null, borderRadius: BorderRadius.circular(999)),
                          child: LevelMark(name, on: l == at, ink: l == at ? p.onPick : pk.fg, mark: locked.contains(l) ? I.lock : null),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
