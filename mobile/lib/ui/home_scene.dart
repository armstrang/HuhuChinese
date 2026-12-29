/// Home's scene (Josh, 26-27 Dec 2026: "It's best sih, dan terapkan di thema lainnya"): the word orb is the sun or moon
/// rising behind flat mountains (HSK), or the rank tower stands in its town (BCT); a road with the chapters' stones runs
/// from the ground up to the pavilion on the last peak. On the ground the chapter and its one button; on a sheet of
/// paper over it the day's words and the four practices.
///
/// Only the scenery gives way: the sheet and the ground keep their own height, the sun, the hills and the road take what
/// is left (from 640 dp high phones up). Taller content (large text) scrolls.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../app/app.dart';
import '../app/syllabus_i18n.dart';
import '../app/laoshi_i18n.dart';
import '../i18n/l10.dart';
import 'backup_sheet.dart' show bkCloudLabel;
import 'downloads.dart' show DownloadBtn;
import 'calm_kit.dart' show QuietLink, CutBar, GroundZone, HuhuFace, TwoBtn;
import 'flat.dart';
import 'glass.dart';
import 'home14.dart' show BctLevelSwitch, WorldSwitch, homeBig;
import 'huhu_tour_overlay.dart';
import 'icons.dart' show I, Icon2, svgPath;
import 'kit.dart' show Steps;
import 'motion.dart';
import 'recap.dart' show WrapPill;
import 'sky.dart';
import 'splash.dart';
import 'theme.dart';
import 'widgets.dart' show textFits;

/// where everything of the scene stands in a box of [w] x [h]; the ground's edge is at [ground]
class SceneFit {
  final double w, h, top;
  final bool bct;
  const SceneFit(this.w, this.h, this.top, {this.bct = false});
  double get ground => h - 28;
  double get free => ground - (top + 44);

  /// how tall the hills stand
  double get k => (free / 245).clamp(.42, 1.3);
  double get kx => w / 360;
  double fy(double y) => ground + (y - 345) * k + 6;
  double get r => ((free - 26) / 2 * .98).clamp(32.0, math.min(118.0, w * .27));
  Offset get ball => bct ? Offset(w * .42, fy(206)) : Offset(w / 2, math.max(top + 56 + r, fy(250) - r));
  List<Offset> get stones => [
    for (final (x, y) in bct
        ? const [(58.0, 337.0), (112.0, 328.0), (166.0, 338.0), (210.0, 324.0), (186.0, 309.0), (224.0, 300.0), (258.0, 306.0), (288.0, 303.0)]
        : const [(58.0, 337.0), (112.0, 328.0), (166.0, 337.0), (205.0, 318.0), (174.0, 305.0), (214.0, 296.0), (258.0, 297.0), (300.0, 279.0)])
      Offset(x * kx, fy(y)),
  ];

  /// the tower's foot and its scale: under the level switch and Huhu's bubble
  Offset get towerFoot => Offset(w - 60, fy(304));
  double get towerScale => ((fy(304) - (top + 44 + 54 + 46)) / 166).clamp(.42, 1.12);
}

/// a box as tall as it is given and at least [min]: its child may measure itself (an IntrinsicHeight above asks this
/// box, not the child)
class _Room extends SingleChildRenderObjectWidget {
  final double min;
  const _Room({required this.min, required super.child});
  @override
  RenderObject createRenderObject(BuildContext context) => _RRoom(min);
  @override
  void updateRenderObject(BuildContext context, _RRoom r) {
    if (r.min == min) return;
    r
      ..min = min
      ..markNeedsLayout();
  }
}

class _RRoom extends RenderProxyBox {
  double min;
  _RRoom(this.min);
  @override
  double computeMinIntrinsicHeight(double width) => min;
  @override
  double computeMaxIntrinsicHeight(double width) => min;
  @override
  double computeMinIntrinsicWidth(double height) => 0;
  @override
  double computeMaxIntrinsicWidth(double height) => 0;
  @override
  Size computeDryLayout(BoxConstraints c) => c.constrain(Size(c.maxWidth.isFinite ? c.maxWidth : 0, min));
}

class HomeScene extends StatelessWidget {
  final bool bct;

  /// the chapter of now and how many the level has (the stones)
  final int no, of;

  /// the word orb (HSK), as large as the ball
  final Widget Function(double size)? orb;

  /// the rank tower (BCT) at a scale
  final Widget Function(double scale)? tower;
  final String greeting;
  final Widget ground;
  final List<Widget> sheet;
  final double maxW;
  final ScrollController? controller;
  const HomeScene({
    super.key,
    this.bct = false,
    required this.no,
    required this.of,
    this.orb,
    this.tower,
    required this.greeting,
    required this.ground,
    required this.sheet,
    this.maxW = double.infinity,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final mq = MediaQuery.of(context);
    final big = homeBig(context);
    final minH = mq.padding.top + (big ? 200.0 : 226.0);
    Widget column(Widget child) => Center(child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxW), child: child));
    return LayoutBuilder(
      builder: (c, bc) => SingleChildScrollView(
        controller: controller,
        physics: const ClampingScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: bc.maxHeight),
          child: IntrinsicHeight(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _Room(
                    min: minH,
                    child: HomeSceneBox(bct: bct, no: no, of: of, orb: orb, tower: tower, greeting: greeting, maxW: maxW),
                  ),
                ),
                ColoredBox(
                  color: p.sky.ground,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      column(
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 2, 20, 16),
                          child: HuhuTourAnchor(id: bct ? 'bct.hero' : 'home.today', child: Rise(2, child: GroundZone(child: ground))),
                        ),
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(color: p.bg, borderRadius: const BorderRadius.vertical(top: Radius.circular(24))),
                        child: column(
                          Padding(
                            padding: EdgeInsets.fromLTRB(14, 12, 14, mq.padding.bottom + 10 + 54 + 12),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: sheet),
                          ),
                        ),
                      ),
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

}

/// the scenery itself, as tall as its box
class HomeSceneBox extends StatelessWidget {
  final bool bct;
  final int no, of;
  final Widget Function(double size)? orb;
  final Widget Function(double scale)? tower;
  final String greeting;
  final double maxW;
  const HomeSceneBox({super.key, this.bct = false, required this.no, required this.of, this.orb, this.tower, required this.greeting, this.maxW = double.infinity});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (c, b) => _scene(c, SceneFit(b.maxWidth, b.maxHeight, MediaQuery.paddingOf(context).top + 8, bct: bct)),
  );

  Widget _scene(BuildContext context, SceneFit f) {
    final p = Th.pal(context);
    final big = homeBig(context);
    final copy = SyllabusCopy(app.lang);
    final pal = p.flat;
    final small = f.k < .6;
    final ball = f.ball, r = f.r;
    final side = maxW.isFinite ? math.max(12.0, (f.w - maxW) / 2) : 12.0;
    final wrap = app.memo('wrapDue', app.wraps.due);
    final towerTop = f.towerFoot.dy - 166 * f.towerScale;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: RepaintBoundary(child: CustomPaint(painter: _BackPaint(p, pal, f, bct), size: Size.infinite, isComplex: true)),
        ),
        // the hills and the road are the way to the chapter map
        Positioned(
          left: 0,
          right: 0,
          top: f.fy(272),
          bottom: 0,
          child: HuhuTourAnchor(
            id: 'home.syllabus',
            // (not read out: the map's own button stands beside the main one)
            child: ExcludeSemantics(
              child: Press(
                onTap: () => app.go('syllabus'),
                scale: 1,
                label: bct ? copy.titleBct : copy.titleHsk,
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
        if (orb != null)
          Positioned(
            left: ball.dx - r,
            top: ball.dy - r,
            width: r * 2,
            height: r * 2,
            child: ValueListenableBuilder<double>(
              valueListenable: splashOrb,
              builder: (c, o, child) => Opacity(opacity: o.clamp(0.0, 1.0), child: child),
              child: orb!(r * 2),
            ),
          ),
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(child: CustomPaint(painter: _FrontPaint(p, pal, f, bct, no, of), size: Size.infinite, isComplex: true)),
          ),
        ),
        if (tower != null)
          Positioned(
            left: f.towerFoot.dx - 42 * f.towerScale,
            top: towerTop,
            child: tower!(f.towerScale),
          ),
        // who speaks here: Huhu, warm, one tap to him
        if (!(big && small))
          Positioned(
            right: bct ? math.max(14, side) : (small ? 14 : math.max(14, f.w * .08)),
            top: bct ? math.max(f.top + 96, towerTop - 56) : (small ? ball.dy - 23 : math.min(ball.dy + r * .22, f.fy(276) - 72)),
            child: ValueListenableBuilder(
              valueListenable: app.toastV,
              builder: (c, v, child) => IgnorePointer(
                ignoring: v != null,
                child: AnimatedOpacity(opacity: v != null ? 0 : 1, duration: motion(c, MD.base), child: child),
              ),
              child: Rise(1, child: HuhuTourAnchor(id: 'home.realm', child: HuhuBubble(greeting))),
            ),
          ),
        Positioned(
          left: side,
          right: side,
          top: f.top,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const HomeBar(),
              // under Settings: what still has to be downloaded (gone once everything is there)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Align(
                        alignment: bct ? Alignment.topRight : Alignment.topLeft,
                        child: bct ? const BctLevelSwitch() : (wrap != null ? WrapPill(wrap) : const SizedBox.shrink()),
                      ),
                    ),
                  ),
                  const Rise(0, child: DownloadBtn()),
                ],
              ),
            ],
          ),
        ),
        // pulled down: the proverb over the sky
        ValueListenableBuilder<double>(
          valueListenable: sky.pull,
          builder: (c, pull, child) => pull <= 1
              ? const SizedBox.shrink()
              : Positioned(
                  left: 24,
                  right: 24,
                  top: f.top - pull * .44 - 4,
                  child: IgnorePointer(child: Opacity(opacity: ss(36, 96, pull), child: child)),
                ),
          child: Column(
            children: [
              Text('学而时习之 不亦说乎', textAlign: TextAlign.center, style: F.s(17, family: F.hz, w: FontWeight.w700, c: p.sky.skyInk, ls: 2)),
              const SizedBox(height: 3),
              Text(app.t.proverb, textAlign: TextAlign.center, style: F.s(14, c: p.sky.skyInk)),
            ],
          ),
        ),
      ],
    );
  }
}

/// the sky and the sun or moon (its words are the orb's own)
class _BackPaint extends CustomPainter {
  final Pal p;
  final FlatPal f;
  final SceneFit s;
  final bool bct;
  _BackPaint(this.p, this.f, this.s, this.bct) : super(repaint: sky.rise);
  @override
  void paint(Canvas c, Size z) {
    final y = s.ground;
    // (the pull shows what is over the top edge)
    c.drawRect(Rect.fromLTWH(0, -400, z.width, 402), Paint()..color = f.sky0);
    c.drawRect(
      Rect.fromLTWH(0, 0, z.width, z.height),
      Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, y), [f.sky0, f.sky1, f.sky2, f.sky3], const [0, .42, .72, .95]),
    );
    if (p.dark) {
      for (final (x, q, r) in const [(.12, .30, 1.0), (.30, .22, .9), (.41, .15, 1.1), (.55, .24, .8), (.72, .31, 1.0), (.90, .26, 1.1), (.07, .52, .8), (.95, .50, .9)]) {
        c.drawCircle(Offset(z.width * x, y * q), r, Paint()..color = const Color(0xB3FFFFFF));
      }
    }
    final up = (1 - sky.rise.value) * (z.height * .5);
    final at = s.ball + Offset(0, up);
    final r = bct ? math.min(70.0, 70 * s.k) : s.r;
    c
      ..drawCircle(at, r + 15, Paint()..color = f.ball.withValues(alpha: f.ring))
      ..drawCircle(at, r, Paint()..color = f.ball);
  }

  @override
  bool shouldRepaint(_BackPaint o) => o.p != p || o.s.w != s.w || o.s.h != s.h || o.s.top != s.top || o.bct != bct;
}

/// the hills or the town, the road with its stones, and the ground coming up
class _FrontPaint extends CustomPainter {
  final Pal p;
  final FlatPal f;
  final SceneFit s;
  final bool bct;
  final int no, of;
  _FrontPaint(this.p, this.f, this.s, this.bct, this.no, this.of) : super(repaint: sky.rise);

  static const _city1 = [(-4.0, 30.0, 44.0, 0), (30.0, 22.0, 64.0, 1), (56.0, 34.0, 36.0, 3), (94.0, 20.0, 58.0, 2), (118.0, 30.0, 40.0, 0), (152.0, 24.0, 70.0, 1), (180.0, 34.0, 48.0, 3), (218.0, 24.0, 34.0, 0), (246.0, 30.0, 56.0, 0), (330.0, 34.0, 52.0, 3)];
  static const _city2 = [(-6.0, 26.0, 30.0, 3), (22.0, 34.0, 44.0, 0), (60.0, 24.0, 28.0, 2), (88.0, 32.0, 38.0, 0), (124.0, 22.0, 52.0, 1), (150.0, 36.0, 30.0, 0), (190.0, 26.0, 42.0, 3), (222.0, 30.0, 26.0, 0), (338.0, 30.0, 34.0, 0)];

  void _num(Canvas c, String t, Offset at, double size, Color col) {
    final tp = TextPainter(
      text: TextSpan(text: t, style: F.s(size, raw: true, w: FontWeight.w700, c: col, h: 1)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, at - Offset(tp.width / 2, tp.height / 2));
    tp.dispose();
  }

  @override
  void paint(Canvas c, Size z) {
    final rise = sky.rise.value;
    final kx = s.kx, k = s.k;
    c.save();
    c.clipRect(Rect.fromLTRB(0, -400, z.width, z.height + 1));
    // each row a little after the one behind it as the opening ends
    void layer(double delay, void Function() draw) {
      final v = (1 - ((rise - delay) / (1 - delay)).clamp(0.0, 1.2)) * 90;
      c
        ..save()
        ..translate(0, v);
      draw();
      c.restore();
    }

    void hill(double foot, List<(double, double, double)> peaks, Color col) {
      c
        ..save()
        ..scale(kx, 1)
        ..drawPath(ridge(s.fy(foot), peaks, base: z.height + 120, k: k), Paint()..color = col)
        ..restore();
    }

    if (bct) {
      layer(0, () {
        c
          ..save()
          ..scale(kx, 1);
        townRow(c, s.fy(300), _city1, f.city1, k: k, foot: 120);
        c.restore();
      });
      layer(.08, () {
        c
          ..save()
          ..scale(kx, 1);
        townRow(c, s.fy(312), _city2, f.city2, win: f.win, k: k, foot: 120);
        c.restore();
      });
      c.drawPath(
        Path()
          ..moveTo(-2, z.height + 100)
          ..lineTo(-2, s.fy(318))
          ..cubicTo(40 * kx, s.fy(308), 90 * kx, s.fy(306), 140 * kx, s.fy(312))
          ..cubicTo(190 * kx, s.fy(318), 250 * kx, s.fy(306), 300 * kx, s.fy(302))
          ..cubicTo(330 * kx, s.fy(300), 350 * kx, s.fy(306), z.width + 2, s.fy(304))
          ..lineTo(z.width + 2, z.height + 100)
          ..close(),
        Paint()..color = f.city3,
      );
    } else {
      layer(0, () => hill(306, const [(18, 46, 46), (92, 30, 40), (168, 44, 54), (330, 58, 62)], f.hill1));
      layer(.08, () {
        hill(330, const [(-6, 34, 60), (118, 34, 52), (214, 42, 74), (300, 57, 56), (372, 26, 40)], f.hill2);
        pavilion(c, 300 * kx, s.fy(276), .92 * math.max(k, .75), f.hallWall, f.hallRoof);
      });
      layer(.16, () {
        hill(350, const [(150, 30, 74), (222, 30, 40), (20, 8, 60), (330, 14, 50)], f.hill3);
        if (k > .6) {
          final pc = p.dark ? Color.lerp(f.hill3, Colors.white, .16)! : f.hill3;
          pineTree(c, 330 * kx, s.fy(333), .8, pc);
          pineTree(c, 342 * kx, s.fy(336), 1.05, pc);
          pineTree(c, 318 * kx, s.fy(338), .62, pc);
        }
      });
    }
    // the road grows as the hills arrive
    final st = s.stones;
    final q = through(st);
    final n = (q.length * ss(.45, 1, rise)).round().clamp(0, q.length);
    final road = Paint()..color = f.path.withValues(alpha: bct ? .55 : .5);
    if (n > 1) c.drawPath(ribbon(q.sublist(0, n), 8, bct ? 2 : 1.5), road);
    final numC = bct ? f.numB : f.num;
    for (var i = 1; i < st.length - 1; i++) {
      if (n < i * 26 || (k < .6 && i > 3)) continue;
      if (no + i > of) break;
      final r = const [9.5, 8.7, 8.0, 3.4, 3.0, 2.5][i - 1];
      final at = st[i] - Offset(0, k < .6 ? 7 : 0);
      c.drawCircle(at, r, Paint()..color = f.path);
      if (i <= 3) _num(c, '${no + i}', at, const [11.5, 11.0, 10.5][i - 1], numC);
    }
    // the ground
    final g = p.sky.ground, y = s.ground + 3;
    final w = z.width;
    if (no > 1) {
      final past = Offset(16 * kx, s.fy(342));
      c.drawPath(ribbon([Offset(-20, s.fy(326)), past, st.first], 9, 8), Paint()..color = f.path);
    }
    c.drawPath(
      Path()
        ..moveTo(-2, z.height + 2)
        ..lineTo(-2, y + 10)
        ..cubicTo(40 * kx, y - 16, 92 * kx, y - 12, 140 * kx, y + 5)
        ..cubicTo(188 * kx, y + 22, 238 * kx, y + 32, 292 * kx, y + 20)
        ..cubicTo(320 * kx, y + 14, 340 * kx, y + 4, w + 2, y - 2)
        ..lineTo(w + 2, z.height + 2)
        ..close(),
      Paint()..color = g,
    );
    if (no > 1) {
      final past = Offset(16 * kx, s.fy(342));
      c.drawCircle(past, 9, Paint()..color = f.path);
      c.drawPath(
        Path()..addPolygon([past + const Offset(-3.8, .2), past + const Offset(-1.1, 2.8), past + const Offset(3.8, -2.6)], false),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.1
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = g,
      );
    }
    final now = st.first;
    c
      ..drawCircle(now, 19, Paint()..color = f.path)
      ..drawCircle(now, 15, Paint()..color = g);
    _num(c, '$no', now, no > 9 ? 15 : 17, Colors.white);
    c.restore();
  }

  @override
  bool shouldRepaint(_FrontPaint o) => o.p != p || o.s.w != s.w || o.s.h != s.h || o.s.top != s.top || o.bct != bct || o.no != no || o.of != of;
}

/// HSK | BCT and the four things that are not studying: days in a row, a tea for the maker, the backup, Settings
class HomeBar extends StatelessWidget {
  const HomeBar({super.key});
  @override
  Widget build(BuildContext context) {
    final p0 = Th.of(context).p, p = p0.paper ?? p0;
    final t = app.t;
    final s = app.memo('streak', app.lm.streak);
    final dark = p.dark;
    // a very narrow phone (320 dp): the four stand a little closer; the scenery's half of a small phone lying down has
    // room for three (the tea for the maker waits until the phone stands up)
    final w = MediaQuery.sizeOf(context).width;
    final tight = w < 318, cut = w < 340 && !tight ? 4.0 : 0.0;
    // the smallest phones lying down (568 dp) have room for two: the backup is the first row of Settings (QA R5)
    final two = w < 284;
    Widget btn({required String label, required VoidCallback onTap, required Widget child, double w = 46}) => Press(
      onTap: onTap,
      scale: .9,
      label: label,
      child: SizedBox(width: w - cut, height: 44, child: Center(child: child)),
    );
    return Row(
      children: [
        HuhuTourAnchor(id: 'home.world', child: Rise(0, child: WorldSwitch(bct: app.bctMode))),
        const Spacer(),
        HuhuTourAnchor(
          id: 'home.capsule',
          child: Rise(
            0,
            child: Container(
              height: 44,
              padding: const EdgeInsets.only(left: 3, right: 1),
              decoration: BoxDecoration(color: p.cardC, borderRadius: BorderRadius.circular(22)),
              child: Compact(
                max: 1.1,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    btn(
                      label: L10.text(t.v('streakAria'), [app.fmt(s.days), s.today]),
                      onTap: () => app.openStreak?.call(context),
                      w: 58,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // lit once today has some practice
                            FlatIcon(
                              FI.flame,
                              size: 23,
                              cols: s.today
                                  ? (dark ? (const Color(0xFFFF8A66), const Color(0xFFFFD27A)) : (const Color(0xFFD4452B), const Color(0xFFF7B948)))
                                  : (p.soft.withValues(alpha: .55), p.soft.withValues(alpha: .25)),
                            ),
                            const SizedBox(width: 4),
                            Text(app.fmt(s.days), style: F.s(16, w: FontWeight.w700, c: p.fg, feat: F.tab)),
                          ],
                        ),
                      ),
                    ),
                    if (!tight) btn(label: t.dnAria, onTap: () => app.openDonate?.call(context), child: const FlatIcon(FI.cup, pig: Pig.mal, size: 24)),
                    if (!two) ListenableBuilder(
                      listenable: app.driveSync,
                      builder: (_, _) => btn(
                        label: bkCloudLabel(),
                        onTap: () => app.openBackupSheet?.call(context),
                        child: BkFlat(size: 24, cut: p.cardC),
                      ),
                    ),
                    btn(
                      label: t.setT,
                      onTap: () => app.openSettings?.call(context),
                      child: FlatIcon(FI.gear, size: 23, cols: dark ? (const Color(0xFFCFC4BE), const Color(0xFFCFC4BE)) : (const Color(0xFF5F534D), const Color(0xFF5F534D)), cut: p.cardC),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// the backup's cloud: an arrow up, a tick once it is in Drive, a dot when a backup is due
class BkFlat extends StatelessWidget {
  final double size;
  final Color? cut;
  const BkFlat({super.key, this.size = 24, this.cut});
  @override
  Widget build(BuildContext context) {
    final p0 = Th.of(context).p, p = p0.paper ?? p0;
    final ds = app.driveSync.state;
    final ok = ds.connected && !ds.syncing && ds.lastSyncMs > 0 && !ds.pendingUpload;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        FlatIcon(FI.cloud, pig: Pig.az, size: size),
        CustomPaint(
          size: Size.square(size),
          painter: _CloudMark(cut ?? p.cardC, ok: ok),
        ),
        if (app.bkDue())
          Positioned(
            top: -2,
            right: -4,
            child: Container(
              width: 11,
              height: 11,
              decoration: BoxDecoration(color: const Color(0xFFF2B632), shape: BoxShape.circle, border: Border.all(color: p.cardC, width: 2)),
            ),
          ),
      ],
    );
  }
}

class _CloudMark extends CustomPainter {
  final Color c;
  final bool ok;
  _CloudMark(this.c, {required this.ok});
  @override
  void paint(Canvas canvas, Size z) {
    canvas.scale(z.width / 24);
    canvas.drawPath(
      svgPath(ok ? 'M8.9 13.8l2.300 2.200 4.200-4.500' : 'M12 16.3v-4.6M9.9 13.5l2.1-2.1 2.1 2.1'),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = c,
    );
  }

  @override
  bool shouldRepaint(_CloudMark o) => o.c != c || o.ok != ok;
}

/// Huhu greets by name; a tap opens him (Josh: "sapaan itu penting untuk memberi kesan hangat")
class HuhuBubble extends StatelessWidget {
  final String text;
  const HuhuBubble(this.text, {super.key});
  @override
  Widget build(BuildContext context) {
    final p0 = Th.of(context).p, p = p0.paper ?? p0;
    return Press(
      onTap: () => app.go('laoshi'),
      scale: .96,
      label: '$text ${LaoshiCopy(app.lang).orbSemantics}',
      child: Container(
        height: 46,
        padding: const EdgeInsets.fromLTRB(4, 0, 17, 0),
        decoration: BoxDecoration(color: p.cardC, borderRadius: BorderRadius.circular(23)),
        child: Compact(
          max: 1.08,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const HuhuFace(38),
              const SizedBox(width: 9),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(text, maxLines: 1, style: F.s(16, w: FontWeight.w700, c: p.fg, h: 1.18, ls: -.2)),
                  Text(app.flat.imHuhu, maxLines: 1, style: F.s(12.5, raw: true, w: FontWeight.w500, c: p.soft, h: 1.2)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// what stands on Home's ground: where you are and the goal, the chapter's name as large as it fits, one line (or what
/// waits to be asked again), the lesson's six parts, the main button and the way to the map
class HomeGround extends StatelessWidget {
  final String meta, title;
  final String? aside, asideLabel;
  final VoidCallback? onAside;
  final String? line, waiting;
  final VoidCallback? onWaiting;
  final int segs, done;
  final double? share;
  final String cta;
  final VoidCallback? onGo;
  final bool short;
  const HomeGround({
    super.key,
    required this.meta,
    required this.title,
    this.aside,
    this.asideLabel,
    this.onAside,
    this.line,
    this.waiting,
    this.onWaiting,
    this.segs = 0,
    this.done = 0,
    this.share,
    required this.cta,
    required this.onGo,
    this.short = false,
    this.second,
    this.secondLabel,
    this.lines = 2,
    this.asideBelow = false,
    this.after,
  });

  /// what the smaller button beside the main one does (null here = the Chapter Map, on Home); its label may be null: none
  final (String?, VoidCallback?)? second;
  final String? secondLabel;

  /// how many lines [line] may take
  final int lines;

  /// with large text the aside goes under the button instead of away
  final bool asideBelow;
  final Widget? after;

  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final big = homeBig(context);
    final room = math.min(MediaQuery.sizeOf(context).width, 600) - 40.0;
    TextStyle st(double z) => F.s(z, raw: true, w: FontWeight.w700, c: p.fg, h: 1.2, ls: -.3);
    var z = 26.0;
    if (!textFits(context, title, st(z), room)) z = 24;
    if (!textFits(context, title, st(z), room)) z = 22;
    final a = aside;
    // large text on a short phone: the parts of the lesson say the step by themselves, so the four practices under them
    // stay over the tab bar (the words are still read out)
    final lean = big && line != null && waiting == null && share == null && segs > 0 && MediaQuery.sizeOf(context).height < 720;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(meta, maxLines: 1, overflow: TextOverflow.ellipsis, style: F.s(14, w: FontWeight.w600, c: p.fg, h: 1.3))),
            // large text leaves the goal to Settings, so the button and the practices stay on the screen; it takes the
            // width it needs, the words at the left the rest
            if (a != null && !big)
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: room * .62),
                child: Press(
                  onTap: onAside,
                  scale: .97,
                  label: asideLabel ?? a,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 10),
                    child: Container(
                      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0x80FFFFFF)))),
                      child: Text(a, maxLines: 1, overflow: TextOverflow.ellipsis, style: F.s(14, w: FontWeight.w500, c: p.fg, h: 1.3)),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 2),
        Semantics(header: true, child: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: st(z))),
        const SizedBox(height: 3),
        if (waiting != null)
          Press(
            onTap: onWaiting,
            scale: .98,
            label: waiting,
            child: Container(
              constraints: const BoxConstraints(minHeight: 36),
              margin: const EdgeInsets.symmetric(vertical: 3),
              padding: const EdgeInsets.fromLTRB(10, 5, 12, 5),
              decoration: BoxDecoration(color: p.sky.pc, borderRadius: BorderRadius.circular(18)),
              child: Row(
                children: [
                  const FlatIcon(FI.repeat, size: 20),
                  const SizedBox(width: 8),
                  Expanded(child: Text(waiting!, maxLines: 2, overflow: TextOverflow.ellipsis, style: F.s(14, w: FontWeight.w600, c: p.fg, h: 1.25))),
                  Icon2(I.chevRight, size: 15, color: p.fg, width: 2.2),
                ],
              ),
            ),
          )
        else if (line != null && !lean)
          Text(line!, maxLines: big ? lines + 2 : lines, overflow: TextOverflow.ellipsis, style: F.s(14, c: p.soft, h: 1.4)),
        if (share != null)
          Padding(padding: const EdgeInsets.only(top: 3), child: CutBar(value: share!, cut: .8, color: cream))
        else if (segs > 0)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: lean ? Semantics(label: line, child: Steps.of(segs, done, height: 5)) : Steps.of(segs, done, height: 5),
          ),
        SizedBox(height: short ? 10 : 12),
        if (after != null) Padding(padding: const EdgeInsets.only(bottom: 10), child: after),
        if (second != null)
          TwoBtn(label: cta, onTap: onGo, second: second!.$1, secondLabel: secondLabel, onSecond: second!.$2)
        else
          TwoBtn(label: cta, onTap: onGo, second: app.flat.map, icon: FI.peak, keep: true, secondLabel: SyllabusCopy(app.lang).mapBtn, onSecond: () => app.go('syllabus')),
        if (a != null && big && asideBelow) QuietLink(a, onTap: onAside),
      ],
    );
  }
}
