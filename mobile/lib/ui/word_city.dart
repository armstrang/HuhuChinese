/// v14 商海: the BCT world looks outward, at the city you build by the sea of trade. Each topic of the book is one
/// building and each word one window, always the same window: the brighter its lamp, the better the word is known, and a
/// lamp that breathes is solid but due again ("the lamp you owe"). The city lights up from left to right when it opens.
///
/// Touch: slide the city (it glides and stops at a building, the far shore moves at .4× of it); tap a window for its
/// word (the nearest one within 20 dp); hold 300 ms and slide to walk from window to window with a light tick; tap a
/// building to glide to it. The ground under the city tells what is missing for 60 % of the building's lamps
/// and starts practice on it; the row of word buttons lights a window and reads well with a screen reader.
library;

import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../app/app.dart';
import '../app/haptics.dart';
import '../app/bct_engine.dart' show BctEngine;
import '../data/bct.dart';
import '../data/bct_topics.dart';
import 'glass.dart';
import 'live.dart' show lowRoom;
import 'home14.dart' show BctLevelSwitch;
import 'icons.dart';
import 'kit.dart';
import 'motion.dart';
import 'stage.dart';
import 'theme.dart';

// ---------------------------------------------------------------- layout (city space: x along the shore, y down)
class CityB {
  final String topic;
  final List<BctW> words;
  final List<int> st; // per word: 0 new, 1 met, 2 growing, 3 solid
  final List<bool> due;
  final Rect r;
  final int cols, rows;
  CityB(this.topic, this.words, this.st, this.due, this.r, this.cols, this.rows);
  int get solid => st.where((s) => s == 3).length;
  int count(int s) => st.where((x) => x == s).length;
  int get dueN => due.where((d) => d).length;
}

class CityLayout {
  static const px = 13.0, py = 12.5, ww = 10.0, wh = 8.6, pad = 8.0, gap = 20.0, ground = 206.0, height = 232.0, roof = 34.0;
  final List<CityB> b;
  final double width;
  CityLayout(this.b, this.width);

  /// the window of word [i] in building [k]: filled from the bottom row up, left to right
  Rect win(CityB k, int i) {
    final row = i ~/ k.cols, col = i % k.cols;
    return Rect.fromLTWH(k.r.left + pad + col * px, ground - 8 - (row + 1) * py + (py - wh), ww, wh);
  }

  static int stateOf(String h) {
    final bp = app.bprog;
    if (bp.held(h)) return 3;
    if (!bp.seen(h)) return 0;
    return bp.n(h) >= 2 || bp.stab(h) >= 3 ? 2 : 1;
  }

  /// one building per topic, in the book's order of topics; cached until progress changes
  static CityLayout of(String book) => app.memo('city:$book', () {
    final words = app.lm.bct?.wordsOf(book) ?? const <BctW>[];
    final by = <String, List<BctW>>{};
    for (final w in words) {
      (by[w.s.isEmpty ? '—' : w.s] ??= []).add(w);
    }
    final out = <CityB>[];
    var x = 0.0;
    final maxRows = ((ground - roof - 10) / py).floor();
    for (final e in by.entries) {
      final n = e.value.length;
      final cols = math.max(3, math.max((n / maxRows).ceil(), math.sqrt(n / 2.2).ceil()));
      final rows = (n / cols).ceil();
      final w = cols * px + pad * 2 - (px - ww);
      final h = rows * py + 18;
      out.add(
        CityB(
          e.key,
          e.value,
          [for (final w in e.value) stateOf(w.h)],
          [for (final w in e.value) app.bprog.held(w.h) && app.bprog.due(w.h)],
          Rect.fromLTWH(x, ground - h, w, h),
          cols,
          rows,
        ),
      );
      x += w + gap;
    }
    return CityLayout(out, math.max(0, x - gap));
  });

  int nearestBuilding(double x) {
    var best = 0;
    var bd = double.infinity;
    for (var k = 0; k < b.length; k++) {
      final d = (b[k].r.center.dx - x).abs();
      if (d < bd) {
        bd = d;
        best = k;
      }
    }
    return best;
  }

  /// the window nearest [p] within [reach] dp, as (building, word)
  (int, int)? hitWindow(Offset p, {double reach = 20}) {
    (int, int)? best;
    var bd = reach * reach;
    for (var k = 0; k < b.length; k++) {
      final r = b[k].r;
      if (p.dx < r.left - reach || p.dx > r.right + reach) continue;
      for (var i = 0; i < b[k].words.length; i++) {
        final d = (win(b[k], i).center - p).distanceSquared;
        if (d < bd) {
          bd = d;
          best = (k, i);
        }
      }
    }
    return best;
  }
}

/// what a building still needs for 60 % of its lamps
int needFor60(CityB k) => math.max(0, (k.words.length * .6).ceil() - k.solid);

/// what the BCT home's tower needs to turn into this city: where the card is and the buildings around the chosen one
/// (global rects), and the morph's progress (null: none) so the city stays dark until the tower has landed
class CityHooks {
  static final morph = ValueNotifier<double?>(null);
  static Rect? Function()? card;
  static List<Rect> Function()? near;
}

// ---------------------------------------------------------------- the city card
/// the city, and what the page puts round it: the switch between the books, the chosen building on the ground, its words
typedef CityFrame = Widget Function(BuildContext context, {required Widget books, required Widget city, Widget? ground, Widget? words});

class WordCity extends StatefulWidget {
  final CityFrame frame;
  const WordCity({super.key, required this.frame});
  @override
  State<WordCity> createState() => _WordCityState();
}

class _WordCityState extends State<WordCity> with TickerProviderStateMixin {
  String _book = app.bctBook == 'b' ? 'b' : 'a';
  late final AnimationController _off = AnimationController.unbounded(vsync: this);
  int _bi = 0; // the building in the middle
  (int, int)? _sel; // the window shown
  bool _holding = false;
  double _vw = 0;

  // the city's own clock: ripples, the junk, the light-up; asleep 12 s after the last touch
  late final Ticker _ticker = createTicker(_tick);
  final _clock = ValueNotifier<double>(0);
  Duration _last = Duration.zero;
  int _lastTouch = 0;
  double _t0 = 0;

  final _paintKey = GlobalKey();
  bool _wasMorph = false;

  @override
  void initState() {
    super.initState();
    CityHooks.card = _cardRect;
    CityHooks.near = _nearRects;
    _wasMorph = CityHooks.morph.value != null;
    CityHooks.morph.addListener(_morphed);
    WidgetsBinding.instance.addPostFrameCallback((_) => _wake());
  }

  Rect? _cardRect() {
    final b = _paintKey.currentContext?.findRenderObject() as RenderBox?;
    if (b == null || !b.attached || !b.hasSize) return null;
    return b.localToGlobal(Offset.zero) & b.size;
  }

  /// up to five buildings around the one in the middle, in global coordinates
  List<Rect> _nearRects() {
    final card = _cardRect();
    final l = _lay;
    if (card == null || l.b.isEmpty) return const [];
    final int from = (_bi - 2).clamp(0, math.max(0, l.b.length - 5)).toInt();
    return [
      for (var k = from; k < math.min(l.b.length, from + 5); k++) l.b[k].r.shift(card.topLeft - Offset(_off.value, 0)),
    ];
  }

  // the tower has landed: now the city lights up from the left
  void _morphed() {
    final m = CityHooks.morph.value != null;
    if (_wasMorph && !m && mounted) {
      _ticker.stop();
      _clock.value = 0;
      _t0 = 0;
      _wake();
    }
    _wasMorph = m;
  }

  @override
  void dispose() {
    CityHooks.morph.removeListener(_morphed);
    if (CityHooks.card == _cardRect) CityHooks.card = null;
    if (CityHooks.near == _nearRects) CityHooks.near = null;
    _ticker.dispose();
    _off.dispose();
    _clock.dispose();
    super.dispose();
  }

  bool get _calm => calmOf(context);

  void _wake() {
    if (!mounted) return;
    _lastTouch = DateTime.now().millisecondsSinceEpoch;
    if (_calm) {
      _clock.value = 99;
      return;
    }
    if (!_ticker.isActive) {
      _t0 = _clock.value;
      _last = Duration.zero;
      _ticker.start();
    }
  }

  void _tick(Duration el) {
    // ≤30 frames a second is plenty for water and a boat
    if (el - _last < const Duration(milliseconds: 33)) return;
    _last = el;
    if (CityHooks.morph.value != null) {
      _clock.value = 0;
      return;
    }
    _clock.value = _t0 + el.inMicroseconds / 1e6;
    if (DateTime.now().millisecondsSinceEpoch - _lastTouch > 12000 && _clock.value > 2) _ticker.stop();
  }

  CityLayout get _lay => CityLayout.of(_book);

  double _offFor(int k) {
    final l = _lay;
    if (l.b.isEmpty) return 0;
    return l.b[k.clamp(0, l.b.length - 1)].r.center.dx - _vw / 2;
  }

  double get _min => _offFor(0);
  double get _max => _offFor(_lay.b.length - 1);

  void _glideTo(int k, {double v = 0}) {
    final l = _lay;
    if (l.b.isEmpty) return;
    k = k.clamp(0, l.b.length - 1);
    if (k != _bi) {
      Hx.tick();
      setState(() {
        _bi = k;
        if (_sel != null && _sel!.$1 != k) _sel = null;
      });
    }
    springTo(_off, _offFor(k), Spr.glide, v: v, calm: _calm);
    _wake();
  }

  void _setBook(String b) {
    if (b == _book) return;
    setState(() {
      _book = b;
      _sel = null;
      _bi = 0;
    });
    _off.value = _offFor(0);
    _ticker.stop();
    _clock.value = 0;
    _t0 = 0;
    _wake();
  }

  Offset _city(Offset local) => Offset(local.dx + _off.value, local.dy);

  void _pickAt(Offset local, {bool tick = true}) {
    final hit = _lay.hitWindow(_city(local));
    if (hit == null) return;
    if (hit != _sel) {
      if (tick) Hx.tick();
      setState(() => _sel = hit);
    }
  }

  void _tap(Offset local) {
    _wake();
    final c = _city(local);
    final hit = _lay.hitWindow(c);
    if (hit != null) {
      Hx.tick();
      setState(() => _sel = hit);
      if (hit.$1 != _bi) _glideTo(hit.$1);
      return;
    }
    // a building, not a window: glide to it
    final l = _lay;
    for (var k = 0; k < l.b.length; k++) {
      if (l.b[k].r.inflate(6).contains(c)) {
        setState(() => _sel = null);
        _glideTo(k);
        return;
      }
    }
    setState(() => _sel = null);
  }

  // slide: the finger moves the city, past the ends on a rubber band; letting go glides to the building it heads for
  void _dragStart(DragStartDetails d) {
    _off.stop();
    _wake();
  }

  void _dragUpdate(DragUpdateDetails d) {
    if (_holding) return;
    // the raw position follows the finger; past an end it only gives a little
    _raw = (_raw ?? _off.value) - d.delta.dx;
    final r = _raw!;
    final over = r < _min ? r - _min : (r > _max ? r - _max : 0.0);
    _off.value = over == 0 ? r : (over < 0 ? _min : _max) + rubber(over, _vw * .5);
    _lastTouch = DateTime.now().millisecondsSinceEpoch;
  }

  double? _raw;

  void _dragEnd(DragEndDetails d) {
    _raw = null;
    if (_holding) return;
    final v = -(d.primaryVelocity ?? 0);
    final aim = _off.value + v * .22 + _vw / 2;
    _glideTo(_lay.nearestBuilding(aim), v: v);
  }

  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final t = app.t;
    final l = _lay;
    if (_bi >= l.b.length) _bi = 0;
    if (_sel != null && (_sel!.$1 >= l.b.length || _sel!.$2 >= l.b[_sel!.$1].words.length)) _sel = null;
    final cur = l.b.isEmpty ? null : l.b[_bi];
    final solid = l.b.fold(0, (a, k) => a + k.solid), all = l.b.fold(0, (a, k) => a + k.words.length);
    return LayoutBuilder(
      builder: (c, bc) {
        // (a phone lying down: the city has the left half of the screen)
        final vw = lowRoom(c) ? (MediaQuery.sizeOf(c).width * .5).roundToDouble() : MediaQuery.sizeOf(c).width;
        if (vw != _vw) {
          _vw = vw;
          if (!_off.isAnimating) _off.value = _offFor(_bi);
        }
        return widget.frame(
          context,
          books: BctLevelSwitch(book: _book, onPick: _setBook, bare: true),
          ground: cur == null ? null : _ground(l, cur),
          words: cur == null ? null : _words(cur, p),
          // from edge to edge, whatever margin the page's head keeps
          city: SizedBox(
            height: CityLayout.height,
            child: OverflowBox(
              minWidth: vw,
              maxWidth: vw,
              child: NoPager(
                child: RawGestureDetector(
                  behavior: HitTestBehavior.opaque,
                  gestures: {
                    HorizontalDragGestureRecognizer:
                        GestureRecognizerFactoryWithHandlers<HorizontalDragGestureRecognizer>(
                          () => HorizontalDragGestureRecognizer(),
                          (r) => r
                            ..onStart = _dragStart
                            ..onUpdate = _dragUpdate
                            ..onEnd = _dragEnd,
                        ),
                    LongPressGestureRecognizer: GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
                      () => LongPressGestureRecognizer(duration: const Duration(milliseconds: 300)),
                      (r) => r
                        ..onLongPressStart = (d) {
                          _holding = true;
                          _wake();
                          Hx.grab();
                          _pickAt(d.localPosition, tick: false);
                        }
                        ..onLongPressMoveUpdate = (d) {
                          _lastTouch = DateTime.now().millisecondsSinceEpoch;
                          _pickAt(d.localPosition);
                        }
                        ..onLongPressEnd = ((_) {
                          _holding = false;
                        })
                        ..onLongPressCancel = () {
                          _holding = false;
                        },
                    ),
                    TapGestureRecognizer: GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
                      () => TapGestureRecognizer(),
                      (r) => r..onTapUp = (d) => _tap(d.localPosition),
                    ),
                  },
                  child: SizedBox(
                    height: CityLayout.height,
                    width: vw,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          child: Semantics(
                            label:
                                '${t.cityT}, ${t.bsBook(_book.toUpperCase())}: ${t.bstSolid(app.fmt(solid), app.fmt(all))}',
                            // the real city shows as the tower's floors land on it (TowerMorph)
                            child: ValueListenableBuilder<double?>(
                              key: _paintKey,
                              valueListenable: CityHooks.morph,
                              builder: (c, m, child) => Opacity(opacity: m == null ? 1 : ss(.84, .98, m), child: child),
                              child: AnimatedSwitcher(
                                duration: motion(context, MD.ceremony),
                                child: RepaintBoundary(
                                  key: ValueKey(p.key),
                                  child: CustomPaint(
                                    key: const ValueKey('city-paint'),
                                    size: Size.infinite,
                                    painter: _MarketP(l, _off, _clock, _sel, _bi, p.paper ?? p, still: _calm),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (_sel != null) _tip(l, vw, p),
                        Positioned(
                          left: 12,
                          bottom: 4,
                          child: _Arrow(back: true, label: t.cityPrev, onTap: _bi > 0 ? () => _glideTo(_bi - 1) : null),
                        ),
                        Positioned(
                          right: 12,
                          bottom: 4,
                          child: _Arrow(
                            back: false,
                            label: t.cityNext,
                            onTap: _bi < l.b.length - 1 ? () => _glideTo(_bi + 1) : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  String _stateName(int s, bool due) {
    final t = app.t;
    if (due) return t.cityDue;
    return [t.cityNew, t.cityMet, t.cityGrow, t.citySolid][s];
  }

  /// the word of the chosen window, above it (or under it when there is no room), following the city as it moves
  Widget _tip(CityLayout l, double vw, Pal p) {
    final (k, i) = _sel!;
    final b = l.b[k];
    final w = b.words[i];
    return AnimatedBuilder(
      animation: _off,
      builder: (c, child) {
        final r = l.win(b, i).shift(Offset(-_off.value, 0));
        const tw = 184.0, th = 70.0;
        final above = r.top - th - 10 > 4;
        final left = (r.center.dx - tw / 2).clamp(8.0, math.max(8.0, vw - tw - 8)).toDouble();
        return Positioned(left: left, top: above ? r.top - th - 10 : r.bottom + 10, width: tw, child: child!);
      },
      child: IgnorePointer(
        child: AnimatedSwitcher(
          duration: throughIn(context),
          reverseDuration: throughOut(context),
          layoutBuilder: topStack,
          transitionBuilder: fadeThrough,
          child: Container(
            key: ValueKey(w.h),
            padding: const EdgeInsets.fromLTRB(10, 7, 10, 8),
            decoration: BoxDecoration(
              color: p.cardC,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.line),
            ),
            child: Row(
              children: [
                Text(
                  w.h,
                  locale: const Locale('zh', 'CN'),
                  style: F.s(22, family: F.hz, w: FontWeight.w800, c: p.fg),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        w.p,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: F.s(12, c: p.soft),
                      ),
                      Text(
                        BctEngine.meaningOf(w, app.lang),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: F.s(13, w: FontWeight.w700, c: p.fg),
                      ),
                      Text(_stateName(b.st[i], b.due[i]), maxLines: 1, style: F.s(11.5, c: p.soft)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// the chosen building on the ground: which one, how many of its windows are lit, the button
  Widget _ground(CityLayout l, CityB b) => Builder(
    builder: (context) {
      final p = Th.pal(context);
      final t = app.t, f = app.flat;
      final n = b.words.length, need = needFor60(b);
      final small = F.s(16, w: FontWeight.w600, c: p.fg, feat: F.tab);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(f.buildingOf(_bi + 1, l.b.length), style: small)),
              Text(f.solidOf(b.solid, n), style: small),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            bctTopicName(b.topic, app.lang),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: F.s(25, w: FontWeight.w700, c: p.fg, h: 1.2, ls: -.3),
          ),
          const SizedBox(height: 4),
          Text(
            need > 0 ? t.cityNeed(need) : (b.solid == n ? f.cityAll : t.cityLit),
            style: F.s(16, c: p.fg, h: 1.35),
          ),
          const SizedBox(height: 14),
          GoBtn(
            label: f.cityGo,
            wide: true,
            onTap: () {
              app.bctBook = _book;
              app.bctPendingTopic = b.topic;
              app.go('home');
            },
          ),
        ],
      );
    },
  );

  /// the building's words: one button each, its window lights up when chosen
  Widget _words(CityB b, Pal p) => SizedBox(
    height: 48,
    child: NoPager(
      child: ListView.separated(
        key: PageStorageKey('city-words-$_book-$_bi'),
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: b.words.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (c, i) {
          final on = _sel == (_bi, i);
          final w = b.words[i];
          return Semantics(
            button: true,
            selected: on,
            label: '${w.h}, ${w.p}, ${BctEngine.meaningOf(w, app.lang)}, ${_stateName(b.st[i], b.due[i])}',
            child: ExcludeSemantics(
              child: Press(
                onTap: () {
                  setState(() => _sel = (_bi, i));
                  _wake();
                },
                scale: .94,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: on ? p.sky.primary : p.cardC,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: on ? p.sky.primary : p.line),
                  ),
                  child: Text(
                    w.h,
                    locale: const Locale('zh', 'CN'),
                    style: F.s(20, family: F.hz, w: FontWeight.w600, c: on ? p.sky.onPrimary : p.fg),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
}

class _Arrow extends StatelessWidget {
  final bool back;
  final String label;
  final VoidCallback? onTap;
  const _Arrow({required this.back, required this.label, this.onTap});
  @override
  Widget build(BuildContext context) {
    final off = onTap == null;
    return AnimatedOpacity(
      opacity: off ? 0 : 1,
      duration: motion(context, MD.base),
      child: IgnorePointer(
        ignoring: off,
        child: Press(
          onTap: onTap ?? () {},
          label: label,
          ripple: 22,
          child: Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(shape: BoxShape.circle, color: Th.pal(context).cardC),
            child: Icon2(back ? I.back : I.chevRight, size: 19, color: Th.pal(context).fg, width: 2.4),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- painting
/// the city in flat colours over the page's sky: the sun or the moon, the buildings on the water's edge. One colour of
/// light: the brighter a window, the better its word is known (a word that waits for its review breathes)
class _MarketP extends CustomPainter {
  final CityLayout l;
  final AnimationController off;
  final ValueNotifier<double> clock;
  final (int, int)? sel;
  final int at;
  final Pal p;
  final bool still;
  _MarketP(this.l, this.off, this.clock, this.sel, this.at, this.p, {required this.still})
    : super(repaint: Listenable.merge([off, clock]));

  @override
  void paint(Canvas c, Size s) {
    final f = p.flat;
    final t = clock.value, o = off.value;
    const g = CityLayout.ground;
    // the sun or the moon stays where it is while the city slides
    final sun = Offset(s.width * .8, 74);
    c
      ..drawCircle(sun, 42, Paint()..color = f.ball.withValues(alpha: f.ring))
      ..drawCircle(sun, 34, Paint()..color = f.ball);
    // the water the buildings stand by (it goes on under the page's wave)
    c.drawRect(Rect.fromLTWH(0, g, s.width, s.height - g + 60), Paint()..color = f.city2);
    // the buildings in view, their windows lighting up from the left, floor by floor, when the page opens
    final light = still ? 1.0 : ss(.15, 1.45, t);
    final breath = still ? .5 : .5 + .5 * math.sin(t * 2.2);
    final deep = f.groundB;
    final body = Color.lerp(f.city2, deep, .5)!, chosen = Color.lerp(f.city2, deep, .86)!;
    final line = Paint()
      ..color = f.city1.withValues(alpha: .8)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    final wp = Paint();
    for (var k = 0; k < l.b.length; k++) {
      final b = l.b[k];
      final r = b.r.shift(Offset(-o, 0));
      if (r.right < -12 || r.left > s.width + 12) continue;
      final on = k == at;
      final wall = on ? chosen : body;
      _crown(c, r, k, on ? f.tower[1] : Color.lerp(wall, deep, .45)!, wall);
      c.drawRRect(
        RRect.fromRectAndCorners(r, bottomLeft: const Radius.circular(3), bottomRight: const Radius.circular(3)),
        Paint()..color = wall,
      );
      final dark = Color.lerp(wall, p.dark ? Colors.black : deep, p.dark ? .3 : .5)!;
      final vx = (r.left / math.max(1, s.width)).clamp(0.0, 1.0);
      for (var i = 0; i < b.words.length; i++) {
        final floor = (i ~/ b.cols) / math.max(1, b.rows);
        final st = light >= vx * .65 + floor * .3 ? b.st[i] : 0;
        final lit = b.due[i] && st == 3 ? .55 + .35 * breath : const [0.0, .22, .5, 1.0][st];
        wp.color = Color.lerp(dark, f.win, lit)!;
        c.drawRRect(RRect.fromRectAndRadius(l.win(b, i).shift(Offset(-o, 0)), const Radius.circular(1.6)), wp);
      }
      // two strokes on the water for the building over it
      c.drawLine(Offset(r.left + 4, g + 10), Offset(r.right - 4, g + 10), line);
      if (on) c.drawLine(Offset(r.left + r.width * .3, g + 18), Offset(r.right - r.width * .2, g + 18), line);
    }
    // the chosen window
    final s0 = sel;
    if (s0 != null && s0.$1 < l.b.length && s0.$2 < l.b[s0.$1].words.length) {
      final r = l.win(l.b[s0.$1], s0.$2).shift(Offset(-o, 0));
      c.drawRRect(
        RRect.fromRectAndRadius(r.inflate(3.5), const Radius.circular(4)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..color = const Color(0xFFFFF6EA),
      );
    }
  }

  /// the building's roof: wide eaves, a flat roof with a mast, or two steps
  void _crown(Canvas c, Rect r, int k, Color roof, Color wall) {
    final cx = r.center.dx, y = r.top + 1, w = r.width;
    final q = Paint()..color = roof;
    switch ((k * 7) % 3) {
      case 0:
        c.drawPath(
          Path()
            ..moveTo(cx - w / 2 - 8, y)
            ..quadraticBezierTo(cx - w * .36, y - 3, cx - w * .3, y - 14)
            ..lineTo(cx + w * .3, y - 14)
            ..quadraticBezierTo(cx + w * .36, y - 3, cx + w / 2 + 8, y)
            ..close(),
          q,
        );
      case 1:
        c
          ..drawRect(Rect.fromLTWH(cx - 1.2, y - 24, 2.4, 20), q)
          ..drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(r.left - 4, y - 6, w + 8, 7), const Radius.circular(2)), q);
      default:
        c
          ..drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(cx - w * .28, y - 13, w * .56, 14), const Radius.circular(2)), Paint()..color = wall)
          ..drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(r.left - 4, y - 5, w + 8, 6), const Radius.circular(2)), q)
          ..drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(cx - w * .28 - 3, y - 16, w * .56 + 6, 5), const Radius.circular(2)), q);
    }
  }

  @override
  bool shouldRepaint(_MarketP o) => o.l != l || o.sel != sel || o.at != at || !identical(o.p, p) || o.still != still;
}
