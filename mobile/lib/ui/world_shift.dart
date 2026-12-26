/// v14: going between the two worlds (HSK: the path of cultivation, mountains; BCT: the path of trade, the city) is
/// one full-screen moment. A wall of mist sweeps across from the side of the switch, a large brush sign (修 for the
/// cultivator's path, 商 for trade) shows in it, the world changes behind the mist, and the mist clears to the other
/// side while the new skyline rises (the mountains sink, the city comes up, or the other way round).
/// About 1 s, transform/opacity only; light motion: the world just changes.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/haptics.dart';
import 'flat.dart' show groundWave;
import 'flat_pal.dart' show cream;
import 'flat_shapes.g.dart' show FI;
import 'glass.dart';
import 'motion.dart';
import 'theme.dart';

class WorldShift {
  /// 0 → 1 the mist covers the screen, the world changes, 1 → 2 it clears
  static final cover = SpringValue(0);
  static bool toBct = true;
  static bool get busy => cover.moving || (cover.value > 0 && cover.value < 2);

  static void go(BuildContext context, bool bct) {
    if (bct == app.bctMode || busy) return;
    Hx.tick();
    if (calmOf(context)) {
      app.setStudy(bct ? 'bct' : 'hsk');
      return;
    }
    toBct = bct;
    cover.jump(0);
    cover.to(
      1,
      const Spr(.46, 1),
      eps: .004,
      done: () {
        app.setStudy(bct ? 'bct' : 'hsk');
        Hx.snap();
        cover.to(2, const Spr(.6, 1), eps: .004, done: () => cover.jump(0));
      },
    );
  }
}

/// the other world's ground comes over everything as one flat wave, and goes on
class WorldShiftLayer extends StatelessWidget {
  const WorldShiftLayer({super.key});
  @override
  Widget build(BuildContext context) {
    final p = Th.themeOf(context).p;
    return IgnorePointer(
      ignoring: true,
      child: ValueListenableBuilder<double>(
        valueListenable: WorldShift.cover,
        builder: (c, v, _) {
          if (v <= .001 || v >= 1.999) return const SizedBox.shrink();
          return CustomPaint(size: Size.infinite, painter: _GroundWall(v, WorldShift.toBct, p));
        },
      ),
    );
  }
}

class _GroundWall extends CustomPainter {
  final double v;
  final bool toBct;
  final Pal p;
  _GroundWall(this.v, this.toBct, this.p);

  @override
  void paint(Canvas c, Size size) {
    final w = size.width, h = size.height;
    // from under the screen to over it; at v = 1 it covers everything
    final top = v <= 1 ? lerpD(h + 30, -34, v) : -34.0, foot = v <= 1 ? h + 30 : lerpD(h + 30, -40, v - 1);
    final k = w / 360;
    final path = groundWave(top, w, math.max(top, foot));
    if (v > 1) {
      // its lower edge is a wave too
      path.reset();
      path
        ..moveTo(-2, -40)
        ..lineTo(w + 2, -40)
        ..lineTo(w + 2, foot - 6)
        ..cubicTo(290 * k, foot + 14, 230 * k, foot + 16, 170 * k, foot + 4)
        ..cubicTo(110 * k, foot - 8, 50 * k, foot - 14, -2, foot + 4)
        ..close();
    }
    c.drawPath(path, Paint()..color = p.groundOf(toBct));
    // the sign of the world we are going to
    final g = 1 - ((v - 1).abs() / .42).clamp(0.0, 1.0);
    if (g <= 0) return;
    final sz = 84.0 * (.92 + .08 * g);
    c
      ..save()
      ..translate(w / 2 - sz / 2, h * .44 - sz / 2)
      ..scale(sz / 24);
    (toBct ? FI.coin : FI.peak).paint(c, [cream.withValues(alpha: g), cream.withValues(alpha: .55 * g), p.groundOf(toBct)]);
    c.restore();
    final sub = TextPainter(
      text: TextSpan(text: toBct ? app.t.worldBct : app.t.worldHsk, style: F.s(17, w: FontWeight.w700, c: cream.withValues(alpha: g))),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout(maxWidth: w - 48);
    sub.paint(c, Offset((w - sub.width) / 2, h * .44 + 58));
    sub.dispose();
  }

  @override
  bool shouldRepaint(_GroundWall o) => o.v != v || o.p != p || o.toBct != toBct;
}
