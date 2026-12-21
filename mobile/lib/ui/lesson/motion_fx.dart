/// The lesson's feel (plan v8, phase E): an option that was right pops, a wrong one shakes, a right answer's check
/// bursts, a run of right answers shows 连 n, a stage that opens stamps on the path, a passed stage and a finished
/// lesson rain a little paper confetti. Transform and opacity only, canvas in repaint boundaries, at most 26 pieces;
/// nothing moves with "remove animations" or low effects (calmOf).
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../glass.dart' show Th, motion;
import '../motion.dart';

/// what a [Kick] does when it changes to it
enum KickKind { none, pop, shake }

/// a child that pops (a right answer) or shakes (a wrong one) once, when [kind] changes to it
class Kick extends StatefulWidget {
  final KickKind kind;
  final Widget child;
  const Kick({super.key, required this.kind, required this.child});
  @override
  State<Kick> createState() => _KickState();
}

class _KickState extends State<Kick> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this);
  KickKind _playing = KickKind.none;

  /// how far a shake goes and how often it swings
  static const shakeDp = 7.0, swings = 3;

  /// how much a pop grows
  static const popScale = .05;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.kind != KickKind.none) _play(widget.kind);
    });
  }

  @override
  void didUpdateWidget(Kick old) {
    super.didUpdateWidget(old);
    if (widget.kind != old.kind && widget.kind != KickKind.none) _play(widget.kind);
  }

  void _play(KickKind k) {
    if (calmOf(context)) return;
    _playing = k;
    _c
      ..duration = motion(context, MD.step)
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    child: widget.child,
    builder: (c, child) {
      final v = _c.value;
      if (!_c.isAnimating || v == 0) return child!;
      return switch (_playing) {
        KickKind.shake => Transform.translate(
          offset: Offset(math.sin(v * math.pi * 2 * swings) * shakeDp * (1 - v), 0),
          child: child,
        ),
        KickKind.pop => Transform.scale(scale: 1 + popScale * math.sin(v * math.pi), child: child),
        KickKind.none => child!,
      };
    },
  );
}

/// a ring of small dots that flies out once from the middle (a right answer's check)
class Burst extends StatefulWidget {
  final Color color;
  final double size;
  const Burst({super.key, required this.color, this.size = 44});
  @override
  State<Burst> createState() => _BurstState();
}

class _BurstState extends State<Burst> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this);
  bool _calm = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _calm = calmOf(context);
    if (!_calm && !_c.isAnimating && _c.value == 0) {
      _c
        ..duration = motion(context, MD.slow)
        ..forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _calm
      ? SizedBox(width: widget.size, height: widget.size)
      : RepaintBoundary(
          child: IgnorePointer(
            child: CustomPaint(size: Size.square(widget.size), painter: _BurstP(_c, widget.color)),
          ),
        );
}

class _BurstP extends CustomPainter {
  final Animation<double> a;
  final Color c;
  _BurstP(this.a, this.c) : super(repaint: a);
  static const dots = 8;
  @override
  void paint(Canvas canvas, Size s) {
    final v = Curves.easeOutCubic.transform(a.value);
    if (v <= 0 || v >= 1) return;
    final mid = s.center(Offset.zero);
    final r = s.width / 2 * (.35 + .65 * v);
    final paint = Paint()..color = c.withValues(alpha: 1 - v);
    for (var k = 0; k < dots; k++) {
      final t = k * math.pi * 2 / dots;
      canvas.drawCircle(mid + Offset(math.cos(t), math.sin(t)) * r, 2.6 * (1 - v * .5), paint);
    }
  }

  @override
  bool shouldRepaint(_BurstP o) => o.c != c;
}

/// paper confetti that falls once over its box ([count]: 14 for a passed stage, 26 for a finished lesson)
class Confetti extends StatefulWidget {
  final int count;
  final int seed;
  const Confetti({super.key, this.count = stagePieces, this.seed = 1});

  static const stagePieces = 14, lessonPieces = 26;

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this);
  bool _calm = false;

  /// how long the pieces fall (a ceremony keeps its own number)
  static const fallMs = 1400;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _calm = calmOf(context);
    if (!_calm && !_c.isAnimating && _c.value == 0) {
      _c
        ..duration = motion(context, fallMs)
        ..forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_calm) return const SizedBox.shrink();
    final th = Th.of(context);
    final p = th.p;
    final colors = [th.acc, p.gold, p.good, p.sky.primary];
    return RepaintBoundary(
      child: IgnorePointer(
        child: CustomPaint(painter: _ConfettiP(_c, widget.count, widget.seed, colors), size: Size.infinite),
      ),
    );
  }
}

class _ConfettiP extends CustomPainter {
  final Animation<double> a;
  final int n, seed;
  final List<Color> colors;
  _ConfettiP(this.a, this.n, this.seed, this.colors) : super(repaint: a);

  @override
  void paint(Canvas canvas, Size s) {
    final v = a.value;
    if (v <= 0 || v >= 1) return;
    final r = math.Random(seed);
    final paint = Paint();
    for (var k = 0; k < n; k++) {
      final x0 = r.nextDouble() * s.width;
      final drift = (r.nextDouble() - .5) * 60;
      final delay = r.nextDouble() * .25;
      final spin = (r.nextDouble() - .5) * 8;
      final w = 5 + r.nextDouble() * 4, h = 8 + r.nextDouble() * 5;
      final t = ((v - delay) / (1 - delay)).clamp(0.0, 1.0);
      if (t <= 0) continue;
      final y = -h + Curves.easeIn.transform(t) * (s.height + h);
      final x = x0 + drift * t + math.sin(t * math.pi * 3 + k) * 8;
      paint.color = colors[k % colors.length].withValues(alpha: t > .8 ? (1 - t) / .2 : 1);
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(spin * t)
        ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: w, height: h), const Radius.circular(1.5)), paint)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiP o) => o.n != n || o.seed != seed;
}

/// a stage's node on the path, stamped once when it opens (it grows from a little larger and settles)
class Unlock extends StatefulWidget {
  final bool open;
  final Widget child;
  const Unlock({super.key, required this.open, required this.child});
  @override
  State<Unlock> createState() => _UnlockState();
}

class _UnlockState extends State<Unlock> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, value: 1);

  /// how much larger the node starts when it opens
  static const from = .35;

  @override
  void didUpdateWidget(Unlock old) {
    super.didUpdateWidget(old);
    if (widget.open && !old.open && !calmOf(context)) {
      _c
        ..duration = motion(context, MD.slow)
        ..forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    child: widget.child,
    builder: (c, child) {
      if (_c.value >= 1) return child!;
      final v = Curves.easeOutBack.transform(_c.value);
      return Opacity(
        opacity: (.4 + .6 * _c.value).clamp(0.0, 1.0),
        child: Transform.scale(scale: 1 + from * (1 - v), child: child),
      );
    },
  );
}
