/// The Chapter Map: one level is a road that climbs through the page's own scenery (Josh, 27 Dec 2026, replacing the
/// sideways hand scroll). The chapters are stones on the road, the first at the foot, and beside each stands the
/// building its topic asks for (`syllabus_content.dart`, the same 13 places as before). What is learned or under way
/// stands in full colour, what is still closed in one pale colour of its hills; the stone says it too: a tick, a
/// ringed tick (skipped), the open number, a plain number. A sealed chapter carries 好, one whose revisit is due a
/// turning arrow. A culture note is a small book on the road where its phase ends, and the pavilion at the top is the
/// realm's gate. The scenery stands still behind; the road and its buildings are painted once per level.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/syllabus.dart' show ChapterState;
import '../app/syllabus_content.dart';
import 'flat.dart';
import 'glass.dart';
import 'theme.dart';
import 'widgets.dart' show wholeScale;

/// how a finished chapter was finished: learned (a full stone), skipped by a test or below the learner's level (a ring),
/// sealed 好 at its revisit
enum SealLook { learned, skipped, good }

/// one chapter on the road
class ScrollStation {
  final String zh; // its number in hanzi
  final String label; // "4. Belanja baju"
  final String aria; // what TalkBack reads
  final ChapterState state;
  final int phase; // 0..3
  final Scene scene;
  final bool selected;
  final SealLook look;
  final bool due; // its revisit is due
  final VoidCallback onTap;
  const ScrollStation({
    required this.zh,
    required this.label,
    required this.aria,
    required this.state,
    required this.phase,
    required this.scene,
    required this.selected,
    this.look = SealLook.learned,
    this.due = false,
    required this.onTap,
  });

  /// the name without its number (the stone has it)
  String get name => label.replaceFirst(RegExp(r'^[\d.]+ '), '');
  bool get finished => state == ChapterState.done || state == ChapterState.credited;
  bool get closed => state == ChapterState.locked || state == ChapterState.testOut;
}

/// the culture note at the end of a phase
class ScrollNote {
  final bool open; // the phase is finished
  final bool read; // opened before
  final String title;
  final VoidCallback onTap;
  const ScrollNote({required this.open, required this.read, required this.title, required this.onTap});
}

/// a level's numbers in hanzi (一 … 二十)
String hanNum(int n) {
  const d = ['', '一', '二', '三', '四', '五', '六', '七', '八', '九'];
  if (n <= 0) return '〇';
  if (n < 10) return d[n];
  if (n == 10) return '十';
  if (n < 20) return '十${d[n - 10]}';
  return '${d[n ~/ 10]}十${d[n % 10]}';
}

/// the map's own colours: the names stand on its hills, so the jade day gets a light valley and the evening paler hills
class MapPal {
  final List<Color> sky;
  final Color hill1, hill2, ink, path, num, ground, gold;
  const MapPal._(this.sky, this.hill1, this.hill2, this.ink, this.path, this.num, this.ground, this.gold, [this.stops = const [0.0, .26, .44, .60]]);

  /// where the four colours of the sky stand on the page
  final List<double> stops;
  factory MapPal.of(Pal p) {
    final f = p.flat, bct = p.sky.bct;
    if (identical(f, FlatPal.giok)) {
      Color c(int x) => Color(0xFF000000 | x);
      return MapPal._(
        [c(0x1B4A4D), c(0x6FA59C), c(0xA5C6BD), c(0xCBDFD8)],
        c(bct ? 0xB4CBD0 : 0xA9CBC4),
        c(bct ? 0x9DBAC6 : 0x93BAB3),
        c(0x12302E),
        c(0xFFF9E8),
        bct ? f.numB : f.num,
        p.groundOf(bct),
        c(0x8F560F),
        // (the names of the last chapters stand high: the sky is light enough for them from there on)
        const [.05, .155, .38, .60],
      );
    }
    final h1 = bct ? f.city1 : f.hill1, h2 = bct ? f.city2 : Color.lerp(f.hill1, f.hill2, .72)!;
    final pale = identical(f, FlatPal.sore);
    return MapPal._(
      f.skyLow,
      h1,
      pale ? Color.lerp(h2, const Color(0xFFFFFFFF), .18)! : h2,
      p.fg,
      f.path,
      bct ? f.numB : f.num,
      p.groundOf(bct),
      const Color(0xFF8F560F),
    );
  }
}

/// the scenery behind the whole page: sky, sun, two ranges of hills (HSK) or the town and its rise (BCT)
class MapBackdrop extends CustomPainter {
  final Pal p;
  MapBackdrop(this.p);
  @override
  void paint(Canvas canvas, Size z) {
    final m = MapPal.of(p), f = p.flat, bct = p.sky.bct;
    canvas.drawRect(Offset.zero & z, skyPaint(m, z));
    final k = z.width / 360, v = z.height / 780;
    // (behind the middle peak: the road climbs towards it, and no name ever stands on it)
    final sun = Offset((bct ? 181 : 214) * k, (bct ? 168 : 158) * v);
    canvas
      ..drawCircle(sun, 33, Paint()..color = f.ball.withValues(alpha: f.ring))
      ..drawCircle(sun, 25, Paint()..color = f.ball);
    canvas
      ..save()
      ..scale(k, 1);
    if (bct) {
      townRow(canvas, 400 * v, const [(-6, 36, 130, 0), (30, 28, 175, 1), (62, 34, 60, 3), (100, 30, 150, 0), (134, 26, 85, 0), (168, 34, 118, 2), (206, 26, 160, 1), (238, 36, 95, 3), (280, 28, 135, 0), (312, 26, 180, 1), (340, 28, 110, 0)], m.hill1, k: v, foot: 200);
      canvas.drawPath(groundWave(404 * v, 360, z.height), Paint()..color = m.hill2);
    } else {
      canvas
        ..drawPath(ridge(300 * v, const [(200, 150, 80), (40, 70, 70), (340, 60, 60)], base: z.height, k: v), Paint()..color = m.hill1)
        ..drawPath(ridge(400 * v, const [(150, 70, 120), (10, 60, 70), (350, 70, 60)], base: z.height, k: v), Paint()..color = m.hill2);
    }
    canvas.restore();
  }

  static Paint skyPaint(MapPal m, Size z, [double alpha = 1]) => Paint()
    ..shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: alpha == 1 ? m.sky : [for (final c in m.sky) c.withValues(alpha: alpha)],
      stops: m.stops,
    ).createShader(Offset.zero & z);

  @override
  bool shouldRepaint(MapBackdrop o) => !identical(o.p, p);
}

/// where everything stands on a map [w] wide
class _Lay {
  final List<Offset> st = [];
  final Map<int, Offset> note = {};
  late double height;
  late Offset gate;
  final double w, k, step;
  _Lay(this.w, this.k, this.step);

  bool left(int i) => i.isEven;

  /// the middle of a chapter's building
  double side(int i) => left(i) ? w * .183 : w * .822;

  /// a name's room: under the middle of its building, never nearer to the screen's edge than [edge]
  static const edge = 8.0;
  double nameW(int i) => math.min(126 * k, 2 * ((left(i) ? side(i) : w - side(i)) - edge));

  /// under the first stone its building's name (two lines) stays clear of the ground's wave
  static const foot = 80.0, top = 116.0;

  factory _Lay.of(List<ScrollStation> s, Map<int, ScrollNote> notes, double w, double view, double text) {
    // two buildings on one side stand two steps apart: 53 above the stone, the name (three lines at most) under it
    final l = _Lay(w, w / 360, math.max(56.0, (66 + 3 * 16.5 * text) / 2));
    final n = s.length;
    l.height = math.max(view, foot + top + l.step * (n - 1));
    for (var i = 0; i < n; i++) {
      l.st.add(Offset(w * (l.left(i) ? .417 : .589), l.height - foot - l.step * i));
    }
    l.gate = l.st.isEmpty ? Offset(w * .5, 60) : Offset(w * .5, l.st.last.dy - 64);
    for (final ph in notes.keys) {
      final last = s.lastIndexWhere((x) => x.phase == ph);
      if (last < 0) continue;
      final b = last + 1 < n ? l.st[last + 1] : l.gate;
      l.note[ph] = Offset.lerp(l.st[last], b, .5)!;
    }
    return l;
  }

  List<Offset> get road => through([
    Offset(w * .567, height + 36),
    ...st,
    gate + const Offset(0, 2),
  ]);
}

/// the map itself: the road, the chapters on it
class HandScroll extends StatefulWidget {
  final String id; // a new id (another level) opens the map again at its open chapter
  final List<ScrollStation> stations;
  final Map<int, ScrollNote> notes;
  final String gateLabel;
  final bool gateReady, gateSelected;
  final VoidCallback onGate;
  final String label;

  /// the chapter it opens on; past the last one = the gate
  final int focus;
  const HandScroll({
    super.key,
    required this.id,
    required this.stations,
    this.notes = const {},
    required this.gateLabel,
    required this.gateReady,
    this.gateSelected = false,
    required this.onGate,
    required this.label,
    required this.focus,
  });

  @override
  State<HandScroll> createState() => HandScrollState();
}

class HandScrollState extends State<HandScroll> {
  ScrollController? _c;
  String? _for;
  _Lay? _lay;

  /// where the map rests so that chapter [i] stands low in it, with the way ahead above
  double _rest(_Lay l, int i, double view) {
    final most = math.max(0.0, l.height - view);
    if (l.st.isEmpty) return 0;
    final y = i >= l.st.length ? l.gate.dy + 40 : l.st[i].dy;
    return (y - view * (i >= l.st.length ? .4 : .66)).clamp(0.0, most);
  }

  /// moves to the chapter [i] (past the last one: the gate), only as far as it takes to see it whole
  void showStation(int i) {
    final c = _c, l = _lay;
    if (c == null || l == null || !c.hasClients) return;
    final view = c.position.viewportDimension;
    final y = i >= l.st.length ? l.gate.dy : l.st[i].dy;
    final most = c.position.maxScrollExtent;
    final to = math.max(math.min(c.offset, y - 96), y + 86 - view).clamp(0.0, most);
    if ((to - c.offset).abs() < 1) return;
    if (motion(context, MD.slow) == Duration.zero) {
      c.jumpTo(to);
    } else {
      c.animateTo(to, duration: motion(context, MD.slow), curve: Curves.easeOutCubic);
    }
  }

  @override
  void didUpdateWidget(HandScroll oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.id != widget.id) return;
    int sel(HandScroll w) => w.gateSelected ? w.stations.length : w.stations.indexWhere((s) => s.selected);
    final now = sel(widget);
    if (now >= 0 && now != sel(oldWidget)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) showStation(now);
      });
    }
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final mp = MapPal.of(p);
    final text = (MediaQuery.textScalerOf(context).scale(14) / 14).clamp(1.0, 1.25);
    return LayoutBuilder(
      builder: (context, box) {
        final w = math.min(box.maxWidth, 460.0), view = box.maxHeight;
        final lay = _lay = _Lay.of(widget.stations, widget.notes, w, view, text);
        if (_for != widget.id || _c == null) {
          final old = _c;
          if (old != null) WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
          _c = ScrollController(initialScrollOffset: _rest(lay, widget.focus, view));
          _for = widget.id;
        }
        return Semantics(
          container: true,
          label: widget.label,
          child: SingleChildScrollView(
            key: ValueKey(widget.id),
            controller: _c,
            physics: const BouncingScrollPhysics(),
            child: Center(
              child: SizedBox(
                width: w,
                height: lay.height,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: RepaintBoundary(
                        child: CustomPaint(isComplex: true, painter: _Road(lay, widget, p, mp)),
                      ),
                    ),
                    for (var i = 0; i < widget.stations.length; i++) _station(mp, widget.stations[i], lay, i),
                    for (final e in widget.notes.entries)
                      if (lay.note[e.key] != null) _note(mp, p, e.value, lay.note[e.key]!),
                    _gate(mp, lay),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// a chapter: its whole side of the road can be tapped (the picture is painted once behind it)
  Widget _station(MapPal mp, ScrollStation s, _Lay l, int i) {
    final at = l.st[i], left = l.left(i), x = l.side(i);
    final w = l.nameW(i);
    // the box: from the building's side to its stone
    final a = left ? x - w / 2 : at.dx - 22, b = left ? at.dx + 22 : x + w / 2;
    return Positioned(
      left: a,
      width: b - a,
      top: at.dy - 50,
      height: l.step * 2 - 4,
      child: Press(
        onTap: s.onTap,
        label: s.aria,
        selected: s.selected,
        scale: .97,
        child: Align(
          alignment: left ? Alignment.topLeft : Alignment.topRight,
          child: Padding(
            padding: const EdgeInsets.only(top: 58),
            child: SizedBox(
              width: w,
              child: Builder(
                builder: (c) {
                  final st = F.s(14, w: s.selected ? FontWeight.w800 : FontWeight.w600, c: mp.ink, h: 1.17);
                  final k = wholeScale(c, s.name, st, w, lines: 3, most: math.min(1.25, Th.themeOf(c).fsd));
                  return Text(s.name, maxLines: 3, textAlign: TextAlign.center, textScaler: TextScaler.linear(k), style: st);
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _note(MapPal mp, Pal p, ScrollNote n, Offset at) => Positioned(
    left: at.dx - 24,
    top: at.dy - 24,
    width: 48,
    height: 48,
    child: Press(
      onTap: n.onTap,
      label: n.title.replaceAll('\n', ', '),
      scale: .92,
      child: Center(
        child: Container(
          width: 26,
          height: 26,
          alignment: Alignment.center,
          decoration: BoxDecoration(shape: BoxShape.circle, color: mp.path),
          // open: a green book; not yet: the book in the stone's own quiet colour
          child: FlatIcon(FI.book, size: 17, cols: n.open ? pigOf(Th.of(context).p.paper ?? p, Pig.mal) : (mp.num.withValues(alpha: .62), mp.num.withValues(alpha: .3)), cut: mp.path),
        ),
      ),
    ),
  );

  Widget _gate(MapPal mp, _Lay l) => Positioned(
    left: l.gate.dx - 80,
    top: l.gate.dy - 46,
    width: 160,
    child: Press(
      onTap: widget.onGate,
      label: widget.gateLabel,
      selected: widget.gateSelected,
      scale: .95,
      child: const SizedBox(height: 64),
    ),
  );
}

/// the road with its stones, buildings, marks and the pavilion at its end
class _Road extends CustomPainter {
  final _Lay l;
  final HandScroll map;
  final Pal p;
  final MapPal mp;
  _Road(this.l, this.map, this.p, this.mp);

  static final _seal = <int, TextPainter>{};
  static TextPainter _t(String s, TextStyle st) => TextPainter(text: TextSpan(text: s, style: st), textDirection: TextDirection.ltr)..layout();

  void _tick(Canvas c, Offset o, double r, Color col) => c.drawPath(
    Path()
      ..moveTo(o.dx - r * .46, o.dy + r * .04)
      ..lineTo(o.dx - r * .12, o.dy + r * .38)
      ..lineTo(o.dx + r * .5, o.dy - r * .32),
    Paint()
      ..color = col
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * .24
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round,
  );

  @override
  void paint(Canvas canvas, Size size) {
    final bct = p.sky.bct;
    canvas.drawPath(ribbon(l.road, 13, 6), Paint()..color = Color.lerp(mp.hill2, mp.path, .82)!);
    // the pavilion: in its own colours once its door is open
    final ready = map.gateReady;
    final (lw, lr, _, _) = p.flat.lock(bct);
    pavilion(canvas, l.gate.dx, l.gate.dy, map.gateSelected ? 1.9 : 1.6, ready ? p.flat.hallWall : lw, ready ? (p.dark ? p.flat.hallRoof : mp.ground) : lr);
    if (ready || map.gateSelected) {
      canvas.drawCircle(l.gate + const Offset(26, -34), 4.5, Paint()..color = const Color(0xFFF3BE5E));
    }

    for (var i = 0; i < map.stations.length; i++) {
      final s = map.stations[i], o = l.st[i], sel = s.selected, x = l.side(i);
      final z = sel ? 1.16 : .98;
      drawPlace(canvas, s.scene.name, x, o.dy + 4, z, placeCols(p, bct, lock: s.closed));
      final r = sel ? 19.0 : 13.5;
      canvas.drawCircle(o, r, Paint()..color = mp.path);
      final ring = Paint()
        ..color = mp.ground
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4;
      if (s.finished && s.look == SealLook.skipped) {
        canvas.drawCircle(o, r - 3, ring);
        _tick(canvas, o, r - 2, mp.ground);
      } else if (s.finished) {
        canvas.drawCircle(o, r - 3, Paint()..color = mp.ground);
        _tick(canvas, o, r - 2, const Color(0xFFFFFFFF));
      } else {
        final open = s.state == ChapterState.active;
        if (open) canvas.drawCircle(o, r - (sel ? 4 : 2.6), Paint()..color = mp.ground);
        // (it can be passed by a test: its stone is ringed)
        if (s.state == ChapterState.testOut) canvas.drawCircle(o, r - 2.4, ring..strokeWidth = 1.8);
        final t = _t(
          '${i + 1}',
          TextStyle(fontFamily: F.ui, fontWeight: FontWeight.w700, fontSize: sel ? 17 : (i > 8 ? 13 : 13.5), height: 1, color: open ? const Color(0xFFFFFFFF) : mp.num),
        );
        t.paint(canvas, o - Offset(t.width / 2, t.height / 2));
      }
      if (s.finished && (s.due || s.look == SealLook.good)) {
        final m = Offset(x + (l.left(i) ? 34 : -34) * z, o.dy - 40 * z);
        if (s.due) {
          canvas.drawCircle(m, 13, Paint()..color = p.cardC);
          canvas
            ..save()
            ..translate(m.dx - 9, m.dy - 9)
            ..scale(18 / 24);
          FI.repeat.paint(canvas, [pigOf(p, Pig.cin).$1, pigOf(p, Pig.cin).$2, p.cardC]);
          canvas.restore();
        } else {
          canvas
            ..save()
            ..translate(m.dx, m.dy)
            ..rotate(-6 * math.pi / 180)
            ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-11, -11, 22, 22), const Radius.circular(6)), Paint()..color = mp.gold);
          final t = _seal[0] ??= _t('好', const TextStyle(fontFamily: F.hz, fontWeight: FontWeight.w700, fontSize: 14, height: 1, color: cream));
          t.paint(canvas, Offset(-t.width / 2, -t.height / 2));
          canvas.restore();
        }
      }
    }
  }

  @override
  bool shouldRepaint(_Road o) => o.p != p || !identical(o.map, map) || o.l.w != l.w || o.l.height != l.height || o.l.step != l.step;
}
