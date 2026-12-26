/// The drawings of the first lessons: the five things whose picture became a character, the character written over them
/// stroke by stroke, and the two mouths of the look-alike sounds. Drawn in canvas, all our own.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../data/strokes.dart';
import 'theme.dart';

const _ink = Color(0xFF2B211F);

/// the thing itself, in a 100 × 100 box, where its character's strokes will fall
void drawThing(Canvas c, String ch, double size) {
  c.save();
  c.scale(size / 100);
  final f = Paint();
  Paint st(double w, [Color col = _ink]) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..color = col;
  void shape(Path p, Color col, [double w = 1.8]) {
    c.drawPath(p, f..color = col);
    c.drawPath(p, st(w));
  }

  void limb(Path p, double w, Color col) {
    c.drawPath(p, st(w + 3.4));
    c.drawPath(p, st(w, col));
  }

  switch (ch) {
    case '人':
      // someone walking to the left: the long step is the first stroke, the other leg the second
      c.drawOval(const Rect.fromLTWH(18, 86, 66, 6), f..color = const Color(0x1F000000));
      limb(Path()..moveTo(52, 52)..quadraticBezierTo(62, 68, 78, 86), 9, const Color(0xFF3E5F95));
      limb(Path()..moveTo(49, 52)..quadraticBezierTo(42, 70, 24, 86), 9, const Color(0xFF3E5F95));
      limb(Path()..moveTo(50, 32)..lineTo(51, 53), 15, const Color(0xFFD9573A));
      limb(Path()..moveTo(50, 32)..quadraticBezierTo(42, 42, 33, 47), 5.4, const Color(0xFFD9573A));
      limb(Path()..moveTo(52, 32)..quadraticBezierTo(62, 40, 68, 49), 5.4, const Color(0xFFD9573A));
      c.drawCircle(const Offset(50, 17), 10, f..color = const Color(0xFFF3C9A2));
      c.drawCircle(const Offset(50, 17), 10, st(1.8));
      c.drawPath(
        Path()..moveTo(40, 16)..quadraticBezierTo(41, 5, 52, 6)..quadraticBezierTo(62, 8, 60, 18)..quadraticBezierTo(54, 11, 40, 16)..close(),
        f..color = _ink,
      );
    case '山':
      c.drawCircle(const Offset(76, 22), 8, f..color = const Color(0xFFF2B33D));
      shape(Path()..moveTo(6, 84)..quadraticBezierTo(14, 46, 22, 42)..quadraticBezierTo(32, 48, 44, 84)..close(), const Color(0xFF7FA98A));
      shape(Path()..moveTo(56, 84)..quadraticBezierTo(68, 48, 79, 42)..quadraticBezierTo(87, 48, 95, 84)..close(), const Color(0xFF7FA98A));
      shape(Path()..moveTo(26, 84)..quadraticBezierTo(40, 20, 50, 12)..quadraticBezierTo(60, 20, 75, 84)..close(), const Color(0xFF4E8468));
      shape(Path()..moveTo(41.5, 30)..quadraticBezierTo(46, 15, 50, 12)..quadraticBezierTo(55, 16, 59, 30)..lineTo(54, 26)..lineTo(50, 32)..lineTo(46, 26)..close(), Colors.white, 1.5);
      c.drawLine(const Offset(4, 84), const Offset(96, 84), st(2.2));
    case '木':
      for (final (x, y, r) in const [(50.0, 20.0, 15.0), (31.0, 31.0, 14.0), (69.0, 31.0, 14.0), (50.0, 36.0, 15.0)]) {
        c.drawCircle(Offset(x, y), r + 1.1, f..color = _ink);
      }
      for (final (x, y, r) in const [(50.0, 20.0, 14.2), (31.0, 31.0, 13.2), (69.0, 31.0, 13.2), (50.0, 36.0, 14.2)]) {
        c.drawCircle(Offset(x, y), r, f..color = const Color(0xFF5E9E63));
      }
      limb(Path()..moveTo(50, 40)..lineTo(50, 84), 8, const Color(0xFF96683E));
      limb(Path()..moveTo(49, 58)..quadraticBezierTo(38, 74, 20, 82), 4.6, const Color(0xFF96683E));
      limb(Path()..moveTo(51, 58)..quadraticBezierTo(62, 74, 81, 82), 4.6, const Color(0xFF96683E));
    case '水':
      shape(
        Path()..moveTo(43, 6)..cubicTo(58, 24, 36, 40, 45, 58)..cubicTo(50, 72, 42, 82, 38, 92)..lineTo(60, 92)..cubicTo(66, 78, 58, 66, 57, 56)..cubicTo(54, 40, 72, 24, 58, 6)..close(),
        const Color(0xFF6FB0DC),
      );
      c.drawPath(Path()..moveTo(51, 14)..cubicTo(58, 28, 46, 40, 51, 56)..cubicTo(54, 68, 50, 78, 49, 86), st(2, const Color(0xCCFFFFFF)));
      for (final (x, y, a) in const [(24.0, 36.0, -.7), (18.0, 66.0, -.5), (77.0, 34.0, .7), (83.0, 68.0, .5)]) {
        c.save();
        c.translate(x, y);
        c.rotate(a);
        shape(Path()..moveTo(0, -11)..quadraticBezierTo(8, 2, 0, 7)..quadraticBezierTo(-8, 2, 0, -11)..close(), const Color(0xFF9CCBEA));
        c.restore();
      }
    case '口':
      shape(Path()..moveTo(12, 46)..cubicTo(26, 20, 42, 20, 50, 27)..cubicTo(58, 20, 74, 20, 88, 46)..cubicTo(76, 88, 24, 88, 12, 46)..close(), const Color(0xFFD9604F));
      shape(Path()..moveTo(23, 46)..cubicTo(34, 34, 66, 34, 77, 46)..cubicTo(68, 74, 32, 74, 23, 46)..close(), const Color(0xFF6B2420), 1.5);
      c.drawPath(Path()..moveTo(28, 42.5)..cubicTo(38, 36.5, 62, 36.5, 72, 42.5)..lineTo(68, 48)..cubicTo(58, 44, 42, 44, 32, 48)..close(), f..color = Colors.white);
      c.drawPath(Path()..moveTo(34, 62)..cubicTo(42, 52, 58, 52, 66, 62)..cubicTo(58, 69, 42, 69, 34, 62)..close(), f..color = const Color(0xFFEF9A94));
  }
  c.restore();
}

class Thing extends StatelessWidget {
  final String ch;
  final double size;
  const Thing(this.ch, {super.key, required this.size});
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _ThingP(ch));
}

class _ThingP extends CustomPainter {
  final String ch;
  _ThingP(this.ch);
  @override
  void paint(Canvas canvas, Size size) => drawThing(canvas, ch, size.width);
  @override
  bool shouldRepaint(_ThingP o) => o.ch != ch;
}

/// a character written stroke by stroke ([v] 0..1), over its [thing] when it has one; [parts] = how many strokes each
/// colour of [inks] takes (人 and 木 inside 休)
class WrittenHan extends StatelessWidget {
  final String ch;
  final double size, v;
  final String? thing;
  final List<Color> inks;
  final List<int> parts;
  const WrittenHan(this.ch, {super.key, required this.size, required this.v, this.thing, required this.inks, this.parts = const []});
  @override
  Widget build(BuildContext context) {
    final s = app.strokes?[ch];
    if (s == null) {
      // the stroke data is not there: picture first, then the character as type
      return SizedBox.square(
        dimension: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (thing != null) Opacity(opacity: 1 - .8 * v, child: Thing(thing!, size: size)),
            Opacity(
              opacity: v,
              child: Text(ch, textScaler: TextScaler.noScaling, locale: const Locale('zh', 'CN'), style: F.s(size * .84, family: F.hz, w: FontWeight.w700, c: inks.first, h: 1.1)),
            ),
          ],
        ),
      );
    }
    return CustomPaint(size: Size.square(size), painter: _WriteP(s, v, thing, inks, parts));
  }
}

class _WriteP extends CustomPainter {
  final StrokeChar s;
  final double v;
  final String? thing;
  final List<Color> inks;
  final List<int> parts;
  _WriteP(this.s, this.v, this.thing, this.inks, this.parts);

  Color _of(int k) {
    var n = 0;
    for (var i = 0; i < parts.length; i++) {
      n += parts[i];
      if (k < n) return inks[i];
    }
    return inks.last;
  }

  @override
  void paint(Canvas c, Size z) {
    final d = z.width;
    if (thing != null) {
      final a = 1 - .74 * Curves.easeOut.transform(v.clamp(0.0, 1.0));
      if (a < 1) c.saveLayer(Offset.zero & z, Paint()..color = Colors.black.withValues(alpha: a));
      drawThing(c, thing!, d);
      if (a < 1) c.restore();
    }
    if (v <= 0) return;
    // each stroke as long as it is on the paper
    final len = [for (final m in s.medians) math.max(.12, _len(m))];
    final all = len.fold(0.0, (a, b) => a + b);
    var from = 0.0;
    for (var k = 0; k < s.count; k++) {
      final u = ((v * all - from) / len[k]).clamp(0.0, 1.0);
      from += len[k];
      if (u <= 0) break;
      final path = s.buildPath(k, d);
      final paint = Paint()..color = _of(k);
      if (u >= 1) {
        c.drawPath(path, paint);
        continue;
      }
      // the brush runs along the stroke's middle, seen only inside the stroke
      final m = Path()..moveTo(s.medians[k].first.dx * d, s.medians[k].first.dy * d);
      for (final o in s.medians[k].skip(1)) {
        m.lineTo(o.dx * d, o.dy * d);
      }
      c.save();
      c.clipPath(path);
      for (final pm in m.computeMetrics()) {
        c.drawPath(
          pm.extractPath(0, pm.length * u),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = d * .2
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..color = paint.color,
        );
      }
      c.restore();
    }
  }

  static double _len(List<Offset> m) {
    var l = 0.0;
    for (var i = 1; i < m.length; i++) {
      l += (m[i] - m[i - 1]).distance;
    }
    return l;
  }

  @override
  bool shouldRepaint(_WriteP o) => o.s != s || o.v != v || o.thing != thing || o.inks.first != inks.first;
}

/// a mouth from the side: the tongue flat behind the teeth, or its tip up and back
class MouthArt extends StatelessWidget {
  final bool curl;
  final Color line;
  const MouthArt({super.key, required this.curl, required this.line});
  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1.35,
    child: CustomPaint(painter: _MouthP(curl, line)),
  );
}

class _MouthP extends CustomPainter {
  final bool curl;
  final Color line;
  _MouthP(this.curl, this.line);
  @override
  void paint(Canvas c, Size z) {
    c.save();
    c.scale(z.width / 135, z.height / 100);
    final f = Paint();
    Paint st(double w, [Color col = _ink]) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = col;
    // the head in profile, looking left; lips spread for a smile, pushed forward for the curled sounds
    final lip = curl ? -6.0 : 0.0;
    final head = Path()
      ..moveTo(34, -4)
      ..lineTo(30, 14)
      ..quadraticBezierTo(17, 27, 14, 31)
      ..quadraticBezierTo(15, 35, 24, 36)
      ..quadraticBezierTo(17 + lip, 41, 18 + lip, 46)
      ..lineTo(27, 50)
      ..lineTo(19 + lip, 55)
      ..quadraticBezierTo(17 + lip, 62, 26, 65)
      ..quadraticBezierTo(22, 82, 36, 88)
      ..quadraticBezierTo(60, 96, 84, 90)
      ..lineTo(90, 104)
      ..lineTo(140, 104)
      ..lineTo(140, -4)
      ..close();
    c.drawPath(head, f..color = const Color(0xFFF6D3B0));
    c.drawPath(head, st(2));
    // the hollow of the mouth
    final hollow = Path()
      ..moveTo(27, 49)
      ..lineTo(36, 40)
      ..cubicTo(56, 26, 84, 28, 98, 46)
      ..cubicTo(102, 56, 98, 70, 94, 78)
      ..cubicTo(74, 82, 50, 80, 38, 72)
      ..lineTo(34, 58)
      ..close();
    c.drawPath(hollow, f..color = const Color(0xFF7A2E2A));
    // the tongue
    final tongue = curl
        ? (Path()
            ..moveTo(94, 78)
            ..cubicTo(98, 62, 88, 52, 78, 56)
            ..cubicTo(70, 60, 66, 60, 62, 48)
            ..cubicTo(60, 40, 53, 41, 53, 48)
            ..cubicTo(53, 62, 52, 74, 60, 78)
            ..close())
        : (Path()
            ..moveTo(94, 78)
            ..cubicTo(98, 58, 86, 42, 68, 38)
            ..cubicTo(54, 36, 46, 48, 40, 60)
            ..cubicTo(37, 67, 42, 72, 48, 75)
            ..close());
    c.drawPath(tongue, f..color = const Color(0xFFEE8D87));
    c.drawPath(tongue, st(1.6));
    c.drawPath(hollow, st(1.8));
    // teeth
    for (final r in const [Rect.fromLTWH(33, 39, 6, 10), Rect.fromLTWH(33.5, 58, 5.5, 9)]) {
      final t = RRect.fromRectAndRadius(r, const Radius.circular(2));
      c.drawRRect(t, f..color = Colors.white);
      c.drawRRect(t, st(1.3));
    }
    // the breath out of the lips
    for (final dy in const [-5.0, 2.0, 9.0]) {
      c.drawLine(Offset(8 + lip, 50 + dy), Offset(-3 + lip, 50 + dy * 1.5), st(2.2, line));
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_MouthP o) => o.curl != curl || o.line != line;
}
