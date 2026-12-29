/// Premium animated Huhu tiger spotlight coach-mark overlay & anchor widget.
///
/// Renders a smooth morphing spotlight cutout around real UI elements, paired with an alive animated [HuhuMascot]
/// (floating bob, expressive sway, glowing spiritual aura, orbiting sparkles, and spring step transitions) inside a
/// frosted glass coach card. Respects reduced motion (`calmOf(context)`).
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/haptics.dart';
import '../app/huhu_tour.dart';
import '../app/huhu_tour_i18n.dart';
import 'glass.dart';
import 'huhu_art.dart';
import 'motion.dart';
import 'theme.dart';

/// Marks a widget as a spotlight target for [HuhuTourOverlay].
class HuhuTourAnchor extends StatefulWidget {
  final String id;
  final Widget child;
  const HuhuTourAnchor({super.key, required this.id, required this.child});

  @override
  State<HuhuTourAnchor> createState() => _HuhuTourAnchorState();
}

class _HuhuTourAnchorState extends State<HuhuTourAnchor> {
  final _key = GlobalKey();

  @override
  void initState() {
    super.initState();
    HuhuTour.I.register(widget.id, _key);
  }

  @override
  void didUpdateWidget(covariant HuhuTourAnchor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.id != widget.id) {
      HuhuTour.I.unregister(oldWidget.id, _key);
      HuhuTour.I.register(widget.id, _key);
    }
  }

  @override
  void dispose() {
    HuhuTour.I.unregister(widget.id, _key);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => KeyedSubtree(key: _key, child: widget.child);
}

/// Full-screen animated Huhu spotlight tour host placed inside [Shell]'s Stack.
class HuhuTourOverlay extends StatefulWidget {
  const HuhuTourOverlay({super.key});

  @override
  State<HuhuTourOverlay> createState() => _HuhuTourOverlayState();
}

class _HuhuTourOverlayState extends State<HuhuTourOverlay> with TickerProviderStateMixin {
  late final AnimationController _ambient = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  );
  late final AnimationController _morph = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
  );
  late final AnimationController _cardPop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  Rect? _fromRect;
  Rect? _toRect;
  int _lastStep = -1;
  String? _lastTourId;
  Size? _lastSize;
  int _measureGen = 0;

  @override
  void initState() {
    super.initState();
    HuhuTour.I.addListener(_onTour);
    _syncState(initial: true);
  }

  @override
  void dispose() {
    HuhuTour.I.removeListener(_onTour);
    _ambient.dispose();
    _morph.dispose();
    _cardPop.dispose();
    super.dispose();
  }

  void _onTour() {
    if (!mounted) return;
    _syncState();
    setState(() {});
  }

  void _syncState({bool initial = false, bool forceMeasure = false}) {
    final tour = HuhuTour.I;
    if (!tour.active) {
      _ambient.stop();
      _fromRect = null;
      _toRect = null;
      _lastStep = -1;
      _lastTourId = null;
      _measureGen++;
      return;
    }
    final changed = _lastTourId != tour.tourId || _lastStep != tour.index;
    _lastTourId = tour.tourId;
    _lastStep = tour.index;

    if (changed || initial || forceMeasure) {
      final gen = ++_measureGen;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted || !HuhuTour.I.active || gen != _measureGen) return;
        final calm = calmOf(context);
        if (!calm && !_ambient.isAnimating) {
          _ambient.repeat();
        } else if (calm && _ambient.isAnimating) {
          _ambient.stop();
        }
        final step = HuhuTour.I.current;
        if (step != null && !forceMeasure) {
          final pre = HuhuTour.I.rectFor(step.anchorId);
          final mq = MediaQuery.of(context);
          final offScreen = pre != null &&
              (pre.top < mq.padding.top + 8 || pre.bottom > mq.size.height - mq.padding.bottom - 8);
          if (offScreen) {
            await HuhuTour.I.ensureVisible(step.anchorId, calm: calm);
          }
        }
        if (!mounted || !HuhuTour.I.active || gen != _measureGen) return;
        final curStep = HuhuTour.I.current;
        final nextRect = curStep == null ? null : HuhuTour.I.rectFor(curStep.anchorId);
        final prevRect = _currentRect();
        setState(() {
          _fromRect = prevRect ?? nextRect;
          _toRect = nextRect;
        });
        if (calm || forceMeasure) {
          _morph.value = 1.0;
          _cardPop.value = 1.0;
        } else {
          _morph.forward(from: 0.0);
          _cardPop.forward(from: 0.0);
        }
      });
    }
  }

  Rect? _currentRect() {
    if (_toRect == null) return null;
    if (_fromRect == null) return _toRect;
    final t = Curves.easeOutCubic.transform(_morph.value);
    return Rect.lerp(_fromRect, _toRect, t);
  }

  Rect? _safeCutout(Rect? target, MediaQueryData mq) {
    if (target == null) return null;
    final screen = mq.size;
    final minTop = mq.padding.top + 4.0;
    final maxBot = screen.height - mq.padding.bottom - 4.0;
    if (screen.width <= 12 || maxBot <= minTop || target.bottom <= minTop || target.top >= maxBot) return null;
    final l = (target.left - 8).clamp(4.0, screen.width - 4.0);
    final t = (target.top - 8).clamp(minTop, maxBot);
    final r = (target.right + 8).clamp(4.0, screen.width - 4.0);
    final b = (target.bottom + 8).clamp(minTop, maxBot);
    if (r - l < 12 || b - t < 12) return null;
    return Rect.fromLTRB(l, t, r, b);
  }

  @override
  Widget build(BuildContext context) {
    final tour = HuhuTour.I;
    if (!tour.active) return const SizedBox.shrink();
    final step = tour.current;
    if (step == null) return const SizedBox.shrink();

    final th = Th.of(context);
    final p = th.p;
    final mq = MediaQuery.of(context);
    final screen = mq.size;
    if (_lastSize != null && _lastSize != screen) {
      _syncState(forceMeasure: true);
    }
    _lastSize = screen;
    final calm = calmOf(context);
    final copy = HuhuTourCopy(app.lang);

    return Semantics(
      scopesRoute: true,
      explicitChildNodes: true,
      label: '${copy.badge}: ${step.title}',
      child: Material(
        type: MaterialType.transparency,
        child: AnimatedBuilder(
          animation: Listenable.merge([_ambient, _morph, _cardPop]),
          builder: (context, _) {
            final padded = _safeCutout(_currentRect(), mq);
            final pulse = calm ? 0.5 : (0.5 + 0.5 * math.sin(_ambient.value * math.pi * 2));

            // Decide whether to place the Huhu card above or below the spotlight target.
            final safeTop = mq.padding.top + 14.0;
            final safeBot = mq.padding.bottom + 14.0;
            final spaceAbove = padded == null ? 0.0 : (padded.top - safeTop);
            final spaceBelow = padded == null ? 0.0 : (screen.height - safeBot - padded.bottom);
            final placeBelow = padded != null && (spaceBelow >= 230 || spaceBelow >= spaceAbove);

            // a phone lying down: the card stands beside what it talks about when there is room
            final besideR = padded == null ? 0.0 : screen.width - mq.padding.right - padded.right - 24;
            final besideL = padded == null ? 0.0 : padded.left - mq.padding.left - 24;
            final beside = padded != null && screen.height < 480 && math.max(besideL, besideR) >= 280;

            final cardScale = calm ? 1.0 : (0.92 + 0.08 * Curves.easeOutBack.transform(_cardPop.value));
            final cardOpacity = calm ? 1.0 : Curves.easeOut.transform(_cardPop.value).clamp(0.0, 1.0);
            final pointerX = padded == null || beside
                ? null
                : ((padded.center.dx - 16.0) / math.max(1.0, math.min(420.0, screen.width - 32.0))).clamp(0.12, 0.88);

            final cardWidget = RepaintBoundary(
              child: Opacity(
                opacity: cardOpacity,
                child: Transform.scale(
                  scale: cardScale,
                  child: _HuhuCoachCard(
                    step: step,
                    stepIndex: tour.index,
                    totalSteps: tour.steps.length,
                    isLast: tour.isLast,
                    copy: copy,
                    phase: calm ? 0.0 : _ambient.value,
                    calm: calm,
                    bct: app.bctMode,
                    pointerX: pointerX,
                    pointerOnTop: placeBelow,
                    onPrev: tour.index > 0
                        ? () {
                            Hx.tap();
                            HuhuTour.I.prev();
                          }
                        : null,
                    onSkip: () {
                      Hx.tap();
                      HuhuTour.I.dismiss(app);
                    },
                    onNext: () {
                      Hx.tick();
                      HuhuTour.I.next(app);
                    },
                  ),
                ),
              ),
            );

            return Stack(
              children: [
                // Spotlight scrim with smooth morphing cutout & pulsing gold/accent halo.
                Positioned.fill(
                  child: RepaintBoundary(
                    // (TalkBack has the card's own Next, Back and Skip: the whole page is no button without a name)
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      excludeFromSemantics: true,
                      onTap: () {
                        Hx.tick();
                        HuhuTour.I.next(app);
                      },
                      child: CustomPaint(
                        painter: _SpotlightPainter(
                          cutout: padded,
                          ringColor: Color.lerp(p.gold, th.acc, 0.35)!,
                          pulse: pulse,
                        ),
                      ),
                    ),
                  ),
                ),
                // Positioned animated Huhu coach card (never covers the spotlighted target).
                if (padded == null)
                  Positioned.fill(
                    child: SafeArea(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 420),
                            child: cardWidget,
                          ),
                        ),
                      ),
                    ),
                  )
                else if (beside)
                  Positioned(
                    left: besideR >= besideL ? padded.right + 12 : mq.padding.left + 12,
                    right: besideR >= besideL ? mq.padding.right + 12 : screen.width - padded.left + 12,
                    top: safeTop,
                    bottom: safeBot,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: cardWidget,
                      ),
                    ),
                  )
                else if (placeBelow)
                  Positioned(
                    left: 16,
                    right: 16,
                    top: math.min(padded.bottom + 8, math.max(safeTop, screen.height - safeBot - 255)),
                    bottom: safeBot,
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: cardWidget,
                      ),
                    ),
                  )
                else
                  Positioned(
                    left: 16,
                    right: 16,
                    top: safeTop,
                    bottom: math.min(screen.height - padded.top + 8, math.max(safeBot, screen.height - safeTop - 255)),
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: cardWidget,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SpotlightPainter extends CustomPainter {
  final Rect? cutout;
  final Color ringColor;
  final double pulse;

  const _SpotlightPainter({
    required this.cutout,
    required this.ringColor,
    required this.pulse,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final full = Path()..addRect(Offset.zero & size);
    final scrimPaint = Paint()..color = const Color(0xB8090B12);

    if (cutout == null) {
      canvas.drawPath(full, scrimPaint);
      return;
    }

    final rrect = RRect.fromRectAndRadius(cutout!, const Radius.circular(20));
    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRRect(rrect);
    canvas.drawPath(path, scrimPaint);

    // Outer breathing aura glow
    final outerRect = cutout!.inflate(3.5 + pulse * 4.5);
    canvas.drawRRect(
      RRect.fromRectAndRadius(outerRect, const Radius.circular(23)),
      Paint()
        ..color = ringColor.withValues(alpha: 0.22 + 0.16 * pulse)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5,
    );

    // Crisp inner gold/accent highlight ring
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = ringColor.withValues(alpha: 0.88)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
  }

  @override
  bool shouldRepaint(covariant _SpotlightPainter old) =>
      old.cutout != cutout || old.ringColor != ringColor || (old.pulse - pulse).abs() > 0.005;
}

class _HuhuCoachCard extends StatelessWidget {
  final HuhuTourStep step;
  final int stepIndex;
  final int totalSteps;
  final bool isLast;
  final HuhuTourCopy copy;
  final double phase;
  final bool calm;
  final bool bct;
  final double? pointerX;
  final bool pointerOnTop;
  final VoidCallback? onPrev;
  final VoidCallback onSkip;
  final VoidCallback onNext;

  const _HuhuCoachCard({
    required this.step,
    required this.stepIndex,
    required this.totalSteps,
    required this.isLast,
    required this.copy,
    required this.phase,
    required this.calm,
    required this.bct,
    required this.pointerX,
    required this.pointerOnTop,
    required this.onPrev,
    required this.onSkip,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = phase * math.pi * 2;
    final bobY = calm ? 0.0 : math.sin(t) * 5.0;
    final tilt = calm ? 0.0 : math.sin(t + 0.7) * 0.055;
    final breath = calm ? 1.0 : 1.0 + 0.025 * math.sin(t * 2);
    // Natural eye blink pulse (~180ms once per 2.8s cycle)
    final blink = calm
        ? 0.0
        : (phase > 0.86 && phase < 0.94 ? math.sin(((phase - 0.86) / 0.08) * math.pi) : 0.0);
    final tailWag = calm ? 0.0 : math.sin(t * 2.0);
    final lanternGlow = calm ? 0.35 : (0.5 + 0.5 * math.sin(t));
    final borderColor = Color.lerp(p.gold, th.acc, 0.35)!.withValues(alpha: 0.58);
    final fillColor = p.surface.withValues(alpha: p.dark ? 0.92 : 0.96);

    Widget pointer({required bool up}) {
      if (pointerX == null) return const SizedBox.shrink();
      return SizedBox(
        height: 10,
        child: CustomPaint(
          painter: _PointerPainter(
            fracX: pointerX!,
            up: up,
            fill: fillColor,
            border: borderColor,
          ),
          size: const Size(double.infinity, 10),
        ),
      );
    }

    final cardBody = ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: borderColor, width: 1.4),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // (large text or a phone lying down: the words scroll, the buttons always stay in reach)
              Flexible(
                child: SingleChildScrollView(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Animated Huhu mascot with spiritual aura, blinking eyes, wagging tail & orbiting sparkles
                      SizedBox(
                        width: 82,
                        height: 82,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: p.sky.mint,
                              ),
                            ),
                            if (!calm)
                              Positioned.fill(
                                child: CustomPaint(
                                  painter: _SparklePainter(phase: phase, color: p.gold),
                                ),
                              ),
                            Transform.translate(
                              offset: Offset(0, bobY),
                              child: Transform.rotate(
                                angle: tilt,
                                child: Transform.scale(
                                  scale: breath,
                                  child: HuhuMascot(
                                    pose: step.gatePose ? HuhuPose.gate : HuhuPose.study,
                                    bct: bct,
                                    size: 74,
                                    blink: blink,
                                    tailWag: tailWag,
                                    lanternGlow: lanternGlow,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: p.gold.withValues(alpha: p.dark ? 0.22 : 0.18),
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          copy.badge,
                                          style: F.s(11, w: FontWeight.w800, c: p.dark ? p.gold : p.fg),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${stepIndex + 1}/$totalSteps',
                                  style: F.s(11.5, w: FontWeight.w700, c: p.soft, feat: F.tab),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              step.title,
                              style: F.s(15.5, w: FontWeight.w800, c: p.fg, h: 1.2),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              step.body,
                              style: F.s(13, c: p.soft, h: 1.45),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  // Animated step progress pills (the count above says the same: large text needs the room)
                  if (MediaQuery.textScalerOf(context).scale(10) <= 12) Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < totalSteps; i++) ...[
                        if (i > 0) const SizedBox(width: 4),
                        AnimatedContainer(
                          duration: calm ? Duration.zero : const Duration(milliseconds: 240),
                          width: i == stepIndex ? 16 : 5,
                          height: 5,
                          decoration: BoxDecoration(
                            color: i == stepIndex ? th.acc : p.line,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const Spacer(),
                  Press(
                    onTap: onSkip,
                    label: copy.skip,
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 48),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      alignment: Alignment.center,
                      child: Text(copy.skip, style: F.s(12.5, w: FontWeight.w700, c: p.soft)),
                    ),
                  ),
                  if (onPrev != null) ...[
                    const SizedBox(width: 4),
                    Press(
                      onTap: onPrev!,
                      label: copy.back,
                      child: Container(
                        width: 48,
                        height: 48,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: p.line.withValues(alpha: 0.45),
                          shape: BoxShape.circle,
                        ),
                        child: Text('‹', style: F.s(20, w: FontWeight.w800, c: p.fg, h: 1)),
                      ),
                    ),
                  ],
                  const SizedBox(width: 6),
                  Press(
                    onTap: onNext,
                    label: isLast ? copy.done : copy.next,
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 48),
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: p.pick,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        isLast ? copy.done : copy.next,
                        style: F.s(14, w: FontWeight.w700, c: p.onPick),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (pointerOnTop) pointer(up: true),
        Flexible(child: cardBody),
        if (!pointerOnTop) pointer(up: false),
      ],
    );
  }
}

class _PointerPainter extends CustomPainter {
  final double fracX;
  final bool up;
  final Color fill;
  final Color border;
  const _PointerPainter({required this.fracX, required this.up, required this.fill, required this.border});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * fracX;
    const hw = 10.0;
    final path = Path();
    if (up) {
      path
        ..moveTo(cx - hw, size.height)
        ..lineTo(cx, 1)
        ..lineTo(cx + hw, size.height)
        ..close();
    } else {
      path
        ..moveTo(cx - hw, 0)
        ..lineTo(cx, size.height - 1)
        ..lineTo(cx + hw, 0)
        ..close();
    }
    canvas.drawPath(path, Paint()..color = fill);
    final edge = Path();
    if (up) {
      edge
        ..moveTo(cx - hw, size.height)
        ..lineTo(cx, 1)
        ..lineTo(cx + hw, size.height);
    } else {
      edge
        ..moveTo(cx - hw, 0)
        ..lineTo(cx, size.height - 1)
        ..lineTo(cx + hw, 0);
    }
    canvas.drawPath(
      edge,
      Paint()
        ..color = border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _PointerPainter old) =>
      (old.fracX - fracX).abs() > 0.005 || old.up != up || old.fill != fill || old.border != border;
}

class _SparklePainter extends CustomPainter {
  final double phase;
  final Color color;
  const _SparklePainter({required this.phase, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.44;
    const angles = [0.2, 2.1, 3.8, 5.2];
    for (var i = 0; i < angles.length; i++) {
      final a = angles[i] + phase * math.pi * 2 * (i.isEven ? 0.35 : -0.25);
      final twinkle = 0.35 + 0.65 * (0.5 + 0.5 * math.sin((phase * 2 + i * 0.37) * math.pi * 2));
      final pos = Offset(c.dx + math.cos(a) * r, c.dy + math.sin(a) * r);
      final rad = 2.6 + twinkle * 2.2;
      final paint = Paint()..color = color.withValues(alpha: 0.35 + 0.55 * twinkle);
      final star = Path()
        ..moveTo(pos.dx, pos.dy - rad)
        ..quadraticBezierTo(pos.dx, pos.dy, pos.dx + rad, pos.dy)
        ..quadraticBezierTo(pos.dx, pos.dy, pos.dx, pos.dy + rad)
        ..quadraticBezierTo(pos.dx, pos.dy, pos.dx - rad, pos.dy)
        ..quadraticBezierTo(pos.dx, pos.dy, pos.dx, pos.dy - rad)
        ..close();
      canvas.drawPath(star, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SparklePainter old) => old.phase != phase || old.color != color;
}
