/// Glass: light from the top left; clear panels with a bright rim
/// (strongest top-left and bottom-right), a glossy highlight along the top and a soft shadow. Real frosting (blur)
/// only on layers that float over scrolling content: the tab bar, sheets, menus, toasts.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../app/haptics.dart';

import '../app/app.dart';
import 'motion.dart';
import 'theme.dart';

/// round 2: the motion tokens go wherever [motion] goes
export 'motion.dart' show MD;

/// Tests: Flutter's test renderer draws blurred shadows sharp, so screenshots leave them out.
bool noBlur = false;

/// v14 · cepat: backdrop blur is read again on every frame a page moves under it, the heaviest work on a phone's GPU
/// during a page change; the stage turns it off while pages move (the glass keeps its frosted fill) and on again
/// when they rest
final blurLive = ValueNotifier<bool>(true);

/// v14 · sutra: layers moving right now that want the background still: views changing in place ([blurHold]) and
/// sheets ([sheetHold]; a sheet also has the stage drawn from pictures while it moves). [blurOn] = nothing moves:
/// floating glass blurs, the orb turns and the mist drifts only then.
final blurHold = ValueNotifier<int>(0);

/// v14 · sutra (Josh on alpha-62: "scroll is not smooth", at 60 and 120 Hz): true while a finger or a fling scrolls
/// a page (the shell listens to every scroll). Blur behind floating glass is drawn again every frame a page scrolls
/// under it, so it rests then (the frosted fill stays) and comes back with a short fade when the scroll stops.
final scrolling = ValueNotifier<bool>(false);
final sheetHold = ValueNotifier<int>(0);
final blurOn = _BlurOn();

class _BlurOn extends ValueNotifier<bool> {
  _BlurOn() : super(true) {
    blurLive.addListener(_sync);
    blurHold.addListener(_sync);
    sheetHold.addListener(_sync);
    scrolling.addListener(_sync);
  }
  void _sync() => value = blurLive.value && blurHold.value <= 0 && sheetHold.value <= 0 && !scrolling.value;
}
List<BoxShadow>? sh(List<BoxShadow>? s) => noBlur ? null : s;
MaskFilter? blur(BlurStyle st, double sigma) =>
    noBlur ? const MaskFilter.blur(BlurStyle.normal, 0.01) : MaskFilter.blur(st, sigma);

/// Motion duration helper respecting OS "Remove animations". v14 · sutra: a screen built while the stage moves
/// ([Arriving]) shows its pieces already in place (counters counted, rings and bars filled): its picture is what the
/// finger sees during the move, and the live screen after it must look the same.
// audit 14 Dec (I9): calmOf, so the app's own Light effects setting shortens motion too, not only the phone's
// "remove animations"
Duration motion(BuildContext context, int ms) =>
    calmOf(context) || Arriving.on(context)
    ? Duration.zero
    : Duration(milliseconds: ms);

/// a box that grows and shrinks with what is in it, in [MD.base]; at once where nothing moves (remove animations, a page
/// still arriving): there an [AnimatedSize] of no length asks for a new layout in the middle of its own
class SoftSize extends StatelessWidget {
  final Widget child;
  final Curve curve;
  const SoftSize({super.key, required this.child, this.curve = Curves.easeOutCubic});
  @override
  Widget build(BuildContext context) {
    final d = motion(context, MD.base);
    return AnimatedSize(
      // (one millisecond is one frame, and keeps the same element when the page comes to rest)
      duration: d == Duration.zero ? const Duration(milliseconds: 1) : d,
      curve: curve,
      alignment: Alignment.topCenter,
      child: child,
    );
  }
}

/// a scroll that moves with [motion]: a zero duration (a screen arriving during a move, remove animations) jumps
void scrollSoft(ScrollController c, double to, Duration d, {Curve curve = Curves.easeOutCubic}) {
  if (!c.hasClients) return;
  if (d == Duration.zero) {
    c.jumpTo(to);
  } else {
    c.animateTo(to, duration: d, curve: curve);
  }
}

/// v14 · sutra: set by the stage around a screen while it moves (read without a dependency: nothing rebuilds when
/// the move ends)
class Arriving extends InheritedWidget {
  final bool moving;
  const Arriving({super.key, required this.moving, required super.child});
  static bool on(BuildContext c) => c.getInheritedWidgetOfExactType<Arriving>()?.moving ?? false;
  @override
  bool updateShouldNotify(Arriving o) => false;
}

enum ThAspect { theme, state }

/// The palette and accent of the moment, for every widget below the shell.
/// Pure visual/leaf widgets call [Th.themeOf] so they only rebuild on palette/accent/effects/text-scale changes,
/// while screens reading mutable app state call [Th.of] / [Th.pal].
class Th extends InheritedModel<ThAspect> {
  final Pal p;
  final Color acc; // the chosen HSK level's colour (or BCT gold in BCT mode)
  final Color rc; // the realm's colour
  final bool low; // visual effects: low (no blur, no glow)
  final bool full;
  final double fs; // the phone's text size (0.85–1.6)
  final int tick; // App.tick: any change of the app's state
  const Th({
    super.key,
    required this.p,
    required this.acc,
    required this.rc,
    required this.low,
    required this.full,
    required this.fs,
    this.tick = 0,
    required super.child,
  });

  static Th of(BuildContext c) => InheritedModel.inheritFrom<Th>(c, aspect: ThAspect.state)!;
  static Th themeOf(BuildContext c) => InheritedModel.inheritFrom<Th>(c, aspect: ThAspect.theme)!;
  static Pal pal(BuildContext c) => of(c).p;
  static Pal themePal(BuildContext c) => themeOf(c).p;

  /// display text grows half as much as body text (the web app's --fsd)
  double get fsd => 1 + (fs - 1) / 2;

  bool _themeChanged(Th o) => o.p != p || o.acc != acc || o.rc != rc || o.low != low || o.full != full || o.fs != fs;

  @override
  bool updateShouldNotify(Th o) => _themeChanged(o) || o.tick != tick;

  @override
  bool updateShouldNotifyDependent(Th o, Set<ThAspect> deps) {
    if (_themeChanged(o)) return true;
    if (o.tick != tick && deps.contains(ThAspect.state)) return true;
    return false;
  }
}

/// How deep a glass layer sits: 0 = on the background, 1+ = inside a panel or a sheet.
class GlassDepth extends InheritedWidget {
  final int d;
  const GlassDepth({super.key, required this.d, required super.child});
  static int of(BuildContext c) => c.dependOnInheritedWidgetOfExactType<GlassDepth>()?.d ?? 0;
  @override
  bool updateShouldNotify(GlassDepth o) => o.d != d;
}

/// Inside a grouped list (iOS settings style) the rows share one glass: the next Glass below this scope is drawn
/// flat (no fill, no rim), and glass inside that row is normal again.
class GlassFlat extends InheritedWidget {
  final bool on;
  const GlassFlat({super.key, this.on = true, required super.child});
  static bool of(BuildContext c) => c.dependOnInheritedWidgetOfExactType<GlassFlat>()?.on ?? false;
  @override
  bool updateShouldNotify(GlassFlat o) => o.on != on;
}

/// the kinds of glass (v14): paper on the page, an element inside it, a floating frosted layer, a lens, and the mist
/// glass that sits on the painting
enum GK { panel, inner, frost, lens, mist }

/// v14: the next [Glass] below sits on the painting (mist glass), not on the page (paper)
class OnSky extends InheritedWidget {
  final bool on;
  const OnSky({super.key, this.on = true, required super.child});
  static bool of(BuildContext c) => c.dependOnInheritedWidgetOfExactType<OnSky>()?.on ?? false;
  @override
  bool updateShouldNotify(OnSky o) => o.on != on;
}

/// v14: text in here is written straight on the painting (the sky's ink: white on the jade sky); paper and frosted
/// layers inside go back to the page's ink. [mist]: its glass is mist glass too.
class SkyZone extends StatelessWidget {
  final Widget child;
  final bool mist;
  const SkyZone({super.key, required this.child, this.mist = false});
  @override
  Widget build(BuildContext context) {
    // the state aspect, so the copy below passes every change of the app on to what it holds
    final th = Th.of(context);
    final p = th.p.skyInk();
    Widget w = Th(p: p, acc: th.acc, rc: th.rc, low: th.low, full: th.full, fs: th.fs, tick: th.tick, child: child);
    if (mist) w = OnSky(child: w);
    return w;
  }
}

/// v14: a short line that sits on the painting gets a small piece of mist glass behind it, so it reads on every sky
/// (the jade one turns from dark to light just where such lines fall). [text] is written in the sky's ink.
class SkyNote extends StatelessWidget {
  final String text;
  final TextStyle style;
  final Color? color;
  const SkyNote(this.text, {super.key, required this.style, this.color});
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    return SkyZone(
      mist: true,
      child: Align(
        alignment: Alignment.centerLeft,
        child: Glass(
          radius: 12,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Text(text, style: style.copyWith(color: color ?? th.p.skyInk().fg)),
        ),
      ),
    );
  }
}

/// Paints the v14 materials into [path] (bounds [b]); a rounded rectangle ([rr]) takes the fast paths.
/// - paper (panel): the card colour, a hairline and a 1 px light inside the top edge
/// - inner: a softer paper inside a card (between card and track), a faint hairline
/// - frost: the floating layers' fill over their blur, a hairline and the top light
/// - mist: the mist glass on the painting (Josh: "pas banget"): a thin veil and a 1 px light inside the top edge
/// - lens: the chosen segment, raised paper
void paintGlass(Canvas c, Path path, Rect b, Pal p, GK k, {Color? tint, bool low = false, bool rim = true, RRect? rr}) {
  final w = b.width, h = b.height;
  if (w <= 0 || h <= 0) return;
  void draw(Paint pt) => rr != null ? c.drawRRect(rr, pt) : c.drawPath(path, pt);
  void clip() => rr != null ? c.clipRRect(rr) : c.clipPath(path);
  final s = p.sky;
  final Color fill = switch (k) {
    GK.panel => p.cardC,
    GK.inner => Color.lerp(p.cardC, p.sunk, p.dark ? .55 : .4)!,
    GK.frost => low ? Color.alphaBlend(p.frostC.withValues(alpha: .25), p.bg).withValues(alpha: .96) : p.frostC,
    GK.mist => low ? s.band.withValues(alpha: math.min(.82, s.band.a * 1.9)) : s.band,
    GK.lens => p.dark ? Color.lerp(p.cardC, Colors.white, .12)! : p.cardC,
  };
  final fp = Paint()..color = fill;
  draw(fp);
  if (tint != null) draw(fp..color = tint);
  if (!rim) return;
  final sp = Paint()..style = PaintingStyle.stroke;
  // the hairline round paper and the floating layers (the mist glass has none)
  if (k != GK.mist) {
    final lineA = switch (k) {
      GK.inner => p.dark ? .7 : .8,
      GK.lens => p.dark ? .0 : .9,
      _ => 1.0,
    };
    if (lineA > 0) {
      draw(
        sp
          ..strokeWidth = 1
          ..color = p.line.withValues(alpha: lineA),
      );
    }
  }
  // the 1 px light inside the top edge
  final hi = switch (k) {
    GK.mist => s.bandHi,
    GK.frost => s.bandHi.withValues(alpha: s.bandHi.a * .9),
    GK.lens => Colors.white.withValues(alpha: p.dark ? .14 : .9),
    _ => Colors.white.withValues(alpha: p.dark ? .06 : .7),
  };
  if (hi.a > 0 && h > 6) {
    c.save();
    clip();
    c.drawRect(Rect.fromLTWH(b.left, b.top, w, 1.2), Paint()..color = hi);
    c.restore();
  }
}

/// A glass panel: fill, glow, rim, shadow. Inside another panel (or a sheet) it becomes the brighter inner glass.
class Glass extends StatelessWidget {
  final Widget child;
  final double radius;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final bool solid;
  final bool frost; // real blur (floating layers only)
  /// v14 · sutra: the shell's own floating chrome (tab bar, notices) keeps its blur while screens move: it is small,
  /// and blur that switches off and on at each move reads as a blink
  final bool steady;
  final Color? color; // a tint over the glass (a chosen or marked state)
  final List<BoxShadow>? shadow;
  final bool rim;
  final bool? inner; // force panel (false) or inner (true) glass
  final double? width, height;
  const Glass({
    super.key,
    required this.child,
    this.radius = 24,
    this.borderRadius,
    this.padding,
    this.solid = false,
    this.frost = false,
    this.steady = false,
    this.color,
    this.shadow,
    this.rim = true,
    this.inner,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final th0 = Th.themeOf(context);
    // on the painting the copy of Th below must pass every change on: depend on the state aspect there
    final th = th0.p.paper != null ? Th.of(context) : th0;
    final p = th.p;
    final depth = GlassDepth.of(context);
    final br = borderRadius ?? BorderRadius.circular(radius);
    if (!frost && GlassFlat.of(context)) {
      Widget body = Padding(padding: padding ?? EdgeInsets.zero, child: child);
      if (color != null) {
        body = DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: br), child: body);
      }
      return SizedBox(
        width: width,
        height: height,
        child: GlassFlat(
          on: false,
          child: GlassDepth(d: depth + 1, child: body),
        ),
      );
    }
    final k = frost
        ? GK.frost
        : (depth == 0 && inner != true && OnSky.of(context) ? GK.mist : ((inner ?? depth > 0) ? GK.inner : GK.panel));
    Widget inside = Padding(padding: padding ?? EdgeInsets.zero, child: child);
    // paper and frosted layers on the painting are written in the page's ink again (the mist glass keeps the sky's)
    if (p.paper != null && k != GK.mist) {
      inside = Th(
        p: p.paper!,
        acc: th.acc,
        rc: th.rc,
        low: th.low,
        full: th.full,
        fs: th.fs,
        tick: th.tick,
        child: OnSky(on: false, child: inside),
      );
    } else if (k != GK.mist && OnSky.of(context)) {
      inside = OnSky(on: false, child: inside);
    }
    Widget box = CustomPaint(
      painter: _GlassPainter(p.paper ?? p, k, br, color, th.low, rim, solid),
      child: GlassDepth(d: depth + 1, child: inside),
    );
    if ((frost || k == GK.mist) && !th.low) {
      // the floating layers of a screen (tab bar, header, sheets) share one backdrop read (BackdropGroup in MaterialApp)
      final sg = k == GK.mist ? 14.0 : 16.0;
      final grouped = BackdropGroup.of(context) != null;
      final inner = box;
      box = ClipRRect(
        borderRadius: br,
        // the shell's own bar keeps its blur through page moves, but rests it while a page scrolls under it
        child: ValueListenableBuilder<bool>(
          valueListenable: steady ? scrolling : blurOn,
          child: inner,
          builder: (c, v, child) => _Frost(on: steady ? !v : v, sigma: sg, grouped: grouped, child: child!),
        ),
      );
    }
    final shd =
        shadow ??
        (k == GK.mist || (th.low && frost)
            ? const <BoxShadow>[]
            : (k == GK.inner ? p.dropIn : (k == GK.frost ? _frostDrop(p) : p.drop)));
    final list = sh(shd);
    return SizedBox(
      width: width,
      height: height,
      child: list == null || list.isEmpty
          ? box
          : CustomPaint(
              painter: OuterShadow(list, radius, br: br, clip: k != GK.inner),
              child: box,
            ),
    );
  }
}

List<BoxShadow> _frostDrop(Pal p) => [
  BoxShadow(
    color: p.sky.shadow.withValues(alpha: p.sky.shadow.a * .8),
    offset: const Offset(0, 18),
    blurRadius: 36,
    spreadRadius: -20,
  ),
];

class _GlassPainter extends CustomPainter {
  final Pal p;
  final GK k;
  final BorderRadius br;
  final Color? tint;
  final bool low, rim, solid;
  _GlassPainter(this.p, this.k, this.br, this.tint, this.low, this.rim, this.solid);
  @override
  void paint(Canvas c, Size s) {
    final r = Offset.zero & s;
    final rr = br.toRRect(r).deflate(.6);
    final path = Path()..addRRect(rr);
    paintGlass(c, path, r, p, k, tint: tint, low: low, rim: rim, rr: rr);
  }

  @override
  bool shouldRepaint(_GlassPainter o) =>
      o.p != p || o.k != k || o.br != br || o.tint != tint || o.low != low || o.rim != rim || o.solid != solid;
}

bool _sameShadows(List<BoxShadow> a, List<BoxShadow> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// A shadow drawn only outside a shape (CSS box-shadow): Flutter's BoxShadow also paints under the box, which shows
/// through translucent glass and makes it look murky. Uses an O(1) even-odd hole path instead of Path.combine CSG.
class OuterShadow extends CustomPainter {
  final List<BoxShadow> shadows;
  final double radius;
  final BorderRadius? br;
  final Path Function(Size)? shape;
  final bool clip; // false: a faint shadow may sit under the glass too (cheaper: no clip)
  OuterShadow(this.shadows, this.radius, {this.shape, this.br, this.clip = true});
  @override
  void paint(Canvas c, Size s) {
    if (shadows.isEmpty || noBlur || s.width <= 0 || s.height <= 0) return;
    final bounds = Offset.zero & s;
    RRect rr(Rect r) => br != null ? br!.toRRect(r) : RRect.fromRectAndRadius(r, Radius.circular(radius));
    final customPath = shape?.call(s);
    c.save();
    if (clip) {
      final outer = bounds.inflate(400);
      if (customPath != null) {
        c.clipPath(Path.combine(PathOperation.difference, Path()..addRect(outer), customPath));
      } else {
        final hole = Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(outer)
          ..addRRect(rr(bounds));
        c.clipPath(hole);
      }
    }
    for (final b in shadows) {
      final paint = Paint()
        ..color = b.color
        ..maskFilter = b.blurRadius > 0 ? MaskFilter.blur(BlurStyle.normal, b.blurSigma) : null;
      if (customPath == null) {
        c.drawRRect(rr(bounds).inflate(b.spreadRadius).shift(b.offset), paint);
      } else {
        c.drawPath(customPath.shift(b.offset), paint);
      }
    }
    c.restore();
  }

  @override
  bool shouldRepaint(OuterShadow o) =>
      o.radius != radius || o.br != br || o.clip != clip || !_sameShadows(o.shadows, shadows);
}

/// the thin bright rim of glass: 135°, bright at the top-left and bottom-right corners
class GlassRim extends CustomPainter {
  final Pal p;
  final double radius;
  final double width;
  GlassRim(this.p, this.radius, {this.width = 1});
  @override
  void paint(Canvas c, Size s) {
    final rr = RRect.fromRectAndRadius((Offset.zero & s).deflate(width / 2), Radius.circular(radius));
    final hi = p.rimHi, lo = p.rimLo;
    c.drawRRect(
      rr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(s.width, s.height),
          [
            for (final x in [hi, hi * .35, lo, lo, hi * .3, hi * .75]) Colors.white.withValues(alpha: x),
          ],
          const [0, .14, .32, .72, .9, 1],
        ),
    );
  }

  @override
  bool shouldRepaint(GlassRim o) => o.p != p || o.radius != radius || o.width != width;
}

/// a tap target that springs (v14, transform only): down on the `pin` spring to [scale] (.955 for buttons, .97–.975
/// for big cards and bands), back up on `pout` with a small bounce. A drag that starts on it cancels the press (the
/// gesture arena), so no tap happens. Light motion: no bounce.
class Press extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scale;
  final String? label;
  final bool button;
  final bool selected;
  final HitTestBehavior behavior;

  /// v14: an ink ripple from the finger (the prototype's .ink), clipped to this corner radius; null = none
  final double? ripple;
  final Color? rippleColor;
  const Press({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.scale = .965,
    this.label,
    this.button = true,
    this.selected = false,
    this.behavior = HitTestBehavior.opaque,
    this.ripple,
    this.rippleColor,
  });
  @override
  State<Press> createState() => _PressState();
}

class _PressState extends State<Press> with TickerProviderStateMixin {
  late final AnimationController _s = AnimationController.unbounded(vsync: this, value: 1);
  AnimationController? _rp;
  Offset _rpAt = Offset.zero;

  bool get _calm => calmOf(context);

  void _down([TapDownDetails? d]) {
    final rb = context.findRenderObject();
    if (rb is RenderBox && rb.hasSize && rb.attached) TapOrigin.note(rb.localToGlobal(Offset.zero) & rb.size);
    if (_calm) return;
    springTo(_s, widget.scale, Spr.pin);
    if (widget.ripple != null && d != null) {
      _rpAt = d.localPosition;
      final created = _rp == null;
      (_rp ??= AnimationController(vsync: this, duration: const Duration(milliseconds: 550))).forward(from: 0);
      if (created && mounted) setState(() {});
    }
  }

  void _up() {
    if (_s.value == 1 && !_s.isAnimating) return;
    springTo(_s, 1, Spr.pout, calm: _calm, eps: .0004);
  }

  @override
  void dispose() {
    _s.dispose();
    _rp?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final on = widget.onTap != null;
    Widget inner = widget.child;
    if (widget.ripple != null) {
      final rc = widget.rippleColor ?? Th.of(context).p.fg;
      inner = Stack(
        children: [
          widget.child,
          Positioned.fill(
            child: IgnorePointer(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(widget.ripple!),
                child: _RippleLayer(press: this, color: rc),
              ),
            ),
          ),
        ],
      );
    }
    // the spring repaints only this piece, not the whole screen around it
    Widget w = RepaintBoundary(
      child: AnimatedBuilder(
        animation: _s,
        child: inner,
        // audit 14 Dec (C4): always the same wrapper. Swapping `child` for `Transform.scale(child)` at touch-down threw
        // the child away and built it again, a dropped frame just as the finger lands. A scale of 1 paints no layer.
        builder: (c, child) => Transform.scale(scale: _s.value, child: child),
      ),
    );
    w = GestureDetector(
      behavior: widget.behavior,
      onTapDown: on ? _down : null,
      onTapUp: on ? (_) => _up() : null,
      onTapCancel: on ? _up : null,
      onTap: on
          ? () => Hx.touch(widget.onTap!)
          : null,
      onLongPress: widget.onLongPress,
      child: w,
    );
    final sem = Semantics(
      button: widget.button,
      selected: widget.selected,
      label: widget.label,
      enabled: on,
      excludeSemantics: widget.label != null,
      // audit 15 Dec (round 8): a label leaves the child's nodes out, the GestureDetector's tap action with them, so
      // Switch Access and Voice Access found these buttons not clickable. The node carries the actions itself then.
      onTap: on && widget.label != null ? () => Hx.touch(widget.onTap!) : null,
      onLongPress: widget.label != null ? widget.onLongPress : null,
      child: w,
    );
    // round 8: a button smaller than 48 dp reaches 48 dp for the finger and for TalkBack, with no change to layout
    return on ? _Reach48(child: sem) : sem;
  }
}

/// one node per pressable [Press], reported at least 48×48 dp (centred on the button), and a finger that lands in
/// that margin presses it. Layout and paint stay the button's own size, so nothing on screen moves. A parent that
/// is itself smaller still keeps touches inside its own bounds (Flutter asks a box only about points inside it).
class _Reach48 extends SingleChildRenderObjectWidget {
  const _Reach48({required super.child});
  @override
  RenderObject createRenderObject(BuildContext context) => _ReachBox();
}

class _ReachBox extends RenderProxyBox {
  static const _min = 48.0;
  // the buttons on screen, so a margin never takes a point that lies on another button (a row tests its last child
  // first: without this the cloud in Home's capsule would take the coin's right edge)
  static final _live = <_ReachBox>{};

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _live.add(this);
  }

  @override
  void detach() {
    _live.remove(this);
    super.detach();
  }

  static bool _isHidden(RenderObject node) {
    RenderObject? p = node.parent;
    while (p != null) {
      if (p is RenderOffstage && p.offstage) return true;
      if (p is RenderOpacity && p.opacity == 0) return true;
      if (p is RenderIgnorePointer && p.ignoring) return true;
      p = p.parent;
    }
    return false;
  }

  bool _onAnother(Offset local) {
    final g = localToGlobal(local);
    for (final o in _live) {
      if (identical(o, this) || !o.attached || !o.hasSize || _isHidden(o)) continue;
      if ((o.localToGlobal(Offset.zero) & o.size).contains(g)) return true;
    }
    return false;
  }

  Rect get _reach {
    final r = Offset.zero & size;
    final dx = math.max(0.0, (_min - size.width) / 2), dy = math.max(0.0, (_min - size.height) / 2);
    return Rect.fromLTRB(r.left - dx, r.top - dy, r.right + dx, r.bottom + dy);
  }

  @override
  Rect get semanticBounds => hasSize ? _reach : super.semanticBounds;

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config.isSemanticBoundary = true;
  }

  @override
  void performLayout() {
    final old = hasSize ? size : null;
    super.performLayout();
    if (old != size) markNeedsSemanticsUpdate();
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (size.contains(position)) return super.hitTest(result, position: position);
    if (child == null || !_reach.contains(position) || _onAnother(position)) return false;
    // the margin: ask the button about its nearest point
    final at = Offset(
      position.dx.clamp(0.0, math.max(0.0, size.width - .01)),
      position.dy.clamp(0.0, math.max(0.0, size.height - .01)),
    );
    if (!child!.hitTest(result, position: at)) return false;
    result.add(BoxHitTestEntry(this, position));
    return true;
  }
}

/// a backdrop blur that rests at once and comes back over 220 ms (its strength grows from nothing): a blur that just
/// switches on reads as a blink
class _Frost extends StatefulWidget {
  final bool on, grouped;
  final double sigma;
  final Widget child;
  const _Frost({required this.on, required this.sigma, required this.grouped, required this.child});
  @override
  State<_Frost> createState() => _FrostState();
}

class _FrostState extends State<_Frost> with SingleTickerProviderStateMixin {
  late final _a = AnimationController(vsync: this, duration: const Duration(milliseconds: 220), value: widget.on ? 1 : 0);

  @override
  void didUpdateWidget(_Frost o) {
    super.didUpdateWidget(o);
    if (widget.on == o.on) return;
    if (!widget.on) {
      _a.value = 0;
    } else if (calmOf(context)) {
      _a.value = 1;
    } else {
      _a.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _a,
    child: widget.child,
    builder: (c, child) {
      final v = Curves.easeOut.transform(_a.value);
      final sg = widget.sigma * v;
      final f = ui.ImageFilter.blur(sigmaX: sg, sigmaY: sg, tileMode: TileMode.clamp);
      final on = v > .02;
      return widget.grouped
          ? BackdropFilter.grouped(filter: f, enabled: on, child: child!)
          : BackdropFilter(filter: f, enabled: on, child: child!);
    },
  );
}

/// the ink ripple of a [Press]: a circle of the content's colour grows from the finger and fades (550 ms)
class _RippleLayer extends StatelessWidget {
  final _PressState press;
  final Color color;
  const _RippleLayer({required this.press, required this.color});
  @override
  Widget build(BuildContext context) {
    final a = press._rp;
    if (a == null) return const SizedBox.shrink();
    return AnimatedBuilder(
      animation: a,
      builder: (c, _) => a.value <= 0 || a.value >= 1
          ? const SizedBox.shrink()
          : CustomPaint(painter: _RipplePainter(press._rpAt, a.value, color)),
    );
  }
}

class _RipplePainter extends CustomPainter {
  final Offset at;
  final double t;
  final Color color;
  _RipplePainter(this.at, this.t, this.color);
  @override
  void paint(Canvas c, Size s) {
    final d = math.max(s.width, s.height) * 2.2;
    final e = Curves.easeOutCubic.transform(t);
    c.drawCircle(at, d / 2 * e, Paint()..color = color.withValues(alpha: .14 * (1 - t)));
  }

  @override
  bool shouldRepaint(_RipplePainter o) => o.t != t || o.at != at || o.color != color;
}

/// text that keeps the phone's text size only half-way (compact chrome)
class Compact extends StatelessWidget {
  final Widget child;
  final double max;
  const Compact({super.key, required this.child, this.max = 99});
  @override
  Widget build(BuildContext context) {
    final th = Th.themeOf(context);
    final f = th.fsd < max ? th.fsd : max;
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(f)),
      child: child,
    );
  }
}

/// a small round status dot (green / yellow / red / none)
class Dot extends StatelessWidget {
  final Color color;
  final double size;
  const Dot(this.color, {super.key, this.size = 9});
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

/// app-wide: the current palette. Auto follows the phone's dark mode, and in light mode the time of day (v14: morning
/// 05–15, afternoon 15–18, night after that).
Pal palFor(String theme, Brightness platform, {DateTime? now}) {
  if (theme != 'auto') return Pal.byKey(theme);
  if (platform == Brightness.dark) return Pal.darkP;
  return Pal.byKey(autoThemeAt(now ?? DateTime.now()));
}

/// the theme the time of day picks: pagi (light) 05–15, sore 15–18, malam (dark) otherwise
String autoThemeAt(DateTime t) {
  final h = t.hour;
  return h >= 5 && h < 15 ? 'light' : (h >= 15 && h < 18 ? 'sore' : 'dark');
}

bool get fxLow => app.fx == 'low';
