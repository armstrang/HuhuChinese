part of 'laoshi.dart';

class _TianGridPainter extends CustomPainter {
  final Color lineColor;
  const _TianGridPainter(this.lineColor);

  @override
  void paint(Canvas c, Size s) {
    final p = Paint()
      ..color = lineColor
      ..strokeWidth = 1.0;
    final midX = s.width / 2;
    final midY = s.height / 2;
    for (double y = 4; y < s.height - 4; y += 6) {
      c.drawLine(Offset(midX, y), Offset(midX, math.min(s.height - 4, y + 3)), p);
    }
    for (double x = 4; x < s.width - 4; x += 6) {
      c.drawLine(Offset(x, midY), Offset(math.min(s.width - 4, x + 3), midY), p);
    }
  }

  @override
  bool shouldRepaint(covariant _TianGridPainter old) => old.lineColor != lineColor;
}

class _RadarPainter extends CustomPainter {
  final List<LaoshiPillar> pillars;
  final int weakIdx;
  final Color lineColor;
  final Color fillColor;
  final Color dotBg;
  final Color labelColor;
  final Color subColor;

  const _RadarPainter({
    required this.pillars,
    required this.weakIdx,
    required this.lineColor,
    required this.fillColor,
    required this.dotBg,
    required this.labelColor,
    required this.subColor,
  });

  @override
  void paint(Canvas c, Size s) {
    if (pillars.length < 3 || s.width <= 0 || s.height <= 0) return;
    final n = pillars.length;
    final center = Offset(s.width / 2, s.height / 2 + 2);
    final rMax = math.min(s.width, s.height) * 0.31;

    Offset pointAt(int i, double frac) {
      final ang = -math.pi / 2 + (2 * math.pi * i / n);
      return Offset(center.dx + rMax * frac * math.cos(ang), center.dy + rMax * frac * math.sin(ang));
    }

    final gridPaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (final ring in const [0.33, 0.66, 1.0]) {
      final poly = Path()..moveTo(pointAt(0, ring).dx, pointAt(0, ring).dy);
      for (var i = 1; i < n; i++) {
        final pt = pointAt(i, ring);
        poly.lineTo(pt.dx, pt.dy);
      }
      poly.close();
      c.drawPath(poly, gridPaint);
    }

    for (var i = 0; i < n; i++) {
      c.drawLine(center, pointAt(i, 1.0), gridPaint);
    }

    final dataPath = Path();
    for (var i = 0; i < n; i++) {
      final frac = (pillars[i].score.clamp(8, 100)) / 100.0;
      final pt = pointAt(i, frac);
      if (i == 0) {
        dataPath.moveTo(pt.dx, pt.dy);
      } else {
        dataPath.lineTo(pt.dx, pt.dy);
      }
    }
    dataPath.close();

    c.drawPath(
      dataPath,
      Paint()
        ..shader = ui.Gradient.radial(
          center,
          rMax,
          [fillColor.withValues(alpha: 0.32), fillColor.withValues(alpha: 0.08)],
        )
        ..style = PaintingStyle.fill,
    );
    c.drawPath(
      dataPath,
      Paint()
        ..color = fillColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    final fillDot = Paint()..style = PaintingStyle.fill;
    final coreDot = Paint()
      ..color = dotBg
      ..style = PaintingStyle.fill;
    final weakHalo = Paint()
      ..color = fillColor.withValues(alpha: 0.25)
      ..style = PaintingStyle.fill;

    for (var i = 0; i < n; i++) {
      final frac = (pillars[i].score.clamp(8, 100)) / 100.0;
      final pt = pointAt(i, frac);
      if (i == weakIdx) {
        c.drawCircle(pt, 7.5, weakHalo);
      }
      fillDot.color = i == weakIdx ? labelColor : fillColor;
      c.drawCircle(pt, i == weakIdx ? 4.4 : 3.4, fillDot);
      c.drawCircle(pt, 1.5, coreDot);

      final ang = -math.pi / 2 + (2 * math.pi * i / n);
      final lx = center.dx + (rMax + 26) * math.cos(ang);
      final ly = center.dy + (rMax + 20) * math.sin(ang);
      final tp = TextPainter(
        text: TextSpan(
          text: '${pillars[i].label}\n${pillars[i].score}%',
          style: F.s(
            11,
            w: i == weakIdx ? FontWeight.w700 : FontWeight.w600,
            c: i == weakIdx ? labelColor : subColor,
            feat: F.tab,
            h: 1.15,
          ),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: 74);
      tp.paint(
        c,
        Offset(
          (lx - tp.width / 2).clamp(0.0, math.max(0.0, s.width - tp.width)),
          (ly - tp.height / 2).clamp(0.0, math.max(0.0, s.height - tp.height)),
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RadarPainter old) {
    if (old.weakIdx != weakIdx ||
        old.fillColor != fillColor ||
        old.dotBg != dotBg ||
        old.lineColor != lineColor ||
        old.labelColor != labelColor ||
        old.subColor != subColor ||
        old.pillars.length != pillars.length) {
      return true;
    }
    for (var i = 0; i < pillars.length; i++) {
      if (old.pillars[i].score != pillars[i].score || old.pillars[i].label != pillars[i].label) return true;
    }
    return false;
  }
}

class _WeatherPainter extends CustomPainter {
  final List<int> counts;
  final List<String> labels;
  final int cliffDay;
  final Color barColor;
  final Color cliffColor;
  final Color mutedBarColor;
  final Color textColor;
  final Color subColor;
  final Color gridColor;

  const _WeatherPainter({
    required this.counts,
    required this.labels,
    required this.cliffDay,
    required this.barColor,
    required this.cliffColor,
    required this.mutedBarColor,
    required this.textColor,
    required this.subColor,
    required this.gridColor,
  });

  @override
  void paint(Canvas c, Size s) {
    if (counts.isEmpty || s.width <= 0 || s.height <= 0) return;
    final n = math.min(counts.length, 7);
    final maxV = math.max(10, counts.take(n).fold<int>(0, math.max));
    const topPad = 20.0;
    const botPad = 24.0;
    final chartH = math.max(24.0, s.height - topPad - botPad);
    final colW = s.width / n;
    final barW = math.min(26.0, colW * 0.56);

    final basePaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    c.drawLine(Offset(4, topPad + chartH), Offset(s.width - 4, topPad + chartH), basePaint);

    // Subtle comfort threshold guide line at 25 cards.
    if (maxV >= 25) {
      final thY = topPad + chartH - (25 / maxV) * chartH;
      final dashPaint = Paint()
        ..color = gridColor.withValues(alpha: 0.85)
        ..strokeWidth = 1;
      for (double x = 6; x < s.width - 6; x += 8) {
        c.drawLine(Offset(x, thY), Offset(math.min(s.width - 6, x + 4), thY), dashPaint);
      }
    }

    for (var i = 0; i < n; i++) {
      final v = counts[i];
      final h = math.max(4.0, (v / maxV) * chartH);
      final cx = colW * i + colW / 2;
      final left = cx - barW / 2;
      final top = topPad + chartH - h;
      final isCliff = i == cliffDay;
      final barFill = v == 0 ? mutedBarColor : (isCliff ? cliffColor : barColor);

      final rect = Rect.fromLTWH(left, top, barW, h);
      final barPaint = Paint();
      if (v > 0) {
        barPaint.shader = ui.Gradient.linear(
          Offset(cx, top),
          Offset(cx, top + h),
          [barFill, barFill.withValues(alpha: 0.72)],
        );
      } else {
        barPaint.color = mutedBarColor;
      }

      c.drawRRect(
        RRect.fromRectAndCorners(
          rect,
          topLeft: const Radius.circular(6),
          topRight: const Radius.circular(6),
        ),
        barPaint,
      );

      final numTp = TextPainter(
        text: TextSpan(
          text: '$v',
          style: F.s(11, w: FontWeight.w700, c: isCliff ? textColor : subColor, feat: F.tab),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      numTp.paint(c, Offset(cx - numTp.width / 2, math.max(0.0, top - numTp.height - 2)));

      if (i < labels.length) {
        final lblTp = TextPainter(
          text: TextSpan(
            text: labels[i],
            style: F.s(11, w: (isCliff || i == 0) ? FontWeight.w700 : FontWeight.w600, c: (isCliff || i == 0) ? textColor : subColor),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        final lblY = topPad + chartH + 4;
        lblTp.paint(c, Offset(cx - lblTp.width / 2, lblY));
        if (i == 0) {
          c.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset(cx, lblY + lblTp.height + 2.5), width: 12, height: 2),
              const Radius.circular(1),
            ),
            Paint()..color = barColor,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _WeatherPainter old) {
    if (old.cliffDay != cliffDay ||
        old.barColor != barColor ||
        old.cliffColor != cliffColor ||
        old.mutedBarColor != mutedBarColor ||
        old.textColor != textColor ||
        old.subColor != subColor ||
        old.gridColor != gridColor ||
        old.counts.length != counts.length ||
        old.labels.length != labels.length) {
      return true;
    }
    for (var i = 0; i < counts.length; i++) {
      if (old.counts[i] != counts[i]) return true;
    }
    for (var i = 0; i < labels.length; i++) {
      if (old.labels[i] != labels[i]) return true;
    }
    return false;
  }
}
