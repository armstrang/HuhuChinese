/// v14 motion: everything that can be touched moves on springs (SwiftUI-style: response = period in seconds,
/// damping = ratio). A spring has a position and a velocity, so it can be stopped, reversed and handed the finger's
/// speed at any moment. Light motion (the phone's "remove animations" or low effects) turns every spring into a
/// critically damped .24 s one: no bounce, no inherited speed.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../app/app.dart';
import 'glass.dart' show motion;

class Spr {
  final double response, damping;
  const Spr(this.response, this.damping);

  /// press in (v14 · sutra: scale .965, the moment the finger lands)
  static const pin = Spr(.12, 1);

  /// press out: a soft spring back with a trace of give (was .36/.5, which read as jelly)
  static const pout = Spr(.34, .72);

  /// a question leaves, feedback comes down
  static const snap = Spr(.32, .92);

  /// tab change, summary comes in
  static const glide = Spr(.38, .86);

  /// a new question, a card coming back, the painting let go, a word peek
  static const bounce = Spr(.42, .68);

  /// segment lenses
  static const lens = Spr(.34, .72);

  /// sheets and feedback cards rising
  static const sheet = Spr(.44, .82);

  /// a page growing out of its button (v14 · mulus: quicker, no long tail; was .5/.86)
  static const zoom = Spr(.36, .92);

  /// a page shrinking back into its button, a sheet going down (v14 · mulus: was .42/.9)
  static const close = Spr(.3, 1);

  /// v14 · sutra (Josh: "too fast, a placebo; smooth like an Apple device"): a page rising the full height like paper
  /// (≈450 ms, no bounce), falling away (≈310 ms to out of sight, still moving), tab screens cross-fading (≈320 ms)
  static const rise = Spr(.5, 1);
  static const sink = Spr(.42, 1);
  static const tab = Spr(.38, 1);

  /// v14 · sutra: a page with no button behind it falling away the full height (no frame steps more than ~70 dp at
  /// 60 Hz over its ~970 dp way)
  static const fall = Spr(.56, 1);

  /// the round shore of the Soul Sea: out of its seal, and back into it
  static const shore = Spr(.5, 1);
  static const drain = Spr(.44, 1);

  /// a calm, critically damped move
  static const soft = Spr(.5, 1);

  /// the HSK ↔ BCT world change (≈1 s)
  static const world = Spr(.92, .96);

  /// a card flipping in 3D
  static const flip = Spr(.55, .72);

  /// light motion
  static const calm = Spr(.24, 1);

  SpringDescription get desc => SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: math.pow(2 * math.pi / response, 2).toDouble(),
    ratio: damping,
  );
}

/// light motion: the phone asks for no animations, or the low-effects setting is on
bool calmOf(BuildContext c) => (MediaQuery.maybeDisableAnimationsOf(c) ?? false) || _lowFx;

// a widget shown before the app booted (single-widget tests) has no setting to read: full effects
bool get _lowFx {
  try {
    return app.fx == 'low';
  } on Error {
    return false;
  }
}

/// Runs [c] (an unbounded controller) to [to] on spring [s], starting with velocity [v] (value units per second).
/// Calm: the critically damped .24 s spring without the inherited velocity.
TickerFuture springTo(AnimationController c, double to, Spr s, {double v = 0, bool calm = false, double eps = .001}) {
  final sp = calm ? Spr.calm : s;
  final sim = SpringSimulation(
    sp.desc,
    c.value,
    to,
    calm ? 0 : v,
    tolerance: Tolerance(distance: eps, velocity: eps * 20),
  );
  return c.animateWith(sim);
}

/// rubber band past an edge: the further you pull, the less it moves (iOS feel)
double rubber(double over, double dim, {double k = .55}) {
  if (over == 0) return 0;
  final s = over.sign, x = over.abs();
  return s * (1 - 1 / (x * k / dim + 1)) * dim;
}

/// a smoothstep between [a] and [b]
double ss(double a, double b, double x) {
  final t = ((x - a) / (b - a)).clamp(0.0, 1.0);
  return t * t * (3 - 2 * t);
}

double lerpD(double a, double b, double t) => a + (b - a) * t;

/// A spring-driven value that is not tied to a widget's life: the sky's mode, the world, a pull. Listeners read
/// [value]; [to] springs it, [jump] sets it. One ticker, alive only while it moves.
class SpringValue extends ChangeNotifier implements ValueListenable<double> {
  double _x;
  double _v = 0;
  Simulation? _sim;
  Ticker? _ticker;
  Duration _t0 = Duration.zero;
  VoidCallback? _done;
  double _target = 0;
  SpringValue(this._x);

  double get target => _sim == null ? _x : _target;

  @override
  double get value => _x;
  double get velocity => _v;
  bool get moving => _sim != null;

  void jump(double x) {
    _stop();
    _x = x;
    _v = 0;
    notifyListeners();
  }

  /// nobody looks any more (the page that showed it is gone): stop at [x] without telling anyone
  void rest(double x) {
    _stop();
    _x = x;
    _v = 0;
  }

  bool get watched => hasListeners;

  void to(double target, Spr s, {double? v, bool calm = false, VoidCallback? done, double eps = .001}) {
    final sp = calm ? Spr.calm : s;
    _sim = SpringSimulation(
      sp.desc,
      _x,
      target,
      calm ? 0 : (v ?? _v),
      tolerance: Tolerance(distance: eps, velocity: eps * 20),
    );
    _done = done;
    _target = target;
    _ticker ??= Ticker(_tick, debugLabel: 'SpringValue');
    if (!_ticker!.isActive) {
      _t0 = Duration.zero;
      _ticker!.start();
    } else {
      // restart the clock for the new simulation
      _ticker!.stop();
      _t0 = Duration.zero;
      _ticker!.start();
    }
  }

  void _tick(Duration el) {
    final sim = _sim;
    if (sim == null) return;
    final t = (el - _t0).inMicroseconds / 1e6;
    _x = sim.x(t);
    _v = sim.dx(t);
    if (sim.isDone(t)) {
      _x = _target;
      _v = 0;
      final d = _done;
      _stop();
      notifyListeners();
      d?.call();
      return;
    }
    notifyListeners();
  }

  void _stop() {
    _sim = null;
    _done = null;
    _ticker?.stop();
  }

  @override
  void dispose() {
    _ticker?.dispose();
    super.dispose();
  }
}

/// A velocity tracker for pointer moves: the last 100 ms (like the prototype's tracker()).
class VTrack {
  final _pts = <(double, double, int)>[];
  void reset() => _pts.clear();
  void add(Offset p, Duration t) {
    final us = t.inMicroseconds;
    _pts.add((p.dx, p.dy, us));
    while (_pts.length > 2 && us - _pts.first.$3 > 100000) {
      _pts.removeAt(0);
    }
  }

  Offset get v {
    if (_pts.length < 2) return Offset.zero;
    final a = _pts.first, b = _pts.last;
    final dt = math.max(.008, (b.$3 - a.$3) / 1e6);
    return Offset((b.$1 - a.$1) / dt, (b.$2 - a.$2) / dt);
  }
}

/// Pressed buttons note where they are, so a page can grow out of the one that opened it.
/// v14 · tinta: the hanzi seal of the tile that opened a page (卡 问 列 语 …). The stage flies it from the tile to the
/// page's title as the page rises, and back into the tile when the page goes, so one thing moves clearly while the rest
/// stays calm.
class SealHop {
  final String han;
  final Color bg, ink;
  final Rect from;
  const SealHop(this.han, this.bg, this.ink, this.from);
  static SealHop? _armed;
  static int _at = 0;
  static void arm(SealHop h) {
    _armed = h;
    _at = DateTime.now().millisecondsSinceEpoch;
  }

  /// where the open page's back button stands (the seal lands on it: the way back); set by [HopTarget]
  static Rect? target;

  /// set by the stage: whether pages are standing still
  static bool Function() resting = () => true;

  static SealHop? take() {
    final h = _armed;
    _armed = null;
    return h != null && DateTime.now().millisecondsSinceEpoch - _at < 1200 ? h : null;
  }
}

class TapOrigin {
  static Rect? rect;
  static int at = 0;
  static void note(Rect r) {
    rect = r;
    at = DateTime.now().millisecondsSinceEpoch;
  }

  /// the rect of a press in the last moment (a tap that led to a new screen)
  static Rect? fresh() => rect != null && DateTime.now().millisecondsSinceEpoch - at < 1200 ? rect : null;

  /// where the last press was, fresh or not used yet, without using it up
  static Offset? peek() => fresh()?.center;

  /// the press that led to this change of screen, used once (a later change of screen never grows out of it)
  static Rect? take() {
    final r = fresh();
    rect = null;
    return r;
  }
}

/// marks the page's back button as the place the seal lands
class HopTarget extends StatelessWidget {
  final Widget child;
  const HopTarget({super.key, required this.child});
  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;
      final rb = context.findRenderObject();
      // only at rest: while the page moves its place is not yet its place
      if (rb is RenderBox && rb.attached && rb.hasSize && SealHop.resting()) {
        // the page may still be moving: the place it will rest at is its layout box, without the move
        final at = rb.localToGlobal(Offset.zero);
        SealHop.target = Rect.fromLTWH(at.dx, at.dy, rb.size.width, rb.size.height);
      }
    });
    return child;
  }
}

/// Round 2 (Dec 2026): the motion tokens, in ms, for `motion(context, …)`. Leaving is quicker than arriving (at most
/// 0.6 × the way in); a stagger is 60 ms a piece, at most 5 pieces. Light motion (calmOf) makes every one 0.
/// Values over 600 ms are ceremonies, each chosen for its moment (the 好 seal, a world change) and noted where used.
abstract final class MD {
  /// a colour, a press, a tick ([tapCurve])
  static const tap = 120;

  /// leaving, closing, hiding ([leave])
  static const fast = 160;

  /// a small arrival, a picture's fade, a chip ([enter])
  static const base = 220;

  /// a lesson step, a panel ([enter])
  static const step = 300;

  /// a scene picture, a segment filling ([enter])
  static const slow = 420;

  /// the 好 seal, a ceremony
  static const ceremony = 900;

  /// one piece after another
  static const stagger = 60;

  /// fade-through: the old content is gone in this long, then the new one comes in over the rest of [step]
  static const through = 90;

  static const Curve enter = Curves.easeOutCubic;
  static const Curve leave = Curves.easeInCubic;
  static const Curve tapCurve = Curves.easeOut;
}

/// v14 · tinta: content rising 8 dp as it appears. Round 2 (m2): a FadeTransition and a transform, so a frame of the
/// move rebuilds only the transform (the fade is the render object's own)
Widget inkSwap(Widget w, Animation<double> a) => FadeTransition(
  opacity: a,
  child: _Rise(a: a, by: 8, child: w),
);

class _Rise extends AnimatedWidget {
  final double by;
  final bool still;
  final Widget child;
  const _Rise({required Animation<double> a, required this.by, required this.child, this.still = false}) : super(listenable: a);

  @override
  Widget build(BuildContext context) {
    final a = listenable as Animation<double>;
    if (by == 0) return child;
    // the same wrapper at every moment (a leaving view only stops moving), so nothing under it is rebuilt from new
    final dy = still && a.status == AnimationStatus.reverse ? 0.0 : (1 - a.value) * by;
    return Transform.translate(offset: Offset(0, dy), child: child);
  }
}

/// Round 2 (P7): how content changes inside a page (the next question, a tab's chart, a mode's page): the old one
/// fades out in [MD.through] ms, then the new one fades in and rises [rise] dp over the rest. The two are never seen
/// together (an invisible child is not painted), so one card is drawn at a time, and nothing is cut off at once.
/// Use with [throughIn] / [throughOut] as the switcher's durations and [topStack] as its layout.
Widget fadeThrough(Widget w, Animation<double> a) => _through(w, a, 8);

/// [fadeThrough] without the rise (charts, a whole panel)
Widget fadeThroughFlat(Widget w, Animation<double> a) => _through(w, a, 0);

Widget _through(Widget w, Animation<double> a, double rise) {
  final o = CurvedAnimation(
    parent: a,
    curve: const Interval(MD.through / MD.step, 1, curve: MD.enter),
    reverseCurve: Curves.linear,
  );
  return FadeTransition(
    opacity: o,
    child: _Rise(a: o, by: rise, still: true, child: w),
  );
}

/// the way in of a [fadeThrough] switcher
Duration throughIn(BuildContext c) => motion(c, MD.step);

/// the way out of a [fadeThrough] switcher
Duration throughOut(BuildContext c) => motion(c, MD.through);

/// a switcher's layout that keeps the constraints it is given (a page in an Expanded stays tight) and lines the
/// leaving child up at the top with the new one
Widget topStack(Widget? cur, List<Widget> prev) => Stack(
  alignment: Alignment.topCenter,
  fit: StackFit.passthrough,
  children: [...prev, ?cur],
);

/// the plain fade of a switcher. Flutter's own one is keyed by its child, so a child that goes, comes back and goes again
/// before the first fade is over stands in the switcher twice with one key: an error on the page (27 Dec 2026)
Widget fadeSwap(Widget w, Animation<double> a) => FadeTransition(opacity: a, child: w);

/// Round 2 (P6): a lesson step changing, on the forward axis: the old step leaves to the left (−24 dp, fading,
/// [MD.fast] ms), then the new one comes in from the right (+24 dp, [MD.step] ms). The leaving step takes no taps.
/// [back] turns the axis round. The switcher runs [stepAxisIn] in and [stepAxisOut] out, layout [topStack].
Widget Function(Widget, Animation<double>) stepAxis({bool back = false}) =>
    (w, a) => _StepAxis(a: a, back: back, child: w);

Duration stepAxisIn(BuildContext c) => motion(c, _lightSteps ? MD.base : MD.fast + MD.step);
Duration stepAxisOut(BuildContext c) => _lightSteps ? Duration.zero : motion(c, MD.fast);

/// QA retest of UI round 2 (minor 6): a low-memory phone gets the light step change, a short fade-in of the new step
/// only (no way out, no slide). Low effects and "remove animations" still cut at once ([motion] gives zero).
bool get _lightSteps {
  try {
    return app.lowRam;
  } on Error {
    return false;
  }
}

class _StepAxis extends AnimatedWidget {
  final bool back;
  final Widget child;
  const _StepAxis({required Animation<double> a, required this.back, required this.child}) : super(listenable: a);

  static const _wait = MD.fast / (MD.fast + MD.step);

  @override
  Widget build(BuildContext context) {
    final a = listenable as Animation<double>;
    final out = a.status == AnimationStatus.reverse;
    final dir = back ? -1.0 : 1.0;
    final light = _lightSteps;
    double o, dx;
    if (light) {
      o = out ? 0 : MD.enter.transform(a.value);
      dx = 0;
    } else if (out) {
      // a.value runs 1 → 0 over the way out
      final t = MD.leave.transform(1 - a.value);
      o = 1 - t;
      dx = -24 * dir * t;
    } else {
      final t = MD.enter.transform(((a.value - _wait) / (1 - _wait)).clamp(0.0, 1.0));
      o = t;
      dx = 24 * dir * (1 - t);
    }
    // QA retest of UI round 2 (minor 6): the step is painted once into its own layer, so each frame of the move only
    // changes that layer's opacity and place and never paints the whole step again (slow phones dropped frames)
    return IgnorePointer(
      ignoring: out || o < .5,
      child: Opacity(
        opacity: o,
        child: Transform.translate(
          offset: Offset(dx, 0),
          child: RepaintBoundary(child: child),
        ),
      ),
    );
  }
}

/// Round 2 (R6): a piece arriving once, when it is first built: after [delay] ms it fades in over [ms] ms while it
/// rises [dy] dp and settles from [scale] to 1 ([MD.enter]). Light motion, or a screen built during a move, shows it
/// in place at once. Only opacity and a transform: no layout moves, nothing for a cheap phone to redo.
class Enter extends StatefulWidget {
  final int delay, ms;
  final double dy, scale;
  final Widget child;
  const Enter({super.key, this.delay = 0, this.ms = MD.base, this.dy = 0, this.scale = 1, required this.child});

  @override
  State<Enter> createState() => _EnterState();
}

class _EnterState extends State<Enter> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this);
  late final _a = CurvedAnimation(parent: _c, curve: MD.enter);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final d = motion(context, widget.ms);
    if (d == Duration.zero) {
      _c.value = 1;
      return;
    }
    _c.duration = d;
    if (widget.delay <= 0) {
      _c.forward();
    } else {
      Future.delayed(Duration(milliseconds: widget.delay), () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _a.dispose();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final moves = widget.dy != 0 || widget.scale != 1;
    return FadeTransition(
      opacity: _a,
      child: !moves
          ? widget.child
          : AnimatedBuilder(
              animation: _a,
              child: widget.child,
              builder: (c, child) {
                // the same wrapper at every moment (identity at the end), so the piece is never rebuilt as it lands
                final t = _a.value;
                final k = widget.scale + (1 - widget.scale) * t;
                return Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.translationValues(0, (1 - t) * widget.dy, 0)..scaleByDouble(k, k, 1, 1),
                  child: child,
                );
              },
            ),
    );
  }
}

/// a [ValueListenable] spring (a [SpringValue]) as an [Animation], so a FadeTransition can follow it without a
/// rebuild each frame
class ValueAnimation extends Animation<double> {
  final ValueListenable<double> v;
  ValueAnimation(this.v);
  @override
  double get value => v.value.clamp(0.0, 1.0);
  @override
  AnimationStatus get status => AnimationStatus.forward;
  @override
  void addListener(VoidCallback listener) => v.addListener(listener);
  @override
  void removeListener(VoidCallback listener) => v.removeListener(listener);
  @override
  void addStatusListener(AnimationStatusListener listener) {}
  @override
  void removeStatusListener(AnimationStatusListener listener) {}
}

/// v14 · sutra (Josh: "extraordinarily smooth, at 60 Hz too"): how a screen's picture is drawn this frame while it
/// moves: scaled into [dst], clipped to [clip], faded by [alpha], over a [ground] picture (the painting a page stands
/// on), with a dim over everything (no shadow: the page behind goes a little darker). All straight onto the canvas (images, one clip,
/// a paint alpha): no offscreen layer, so a frame of a move costs a few textured rectangles.
class MoveLook extends SnapshotPainter {
  Rect? dst;
  RRect? clip;
  double alpha = 1, dim = 0;
  ui.Image? ground;

  /// land.dart: the edge a page arrives (or leaves) behind, in place of [clip], and the bands of land along it
  Path? edge;
  List<(Path, Color)> bands = const [];

  /// where the ground is drawn when it does not go with the page (the painting stands still while the pages pass over it)
  Rect? groundDst;

  /// a box growing out of a button: the button as it looked ([seed]) stands in it first ([seedAlpha]), the
  /// page comes up inside a moment later ([inner])
  ui.Image? seed;
  double seedAlpha = 0, inner = 1;

  /// the paper the box is made of, until the page is seen in it
  Color? fill;

  /// the first or the last screen pulled past its end: it stretches, drawn as it is (nothing else moves then)
  bool stretch = false;

  bool get plain => dst == null && clip == null && edge == null && alpha >= 1 && dim <= 0;

  void set({
    Rect? dst,
    RRect? clip,
    double alpha = 1,
    double dim = 0,
    Path? edge,
    List<(Path, Color)> bands = const [],
    Rect? groundDst,
    double seedAlpha = 0,
    double inner = 1,
    bool stretch = false,
  }) {
    this.stretch = stretch;
    if (dst == this.dst &&
        clip == this.clip &&
        alpha == this.alpha &&
        dim == this.dim &&
        edge == null &&
        this.edge == null &&
        groundDst == this.groundDst &&
        seedAlpha == this.seedAlpha &&
        inner == this.inner) {
      return;
    }
    this.dst = dst;
    this.clip = clip;
    this.alpha = alpha;
    this.dim = dim;
    this.edge = edge;
    this.bands = bands;
    this.groundDst = groundDst;
    this.seedAlpha = seedAlpha;
    this.inner = inner;
    notifyListeners();
  }

  void reset() {
    ground = null;
    seed = null;
    fill = null;
    set();
  }

  void _bands(Canvas c, Offset o) {
    for (final (p, ink) in bands) {
      c.drawPath(o == Offset.zero ? p : p.shift(o), Paint()..color = ink);
    }
  }

  void draw(Canvas c, Offset o, Size size, ui.Image img, Size src) {
    final d = (dst ?? Offset.zero & size).shift(o);
    final cl = clip?.shift(o), e = edge;
    final a = alpha.clamp(0.0, 1.0);
    if (a > .002) {
      if (e != null) {
        // (nothing of a band is drawn off the stage)
        c.save();
        c.clipRect(o & size);
        _bands(c, o);
        c.clipPath(o == Offset.zero ? e : e.shift(o));
      } else if (cl != null) {
        c.save();
        c.clipRRect(cl);
      }
      Paint ink(double a) => Paint()
        ..filterQuality = FilterQuality.low
        ..color = Color.fromRGBO(255, 255, 255, a);
      final g = ground, f = fill, n = a * inner.clamp(0.0, 1.0);
      if (f != null && cl != null && inner < 1) c.drawRRect(cl, Paint()..color = f);
      if (n > .002) {
        if (g != null) {
          c.drawImageRect(g, Offset.zero & Size(g.width.toDouble(), g.height.toDouble()), groundDst?.shift(o) ?? d, ink(n));
        }
        c.drawImageRect(img, Offset.zero & src, d, ink(n));
      }
      final sd = seed;
      if (sd != null && cl != null && seedAlpha > .002) {
        // the button keeps its proportions at the top of the box, where the page's title will be
        c.drawImageRect(
          sd,
          Offset.zero & Size(sd.width.toDouble(), sd.height.toDouble()),
          Rect.fromLTWH(cl.left, cl.top, cl.width, cl.width * sd.height / sd.width),
          ink(a * seedAlpha.clamp(0.0, 1.0)),
        );
      }
      if (e != null || cl != null) c.restore();
    }
    if (dim > .002) c.drawRect(o & size, Paint()..color = Color.fromRGBO(0, 0, 0, dim));
  }

  @override
  void paintSnapshot(PaintingContext context, Offset offset, Size size, ui.Image image, Size sourceSize, double pr) =>
      draw(context.canvas, offset, size, image, sourceSize);

  @override
  void paint(PaintingContext context, Offset offset, Size size, PaintingContextCallback painter) {
    // the live view (at rest, and in the frame or two before its picture is taken): it can be moved and faded; a view
    // that is scaled or rounded is not drawn live (it is unseen then: opening from nothing, or under a closing page)
    final d = dst;
    final e = edge;
    if (e != null) {
      final c = context.canvas;
      c.save();
      c.clipRect(offset & size);
      _bands(c, offset);
      final g = ground;
      if (g != null) {
        c.clipPath(e.shift(offset));
        c.drawImageRect(g, Offset.zero & Size(g.width.toDouble(), g.height.toDouble()), (groundDst ?? Offset.zero & size).shift(offset), Paint());
      }
      c.restore();
      context.pushClipPath(true, offset, Offset.zero & size, e, (c, o) {
        final to = d?.topLeft ?? Offset.zero;
        to == Offset.zero ? painter(c, o) : c.pushTransform(true, o, Matrix4.translationValues(to.dx, to.dy, 0), painter);
      });
      if (dim > .002) context.canvas.drawRect(offset & size, Paint()..color = Color.fromRGBO(0, 0, 0, dim));
      return;
    }
    final moved = d != null && (d.width - size.width).abs() < .5 && (d.height - size.height).abs() < .5;
    if (stretch && d != null) {
      context.pushTransform(
        true,
        offset,
        Matrix4.translationValues(d.left, d.top, 0)..scaleByDouble(d.width / size.width, d.height / size.height, 1, 1),
        painter,
      );
      return;
    }
    final rounded = clip != null && (clip!.tlRadiusX > .01 || clip!.trRadiusX > .01 || clip!.blRadiusX > .01);
    if ((d != null && !moved) || rounded) return;
    void draw(PaintingContext c, Offset o) {
      if (alpha >= 1) {
        painter(c, o);
      } else if (alpha > .002) {
        c.pushOpacity(o, (alpha * 255).round(), painter);
      }
    }

    if (moved && d.topLeft != Offset.zero) {
      context.pushTransform(true, offset, Matrix4.translationValues(d.left, d.top, 0), draw);
    } else {
      draw(context, offset);
    }
    if (dim > .002) context.canvas.drawRect(offset & size, Paint()..color = Color.fromRGBO(0, 0, 0, dim));
  }

  @override
  bool shouldRepaint(covariant MoveLook old) => old != this;
}

/// a view that is closing: its picture, taken before it was left, drawn with a [MoveLook]
class ShotPainter extends CustomPainter {
  final ui.Image img;
  final MoveLook look;
  ShotPainter(this.img, this.look) : super(repaint: look);
  @override
  void paint(Canvas c, Size s) => look.draw(c, Offset.zero, s, img, Size(img.width.toDouble(), img.height.toDouble()));
  @override
  bool shouldRepaint(ShotPainter o) => o.img != img || o.look != look;
}
