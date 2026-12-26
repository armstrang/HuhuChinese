/// the pieces of the polished screens (Josh, 23 Dec 2026: "saya suka dna nya"): one big thing on the painting, one paper
/// list under it, one button at the bottom; Laoshi's advice stands on every result. Nothing here holds a box in a box.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/app.dart';
import 'focus.dart' show Capsule;
import 'glass.dart';
import 'huhu_art.dart';
import 'icons.dart';
import 'kit.dart';
import 'live.dart' show PaperLight;
import 'theme.dart';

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

/// words that stand on the painting: a soft light of paper behind them. Where the sky is dark over a light page a light
/// would look like a cloud, so there they get a paper of their own
class SkyBlock extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const SkyBlock({super.key, required this.child, this.padding = const EdgeInsets.fromLTRB(4, 14, 4, 18)});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    if (p.skyInk().fg.computeLuminance() > .5 && !p.dark) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Paper(padding: const EdgeInsets.fromLTRB(20, 18, 20, 18), child: child),
      );
    }
    return CustomPaint(painter: PaperLight(p.bg), child: Padding(padding: padding, child: child));
  }
}

/// the page's ground coming up over the painting, from [from] to [to] dp
class SkyVeil extends StatelessWidget {
  final double from, to;
  const SkyVeil({super.key, required this.from, required this.to});
  @override
  Widget build(BuildContext context) {
    final bg = Th.pal(context).bg;
    return LayoutBuilder(
      builder: (_, bc) => IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [bg.withValues(alpha: 0), bg.withValues(alpha: .94)],
              stops: [(from / bc.maxHeight).clamp(0.0, 1.0), (to / bc.maxHeight).clamp(0.0, 1.0)],
            ),
          ),
        ),
      ),
    );
  }
}

/// the second way on: words in the accent under the main button, 48 dp to tap
class QuietLink extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  const QuietLink(this.text, {super.key, required this.onTap});
  @override
  Widget build(BuildContext context) => Center(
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
  const CalmPage({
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
    final side = math.max(16.0, (mq.size.width - 640) / 2);
    return BottomRoom(
      bottom: bottom,
      child: SingleChildScrollView(
        controller: controller,
        padding: EdgeInsets.fromLTRB(side, bare ? 8 : mq.padding.top + 10, side, bottom == null ? mq.padding.bottom + 98 : 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!bare) ...[Capsule(title: title, onBack: onBack, trailing: trailing), const SizedBox(height: 12)],
            ...children,
          ],
        ),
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
        Expanded(child: child),
        if (bottom != null)
          DecoratedBox(
            decoration: BoxDecoration(
              color: p.bg,
              boxShadow: [BoxShadow(color: p.bg, blurRadius: 16, spreadRadius: 6, offset: const Offset(0, -6))],
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(side, 4, side, mq.padding.bottom + (tabs ? 96 : 14)),
              child: bottom,
            ),
          ),
      ],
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
class SkySay extends StatelessWidget {
  final String text;
  final String? sub, over;
  final TextAlign align;
  const SkySay(this.text, {super.key, this.sub, this.over, this.align = TextAlign.start});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final big = MediaQuery.textScalerOf(context).scale(1) > 1.25;
    return SkyBlock(
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: align == TextAlign.center ? CrossAxisAlignment.center : CrossAxisAlignment.stretch,
          children: [
            if (over != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(over!, textAlign: align, style: F.s(17, c: p.soft)),
              ),
            Semantics(
              header: true,
              child: Text(
                text,
                textAlign: align,
                style: F.s(big ? 25 : 35, w: FontWeight.w800, c: p.fg, h: 1.14, ls: -.5),
              ),
            ),
            if (sub != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(sub!, textAlign: align, style: F.s(17, c: p.soft, h: 1.4)),
              ),
          ],
        ),
      ),
    );
  }
}

/// Huhu says one thing at the top of a page
class HuhuSays extends StatelessWidget {
  final String text;
  const HuhuSays(this.text, {super.key});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    return SkyBlock(
      padding: const EdgeInsets.fromLTRB(0, 4, 0, 16),
      child: SizedBox(
        child: Row(
          children: [
            const HuhuFace(72),
            const SizedBox(width: 14),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(text, style: F.s(20, w: FontWeight.w800, c: p.fg, h: 1.28, ls: -.2)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// a section's name between cards
class CalmH extends StatelessWidget {
  final String text;
  const CalmH(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(6, 22, 6, 10),
    child: Semantics(header: true, child: Text(text, style: F.s(20, w: FontWeight.w800, c: Th.pal(context).fg))),
  );
}

/// one paper with its rows, a hairline between them (indented past the hanzi when the rows have one)
class CalmList extends StatelessWidget {
  final List<Widget> rows;
  final bool indent;
  const CalmList(this.rows, {super.key, this.indent = false});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    return Paper(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, w) in rows.indexed) ...[
              if (i > 0) Padding(padding: EdgeInsets.only(left: indent ? 68 : 20), child: Container(height: 1, color: p.line)),
              w,
            ],
          ],
        ),
      ),
    );
  }
}

/// a row of a list: a hanzi, a name, a line under it, a value, a chevron when it opens something
class CalmRow extends StatelessWidget {
  final String? han;
  final (Color, Color)? tone;
  final String title;
  final String? sub, end;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// the list's own rows open downward: the chevron turns
  final bool? open;
  final bool hanTitle;
  const CalmRow({
    super.key,
    this.han,
    this.tone,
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
    final (bg, ink) = tone ?? (p.sky.pc, p.sky.onPc);
    final row = Container(
      constraints: const BoxConstraints(minHeight: 60),
      padding: EdgeInsets.fromLTRB(han == null ? 20 : 14, 11, 16, 11),
      child: Row(
        children: [
          if (han != null) ...[
            ExcludeSemantics(
              child: Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
                child: Text(
                  han!,
                  textScaler: TextScaler.noScaling,
                  locale: const Locale('zh', 'CN'),
                  style: F.s(20, family: F.hz, w: FontWeight.w700, c: ink, h: 1.1),
                ),
              ),
            ),
            const SizedBox(width: 14),
          ],
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                hanTitle
                    ? Text(title, locale: const Locale('zh', 'CN'), style: F.s(20, family: F.hz, w: FontWeight.w700, c: p.fg, h: 1.35))
                    : Text(title, style: F.s(16, w: FontWeight.w700, c: p.fg, h: 1.3)),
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
      selected: open ?? false,
      label: [title, ?sub, ?end].join(', '),
      child: row,
    );
  }
}

/// one of a few ways to do the same thing: a hanzi, its name, a line, a mark on the one chosen
class PickRow extends StatelessWidget {
  final String han, title, sub;
  final bool on;
  final VoidCallback onTap;
  const PickRow({super.key, required this.han, required this.title, required this.sub, required this.on, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    return Press(
      onTap: onTap,
      scale: .985,
      selected: on,
      label: '$title, $sub',
      child: CalmRow(
        han: han,
        title: title,
        sub: sub,
        trailing: Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: on ? th.acc : null,
            border: on ? null : Border.all(color: p.soft.withValues(alpha: .7), width: 1.6),
          ),
          child: on ? Center(child: Icon2(I.check, size: 15, color: p.onAcc, width: 3)) : null,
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
class ScoreHero extends StatelessWidget {
  final int value, max;
  final int? cut;
  final String? cutLabel, verdict, sub;
  final bool? good;
  const ScoreHero({super.key, required this.value, required this.max, this.cut, this.cutLabel, this.verdict, this.sub, this.good});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final c = good == false ? p.sky.primary : p.good;
    return SkyBlock(
      padding: const EdgeInsets.fromLTRB(4, 6, 4, 18),
      child: SizedBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MergeSemantics(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$value',
                    textScaler: TextScaler.noScaling,
                    style: F.s(80, w: FontWeight.w800, c: p.fg, h: .98, ls: -3, feat: F.tab),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          if (verdict != null)
                            Text(verdict!, textAlign: TextAlign.right, style: F.s(20, w: FontWeight.w800, c: good == null ? p.fg : c, h: 1.2)),
                          if (sub != null) Text(sub!, textAlign: TextAlign.right, style: F.s(16, c: p.soft, h: 1.3)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            CutBar(value: value / math.max(1, max), cut: cut == null ? null : cut! / math.max(1, max), label: cutLabel, color: c),
          ],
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
      padding: const EdgeInsets.fromLTRB(20, 15, 12, 15),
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
                      Text(head, style: F.s(17, w: FontWeight.w800, c: p.fg, h: 1.3)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        for (final x in items.take(3)) CalmRow(han: x.han, title: x.title, sub: x.sub, onTap: x.onTap),
      ]),
    );
  }
}
