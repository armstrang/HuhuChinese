/// The cultivation card (share.js): a picture of where the learner is, to share. 1080 × 1350 (4:5, shown whole by
/// most apps), in the app's flat scenery: Huhu on the sun, the hills, the ground with the realm and three numbers. Only
/// the learner's own realm is drawn. The picture is made on the phone and goes only to the app the learner picks
/// (Android's share sheet). The look back (Kilas balik) shares the same way: `drawRecap` paints a week, month or year.
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart' show DateFormat;

import '../app/app.dart';
import '../app/native.dart';
import '../app/wrap.dart' show Recap;
import '../data/reward_data.dart' show rwById;
import '../i18n/l10.dart';
import 'flat.dart';
import 'glass.dart';
import 'huhu_cub.dart' show paintHuhu;
import 'kit.dart' show GoBtn;
import 'sheet.dart';
import 'theme.dart';

const _white = Color(0xFFFFFFFF);

/// a 1080 × 1350 page being painted in one theme: scenery on top, the ground from [y] down
class _Card {
  static const w = 1080.0, h = 1350.0;
  final Pal p;
  final rec = ui.PictureRecorder();
  late final Canvas g = Canvas(rec, const Rect.fromLTWH(0, 0, w, h));
  _Card(this.p);

  FlatPal get f => p.flat;
  Color get ground => f.ground;

  void scenery(double y, {required Offset sun, required double r, bool ring = true}) {
    g.drawRect(
      const Rect.fromLTWH(0, 0, w, h),
      Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, y), [f.sky0, f.sky1, f.sky2, f.sky3], const [0, .4, .75, 1]),
    );
    if (ring) g.drawCircle(sun, r * 1.12, Paint()..color = f.ball.withValues(alpha: .28));
    g.drawCircle(sun, r, Paint()..color = f.ball);
    g
      ..save()
      ..scale(3)
      ..drawPath(ridge(y / 3 - 14, const [(40, 62, 66), (190, 40, 56), (322, 78, 70)], base: h / 3), Paint()..color = f.hill1)
      ..drawPath(ridge(y / 3 + 6, const [(-6, 40, 64), (118, 38, 58), (250, 48, 76), (372, 36, 44)], base: h / 3), Paint()..color = f.hill2)
      ..drawPath(groundWave(y / 3, w / 3, h / 3), Paint()..color = ground)
      ..restore();
  }

  TextPainter _tp(String s, TextStyle st, [double? max]) =>
      TextPainter(text: TextSpan(text: s, style: st), textDirection: TextDirection.ltr, maxLines: max == null ? 1 : 2)..layout(maxWidth: max ?? double.infinity);

  static TextStyle tx(double size, FontWeight wt, Color c) => F.s(size, raw: true, w: wt, c: c, h: 1.12, ls: size > 40 ? -size * .012 : 0);

  /// one line with its baseline at [y], smaller when it is wider than [max]; [align] -1 left, 0 centre, 1 right
  double text(String s, double size, FontWeight wt, Color c, double x, double y, {int align = -1, double max = w}) {
    var z = size;
    var q = _tp(s, tx(z, wt, c));
    while (q.width > max && (z -= 2) > 20) {
      q.dispose();
      q = _tp(s, tx(z, wt, c));
    }
    final w0 = q.width;
    q.paint(g, Offset(align < 0 ? x : (align == 0 ? x - w0 / 2 : x - w0), y - q.computeDistanceToActualBaseline(TextBaseline.alphabetic)));
    q.dispose();
    return w0;
  }

  /// up to two lines from [y] down; returns where they end
  double para(String s, double size, FontWeight wt, Color c, double x, double y, double max) {
    var z = size;
    var q = _tp(s, tx(z, wt, c), max);
    while (q.didExceedMaxLines && (z -= 2) > 24) {
      q.dispose();
      q = _tp(s, tx(z, wt, c), max);
    }
    q.paint(g, Offset(x, y));
    final e = y + q.height;
    q.dispose();
    return e;
  }

  void bar(double x, double y, double width, double v, {double? cut}) {
    RRect rr(double a) => RRect.fromRectAndRadius(Rect.fromLTWH(x, y, a, 16), const Radius.circular(8));
    g.drawRRect(rr(width), Paint()..color = _white.withValues(alpha: .28));
    if (v > 0) g.drawRRect(rr(math.max(16, width * v.clamp(0, 1))), Paint()..color = cream);
    if (cut != null) g.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x + width * cut - 3, y - 12, 6, 40), const Radius.circular(3)), Paint()..color = _white);
  }

  /// the realm's seal in cream, askew as on the pages
  void seal(String han, double x, double y, double s) {
    g
      ..save()
      ..translate(x, y)
      ..rotate(-.07);
    g.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: s, height: s * 1.12), Radius.circular(s * .2)), Paint()..color = cream);
    final cs = han.characters.toList();
    final z = s * (cs.length > 1 ? .43 : .6);
    for (final (i, c) in cs.indexed) {
      final q = _tp(c, F.s(z, raw: true, family: F.brush, c: ground, h: 1));
      q.paint(g, Offset(-q.width / 2, (i - cs.length / 2) * z * 1.06));
      q.dispose();
    }
    g.restore();
  }

  void check(Offset at, double r, Color c) => g.drawPath(
    Path()..addPolygon([at + Offset(-r * .42, .02 * r), at + Offset(-r * .1, r * .32), at + Offset(r * .44, -r * .32)], false),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * .2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = c,
  );

  Future<Uint8List> png() async {
    final pic = rec.endRecording();
    ui.Image? img;
    try {
      img = await pic.toImage(w.toInt(), h.toInt());
      final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
      if (bytes == null) return Uint8List(0);
      return bytes.buffer.asUint8List();
    } finally {
      img?.dispose();
      pic.dispose();
    }
  }
}

/// paints the card; returns PNG bytes
Future<Uint8List> drawCard() async {
  final t = app.t;
  final lm = app.lm;
  final r = lm.realm();
  final ri = r.clamp(0, app.rn.length - 1);
  final rm = r.clamp(0, t.realmM.length - 1);
  final lv = r < 1 ? lm.baseLevel() : lm.realmLevel(r);
  final st = lm.stage(r < 1 ? lv : r);
  final s = lm.soul();
  final k = lm.streak();
  final c = _Card(Pal.byKey(themeJade(app.theme) ? 'giok' : 'light'));
  const x = 76.0, wide = _Card.w - x * 2;
  c.scenery(800, sun: const Offset(540, 500), r: 270);
  paintHuhu(c.g, 540, 806, 500);
  // (his feet stand behind the ground's edge)
  c.g
    ..save()
    ..scale(3)
    ..drawPath(groundWave(800 / 3, _Card.w / 3, _Card.h / 3), Paint()..color = c.ground)
    ..restore();
  c.text('Huhu Chinese', 36, FontWeight.w700, c.p.fg, x, 104);
  c.text(DateFormat.yMMMd(app.intlLoc).format(lm.dayDate(lm.today())), 32, FontWeight.w500, c.p.fg, _Card.w - x, 104, align: 1);

  c.text(L10.text(t.realmM[rm]), 82, FontWeight.w700, _white, x, 940, max: wide);
  final sub = r < 1 ? t.notTested : [if (app.realmHSK(r).isNotEmpty) app.realmHSK(r), if (st != null) L10.text(t.stageM[st.i.clamp(0, t.stageM.length - 1)]).toLowerCase()].join(', ');
  c.text(sub, 38, FontWeight.w500, _white, x, 998, max: wide);
  if (r > 0) c.bar(x, 1042, wide, app.realmPct(r) / 100, cut: lm.isFinal(r) ? null : .8);
  final nums = [
    (app.fmt(k.days), app.flat.cardDays),
    (st != null ? app.fmt(st.solid) : '–', app.flat.cardSolid),
    (app.fmt(s['words'] as num), app.flat.cardWords),
  ];
  for (final (i, (n, l)) in nums.indexed) {
    c.text(n, 68, FontWeight.w700, _white, x + i * 258, 1178, max: 240);
    c.text(l, 32, FontWeight.w500, _white, x + i * 258, 1226, max: 240);
  }
  c.seal(app.rn[ri], _Card.w - x - 78, 1180, 148);
  return c.png();
}

void openShareSheet(BuildContext context) {
  final t = app.t;
  final r = app.lm.realm();
  final ri = r.clamp(0, app.rn.length - 1);
  final rm = r.clamp(0, t.realmM.length - 1);
  openPngShare(
    context,
    title: t.shareT,
    png: drawCard(),
    text: t.shareTxt(app.rn[ri], L10.text(t.realmM[rm]), app.realmHSK(r)),
    label: '${app.rn[ri]} ${app.rpy[r.clamp(0, app.rpy.length - 1)]} · ${L10.text(t.realmM[rm])}',
  );
}

/// the preview sheet for a picture made on the phone, and its Share button
void openPngShare(
  BuildContext context, {
  required String title,
  required Future<Uint8List> png,
  required String text,
  required String label,
}) {
  openSheet(context, name: 'share', (c) {
    final p = Th.pal(c);
    final t = app.t;
    return SheetBody(
      title: title,
      children: [
        FutureBuilder<Uint8List>(
          future: png,
          builder: (c, snap) => AspectRatio(
            aspectRatio: 1080 / 1350,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: snap.hasData
                  ? Image.memory(snap.data!, fit: BoxFit.contain, semanticLabel: label)
                  : ColoredBox(color: p.sky.ground, child: const Center(child: CircularProgressIndicator(color: cream))),
            ),
          ),
        ),
        const SizedBox(height: 14),
        GoBtn(
          label: t.shareGo,
          wide: true,
          onTap: () async {
            final bytes = await png;
            final ok = await Native.I.shareImage(bytes, text);
            if (!ok) app.toast(t.shareFail);
          },
        ),
        Padding(padding: const EdgeInsets.only(top: 10), child: Text(t.shareNote, style: F.s(14, c: p.soft, h: 1.45))),
      ],
    );
  });
}

/// the look back as a picture (Josh, Dec 2026): the period on the night sky, how many days were studied, the week's days
/// or the weeks and months as bars, what grew, what was earned
Future<Uint8List> drawRecap(Recap w, String period) async {
  final lm = app.lm;
  final d = app.dna, f = app.flat;
  final c = _Card(Pal.byKey(themeJade(app.theme) ? 'giokm' : 'dark'));
  const x = 76.0, wide = _Card.w - x * 2;
  int v(String k) => (w.now[k] as num? ?? 0).toInt();
  c.scenery(440, sun: const Offset(880, 210), r: 92, ring: false);
  c.text('Huhu Chinese', 36, FontWeight.w600, c.p.fg, x, 112);
  c.text(period, 72, FontWeight.w700, c.p.fg, x, 196, max: 680);

  final span = w.to - w.from + 1;
  var y = c.para(w.kind == 'week' && v('d') >= span ? d.everyDay : d.daysOf(v('d'), span), 74, FontWeight.w700, _white, x, 520, wide) + 46;
  if (w.parts.isNotEmpty) {
    // the weeks of a month or the months of a year
    final vals = [for (final p in w.parts) (p['d'] as num? ?? 0).toDouble()];
    final hi = vals.fold<double>(1, math.max);
    final bw = wide / vals.length;
    for (final (i, a) in vals.indexed) {
      final hh = math.max(16.0, 170 * a / hi);
      c.g.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x + i * bw + bw * .08, y + 170 - hh, bw * .84, hh), Radius.circular(math.min(24, hh / 2))),
        Paint()..color = a > 0 ? cream : _white.withValues(alpha: .25),
      );
      // how many days, at the foot of its bar
      if (a > 0 && hh > 60) c.text('${a.round()}', 36, FontWeight.w700, c.ground, x + (i + .5) * bw, y + 154, align: 0, max: bw * .8);
    }
    y += 170;
  } else if (w.kind == 'week') {
    // the week's seven days, a tick on each one practised
    final on = <int>{...lm.days0.where((d) => d >= w.from && d <= w.to)};
    for (final list in [lm.logR, lm.logA]) {
      for (final e in list) {
        final d = lm.dayOf(e.t);
        if (d >= w.from && d <= w.to && e.f & 16 == 0) on.add(d);
      }
    }
    const s = 112.0;
    for (var i = 0; i < 7; i++) {
      final at = Offset(x + s / 2 + i * (wide - s) / 6, y + s / 2);
      final hit = on.contains(w.from + i);
      c.g.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: at, width: s, height: s), const Radius.circular(32)),
        Paint()..color = hit ? cream : _white.withValues(alpha: .2),
      );
      if (hit) c.check(at, 46, c.ground);
      c.text(DateFormat.E(app.intlLoc).format(lm.dayDate(w.from + i)), 32, FontWeight.w500, _white, at.dx, y + s + 48, align: 0, max: 130);
    }
    y += s + 48;
  }

  // three numbers: the words that became strong, how many answers were right, the best simulation or the new words
  final sims = [
    for (final x in (w.now['sim'] as List?) ?? const [])
      if (x is List && x.length > 1 && x[1] is num) (x[1] as num).toInt(),
  ];
  final nums = [
    (app.fmt(v('so')), f.becameStrong),
    if (v('a') > 0) ('${(v('ok') / v('a') * 100).round()}%', f.answersRight),
    sims.isNotEmpty ? ('${sims.reduce(math.max)}%', f.bestSim) : (app.fmt(v('nw')), f.newWords),
  ];
  for (final (i, (n, l)) in nums.indexed) {
    c.text(n, 76, FontWeight.w700, _white, x + i * wide / 3, y + 120, max: wide / 3 - 20);
    c.text(l, 32, FontWeight.w500, _white, x + i * wide / 3, y + 168, max: wide / 3 - 20);
  }
  y += 168;

  // what was earned (up to five pictures)
  final got = [
    for (final x in (w.now['rw'] as List?) ?? const [])
      if (rwById.containsKey('$x')) '$x',
  ].take(5).toList();
  final room = _Card.h - y - 80;
  if (got.isNotEmpty && room > 110) {
    final s = math.min(170.0, room);
    for (final (i, id) in got.indexed) {
      try {
        final data = await rootBundle.load('assets/badges/$id.webp');
        final codec = await ui.instantiateImageCodec(data.buffer.asUint8List(), targetWidth: 288, targetHeight: 288);
        final img = (await codec.getNextFrame()).image;
        codec.dispose();
        c.g.drawImageRect(img, const Rect.fromLTWH(0, 0, 288, 288), Rect.fromLTWH(x + i * (s + 18), _Card.h - 56 - s, s, s), Paint()..filterQuality = FilterQuality.medium);
        img.dispose();
      } catch (_) {}
    }
  } else if (room > 130) {
    c.seal(app.rn[lm.realm()], _Card.w - x - 62, _Card.h - 56 - 66, 116);
  }
  return c.png();
}
