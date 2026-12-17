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
import 'huhu_art.dart';
import 'kit.dart';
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

  void _syncState({bool initial = false}) {
    final tour = HuhuTour.I;
    if (!tour.active) {
      _ambient.stop();
      _fromRect = null;
      _toRect = null;
      _lastStep = -1;
      _lastTourId = null;
      return;
    }
    final changed = _lastTourId != tour.tourId || _lastStep != tour.index;
    _lastTourId = tour.tourId;
    _lastStep = tour.index;

    if (changed || initial) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !HuhuTour.I.active) return;
        final calm = calmOf(context);
        if (!calm && !_ambient.isAnimating) {
          _ambient.repeat();
        } else if (calm && _ambient.isAnimating) {
          _ambient.stop();
        }
        final step = HuhuTour.I.current;
        final nextRect = step == null ? null : HuhuTour.I.rectFor(step.anchorId);
        final prevRect = _currentRect();
        setState(() {
          _fromRect = prevRect ?? nextRect;
          _toRect = nextRect;
        });
        if (calm) {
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
            final target = _currentRect();
            final padded = target == null
                ? null
                : Rect.fromLTRB(
                    (target.left - 8).clamp(4.0, screen.width - 4.0),
                    (target.top - 8).clamp(mq.padding.top + 4.0, screen.height - 4.0),
                    (target.right + 8).clamp(4.0, screen.width - 4.0),
                    (target.bottom + 8).clamp(4.0, screen.height - mq.padding.bottom - 4.0),
                  );
            final pulse = calm ? 0.5 : (0.5 + 0.5 * math.sin(_ambient.value * math.pi * 2));

            // Decide whether to place the Huhu card above or below the spotlight target.
            final safeTop = mq.padding.top + 14.0;
            final safeBot = mq.padding.bottom + 14.0;
            final spaceAbove = padded == null ? 0.0 : (padded.top - safeTop);
            final spaceBelow = padded == null ? 0.0 : (screen.height - safeBot - padded.bottom);
            final placeBelow = padded != null && (spaceBelow >= 230 || spaceBelow >= spaceAbove);

            final cardScale = calm ? 1.0 : (0.92 + 0.08 * Curves.easeOutBack.transform(_cardPop.value));
            final cardOpacity = calm ? 1.0 : Curves.easeOut.transform(_cardPop.value).clamp(0.0, 1.0);

            final cardWidget = Opacity(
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
            );

            return Stack(
              children: [
                // Spotlight scrim with smooth morphing cutout & pulsing gold/accent halo.
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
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
                else if (placeBelow)
                  Positioned(
                    left: 16,
                    right: 16,
                    top: math.min(padded.bottom + 14, math.max(safeTop, screen.height - safeBot - 245)),
                    bottom: safeBot,
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: SingleChildScrollView(child: cardWidget),
                      ),
                    ),
                  )
                else
                  Positioned(
                    left: 16,
                    right: 16,
                    top: safeTop,
                    bottom: math.min(screen.height - padded.top + 14, math.max(safeBot, screen.height - safeTop - 245)),
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: SingleChildScrollView(child: cardWidget),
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

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            color: p.surface.withValues(alpha: p.dark ? 0.92 : 0.96),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Color.lerp(p.gold, th.acc, 0.35)!.withValues(alpha: 0.55),
              width: 1.4,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.32),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Animated Huhu mascot with spiritual aura & orbiting sparkles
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
                            gradient: RadialGradient(
                              colors: [
                                p.gold.withValues(alpha: 0.34),
                                th.acc.withValues(alpha: 0.08),
                                Colors.transparent,
                              ],
                            ),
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
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: p.gold.withValues(alpha: p.dark ? 0.22 : 0.18),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                copy.badge,
                                style: F.s(11, w: FontWeight.w800, c: p.dark ? p.gold : p.fg),
                              ),
                            ),
                            const Spacer(),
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
              const SizedBox(height: 12),
              Row(
                children: [
                  // Animated step progress pills
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < totalSteps; i++) ...[
                        if (i > 0) const SizedBox(width: 5),
                        AnimatedContainer(
                          duration: calm ? Duration.zero : const Duration(milliseconds: 240),
                          width: i == stepIndex ? 18 : 6,
                          height: 6,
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
                      constraints: const BoxConstraints(minHeight: 40),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      alignment: Alignment.center,
                      child: Text(copy.skip, style: F.s(13, w: FontWeight.w700, c: p.soft)),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Press(
                    onTap: onNext,
                    label: isLast ? copy.done : copy.next,
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 40),
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [th.acc, Color.lerp(th.acc, p.gold, 0.35)!],
                        ),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        isLast ? copy.done : copy.next,
                        style: F.s(13, w: FontWeight.w800, c: onAccOf(th)),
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
  }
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
