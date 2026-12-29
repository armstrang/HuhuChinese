/// v14: the stage the screens play on. Everything moves on springs and can be held by the finger.
/// - Between the tab screens (Home, HSKK/Bicara, Ujian, the Soul Sea) you swipe: the screen follows the finger 1:1,
///   the first and last ends are elastic, the painting changes its mode under the finger, and the release hands the
///   finger's speed to the spring. A tap on a tab more than one away starts half-way.
/// - v14 · sutra (Josh: "appear where the button is, out of it and back into it, extraordinarily smooth, at 60 Hz
///   too"): a page grows out of the control that was tapped (a container transform: a rounded rect that opens from
///   the button's rect to the screen, the page scaled to its width inside, fading in over its first fifth while it is
///   still small) and shrinks back into it when you go back, its picture fading out as it lands on the button. With no
///   button behind it (a page opened by the app) it rises from the bottom edge as one sheet of paper and falls away.
/// - **Pictures, not screens, move.** While anything moves, every screen on the stage and the painting behind are
///   drawn from a picture made once (`SnapshotWidget` with [stageSnap]); each frame only draws a few images, a clip
///   and a paint alpha ([_Look]: no offscreen layer), so it fits 16.7 ms at 60 Hz and 8.3 ms at 120 Hz. The clocks
///   inside the moving screens are held ([TickerMode]), so counters and rings start from the look of their picture
///   when the motion ends. Each move starts after the frame that builds and pictures its screens.
/// - Tab screens pass over a landscape that stands still (28 Dec 2026, land.dart): the new one comes in behind a wave of
///   land, the old one drifts away under it. The Soul Sea opens as a round shore out of its seal and drains into it. Drag from the left edge
///   (≤ 30 dp) to close a page: it follows the finger to the right; past 110 dp or faster than 750 dp/s it slides away
///   with the finger's speed, otherwise it springs back. Every move can be turned round half-way from where it is.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../app/app.dart';
import '../app/haptics.dart';
import 'frame_meter.dart';
import 'flight.dart' show SealFlight;
import 'glass.dart';
import 'land.dart';
import 'motion.dart';
import 'peek.dart';
import 'sky.dart';

/// the tab screens, in their order (the Soul Sea after Tests)
List<String> tabRoots() => ['home', app.bctMode ? 'talk' : 'hskk', 'exam', app.bctMode ? 'bctstats' : 'soul'];

int rootIndex(String s) => switch (s) {
  'home' => 0,
  'hskk' || 'talk' => 1,
  'exam' => 2,
  'soul' || 'stats' || 'bctstats' => 3,
  _ => -1,
};

/// where a swipe between the tab screens stands (0–3) while the finger holds it and while it springs on, else −1: the
/// lens of the tab bar slides under the finger with the pages
final pagerPos = ValueNotifier<double>(-1);

/// Pieces that take horizontal drags themselves (the orb, a dial, a lens, the city) put this around them: a swipe that
/// starts on them never moves the pager.
class NoPager extends StatefulWidget {
  final Widget child;
  const NoPager({super.key, required this.child});
  static int _downs = 0;
  static bool get held => _downs > 0;
  @override
  State<NoPager> createState() => _NoPagerState();
}

class _NoPagerState extends State<NoPager> {
  int _mine = 0;

  void _up() {
    if (_mine <= 0) return;
    _mine--;
    NoPager._downs = math.max(0, NoPager._downs - 1);
  }

  @override
  void dispose() {
    NoPager._downs = math.max(0, NoPager._downs - _mine);
    _mine = 0;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) {
      _mine++;
      NoPager._downs++;
    },
    onPointerUp: (_) => _up(),
    onPointerCancel: (_) => _up(),
    child: widget.child,
  );
}

enum _Kind { none, fade, slide, shore, drain, rise, sink, zoom, unzoom, edgeOut }

/// v14 · sutra: on while anything on the stage (or a sheet over it) moves: the screens and the painting are drawn
/// from pictures then
final stageSnap = SnapshotController();

/// v14 · sutra: a move waits for the frame that builds its screens and the one that pictures them. Tests that pump
/// in large steps turn this off (the move then starts at once, as before); the motion tests keep it on.
bool stagePrepare = true;

/// tests: each frame's look of the moving page (kind, the rect it fills, its alpha), when not null
List<(String, Rect, double)>? stageTrace;

/// the painting a screen stands on in its picture (a page: the low painting; a tab screen: its own mode, stirring on
/// Home as it was the moment it left), made once and kept per mode: while a screen moves its picture is drawn over it,
/// so nothing under it shows through and the painting changes with the screen
// (kept per mode and per bare: Tests and HSKK share a mode, and a move between them draws both at once)
final _grounds = <(double, bool), (Object, ui.Image)>{};
ui.Image? skyGround(BuildContext context, Size size, double mode, {bool bare = false}) {
  if (size.isEmpty) return null;
  final th = Th.themeOf(context);
  final dpr = MediaQuery.devicePixelRatioOf(context);
  final key = (th.p, th.low, size, dpr, sky.world.value, sky.gate.value, sky.rise.value, bare);
  final slot = (mode, bare);
  final had = _grounds[slot];
  if (had != null && had.$1 == key) return had.$2.clone();
  try {
    final rec = ui.PictureRecorder();
    final c = Canvas(rec)..scale(dpr);
    SkyPainter(th.p, low: th.low, still: true, mode: mode, asShell: true, bare: bare).paint(c, size);
    final pic = rec.endRecording();
    final ui.Image img;
    try {
      img = pic.toImageSync((size.width * dpr).ceil(), (size.height * dpr).ceil());
    } finally {
      pic.dispose();
    }
    _grounds[slot] = (key, img);
    had?.$2.dispose();
    return img.clone();
  } catch (_) {
    return had?.$2.clone();
  }
}

/// [size] scaled by [sc] around [c]
Rect _about(Offset c, Size size, double sc) =>
    Rect.fromLTRB(c.dx * (1 - sc), c.dy * (1 - sc), c.dx + (size.width - c.dx) * sc, c.dy + (size.height - c.dy) * sc);

/// a page growing out of the button at [r]: first the button itself opens, then the page is seen in it
void growLook(MoveLook top, MoveLook low, Rect r, Size size, double k) {
  final c = growRect(r, Offset.zero & size, k), seeded = top.seed != null;
  final h = c.width * size.height / size.width;
  top.set(
    dst: Rect.fromLTWH(c.left, c.top + (1 - k) * 10, c.width, h),
    groundDst: Rect.fromLTWH(c.left, c.top, c.width, h),
    clip: RRect.fromRectAndRadius(c, Radius.circular(lerpD(math.min(24.0, r.shortestSide / 2), 0, ss(.5, 1, k)))),
    // (the button's own picture stands in the box at both ends, so nothing is seen twice when it lands)
    alpha: seeded ? 1 : ss(0, .2, k),
    seedAlpha: 1 - ss(.03, .2, k),
    inner: seeded ? ss(.03, .24, k) : 1,
  );
  // the screen under it leans a little towards the button and dims
  low.set(dst: _about(r.center, size, 1 + .04 * k), dim: .18 * k);
}

/// a page with no button behind it comes up like the ground does, its edge a wave that lies flat as it lands
void riseLook(MoveLook top, MoveLook low, Size size, double k, (Color, Color) inks) {
  final y = (1 - k) * (size.height + 24);
  final (edge, bands) = landRise(size, y, inks, swell: landSwell(k));
  top.set(edge: edge, bands: bands, dst: (Offset.zero & size).shift(Offset(0, y)));
  low.set(dst: (Offset.zero & size).shift(Offset(0, -26 * k)), dim: .18 * k);
}

class ScreenStage extends StatefulWidget {
  final Widget Function(String s) build;
  final String Function(String s) keyOf;
  const ScreenStage({super.key, required this.build, required this.keyOf});
  @override
  State<ScreenStage> createState() => _StageState();
}

class _StageState extends State<ScreenStage> with TickerProviderStateMixin {
  late final AnimationController _t = AnimationController.unbounded(vsync: this, value: 1);
  late final AnimationController _drag = AnimationController.unbounded(vsync: this, value: 0);
  String _cur = app.screen;
  String? _prev;
  _Kind _kind = _Kind.none;
  int _dir = 1;
  // a slide turned round on its way: the edge goes back, the screen that was coming lies on top until it is gone
  bool _rev = false;
  // a swipe between tab screens: the neighbour drawn beside the current one
  String? _nb;
  bool _paging = false;
  // which swipe is on: a released one only lands while nothing took the stage from it
  int _swipe = 0;
  // a page held by its left edge
  bool _edging = false;
  int _edgeN = 0;
  final _vt = VTrack();
  // the two places a screen can stand: under (low) and over (top)
  final _low = MoveLook(), _top = MoveLook();
  // an arriving page takes touches once it is nearly in place (85 %): it then stands where a finger lands
  final _topTouch = ValueNotifier<bool>(true);
  // where each open page grew from (the button), and the screen it was opened on
  final _origins = <String, (Rect, String, ui.Image?)>{};
  Rect? _from;
  // the picture of the button a closing page goes back into; it goes when the page has landed
  ui.Image? _going;
  // the round shore's middle, and where the finger holds an edge (0..1 of the height)
  Offset _eye = Offset.zero;
  double _at = .5;
  Size _size = Size.zero;
  // the screens of this move have been pictured (from the frame after the one that built them)
  bool _pictured = false;
  int _gen = 0;

  bool get _calm => calmOf(context);
  bool get _moving => _kind != _Kind.none || _nb != null || _edging;

  /// between tab screens
  bool get _tabbing => _kind == _Kind.slide || _kind == _Kind.shore || _kind == _Kind.drain;

  bool _isResting() => _kind == _Kind.none && !_edging;

  @override
  void initState() {
    super.initState();
    // a stage thrown away in the middle of a move left this on, and the next one showed a picture of its page for good
    if (stageSnap.allowSnapshotting) stageSnap.allowSnapshotting = false;
    app.addListener(_onApp);
    SealHop.resting = _isResting;
    _t.addListener(_fallen);
    _t.addListener(_apply);
    _drag.addListener(_apply);
    sheetHold.addListener(_snapSync);
    _t.addStatusListener((s) {
      if (s == AnimationStatus.completed || s == AnimationStatus.dismissed) {
        if (_kind != _Kind.none && !_t.isAnimating) _settle();
      }
    });
  }

  @override
  void dispose() {
    if (identical(SealHop.resting, _isResting)) SealHop.resting = () => true;
    _shot?.dispose();
    _going?.dispose();
    for (final o in _origins.values) {
      o.$3?.dispose();
    }
    app.removeListener(_onApp);
    sheetHold.removeListener(_snapSync);
    _t.dispose();
    _drag.dispose();
    _low.dispose();
    _top.dispose();
    _topTouch.dispose();
    super.dispose();
  }

  /// pictures on while the stage moves (once its screens are built and settled) or a sheet moves
  void _snapSync() => stageSnap.allowSnapshotting = (_moving && _pictured) || sheetHold.value > 0;

  /// picture the screens after the frame that builds them (anything measured after a first frame is in place by the
  /// second), then run [start] after the frame that takes the pictures
  void _prepare(void Function() start) {
    final gen = ++_gen;
    if (!stagePrepare) {
      _pictured = true;
      if (_tabbing) sky.m.jump(SkyCtl.modeOf(_cur));
      _snapSync();
      start();
      return;
    }
    _pictured = false;
    _snapSync();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || gen != _gen || !_moving) return;
      _pictured = true;
      // between tab screens each picture carries its own painting: the painting behind takes the new one's mode now
      // (under the pictures), not frozen in the old one until the end
      if (_tabbing) sky.m.jump(SkyCtl.modeOf(_cur));
      _snapSync();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && gen == _gen && _moving) start();
      });
      WidgetsBinding.instance.ensureVisualUpdate();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  /// every move aims a little past its end, so it arrives still moving (nothing creeps the last pixels); it is done
  /// the moment it gets there
  void _fallen() {
    if (!_t.isAnimating) return;
    final v = _t.value;
    final done = switch (_kind) {
      _Kind.sink || _Kind.edgeOut || _Kind.unzoom || _Kind.drain => v <= 0,
      _Kind.slide => _rev ? v <= 0 : v >= 1,
      _Kind.zoom || _Kind.rise || _Kind.shore => v >= 1,
      _ => false,
    };
    if (!done) return;
    _t.stop();
    _t.value = v <= 0 ? 0 : 1;
    _settle();
  }

  /// start a move once its screens are built and pictured (those frames may be long: the motion must not jump); [v]
  /// is its speed at the start, small enough that no frame steps more than ≈60–70 dp at 60 Hz
  void _startAfterFrame(String s, _Kind k, double to, Spr spr, {double v = 0}) {
    _prepare(() {
      if (_kind != k || _cur != s || _t.isAnimating) return;
      springTo(_t, to, spr, v: v, eps: .003);
    });
  }

  /// v14 · cepat: the closing page as it last looked. Leaving a run clears it at once (Cards closed as an empty
  /// page), so its picture is taken before the stage changes
  ui.Image? _shot;

  void _takeShot(String s) {
    _shot?.dispose();
    _shot = null;
    final rb = _keys[widget.keyOf(s)]?.currentContext?.findRenderObject();
    if (rb is! RenderRepaintBoundary || !rb.attached || !rb.hasSize) return;
    try {
      _shot = rb.toImageSync(pixelRatio: MediaQuery.devicePixelRatioOf(context));
    } catch (_) {
      _shot = null;
    }
  }

  /// the button a page grows out of, as it looks now: a small picture of its own (a weak phone goes without)
  ui.Image? _seedOf(String s, Rect r) {
    if (app.lowRam || !stagePrepare) return null;
    final rb = _keys[widget.keyOf(s)]?.currentContext?.findRenderObject();
    if (rb is! RenderRepaintBoundary || !rb.attached || !rb.hasSize) return null;
    ui.Image? all;
    try {
      final dpr = MediaQuery.devicePixelRatioOf(context);
      all = rb.toImageSync(pixelRatio: dpr);
      final rec = ui.PictureRecorder(), w = (r.width * dpr).round(), h = (r.height * dpr).round();
      if (w <= 0 || h <= 0) return null;
      Canvas(rec).drawImage(all, Offset(-r.left * dpr, -r.top * dpr), Paint());
      final pic = rec.endRecording();
      try {
        return pic.toImageSync(w, h);
      } finally {
        pic.dispose();
      }
    } catch (_) {
      return null;
    } finally {
      all?.dispose();
    }
  }

  void _forget(String s) {
    final o = _origins.remove(s);
    if (o?.$3 != null && !identical(_top.seed, o!.$3)) o.$3!.dispose();
  }

  /// the middle of the Soul Sea's seal in the tab bar
  Offset _sealAt() {
    final b = SealFlight.seal.currentContext?.findRenderObject();
    return b is RenderBox && b.attached && b.hasSize ? b.localToGlobal(b.size.center(Offset.zero)) : Offset(_size.width * .86, _size.height - 48);
  }

  /// the swipe is over (sprung back, let go on the spot it began, or the screen changed under the finger): one screen
  /// on the stage again and its clocks running. Leaving any of this behind held every clock of the app: a finger that
  /// came back to its start on Speak or Tests kept [_nb], so nothing moved until a page was opened (audit 27 Dec 2026)
  void _unswipe() {
    _swipe++;
    _nb = null;
    _paging = false;
    if (_drag.isAnimating) _drag.stop();
    _drag.value = 0;
    pagerPos.value = -1;
    NoPager._downs = 0;
    _gen++;
    _pictured = false;
    if (_kind == _Kind.none && !_edging) {
      blurLive.value = true;
      _low.reset();
      _top.reset();
    }
    _snapSync();
    if (mounted) setState(() {});
  }

  void _settle() {
    FrameMeter.rest();
    // a page that rose now covers the screen: the painting behind takes the page's mode out of sight (it was held
    // still under the rising page instead of being repainted every frame)
    if (rootIndex(_cur) < 0) {
      final m = SkyCtl.modeOf(_cur);
      if (sky.m.target != m || sky.m.value != m) sky.m.jump(m);
    }
    _shot?.dispose();
    _shot = null;
    _top.seed = null;
    _going?.dispose();
    _going = null;
    blurLive.value = true;
    if (!mounted) return;
    setState(() {
      _kind = _Kind.none;
      _prev = null;
    });
    _low.reset();
    _top.reset();
    _gen++;
    _pictured = false;
    _snapSync();
  }

  /// a usable button rect: on the screen, not tiny, not most of the screen
  Rect? _origin(Rect? r) {
    if (r == null || _size.isEmpty) return null;
    final full = Offset.zero & _size;
    if (r.width < 32 || r.height < 24 || !full.overlaps(r)) return null;
    if (r.width * r.height > full.width * full.height * .5) return null;
    return r.intersect(full);
  }

  void _onApp() {
    final s = app.screen;
    if (s == _cur || !mounted) return;
    final from = _cur;
    final a = rootIndex(from), b = rootIndex(s);
    final press = TapOrigin.peek();
    final tap = _origin(TapOrigin.take()); // used once: a later change of screen never grows out of it
    FrameMeter.mark('$from→$s');
    // a move that is still running turns round where it is (Apple: every motion can be interrupted)
    final wasK = _kind, wasPrev = _prev, wasT = _t.value, wasV = _t.velocity, moving = _t.isAnimating;
    // the screen changes under a finger that holds two of them (a tab tapped with another finger, a widget): the swipe
    // ends here, or the neighbour it held would stand on the stage twice
    if (!_paging && (_nb != null || _drag.value != 0)) _unswipe();
    _prev = from;
    _cur = s;
    if (_paging) {
      // the swipe already moved it there (and its painting with it)
      sky.m.jump(SkyCtl.modeOf(s));
      _kind = _Kind.none;
      _prev = null;
      _unswipe();
      return;
    }
    final calm = _calm;
    SealHop.take(); // (the flying seal is gone: it read as jitter)
    bool turned(List<_Kind> ks) => ks.contains(wasK) && moving && wasPrev == s;
    if (calm) {
      _kind = _Kind.fade;
      _t.value = 0;
      springTo(_t, 1, Spr.calm, calm: true);
    } else if (a >= 0 && b >= 0 && a != b) {
      final sea = b == 3, leaves = a == 3;
      if (sea || leaves) {
        // the Soul Sea: a round shore out of its seal (or of the orb that was tapped), and back into the seal
        final back = sea ? turned([_Kind.drain]) : turned([_Kind.shore]);
        if (leaves) _takeShot(from);
        _kind = sea ? _Kind.shore : _Kind.drain;
        if (!back) _eye = sea ? press ?? _sealAt() : _sealAt();
        // (the two places change their screens: new pictures)
        if (back) stageSnap.clear();
        final to = sea ? 1.05 : -.05, spr = sea ? Spr.shore : Spr.drain;
        if (back) {
          _t.value = wasT.clamp(0.0, 1.0);
          springTo(_t, to, spr, v: wasV, eps: .003);
        } else {
          _t.stop();
          _t.value = sea ? 0 : 1;
          _startAfterFrame(s, _kind, to, spr, v: sea ? 1 : -1);
        }
      } else {
        // the others: the new one comes in behind a wave of land from its own side
        final back = turned([_Kind.slide]);
        _kind = _Kind.slide;
        _t.stop();
        if (back) {
          _rev = !_rev;
          _t.value = wasT.clamp(0.0, 1.0);
          springTo(_t, _rev ? -.05 : 1.05, Spr.tab, v: wasV, eps: .003);
        } else {
          _rev = false;
          _dir = b > a ? 1 : -1;
          _at = press == null || _size.isEmpty ? .8 : (press.dy / _size.height).clamp(0.0, 1.0);
          _t.value = 0;
          _startAfterFrame(s, _Kind.slide, 1.05, Spr.tab, v: 1.2);
        }
      }
    } else if (_edging) {
      // let go from the edge: the page slides on to the right with the finger's speed
      _takeShot(from);
      _kind = _Kind.edgeOut;
      _forget(from);
      springTo(_t, -.06, Spr.sink, v: _edgeV, eps: .003);
    } else if (b < 0 && (a >= 0 || app.cameFrom[from] != s)) {
      // (a page opened from a page opens too; going back to the page it came from closes)
      final back = turned([_Kind.sink, _Kind.unzoom]);
      final o = back && wasK == _Kind.unzoom ? _from : tap;
      _from = o;
      _kind = o != null ? _Kind.zoom : _Kind.rise;
      if (o != null) {
        final seed = back ? _top.seed : _seedOf(from, o);
        if (identical(seed, _going)) _going = null;
        if (!identical(_origins[s]?.$3, seed)) _origins[s]?.$3?.dispose();
        _origins[s] = (o, from, seed);
      }
      if (back) {
        // caught while closing: it opens again from where it is, with its speed
        _t.value = wasT.clamp(0.0, 1.0);
        springTo(_t, 1.04, Spr.rise, v: wasV, eps: .003);
      } else {
        _t.stop();
        _t.value = 0;
        _startAfterFrame(s, _kind, 1.04, Spr.rise, v: 1.3);
      }
      Hx.open();
    } else if (a < 0) {
      // a page closes back (to a tab screen or to the page that opened it): into its button when it has one
      _takeShot(from);
      final back = turned([_Kind.rise, _Kind.zoom]);
      final og = _origins.remove(from);
      final o = back ? (wasK == _Kind.zoom ? _from : null) : (og != null && og.$2 == s ? og.$1 : null);
      _from = o;
      if (!identical(_going, og?.$3)) _going?.dispose();
      _going = og?.$3;
      _kind = o != null ? _Kind.unzoom : _Kind.sink;
      if (back) {
        _t.value = wasT.clamp(0.0, 1.0);
        springTo(_t, _kind == _Kind.sink ? -.06 : -.04, _kind == _Kind.sink ? Spr.fall : Spr.sink, v: wasV, eps: .003);
      } else {
        _t.stop();
        _t.value = 1;
        _startAfterFrame(
          s,
          _kind,
          _kind == _Kind.sink ? -.06 : -.04,
          _kind == _Kind.sink ? Spr.fall : Spr.sink,
          v: _kind == _Kind.sink ? -.4 : -.6,
        );
      }
      Hx.close();
    } else {
      _kind = _Kind.fade;
      _t.value = 0;
      springTo(_t, 1, Spr.tab, eps: .003);
    }
    _edging = false;
    _edgeOk = false; // (a finger still on the edge holds nothing any more)
    _edgeV = 0;
    blurLive.value = _kind == _Kind.none;
    // every picture stands on its own painting
    if (_tabbing) {
      // (the sea that drains is on top, the screen it leaves under it)
      final off = _kind == _Kind.drain || _kind == _Kind.slide && _rev;
      final over = off ? from : s, under = off ? s : from;
      _low.ground = skyGround(context, _size, SkyCtl.modeOf(under), bare: SkyCtl.bareOf(under));
      _top.ground = skyGround(context, _size, SkyCtl.modeOf(over), bare: SkyCtl.bareOf(over));
    } else {
      _low.ground = null;
      // the page that moves: the one opening, or the one leaving
      final page = const [_Kind.zoom, _Kind.rise].contains(_kind) ? s : from;
      _top.ground = const [_Kind.zoom, _Kind.unzoom, _Kind.rise, _Kind.sink, _Kind.edgeOut].contains(_kind)
          ? skyGround(context, _size, 1, bare: SkyCtl.bareOf(page))
          : null;
    }
    _top.fill = Th.themeOf(context).p.cardC.withValues(alpha: 1);
    _top.seed = switch (_kind) { _Kind.zoom => _origins[s]?.$3, _Kind.unzoom => _going, _ => null };
    setState(() {});
    _snapSync();
    _apply();
  }

  /// lays this frame's looks on the two places (no rebuild: only the two pictures are drawn again)
  void _apply() {
    _applyLook();
    _topTouch.value = !(_kind == _Kind.zoom || _kind == _Kind.rise) || _t.value >= .85;
    final tr = stageTrace;
    if (tr != null && _kind != _Kind.none) {
      tr.add((_kind.name, _top.clip?.outerRect ?? _top.dst ?? (Offset.zero & _size), _top.alpha));
    }
  }

  /// how far a tab screen drifts while the edge passes (the same for both, so a move can turn round anywhere)
  static const _drift = .34;

  void _applyLook() {
    final size = _size;
    if (size.isEmpty) return;
    final full = Offset.zero & size, w = size.width;
    final k = _t.value.clamp(0.0, 1.0);
    final inks = landInks(Th.themeOf(context).p, app.bctMode);
    if (_nb != null && _kind == _Kind.none) {
      // the neighbour lies under the screen of the moment; the edge between them is where the finger pulled it
      final x = _drag.value.clamp(-1.0, 1.0), at = x.abs(), next = x < 0;
      final (edge, bands) = landBetween(size, next ? w * (1 - at) : w * at, inks, right: !next, swell: landSwell(at), pull: x.sign, at: _at);
      _top.set(edge: edge, bands: bands, dst: full.shift(Offset(x * w * .3, 0)), groundDst: full, dim: 0);
      _low.set(dst: full.shift(Offset(-x.sign * (1 - at) * w, 0)), groundDst: full);
      return;
    }
    switch (_kind) {
      case _Kind.zoom || _Kind.unzoom:
        growLook(_top, _low, _from ?? full, size, k);
      case _Kind.rise || _Kind.sink:
        riseLook(_top, _low, size, k, inks);
      case _Kind.slide:
        // it comes from its own side: everything behind the edge is the new screen
        final (edge, bands) = landBetween(size, _dir > 0 ? w * (1 - k) : w * k, inks, right: _dir > 0, swell: landSwell(k), pull: -_dir * 1.0, at: _at);
        _top.set(edge: edge, bands: bands, dst: full.shift(Offset(_dir * w * _drift * (1 - k), 0)), groundDst: full);
        _low.set(dst: full.shift(Offset(-_dir * w * _drift * k, 0)), groundDst: full);
      case _Kind.shore || _Kind.drain:
        final (edge, bands) = landRound(_eye, lerpD(16, landReach(_eye, size), k), inks, swell: landSwell(k));
        _top.set(edge: k <= 0 ? Path() : edge, bands: k <= 0 ? const [] : bands, dst: _about(_eye, size, .94 + .06 * k), groundDst: full);
        _low.set(dst: _about(_eye, size, 1 + .05 * k), groundDst: full, dim: .14 * k);
      case _Kind.edgeOut:
        _held(size, k, inks);
      case _Kind.fade:
        _low.reset();
        _top.set(alpha: k);
      case _Kind.none:
        if (_edging) {
          _held(size, k, inks);
        } else if (_drag.value != 0) {
          // past the first or the last screen: it gives a little, like a skin, and nothing shows behind it
          final more = _drag.value.abs() * w * .26;
          _top.set(dst: Rect.fromLTWH(_drag.value > 0 ? 0 : -more, 0, w + more, size.height), stretch: true);
        } else {
          _top.reset();
          _low.reset();
        }
    }
  }

  /// a page held by its left edge: it goes with the finger, land behind it, and the screen under it comes in from the left
  void _held(Size size, double k, (Color, Color) inks) {
    final full = Offset.zero & size, w = size.width;
    final (edge, bands) = landBetween(size, (1 - k) * w, inks, right: true, swell: landSwell(k), pull: 1, at: _at);
    _top.set(edge: edge, bands: bands, dst: full.shift(Offset((1 - k) * w, 0)), groundDst: full);
    _low.set(dst: full.shift(Offset(-w * .24 * k, 0)), groundDst: full, dim: .16 * k);
  }

  // ---------------------------------------------------------------- the pager
  void _pStart(DragStartDetails d) {
    if (NoPager.held || rootIndex(_cur) < 0 || _kind != _Kind.none) return;
    // caught while it still slides: the finger takes the two screens from where they are
    _swipe++;
    _drag.stop();
    if (_nb == null) _drag.value = 0;
    _vt.reset();
  }

  void _pUpdate(DragUpdateDetails d) {
    if (rootIndex(_cur) < 0 || _kind != _Kind.none) return;
    if (NoPager.held && _drag.value == 0) return;
    final w = context.size?.width ?? 400;
    final i = rootIndex(_cur);
    var x = _drag.value + d.delta.dx / w;
    // the first and the last screen give way like rubber
    final roots = tabRoots();
    if ((i == 0 && x > 0) || (i == roots.length - 1 && x < 0)) {
      x = _drag.value + d.delta.dx / w * .35;
      x = x.clamp(-.18, .18);
    }
    _at = (d.localPosition.dy / (context.size?.height ?? 800)).clamp(0.0, 1.0);
    _drag.value = x.clamp(-1.0, 1.0);
    final n = x < 0 ? i + 1 : i - 1;
    final nb = n >= 0 && n < roots.length ? roots[n] : null;
    if (nb != _nb) {
      final first = _nb == null;
      setState(() => _nb = nb);
      blurLive.value = false;
      // each screen slides with its own painting
      _top.ground = skyGround(context, _size, SkyCtl.modeOf(_cur), bare: SkyCtl.bareOf(_cur));
      _low.ground = nb == null ? null : skyGround(context, _size, SkyCtl.modeOf(nb), bare: SkyCtl.bareOf(nb));
      if (first) _prepare(() {});
      _apply();
    }
    pagerPos.value = i - x;
  }

  void _pEnd(DragEndDetails d) {
    if (_nb == null && _drag.value == 0) return;
    final x = _drag.value;
    // let go exactly where it began, or on a stage that already moves on: nothing to spring
    if (x == 0 || rootIndex(_cur) < 0 || _kind != _Kind.none) return _unswipe();
    final w = context.size?.width ?? 400;
    final v = d.velocity.pixelsPerSecond.dx / w;
    final roots = tabRoots();
    final i = rootIndex(_cur);
    var target = 0.0;
    if (_nb != null && (x.abs() > .5 || (v.abs() > .9 && v.sign == x.sign))) target = x.sign;
    final calm = _calm;
    if (target != 0) Hx.tick();
    final me = ++_swipe;
    final ctl = springTo(_drag, target, Spr.glide, v: v, calm: calm);
    void tick() => pagerPos.value = i - _drag.value;

    _drag.addListener(tick);
    ctl.whenCompleteOrCancel(() {
      if (!mounted) return;
      _drag.removeListener(tick);
      if (me != _swipe) return; // the finger took it again, or another screen came
      if (target == 0) return _unswipe();
      final to = roots[(i - target).round().clamp(0, roots.length - 1)];
      _paging = true;
      _drag.value = 0;
      app.go(to);
      // (the app stayed where it was: the two screens part again)
      if (_paging) return _unswipe();
      if (to == 'soul' || to == 'bctstats') Hx.open();
    });
  }

  // ---------------------------------------------------------------- a page held by its left edge
  double _edgeV = 0;
  bool _edgeOk = false;
  void _eStart(DragStartDetails d) {
    _edgeOk =
        rootIndex(_cur) < 0 &&
        d.globalPosition.dx <= 30 &&
        _kind == _Kind.none &&
        !const ['session', 'placement', 'bt', 'hkrun', 'paper'].contains(_cur);
    if (!_edgeOk) return;
    // caught while it still springs back: the finger takes it from where it is
    _edgeN++;
    if (_edging) {
      _t.stop();
    } else {
      _t.value = 1;
    }
    _edging = true;
    _vt.reset();
    blurLive.value = false;
    _top.ground = skyGround(context, _size, 1, bare: SkyCtl.bareOf(_cur));
    _low.ground = skyGround(context, _size, SkyCtl.modeOf(app.backTarget()), bare: SkyCtl.bareOf(app.backTarget()));
    setState(() {});
    _prepare(() {});
    _apply();
  }

  void _eUpdate(DragUpdateDetails d) {
    if (!_edgeOk) return;
    final w = context.size?.width ?? 400;
    _at = (d.localPosition.dy / (context.size?.height ?? 800)).clamp(0.0, 1.0);
    _t.value = (_t.value - d.delta.dx / (w * .9)).clamp(0.0, 1.0);
  }

  void _eEnd(DragEndDetails d) {
    if (!_edgeOk) return;
    _edgeOk = false;
    final w = context.size?.width ?? 400;
    final v = d.velocity.pixelsPerSecond.dx;
    final moved = (1 - _t.value) * w * .9;
    if (moved > 110 || v > 750) {
      _edgeV = -v / (w * .9);
      Hx.close();
      _goBack();
    } else {
      _unedge(v: -v / (w * .9));
    }
  }

  /// the page held by its edge springs back into its place, and rests there
  void _unedge({double v = 0}) {
    final me = ++_edgeN;
    springTo(_t, 1, Spr.bounce, v: v, calm: _calm).whenCompleteOrCancel(() {
      if (!mounted || !_edging || me != _edgeN) return;
      _edging = false;
      blurLive.value = true;
      setState(() {});
      _low.reset();
      _top.reset();
      _gen++;
      _pictured = false;
      _snapSync();
    });
  }

  void _goBack() {
    if (Peek.open) {
      Peek.close();
      return _unedge();
    }
    final before = _cur;
    if (app.backHook != null && app.backHook!()) {
      if (_cur != before) {
        _edging = false;
        return;
      }
      return _unedge();
    }
    app.go(app.backTarget());
    if (_cur == before) _unedge(); // (nowhere to go: the page stays)
  }

  // ---------------------------------------------------------------- drawing
  // one global key per screen: a screen keeps its state while the stage puts it in another place (under, over, at
  // rest); its clocks are held while anything moves
  final _keys = <String, GlobalKey>{};
  Widget _page(String s) {
    final k = widget.keyOf(s);
    // v14 · cepat: always the full screen (inside moving stacks a page once got loose constraints and shrank)
    return SizedBox.expand(
      child: RepaintBoundary(
        key: _keys.putIfAbsent(k, () => GlobalKey(debugLabel: 'screen:$k')),
        child: TickerMode(
          enabled: !_moving,
          child: Arriving(moving: _moving, child: widget.build(s)),
        ),
      ),
    );
  }

  /// a place on the stage: a screen drawn from its picture while anything moves
  Widget _place(MoveLook look, Widget child) => RepaintBoundary(
    child: SnapshotWidget(controller: stageSnap, mode: SnapshotMode.permissive, painter: look, child: child),
  );

  @override
  Widget build(BuildContext context) {
    // blur rests while a swipe or the edge moves pages too
    final moving = _moving;
    if (blurLive.value == moving) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final m = _moving;
        if (mounted && blurLive.value == m) blurLive.value = !m;
      });
    }
    final size = MediaQuery.sizeOf(context);
    if (size != _size) {
      _size = size;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _apply();
      });
    }
    // which screen stands where
    String? low;
    Widget top;
    var topTouch = true, lowTouch = true;
    if (_nb != null && _kind == _Kind.none) {
      low = _nb;
      top = _page(_cur);
    } else if (_kind == _Kind.slide && _rev && _prev != null) {
      low = _cur;
      top = _page(_prev!);
      topTouch = false;
    } else if ((_kind == _Kind.slide || _kind == _Kind.shore) && _prev != null) {
      low = _prev;
      top = _page(_cur);
      lowTouch = false;
    } else if ((_kind == _Kind.zoom || _kind == _Kind.rise) && _prev != null) {
      low = _prev;
      top = _page(_cur);
      lowTouch = false;
    } else if ((_kind == _Kind.sink || _kind == _Kind.unzoom || _kind == _Kind.edgeOut || _kind == _Kind.drain) && _prev != null) {
      // a closing page is only a picture: touches go to the screen under it
      low = _cur;
      final shot = _shot;
      top = shot != null
          ? CustomPaint(painter: ShotPainter(shot, _top), size: Size.infinite)
          : _page(_prev!);
      topTouch = false;
    } else if (_edging) {
      low = app.backTarget();
      top = _page(_cur);
      lowTouch = false;
    } else {
      top = _page(_cur);
    }
    final topIsShot = top is CustomPaint;
    final body = Stack(
      children: [
        if (low != null) IgnorePointer(ignoring: !lowTouch, child: _place(_low, _page(low))),
        ValueListenableBuilder<bool>(
          valueListenable: _topTouch,
          child: topIsShot ? RepaintBoundary(child: SizedBox.expand(child: top)) : _place(_top, top),
          builder: (c, on, child) => IgnorePointer(ignoring: !topTouch || !on, child: child),
        ),
      ],
    );
    final isRoot = rootIndex(_cur) >= 0;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragStart: (d) => isRoot ? _pStart(d) : _eStart(d),
      onHorizontalDragUpdate: (d) => isRoot ? _pUpdate(d) : _eUpdate(d),
      onHorizontalDragEnd: (d) => isRoot ? _pEnd(d) : _eEnd(d),
      child: body,
    );
  }
}

/// v14 · sutra: a view that changes in place over the whole screen (the BCT study screen's home ↔ cards/quiz/words, and since
/// 28 Dec 2026 every page inside a page: Huhu Laoshi's, the statistics', a grammar point, a paper's sections) moves like a
/// page of the stage: the new view grows out of what was tapped and shrinks back into it, or comes up like the ground when
/// nothing is behind it; both drawn from pictures: the old view's last look and the new one's first, over the painting.
/// [depth] says which way: deeper opens (as does another view just as deep), less deep closes
class ZoomSwap extends StatefulWidget {
  final String name;
  final int? depth;
  final Widget child;
  const ZoomSwap({super.key, required this.name, this.depth, required this.child});
  int get _deep => depth ?? (name == 'home' ? 0 : 1);
  @override
  State<ZoomSwap> createState() => _ZoomSwapState();
}

class _ZoomSwapState extends State<ZoomSwap> with SingleTickerProviderStateMixin {
  late final _t = AnimationController.unbounded(vsync: this, value: 1);
  final _key = GlobalKey();
  final _snap = SnapshotController();
  final _low = MoveLook(), _top = MoveLook();
  ui.Image? _old;
  Rect? _from;
  // what each open view grew from: its place, how deep the view lies, the button as it looked
  final _origins = <String, (Rect, int, ui.Image?)>{};
  bool _open = true, _moving = false, _held = false;
  int _gen = 0;
  final _touch = ValueNotifier<bool>(true);
  Size _size = Size.zero;

  @override
  void initState() {
    super.initState();
    _t.addListener(_apply);
    _t.addStatusListener((st) {
      if ((st == AnimationStatus.completed || st == AnimationStatus.dismissed) && _moving && !_t.isAnimating) _rest();
    });
  }

  @override
  void dispose() {
    _hold(false, defer: true);
    _t.dispose();
    _touch.dispose();
    _old?.dispose();
    _top.seed?.dispose();
    for (final o in _origins.values) {
      if (!identical(o.$3, _top.seed)) o.$3?.dispose();
    }
    _snap.dispose();
    _low.dispose();
    _top.dispose();
    super.dispose();
  }

  void _hold(bool on, {bool defer = false}) {
    if (on == _held) return;
    _held = on;
    final delta = on ? 1 : -1;
    if (defer) {
      WidgetsBinding.instance.addPostFrameCallback((_) => blurHold.value += delta);
    } else {
      blurHold.value += delta;
    }
  }

  /// the button's own picture, cut out of the old view's
  ui.Image? _seedOf(ui.Image all, Rect r) {
    if (app.lowRam) return null;
    final d = MediaQuery.devicePixelRatioOf(context);
    final rec = ui.PictureRecorder();
    Canvas(rec).drawImage(all, Offset(-r.left * d, -r.top * d), Paint());
    final pic = rec.endRecording();
    try {
      return pic.toImageSync((r.width * d).round(), (r.height * d).round());
    } catch (_) {
      return null;
    } finally {
      pic.dispose();
    }
  }

  void _seed(ui.Image? img) {
    final was = _top.seed;
    if (identical(was, img)) return;
    _top.seed = img;
    if (!_origins.values.any((o) => identical(o.$3, was))) was?.dispose();
  }

  @override
  void didUpdateWidget(ZoomSwap old) {
    super.didUpdateWidget(old);
    if (old.name == widget.name) return;
    // (a screen that is itself still arriving, or lies under another: its view changes unseen)
    final calm = calmOf(context) || Arriving.on(context) || !TickerMode.valuesOf(context).enabled;
    _open = widget._deep >= old._deep;
    final box = context.findRenderObject();
    final size = box is RenderBox && box.hasSize ? box.size : Size.zero;
    // the old view as it last looked
    _old?.dispose();
    _old = null;
    final rb = _key.currentContext?.findRenderObject();
    if (!calm && rb is RenderRepaintBoundary && rb.attached && rb.hasSize && !size.isEmpty) {
      try {
        _old = rb.toImageSync(pixelRatio: MediaQuery.devicePixelRatioOf(context));
      } catch (_) {
        _old = null;
      }
    }
    if (_open) {
      // the tile it grows out of (kept for the way back)
      final r = TapOrigin.take();
      Rect? loc;
      if (r != null && box is RenderBox && box.hasSize) {
        final full = Offset.zero & size;
        loc = box.globalToLocal(r.topLeft) & r.size;
        loc = loc.width < 32 || loc.height < 24 || !full.overlaps(loc) || loc.width * loc.height > full.width * full.height * .5 ? null : loc.intersect(full);
      }
      _from = loc;
      final was = _origins.remove(widget.name);
      if (!identical(was?.$3, _top.seed)) was?.$3?.dispose();
      final img = loc == null || _old == null ? null : _seedOf(_old!, loc);
      if (loc != null) _origins[widget.name] = (loc, widget._deep, img);
      _seed(img);
    } else {
      final o = _origins.remove(old.name);
      _from = o?.$1;
      final was = _top.seed;
      _top.seed = o?.$3;
      if (!identical(was, o?.$3) && !_origins.values.any((x) => identical(x.$3, was))) was?.dispose();
      // (views passed over on the way back are gone too)
      _origins.removeWhere((_, x) {
        if (x.$2 <= widget._deep) return false;
        if (!identical(x.$3, _top.seed)) x.$3?.dispose();
        return true;
      });
    }
    if (_old == null) {
      _rest(notify: false, deferHold: true);
      return;
    }
    _size = size;
    _moving = true;
    _low.ground = null;
    _top.ground = skyGround(context, size, sky.m.value, bare: sky.bare.value);
    _top.fill = Th.themeOf(context).p.cardC.withValues(alpha: 1);
    _t.stop();
    _t.value = _open ? 0 : 1;
    final to = _open ? 1.04 : (_from != null ? -.04 : -.06);
    final spr = _open ? Spr.rise : (_from != null ? Spr.sink : Spr.fall);
    // frame 1 builds the new view (unseen: it opens from nothing, or lies under the old picture); after it, blur
    // rests and the views are pictured (frame 2); after that the move starts
    final gen = ++_gen;
    if (!stagePrepare) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _moving && gen == _gen) _hold(true);
      });
      _snap.allowSnapshotting = true;
      springTo(_t, to, spr, v: _open ? 1.3 : -.4, eps: .003);
      _apply();
      _open ? Hx.open() : Hx.close();
      return;
    }
    // (views that change again on the way are pictured anew)
    _snap.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_moving || gen != _gen) return;
      _hold(true);
      _snap.allowSnapshotting = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_moving || gen != _gen || _t.isAnimating) return;
        springTo(_t, to, spr, v: _open ? 1.3 : -.4, eps: .003);
      });
      WidgetsBinding.instance.ensureVisualUpdate();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
    _apply();
    _open ? Hx.open() : Hx.close();
  }

  void _rest({bool notify = true, bool deferHold = false}) {
    _moving = false;
    _touch.value = true;
    _hold(false, defer: deferHold);
    _snap.allowSnapshotting = false;
    _old?.dispose();
    _old = null;
    _seed(null);
    _low.reset();
    _top.reset();
    if (notify && mounted) setState(() {});
  }

  void _apply() {
    _touch.value = !_moving || !_open || _t.value >= .85;
    if (!_moving || _size.isEmpty) return;
    final size = _size;
    final k = _t.value.clamp(0.0, 1.0);
    final r = _from;
    if (_t.isAnimating && (_open ? _t.value >= 1 : _t.value <= 0)) {
      _t.stop();
      _rest();
      return;
    }
    if (r != null) {
      growLook(_top, _low, r, size, k);
    } else {
      riseLook(_top, _low, size, k, landInks(Th.themeOf(context).p, app.bctMode));
    }
  }

  @override
  Widget build(BuildContext context) {
    final old = _old;
    final moving = _moving && old != null;
    // the live view: over the old picture when it opens, under it when it closes
    final live = Positioned.fill(
      key: const ValueKey('live'),
      child: ValueListenableBuilder<bool>(
        valueListenable: _touch,
        builder: (c, on, child) => IgnorePointer(ignoring: !on, child: child),
        child: RepaintBoundary(
          child: SnapshotWidget(
            controller: _snap,
            mode: SnapshotMode.permissive,
            painter: moving && _open ? _top : _low,
            child: RepaintBoundary(
              key: _key,
              child: TickerMode(
                enabled: !moving,
                child: Arriving(moving: moving, child: KeyedSubtree(key: ValueKey(widget.name), child: widget.child)),
              ),
            ),
          ),
        ),
      ),
    );
    return Stack(
      children: [
        if (moving && _open)
          Positioned.fill(
            key: const ValueKey('under'),
            child: IgnorePointer(child: CustomPaint(painter: ShotPainter(old, _low))),
          ),
        live,
        if (moving && !_open)
          Positioned.fill(
            key: const ValueKey('over'),
            child: IgnorePointer(child: CustomPaint(painter: ShotPainter(old, _top))),
          ),
      ],
    );
  }
}
