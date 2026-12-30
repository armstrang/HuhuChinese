/// The app's icons, drawn from SVG path data (24×24 viewBox, round strokes).
library;

import 'package:flutter/widgets.dart';

final _svgTokRe = RegExp(
  r'([MmLlHhVvCcSsQqTtAaZz])|(-?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?)',
);
final _svgAlphaRe = RegExp(r'^[A-Za-z]$');

/// SVG path data → a Flutter Path (M L H V C S Q T A Z, absolute and relative)
Path svgPath(String d) {
  final p = Path();
  final toks = _svgTokRe.allMatches(d).map((m) => m.group(0)!).toList();
  var i = 0;
  var cmd = '';
  double x = 0, y = 0, sx = 0, sy = 0; // current point, subpath start
  double? cx2, cy2; // last control point (for S/T)
  String last = '';
  bool isNum(String t) => !_svgAlphaRe.hasMatch(t);
  double n() => double.parse(toks[i++]);
  bool flag() {
    // flags may be written without separators ("0 1 1" or "011"); our data always separates them
    return n() != 0;
  }

  while (i < toks.length) {
    if (!isNum(toks[i])) {
      cmd = toks[i++];
    } else if (cmd == 'M') {
      cmd = 'L';
    } else if (cmd == 'm') {
      cmd = 'l';
    }
    final rel = cmd == cmd.toLowerCase() && cmd != 'z' ? true : false;
    final c = cmd.toUpperCase();
    final ox = rel ? x : 0.0, oy = rel ? y : 0.0;
    switch (c) {
      case 'M':
        x = ox + n();
        y = oy + n();
        p.moveTo(x, y);
        sx = x;
        sy = y;
        cx2 = null;
        break;
      case 'L':
        x = ox + n();
        y = oy + n();
        p.lineTo(x, y);
        cx2 = null;
        break;
      case 'H':
        x = ox + n();
        p.lineTo(x, y);
        cx2 = null;
        break;
      case 'V':
        y = oy + n();
        p.lineTo(x, y);
        cx2 = null;
        break;
      case 'C':
        final x1 = ox + n(), y1 = oy + n(), x2 = ox + n(), y2 = oy + n();
        x = ox + n();
        y = oy + n();
        p.cubicTo(x1, y1, x2, y2, x, y);
        cx2 = x2;
        cy2 = y2;
        break;
      case 'S':
        final x1 = (last == 'C' || last == 'S') && cx2 != null
            ? 2 * x - cx2
            : x;
        final y1 = (last == 'C' || last == 'S') && cy2 != null
            ? 2 * y - cy2
            : y;
        final x2 = ox + n(), y2 = oy + n();
        x = ox + n();
        y = oy + n();
        p.cubicTo(x1, y1, x2, y2, x, y);
        cx2 = x2;
        cy2 = y2;
        break;
      case 'Q':
        final x1 = ox + n(), y1 = oy + n();
        x = ox + n();
        y = oy + n();
        p.quadraticBezierTo(x1, y1, x, y);
        cx2 = x1;
        cy2 = y1;
        break;
      case 'T':
        final x1 = (last == 'Q' || last == 'T') && cx2 != null
            ? 2 * x - cx2
            : x;
        final y1 = (last == 'Q' || last == 'T') && cy2 != null
            ? 2 * y - cy2
            : y;
        x = ox + n();
        y = oy + n();
        p.quadraticBezierTo(x1, y1, x, y);
        cx2 = x1;
        cy2 = y1;
        break;
      case 'A':
        final rx = n(), ry = n(), rot = n();
        final large = flag(), sweep = flag();
        x = ox + n();
        y = oy + n();
        p.arcToPoint(
          Offset(x, y),
          radius: Radius.elliptical(rx, ry),
          rotation: rot,
          largeArc: large,
          clockwise: sweep,
        );
        cx2 = null;
        break;
      case 'Z':
        if (i < toks.length && isNum(toks[i])) i++;
        p.close();
        x = sx;
        y = sy;
        cx2 = null;
        break;
    }
    last = c;
  }
  return p;
}

/// one icon: stroked and/or filled paths, plus circles and rounded rects, in a 24×24 box
class Ic {
  final List<String> stroke;
  final List<String> fill;
  final List<(double, double, double)> circles; // cx, cy, r (stroked)
  final List<(double, double, double)> dots; // filled circles
  final List<(double, double, double, double, double)>
  rects; // x, y, w, h, rx (stroked)
  final double width;
  final double vb;
  const Ic({
    this.stroke = const [],
    this.fill = const [],
    this.circles = const [],
    this.dots = const [],
    this.rects = const [],
    this.width = 1.9,
    this.vb = 24,
  });

  static final _cache = <String, Path>{};
  Path path(String d) => _cache[d] ??= svgPath(d);
}

class Icon2 extends StatelessWidget {
  final Ic icon;
  final double size;
  final Color color;
  final double? width;
  const Icon2(
    this.icon, {
    super.key,
    this.size = 22,
    required this.color,
    this.width,
  });
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: _IcPainter(icon, color, width),
    ),
  );
}

class _IcPainter extends CustomPainter {
  final Ic ic;
  final Color color;
  final double? width;
  _IcPainter(this.ic, this.color, this.width);
  @override
  void paint(Canvas c, Size s) {
    final k = s.width / ic.vb;
    c.scale(k, s.height / ic.vb);
    final st = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width ?? ic.width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    final fl = Paint()..color = color;
    for (final d in ic.fill) {
      c.drawPath(ic.path(d), fl);
    }
    for (final d in ic.stroke) {
      c.drawPath(ic.path(d), st);
    }
    for (final (x, y, r) in ic.circles) {
      c.drawCircle(Offset(x, y), r, st);
    }
    for (final (x, y, r) in ic.dots) {
      c.drawCircle(Offset(x, y), r, fl);
    }
    for (final (x, y, w, h, r) in ic.rects) {
      c.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
        st,
      );
    }
  }

  @override
  bool shouldRepaint(_IcPainter o) =>
      o.ic != ic || o.color != color || o.width != width;
}

/// the icons of app.html and the screens' scripts
class I {
  // the answer sheet of an exam (答题卡): a grid of numbered boxes
  static const grid = Ic(
    stroke: ['M4 4h6v6H4z', 'M14 4h6v6h-6z', 'M4 14h6v6H4z', 'M14 14h6v6h-6z'],
  );
  static const star = Ic(
    stroke: [
      'M12 3l2.6 5.6 6.1.7-4.5 4.2 1.2 6L12 16.6 6.6 19.5l1.2-6L3.3 9.3l6.1-.7z',
    ],
  );
  /// write the hanzi: a pencil
  static const qWrite = Ic(stroke: ['M4.5 19.5l1-4.2L15.8 5a2 2 0 0 1 2.9 0l.3.3a2 2 0 0 1 0 2.9L8.7 18.5z', 'M13.8 7l3.2 3.2', 'M4.5 19.5h15'], width: 1.8);

  /// speaking: a microphone
  static const mic = Ic(
    stroke: ['M5.5 11a6.5 6.5 0 0 0 13 0', 'M12 17.5V21'],
    rects: [(9, 3, 6, 11, 3)],
    width: 2,
  );

  /// the quiz tab: a question in a rounded square
  static const quiz = Ic(
    stroke: ['M9.5 9.5a2.5 2.5 0 1 1 3.5 2.3c-.6.3-1 .8-1 1.5V14'],
    rects: [(3.5, 3.5, 17, 17, 4.5)],
    dots: [(12, 17.2, 1.15)],
  );

  /// the Soul Sea tab: an orb with its core and four rays
  static const orb = Ic(
    stroke: ['M12 2.8v2.6M12 18.6v2.6M2.8 12h2.6M18.6 12h2.6'],
    circles: [(12, 12, 7.6), (12, 12, 3)],
  );
  static const gear = Ic(
    stroke: [
      'M19.4 15a1.7 1.7 0 0 0 .3 1.8l.1.1a2 2 0 1 1-2.8 2.8l-.1-.1a1.7 1.7 0 0 0-1.8-.3 1.7 1.7 0 0 0-1 1.5V21a2 2 0 1 1-4 0v-.1a1.7 1.7 0 0 0-1.1-1.5 1.7 1.7 0 0 0-1.8.3l-.1.1a2 2 0 1 1-2.8-2.8l.1-.1a1.7 1.7 0 0 0 .3-1.8 1.7 1.7 0 0 0-1.5-1H3a2 2 0 1 1 0-4h.1a1.7 1.7 0 0 0 1.5-1.1 1.7 1.7 0 0 0-.3-1.8l-.1-.1a2 2 0 1 1 2.8-2.8l.1.1a1.7 1.7 0 0 0 1.8.3H9a1.7 1.7 0 0 0 1-1.5V3a2 2 0 1 1 4 0v.1a1.7 1.7 0 0 0 1 1.5 1.7 1.7 0 0 0 1.8-.3l.1-.1a2 2 0 1 1 2.8 2.8l-.1.1a1.7 1.7 0 0 0-.3 1.8V9a1.7 1.7 0 0 0 1.5 1H21a2 2 0 1 1 0 4h-.1a1.7 1.7 0 0 0-1.5 1z',
    ],
    circles: [(12, 12, 3)],
  );
  static const back = Ic(stroke: ['M15 5l-7 7 7 7'], width: 2.4);
  static const chevRight = Ic(stroke: ['M9 5l7 7-7 7'], width: 2.4);
  static const chev = Ic(stroke: ['m6 9 6 6 6-6'], width: 2.4);
  static const fast = Ic(stroke: ['M5 6l6 6-6 6', 'M13 6l6 6-6 6'], width: 2.4);
  static const check = Ic(stroke: ['m5 12.5 4.5 4.5L19 7.5'], width: 2.6);
  static const play = Ic(
    fill: [
      'M8 5.5v13a1 1 0 0 0 1.5.86l10.6-6.5a1 1 0 0 0 0-1.72L9.5 4.64A1 1 0 0 0 8 5.5z',
    ],
  );
  static const pause = Ic(
    fill: ['M6.5 5h3.5v14H6.5z', 'M14 5h3.5v14H14z'],
  );
  static const replay = Ic(
    stroke: ['M4.5 12a7.5 7.5 0 1 0 2.2-5.3L4.5 8.8', 'M4.5 4.5v4.3h4.3'],
    width: 2.2,
  );
  static const send = Ic(
    stroke: ['M20.5 3.5 10.5 13.5', 'M20.5 3.5 14 20.5l-3.5-7-7-3.5z'],
    width: 2.0,
  );
  static const share = Ic(
    stroke: [
      'M12 15V3.5M7.5 8 12 3.5 16.5 8',
      'M5 12.5V18a2.5 2.5 0 0 0 2.5 2.5h9A2.5 2.5 0 0 0 19 18v-5.5',
    ],
    width: 2.2,
  );
  static const search = Ic(
    stroke: ['m20 20-3.5-3.5'],
    circles: [(11, 11, 7)],
    width: 2.4,
  );
  static const eye = Ic(
    stroke: ['M2 12c1-2.5 5-7 10-7s9 4.5 10 7c-1 2.5-5 7-10 7S3 14.5 2 12z'],
    circles: [(12, 12, 3)],
    width: 2.2,
  );
  static const eyeOff = Ic(
    stroke: [
      'M3 3l18 18M10.6 5.1A10 10 0 0 1 12 5c5 0 9 4.5 10 7a13 13 0 0 1-3.2 4.2M6.2 6.2A13 13 0 0 0 2 12c1 2.5 5 7 10 7a9.8 9.8 0 0 0 4.3-1',
    ],
    width: 2.2,
  );
  static const lock = Ic(
    stroke: ['M8 11V8a4 4 0 0 1 8 0v3'],
    rects: [(5, 11, 14, 9.5, 2)],
    width: 2.2,
  );
  static const speaker = Ic(
    stroke: ['M15.5 9a4 4 0 0 1 0 6', 'M18 6.5a7.5 7.5 0 0 1 0 11'],
    fill: ['M4 9.5v5h3.5L12 19V5L7.5 9.5z'],
    width: 2.2,
  );
  /// what a round is made of (level, type, length)
  static const sliders = Ic(stroke: ['M4 8h9M19 8h1M4 16h1M11 16h9M16 5.2a2.8 2.8 0 1 0 0 5.6 2.8 2.8 0 0 0 0-5.6M8 13.2a2.8 2.8 0 1 0 0 5.6 2.8 2.8 0 0 0 0-5.6'], width: 2);
  static const close = Ic(stroke: ['M6 6l12 12M18 6 6 18'], width: 2.4);

  static const target = Ic(circles: [(12, 12, 9), (12, 12, 4.5)], width: 2);
  static const sync = Ic(
    stroke: [
      'M20 11a8 8 0 0 0-14.6-4.5L4 8',
      'M4 3.5V8h4.5',
      'M4 13a8 8 0 0 0 14.6 4.5L20 16',
      'M20 20.5V16h-4.5',
    ],
    width: 2.1,
  );
  // backup & sync: a cloud; with a check = synced to Google Drive, with an arrow = syncing
  static const cloud = Ic(
    stroke: ['M7.5 19H17a4.25 4.25 0 0 0 .55-8.46A5.75 5.75 0 0 0 6.6 9.3 4.85 4.85 0 0 0 7.5 19z'],
    width: 2,
  );
  static const cloudOk = Ic(
    stroke: [
      'M7.5 19H17a4.25 4.25 0 0 0 .55-8.46A5.75 5.75 0 0 0 6.6 9.3 4.85 4.85 0 0 0 7.5 19z',
      'm9.4 14.1 1.9 1.9 3.5-3.7',
    ],
    width: 2,
  );
  static const cloudUp = Ic(
    stroke: [
      'M7.5 19H17a4.25 4.25 0 0 0 .55-8.46A5.75 5.75 0 0 0 6.6 9.3 4.85 4.85 0 0 0 7.5 19z',
      'M12 16.6v-5',
      'm9.8 13.6 2.2-2.2 2.2 2.2',
    ],
    width: 2,
  );
  static const download = Ic(stroke: ['M12 4.5v10', 'm7.5 10.5 4.5 4.5 4.5-4.5', 'M5.5 19.5h13'], width: 2.4);
  static const help = Ic(
    stroke: ['M9.4 9.2a2.7 2.7 0 0 1 5.2.9c0 1.6-2.6 2-2.6 3.5'],
    dots: [(12, 16.9, 1.1)],
    circles: [(12, 12, 9.5)],
    width: 2,
  );

  /// a cash coin (铜钱): the 护法 donation button
  static const coin = Ic(
    fill: [
      'M2 12A10 10 0 1 1 22 12A10 10 0 1 1 2 12Z M3.6 12A8.4 8.4 0 1 0 20.4 12A8.4 8.4 0 1 0 3.6 12Z M4.6 12A7.4 7.4 0 1 1 19.4 12A7.4 7.4 0 1 1 4.6 12Z M9.2 9.2V14.8H14.8V9.2Z',
    ],
  );
}
