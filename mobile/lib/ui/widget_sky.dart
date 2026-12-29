/// The home-screen widgets stand on the app's own scenery. RemoteViews cannot run the painter, so the app paints it for
/// each time of day (pagi, sore, malam) and saves PNGs in its files folder: `widget_sky_pagi.png` … for the wide realm
/// widget, `widget_sun_pagi.png` … for the square ones (what they say stands on the sun). XueciWidget.kt picks one by the
/// hour. They are painted again only when [skyArtVersion] changes (kept in `note['wsky']`), each far under 1 MB.
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../app/app.dart';
import '../app/native.dart';
import 'flat.dart';
import 'theme.dart';

/// bump when the painting changes, so the widgets get the new one
const skyArtVersion = 3;

/// the wide widget's picture: 4×2 cells ≈ 2.2 : 1, as wide as the widget shows it (`SKY_W` in XueciWidget.kt; small
/// enough to pass to the launcher), so nothing is loaded larger than it is drawn; the square one 360 × 360
const _w = 640.0, _h = 292.0, _s = 360.0;

/// paints one picture into a PNG; [sun] = the square one with the sun in its middle
Future<List<int>?> paintWidgetSky(String theme, {bool sun = false}) async {
  final f = Pal.byKey(theme).flat;
  final w = sun ? _s : _w, h = sun ? _s : _h;
  final rec = ui.PictureRecorder();
  final c = Canvas(rec, Rect.fromLTWH(0, 0, w, h));
  final y = h * (sun ? .74 : .55); // where the ground begins
  c.drawRect(
    Rect.fromLTWH(0, 0, w, h),
    Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, y), [f.sky0, f.sky1, f.sky2, f.sky3], const [0, .4, .75, 1]),
  );
  final at = sun ? Offset(w / 2, h * .4) : Offset(w * .84, h * .28), r = sun ? h * .29 : h * .15;
  if (sun) c.drawCircle(at, r * 1.12, Paint()..color = f.ball.withValues(alpha: .28));
  c.drawCircle(at, r, Paint()..color = f.ball);
  // the scenery is drawn 360 wide
  final k = w / 360, b = h / k, g = y / k;
  c
    ..save()
    ..scale(k)
    ..drawPath(ridge(g - 4, const [(40, 30, 60), (190, 22, 50), (322, 36, 62)], base: b + 4), Paint()..color = f.hill1)
    ..drawPath(ridge(g + 5, const [(-6, 22, 60), (118, 22, 52), (250, 26, 70), (372, 20, 40)], base: b + 4), Paint()..color = f.hill2)
    ..drawPath(groundWave(g, 360, b + 4), Paint()..color = f.ground)
    ..restore();
  final pic = rec.endRecording();
  ui.Image? img;
  try {
    img = await pic.toImage(w.toInt(), h.toInt());
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    return data?.buffer.asUint8List();
  } finally {
    img?.dispose();
    pic.dispose();
  }
}

/// writes the pictures when the painting is new to this phone (Android only)
Future<void> writeWidgetSkies() async {
  if (!Native.I.isAndroid || app.note['wsky'] == skyArtVersion) return;
  try {
    final dir = await Native.I.filesDir();
    if (dir == null) return;
    for (final (name, theme) in const [('pagi', 'light'), ('sore', 'sore'), ('malam', 'dark')]) {
      for (final sun in const [false, true]) {
        final png = await paintWidgetSky(theme, sun: sun);
        if (png == null) return;
        await File('$dir/widget_${sun ? 'sun' : 'sky'}_$name.png').writeAsBytes(png, flush: true);
      }
    }
    app.note['wsky'] = skyArtVersion;
    app.saveNote();
    Native.I.refreshWidgets();
  } catch (_) {}
}
