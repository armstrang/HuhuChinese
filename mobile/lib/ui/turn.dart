import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../app/app.dart';
import 'glass.dart' show motion;
import 'motion.dart';

/// What changes inside a page (28 Dec 2026, Josh: the deep pages too): the next question, a tab's content, the next part
/// of a paper. One way everywhere: what was there goes the way it is left ([MD.through] ms), then what comes stands up
/// from the side it lies on, its question first and its answers a breath behind ([Trail]). [at] is its place in the row,
/// so forward and back look different; the same place = it changes where it stands.
///
/// What leaves is a picture of the part that was in sight. Only one of the two is ever alive: no field, clock or key
/// stands in the page twice, and a long page costs no more than the window it is seen through. A change in the middle of
/// a change starts from what is seen then. Light motion and pages still arriving: at once ([motion]); a phone with little
/// memory: the new one fades in, no picture.
class PageTurn extends StatefulWidget {
  final Object id;
  final num at;

  /// another row (a new round): on, whatever its place
  final Object? row;

  /// another part of the way (an opening, its questions, the result): it changes upwards, a question sideways
  final Object? part;
  final Widget child;
  const PageTurn({super.key, required this.id, this.at = 0, this.row, this.part, required this.child});

  @override
  State<PageTurn> createState() => _TurnState();
}

class _TurnState extends State<PageTurn> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, value: 1);
  late final _look = _TurnLook(_c);
  final _box = GlobalKey(), _own = GlobalKey();

  /// the page may go to its top meanwhile: what leaves stays where it stood in the window
  Offset _origin() {
    final b = _own.currentContext?.findRenderObject();
    return b is RenderBox && b.attached ? b.localToGlobal(Offset.zero) : Offset.zero;
  }

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((s) {
      if (s == AnimationStatus.completed) _look.drop();
    });
  }

  @override
  void didUpdateWidget(PageTurn old) {
    super.didUpdateWidget(old);
    if (old.id == widget.id) return;
    final d = motion(context, MD.step);
    if (d == Duration.zero) {
      _c.value = 1;
      _look.drop();
      return;
    }
    final light = app.lowRam, b = _box.currentContext?.findRenderObject();
    // (how far the page that now leaves had come: seen from there, not from its end)
    final seen = _look.o, x = _look.x;
    final (img, at) = light || b is! _RenderShot ? (null, Rect.zero) : b.shot(MediaQuery.devicePixelRatioOf(context));
    _look.take(img, img == null ? at : at.shift((b! as RenderBox).localToGlobal(Offset.zero)), seen, x, light ? 0 : (widget.row != old.row ? 1 : (widget.at - old.at).sign.toInt()), widget.part != old.part);
    _c.duration = d;
    _c.forward(from: img == null ? _TurnLook.wait : 0);
  }

  @override
  void dispose() {
    _look.dispose();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      key: _own,
      foregroundPainter: _LeavingP(_look, _origin),
      child: _TurnIn(
        look: _look,
        child: _Scope(
          _look,
          child: _Shot(key: _box, child: KeyedSubtree(key: ValueKey(widget.id), child: widget.child)),
        ),
      ),
    ),
  );
}

/// where both stand this moment
class _TurnLook extends ChangeNotifier {
  final Animation<double> a;
  _TurnLook(this.a) {
    a.addListener(notifyListeners);
  }

  static const wait = MD.through / MD.step;

  /// where each piece that may move stood when it was last drawn ([Glide])
  final places = <Object, Offset>{};

  /// how far they go: the one that leaves a little, the one that comes a little more
  static const _out = 22.0, _in = 34.0;

  ui.Image? img;
  Rect at = Rect.zero;
  double _o0 = 1, _x0 = 0;
  int dir = 1;
  // up and down in place of sideways (and how the one that leaves had been going)
  bool up = false, _up0 = false;

  static Offset _along(double v, bool up) => up ? Offset(0, v) : Offset(v, 0);

  void take(ui.Image? i, Rect r, double o, double x, int d, bool upright) {
    _up0 = up;
    up = upright;
    img?.dispose();
    img = i;
    places.clear();
    at = r;
    _o0 = o;
    _x0 = x;
    dir = d;
  }

  void drop() {
    if (img == null) return;
    img!.dispose();
    img = null;
    notifyListeners();
  }

  /// the way in, [late] of the whole time behind the first piece
  double inOf([double late = 0]) => MD.enter.transform(((a.value - wait - late) / (1 - wait - .24)).clamp(0.0, 1.0));

  double get o => a.value >= 1 ? 1 : MD.enter.transform(((a.value - wait) / (1 - wait)).clamp(0.0, 1.0));
  double get x => a.value >= 1 ? 0 : _in * dir * (1 - inOf());
  Offset get to => _along(x, up);

  /// the one that leaves: seen this much, moved this far
  double get gone => (a.value / wait).clamp(0.0, 1.0);
  double get outO => _o0 * (1 - gone);
  Offset get outTo => _along(_x0, _up0) - _along(_out * dir * MD.leave.transform(gone), up);

  @override
  void dispose() {
    a.removeListener(notifyListeners);
    img?.dispose();
    img = null;
    super.dispose();
  }
}

class _LeavingP extends CustomPainter {
  final _TurnLook l;
  final Offset Function() origin;
  _LeavingP(this.l, this.origin) : super(repaint: l);
  @override
  void paint(Canvas c, Size s) {
    final i = l.img;
    if (i == null || l.outO <= .01) return;
    c.drawImageRect(
      i,
      Offset.zero & Size(i.width.toDouble(), i.height.toDouble()),
      l.at.shift(l.outTo - origin()),
      Paint()
        ..color = Color.fromRGBO(0, 0, 0, l.outO.clamp(0.0, 1.0))
        ..filterQuality = FilterQuality.low,
    );
  }

  @override
  bool shouldRepaint(_LeavingP o) => o.l != l;
}

/// the one that comes: a layer that fades and moves, never painted again on the way
class _TurnIn extends SingleChildRenderObjectWidget {
  final _TurnLook look;
  const _TurnIn({required this.look, required super.child});
  @override
  RenderObject createRenderObject(BuildContext context) => _RenderTurnIn(look);
  @override
  void updateRenderObject(BuildContext context, _RenderTurnIn renderObject) => renderObject.look = look;
}

class _RenderTurnIn extends RenderProxyBox {
  _RenderTurnIn(this._l);
  _TurnLook _l;
  set look(_TurnLook v) {
    if (v == _l) return;
    if (attached) {
      _l.removeListener(_tick);
      v.addListener(_tick);
    }
    _l = v;
    _tick();
  }

  double _o = 1;
  Offset _x = Offset.zero;
  void _tick() {
    if (_l.o == _o && _l.to == _x) return;
    if ((_l.o > .01) != (_o > .01)) markNeedsSemanticsUpdate();
    _o = _l.o;
    _x = _l.to;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _l.addListener(_tick);
    _o = _l.o;
    _x = _l.to;
  }

  @override
  void detach() {
    _l.removeListener(_tick);
    super.detach();
  }

  @override
  bool get alwaysNeedsCompositing => child != null;

  /// a finger still on the last button must not choose on a page nobody has seen yet
  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) => _o >= .35 && super.hitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null || _o <= .01) {
      layer = null;
      return;
    }
    if (_o >= 1) {
      layer = null;
      context.paintChild(child!, offset);
      return;
    }
    layer = context.pushOpacity(offset + _x, (_o * 255).round().clamp(0, 255), super.paint, oldLayer: layer as OpacityLayer?);
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    if (_o < 1) transform.translateByDouble(_x.dx, _x.dy, 0, 1);
  }

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    if (_o > .01) super.visitChildrenForSemantics(visitor);
  }
}

/// what can be pictured, only as much of it as is in sight
class _Shot extends SingleChildRenderObjectWidget {
  const _Shot({super.key, required super.child});
  @override
  RenderObject createRenderObject(BuildContext context) => _RenderShot();
}

class _RenderShot extends RenderRepaintBoundary {
  (ui.Image?, Rect) shot(double ratio) {
    final l = layer;
    if (!attached || !hasSize || size.isEmpty || l is! OffsetLayer) return (null, Rect.zero);
    final view = (owner?.rootNode as RenderView?)?.size;
    if (view == null) return (null, Rect.zero);
    // (a page that lets its light or shade run past its edges keeps them)
    final all = (Offset.zero & size).inflate(24);
    final win = MatrixUtils.inverseTransformRect(getTransformTo(null), Offset.zero & view).intersect(all);
    if (win.width < 1 || win.height < 1) return (null, Rect.zero);
    // whole pixels, so words do not blur as they start to go
    final r = Rect.fromLTRB(
      (win.left * ratio).floorToDouble() / ratio,
      (win.top * ratio).floorToDouble() / ratio,
      (win.right * ratio).ceilToDouble() / ratio,
      (win.bottom * ratio).ceilToDouble() / ratio,
    );
    try {
      return (l.toImageSync(r, pixelRatio: ratio), r);
    } catch (_) {
      return (null, Rect.zero);
    }
  }
}

class _Scope extends InheritedWidget {
  final _TurnLook look;
  const _Scope(this.look, {required super.child});
  @override
  bool updateShouldNotify(_Scope o) => o.look != look;
}

/// a piece of what comes that arrives a breath behind the rest (the answers behind their question, [k] = 0, 1, 2 … each a
/// little later). Outside a [PageTurn] it only stands there
class Trail extends StatelessWidget {
  final int k;
  final Widget child;
  const Trail({super.key, this.k = 0, required this.child});
  @override
  Widget build(BuildContext context) {
    final l = context.dependOnInheritedWidgetOfExactType<_Scope>()?.look;
    return l == null ? child : _TrailBox(look: l, k: math.min(k, 4), child: child);
  }
}

class _TrailBox extends SingleChildRenderObjectWidget {
  final _TurnLook look;
  final int k;
  const _TrailBox({required this.look, required this.k, required super.child});
  @override
  RenderObject createRenderObject(BuildContext context) => _RenderTrail(look, k);
  @override
  void updateRenderObject(BuildContext context, _RenderTrail renderObject) => renderObject
    ..k = k
    ..look = look;
}

class _RenderTrail extends RenderProxyBox {
  _RenderTrail(this._l, this.k);
  int k;
  _TurnLook _l;
  set look(_TurnLook v) {
    if (v == _l) return;
    if (attached) {
      _l.removeListener(_tick);
      v.addListener(_tick);
    }
    _l = v;
    _tick();
  }

  double _x = 0;
  double get _want => _l.a.value >= 1 || _l.up ? 0 : _l.dir * (k == 0 ? 16.0 : 13.0 * k) * (1 - _l.inOf(.05 + .045 * k));
  void _tick() {
    final x = _want;
    if (x == _x) return;
    _x = x;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _l.addListener(_tick);
    _x = _want;
  }

  @override
  void detach() {
    _l.removeListener(_tick);
    super.detach();
  }

  // a layer of its own, so a frame of the move paints none of the answers again
  @override
  bool get isRepaintBoundary => true;

  @override
  void paint(PaintingContext context, Offset offset) {
    final c = child;
    if (c == null) return;
    context.paintChild(c, offset + Offset(_x, 0));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final c = child;
    if (c == null) return false;
    return result.addWithPaintOffset(offset: Offset(_x, 0), position: position, hitTest: (r, p) => c.hitTest(r, position: p));
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) => transform.translateByDouble(_x, 0, 0, 1);
}

/// a sheet of the page's own (what follows an answer): it comes up from under the bottom edge on the spring of every sheet
class ComeUp extends StatefulWidget {
  final Widget child;
  const ComeUp({super.key, required this.child});
  @override
  State<ComeUp> createState() => _ComeUpState();
}

class _ComeUpState extends State<ComeUp> with SingleTickerProviderStateMixin {
  late final _c = AnimationController.unbounded(vsync: this);
  bool _on = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_on) return;
    _on = true;
    if (motion(context, MD.base) == Duration.zero) {
      _c.value = 1;
    } else {
      springTo(_c, 1, Spr.sheet);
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
    child: RepaintBoundary(child: widget.child),
    // (never lifted off the edge: a spring past its mark would show the painting under the sheet)
    builder: (c, child) => FractionalTranslation(translation: Offset(0, math.max(0, 1 - _c.value)), child: child),
  );
}

/// a piece whose place changes while its page stays (the answers left after a miss, the question over them): it glides from
/// where it stood to where it stands, in place of being there at once. [id] is its name in the page, also when it comes
/// back inside another row; [when] is what moves things (answered or not). Only drawn elsewhere on the way, never laid out
class Glide extends StatefulWidget {
  final Object id;
  final Object? when;
  final Widget child;
  const Glide({super.key, required this.id, required this.when, required this.child});
  @override
  State<Glide> createState() => _GlideState();
}

class _GlideState extends State<Glide> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, value: 1);
  _TurnLook? _look;
  Offset? _from;

  void _go() {
    final at = _look?.places[widget.id], d = motion(context, MD.base);
    if (at == null || d == Duration.zero) return;
    _from = at;
    _c.duration = d;
    _c.forward(from: 0);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final l = context.dependOnInheritedWidgetOfExactType<_Scope>()?.look;
    if (l == _look) return;
    _look = l;
    _go();
  }

  @override
  void didUpdateWidget(Glide old) {
    super.didUpdateWidget(old);
    if (old.when != widget.when) _go();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _look == null ? widget.child : _GlideBox(this, _from, child: widget.child);
}

class _GlideBox extends SingleChildRenderObjectWidget {
  final _GlideState s;
  final Offset? from;
  const _GlideBox(this.s, this.from, {required super.child});
  @override
  RenderObject createRenderObject(BuildContext context) => _RenderGlide(s)..from = from;
  @override
  void updateRenderObject(BuildContext context, _RenderGlide renderObject) => renderObject.from = from;
}

class _RenderGlide extends RenderProxyBox {
  _RenderGlide(this._s);
  final _GlideState _s;
  Offset? _from;
  Offset _way = Offset.zero;
  set from(Offset? v) {
    if (identical(v, _from)) return;
    _from = v;
    _fresh = v != null;
    markNeedsPaint();
  }

  bool _fresh = false;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _s._c.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _s._c.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final c = child;
    if (c == null) return;
    final here = localToGlobal(Offset.zero);
    if (_fresh) {
      // (its new place is known only now that the page is laid out)
      _way = _from! - here;
      _fresh = false;
    }
    _s._look?.places[_s.widget.id] = here;
    context.paintChild(c, offset + _way * (1 - MD.enter.transform(_s._c.value)));
  }
}
