/// The flat sky behind every screen (27 Dec 2026): a clear gradient, two rows of hills (HSK) or of the town (BCT), and
/// the page coming up in one wave. Home paints its own tall scene (home_scene.dart); a page with a ground lays it over
/// the hills (calm_kit.dart). Questions get a pale sky that fills half the page, so tone colours read on it.
///
/// One state ([sky]) moves it, all on springs:
/// - [SkyCtl.pull] how far Home is pulled down
/// - [SkyCtl.world] 0 = HSK (hills), 1 = BCT (the town)
/// - [SkyCtl.rise] 0 → 1: the hills come up from below (the opening)
/// - [SkyCtl.dip] 0 → 1 → 0: the sun or moon sets behind the hills while the theme changes (time passes)
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/material.dart';


import 'flat.dart';
import 'glass.dart';
import 'motion.dart';
import 'theme.dart';

class SkyCtl {
  final m = SpringValue(0);
  final pull = SpringValue(0);
  final world = SpringValue(0);
  final rise = SpringValue(1);
  final dip = SpringValue(0);

  /// past the gate (above the clouds): 0 = the valley, 1 = the sea of clouds below, the moon beside the sun
  final gate = SpringValue(0);

  /// while the gate's rite plays, the screens step aside and only the sky shows
  final gating = ValueNotifier<bool>(false);

  /// the extra height a tall screen gives the painting on Home (dp, ≤ 200)
  final ex = ValueNotifier<double>(0);

  /// plan v10.3 (QA): the lesson's step path sits where the cranes and stars fly, and its long titles run under the
  /// sun; there the painting leaves them and the sun's disc out (its soft halo stays), so nothing crosses the text
  final bare = ValueNotifier<bool>(false);

  /// a page to speak on: how tall the ground at the bottom of the window is (its microphone stands there), so the hills
  /// rest right above it and the sky has the room over them. 0 = no such page
  final open = ValueNotifier<double>(0);

  /// a question's page: how far the hills stand under their usual place, so that they never run behind its words
  /// (answer_room.dart tells where the words end)
  final under = SpringValue(0);

  Listenable get all => Listenable.merge([m, pull, world, rise, dip, ex, gate, bare, open, under]);

  /// the screens that hold a question: a pale, taller sky (on the dark themes the night itself), no stars
  static bool bareOf(String screen) =>
      const {'lesson', 'quiz', 'card', 'session', 'ear', 'placement', 'bt', 'shadowing', 'bctshadow', 'hkrun'}.contains(screen);

  /// the mode a screen asks for
  static double modeOf(String screen) => switch (screen) {
    'home' => 0,
    'soul' || 'stats' || 'bctstats' || 'laoshi' => .62,
    _ => 1,
  };

  /// how high the page's wave stands under the status bar on a plain page
  static const foot = 112.0;
}

/// the status bar's height, for pictures of the sky drawn outside the tree
double skyTop = 0;

final sky = SkyCtl();

/// the painting, behind everything
class PaintedSky extends StatelessWidget {
  /// whether Home shows: only there the painting stirs
  final bool live;

  /// the pale, taller sky of a page with one question (a page of its own over the app)
  final bool ask;
  const PaintedSky({super.key, this.live = true, this.ask = false});
  @override
  Widget build(BuildContext context) {
    final th = Th.themeOf(context);
    skyTop = MediaQuery.paddingOf(context).top;
    final calm = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    // v14 · tinta: the painting only stirs (stars, cranes) on Home; elsewhere it is still and is drawn again only
    // when its mode moves, not 30 times a second
    return IgnorePointer(
      child: ValueListenableBuilder<bool>(
        valueListenable: sky.bare,
        builder: (c, pale, child) => AnnotatedRegion<SystemUiOverlayStyle>(
          // the pale sky of a question has the page's own ink
          value: th.p.bars(top: ask || pale ? th.p.fg : th.p.skyInk().fg),
          child: child!,
        ),
        child: RepaintBoundary(
        child: CustomPaint(
          painter: ask
              ? SkyPainter(th.p, low: th.low, still: true, mode: 1, asShell: true, bare: true, open: sky.open)
              : SkyPainter(th.p, low: th.low, still: calm || th.low || !live, open: sky.open),
          size: Size.infinite,
          isComplex: true,
          willChange: true,
        ),
      ),
      ),
    );
  }
}

const _stars = [(.10, 34.0, 1.1), (.27, 22.0, .8), (.41, 58.0, 1.0), (.56, 30.0, .8), (.66, 86.0, 1.2), (.90, 40.0, .9), (.32, 96.0, .7), (.95, 92.0, .8)];

class SkyPainter extends CustomPainter {
  final Pal p;
  final bool low, still;

  /// a fixed mode (a page's own painting while it grows out of its button), else the shared sky's
  final double? mode;

  /// the plain HSK painting whatever the app shows (the home-screen widget's skies): nothing of the town or the gate
  final bool plain;

  /// [asShell] draws the painting exactly as the screen shows it with only the mode given
  final bool asShell;

  /// a picture of a given screen's painting: the pale sky of a question or not (null: the shared sky's)
  final bool? bare;

  /// the ground of a page to speak on ([SkyCtl.open]); a kept picture has none
  final ValueNotifier<double>? open;
  SkyPainter(this.p, {this.low = false, this.still = false, this.mode, this.plain = false, this.asShell = false, this.bare, this.open})
    : super(repaint: Listenable.merge([if (mode == null) sky.all, ?open]));

  /// where the page's wave stands
  static double footOf(Size size, {bool ask = false}) => ask ? size.height * .52 : skyTop + SkyCtl.foot;

  @override
  void paint(Canvas c, Size size) {
    final fixed = mode != null && !asShell;
    final ask = !plain && (bare ?? sky.bare.value);
    final op = ask ? (open?.value ?? 0) : 0.0, under = sky.under.value;
    final kk = plain ? 0.0 : sky.world.value.clamp(0.0, 1.0);
    final rise = fixed ? 1.0 : sky.rise.value;
    final dip = fixed ? 0.0 : sky.dip.value;
    final gt = plain ? 0.0 : sky.gate.value.clamp(0.0, 1.0);
    final f = ask && !p.dark ? p.flat.pale() : p.flat;
    final w = size.width;
    final y = plain ? size.height * .62 : (op > 0 ? size.height - op : footOf(size, ask: ask) + (ask && !fixed ? under.clamp(0.0, size.height * .3) : 0));
    final r = (1 - rise) * 90;
    final skyc = ask && !p.dark ? [f.sky0, f.sky1, f.sky2, f.sky3] : f.skyLow;
    c.save();
    c.clipRect(Offset.zero & size);
    c.drawRect(
      Rect.fromLTWH(0, 0, w, y + 20),
      Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, y), skyc, const [0, .42, .74, 1]),
    );
    if (p.dark && !ask) {
      for (final (sx, sy, sr) in _stars) {
        c.drawCircle(Offset(w * sx, skyTop + sy * .7), sr, Paint()..color = const Color(0x8CFFFFFF));
      }
    }
    // time passes while the theme changes: the sun or moon sets behind the hills and rises again
    if (dip > .01 && !low) {
      c.drawCircle(Offset(w * .5, y - 58 + dip * 80), 30, Paint()..color = f.ball.withValues(alpha: math.min(1, dip * 3)));
    }
    // (never behind a question: its words stand where the crescent would be)
    if (gt > .001 && kk < .5 && !ask) _peaks(c, f, y, w, gt * (1 - kk * 2));
    if (kk < .999) {
      final o = 1 - ss(.35, .6, kk);
      if (o > .01) {
        c.save();
        c.translate(0, r + 60 * (1 - o));
        horizon(c, p, y, w, f: f, k: ask && op == 0 ? .8 : 1);
        c.restore();
      }
    }
    if (kk > .4) {
      final o = ss(.45, .95, kk);
      c.save();
      c.translate(0, r + 70 * (1 - o));
      horizon(c, p, y, w, bct: true, f: f, k: ask && op == 0 ? .8 : 1, lit: ss(.8, 1, kk));
      c.restore();
    }
    c.drawPath(groundWave(y, w, size.height + 2), Paint()..color = plain ? f.hill3 : p.bg);
    c.restore();
  }

  /// past the gate: far peaks over a flat sea of cloud and a crescent beside them
  void _peaks(Canvas c, FlatPal f, double y, double w, double g) {
    final mo = Offset(w * .43, y - 84 + (1 - g) * 40);
    c.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addOval(Rect.fromCircle(center: mo, radius: 13)),
        Path()..addOval(Rect.fromCircle(center: mo + const Offset(6, -4), radius: 11)),
      ),
      Paint()..color = f.ball.withValues(alpha: g),
    );
    final cloud = Paint()..color = Color.lerp(f.sky3, Colors.white, p.dark ? .12 : .5)!.withValues(alpha: g);
    for (final (x, cy, cw) in const [(.12, 40.0, 92.0), (.55, 52.0, 120.0), (.9, 36.0, 84.0)]) {
      c.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(w * x, y - cy + (1 - g) * 50), width: cw, height: 14), const Radius.circular(7)),
        cloud,
      );
    }
  }

  @override
  bool shouldRepaint(SkyPainter o) =>
      o.p != p || o.low != low || o.still != still || o.mode != mode || o.bare != bare || o.plain != plain;
}
