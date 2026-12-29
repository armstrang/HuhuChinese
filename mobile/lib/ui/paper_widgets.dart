part of 'paper.dart';

/// a BCT page's material as it is printed: an email, a text message, a shop page, a notice, a business card, a table,
/// a sign, a chart or an article (u.look; a form when u.k is 'form'). Text only: lines split by "/", table cells by
/// "|", "__word__" underlined
class PaperDoc extends StatelessWidget {
  final PUnit u;
  const PaperDoc(this.u, {super.key});

  static List<String> _lines(String s) => [for (final x in s.split('/')) if (x.trim().isNotEmpty) x.trim()];

  /// a line with its underlined words (the article's "第二段中画线的词语")
  static Widget rich(String z, TextStyle st, {TextAlign align = TextAlign.start}) {
    if (!z.contains('__')) return Text(z, style: st, textAlign: align);
    final parts = z.split('__');
    return Text.rich(
      TextSpan(
        children: [
          for (final (i, x) in parts.indexed)
            TextSpan(text: x, style: i.isOdd ? st.copyWith(decoration: TextDecoration.underline, decorationThickness: 1.6) : null),
        ],
      ),
      style: st,
      textAlign: align,
    );
  }

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final body = F.s(17, family: F.hz, c: p.fg, h: 1.6);
    final small = F.s(14, family: F.hz, c: p.soft, h: 1.45);
    final lines = _lines(u.text);
    Widget frame(Widget child, {EdgeInsets pad = const EdgeInsets.fromLTRB(16, 14, 16, 14), double radius = 16}) => Container(
      padding: pad,
      decoration: BoxDecoration(
        color: p.cardC,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: p.line),
      ),
      child: child,
    );
    Widget paras() => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final l in lines)
          Padding(padding: const EdgeInsets.only(bottom: 6), child: rich(l, body)),
      ],
    );

    if (u.k == 'form') {
      // a form: label and value per row; a blank is the question's number in brackets
      return frame(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (u.head.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(u.head.first, textAlign: TextAlign.center, style: F.s(18, family: F.hz, w: FontWeight.w700, c: p.fg)),
              ),
            for (final l in lines)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 7),
                decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.line))),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2, child: Text(l.split('：').first, style: body.copyWith(color: p.soft))),
                    Expanded(flex: 3, child: Text(l.contains('：') ? l.substring(l.indexOf('：') + 1) : '', style: body)),
                  ],
                ),
              ),
          ],
        ),
      );
    }
    switch (u.look) {
      case 'email':
        return frame(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final h in u.head) Text(h, style: small),
              Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Divider(height: 1, color: p.line)),
              paras(),
            ],
          ),
        );
      case 'sms':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (u.head.isNotEmpty) Padding(padding: const EdgeInsets.only(left: 6, bottom: 6), child: Text(u.head.join('  '), style: small)),
            Container(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
              margin: const EdgeInsets.only(right: 40),
              decoration: BoxDecoration(
                color: th.acc.withValues(alpha: .10),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(4),
                  topRight: Radius.circular(18),
                  bottomLeft: Radius.circular(18),
                  bottomRight: Radius.circular(18),
                ),
              ),
              child: paras(),
            ),
          ],
        );
      case 'web':
        return frame(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, h) in u.head.indexed)
                Text(h, style: i == 0 ? F.s(18, family: F.hz, w: FontWeight.w700, c: p.fg) : F.s(16, family: F.hz, w: FontWeight.w700, c: p.bad)),
              const SizedBox(height: 8),
              paras(),
            ],
          ),
        );
      case 'notice':
        return Container(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
          decoration: BoxDecoration(
            color: p.cardC,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: p.fg.withValues(alpha: .45), width: 1.6),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (u.head.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(u.head.first, textAlign: TextAlign.center, style: F.s(20, family: F.hz, w: FontWeight.w700, c: p.fg)),
                ),
              paras(),
              for (final h in u.head.skip(1)) Text(h, textAlign: TextAlign.right, style: body),
            ],
          ),
        );
      case 'card':
        // a business card: company, the name large, the title, then the contact lines
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380, minHeight: 190),
            child: frame(
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (u.head.isNotEmpty) Text(u.head[0], style: small.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  if (u.head.length > 1)
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.end,
                      children: [
                        Text(u.head[1], style: F.s(24, family: F.hz, w: FontWeight.w700, c: p.fg)),
                        if (u.head.length > 2) Text(u.head[2], style: small),
                      ],
                    ),
                  const SizedBox(height: 12),
                  for (final l in lines) Text(l, style: F.s(13, family: F.hz, c: p.soft, h: 1.35)),
                ],
              ),
              radius: 10,
            ),
          ),
        );
      case 'table':
        final rows = [for (final l in lines) l.split('|').map((x) => x.trim()).toList()];
        final cols = rows.fold<int>(0, (a, r) => math.max(a, r.length));
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (u.head.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(u.head.first, textAlign: TextAlign.center, style: F.s(17, family: F.hz, w: FontWeight.w700, c: p.fg)),
              ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Table(
                defaultColumnWidth: const IntrinsicColumnWidth(),
                border: TableBorder.all(color: p.line),
                children: [
                  for (final (i, r) in rows.indexed)
                    TableRow(
                      decoration: BoxDecoration(color: i == 0 ? p.sunk : p.cardC),
                      children: [
                        for (var c = 0; c < cols; c++)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            child: Text(
                              c < r.length ? r[c] : '',
                              style: F.s(15, family: F.hz, w: i == 0 ? FontWeight.w700 : FontWeight.w400, c: p.fg, h: 1.4),
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
            for (final h in u.head.skip(1)) Padding(padding: const EdgeInsets.only(top: 6), child: Text(h, style: small)),
          ],
        );
      case 'sign':
        return Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 18),
            decoration: BoxDecoration(
              color: p.cardC,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: p.bad, width: 2.4),
            ),
            child: Column(
              children: [
                for (final (i, l) in lines.indexed)
                  Text(
                    l,
                    textAlign: TextAlign.center,
                    style: i == 0 ? F.s(26, family: F.hz, w: FontWeight.w800, c: p.fg) : small,
                  ),
              ],
            ),
          ),
        );
    }
    // a chart (with its commentary), an article, or the task's letter
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (u.head.isNotEmpty && u.look != 'article')
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(u.head.first, textAlign: TextAlign.center, style: F.s(17, family: F.hz, w: FontWeight.w700, c: p.fg)),
          ),
        if (u.chart != null) ...[PaperChart(u.chart!), const SizedBox(height: 10)],
        if (u.look == 'article' && u.head.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(u.head.first, textAlign: TextAlign.center, style: F.s(18, family: F.hz, w: FontWeight.w700, c: p.fg)),
          ),
        if (lines.isNotEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final l in lines)
                Padding(padding: const EdgeInsets.only(bottom: 8), child: rich('　　$l', body)),
            ],
          ),
      ],
    );
  }
}

/// a chart as printed (no numbers on the bars: read them off the scale); TalkBack hears every value
class PaperChart extends StatelessWidget {
  final PChart c;
  const PaperChart(this.c, {super.key});
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final colors = [th.acc, p.fg.withValues(alpha: .55), p.good, p.bad, p.soft, p.mute];
    final legend = c.t == 'pie' ? [for (final r in c.rows) r.label] : c.series;
    // the words grow with the phone's text, up to where they still fit under their bars
    final size = MediaQuery.textScalerOf(context).scale(14).clamp(14.0, 18.0);
    return Semantics(
      label: c.spoken(),
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
          decoration: BoxDecoration(color: p.cardC, borderRadius: BorderRadius.circular(18), border: Border.all(color: p.line)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (c.unit.isNotEmpty) Text(c.unit, style: F.s(14, family: F.hz, c: p.soft)),
              const SizedBox(height: 6),
              SizedBox(
                height: 176 + size * 3,
                child: CustomPaint(
                  painter: _ChartPainter(c, colors, p.fg, p.line, p.soft, size),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 14,
                runSpacing: 6,
                children: [
                  for (final (i, s) in legend.indexed)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(color: colors[i % colors.length], borderRadius: BorderRadius.circular(3)),
                        ),
                        const SizedBox(width: 6),
                        Text(s, style: F.s(14, family: F.hz, c: p.fg)),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  final PChart c;
  final List<Color> colors;
  final Color ink, line, soft;
  final double size; // of its words
  _ChartPainter(this.c, this.colors, this.ink, this.line, this.soft, this.size);

  TextPainter _tp(String s, Color color, [double wide = 120]) => TextPainter(
    text: TextSpan(text: s, style: F.s(size, family: F.hz, c: color, h: 1.15, raw: true)),
    textAlign: TextAlign.center,
    textDirection: TextDirection.ltr,
  )..layout(maxWidth: wide);

  void _text(Canvas cv, String s, Offset at, {Color? color, bool center = true, bool right = false}) {
    final tp = _tp(s, color ?? soft);
    final dx = right ? at.dx - tp.width : (center ? at.dx - tp.width / 2 : at.dx);
    tp.paint(cv, Offset(dx, at.dy));
    tp.dispose();
  }

  @override
  void paint(Canvas cv, Size box) {
    if (c.rows.isEmpty || box.width <= 0 || box.height <= 0) return;
    if (c.t == 'pie') {
      final total = c.rows.fold<double>(0, (a, r) => a + (r.v.isEmpty ? 0 : r.v.first));
      final rr = math.min(box.width, box.height) / 2 - 6;
      if (rr <= 0) return;
      final ctr = Offset(box.width / 2, box.height / 2);
      var a0 = -math.pi / 2;
      for (final (i, r) in c.rows.indexed) {
        final v = r.v.isEmpty ? 0.0 : r.v.first;
        final sw = total == 0 ? 0.0 : (v / total) * math.pi * 2;
        cv.drawArc(Rect.fromCircle(center: ctr, radius: rr), a0, sw, true, Paint()..color = colors[i % colors.length]);
        final mid = a0 + sw / 2;
        _text(cv, '${(v / math.max(1e-9, total) * 100).round()}%', ctr + Offset(math.cos(mid), math.sin(mid)) * rr * .62 - Offset(0, size * .58),
            color: ink);
        a0 += sw;
      }
      return;
    }
    // the scale: a round top, five lines
    final top = c.rows.fold<double>(0, (a, r) => r.v.fold(a, math.max));
    var step = 1.0;
    for (final s in [1, 2, 5, 10, 20, 25, 50, 100, 200, 250, 500, 1000, 2000, 5000]) {
      step = s.toDouble();
      if (top / step <= 5) break;
    }
    final rawMaxV = (top / step).ceil() * step;
    final maxV = rawMaxV <= 0 ? step : rawMaxV;
    final left = size * 2.6;
    // a name wider than its bar's place goes on two or three lines: two names never run into each other
    final w = box.width - left;
    if (w <= 0) return;
    final names = [for (final r in c.rows) _tp(r.label, ink, math.max(size * 1.1, w / c.rows.length - 6))];
    final h = box.height - names.fold<double>(0, (a, t) => math.max(a, t.height)) - 6;
    if (h <= 0) {
      for (final tp in names) {
        tp.dispose();
      }
      return;
    }
    final grid = Paint()..color = line..strokeWidth = 1;
    for (var y = 0.0; y <= maxV + 1e-9; y += step) {
      final py = h - y / maxV * h;
      cv.drawLine(Offset(left, py), Offset(box.width, py), grid);
      _text(cv, y == y.roundToDouble() ? '${y.round()}' : '$y', Offset(left - 6, py - size * .58), right: true);
    }
    final n = c.rows.length;
    final slot = w / n;
    final ns = math.max(1, c.series.length);
    if (c.t == 'line') {
      for (var s = 0; s < ns; s++) {
        final path = Path();
        var started = false;
        for (final (i, r) in c.rows.indexed) {
          if (s >= r.v.length) continue;
          final pt = Offset(left + slot * (i + .5), h - r.v[s] / maxV * h);
          !started ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
          started = true;
          cv.drawCircle(pt, 3.5, Paint()..color = colors[s % colors.length]);
        }
        if (started) {
          cv.drawPath(path, Paint()..color = colors[s % colors.length]..style = PaintingStyle.stroke..strokeWidth = 2.4);
        }
      }
    } else {
      final bw = math.min(26.0, slot * .7 / ns);
      final barW = math.max(0.0, bw - 2);
      for (final (i, r) in c.rows.indexed) {
        final x0 = left + slot * (i + .5) - bw * ns / 2;
        for (var s = 0; s < ns && s < r.v.length; s++) {
          final bh = (r.v[s] / maxV * h).clamp(0.0, h);
          if (barW <= 0 || bh <= 0) continue;
          cv.drawRRect(
            RRect.fromRectAndCorners(Rect.fromLTWH(x0 + s * bw + 1, h - bh, barW, bh), topLeft: const Radius.circular(3), topRight: const Radius.circular(3)),
            Paint()..color = colors[s % colors.length],
          );
        }
      }
    }
    for (var i = 0; i < n; i++) {
      names[i].paint(cv, Offset(left + slot * (i + .5) - names[i].width / 2, h + 5));
      names[i].dispose();
    }
  }

  @override
  bool shouldRepaint(_ChartPainter o) => o.c != c || o.ink != ink || o.line != line || o.soft != soft || o.size != size;
}

/// a line of a dialogue as printed: '男：…' → speaker + words
List<PLine> splitLines(String z) => [
  for (final s in z.split('/').map((x) => x.trim()).where((x) => x.isNotEmpty))
    () {
      final m = RegExp(r'^(男|女|问)[：:](.*)$').firstMatch(s);
      return m == null ? PLine('', s, '') : PLine(m.group(1)!, m.group(2)!.trim(), '');
    }(),
];

/// Chinese text, with its pinyin above it on HSK 1–2 papers
class ZhText extends StatelessWidget {
  final String z;
  final double size;
  final String py;
  const ZhText(this.z, {super.key, this.size = 17, this.py = ''});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final zh = Text(
      // an empty gap stays on one line
      z.replaceAll(RegExp('（[ \u3000]*）'), '（\u00a0\u00a0\u00a0）'),
      style: F.s(size, family: F.hz, c: p.fg, h: 1.55),
    );
    if (py.isEmpty) return zh;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(py, style: F.s(12.5, c: p.soft, h: 1.35)),
        zh,
      ],
    );
  }
}

/// a picture of the simulations and the HSKK photos: a small coloured scene (tool/exam_pics.py), its corners rounded.
/// [fill] = it covers its whole box (a choice's card), else it stands in it as a square
class SceneImg extends StatelessWidget {
  final String name;
  final bool fill;
  final double radius;

  /// TalkBack hears what it shows (a picture inside a button leaves that to the button's label)
  final bool say;
  const SceneImg(this.name, {super.key, this.fill = false, this.radius = 14, this.say = false});
  @override
  Widget build(BuildContext context) {
    final img = Image.asset(
      'assets/scenes/$name.webp',
      fit: BoxFit.cover,
      filterQuality: FilterQuality.medium,
      semanticLabel: say ? app.pap.scene(name) : '',
      errorBuilder: (c, e, s) => const SizedBox(),
    );
    final box = ClipRRect(borderRadius: BorderRadius.circular(radius), child: img);
    return fill ? SizedBox.expand(child: box) : Center(child: AspectRatio(aspectRatio: 1, child: box));
  }
}

/// the small sound wave of a recording row (still; brighter while it plays)
/// a recording's wave: still bars, or bars that rise and fall while it plays (still with remove animations)
class _Wave extends StatefulWidget {
  final bool on;
  final int bars;
  final double h; // height scale
  const _Wave({required this.on, this.bars = 10, this.h = 1});
  @override
  State<_Wave> createState() => _WaveState();
}

class _WaveState extends State<_Wave> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  static const hs = [6.0, 10, 14, 9, 16, 11, 7, 13, 9, 5, 12, 8, 15, 10, 6, 13, 9, 11];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(_Wave old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final calm = calmOf(context);
    if (widget.on && !calm) {
      if (!_c.isAnimating) _c.repeat();
    } else {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final c = widget.on ? th.acc : th.p.mute;
    return RepaintBoundary(
      child: ClipRect(
        child: SizedBox(
          height: 18 * widget.h,
          // as many bars as the room holds: a narrow chip (large text, small phone) shows fewer
          child: LayoutBuilder(
            builder: (_, box) {
              final n = box.maxWidth.isFinite ? math.max(0, math.min(widget.bars, ((box.maxWidth + 3) / 6).floor())) : widget.bars;
              return AnimatedBuilder(
                animation: _c,
                builder: (_, _) => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < n; i++) ...[
                      Container(
                        width: 3,
                        height:
                            widget.h *
                            (widget.on
                                ? 4 + (hs[i % hs.length] - 4) * (.55 + .45 * math.sin((_c.value + i / 7) * 2 * math.pi).abs())
                                : hs[i % hs.length] * .7),
                        decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(2)),
                      ),
                      if (i < n - 1) const SizedBox(width: 3),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// a round button of the exam's top bar
class _TopBtn extends StatelessWidget {
  final Ic icon;
  final String label;
  final bool on;
  final VoidCallback onTap;
  const _TopBtn({required this.icon, required this.label, required this.onTap, this.on = false});
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    return Press(
      onTap: onTap,
      label: label,
      selected: on,
      scale: .9,
      child: SizedBox(
        width: 48,
        height: 48,
        child: Center(
          child: on
              ? Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: th.acc, shape: BoxShape.circle),
                  child: Icon2(icon, size: 20, color: th.p.sky.ground, width: 2.6),
                )
              : Icon2(icon, size: 21, color: th.p.fg, width: 2),
        ),
      ),
    );
  }
}

/// back a page: white paper beside the button that goes on
class _PrevBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool arrow; // the arrow alone (large text)
  const _PrevBtn(this.label, {required this.onTap, this.arrow = false});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    return Press(
      onTap: onTap,
      scale: .97,
      label: label,
      child: Container(
        height: 54,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(color: p.cardC, borderRadius: BorderRadius.circular(999), border: Border.all(color: p.line)),
        child: arrow ? Icon2(I.back, size: 20, color: p.fg) : FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1, style: F.s(17, w: FontWeight.w600, c: p.fg))),
      ),
    );
  }
}

/// a part of the page that scrolls: its bar stands at the edge whenever there is more than fits
class _Pane extends StatefulWidget {
  final List<Widget> children;
  final EdgeInsets padding;
  const _Pane({required this.children, required this.padding});
  @override
  State<_Pane> createState() => _PaneState();
}

class _PaneState extends State<_Pane> {
  final _c = ScrollController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    return RawScrollbar(
      controller: _c,
      thumbVisibility: true,
      thickness: 4,
      radius: const Radius.circular(4),
      thumbColor: p.mute.withValues(alpha: .75),
      mainAxisMargin: 6,
      crossAxisMargin: 3,
      child: SingleChildScrollView(
        controller: _c,
        padding: widget.padding,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: widget.children),
      ),
    );
  }
}

/// two panes, one above the other, each scrolling on its own, with a handle between them to give either more
/// room (as the computer test shows a text and its questions)
class _SplitPane extends StatefulWidget {
  final List<Widget> top, bottom;
  final String label;

  /// side by side also on a narrower page (a phone lying down)
  final bool side;
  final double start; // the first pane's share to begin with
  const _SplitPane({super.key, required this.top, required this.bottom, required this.label, this.side = false, this.start = .48});
  @override
  State<_SplitPane> createState() => _SplitPaneState();
}

class _SplitPaneState extends State<_SplitPane> {
  late double f = widget.start; // the first pane's share (the text: top, or left on a wide screen)
  static const _stops = [.3, .48, .7];

  void _set(double v) => setState(() => f = v.clamp(.22, .78));

  /// a tap on the handle steps through three sizes: the same as dragging, for anyone who can't drag
  void _step() {
    final i = _stops.indexWhere((x) => x > f + .01);
    _set(i < 0 ? _stops.first : _stops[i]);
  }

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    return LayoutBuilder(
      builder: (c, k) {
        const handle = 28.0;
        // wide (a tablet on its side): the text on the left, the questions on the right, as on the computer test
        final side = widget.side || k.maxWidth >= 900;
        final room = math.max(0.0, (side ? k.maxWidth : k.maxHeight) - handle);
        final first = (room * f).clamp(room * .22, room * .78);
        final textPane = Paper(
          radius: 18,
          padding: EdgeInsets.zero,
          child: _Pane(padding: const EdgeInsets.fromLTRB(14, 12, 14, 12), children: widget.top),
        );
        final grip = Semantics(
          label: widget.label,
          value: '${(f * 100).round()}%',
          increasedValue: '${((f + .1).clamp(.22, .78) * 100).round()}%',
          decreasedValue: '${((f - .1).clamp(.22, .78) * 100).round()}%',
          onIncrease: () => _set(f + .1),
          onDecrease: () => _set(f - .1),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _step,
            onVerticalDragUpdate: side || room <= 0 ? null : (d) => _set((first + d.delta.dy) / room),
            onHorizontalDragUpdate: !side || room <= 0 ? null : (d) => _set((first + d.delta.dx) / room),
            child: SizedBox(
              width: side ? handle : null,
              height: side ? null : handle,
              child: Center(
                child: Container(
                  width: side ? 5 : 44,
                  height: side ? 44 : 5,
                  decoration: BoxDecoration(color: p.mute.withValues(alpha: .7), borderRadius: BorderRadius.circular(3)),
                ),
              ),
            ),
          ),
        );
        if (side) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(width: math.max(0.0, first - 16), child: textPane),
                grip,
                Expanded(
                  child: _Pane(padding: const EdgeInsets.fromLTRB(0, 0, 10, 12), children: widget.bottom),
                ),
              ],
            ),
          );
        }
        return Column(
          children: [
            SizedBox(
              height: first,
              child: Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: textPane),
            ),
            grip,
            Expanded(
              child: _Pane(padding: const EdgeInsets.fromLTRB(16, 0, 16, 12), children: widget.bottom),
            ),
          ],
        );
      },
    );
  }
}

/// Audit 14 Dec (I12): while the paper loads. The spinner fades in only after about 0.3 s, so a quick load shows
/// nothing; TalkBack hears what is happening.
class _PaperLoading extends StatelessWidget {
  const _PaperLoading();

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final label = SpeakingCopy(app.lang).ppLoading;
    return Center(
      child: Semantics(
        label: label,
        liveRegion: true,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: motion(context, MD.slow),
          curve: const Interval(.5, 1),
          builder: (c, v, child) => Opacity(opacity: v, child: child),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(width: 26, height: 26, child: CircularProgressIndicator(strokeWidth: 2.5, color: th.acc)),
              const SizedBox(height: 12),
              ExcludeSemantics(child: Text(label, style: F.s(14, c: th.p.soft))),
            ],
          ),
        ),
      ),
    );
  }
}

/// a picture to pick: a little taller than wide, as tall as its page allows
class _PicBox extends StatelessWidget {
  final Widget child;
  const _PicBox({required this.child});
  @override
  Widget build(BuildContext context) {
    final h = AnsRoom.of(context);
    return h == null ? AspectRatio(aspectRatio: .9, child: child) : SizedBox(height: h, child: child);
  }
}
