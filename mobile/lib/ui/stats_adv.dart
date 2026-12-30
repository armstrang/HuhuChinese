/// The study history (Josh, 23 Dec 2026, mock p5): one number, the calendar of twelve weeks (darker = more answers), how
/// right the answers were, and the way to the word map.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/laoshi_i18n.dart';
import '../app/speaking_i18n.dart';
import '../app/stats_analytics.dart';
import 'calm_kit.dart';
import 'glass.dart';
import 'kit.dart';
import 'theme.dart';

class StudyHistory extends StatefulWidget {
  final VoidCallback onWords, onNotes;
  const StudyHistory({super.key, required this.onWords, required this.onNotes});
  @override
  State<StudyHistory> createState() => _StudyHistoryState();
}

class _StudyHistoryState extends State<StudyHistory> {
  int? _day; // the day tapped in the calendar
  bool _speed = false; // the chart was tapped: how fast the answers were

  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final d = app.dna;
    final adv = app.memo('advStats', () => AdvStats.compute(app.lm));
    final now = adv.currentStreak;
    final best = math.max(adv.bestStreak, now);
    final big = MediaQuery.textScalerOf(context).scale(1) > 1.25;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SkyBlock(
          padding: const EdgeInsets.fromLTRB(4, 6, 4, 20),
          child: MergeSemantics(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  app.fmt(now),
                  textScaler: TextScaler.noScaling,
                  style: F.s(big ? 60 : 76, w: FontWeight.w800, c: p.fg, h: 1, ls: -3, feat: F.tab),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(d.inARow, style: F.s(20, w: FontWeight.w800, c: p.fg, h: 1.2)),
                        if (best > 0) Text(best > now ? d.record(best) : d.longest, style: F.s(16, c: p.soft, h: 1.3)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        _calendar(context, adv),
        const SizedBox(height: 12),
        _right(context, adv),
        CalmList([
          CalmRow(title: d.wordMap, onTap: widget.onWords),
          CalmRow(title: d.notesT, sub: d.notesD, onTap: widget.onNotes),
        ]),
      ],
    );
  }

  Widget _calendar(BuildContext context, AdvStats adv) {
    final th = Th.of(context);
    final p = th.p;
    final d = app.dna;
    final c = SpeakingCopy(app.lang);
    final week = LaoshiCopy(app.lang).dayNames;
    final today = adv.todayEpochDay;
    final wd = AdvStats.isoWeekdayOf(today);
    final from = today - (wd - 1) - 77; // the Monday eleven weeks back
    int count(int day) {
      final i = day - (today - 83);
      return i < 0 || i > 83 ? 0 : adv.heatmap84[i];
    }

    final most = adv.heatmap84.fold<int>(0, math.max);
    final tones = [p.fgA(.08), th.acc.withValues(alpha: .34), th.acc.withValues(alpha: .67), th.acc];
    Color tone(int n) => tones[n <= 0 ? 0 : (n >= most * .7 ? 3 : (n >= most * .3 ? 2 : 1))];
    DateTime date(int day) => DateTime.utc(1970).add(Duration(days: day));
    final picked = _day;
    return Paper(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      child: LayoutBuilder(
        builder: (context, bc) {
          const cols = 12, gap = 5.0, axis = 34.0;
          final cell = math.max(0.0, math.min(26.0, (bc.maxWidth - axis - gap * (cols - 1)) / cols));
          final grid = cell * cols + gap * (cols - 1);
          final step = cell + gap;
          final small = F.s(14, c: p.soft, h: 1.1);
          // a month's name over the first week that begins in it (never two names on one another)
          final months = <(int, String)>[];
          var was = -1;
          for (var w = 0; w < cols; w++) {
            final m = date(from + w * 7).month;
            if (m != was && (months.isEmpty || w - months.last.$1 >= 2)) months.add((w, c.advMonths[m - 1]));
            was = m;
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MediaQuery.withNoTextScaling(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ExcludeSemantics(
                      child: SizedBox(
                        height: 24,
                        child: Stack(
                          children: [for (final (w, m) in months) Positioned(left: axis + w * step, top: 0, child: Text(m, style: small))],
                        ),
                      ),
                    ),
                    SizedBox(
                      height: cell * 7 + gap * 6,
                      child: Stack(
                        children: [
                          for (final r in const [0, 2, 4, 6])
                            Positioned(
                              left: 0,
                              top: r * step,
                              height: cell,
                              width: axis - 6,
                              child: ExcludeSemantics(
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: FittedBox(fit: BoxFit.scaleDown, child: Text(week[r], maxLines: 1, style: small)),
                                ),
                              ),
                            ),
                          Positioned(
                            left: axis,
                            top: 0,
                            width: grid,
                            bottom: 0,
                            child: Semantics(
                              label: '${d.historyT}. ${app.lm.studyDays().length}',
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTapUp: (x) {
                                  final day = from + (x.localPosition.dx ~/ step).clamp(0, cols - 1) * 7 + (x.localPosition.dy ~/ step).clamp(0, 6);
                                  setState(() => _day = day > today || _day == day ? null : day);
                                },
                                child: CustomPaint(
                                  painter: _CalPainter(
                                    colors: [for (var i = 0; i < 84; i++) from + i > today ? null : tone(count(from + i))],
                                    cell: cell,
                                    gap: gap,
                                    ring: (picked ?? today) - from,
                                    ink: p.fg,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              picked != null
                  ? Text(
                      d.cellSay(c.advDate(picked, today), count(picked)),
                      style: F.s(14, w: FontWeight.w700, c: p.fg, h: 1.2),
                    )
                  : ExcludeSemantics(
                      child: Wrap(
                        alignment: WrapAlignment.end,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 6,
                        children: [
                          Text(d.less, style: F.s(14, c: p.soft, h: 1.2)),
                          for (final x in tones)
                            Container(
                              width: 14,
                              height: 14,
                              decoration: BoxDecoration(color: x, borderRadius: BorderRadius.circular(4)),
                            ),
                          Text(d.more, style: F.s(14, c: p.soft, h: 1.2)),
                        ],
                      ),
                    ),
            ],
          );
        },
      ),
    );
  }

  /// the share of right answers over the last fourteen days (nothing before the first answers)
  Widget _right(BuildContext context, AdvStats adv) {
    final th = Th.of(context);
    final p = th.p;
    final d = app.dna;
    final n = adv.trend14.length;
    final pts = [
      for (final (i, x) in adv.trend14.indexed)
        if (x.total > 0) (i, x.accPct),
    ];
    if (pts.isEmpty) return const SizedBox.shrink();
    final last = pts.last, first = pts.first;
    final back = n - 1 - last.$1;
    final end = back == 0 ? d.today : d.agoD(back);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Paper(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Press(
          onTap: adv.medianSec == null ? null : () => setState(() => _speed = !_speed),
          scale: .99,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: Text(d.rightT, style: F.s(17, w: FontWeight.w800, c: p.fg))),
                  Text('${last.$2}%', style: F.s(25, w: FontWeight.w800, c: th.acc, feat: F.tab)),
                ],
              ),
              if (pts.length > 1) ...[
                const SizedBox(height: 10),
                SizedBox(
                  height: 76,
                  child: RepaintBoundary(child: CustomPaint(painter: _LinePainter(pts, th.acc, p.cardC))),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: Text(d.agoN(n - 1 - first.$1, first.$2), style: F.s(14, c: p.soft))),
                    Text(end, style: F.s(14, c: p.soft)),
                  ],
                ),
              ] else
                Text(end, style: F.s(14, c: p.soft)),
              if (_speed && adv.medianSec != null) ...[
                const SizedBox(height: 8),
                Text(d.speed(adv.medianSec!.toStringAsFixed(1)), style: F.s(16, c: p.fg)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _CalPainter extends CustomPainter {
  final List<Color?> colors;
  final double cell, gap;
  final int ring;
  final Color ink;
  const _CalPainter({required this.colors, required this.cell, required this.gap, required this.ring, required this.ink});
  @override
  void paint(Canvas c, Size s) {
    final f = Paint();
    for (final (i, x) in colors.indexed) {
      if (x == null) continue;
      final r = RRect.fromRectAndRadius(
        Rect.fromLTWH((i ~/ 7) * (cell + gap), (i % 7) * (cell + gap), cell, cell),
        Radius.circular(cell * .28),
      );
      c.drawRRect(r, f..color = x);
      if (i == ring) {
        c.drawRRect(
          r.deflate(.75),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = ink,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_CalPainter o) => o.ring != ring || o.cell != cell || o.ink != ink || !identical(o.colors, colors);
}

class _LinePainter extends CustomPainter {
  final List<(int, int)> pts;
  final Color acc, paper;
  const _LinePainter(this.pts, this.acc, this.paper);
  @override
  void paint(Canvas c, Size s) {
    if (pts.length < 2 || s.width <= 0 || s.height <= 0) return;
    final lo = pts.map((x) => x.$2).reduce(math.min).toDouble(), hi = pts.map((x) => x.$2).reduce(math.max).toDouble();
    // a small change stays small: at least forty points from top to bottom
    final span = math.max(40.0, hi - lo);
    final base = math.max(0.0, math.min(lo - (span - (hi - lo)) / 2, 100 - span));
    final x0 = pts.first.$1, w = (pts.last.$1 - x0).toDouble();
    if (w <= 0) return;
    Offset at((int, int) p) => Offset((p.$1 - x0) / w * (s.width - 6), 7 + (s.height - 18) * (1 - (p.$2 - base) / span));
    final line = Path()..moveTo(at(pts.first).dx, at(pts.first).dy);
    for (final p in pts.skip(1)) {
      line.lineTo(at(p).dx, at(p).dy);
    }
    final end = at(pts.last);
    final area = Path.from(line)
      ..lineTo(end.dx, s.height)
      ..lineTo(0, s.height)
      ..close();
    c.drawPath(area, Paint()..color = acc.withValues(alpha: .11));
    c.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..color = acc,
    );
    c.drawCircle(end, 7.5, Paint()..color = paper);
    c.drawCircle(end, 5, Paint()..color = acc);
  }

  @override
  bool shouldRepaint(_LinePainter o) => o.acc != acc || !identical(o.pts, pts);
}
