/// Huhu the tiger cub, alive: the same drawing as the app's pictures (tool/artlib/cast.py), here in canvas so he can
/// breathe, blink, wave, talk, shake his head and hold a cup of tea. Still with "remove animations" or light effects.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/first_steps.dart' show FScene;
import 'motion.dart';

const _ink = Color(0xFF2B211F), _or = Color(0xFFF39A3D), _cream = Color(0xFFFFF4E2);

final _cache = <String, Path>{};

/// an absolute SVG path of M L H V Q C Z
Path _d(String d) => _cache.putIfAbsent(d, () {
  final p = Path();
  final tk = RegExp(r'[MLHVQCZ]|-?\d*\.?\d+').allMatches(d).map((m) => m[0]!).toList();
  var i = 0, x = 0.0, y = 0.0;
  var cmd = 'M';
  double n() => double.parse(tk[i++]);
  while (i < tk.length) {
    if (RegExp('[A-Z]').hasMatch(tk[i])) {
      cmd = tk[i++];
      if (cmd == 'Z') {
        p.close();
        continue;
      }
    }
    switch (cmd) {
      case 'M':
        p.moveTo(x = n(), y = n());
        cmd = 'L';
      case 'L':
        p.lineTo(x = n(), y = n());
      case 'H':
        p.lineTo(x = n(), y);
      case 'V':
        p.lineTo(x, y = n());
      case 'Q':
        final a = n(), b = n();
        p.quadraticBezierTo(a, b, x = n(), y = n());
      case 'C':
        final a = n(), b = n(), c = n(), e = n();
        p.cubicTo(a, b, c, e, x = n(), y = n());
    }
  }
  return p;
});

class HuhuCub extends StatefulWidget {
  /// the height of the drawing
  final double size;
  final FScene pose;

  /// his mouth moves (a sound of his is playing)
  final bool talking;
  const HuhuCub({super.key, required this.size, this.pose = FScene.wave, this.talking = false});
  @override
  State<HuhuCub> createState() => _HuhuCubState();
}

class _HuhuCubState extends State<HuhuCub> with TickerProviderStateMixin {
  /// the idle breath: 4.8 s a turn, blinks near its end
  late final AnimationController _idle = AnimationController(vsync: this, duration: const Duration(milliseconds: 4800));

  /// a gesture of the pose, played when it changes and when he talks
  late final AnimationController _act = AnimationController(vsync: this, duration: const Duration(milliseconds: 1700));
  bool _calm = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _calm = calmOf(context);
    if (_calm) {
      _idle.stop();
      _act.value = 1;
    } else if (!_idle.isAnimating) {
      _idle.repeat();
      _act.forward(from: 0);
    }
  }

  @override
  void didUpdateWidget(HuhuCub o) {
    super.didUpdateWidget(o);
    if (!_calm && (o.pose != widget.pose || (widget.talking && !o.talking))) _act.forward(from: 0);
  }

  @override
  void dispose() {
    _idle.dispose();
    _act.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: SizedBox(
        width: widget.size * 80 / 74,
        height: widget.size,
        child: CustomPaint(painter: _CubP(_idle, _act, widget.pose, widget.talking, _calm)),
      ),
    ),
  );
}

/// Huhu waving, still, [h] tall with his feet at ([x], [y]): for a picture made on the phone (share.dart)
void paintHuhu(Canvas c, double x, double y, double h) {
  c
    ..save()
    ..translate(x - 37 * h / 74, y - 68 * h / 74);
  _CubP(kAlwaysDismissedAnimation, kAlwaysCompleteAnimation, FScene.wave, false, true).paint(c, Size(80 * h / 74, h));
  c.restore();
}

class _CubP extends CustomPainter {
  final Animation<double> idle, act;
  final FScene pose;
  final bool talking, calm;
  _CubP(this.idle, this.act, this.pose, this.talking, this.calm) : super(repaint: Listenable.merge([idle, act]));

  @override
  void paint(Canvas c, Size size) {
    // drawing units: 80 wide, 74 tall, his feet at y = 68
    final k = size.height / 74;
    c.save();
    c.scale(k);
    c.translate(37, 68);
    final u = idle.value, a = act.value;
    final breath = calm ? 0.0 : math.sin(u * 2 * math.pi);
    final swing = calm ? 0.0 : math.sin(a * math.pi * 6) * (1 - a); // three waves that die down
    final fill = Paint()..style = PaintingStyle.fill;
    Paint st(double w, [Color col = _ink]) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = col;
    void shape(Path p, Color col, double w) {
      c.drawPath(p, fill..color = col);
      c.drawPath(p, st(w));
    }

    void ell(double x, double y, double rx, double ry, Color col, [double w = 0]) {
      final r = Rect.fromCenter(center: Offset(x, y), width: rx * 2, height: ry * 2);
      c.drawOval(r, fill..color = col);
      if (w > 0) c.drawOval(r, st(w));
    }

    ell(0, 0, 21, 3, const Color(0x1F000000));
    // the tail swings with the breath
    c.save();
    c.translate(16, -6);
    c.rotate(breath * .06 + swing * .10);
    c.translate(-16, 6);
    final tail = _d('M16 -6Q30 -4 31 -16Q32 -24 26 -26');
    c.drawPath(tail, st(6.4));
    c.drawPath(tail, st(3.6, _or));
    c.restore();

    c.save();
    c.scale(1 - breath * .008, 1 + breath * .014);
    shape(_d('M-17 0Q-20 -22 0 -26Q20 -22 17 0Z'), _or, 1.8);
    c.drawPath(_d('M-9 0Q-10 -15 0 -17Q10 -15 9 0Z'), fill..color = _cream);
    c.drawPath(_d('M-16 -14L-11 -13M-17 -7L-12 -7M16 -14L11 -13M17 -7L12 -7'), st(2));
    ell(-9, -1, 6, 3.6, _or, 1.6);
    ell(9, -1, 6, 3.6, _or, 1.6);
    final waves = pose == FScene.wave || pose == FScene.leave || pose == FScene.happy;
    if (pose == FScene.tea) {
      // a paw holds out a steaming cup
      ell(11, -11, 4, 5, _or, 1.6);
      final arm = _d('M-12 -18Q-18 -19 -21 -17');
      c.drawPath(arm, st(9.4));
      c.drawPath(arm, st(6.2, _or));
      shape(_d('M-33 -27H-17L-19.4 -17.4Q-25 -14.6 -30.6 -17.4Z'), const Color(0xFFFFFFFF), 1.5);
      c.drawPath(_d('M-31.6 -23.2H-18.4'), st(1.5, const Color(0xFF2E7D64)));
      ell(-21.4, -16.4, 4, 3.6, _or, 1.6);
    } else {
      ell(-11, -11, 4, 5, _or, 1.6);
      if (waves) {
        c.save();
        c.translate(12, -19);
        c.rotate(.12 + swing * .55);
        final arm = _d('M0 0L6.5 -9');
        c.drawPath(arm, st(9.4));
        c.drawPath(arm, st(6.2, _or));
        ell(7.6, -11, 4.8, 4.8, _or, 1.6);
        ell(7.6, -11, 2.2, 2.2, const Color(0xFFE8867C));
        c.restore();
      } else {
        ell(11, -11, 4, 5, _or, 1.6);
      }
    }
    c.restore();

    // the head: tilts on a question, turns from side to side on a no
    c.save();
    final no = pose == FScene.no;
    c.translate(no ? swing * 3.4 : 0, -43 - breath * .5);
    c.rotate(no ? swing * .06 : (pose == FScene.ask ? .10 : swing * .05));
    c.scale(.62);
    ell(-19.5, -21, 9.5, 9.5, _or, 1.8);
    ell(19.5, -21, 9.5, 9.5, _or, 1.8);
    ell(-19, -20, 5, 5, const Color(0xFFFDE6C4));
    ell(19, -20, 5, 5, const Color(0xFFFDE6C4));
    shape(
      _d('M0 -25C16 -25 27 -16 27 -3C27 1 30 3 31 6C28 6 26 5 25 6C22 16 12 23 0 23C-12 23 -22 16 -25 6'
          'C-26 5 -28 6 -31 6C-30 3 -27 1 -27 -3C-27 -16 -16 -25 0 -25Z'),
      _or,
      1.9,
    );
    c.drawPath(_d('M-5 -19.5H5M-4 -15H4M-5 -10.5H5M0 -19.5V-10.5'), st(2.4)); // 王
    c.drawPath(_d('M-25.5 -6.5Q-21 -6 -19 -3.5M-26 -0.5Q-22 0 -20 2M-24 5.5Q-21 5.5 -19.5 7.5'), st(2.2));
    c.drawPath(_d('M25.5 -6.5Q21 -6 19 -3.5M26 -0.5Q22 0 20 2M24 5.5Q21 5.5 19.5 7.5'), st(2.2));
    ell(0, 11, 14, 9.5, _cream);
    ell(-6.5, 10, 7, 7, _cream);
    ell(6.5, 10, 7, 7, _cream);
    // eyes: open, a blink near the end of the breath, or two happy arcs
    final blink = calm ? 0.0 : math.max(0.0, 1 - ((u - .94) / .022).abs());
    if (pose == FScene.happy) {
      c.drawPath(_d('M-13.5 -0.5Q-9.5 -5.5 -5.5 -0.5M5.5 -0.5Q9.5 -5.5 13.5 -0.5'), st(2.3));
    } else if (blink > .35) {
      c.drawPath(_d('M-13 -1.5H-6M6 -1.5H13'), st(2));
    } else {
      ell(-9.5, -2, 3.6, 4.1, _ink);
      ell(9.5, -2, 3.6, 4.1, _ink);
      ell(-8.3, -3.6, 1.3, 1.3, Colors.white);
      ell(10.7, -3.6, 1.3, 1.3, Colors.white);
    }
    final open = talking && !calm ? (math.sin(a * math.pi * 11).abs() * .9 + .1) : (pose == FScene.happy ? .8 : 0.0);
    if (open > .12) {
      final m = Path()
        ..moveTo(-4.4, 10.6)
        ..quadraticBezierTo(0, 12.2, 4.4, 10.6)
        ..quadraticBezierTo(3.6, 11.6 + 7 * open, 0, 11.6 + 7 * open)
        ..quadraticBezierTo(-3.6, 11.6 + 7 * open, -4.4, 10.6)
        ..close();
      shape(m, const Color(0xFFB4483F), 1.2);
    } else {
      c.drawPath(_d('M0 8.8V10.4M0 10.4Q-2 13 -4.6 11.6M0 10.4Q2 13 4.6 11.6'), st(1.2));
    }
    shape(_d('M-3.4 5.4Q0 4 3.4 5.4Q2.6 8.4 0 8.8Q-2.6 8.4 -3.4 5.4Z'), const Color(0xFFE57D84), 1);
    ell(-17.5, 7, 3.6, 2.4, const Color(0x73FF8F8F));
    ell(17.5, 7, 3.6, 2.4, const Color(0x73FF8F8F));
    c.restore();

    if (pose == FScene.tea) {
      // steam: two threads that climb and fade
      for (final (i, x) in [-28.0, -22.5].indexed) {
        final v = calm ? .5 : (u * 2 + i * .45) % 1;
        c.drawPath(
          Path()
            ..moveTo(x, -30 - v * 5)
            ..quadraticBezierTo(x + 2.4, -33 - v * 5, x, -36 - v * 5),
          st(1.3, _ink.withValues(alpha: .45 * math.sin(v * math.pi))),
        );
      }
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_CubP o) => o.pose != pose || o.talking != talking || o.calm != calm;
}
