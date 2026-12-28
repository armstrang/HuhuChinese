/// The land that carries the pages (Josh, 28 Dec 2026: the way HSK turns into BCT, everywhere, only quicker). One wave of
/// two flat colours, the near hill and the world's ground, runs along the edge of whatever arrives:
/// - between the tab screens it stands on the edge between them, bends towards the finger that pulls it and lies flat
///   when a page is in place;
/// - the Soul Sea opens as a round shore out of its seal and drains back into it;
/// - a page without a button behind it comes up like the ground does, a page held by its left edge leaves behind it.
/// Shapes only: every function gives plain paths for [MoveLook], drawn over pictures of the screens.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'motion.dart';
import 'theme.dart';

/// a path filled with one colour, under the page's picture
typedef LandBand = (Path, Color);

/// how wide the two bands are at the middle of a move (dp); at both ends of it they are gone
const _hillW = 15.0, _groundW = 13.0;

/// how deep the wave is at the middle of a move, and how far the finger bends it
const _amp = 19.0, _bend = 28.0;

/// 0 at both ends of a move, 1 in the middle
double landSwell(double k) => math.sin(math.pi * k.clamp(0.0, 1.0));

/// the two colours, the outer one first
(Color, Color) landInks(Pal p, bool bct) => (bct ? p.flat.city2 : p.flat.hill2, p.groundOf(bct));

// the wave along an edge, [t] 0..1; [ph] sets one band's wave apart from the next
double _wave(double t, double ph) => .8 * math.sin(4.6 * t + .9 + ph) + .2 * math.sin(9.4 * t + 2.2 + ph * 1.6);

const _n = 16;

/// a smooth line through points, from where the path stands
void _through(Path p, List<Offset> at) {
  for (var i = 0; i < at.length - 1; i++) {
    final mid = Offset.lerp(at[i], at[i + 1], .5)!;
    p.quadraticBezierTo(at[i].dx, at[i].dy, mid.dx, mid.dy);
  }
  p.lineTo(at.last.dx, at.last.dy);
}

/// the side of an upright edge at [x]: everything to its [right], or to its left. [pull] (dp, signed) bends the edge
/// where the finger holds it, at [at] (0..1 of the height)
Path landSide(Size s, double x, {required bool right, double amp = 0, double ph = 0, double pull = 0, double at = .5}) {
  final pts = [
    for (var i = 0; i <= _n; i++)
      () {
        final t = i / _n, d = (t - at) / .2;
        return Offset(x + amp * _wave(t, ph) + pull * math.exp(-d * d), s.height * t);
      }(),
  ];
  final far = right ? s.width + 2 : -2.0;
  final p = Path()
    ..moveTo(far, 0)
    ..lineTo(pts.first.dx, 0);
  _through(p, pts);
  return p
    ..lineTo(far, s.height)
    ..close();
}

/// everything under a level edge at [y]
Path landUnder(Size s, double y, {double amp = 0, double ph = 0}) {
  final pts = [for (var i = 0; i <= _n; i++) Offset(s.width * i / _n, y + amp * _wave(i / _n, ph + .8))];
  final foot = math.max(s.height, y) + 40;
  final p = Path()
    ..moveTo(-2, foot)
    ..lineTo(-2, pts.first.dy)
    ..lineTo(0, pts.first.dy);
  _through(p, pts);
  return p
    ..lineTo(s.width + 2, pts.last.dy)
    ..lineTo(s.width + 2, foot)
    ..close();
}

/// the edge between two tab screens. [x] is where it stands; [right]: the clipped page lies to its right. The bands lie
/// on the other side of the clip
(Path, List<LandBand>) landBetween(
  Size s,
  double x,
  (Color, Color) inks, {
  required bool right,
  required double swell,
  double pull = 0,
  double at = .5,
}) {
  final out = right ? -1.0 : 1.0;
  Path side(double off, double ph) =>
      landSide(s, x + out * off * swell, right: right, amp: _amp * swell, ph: ph, pull: pull * _bend * swell, at: at);
  return (side(0, 0), [if (swell > .01) ...[(side(_groundW + _hillW, .9), inks.$1), (side(_groundW, .4), inks.$2)]]);
}

/// a page coming up (or going down): the clip under its top edge at [y], the bands over it
(Path, List<LandBand>) landRise(Size s, double y, (Color, Color) inks, {required double swell}) => (
  landUnder(s, y, amp: _amp * .8 * swell),
  [
    if (swell > .01) ...[
      (landUnder(s, y - (_groundW + _hillW) * 1.3 * swell, amp: _amp * swell, ph: .9), inks.$1),
      (landUnder(s, y - _groundW * 1.3 * swell, amp: _amp * .9 * swell, ph: .4), inks.$2),
    ],
  ],
);

/// a round shore around [c], [r] wide
(Path, List<LandBand>) landRound(Offset c, double r, (Color, Color) inks, {required double swell}) {
  Path ring(double r) => Path()..addOval(Rect.fromCircle(center: c, radius: math.max(0, r)));
  return (
    ring(r),
    [if (swell > .01) ...[(ring(r + (_groundW + _hillW) * 1.5 * swell), inks.$1), (ring(r + _groundW * 1.5 * swell), inks.$2)]],
  );
}

/// the way from [c] to the farthest corner of the screen
double landReach(Offset c, Size s) => [
  Offset.zero,
  Offset(s.width, 0),
  Offset(0, s.height),
  Offset(s.width, s.height),
].map((o) => (o - c).distance).reduce(math.max) + 1;

/// a page growing out of a button (or shrinking into it): its box at [k]. It opens sideways first and then downward, like
/// paper unrolled, so its corners travel on a curve
Rect growRect(Rect from, Rect full, double k) {
  final x = 1 - math.pow(1 - k, 1.5).toDouble(), y = k;
  return Rect.fromLTRB(lerpD(from.left, full.left, x), lerpD(from.top, full.top, y), lerpD(from.right, full.right, x), lerpD(from.bottom, full.bottom, y));
}
