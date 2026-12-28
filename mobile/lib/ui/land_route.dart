/// How a page pushed over the shell opens and closes (the first lessons, a culture note, a chapter's words, a skip test):
/// as the pages of the stage do. It grows out of what was tapped and shrinks back into it; with nothing behind it, it comes
/// up like the ground, its edge a wave of land that lies flat as it lands. Transforms and a clip, over the page's own layer.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/app.dart';
import 'glass.dart';
import 'land.dart';
import 'motion.dart';

/// a critically damped spring as a curve: quick away, soft to rest, never past its mark
class SpringCurve extends Curve {
  const SpringCurve();
  static const _w = 7.2;
  @override
  double transformInternal(double t) => (1 - (1 + _w * t) * math.exp(-_w * t)) / (1 - (1 + _w) * math.exp(-_w));
}

class LandTransitions extends PageTransitionsBuilder {
  const LandTransitions();
  @override
  Duration get transitionDuration => const Duration(milliseconds: 440);
  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 300);
  @override
  Widget buildTransitions<T>(PageRoute<T> route, BuildContext context, Animation<double> a, Animation<double> over, Widget child) =>
      _LandPage(a: a, child: child);
}

class _LandPage extends StatefulWidget {
  final Animation<double> a;
  final Widget child;
  const _LandPage({required this.a, required this.child});
  @override
  State<_LandPage> createState() => _LandPageState();
}

class _LandPageState extends State<_LandPage> {
  /// what was tapped (kept for the way back)
  Rect? _from;

  @override
  void initState() {
    super.initState();
    if (!widget.a.isCompleted) _from = TapOrigin.take();
  }

  Rect? _box(Size s) {
    final r = _from, full = Offset.zero & s;
    if (r == null || r.width < 32 || r.height < 24 || !full.overlaps(r)) return null;
    return r.width * r.height > full.width * full.height * .5 ? null : r.intersect(full);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context), p = Th.themeOf(context).p;
    if (calmOf(context)) return FadeTransition(opacity: widget.a, child: widget.child);
    final from = _box(size), full = Offset.zero & size, inks = landInks(p, app.bctMode);
    return AnimatedBuilder(
      animation: widget.a,
      child: RepaintBoundary(child: widget.child),
      builder: (c, child) {
        final back = widget.a.status == AnimationStatus.reverse;
        final v = widget.a.value;
        // (leaving is quicker, and it keeps the curve's soft end at the button)
        final k = back ? 1 - const SpringCurve().transform(1 - v) : const SpringCurve().transform(v);
        // the same tree at every moment, so the page is never built again as it lands
        Path clip;
        Matrix4 move;
        var bands = const <LandBand>[];
        var alpha = 1.0;
        if (k >= 1) {
          clip = Path()..addRect(full);
          move = Matrix4.identity();
        } else if (from != null) {
          final b = growRect(from, full, k), sc = b.width / size.width;
          clip = Path()..addRRect(RRect.fromRectAndRadius(b, Radius.circular(lerpD(math.min(24.0, from.shortestSide / 2), 0, ss(.5, 1, k)))));
          move = Matrix4.translationValues(b.left, b.top, 0)..scaleByDouble(sc, sc, 1, 1);
          alpha = ss(0, .2, k);
        } else {
          final y = (1 - k) * (size.height + 24);
          (clip, bands) = landRise(size, y, inks, swell: landSwell(k));
          move = Matrix4.translationValues(0, y, 0);
        }
        return CustomPaint(
          painter: _Under(k, bands),
          child: Opacity(
            opacity: alpha,
            child: ClipPath(
              clipper: _To(clip),
              clipBehavior: k >= 1 ? Clip.none : Clip.antiAlias,
              child: Transform(transform: move, child: IgnorePointer(ignoring: back || v < .6, child: child)),
            ),
          ),
        );
      },
    );
  }
}

class _Under extends CustomPainter {
  final double k;
  final List<LandBand> bands;
  _Under(this.k, this.bands);
  @override
  void paint(Canvas c, Size s) {
    if (k >= 1) return;
    c.drawRect(Offset.zero & s, Paint()..color = Color.fromRGBO(0, 0, 0, .18 * k));
    c.clipRect(Offset.zero & s);
    for (final (p, ink) in bands) {
      c.drawPath(p, Paint()..color = ink);
    }
  }

  @override
  bool shouldRepaint(_Under o) => o.k != k;
}

class _To extends CustomClipper<Path> {
  final Path p;
  const _To(this.p);
  @override
  Path getClip(Size size) => p;
  @override
  bool shouldReclip(_To o) => !identical(o.p, p);
}
