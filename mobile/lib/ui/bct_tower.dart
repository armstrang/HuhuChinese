/// v14 BCT world: the rank tower stands where the orb stands in the HSK world. Five floors, 实习 at the bottom to 董事
/// at the top (`BctRank.names`): floors reached are built and lit, the current floor is lit as far as its solid words
/// go (`BctRankInfo.prog`), the floors above are empty panes; Laoshi Huhu's sign stands on the roof and a tap on the
/// building opens him. Beside it the rank in
/// brush with its meaning and stage; under it a mist band with the four stage bars and what the next rank needs.
///
/// Motion:
/// - the blue seal beside the tab bar turns the tower into the city: its frame grows into the 商海 card while each floor flies on a bow
///   (28 dp) to one of the buildings around the chosen one, a step after the floor below, changing colour on the way;
///   the real city appears under them at .84–.98 and only then lights up from the left (`TowerMorph`);
/// - after a practice that made words solid, a chip "+n" rises from the tower, the floor fills on a spring with a
///   gold glow and the band's count runs up (`BctGain`);
/// - the band and the rank name open the "Jalan niaga" sheet: every rank and what it asks.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/haptics.dart';
import '../app/bct_rank.dart';
import '../app/laoshi_i18n.dart';
import 'bct_stats.dart' show RankSeal, rankMeaning, stageName;
import 'glass.dart';
import 'icons.dart';
import 'motion.dart';
import 'sheet.dart';
import 'theme.dart';
import 'word_city.dart' show CityHooks;

/// what the BCT progress was when a practice began; the tower shows the gain when it comes back
class BctGain {
  static int? solid;
  static double? prog;
  static int? rank;
  static void mark() {
    final i = app.bctInfo;
    solid = i.solid;
    prog = i.prog;
    rank = i.rank;
  }
}

class BctTowerMark extends StatefulWidget {
  /// 1 = the drawing's own size (84 x 166)
  final double scale;
  static const box = Size(84, 166);
  const BctTowerMark({super.key, this.scale = 1});

  /// the tower turns into the city (from the seal beside the tab bar); false when no tower is on the screen
  static bool openCity() {
    final s = _BctTowerMarkState._now;
    if (s == null || !s.mounted) return false;
    s._openCity();
    return true;
  }

  @override
  State<BctTowerMark> createState() => _BctTowerMarkState();
}

class _BctTowerMarkState extends State<BctTowerMark> with TickerProviderStateMixin {
  late final AnimationController _g = AnimationController.unbounded(vsync: this, value: 1);
  late final AnimationController _chip = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));
  static _BctTowerMarkState? _now;
  int _gain = 0;
  double _p0 = 0;
  final _towerKey = GlobalKey();
  Timer? _later;

  @override
  void initState() {
    super.initState();
    _now = this;
  }

  @override
  void dispose() {
    if (_now == this) _now = null;
    _later?.cancel();
    _g.dispose();
    _chip.dispose();
    super.dispose();
  }

  void _checkGain() {
    final s0 = BctGain.solid;
    if (s0 == null) return;
    final i = app.bctInfo;
    final sameRank = BctGain.rank == i.rank;
    final p0 = BctGain.prog ?? i.prog;
    BctGain.solid = null;
    if (i.solid <= s0) return;
    _gain = i.solid - s0;
    _p0 = sameRank ? p0 : 0;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final calm = calmOf(context);
      _g.value = 0;
      _later = Timer(const Duration(milliseconds: 260), () {
        if (!mounted) return;
        Hx.open();
        springTo(_g, 1, Spr.bounce, calm: calm);
      });
      _chip.forward(from: 0);
    });
  }

  void _openCity() {
    final box = _towerKey.currentContext?.findRenderObject() as RenderBox?;
    if (box != null && box.hasSize) {
      TowerMorph.go(context, box.localToGlobal(Offset.zero) & box.size);
    } else {
      app.go('bctstats');
    }
  }

  @override
  Widget build(BuildContext context) {
    _checkGain();
    final p0 = Th.of(context).p, p = p0.paper ?? p0;
    final t = app.t;
    final i = app.bctInfo;
    String line(int solid) {
      if (i.top) return t.brTop;
      if (i.waitExam) return t.brExam(i.examBook.toUpperCase());
      return t.brWords(app.fmt(solid), app.fmt(BctRank.thr[i.rank + 1]));
    }

    final size = BctTowerMark.box * widget.scale;
    final label = '${t.brTitle}: ${rankMeaning(i.rank)}, ${stageName(i.stage)}. ${line(i.solid)}';
    return AnimatedBuilder(
      animation: Listenable.merge([_g, _chip]),
      builder: (c, _) {
        final g = _g.value;
        final growing = _g.value < 1 || _g.isAnimating;
        final prog = growing ? lerpD(_p0, i.prog, g.clamp(0.0, 1.1)) : i.prog;
        final ch = _chip.value;
        final chipOp = _chip.isAnimating ? ss(0, .12, ch) * (1 - ss(.78, 1, ch)) : 0.0;
        return SizedBox.fromSize(
          size: size,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // the building is Huhu Laoshi's (Josh, 23 Dec 2026); the word city opens from the blue seal
              Press(
                onTap: () => app.go('laoshi'),
                scale: .97,
                label: '${LaoshiCopy(app.lang).orbSemantics}. $label',
                child: SizedBox(
                  key: _towerKey,
                  width: size.width,
                  height: size.height,
                  child: ValueListenableBuilder<double?>(
                    valueListenable: CityHooks.morph,
                    builder: (c, m, child) => Opacity(opacity: m == null ? 1 : 0, child: child),
                    child: RepaintBoundary(
                      child: TweenAnimationBuilder<double>(
                        // the floors light up from the left the first time the tower is seen
                        tween: Tween(begin: 0, end: 1),
                        duration: motion(context, 1200),
                        curve: Curves.easeOutCubic,
                        builder: (c, v, _) => CustomPaint(
                          painter: TowerPainter(rank: i.rank, prog: prog * v, cols: p.flat.tower, glow: growing ? math.sin(math.pi * g.clamp(0.0, 1.0)) : 0),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // +n solid words rising from the tower
              if (chipOp > 0)
                Positioned(
                  left: -40,
                  right: -40,
                  top: size.height * .6 - 34 * ss(0, .5, ch) - 30 * ss(.78, 1, ch),
                  child: IgnorePointer(
                    child: Opacity(
                      opacity: chipOp,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                          decoration: BoxDecoration(color: p.cardC, borderRadius: BorderRadius.circular(99), border: Border.all(color: p.line)),
                          child: Text(t.gainChip(app.fmt(_gain)), style: F.s(14, w: FontWeight.w700, c: p.fg)),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// the tower itself, flat: five floors from the first rank at the bottom to the last under the roof. A rank reached has
/// all its windows lit, the rank of now as many as its solid words fill; two poles carry Huhu's sign
class TowerPainter extends CustomPainter {
  final int rank;
  final double prog;
  final List<Color> cols; // wall, eaves, dark window, lit window
  final double glow; // 0-1: the current floor bright (a gain)
  TowerPainter({required this.rank, required this.prog, required this.cols, this.glow = 0});

  /// floor [f] (0 = the bottom one) in a tower of size [s] (the drawing is 84 x 166)
  static Rect floorRect(Size s, int f) {
    final kx = s.width / 84, ky = s.height / 166;
    return Rect.fromLTWH(9 * kx, (166 - 26.0 * (f + 1)) * ky, 66 * kx, 26 * ky);
  }

  @override
  void paint(Canvas c, Size s) {
    c.save();
    c.scale(s.width / 84, s.height / 166);
    final floors = BctRank.names.length;
    final [wall, eave, off, on] = cols;
    final pn = Paint();
    for (final x in const [28.0, 56.0]) {
      c.drawRect(Rect.fromLTWH(x - 1.3, 4, 2.6, 24), pn..color = eave);
    }
    c.drawRect(const Rect.fromLTWH(9, 36, 66, 130), pn..color = wall);
    for (var f = 0; f < floors; f++) {
      final y = 166 - 26.0 * (f + 1);
      final fill = f < rank || (f == rank && rank == floors - 1 && prog >= 1) ? 1.0 : (f == rank ? prog.clamp(0.0, 1.0) : 0.0);
      if (f == rank && glow > 0) c.drawRect(Rect.fromLTWH(9, y, 66, 26), pn..color = on.withValues(alpha: .5 * glow));
      if (f > 0) c.drawRect(Rect.fromLTWH(9, y + 25, 66, 1.6), pn..color = off);
      for (var k = 0; k < 4; k++) {
        // the door takes the middle of the ground floor
        if (f == 0 && (k == 1 || k == 2)) continue;
        final lit = fill > 0 && (fill >= 1 || (k + .5) / 4 <= fill || k == 0);
        c.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(17 + k * 13.4, y + 8, 9, 11), const Radius.circular(1.8)),
          pn..color = lit ? on : off,
        );
      }
    }
    c.drawRRect(RRect.fromRectAndCorners(const Rect.fromLTWH(33, 149, 18, 17), topLeft: const Radius.circular(3), topRight: const Radius.circular(3)), pn..color = eave);
    c.drawPath(
      Path()
        ..moveTo(0, 37)
        ..cubicTo(9, 36, 17, 30, 21, 25)
        ..lineTo(63, 25)
        ..cubicTo(67, 30, 75, 36, 84, 37)
        ..lineTo(84, 40)
        ..lineTo(0, 40)
        ..close(),
      pn..color = eave,
    );
    c.restore();
  }

  @override
  bool shouldRepaint(TowerPainter o) => o.rank != rank || o.prog != prog || o.glow != glow || o.cols != cols;
}

// ---------------------------------------------------------------- the tower becomes the city
class TowerMorph {
  TowerMorph._();
  static OverlayEntry? _entry;
  static final SpringValue _s = SpringValue(0)..addListener(_follow);

  static void _follow() {
    if (_entry != null) CityHooks.morph.value = _s.value;
  }

  static void go(BuildContext context, Rect tower) {
    final ov = Overlay.maybeOf(context, rootOverlay: true);
    if (calmOf(context) || ov == null) {
      app.go('bctstats');
      return;
    }
    final p = Th.of(context).p;
    _end();
    _s.jump(0);
    CityHooks.morph.value = 0;
    _entry = OverlayEntry(
      builder: (_) => DefaultTextStyle(style: _noLine, child: _Morph(tower: tower, p: p)),
    );
    ov.insert(_entry!);
    app.go('bctstats');
    _s.to(1, const Spr(.62, .84), done: _end, eps: .002);
  }

  static void _end() {
    _entry?.remove();
    _entry = null;
    CityHooks.morph.value = null;
  }
}

class _Morph extends StatelessWidget {
  final Rect tower;
  final Pal p;
  const _Morph({required this.tower, required this.p});

  @override
  Widget build(BuildContext context) {
    final cp = p.sky.city;
    final i = app.bctInfo;
    final screen = MediaQuery.sizeOf(context);
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: TowerMorph._s,
        builder: (c, _) {
          final v = TowerMorph._s.value;
          final op = 1 - ss(.84, .98, v);
          if (op <= 0) return const SizedBox.shrink();
          final card = CityHooks.card?.call() ?? Rect.fromLTWH(16, screen.height * .3, screen.width - 32, 236);
          final near = CityHooks.near?.call() ?? const <Rect>[];
          final k = v.clamp(0.0, 1.0);
          final frame = Rect.lerp(tower, card, k)!;
          final radius = lerpD(6, 26, k);
          final floors = <Widget>[];
          for (var f = 0; f < BctRank.names.length; f++) {
            final a = TowerPainter.floorRect(tower.size, f).shift(tower.topLeft);
            final b = f < near.length ? near[f] : Rect.fromCenter(center: card.center, width: 30, height: 60);
            // each floor leaves a step after the one below, on a bow of 28 dp
            final tf = ((v - .05 * f) / .8).clamp(0.0, 1.0);
            final r = Rect.lerp(a, b, tf)!;
            final bow = 28 * math.sin(math.pi * tf);
            final built = f <= i.rank;
            final from = built ? (f.isEven ? cp.bodyA : cp.bodyB) : p.fg.withValues(alpha: .12);
            final to = f.isEven ? cp.bodyA : cp.bodyB;
            floors.add(
              Positioned.fromRect(
                rect: r.shift(Offset(0, -bow)),
                child: DecoratedBox(
                  decoration: BoxDecoration(color: Color.lerp(from, to, tf)),
                  // the dark windows of the building begin to show as it lands
                  child: Opacity(
                    opacity: ss(.5, 1, tf),
                    child: CustomPaint(painter: _DarkWindows(cp.winNew)),
                  ),
                ),
              ),
            );
          }
          return Opacity(
            opacity: op,
            child: Stack(
              children: [
                Positioned.fromRect(
                  rect: frame,
                  child: Opacity(
                    opacity: ss(0, .3, v),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(radius),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [...cp.sky, cp.water.last],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                ...floors,
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DarkWindows extends CustomPainter {
  final Color c;
  _DarkWindows(this.c);
  @override
  void paint(Canvas canvas, Size s) {
    final pt = Paint()..color = c;
    for (var y = 4.0; y < s.height - 4; y += 9) {
      for (var x = 4.0; x < s.width - 4; x += 7) {
        canvas.drawRect(Rect.fromLTWH(x, y, 4.6, 5.6), pt);
      }
    }
  }

  @override
  bool shouldRepaint(_DarkWindows o) => o.c != c;
}

// ---------------------------------------------------------------- 商路 the rank path sheet
void openRankPath(BuildContext context) {
  openSheet(context, (c) => const _RankPath(), name: 'rankpath');
}

class _RankPath extends StatelessWidget {
  const _RankPath();
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final t = app.t;
    final i = app.bctInfo;
    return SheetBody(
      title: t.jnT,
      children: [
        Text(t.jnHint, style: F.s(13.5, c: p.soft, h: 1.4)),
        const SizedBox(height: 12),
        for (var r = BctRank.names.length - 1; r >= 0; r--)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Semantics(
              label:
                  '${BctRank.names[r]} ${rankMeaning(r)}. ${_need(r)}${r == i.rank ? '. ${t.jnHere}' : (r < i.rank ? '. ${t.jnDone}' : '')}',
              child: ExcludeSemantics(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(10, 10, 12, 10),
                  decoration: BoxDecoration(
                    color: r == i.rank ? p.sunk : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: r == i.rank ? const Color(0xFF2B5B8C) : p.line,
                      width: r == i.rank ? 1.6 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      RankSeal(rank: r, size: 46, locked: r > i.rank),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: rankMeaning(r),
                                    style: F.s(15.5, w: FontWeight.w800, c: p.fg),
                                  ),
                                  TextSpan(
                                    text: '  ${BctRank.pinyin[r]}',
                                    style: F.s(12.5, c: p.soft),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(_need(r), style: F.s(13, c: p.soft, h: 1.35)),
                          ],
                        ),
                      ),
                      if (r == i.rank) ...[
                        const SizedBox(width: 8),
                        Column(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(color: Color(0xFF2B5B8C), shape: BoxShape.circle),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              t.jnHere,
                              style: F.s(11.5, w: FontWeight.w700, c: p.fg),
                            ),
                          ],
                        ),
                      ] else if (r < i.rank)
                        Icon2(I.check, size: 18, color: p.good),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  static String _need(int r) {
    final t = app.t;
    if (r == 0) return t.jnStart;
    final w = t.jnWords(app.fmt(BctRank.thr[r]));
    final paper = BctRank.paper[r];
    if (paper.isEmpty) return w;
    return '$w · ${t.jnPaper(paper.toUpperCase(), (BctRank.cut[r] * 100).round())}';
  }
}

/// an overlay's own text style (without one Flutter underlines every line in yellow)
const _noLine = TextStyle(decoration: TextDecoration.none, color: Color(0xFFFFFFFF), fontSize: 14);
