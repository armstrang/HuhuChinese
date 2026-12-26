/// The look since 27 Dec 2026 (Josh: "saya suka dna designnya"): flat scenery that means something, one ground colour a
/// world, two-tone icons. Nothing here has a shadow, a gradient of its own or a texture. The colours of a theme stand
/// in [FlatPal]; the icons and the 13 buildings come from tool/flat/ (tool/make_flat.py).
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'flat_shapes.g.dart';
import 'glass.dart' show Th;
import 'icons.dart' show svgPath;
import 'theme.dart';

export 'flat_shapes.g.dart';

// ---------------------------------------------------------------- shapes
/// one stroke or fill of a flat shape: [c] the colour's place in the list the painter is given, [w] a line's width (0 =
/// filled)
class FOp {
  final int c;
  final String d;
  final double w, rot, cx, cy;
  final bool odd;
  const FOp(this.c, this.d, this.w, {this.rot = 0, this.cx = 0, this.cy = 0, this.odd = false});
}

class FShape {
  final double w, h;
  final List<FOp> ops;
  const FShape(this.w, this.h, this.ops);

  static final _paths = <String, Path>{};
  static Path _path(FOp o) => _paths.putIfAbsent('${o.odd}${o.rot}${o.d}', () {
    var p = svgPath(o.d);
    if (o.rot != 0) {
      final m = Matrix4.translationValues(o.cx, o.cy, 0)
        ..rotateZ(o.rot * math.pi / 180)
        ..translateByDouble(-o.cx, -o.cy, 0, 1);
      p = p.transform(m.storage);
    }
    return p..fillType = o.odd ? PathFillType.evenOdd : PathFillType.nonZero;
  });

  void paint(Canvas c, List<Color> cols) {
    for (final o in ops) {
      final pn = Paint()..color = cols[o.c];
      if (o.w > 0) {
        pn
          ..style = PaintingStyle.stroke
          ..strokeWidth = o.w
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
      }
      c.drawPath(_path(o), pn);
    }
  }
}

/// the four pigments of the icons (indigo, cinnabar, malachite, ochre): the main shape and its lighter partner
enum Pig { az, cin, mal, och }

(Color, Color) pigOf(Pal p, Pig k) => p.dark
    ? switch (k) {
        Pig.az => (const Color(0xFF8DBBF0), const Color(0xFF3D6797)),
        Pig.cin => (const Color(0xFFF5907B), const Color(0xFF8E4335)),
        Pig.mal => (const Color(0xFF74CFB3), const Color(0xFF2F7260)),
        Pig.och => (const Color(0xFFEDBD68), const Color(0xFF87622A)),
      }
    : switch (k) {
        Pig.az => (const Color(0xFF2B5C9E), const Color(0xFFA9C6E8)),
        Pig.cin => (const Color(0xFFBF3B27), const Color(0xFFF0B3A3)),
        Pig.mal => (const Color(0xFF1E7C66), const Color(0xFF9FD3C2)),
        Pig.och => (const Color(0xFFB9741A), const Color(0xFFEFCD90)),
      };

/// a two-tone icon. [on] = it stands on the ground colour: white, its partner half as strong
class FlatIcon extends StatelessWidget {
  final FShape shape;
  final Pig pig;
  final double size;
  final bool on;

  /// what is cut out of the shape shows this (the card's colour)
  final Color? cut;
  final (Color, Color)? cols;
  const FlatIcon(this.shape, {super.key, this.pig = Pig.cin, this.size = 28, this.on = false, this.cut, this.cols});
  @override
  Widget build(BuildContext context) {
    final p = Th.themePal(context);
    final ground = p.isGround;
    final (m, t) = cols ?? (on || ground ? (Colors.white, const Color(0x99FFFFFF)) : pigOf(p, pig));
    return ExcludeSemantics(
      child: CustomPaint(size: Size.square(size), painter: _FlatP(shape, [m, t, cut ?? (on ? p.sky.ground : p.cardC)])),
    );
  }
}

class _FlatP extends CustomPainter {
  final FShape s;
  final List<Color> c;
  _FlatP(this.s, this.c);
  @override
  void paint(Canvas canvas, Size z) {
    canvas.scale(z.width / s.w, z.height / s.h);
    s.paint(canvas, c);
  }

  @override
  bool shouldRepaint(_FlatP o) => o.s != s || o.c[0] != c[0] || o.c[1] != c[1] || o.c[2] != c[2];
}

/// the icon that stands where a hanzi in a coloured box used to (a row's or a tile's key): null = the character itself
/// is what the row is about
(FShape, Pig)? flatOf(String han) => switch (han) {
  '卡' => (FI.cards, Pig.az),
  '问' || '选' || '标' => (FI.quiz, Pig.cin),
  '语' || '法' || '句' || '填' || '拼' => (FI.puzzle, Pig.mal),
  '词' || '识' || '册' => (FI.slips, Pig.och),
  '商' => (FI.coin, Pig.och),
  '写' || '字' || '书' => (FI.pencil, Pig.och),
  '说' || '谈' || '演' || '答' || '简' || '话' => (FI.talk, Pig.cin),
  '声' || '仿' || '跟' || '音' || '复' || '调' => (FI.wave, Pig.mal),
  '听' || '耳' => (FI.ears, Pig.mal),
  '读' || '阅' || '义' || '课' || '记' || '典' || '忆' || '懂' || '学' => (FI.book, Pig.az),
  '考' || '验' || '破' || '试' || '升' => (FI.scroll, Pig.cin),
  '统' || '镜' || '史' => (FI.bars, Pig.az),
  '回' || '再' || '错' || '补' || '练' || '温' => (FI.repeat, Pig.cin),
  '时' || '慢' || '速' || '日' => (FI.clock, Pig.och),
  '看' || '图' || '景' || '形' => (FI.image, Pig.az),
  '路' || '山' || '章' => (FI.peak, Pig.cin),
  '秘' || '难' || '策' => (FI.bulb, Pig.och),
  '云' => (FI.doc, Pig.az),
  '好' || '志' => (FI.flag, Pig.cin),
  '休' || '静' => (FI.moon, Pig.az),
  _ => null,
};

/// a row's sign: the flat icon for [han], else the character in its serif, no box round either
class FlatMark extends StatelessWidget {
  final String han;
  final double size;
  const FlatMark(this.han, {super.key, this.size = 30});
  @override
  Widget build(BuildContext context) {
    final f = flatOf(han);
    if (f != null) return FlatIcon(f.$1, pig: f.$2, size: size);
    final p = Th.themePal(context);
    return SizedBox(
      width: size,
      height: size,
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            han,
            textScaler: TextScaler.noScaling,
            locale: const Locale('zh', 'CN'),
            style: F.s(size * .8, family: F.hz, w: FontWeight.w700, c: p.sky.primary, h: 1.1),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- scenery
/// the silhouette of real peaks, steep near the top with long feet: [peaks] = (x, height, width), foot at [y0]
Path ridge(double y0, List<(double, double, double)> peaks, {double base = 1200, double w = 360, double k = 1}) {
  final p = Path()..moveTo(-4, base);
  for (var x = -4.0; x <= w + 4; x += 3) {
    var h = 0.0;
    for (final (c, hh, ww) in peaks) {
      final e = hh * math.exp(-1.55 * math.pow((x - c).abs() / ww, 1.25));
      h += e * e * e;
    }
    p.lineTo(x, y0 - math.pow(h, 1 / 3) * k);
  }
  return p
    ..lineTo(w + 4, base)
    ..close();
}

/// a curve through the stones (Catmull-Rom)
List<Offset> through(List<Offset> s, {int n = 26}) {
  final out = <Offset>[];
  for (var i = 0; i + 1 < s.length; i++) {
    final p0 = s[math.max(i - 1, 0)], p1 = s[i], p2 = s[i + 1], p3 = s[math.min(i + 2, s.length - 1)];
    double at(double a, double b, double c, double d, double t) =>
        .5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t * t * t);
    for (var k = 0; k < n; k++) {
      final t = k / n;
      out.add(Offset(at(p0.dx, p1.dx, p2.dx, p3.dx, t), at(p0.dy, p1.dy, p2.dy, p3.dy, t)));
    }
  }
  return out..add(s.last);
}

/// a road that narrows from [w0] to [w1] along [q]
Path ribbon(List<Offset> q, double w0, double w1) {
  final l = <Offset>[], r = <Offset>[];
  final n = q.length;
  if (n < 2) return Path();
  for (var i = 0; i < n; i++) {
    final d = q[math.min(i + 1, n - 1)] - q[math.max(i - 1, 0)];
    final len = d.distance == 0 ? 1.0 : d.distance;
    final w = (w0 + (w1 - w0) * math.pow(i / (n - 1), .8)) / 2;
    final nn = Offset(-d.dy / len, d.dx / len) * w;
    l.add(q[i] + nn);
    r.add(q[i] - nn);
  }
  return Path()..addPolygon([...l, ...r.reversed], true);
}

/// a row of town houses, foot at [y]: (x, width, height, roof 0 flat 1 mast 2 gable 3 step)
void townRow(Canvas c, double y, List<(double, double, double, int)> b, Color col, {Color? win, double k = 1, double foot = 80, double lit = 1}) {
  final pn = Paint()..color = col;
  for (final (x, w, h0, r) in b) {
    final h = h0 * k;
    c.drawRect(Rect.fromLTRB(x, y - h, x + w, y + foot), pn);
    if (r == 1) c.drawRect(Rect.fromLTWH(x + w / 2 - 1, y - h - 14 * k, 2, 14 * k), pn);
    if (r == 2) c.drawPath(Path()..addPolygon([Offset(x, y - h), Offset(x + w / 2, y - h - 11 * k), Offset(x + w, y - h)], true), pn);
    if (r == 3) c.drawRect(Rect.fromLTWH(x + w * .25, y - h - 8 * k, w * .5, 9 * k), pn);
    if (win != null && lit > 0) {
      final wp = Paint()..color = win.withValues(alpha: win.a * .85 * lit);
      for (var a = 0; a < (w - 6) ~/ 8; a++) {
        for (var d = 0; d < (h - 8) ~/ 11; d++) {
          if ((x.round() * 7 + a * 13 + d * 29 + w.round()) % 5 > 1) continue;
          c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x + 5 + a * 8, y - h + 7 + d * 11, 3.4, 5), const Radius.circular(.8)), wp);
        }
      }
    }
  }
}

void pineTree(Canvas c, double x, double y, double s, Color col) {
  final p = Paint()..color = col;
  c.drawPath(
    Path()..addPolygon([
      for (final (a, b) in const [(0.0, -22.0), (6.5, -10.0), (3.5, -10.0), (9.0, -1.0), (-9.0, -1.0), (-3.5, -10.0), (-6.5, -10.0)])
        Offset(x + a * s, y + b * s),
    ], true),
    p,
  );
  c.drawRect(Rect.fromLTWH(x - 1.2 * s, y - 2 * s, 2.4 * s, 5 * s), p);
}

final _hallA = svgPath('M-9 0V-9H9V0zM-5.500-14V-19H5.500V-14z');
final _hallB = svgPath('M-15-8.500C-10-9-7-12-6-14.500H6C7-12 10-9 15-8.500V-7H-15zM-10.500-18.500C-6-19-2-22 0-26 2-22 6-19 10.500-18.500V-17H-10.500z');

/// the pavilion on the last peak
void pavilion(Canvas c, double x, double y, double s, Color wall, Color roof) {
  c
    ..save()
    ..translate(x, y)
    ..scale(s)
    ..drawPath(_hallA, Paint()..color = wall)
    ..drawPath(_hallB, Paint()..color = roof)
    ..restore();
}

/// one of the map's 13 buildings, its foot at ([x], [y]) (the middle of its base)
void drawPlace(Canvas c, String kind, double x, double y, double s, List<Color> cols) {
  final sh = flatPlaces[kind] ?? flatPlaces['hall']!;
  c
    ..save()
    ..translate(x - 32 * s, y - 50 * s)
    ..scale(s);
  sh.paint(c, cols);
  c.restore();
}

/// the colours of a building: in the world's own roof when it is open, one faded colour of its hills when it is not
List<Color> placeCols(Pal p, bool bct, {bool lock = false}) {
  final f = p.flat;
  final roof = p.dark ? (bct ? const Color(0xFF6FA3E0) : const Color(0xFFE0705A)) : p.groundOf(bct);
  if (!lock) {
    return p.dark
        ? [const Color(0xFFF6E3C4), roof, const Color(0xFF3A2030), const Color(0xFFFFD98F), const Color(0xFF74CFB3), cream]
        : [cream, roof, bct ? const Color(0xFF27406B) : const Color(0xFF5B3431), const Color(0xFFF3BE5E), const Color(0xFF1E7C66), cream];
  }
  final (w, r, d, l) = f.lock(bct);
  return [w, r, d, l, r, w];
}

/// the wave where a ground begins, its edge near [y]
Path groundWave(double y, double w, double bottom) {
  final k = w / 360;
  return Path()
    ..moveTo(-2, bottom)
    ..lineTo(-2, y + 4)
    ..cubicTo(50 * k, y - 14, 110 * k, y - 8, 170 * k, y + 4)
    ..cubicTo(230 * k, y + 16, 290 * k, y + 14, w + 2, y - 6)
    ..lineTo(w + 2, bottom)
    ..close();
}

/// what stands on the horizon of a page: two rows of hills (HSK) or of the town (BCT), feet at [y]
void horizon(Canvas c, Pal p, double y, double w, {bool bct = false, double k = 1, double lit = 1, FlatPal? f}) {
  final fl = f ?? p.flat;
  c
    ..save()
    ..scale(w / 360, 1);
  if (bct) {
    // (a page's title stands over it: the town is lower than the hills' highest peak)
    k *= .7;
    townRow(c, y - 18, const [(-4, 30, 44, 0), (30, 22, 64, 1), (56, 34, 36, 3), (94, 20, 58, 2), (118, 30, 40, 0), (152, 24, 70, 1), (180, 34, 48, 3), (218, 24, 34, 0), (246, 30, 56, 0), (282, 26, 40, 1), (312, 30, 62, 3), (344, 24, 38, 0)], fl.city1, k: k);
    townRow(c, y - 6, const [(-6, 26, 30, 3), (22, 34, 44, 0), (60, 24, 28, 2), (88, 32, 38, 0), (124, 22, 52, 1), (150, 36, 30, 0), (190, 26, 42, 3), (222, 30, 26, 0), (258, 24, 34, 2), (290, 34, 30, 0), (330, 34, 42, 1)], fl.city2, win: fl.win, k: k, lit: lit);
  } else {
    c
      ..drawPath(ridge(y - 10, const [(40, 52, 60), (190, 34, 50), (320, 62, 62)], base: y + 80, k: k), Paint()..color = fl.hill1)
      ..drawPath(ridge(y + 2, const [(-6, 34, 60), (118, 34, 52), (250, 40, 70), (372, 30, 40)], base: y + 80, k: k), Paint()..color = fl.hill2);
  }
  c.restore();
}

/// a building standing on the ground's edge as a page's own mark
class PlaceMark extends StatelessWidget {
  final String kind;
  final double size;
  final bool lock;
  const PlaceMark(this.kind, {super.key, this.size = 48, this.lock = false});
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p.paper ?? th.p;
    return ExcludeSemantics(
      child: CustomPaint(size: Size(size, size * 52 / 64), painter: _PlaceP(kind, placeCols(p, p.sky.bct, lock: lock))),
    );
  }
}

class _PlaceP extends CustomPainter {
  final String kind;
  final List<Color> cols;
  _PlaceP(this.kind, this.cols);
  @override
  void paint(Canvas c, Size z) => drawPlace(c, kind, z.width / 2, z.height * 50 / 52, z.width / 64, cols);
  @override
  bool shouldRepaint(_PlaceP o) => o.kind != kind || o.cols[0] != cols[0] || o.cols[1] != cols[1];
}

/// one of the map's buildings in front of its sun: the picture of a page that tells something
class SunPlace extends StatelessWidget {
  final String kind;
  final double size;
  const SunPlace(this.kind, {super.key, this.size = 150});
  @override
  Widget build(BuildContext context) {
    final p = Th.themePal(context);
    return ExcludeSemantics(child: CustomPaint(size: Size(size, size), painter: _SunP(kind, p.paper ?? p)));
  }
}

class _SunP extends CustomPainter {
  final String kind;
  final Pal p;
  _SunP(this.kind, this.p);
  @override
  void paint(Canvas c, Size z) {
    final f = p.flat, o = Offset(z.width / 2, z.height / 2), r = z.width / 2;
    c
      ..drawCircle(o, r, Paint()..color = f.ball.withValues(alpha: f.ring))
      ..drawCircle(o, r * .86, Paint()..color = f.ball);
    drawPlace(c, kind, o.dx, o.dy + r * .52, r * 1.24 / 64, placeCols(p, p.sky.bct));
  }

  @override
  bool shouldRepaint(_SunP o) => o.kind != kind || !identical(o.p, p);
}
