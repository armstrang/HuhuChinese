/// A tone as one stroke of ink: high or low, flat, rising, dipping or falling. It draws itself while the syllable is
/// heard.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'glass.dart' show Th;

/// the voice's height at [u] of the syllable, 0 = the top of the voice, 1 = its bottom (55 · 35 · 214 · 51)
double toneAt(int tone, double u) {
  final pts = switch (tone) {
    1 => const [.13, .13, .13, .13, .13],
    2 => const [.62, .60, .48, .28, .06],
    3 => const [.60, .82, .94, .84, .46],
    _ => const [.05, .16, .42, .72, .95],
  };
  final x = u.clamp(0.0, 1.0) * (pts.length - 1);
  final i = math.min(x.floor(), pts.length - 2);
  final f = x - i;
  // Catmull-Rom through the points, so the stroke has no corners
  double at(int k) => pts[k.clamp(0, pts.length - 1)];
  final a = at(i - 1), b = at(i), c = at(i + 1), d = at(i + 2);
  return .5 * (2 * b + (c - a) * f + (2 * a - 5 * b + 4 * c - d) * f * f + (3 * b - a - 3 * c + d) * f * f * f);
}

/// the picture of a tone: [ink] 0..1 of it drawn, the rest as a pale track
class ToneLine extends StatelessWidget {
  final int tone;
  final double ink;
  final Color color;

  /// the four pale lines of the voice's range
  final bool staff;
  final double width;

  /// a dot where the voice is
  final bool dot;
  const ToneLine({super.key, required this.tone, this.ink = 1, required this.color, this.staff = false, this.width = 7, this.dot = false});
  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _ToneP(tone, ink, color, Th.pal(context).fg.withValues(alpha: .10), staff, width, dot),
    size: Size.infinite,
  );
}

class _ToneP extends CustomPainter {
  final int tone;
  final double ink, w;
  final Color color, pale;
  final bool staff, dot;
  _ToneP(this.tone, this.ink, this.color, this.pale, this.staff, this.w, this.dot);

  @override
  void paint(Canvas c, Size s) {
    final pad = w * 1.4;
    if (tone == 5) return _light(c, s, pad);
    Offset at(double u) => Offset(pad + u * (s.width - pad * 2), pad + toneAt(tone, u) * (s.height - pad * 2));
    if (staff) {
      final l = Paint()
        ..color = pale
        ..strokeWidth = 1;
      for (var i = 0; i < 5; i++) {
        final y = pad + i / 4 * (s.height - pad * 2);
        c.drawLine(Offset(0, y), Offset(s.width, y), l);
      }
    }
    // the brush: pressed at the start, thinner where the voice hurries
    double half(double u) {
      final slope = (toneAt(tone, math.min(1, u + .04)) - toneAt(tone, math.max(0, u - .04))).abs();
      final press = u < .1 ? .72 + u * 3.4 : 1.06 - (u - .1) * .28;
      return w / 2 * press * (1 - slope * .9).clamp(.62, 1.0);
    }

    void stroke(double to, Color col, double k) {
      if (to <= 0) return;
      const n = 48;
      final up = <Offset>[], down = <Offset>[];
      for (var i = 0; i <= n; i++) {
        final u = to * i / n;
        final a = at(math.max(0, u - .01)), b = at(math.min(1, u + .01));
        final d = (b - a) / math.max((b - a).distance, .001);
        final q = Offset(-d.dy, d.dx) * half(u) * k;
        up.add(at(u) + q);
        down.add(at(u) - q);
      }
      final p = Path()..addPolygon([...up, ...down.reversed], true);
      final paint = Paint()..color = col;
      c.drawPath(p, paint);
      c.drawCircle(at(0), half(0) * k, paint);
      c.drawCircle(at(to), half(to) * k, paint);
    }

    if (ink < 1) stroke(1, pale, 1);
    stroke(ink.clamp(0.0, 1.0), color, 1);
    if (dot && ink < 1) {
      final o = at(ink);
      c.drawCircle(o, w * 1.9, Paint()..color = color.withValues(alpha: .20));
      c.drawCircle(o, w * 1.05, Paint()..color = color);
      c.drawCircle(o, w * .42, Paint()..color = Colors.white);
    }
  }

  /// a neutral tone lives on the one before it: māma = the flat line of tone 1, then a short light touch lower down
  void _light(Canvas c, Size s, double pad) {
    if (staff) {
      final l = Paint()
        ..color = pale
        ..strokeWidth = 1;
      for (var i = 0; i < 5; i++) {
        final y = pad + i / 4 * (s.height - pad * 2);
        c.drawLine(Offset(0, y), Offset(s.width, y), l);
      }
    }
    Offset at(double u, double v) => Offset(pad + u * (s.width - pad * 2), pad + v * (s.height - pad * 2));
    void line(double a, double b, double v, double to, Color col, double k) {
      if (to <= 0) return;
      c.drawLine(at(a, v), at(a + (b - a) * to, v), Paint()
        ..color = col
        ..strokeWidth = w * k
        ..strokeCap = StrokeCap.round);
    }

    if (ink < 1) {
      line(0, .62, .13, 1, pale, 1);
      line(.80, .92, .52, 1, pale, 1);
    }
    line(0, .62, .13, (ink / .7).clamp(0.0, 1.0), color.withValues(alpha: color.a * .35), 1);
    line(.80, .92, .52, ((ink - .7) / .3).clamp(0.0, 1.0), color, 1);
  }

  @override
  bool shouldRepaint(_ToneP o) => o.tone != tone || o.ink != ink || o.color != color || o.staff != staff || o.pale != pale || o.dot != dot;
}
