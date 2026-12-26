/// v14 kit (prototype "Kabut Hidup"): the pieces every screen shares, so Home, HSKK, Ujian, the Soul Sea and the BCT
/// world speak one language. The theme's own ink colour (cinnabar by morning, blue in the afternoon, peach at night,
/// jade) is the accent; titles are Newsreader, numbers light Hanken, icons are hanzi.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/haptics.dart';
import '../app/hskk.dart' show hanSyls;
import '../app/speech.dart' show isHan;
import '../data/pinyin.dart' show tone;
import '../data/words.dart';
import 'flat.dart';
import 'glass.dart';
import 'icons.dart';
import 'motion.dart';
import 'peek.dart';
import 'theme.dart';

/// the text on the accent: the theme's own (dark brown on the night's peach, white on cinnabar)
Color onAccOf(Th th) => th.acc == th.p.sky.primary ? th.p.sky.onPrimary : Pal.on(th.acc);

/// a tab root's title, written on the painting: a small line over it, the Newsreader title, a line under it
class ScreenTitle extends StatelessWidget {
  final String title;
  final String? over, sub;
  final Widget? trailing;
  final double size;

  /// a few characters in brush after the title (商海)
  final String? brush;
  const ScreenTitle({super.key, required this.title, this.over, this.sub, this.trailing, this.size = 28, this.brush});
  @override
  Widget build(BuildContext context) {
    final pk = skyInkOf(context);
    return SkyZone(
      mist: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (over != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Text(
                      over!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: F.s(12.5, c: pk.soft),
                    ),
                  ),
                Semantics(
                  header: true,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: title),
                          if (brush != null)
                            TextSpan(
                              text: '  $brush',
                              locale: const Locale('zh', 'CN'),
                              style: F.s(size * .86, family: F.brush, c: pk.fg, h: 1),
                            ),
                        ],
                      ),
                      maxLines: 1,
                      style: F.s(size, family: F.news, w: FontWeight.w500, c: pk.fg, ls: -.3, h: 1.12),
                    ),
                  ),
                ),
                if (sub != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      sub!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: F.s(12.5, c: pk.soft),
                    ),
                  ),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 10), trailing!],
        ],
      ),
    );
  }
}

/// a section's heading on paper or page: Newsreader, sentence case (never all caps)
class SecTitle extends StatelessWidget {
  final String text;
  final Widget? trailing;
  final EdgeInsets padding;
  const SecTitle(this.text, {super.key, this.trailing, this.padding = const EdgeInsets.fromLTRB(4, 22, 4, 10)});
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                text,
                style: F.s(22, family: F.news, w: FontWeight.w500, c: p.fg, h: 1.15),
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// the one main button of a screen (Josh, 23 Dec 2026: "gaya seragam"): a pill of the accent with its words in the
/// middle, nothing else in it (a lock when it cannot be used yet). [wide] fills the row.
class GoBtn extends StatelessWidget {
  final String label;
  final String? semantics;
  final VoidCallback? onTap;
  final bool short, wide;

  /// a label too long for the row is set smaller, never cut (the lesson's long buttons)
  final bool fit;
  final Ic? icon;
  final Color? color;
  const GoBtn({
    super.key,
    required this.label,
    this.semantics,
    required this.onTap,
    this.short = false,
    this.wide = false,
    this.fit = true,
    this.icon,
    this.color,
  });
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final bg = color ?? th.p.sky.btn;
    final on = color == null ? th.p.sky.onBtn : Pal.on(bg);
    final h = short ? 48.0 : 54.0;
    final text = Text(
      label,
      maxLines: 1,
      textAlign: TextAlign.center,
      overflow: fit ? TextOverflow.visible : TextOverflow.ellipsis,
      style: F.s(17, w: FontWeight.w700, c: on),
    );
    return Press(
      onTap: onTap,
      scale: .955,
      ripple: 999,
      rippleColor: on,
      label: semantics ?? label,
      child: Opacity(
        opacity: onTap == null ? .5 : 1,
        child: Container(
          height: h,
          width: wide ? double.infinity : null,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: wide ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon == I.lock) ...[Icon2(I.lock, size: 16, color: on, width: 2.2), const SizedBox(width: 8)],
              Flexible(child: fit ? FittedBox(fit: BoxFit.scaleDown, child: text) : text),
            ],
          ),
        ),
      ),
    );
  }
}

/// deleting: never the look of a main button (its red is the HSK world's own): white paper, red words, a red edge
class DangerBtn extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  const DangerBtn({super.key, required this.label, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    return Press(
      onTap: onTap,
      scale: .97,
      label: label,
      child: Container(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: p.cardC,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: p.bad, width: 1.6),
        ),
        child: FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1, style: F.s(17, w: FontWeight.w700, c: p.bad))),
      ),
    );
  }
}

/// a soft button in the theme's container colour
class Tonal extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final double height;
  final Widget? lead;
  const Tonal({super.key, required this.label, required this.onTap, this.height = 48, this.lead});
  @override
  Widget build(BuildContext context) {
    final s = Th.of(context).p.sky;
    return Press(
      onTap: onTap,
      scale: .97,
      ripple: 999,
      rippleColor: s.onPc,
      label: label,
      child: Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(color: s.pc, borderRadius: BorderRadius.circular(999)),
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (lead != null) ...[lead!, const SizedBox(width: 8)],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: F.s(15, w: FontWeight.w700, c: s.onPc),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// a small pill of the container colour (a count, a time); tappable when [onTap] is set
class SoftPill extends StatelessWidget {
  final String text;
  final Color? bg, ink;
  final VoidCallback? onTap;
  final String? label;
  const SoftPill(this.text, {super.key, this.bg, this.ink, this.onTap, this.label});
  @override
  Widget build(BuildContext context) {
    final s = Th.of(context).p.sky;
    final w = Container(
      constraints: const BoxConstraints(minHeight: 26),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(color: bg ?? s.pc, borderRadius: BorderRadius.circular(999)),
      child: Center(
        widthFactor: 1,
        // as tall as its words: large text was cut off at the bottom
        heightFactor: 1,
        child: Text(
          text,
          maxLines: 1,
          style: F.s(12, w: FontWeight.w700, c: ink ?? s.onPc),
        ),
      ),
    );
    if (onTap == null) return Semantics(label: label, child: w);
    return Press(
      onTap: onTap,
      scale: .94,
      label: label ?? text,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Center(child: w),
      ),
    );
  }
}

/// audit 14 Dec: gives a small control a 48 dp finger area (Android's minimum) without changing how it looks.
/// Put it inside the Press, around the visible part.
class Hit48 extends StatelessWidget {
  final Widget child;
  const Hit48(this.child, {super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
    child: Center(widthFactor: 1, heightFactor: 1, child: child),
  );
}

/// a quiet way on: words in the accent colour and a chevron, 48 dp to tap
class TextLink extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  const TextLink(this.text, {super.key, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final c = Th.of(context).acc;
    return Press(
      onTap: onTap,
      scale: .97,
      label: text,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: Text(text, style: F.s(14.5, w: FontWeight.w800, c: c))),
            const SizedBox(width: 4),
            Icon2(I.chevRight, size: 15, color: c),
          ],
        ),
      ),
    );
  }
}

/// a hanzi on a small tinted square, the lead of a quiet row
class HanMark extends StatelessWidget {
  final String han;
  final double size;
  const HanMark(this.han, {super.key, this.size = 40});
  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(child: SizedBox(width: size, height: size, child: Center(child: FlatMark(han, size: size * .74))));
  }
}

/// the four pastel colours of the tiles (lavender, mint, peach, sky)
enum Pastel { lav, mint, pea, sky }

(Color, Color) pastelOf(Pal p, Pastel k) {
  final s = p.sky;
  return switch (k) {
    Pastel.lav => (s.lav, s.lavInk),
    Pastel.mint => (s.mint, s.mintInk),
    Pastel.pea => (s.pea, s.peaInk),
    Pastel.sky => (s.skyt, s.skytInk),
  };
}

/// one study tile: a hanzi on a little paper square, the name and a live line under it ([short]: icon over name)
class HanTile extends StatelessWidget {
  final String han, name, sub;
  final Pastel tone;
  final VoidCallback onTap;
  final bool short;
  const HanTile({
    super.key,
    required this.han,
    required this.name,
    required this.sub,
    required this.tone,
    required this.onTap,
    this.short = false,
  });
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final icon = ExcludeSemantics(child: FlatMark(han, size: 30));
    return Press(
      onTap: () {
        // the icon's place on screen, from the tile's (the stage flies it from here)
        final r = TapOrigin.fresh();
        if (r != null) {
          final at = short ? Rect.fromLTWH(r.center.dx - 15, r.center.dy - 25, 30, 30) : Rect.fromLTWH(r.left + 13, r.center.dy - 15, 30, 30);
          SealHop.arm(SealHop(han, p.cardC, p.sky.primary, at));
        }
        onTap();
      },
      scale: .96,
      ripple: 18,
      rippleColor: p.fg,
      label: sub.isEmpty ? name : '$name, $sub',
      child: Container(
        width: short ? double.infinity : null,
        constraints: BoxConstraints(minHeight: short ? 64 : 50),
        padding: EdgeInsets.symmetric(horizontal: short ? 4 : 13, vertical: 5),
        decoration: BoxDecoration(
          color: p.cardC,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: p.line, width: 1),
        ),
        child: short
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  icon,
                  const SizedBox(height: 3),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(name, maxLines: 1, style: F.s(14, w: FontWeight.w600, c: p.fg, h: 1.2)),
                  ),
                ],
              )
            : Row(
                children: [
                  icon,
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(name, maxLines: 1, style: F.s(16, w: FontWeight.w600, c: p.fg, h: 1.25)),
                        ),
                        if (sub.isNotEmpty)
                          Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: F.s(14, c: p.soft, h: 1.25)),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// four tiles: two rows of two, or one row of four on a short phone
class TileGrid extends StatelessWidget {
  final List<HanTile> tiles;
  final bool short;
  final String label;
  const TileGrid({super.key, required this.tiles, required this.short, required this.label});
  @override
  Widget build(BuildContext context) {
    if (short) {
      return Semantics(
        container: true,
        label: label,
        child: Row(
          children: [
            for (var i = 0; i < tiles.length; i++) ...[if (i > 0) const SizedBox(width: 6), Expanded(child: tiles[i])],
          ],
        ),
      );
    }
    return Semantics(
      container: true,
      label: label,
      child: Column(
        children: [
          for (var r = 0; r < tiles.length; r += 2) ...[
            if (r > 0) const SizedBox(height: 7),
            Row(
              children: [
                Expanded(child: tiles[r]),
                const SizedBox(width: 8),
                Expanded(child: r + 1 < tiles.length ? tiles[r + 1] : const SizedBox()),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// a segmented pill: the accent's thumb slides on a spring (and can be dragged); [locked] items show a lock in ink
class SegPill extends StatefulWidget {
  final List<String> items;
  final int selected;
  final ValueChanged<int> onSelect;
  final Set<int> locked;
  final double height;
  final bool onSky;

  /// the whole row: every item as wide as the next
  final bool wide;
  final String? label;

  /// what TalkBack says for each item (else its word)
  final List<String>? say;
  const SegPill({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelect,
    this.locked = const {},
    this.height = 36,
    this.onSky = false,
    this.wide = false,
    this.label,
    this.say,
  });
  @override
  State<SegPill> createState() => _SegPillState();
}

class _SegPillState extends State<SegPill> with SingleTickerProviderStateMixin {
  late final AnimationController _x = AnimationController.unbounded(vsync: this, value: widget.selected.toDouble());
  final _keys = <GlobalKey>[];
  List<(double, double)> _r = const [];

  @override
  void didUpdateWidget(SegPill o) {
    super.didUpdateWidget(o);
    if (o.selected != widget.selected) {
      // from nothing picked (-1): the thumb appears in place rather than sliding in from the edge
      if (o.selected < 0) {
        _x.value = widget.selected.toDouble();
      } else {
        springTo(_x, widget.selected.toDouble(), Spr.lens, calm: calmOf(context));
      }
    }
  }

  @override
  void dispose() {
    _x.dispose();
    super.dispose();
  }

  void _measure() {
    if (!mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final r = <(double, double)>[];
    for (final k in _keys) {
      final b = k.currentContext?.findRenderObject() as RenderBox?;
      if (b == null || !b.hasSize) return;
      r.add((b.localToGlobal(Offset.zero, ancestor: box).dx, b.size.width));
    }
    if (r.length != _r.length ||
        [for (var i = 0; i < r.length; i++) (r[i].$1 - _r[i].$1).abs() + (r[i].$2 - _r[i].$2).abs()]
            .any((d) => d > .5)) {
      setState(() => _r = r);
    }
  }

  void _pick(int i) {
    if (widget.locked.contains(i)) {
      Hx.no();
      widget.onSelect(i);
      return;
    }
    if (widget.selected < 0) {
      _x.value = i.toDouble();
    } else {
      springTo(_x, i.toDouble(), Spr.lens, calm: calmOf(context));
    }
    if (i != widget.selected) widget.onSelect(i);
  }

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p.isGround ? th.p : (th.p.paper ?? th.p);
    final on = th.p.onPick;
    while (_keys.length < widget.items.length) {
      _keys.add(GlobalKey());
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
    final n = widget.items.length;
    final pad = 3.0;
    // QA retest 15 Dec: TalkBack reads one 48 dp tall node per segment, laid over the pill once it is measured
    // (the finger band above and below the pill was hidden from it); the segments' own nodes step aside then
    final tall = _r.length == n;
    Widget row = Row(
      mainAxisSize: widget.wide ? MainAxisSize.max : MainAxisSize.min,
      children: [
        // too long for the row (long names, large text): each item shares the width and its words shrink to fit
        for (var i = 0; i < n; i++)
          Flexible(
            fit: widget.wide ? FlexFit.tight : FlexFit.loose,
            child: Press(
              key: _keys[i],
              onTap: () => _pick(i),
              scale: .94,
              selected: i == widget.selected,
              label: widget.say?[i] ?? widget.items[i],
              child: Container(
                // the first frame, before the segments are measured: the picked one wears the thumb itself, or its light
                // words would stand on the bare pill until the thumb came (audit 24 Dec 2026)
                decoration: tall || i != widget.selected
                    ? null
                    : BoxDecoration(color: th.p.pick, borderRadius: BorderRadius.circular(999)),
                constraints: BoxConstraints(minHeight: widget.height - pad * 2, minWidth: 44),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: widget.wide ? 6 : 14),
                  // shrink-wrapped: the pill keeps its natural width unless the row is too narrow for it
                  child: Center(
                    widthFactor: widget.wide ? null : 1,
                    child: AnimatedBuilder(
                      animation: _x,
                      builder: (c, _) {
                        final k = 1 - (_x.value - i).abs().clamp(0.0, 1.0);
                        // locked items keep full ink (the lock says it): soft ink on the mist is too faint to read
                        final col = Color.lerp(p.fg, on, k)!;
                        return FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (widget.locked.contains(i)) ...[
                                Icon2(I.lock, size: 12, color: col, width: 2),
                                const SizedBox(width: 4),
                              ],
                              Text(
                                widget.items[i],
                                maxLines: 1,
                                style: F.s(widget.wide ? 16 : 14, w: i == widget.selected ? FontWeight.w800 : FontWeight.w600, c: col),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
    final thumb = AnimatedBuilder(
      animation: _x,
      builder: (c, _) {
        // selected -1: nothing picked yet (你's gender before the learner chooses), no thumb
        if (_r.length != n || widget.selected < 0) return const SizedBox.shrink();
        final x = _x.value.clamp(-.2, n - .8);
        final i0 = x.floor().clamp(0, n - 1), i1 = (i0 + 1).clamp(0, n - 1);
        final f = (x - i0).clamp(0.0, 1.0);
        final l = lerpD(_r[i0].$1, _r[i1].$1, f) + (x < 0 ? x * 30 : 0);
        final w = lerpD(_r[i0].$2, _r[i1].$2, f);
        // wider and flatter while it moves
        final mv = (f > 0 && f < 1) ? (1 - (2 * f - 1).abs()) : 0.0;
        return Positioned(
          // measured from the pill's edge, laid inside its padding
          left: l - pad,
          top: 0,
          bottom: 0,
          width: w,
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.diagonal3Values(1 + .08 * mv, 1 - .06 * mv, 1),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: th.p.pick,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
        );
      },
    );
    final inside = Stack(clipBehavior: Clip.none, children: [thumb, ExcludeSemantics(excluding: tall, child: row)]);
    // on the ground the pill is a lighter piece of it, its words white and the picked one on cream
    Widget body = th.p.isGround
        ? Container(
            height: widget.height,
            padding: EdgeInsets.all(pad),
            decoration: BoxDecoration(color: p.fgA(.18), borderRadius: BorderRadius.circular(999)),
            child: inside,
          )
        : Glass(radius: 999, height: widget.height, padding: EdgeInsets.all(pad), child: inside);
    if (widget.onSky) body = SkyZone(mist: true, child: body);
    // audit 14 Dec: the pill stays 36 dp to look at, but a finger landing just above or below a segment
    // still picks it: an invisible band makes the finger area 48 dp tall
    final band = math.max(0.0, (48 - widget.height) / 2);
    if (band > 0) {
      body = GestureDetector(
        behavior: HitTestBehavior.translucent,
        excludeFromSemantics: true,
        onTapUp: (d) {
          final x = d.localPosition.dx;
          for (var i = 0; i < _r.length; i++) {
            if (x >= _r[i].$1 && x <= _r[i].$1 + _r[i].$2) return _pick(i);
          }
        },
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: band),
          child: body,
        ),
      );
    }
    if (tall) {
      body = Stack(
        clipBehavior: Clip.none,
        children: [
          body,
          // semantics only: an empty box takes no touch, so fingers still reach the pill underneath
          for (var i = 0; i < n; i++)
            Positioned(
              left: _r[i].$1,
              width: _r[i].$2,
              top: 0,
              bottom: 0,
              child: Semantics(
                button: true,
                selected: i == widget.selected,
                label: widget.say?[i] ?? widget.items[i],
                onTap: () => _pick(i),
                child: const SizedBox.expand(),
              ),
            ),
        ],
      );
    }
    return Semantics(container: true, label: widget.label, child: body);
  }
}

/// a kind of practice: its hanzi on a small seal, its name and a line (HSKK's 跟 词 读 答)
class KindCard extends StatelessWidget {
  final String han, name;
  final String sub; // for TalkBack: the card under the row shows it
  final bool on;
  final VoidCallback onTap;
  const KindCard({
    super.key,
    required this.han,
    required this.name,
    required this.sub,
    required this.on,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    return Press(
      onTap: onTap,
      scale: .95,
      selected: on,
      label: '$name, $sub',
      child: AnimatedContainer(
        duration: motion(context, MD.base),
        constraints: const BoxConstraints(minHeight: 86),
        padding: const EdgeInsets.fromLTRB(6, 12, 6, 10),
        decoration: BoxDecoration(
          color: p.cardC,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: on ? p.sky.primary : p.line, width: on ? 2 : 1),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(child: FlatMark(han, size: 30)),
            const SizedBox(height: 7),
            Text(
              name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: F.s(12.5, w: FontWeight.w600, c: p.fg, h: 1.2),
            ),
          ],
        ),
      ),
    );
  }
}

/// a seal: one character in brush on a coloured, slightly turned square (an element, a building, an abacus rod)
class SealTile extends StatelessWidget {
  final String ch;
  final List<Color> colors;
  final double size;
  final Color ink;
  const SealTile({
    super.key,
    required this.ch,
    required this.colors,
    this.size = 58,
    this.ink = const Color(0xFFFFF8EE),
  });
  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -.07,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * .2),
          color: colors.first,
        ),
        alignment: Alignment.center,
        child: Text(
          ch,
          textScaler: TextScaler.noScaling,
          style: F.s(size * .58, family: F.brush, c: ink, h: 1),
        ),
      ),
    );
  }
}

/// the blue seal of the BCT world (商, buildings, the rank tab)
const bctSeal = [Color(0xFF2F679A), Color(0xFF163A5E)];
const bctSealInk = Color(0xFFEAF2FB);

/// a due word: its hanzi with a dot of its level; tapped or held, it grows into a peek card ([peek])
class WordChip extends StatelessWidget {
  final Word w;
  final bool short;
  final Color? dot;
  final bool peek;
  const WordChip({super.key, required this.w, this.short = false, this.dot, this.peek = true});
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final chip = Container(
      height: short ? 30 : 32,
      padding: EdgeInsets.symmetric(horizontal: short ? 9 : 11),
      decoration: BoxDecoration(color: p.sky.pc, borderRadius: BorderRadius.circular(11)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(shape: BoxShape.circle, color: dot ?? p.l(w.l)),
          ),
          const SizedBox(width: 7),
          Text(
            w.h,
            locale: const Locale('zh', 'CN'),
            style: F.s(short ? 14.5 : 15.5, family: F.hz, w: FontWeight.w700, c: p.sky.onPc),
          ),
        ],
      ),
    );
    if (!peek) return Semantics(label: '${w.h}, ${app.m(w)}', child: chip);
    return Builder(
      builder: (c) => Semantics(
        button: true,
        label: '${w.h}, ${app.m(w)}',
        excludeSemantics: true,
        // round 8: the excluded GestureDetector took its tap action with it
        onTap: () => Peek.show(c, w),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => Peek.show(c, w),
          onLongPressStart: (_) => Peek.show(c, w, hold: true),
          onLongPressEnd: (_) => Peek.close(),
          child: ValueListenableBuilder<String?>(
            valueListenable: Peek.hidden,
            builder: (c, id, child) => Opacity(opacity: id == w.id ? 0 : 1, child: child),
            child: chip,
          ),
        ),
      ),
    );
  }
}

/// the accent pill under the open tab (the tab bar's lens)
class PriLens extends StatelessWidget {
  const PriLens({super.key});
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: th.p.pick,
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
}

/// a round mist button on the painting (back, share, help)
class RoundBtn extends StatelessWidget {
  final Ic? icon;
  final Widget? child;
  final VoidCallback onTap;
  final String label;
  final double size;
  const RoundBtn({super.key, this.icon, this.child, required this.onTap, required this.label, this.size = 44});
  @override
  Widget build(BuildContext context) {
    final p0 = Th.of(context).p;
    final pk = p0.paper ?? p0;
    return SkyZone(
      mist: true,
      child: Press(
        onTap: onTap,
        scale: .9,
        label: label,
        // audit 14 Dec: the button keeps its drawn size; the finger gets 48 dp around it
        child: SizedBox(
          width: math.max(48, size),
          height: math.max(48, size),
          child: Center(
            child: Glass(
              radius: 999,
              width: size,
              height: size,
              child: Center(
                child:
                    child ??
                    (icon == null ? const SizedBox() : Icon2(icon!, size: size * .45, color: pk.fg, width: 2.3)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// a paper card (the content cards on the page)
class Paper extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  const Paper({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(16, 14, 16, 14),
    this.radius = 18,
  });
  @override
  Widget build(BuildContext context) => Glass(radius: radius, inner: false, padding: padding, child: child);
}

/// paper that stands on the screen's bottom edge with the screen's one main button (Quiz, the Chapter Map, Laoshi)
class BottomPaper extends StatelessWidget {
  final Widget child;
  const BottomPaper({super.key, required this.child});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    return Container(
      decoration: BoxDecoration(color: p.surface, borderRadius: const BorderRadius.vertical(top: Radius.circular(24))),
      foregroundDecoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: p.line)),
      ),
      padding: EdgeInsets.fromLTRB(18, 16, 18, MediaQuery.paddingOf(context).bottom + 18),
      child: child,
    );
  }
}

/// a thin bar that fills on a spring the first time it is seen
class FillBar extends StatelessWidget {
  final double value;
  final Color? color, track;
  final double height;
  const FillBar({super.key, required this.value, this.color, this.track, this.height = 6});
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    return ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: SizedBox(
        height: height,
        child: Stack(
          children: [
            Positioned.fill(child: ColoredBox(color: track ?? p.sunk)),
            Positioned.fill(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
                duration: motion(context, MD.ceremony),
                curve: Curves.easeOutCubic,
                builder: (c, v, child) =>
                    FractionallySizedBox(alignment: Alignment.centerLeft, widthFactor: v, child: child),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: color ?? p.sky.primary,
                    borderRadius: BorderRadius.circular(height / 2),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// a hanzi that writes itself in from the left the first time it is shown (prototype .qhan.write, .6 s)
class WriteIn extends StatelessWidget {
  final Widget child;
  const WriteIn({super.key, required this.child});
  @override
  Widget build(BuildContext context) {
    if (calmOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 600),
      curve: const Cubic(.2, .8, .2, 1),
      child: child,
      builder: (c, v, child) => v >= 1
          ? child!
          : ClipRect(
              child: Align(
                alignment: Alignment.centerLeft,
                widthFactor: 1,
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (r) => LinearGradient(
                    colors: [Colors.white, Colors.white, Colors.white.withValues(alpha: 0)],
                    stops: [0, v, (v + .02).clamp(0, 1)],
                  ).createShader(r),
                  child: Opacity(opacity: .25 + .75 * v, child: child),
                ),
              ),
            ),
    );
  }
}

/// a sentence with its pinyin over each hanzi (the prototype's ruby), the syllables in their tone colours
class Ruby extends StatelessWidget {
  final String zh, py;
  final double size;
  const Ruby({super.key, required this.zh, required this.py, this.size = 28});
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final syl = hanSyls(zh, py);
    final ch = zh.runes.map(String.fromCharCode).toList();
    if (syl == null) {
      return Column(
        children: [
          if (py.isNotEmpty)
            Text(
              py,
              textAlign: TextAlign.center,
              style: F.s(13, w: FontWeight.w600, c: p.soft),
            ),
          Text(
            zh,
            textAlign: TextAlign.center,
            locale: const Locale('zh', 'CN'),
            style: F.s(size, family: F.hz, w: FontWeight.w500, c: p.fg, h: 1.3),
          ),
        ],
      );
    }
    // audit 14 Dec: pinyin never below 13 (at size 20–22 it was 9–10 dp, too small to read)
    final pys = math.max(13.0, size * .45);
    final scaler = MediaQuery.textScalerOf(context);
    TextStyle top(String s) => F.s(pys, w: FontWeight.w600, c: p.t(tone(s)), h: 1.2);
    // a cell is as wide as its syllable needs, with air on both sides: two syllables never run into one
    var k = 0;
    final cells = <(String, String?, double)>[
      for (final c in ch)
        if (isHan(c))
          () {
            final s = k < syl.length ? syl[k] : '';
            k++;
            final tp = TextPainter(text: TextSpan(text: s, style: top(s)), textDirection: TextDirection.ltr, textScaler: scaler)..layout();
            return (c, s, math.max(scaler.scale(size) * 1.12, tp.width + 7));
          }()
        else
          (c, null, scaler.scale(size) * (RegExp(r'[，。！？；：、]').hasMatch(c) ? .8 : .6)),
    ];
    return LayoutBuilder(
      builder: (_, bc) {
        // the lines about as long as each other: no last character alone on a line
        List<List<(String, String?, double)>> cut(double most) {
          final out = <List<(String, String?, double)>>[[]];
          var w = 0.0;
          for (final x in cells) {
            // (a mark stays with the character before it)
            if (x.$2 != null && w + x.$3 > most && out.last.isNotEmpty) {
              out.add([]);
              w = 0;
            }
            out.last.add(x);
            w += x.$3;
          }
          return out;
        }

        final room = bc.maxWidth.isFinite ? bc.maxWidth - scaler.scale(size) * .8 : double.infinity;
        var lines = cut(room);
        if (lines.length > 1 && room.isFinite) {
          for (var w = room; w > room * .5; w -= 6) {
            final x = cut(w);
            if (x.length > lines.length) break;
            lines = x;
          }
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (j, l) in lines.indexed) ...[
              if (j > 0) const SizedBox(height: 6),
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final (c, s, w) in l)
                    SizedBox(
                      width: w,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (s != null) Text(s, maxLines: 1, softWrap: false, style: top(s)),
                          Text(
                            c,
                            locale: const Locale('zh', 'CN'),
                            style: F.s(size, family: F.hz, w: FontWeight.w500, c: s == null ? p.soft : p.fg, h: 1.2),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}

/// v14 · hidup: a ring that sweeps to [value] (0–1) when it appears and from the old value to a new one after;
/// [child] in its middle
class ResultRing extends StatelessWidget {
  final double value, size, stroke;
  final Color color;
  final Color? track;
  final Widget? child;
  const ResultRing({
    super.key,
    required this.value,
    required this.color,
    this.track,
    this.size = 128,
    this.stroke = 10,
    this.child,
  });
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
        duration: motion(context, MD.ceremony),
        curve: Curves.easeOutCubic,
        builder: (c, v, ch) => CustomPaint(
          painter: _RingP(v, color, track ?? p.fgA(.10), stroke),
          child: Center(child: ch),
        ),
        child: child,
      ),
    );
  }
}

class _RingP extends CustomPainter {
  final double v, stroke;
  final Color c, track;
  _RingP(this.v, this.c, this.track, this.stroke);
  @override
  void paint(Canvas cv, Size s) {
    final r = Rect.fromLTWH(stroke / 2, stroke / 2, s.width - stroke, s.height - stroke);
    cv.drawArc(
      r,
      0,
      6.2832,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = track,
    );
    if (v <= 0) return;
    cv.drawArc(
      r,
      -1.5708,
      6.2832 * v,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = c,
    );
    // the head of the sweep: a small light dot
    final a = -1.5708 + 6.2832 * v;
    final o = r.center + Offset(r.width / 2 * math.cos(a), r.height / 2 * math.sin(a));
    cv.drawCircle(o, stroke * .26, Paint()..color = Colors.white.withValues(alpha: .85));
  }

  @override
  bool shouldRepaint(_RingP o) => o.v != v || o.c != c || o.track != track;
}

/// v14 · hidup: a seal stamped onto the page after [delay]: it comes down large and lands with a small bounce and a
/// tap of the phone (light motion: it is simply there)
class Stamp extends StatefulWidget {
  final Widget child;
  final Duration delay;
  const Stamp({super.key, required this.child, this.delay = const Duration(milliseconds: 650)});
  @override
  State<Stamp> createState() => _StampState();
}

class _StampState extends State<Stamp> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController.unbounded(vsync: this);
  Timer? _t;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (calmOf(context)) {
        _c.value = 1;
        return;
      }
      _t = Timer(widget.delay, () {
        if (!mounted) return;
        springTo(_c, 1, Spr.bounce);
        _t = Timer(const Duration(milliseconds: 160), () {
          if (mounted) Hx.seal();
        });
      });
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    child: widget.child,
    builder: (c, child) {
      final v = _c.value;
      if (v <= 0.001) return Opacity(opacity: 0, child: child);
      return Opacity(
        opacity: v.clamp(0.0, 1.0),
        child: Transform.rotate(
          angle: -.12 + .04 * v,
          child: Transform.scale(scale: 1.7 - .7 * v, child: child),
        ),
      );
    },
  );
}

/// the red seal of a good round (好), in brush
class GoodSeal extends StatelessWidget {
  final String ch;
  final double size;
  const GoodSeal({super.key, this.ch = '好', this.size = 52});
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: const Color(0xFFB4321F),
      borderRadius: BorderRadius.circular(size * .2),
    ),
    child: Text(
      ch,
      textScaler: TextScaler.noScaling,
      style: F.s(size * .6, family: F.brush, c: const Color(0xFFFFF3E6), h: 1),
    ),
  );
}

/// v14 · hidup: a chart that draws itself (a line with its area, or bars), the newest point marked and pulsing once
/// when the drawing ends; a finger on it reads any point (a guide line and its value); an optional pass line and a
/// dashed projection after the last point
class TrendChart extends StatefulWidget {
  final List<double> values;
  final List<String> labels;
  final Color color;
  final bool bars;
  final double? pass, maxY;
  final String? passLabel;
  final List<double> proj;
  final double height;
  final String Function(double) fmt;
  final String semantics;
  const TrendChart({
    super.key,
    required this.values,
    required this.labels,
    required this.color,
    required this.fmt,
    required this.semantics,
    this.bars = false,
    this.pass,
    this.passLabel,
    this.maxY,
    this.proj = const [],
    this.height = 150,
  });
  @override
  State<TrendChart> createState() => _TrendChartState();
}

class _TrendChartState extends State<TrendChart> {
  int? _sel;

  int _at(double x, double w) {
    final n = widget.values.length + widget.proj.length;
    if (n <= 1) return 0;
    final i = widget.bars ? (x / w * n).floor() : (x / w * (n - 1)).round();
    return i.clamp(0, widget.values.length - 1);
  }

  void _pick(double x, double w) {
    final i = _at(x, w);
    if (i != _sel) {
      Hx.tick();
      setState(() => _sel = i);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    return Semantics(
      label: widget.semantics,
      child: LayoutBuilder(
        builder: (c, bc) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (d) => _pick(d.localPosition.dx, bc.maxWidth),
          onHorizontalDragUpdate: (d) => _pick(d.localPosition.dx, bc.maxWidth),
          child: SizedBox(
            height: widget.height,
            width: bc.maxWidth,
            child: TweenAnimationBuilder<double>(
              key: ValueKey(widget.values.join(',')),
              tween: Tween(begin: 0, end: 1),
              duration: motion(context, MD.ceremony),
              curve: Curves.easeOutCubic,
              builder: (c, k, _) => CustomPaint(
                painter: _TrendP(
                  v: widget.values,
                  labels: widget.labels,
                  proj: widget.proj,
                  k: k,
                  c: widget.color,
                  p: p,
                  bars: widget.bars,
                  pass: widget.pass,
                  passLabel: widget.passLabel,
                  maxY: widget.maxY,
                  sel: _sel ?? widget.values.length - 1,
                  fmt: widget.fmt,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TrendP extends CustomPainter {
  final List<double> v, proj;
  final List<String> labels;
  final double k;
  final Color c;
  final Pal p;
  final bool bars;
  final double? pass, maxY;
  final String? passLabel;
  final int sel;
  final String Function(double) fmt;
  _TrendP({
    required this.v,
    required this.labels,
    required this.proj,
    required this.k,
    required this.c,
    required this.p,
    required this.bars,
    required this.pass,
    required this.passLabel,
    required this.maxY,
    required this.sel,
    required this.fmt,
  });

  void _text(Canvas cv, String s, Offset at, TextStyle st, {TextAlign align = TextAlign.center}) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: st),
      textDirection: TextDirection.ltr,
      textAlign: align,
    )..layout();
    final dx = align == TextAlign.center ? tp.width / 2 : (align == TextAlign.right ? tp.width : 0.0);
    tp.paint(cv, at - Offset(dx, tp.height));
  }

  /// the dates under the chart: never past its edges, and one that would touch the last date stays out
  void _dates(Canvas cv, Size s, double Function(int) x, int n) {
    final st = F.s(10.5, c: p.mute, feat: F.tab);
    final step = math.max(1, (labels.length / 5).ceil());
    final last = math.min(v.length, labels.length) - 1;
    final put = <(double, TextPainter)>[];
    for (var i = last; i >= 0; i--) {
      if (i >= n || (i % step != 0 && i != last)) continue;
      final tp = TextPainter(text: TextSpan(text: labels[i], style: st), textDirection: TextDirection.ltr)..layout();
      final at = (x(i) - tp.width / 2).clamp(0.0, math.max(0.0, s.width - tp.width)).toDouble();
      if (put.isNotEmpty && at + tp.width + 8 > put.last.$1) continue;
      put.add((at, tp));
    }
    for (final (at, tp) in put) {
      tp.paint(cv, Offset(at, s.height - 2 - tp.height));
    }
  }

  @override
  void paint(Canvas cv, Size s) {
    if (v.isEmpty) return;
    const top = 26.0, bottom = 20.0;
    final h = s.height - top - bottom;
    final all = [...v, ...proj];
    var hi = maxY ?? all.fold<double>(1, math.max) * 1.15;
    if (pass != null) hi = math.max(hi, pass! * 1.1);
    final n = all.length;
    double x(int i) => bars ? (i + .5) * s.width / n : (n == 1 ? s.width / 2 : i * s.width / (n - 1));
    double y(double val) => top + h * (1 - (val / hi).clamp(0.0, 1.0));
    final grid = Paint()
      ..color = p.line
      ..strokeWidth = 1;
    for (var g = 0; g <= 2; g++) {
      final gy = top + h * g / 2;
      cv.drawLine(Offset(0, gy), Offset(s.width, gy), grid);
    }
    // the pass line, dashed, with its name
    if (pass != null) {
      final py = y(pass!);
      final dp = Paint()
        ..color = p.soft.withValues(alpha: .7)
        ..strokeWidth = 1.2;
      for (var dx = 0.0; dx < s.width; dx += 8) {
        cv.drawLine(Offset(dx, py), Offset(math.min(s.width, dx + 4), py), dp);
      }
      if (passLabel != null) {
        // on the side of the line the last point is not on, so the two never cover each other
        final under = !bars && v.last >= pass!;
        _text(cv, passLabel!, Offset(s.width, under ? py + 16 : py - 3), F.s(10.5, c: p.soft), align: TextAlign.right);
      }
    }
    _dates(cv, s, x, n);
    if (bars) {
      final bw = math.min(18.0, s.width / n * .56);
      for (var i = 0; i < v.length; i++) {
        final f = ((k * (v.length + 2)) - i).clamp(0.0, 1.0);
        final bh = h * (v[i] / hi).clamp(0.0, 1.0) * Curves.easeOutBack.transform(f).clamp(0.0, 1.2);
        final r = RRect.fromRectAndRadius(
          Rect.fromLTWH(x(i) - bw / 2, top + h - bh, bw, math.max(bh, v[i] > 0 ? 3 : 0)),
          const Radius.circular(5),
        );
        cv.drawRRect(r, Paint()..color = i == sel ? c : c.withValues(alpha: .38));
      }
    } else {
      // the line drawn so far, its area under it
      final shown = math.max(1, (v.length - 1) * k + 1);
      final path = Path()..moveTo(x(0), y(v[0]));
      var endX = x(0);
      for (var i = 1; i < v.length; i++) {
        final f = (shown - i).clamp(0.0, 1.0);
        if (f <= 0) break;
        final px = x(i - 1) + (x(i) - x(i - 1)) * f, py = y(v[i - 1]) + (y(v[i]) - y(v[i - 1])) * f;
        path.lineTo(px, py);
        endX = px;
      }
      final area = Path.from(path)
        ..lineTo(endX, top + h)
        ..lineTo(x(0), top + h)
        ..close();
      cv.drawPath(
        area,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [c.withValues(alpha: .28), c.withValues(alpha: 0)],
          ).createShader(Rect.fromLTWH(0, top, s.width, h)),
      );
      cv.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = c,
      );
      // the projection, dashed, once the line has arrived
      if (proj.isNotEmpty && k >= .98) {
        final dp = Paint()
          ..color = c.withValues(alpha: .6)
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round;
        var a = Offset(x(v.length - 1), y(v.last));
        for (var j = 0; j < proj.length; j++) {
          final b = Offset(x(v.length + j), y(proj[j]));
          final d = b - a;
          final len = d.distance;
          for (var t = 0.0; t < len; t += 7) {
            cv.drawLine(a + d * (t / len), a + d * (math.min(len, t + 3.5) / len), dp);
          }
          a = b;
        }
      }
      for (var i = 0; i < v.length && i < shown.ceil(); i++) {
        cv.drawCircle(Offset(x(i), y(v[i])), i == sel ? 4.5 : 2.4, Paint()..color = c);
        if (i == sel) cv.drawCircle(Offset(x(i), y(v[i])), 2, Paint()..color = p.cardC);
      }
      // the newest point pulses once as the drawing ends
      if (k > .7 && k < 1) {
        final f = (k - .7) / .3;
        cv.drawCircle(
          Offset(x(v.length - 1), y(v.last)),
          5 + 14 * f,
          Paint()..color = c.withValues(alpha: .35 * (1 - f)),
        );
      }
    }
    // the chosen point: a guide line and its value over it
    if (sel >= 0 && sel < v.length && k >= .98) {
      final sx = x(sel), sy = bars ? top + h * (1 - (v[sel] / hi).clamp(0.0, 1.0)) : y(v[sel]);
      cv.drawLine(
        Offset(sx, top - 4),
        Offset(sx, top + h),
        Paint()
          ..color = p.fg.withValues(alpha: .12)
          ..strokeWidth = 1,
      );
      final lbl = fmt(v[sel]);
      final st = F.s(12, w: FontWeight.w700, c: p.fg, feat: F.tab);
      final tp = TextPainter(
        text: TextSpan(text: lbl, style: st),
        textDirection: TextDirection.ltr,
      )..layout();
      final bx = (sx - tp.width / 2 - 7).clamp(0.0, s.width - tp.width - 14);
      final by = math.max(0.0, sy - tp.height - 16);
      cv.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(bx, by, tp.width + 14, tp.height + 6), const Radius.circular(8)),
        Paint()..color = p.cardC,
      );
      cv.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(bx, by, tp.width + 14, tp.height + 6), const Radius.circular(8)),
        Paint()
          ..style = PaintingStyle.stroke
          ..color = p.line,
      );
      tp.paint(cv, Offset(bx + 7, by + 3));
    }
  }

  @override
  bool shouldRepaint(_TrendP o) => o.k != k || o.sel != sel || o.v != v || o.c != c || o.p != p;
}

/// v14 · hidup: a number that counts up when it appears and from the old value to a new one after ([show] draws the
/// number as it runs)
class Count extends StatelessWidget {
  final int value;
  final Widget Function(int v) show;
  final int ms;
  const Count(this.value, {super.key, required this.show, this.ms = 750});
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: value.toDouble()),
    duration: motion(context, ms),
    curve: Curves.easeOutCubic,
    builder: (c, v, _) => show(v.round()),
  );
}
