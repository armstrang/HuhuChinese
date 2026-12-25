/// v14 Soul Sea (prototype "Kabut Hidup"): one dial. The word orb in the middle with the realm written in brush at its
/// heart, a thin ring of the five elements round it (each a badge with its value under it, the arc between two badges
/// filling with its value), a gold notch at the top. The chosen element turns to the notch: drag the ring or tap a
/// badge; the words that feed it light up in its colour. Under the dial the element's panel (swipe for the next one);
/// further down "Perjalananmu": three numbers, the practice of the last days, the mastery of the realm's level.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/haptics.dart';
import '../data/words.dart';
import '../engine/learn.dart';
import '../i18n/l10.dart';
import 'flight.dart';
import 'glass.dart';
import 'icons.dart';
import 'kit.dart';
import 'motion.dart';
import 'orb.dart';
import 'soul.dart' show elWheel, elColor, atz, weakStrongWheel;
import 'stage.dart';
import 'theme.dart';

/// which words feed an element (the dial's focus; an honest proxy of what each value is made of)
bool elFeeds(Word d, String el, {required int level, required double rec, required double sol}) => switch (el) {
  'earth' => d.l == level,
  'water' => rec >= .7,
  'wood' => sol >= .45,
  'fire' => sol < .45 && rec >= .5,
  _ => rec >= .85 && sol >= .3,
};

class SoulDial extends StatefulWidget {
  final Json s;
  final int realm, stage;
  final ValueChanged<int> onPick;
  final int sel;
  final void Function(Word? w)? onWord;
  const SoulDial({
    super.key,
    required this.s,
    required this.realm,
    required this.stage,
    required this.sel,
    required this.onPick,
    this.onWord,
  });
  @override
  State<SoulDial> createState() => _SoulDialState();
}

class _SoulDialState extends State<SoulDial> with SingleTickerProviderStateMixin {
  // the ring's turn, in fifths of a circle (the chosen element at the top: -sel)
  late final AnimationController _a = AnimationController.unbounded(vsync: this, value: -widget.sel.toDouble());
  double _drag0 = 0;

  @override
  void didUpdateWidget(SoulDial o) {
    super.didUpdateWidget(o);
    if (o.sel != widget.sel) _turnTo(widget.sel);
  }

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  /// the shortest way round to [i]
  void _turnTo(int i) {
    final cur = _a.value;
    var target = -i.toDouble();
    while (target - cur > 2.5) {
      target -= 5;
    }
    while (target - cur < -2.5) {
      target += 5;
    }
    springTo(_a, target, Spr.lens, calm: calmOf(context));
  }

  int _nearest(double v) => ((-v).round() % 5 + 5) % 5;

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final s = widget.s;
    final (lo, hi) = weakStrongWheel(s);
    final L = (s['L'] as num?)?.toInt() ?? app.level;
    final focus = elWheel[widget.sel].$1;
    return LayoutBuilder(
      builder: (c, bc) {
        final w = math.min(bc.maxWidth, 360.0);
        final rr = w * .4; // the ring's radius
        return Center(
          child: SizedBox(
            width: w,
            height: w + 22,
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onPanStart: (d) => _drag0 = _a.value,
              onPanUpdate: (d) {
                // turn with the finger along the ring (tangential part of the move)
                final cpt = Offset(w / 2, w / 2);
                final r = d.localPosition - cpt;
                final tang = Offset(-r.dy, r.dx) / math.max(1, r.distance);
                final along = d.delta.dx * tang.dx + d.delta.dy * tang.dy;
                _a.value += along / (2 * math.pi * rr) * 5;
              },
              onPanEnd: (d) {
                final i = _nearest(_a.value);
                if (i != widget.sel) {
                  Hx.tick();
                  widget.onPick(i);
                } else {
                  _turnTo(i);
                }
                if (_drag0 == _a.value) _turnTo(i);
              },
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // the halo behind the orb
                  Positioned(
                    left: w * .17,
                    top: w * .17,
                    width: w * .66,
                    height: w * .66,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              p.sky.halo.withValues(alpha: .75),
                              p.sky.halo.withValues(alpha: .25),
                              p.sky.halo.withValues(alpha: 0),
                            ],
                            stops: const [0, .6, 1],
                          ),
                        ),
                      ),
                    ),
                  ),
                  // the orb (it keeps its own drags: trackball and tap)
                  Positioned(
                    left: w * .16,
                    top: w * .16,
                    width: w * .68,
                    height: w * .68,
                    child: ValueListenableBuilder<double?>(
                      valueListenable: Flight.t,
                      builder: (c, v, child) => Opacity(opacity: Flight.arriveOf(v), child: child),
                      child: NoPager(
                        key: Flight.soulOrb,
                        child: WordOrb(
                          count: 320,
                          home: false,
                          realm: widget.realm,
                          stage: widget.stage,
                          core: widget.realm >= 0 && widget.realm < app.rn.length ? app.rn[widget.realm] : null,
                          labels: true,
                          focus: focus,
                          feeds: (d, el) {
                            final e = app.lm.mem[d.id];
                            if (e == null) return false;
                            final now = app.lm.now();
                            final rec = app.lm.rEff(d.id, e, now);
                            final sol = math.min(1.0, math.log(1 + e.w[1]) / math.log(121));
                            return elFeeds(d, el, level: L, rec: rec, sol: sol);
                          },
                          onPick: (wd, _) => widget.onWord?.call(wd),
                        ),
                      ),
                    ),
                  ),
                  // the ring and its badges, turning together
                  Positioned(
                    left: 0,
                    top: 0,
                    width: w,
                    height: w,
                    child: AnimatedBuilder(
                      animation: _a,
                      builder: (c, _) {
                        final turn = _a.value;
                        return Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Positioned.fill(
                              child: IgnorePointer(
                                child: CustomPaint(painter: _RingPainter(s, p, turn, widget.sel, rr)),
                              ),
                            ),
                            for (var i = 0; i < 5; i++)
                              Builder(
                                builder: (c) {
                                  final e = elWheel[i];
                                  final a = (-90 + (i + turn) * 72) * math.pi / 180;
                                  final at = Offset(w / 2 + math.cos(a) * rr, w / 2 + math.sin(a) * rr);
                                  final v = s[e.$3] as num?;
                                  final on = i == widget.sel;
                                  final ec = elColor(p, e.$1);
                                  final strong = e.$3 == hi, weak = e.$3 == lo;
                                  return Positioned(
                                    left: at.dx - 23,
                                    top: at.dy - 23,
                                    child: Press(
                                      onTap: () {
                                        if (i != widget.sel) widget.onPick(i);
                                      },
                                      scale: .9,
                                      label: '${L10.text(t.attrN[e.$3])} ${v ?? '–'}',
                                      selected: on,
                                      child: AnimatedScale(
                                        scale: on ? 1.2 : 1,
                                        duration: motion(context, MD.slow),
                                        curve: const Cubic(.3, 1.7, .5, 1),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Container(
                                              width: 46,
                                              height: 46,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: strong ? ec : p.cardC,
                                                border: weak ? null : Border.all(color: ec, width: 1.6),
                                                boxShadow: on
                                                    ? sh([
                                                        BoxShadow(
                                                          color: ec.withValues(alpha: .45),
                                                          blurRadius: 16,
                                                          spreadRadius: 1,
                                                        ),
                                                      ])
                                                    : null,
                                              ),
                                              foregroundDecoration: weak
                                                  ? ShapeDecoration(
                                                      shape: CircleBorder(side: BorderSide(color: ec, width: 2)),
                                                    )
                                                  : null,
                                              alignment: Alignment.center,
                                              child: Text(
                                                e.$2,
                                                textScaler: TextScaler.noScaling,
                                                style: F.s(
                                                  19,
                                                  family: F.hz,
                                                  w: FontWeight.w700,
                                                  c: strong ? Pal.on(ec) : ec,
                                                  h: 1,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            // the value pills, under their badges (they turn with them, never upside down)
                            for (var i = 0; i < 5; i++)
                              Builder(
                                builder: (c) {
                                  final e = elWheel[i];
                                  final a = (-90 + (i + turn) * 72) * math.pi / 180;
                                  final at = Offset(w / 2 + math.cos(a) * rr, w / 2 + math.sin(a) * rr);
                                  final v = s[e.$3] as num?;
                                  return Positioned(
                                    left: at.dx - 60,
                                    width: 120,
                                    top: at.dy + 27,
                                    child: IgnorePointer(
                                      child: Center(
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: p.cardC.withValues(alpha: .82),
                                            borderRadius: BorderRadius.circular(999),
                                            border: Border.all(color: p.line),
                                          ),
                                          child: Text(
                                            '${L10.text(t.attrN[e.$3])} ${v ?? '–'}',
                                            maxLines: 1,
                                            textScaler: TextScaler.noScaling,
                                            style: F.s(11.5, w: FontWeight.w600, c: p.fg, feat: F.tab),
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                  // the gold notch at the top
                  Positioned(
                    left: w / 2 - 6,
                    top: w / 2 - rr - 40,
                    child: IgnorePointer(
                      child: Transform.rotate(
                        angle: math.pi / 4,
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: p.sky.goldBar,
                            borderRadius: BorderRadius.circular(2),
                            boxShadow: sh([BoxShadow(color: p.sky.goldBar.withValues(alpha: .7), blurRadius: 10)]),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// the ring: a thin track, each element's arc running clockwise from its badge to the next one, filled by its value;
/// the chosen one thicker with a glow, the others quieter
class _RingPainter extends CustomPainter {
  final Json s;
  final Pal p;
  final double turn;
  final int sel;
  final double r;
  _RingPainter(this.s, this.p, this.turn, this.sel, this.r);

  @override
  void paint(Canvas c, Size size) {
    final cp = size.center(Offset.zero);
    final rect = Rect.fromCircle(center: cp, radius: r);
    final gap = r <= 0 ? 0.0 : math.asin((30 / r).clamp(-1.0, 1.0)); // room for the badges
    final span = 2 * math.pi / 5 - 2 * gap;
    for (var i = 0; i < 5; i++) {
      final e = elWheel[i];
      final ec = elColor(p, e.$1);
      final a0 = (-90 + (i + turn) * 72) * math.pi / 180 + gap;
      final v = ((s[e.$3] as num?) ?? 0).toDouble().clamp(0, 100) / 100;
      final on = i == sel;
      c.drawArc(
        rect,
        a0,
        span,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 11
          ..strokeCap = StrokeCap.round
          ..color = p.fg.withValues(alpha: .1),
      );
      if (v <= 0) continue;
      final sw = span * math.max(.04, v);
      c.drawArc(
        rect,
        a0,
        sw,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 22
          ..strokeCap = StrokeCap.round
          ..color = ec.withValues(alpha: on ? .3 : .08)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );
      c.drawArc(
        rect,
        a0,
        sw,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = on ? 15 : 11
          ..strokeCap = StrokeCap.round
          ..color = ec.withValues(alpha: on ? 1 : .55),
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter o) => o.turn != turn || o.sel != sel || o.p != p || o.r != r || o.s != s;
}

/// the chosen element: its seal, name and value, what it is, a bar, what strengthens it and a button that starts that;
/// swipe sideways for the next element
class ElPanel extends StatelessWidget {
  final Json s;
  final int sel;
  final ValueChanged<int> onPick;
  const ElPanel({super.key, required this.s, required this.sel, required this.onPick});

  void _go(String a) {
    switch (a) {
      case 'insight':
        app.go('quiz');
      case 'dao' || 'sense':
        app.go('card');
      case 'cult':
        app.startSession(false, quick: true);
      default:
        app.startSession(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final t = app.t;
    final (lo, hi) = weakStrongWheel(s);
    final e = elWheel[sel];
    final a = e.$3;
    final ec = elColor(p, e.$1);
    final v = s[a] as num?;
    final name = L10.text(t.attrN[a]);
    final tag = a == lo ? t.elWeakTag : (a == hi ? t.elStrongTag : null);
    return GestureDetector(
      onHorizontalDragEnd: (d) {
        final vx = d.velocity.pixelsPerSecond.dx;
        if (vx.abs() < 200) return;
        Hx.tick();
        onPick(((sel + (vx < 0 ? 1 : -1)) % 5 + 5) % 5);
      },
      child: Paper(
        radius: 24,
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
        child: AnimatedSwitcher(
          duration: throughIn(context),
          reverseDuration: throughOut(context),
          layoutBuilder: topStack,
          transitionBuilder: fadeThrough,
          child: Column(
            key: ValueKey(sel),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  SealTile(ch: e.$2, colors: [Color.lerp(ec, Colors.white, .15)!, ec], size: 54, ink: Pal.on(ec)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: F.s(17, w: FontWeight.w800, c: p.fg),
                        ),
                        Text(tag ?? '${atz[a]!.$1} ${atz[a]!.$2}', style: F.s(13, c: p.soft)),
                      ],
                    ),
                  ),
                  Count(
                    v?.round() ?? 0,
                    show: (n) => Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: v == null ? '–' : '$n',
                            style: F.s(34, w: FontWeight.w300, c: p.fg, ls: -1),
                          ),
                          TextSpan(
                            text: '/100',
                            style: F.s(12, c: p.soft),
                          ),
                        ],
                      ),
                      style: F.s(12, feat: F.tab),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              FillBar(value: (v ?? 0) / 100, color: ec, height: 7),
              const SizedBox(height: 14),
              // what the element means and how to strengthen it: the "?" (Josh, 22 Dec 2026: less to read here)
              GoBtn(
                label: t.elGo('', name).replaceAll(RegExp(r'\s+'), ' ').trim(),
                onTap: () => _go(a),
                wide: true,
                icon: I.chevRight,
                color: ec,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < 5; i++)
                    AnimatedContainer(
                      duration: motion(context, MD.step),
                      curve: const Cubic(.3, 1.5, .5, 1),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: i == sel ? 18 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: i == sel ? p.soft : p.sunk,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// the default element on the dial: the weakest one (or the root)
int defaultEl(Json s) {
  final (lo, _) = weakStrongWheel(s);
  final i = elWheel.indexWhere((e) => e.$3 == lo);
  return i < 0 ? 2 : i;
}
