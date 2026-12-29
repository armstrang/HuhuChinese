/// v14 Soul Sea (prototype "Kabut Hidup"): one dial. The word orb in the middle with the realm written in brush at its
/// top of the page, a thin ring of the five elements round it (each a badge with its value under it, the arc between two badges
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
import 'calm_kit.dart' show CutBar, SunBack;
import 'flat.dart';
import 'glass.dart';
import 'kit.dart';
import 'motion.dart';
import 'orb.dart';
import 'soul.dart' show elIcon, elWheel, weakStrongWheel;
import 'stage.dart';
import 'theme.dart';
import 'widgets.dart' show asDrawn;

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
  const SoulDial({
    super.key,
    required this.s,
    required this.realm,
    required this.stage,
    required this.sel,
    required this.onPick,
  });
  @override
  State<SoulDial> createState() => _SoulDialState();
}

class _SoulDialState extends State<SoulDial> with SingleTickerProviderStateMixin {
  // the ring's turn, in fifths of a circle (the chosen element at the top: -sel)
  late final AnimationController _a = AnimationController.unbounded(vsync: this, value: -widget.sel.toDouble());
  double _drag0 = 0;
  final _orb = GlobalKey<WordOrbState>();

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
    if (!cur.isFinite) {
      _a.value = -i.toDouble();
      return;
    }
    var target = -i.toDouble();
    while (target - cur > 2.5) {
      target -= 5;
    }
    while (target - cur < -2.5) {
      target += 5;
    }
    springTo(_a, target, Spr.lens, calm: calmOf(context));
  }

  int _nearest(double v) => v.isFinite ? ((-v).round() % 5 + 5) % 5 : 0;

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final s = widget.s;
    final L = (s['L'] as num?)?.toInt() ?? app.level;
    final sel = widget.sel.clamp(0, elWheel.length - 1);
    final focus = elWheel[sel].$1;
    return LayoutBuilder(
      builder: (c, bc) {
        final page = MediaQuery.sizeOf(c).height, large = MediaQuery.textScalerOf(c).scale(1) > 1.2;
        // (a short phone, or large text on one: the button under it stays in sight)
        final w = page < 600 || (large && page < 720) ? math.min(bc.maxWidth, 214.0) : math.min(math.min(bc.maxWidth, 360.0), math.max(270.0, page * .4));
        final rr = w * .4; // the ring's radius
        // the pills under two badges side by side (at the bottom of the ring) never touch: when their names are too long
        // for that, all five show the value alone (the chosen one's name stands on the ground, TalkBack reads them all)
        final pill = asDrawn(c, F.s(14, w: FontWeight.w600, feat: F.tab));
        double wideOf(String x) {
          final tp = TextPainter(text: TextSpan(text: x, style: pill), textDirection: TextDirection.ltr)..layout();
          final v = tp.width + 16;
          tp.dispose();
          return v;
        }
        final full = [for (final e in elWheel) '${L10.text(t.attrN[e.$3])} ${s[e.$3] ?? app.flat.notYet}'];
        final ws = [for (final x in full) wideOf(x)];
        final apart = [for (var i = 0; i < 5; i++) (ws[i] + ws[(i + 1) % 5]) / 2].reduce(math.max) + 6 <= 2 * rr * math.sin(math.pi / 5);
        // nor does one run past the edge of the page: at the ring's widest it moves in a little, and where that is not enough
        // (a narrow phone, long names) the values stand alone
        final sz = MediaQuery.sizeOf(c), room = (sz.width > sz.height ? bc.maxWidth : sz.width) / 2 - 4;
        final named = apart && rr * math.cos(math.pi / 10) + ws.reduce(math.max) / 2 <= room + 28;
        double inside(double x, double half) => (x - w / 2).abs() + half <= room ? x : w / 2 + (x < w / 2 ? -1 : 1) * math.max(0, room - half);
        return Center(
          child: SizedBox(
            width: w,
            height: w + 22,
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onPanStart: (d) => _drag0 = _a.value,
              onPanUpdate: (d) {
                if (rr <= 0) return;
                // turn with the finger along the ring (tangential part of the move)
                final cpt = Offset(w / 2, w / 2);
                final r = d.localPosition - cpt;
                final tang = Offset(-r.dy, r.dx) / math.max(1, r.distance);
                final along = d.delta.dx * tang.dx + d.delta.dy * tang.dy;
                final next = _a.value + along / (2 * math.pi * rr) * 5;
                if (next.isFinite) _a.value = next;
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
                  // the sun the orb stands on
                  Positioned(
                    left: w * .2,
                    top: w * .2,
                    width: w * .6,
                    height: w * .6,
                    child: IgnorePointer(child: CustomPaint(painter: SunBack(p.paper ?? p, w * .262))),
                  ),
                  // the orb (it keeps its own drags: trackball and tap)
                  Positioned(
                    left: w * .2,
                    top: w * .2,
                    width: w * .6,
                    height: w * .6,
                    child: ValueListenableBuilder<double?>(
                      valueListenable: Flight.t,
                      builder: (c, v, child) => Opacity(opacity: Flight.arriveOf(v), child: child),
                      child: NoPager(
                        key: Flight.soulOrb,
                        child: WordOrb(
                          key: _orb,
                          count: 320,
                          home: false,
                          realm: widget.realm,
                          stage: widget.stage,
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
                          onPick: (_, _) => setState(() {}),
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
                                        scale: on ? 1.14 : 1,
                                        duration: motion(context, MD.slow),
                                        curve: const Cubic(.3, 1.7, .5, 1),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Container(
                                              width: 46,
                                              height: 46,
                                              decoration: BoxDecoration(shape: BoxShape.circle, color: p.cardC),
                                              alignment: Alignment.center,
                                              child: FlatIcon(elIcon(e.$1).$1, pig: elIcon(e.$1).$2, size: 26),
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
                                    left: inside(at.dx, named ? ws[i] / 2 : wideOf(v == null ? app.flat.notYet : '$v') / 2) - 80,
                                    width: 160,
                                    top: at.dy + 27,
                                    child: IgnorePointer(
                                      child: Center(
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: p.cardC,
                                            borderRadius: BorderRadius.circular(999),
                                          ),
                                          child: Text(
                                            named ? full[i] : (v == null ? app.flat.notYet : '$v'),
                                            maxLines: 1,
                                            textScaler: TextScaler.noScaling,
                                            style: F.s(14, w: FontWeight.w600, c: p.fg, feat: F.tab),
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
                  // the tapped word, over the badges
                  if (_orb.currentState case final o? when o.tipI >= 0)
                    Positioned(
                      left: w * .2,
                      top: w * .2,
                      width: w * .6,
                      height: w * .6,
                      child: IgnorePointer(child: OrbTip(o, over: w * .2)),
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
    if (size.width <= 0 || size.height <= 0 || r <= 0) return;
    final cp = size.center(Offset.zero);
    final rect = Rect.fromCircle(center: cp, radius: r);
    final gap = math.asin((30 / r).clamp(-1.0, 1.0)); // room for the badges
    final span = 2 * math.pi / 5 - 2 * gap;
    if (span <= 0) return;
    for (var i = 0; i < 5; i++) {
      final e = elWheel[i];
      final ec = pigOf(p, elIcon(e.$1).$2).$1;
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
          ..color = Colors.white.withValues(alpha: p.dark ? .16 : .78),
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
          ..strokeWidth = on ? 14 : 11
          ..strokeCap = StrokeCap.round
          ..color = ec,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter o) => o.turn != turn || o.sel != sel || o.p != p || o.r != r || o.s != s;
}

/// the chosen element on the ground: which it is, its value and a bar, the button that strengthens it; swipe sideways
/// for the next one
class ElGround extends StatelessWidget {
  final Json s;
  final int sel;
  final ValueChanged<int> onPick;
  const ElGround({super.key, required this.s, required this.sel, required this.onPick});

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
    final p = Th.pal(context);
    final t = app.t, f = app.flat;
    final (lo, hi) = weakStrongWheel(s);
    final a = elWheel[sel].$3;
    final v = (s[a] as num?)?.round();
    final name = L10.text(t.attrN[a]);
    final small = F.s(16, w: FontWeight.w600, c: p.fg, feat: F.tab);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragEnd: (d) {
        final vx = d.velocity.pixelsPerSecond.dx;
        if (vx.abs() < 200) return;
        Hx.tick();
        onPick(((sel + (vx < 0 ? 1 : -1)) % 5 + 5) % 5);
      },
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
                Expanded(child: Text(a == lo ? f.weakest1 : (a == hi ? f.strongest1 : f.five), style: small)),
                Text(v == null ? f.notYet : f.outOf(v, 100), style: small),
              ],
            ),
            const SizedBox(height: 2),
            Text(name, style: F.s(25, w: FontWeight.w700, c: p.fg, h: 1.2, ls: -.3)),
            const SizedBox(height: 10),
            CutBar(value: (v ?? 0) / 100),
            const SizedBox(height: 16),
            // what the element means and how to strengthen it: the "?" (Josh, 22 Dec 2026: less to read here)
            GoBtn(label: t.elGo('', name).replaceAll(RegExp(r'\s+'), ' ').trim(), onTap: () => _go(a), wide: true),
          ],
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
