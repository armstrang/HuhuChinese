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
import 'laoshi.dart' show LaoshiSign;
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
  /// the height of the tower with Laoshi Huhu's sign on its roof; [full] = both at their own size
  final double height;
  final bool small;
  static const full = 236.0;
  const BctTowerMark({super.key, this.height = full, this.small = false});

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
    final th = Th.of(context);
    final p = th.p;
    final pk = skyInkOf(context);
    final t = app.t;
    final i = app.bctInfo;
    // as on Home: a sky halo behind dark ink, a soft shade behind light ink (giok, night)
    final lightInk = pk.fg.computeLuminance() > .5;
    final halo = lightInk ? const Color(0x66000000) : p.sky.sky3.withValues(alpha: .7);
    final shadow = th.low
        ? null
        : [
            Shadow(color: halo, blurRadius: 16),
            Shadow(color: lightInk ? const Color(0x4D000000) : halo, blurRadius: lightInk ? 3 : 2),
          ];
    String line(int solid) {
      if (i.top) return t.brTop;
      if (i.waitExam) return t.brExam(i.examBook.toUpperCase());
      return t.brWords(app.fmt(solid), app.fmt(BctRank.thr[i.rank + 1]));
    }

    // the tower keeps its shape: what the sign takes of the height it gives back in width
    final th0 = widget.height - 40, tw = 120 * th0 / 196;
    final label = '${t.brTitle}: ${rankMeaning(i.rank)}, ${stageName(i.stage)}. ${line(i.solid)}';

    return AnimatedBuilder(
      animation: Listenable.merge([_g, _chip]),
      builder: (c, _) {
        final g = _g.value;
        final growing = _g.value < 1 || _g.isAnimating;
        final prog = growing ? lerpD(_p0, i.prog, g.clamp(0.0, 1.1)) : i.prog;
        final ch = _chip.value;
        final chipOp = _chip.isAnimating ? ss(0, .12, ch) * (1 - ss(.78, 1, ch)) : 0.0;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // the rank, like the realm on Home: its name, the blue 商 seal, its meaning and book
                Expanded(
                  child: Press(
                    onTap: () => openRankPath(context),
                    scale: .97,
                    label: '${t.jnT}. $label',
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  BctRank.names[i.rank],
                                  textScaler: TextScaler.noScaling,
                                  locale: const Locale('zh', 'CN'),
                                  style: F
                                      .s(50, family: F.hz, w: FontWeight.w700, c: pk.fg, h: 1.05, ls: 2)
                                      .copyWith(shadows: shadow),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                rankMeaning(i.rank),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: F.s(14.5, w: FontWeight.w600, c: pk.fg, h: 1.25).copyWith(shadows: shadow),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // the building is Laoshi Huhu's (Josh, 23 Dec 2026); the word city opens from the blue seal
                    Press(
                      onTap: () => app.go('laoshi'),
                      scale: .96,
                      label: '${LaoshiCopy(app.lang).orbSemantics}. $label',
                      child: SizedBox(
                        width: 156,
                        height: widget.height,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: SizedBox(
                                key: _towerKey,
                                width: tw,
                                height: th0,
                                child: ValueListenableBuilder<double?>(
                                  valueListenable: CityHooks.morph,
                                  builder: (c, m, child) => Opacity(opacity: m == null ? 1 : 0, child: child),
                                  child: RepaintBoundary(
                                    child: TweenAnimationBuilder<double>(
                                      // the floors fill from the left the first time the tower is seen
                                      tween: Tween(begin: 0, end: 1),
                                      duration: motion(context, 1200),
                                      curve: Curves.easeOutCubic,
                                      builder: (c, v, _) => CustomPaint(
                                        painter: TowerPainter(
                                          rank: i.rank,
                                          prog: prog,
                                          ink: pk.fg,
                                          wall: p.cardC,
                                          winInk: p.fg,
                                          sky: p.sky,
                                          glow: growing ? math.sin(math.pi * g.clamp(0.0, 1.0)) : 0,
                                          grow: v,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(right: 0, top: 0, child: LaoshiSign(bct: true, small: widget.small)),
                          ],
                        ),
                      ),
                    ),
                    // +n solid words rising from the tower
                    if (chipOp > 0)
                      Positioned(
                        left: -20,
                        right: -20,
                        top: widget.height - th0 + 118 * th0 / 196 - 34 * ss(0, .5, ch) - 30 * ss(.78, 1, ch),
                        child: IgnorePointer(
                          child: Opacity(
                            opacity: chipOp,
                            child: Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                                decoration: BoxDecoration(
                                  color: p.cardC,
                                  borderRadius: BorderRadius.circular(99),
                                  border: Border.all(color: p.line),
                                  boxShadow: sh(p.drop),
                                ),
                                child: Text(
                                  t.gainChip(app.fmt(_gain)),
                                  style: F.s(13, w: FontWeight.w700, c: p.fg),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// the tower itself (prototype): five floors stacked from 实习 at the bottom, the reached ones filled with the theme's
/// ink and lit windows, the current one filled as far as its words go, the ones above as outlines; each floor's name
/// beside it (the current one bold), a paper wall, a roof slab with the sign's posts, a ground line
class TowerPainter extends CustomPainter {
  final int rank;
  final double prog;
  final Color ink; // the sky's: names, poles, ground
  final Color wall, winInk; // the house itself
  final SkyPal sky;
  final double glow; // 0–1: the current floor glowing gold (a gain)
  final double grow; // 0–1: the fill of the current floor coming in
  TowerPainter({
    required this.rank,
    required this.prog,
    required this.ink,
    required this.wall,
    required this.winInk,
    required this.sky,
    this.glow = 0,
    this.grow = 1,
  });

  /// floor [f] (0 = the bottom one) in a tower of size [s] (the prototype's 120 × 196)
  static Rect floorRect(Size s, int f) {
    final kx = s.width / 120, ky = s.height / 196;
    return Rect.fromLTWH(0, (164 - 30 * f) * ky, 64 * kx, 26 * ky);
  }

  static final _tp = <String, TextPainter>{};

  @override
  void paint(Canvas c, Size s) {
    final floors = BctRank.names.length;
    final kx = s.width / 120, ky = s.height / 196;
    final pri = sky.primary;
    final rad = Radius.circular(4 * kx);
    // the sign's two posts, the wall behind the floors
    for (final x in [16.0, 45.0]) {
      c.drawRect(Rect.fromLTWH(x * kx, 0, 3 * kx, 28 * ky), Paint()..color = ink.withValues(alpha: .6));
    }
    c.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(-5 * kx, 34 * ky, 74 * kx, 159 * ky), Radius.circular(7 * kx)),
      Paint()..color = wall.withValues(alpha: .96),
    );
    for (var f = 0; f < floors; f++) {
      final r = floorRect(s, f);
      final rr = RRect.fromRectAndRadius(r, rad);
      final reached = f < rank || (f == rank && rank == floors - 1 && prog >= 1);
      final current = f == rank && !reached;
      final fill = reached ? 1.0 : (current ? (prog.clamp(0.0, 1.0) * grow) : 0.0);
      if (reached) {
        c.drawRRect(rr, Paint()..color = pri.withValues(alpha: .9));
      } else if (current) {
        c.drawRRect(rr, Paint()..color = pri.withValues(alpha: .18));
        if (glow > 0) {
          c.drawRRect(
            RRect.fromRectAndRadius(Rect.fromLTWH(r.left, r.top, r.width * fill, r.height).inflate(4 * glow), rad),
            Paint()
              ..color = sky.goldBar.withValues(alpha: .55 * glow)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
          );
        }
        if (fill > 0) {
          c.drawRRect(
            RRect.fromRectAndRadius(Rect.fromLTWH(r.left, r.top, r.width * fill, r.height), rad),
            Paint()..color = pri,
          );
        }
      } else {
        c.drawRRect(
          rr.deflate(.75),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = winInk.withValues(alpha: .45),
        );
      }
      // seven windows across the floor, lit (the sun's colour) where the floor is filled
      for (var k = 0; k < 7; k++) {
        final wx = [6, 14, 23, 31, 40, 48, 57][k] * kx;
        final wr = RRect.fromRectAndRadius(
          Rect.fromLTWH(r.left + wx, r.top + 10 * ky, 4 * kx, 5 * ky),
          Radius.circular(kx),
        );
        final on = (wx + 2 * kx) / r.width <= fill;
        c.drawRRect(wr, Paint()..color = on ? sky.sun.withValues(alpha: .9) : winInk.withValues(alpha: .3));
      }
      // the floor's name
      final name = BctRank.names[f];
      final key = '$name|$current|${f < rank}|${ink.toARGB32()}|$kx';
      final tp = _tp[key] ??= TextPainter(
        text: TextSpan(
          text: name,
          style: F.s(
            math.max(10.5, (current ? 13 : 11) * kx),
            family: F.hz,
            w: current ? FontWeight.w700 : FontWeight.w500,
            c: ink.withValues(alpha: f <= rank ? 1 : .7),
          ),
          locale: const Locale('zh', 'CN'),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(c, Offset(74 * kx, r.center.dy - tp.height / 2));
    }
    // the roof slab and the ground
    c.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(-9 * kx, 27 * ky, 82 * kx, 9 * ky), Radius.circular(3 * kx)),
      // on a dark sky over a light house the theme's ink would be lost
      Paint()..color = wall.computeLuminance() > .5 && ink.computeLuminance() > .5 ? sky.goldBar : pri,
    );
    c.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(-4 * kx, 192 * ky, 72 * kx, 3 * ky), Radius.circular(1.5 * kx)),
      Paint()..color = ink.withValues(alpha: .3),
    );
  }

  @override
  bool shouldRepaint(TowerPainter o) =>
      o.rank != rank || o.prog != prog || o.ink != ink || o.wall != wall || o.winInk != winInk || o.sky != sky || o.glow != glow || o.grow != grow;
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
