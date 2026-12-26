/// Home: which layout a screen gets (home14.dart draws it), and small pieces other screens share (the incense, the
/// tai ji of the cultivation days, the HSK lens).
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/first_steps.dart';
import 'glass.dart';
import 'home14.dart';
import 'home_first.dart';
import 'icons.dart';
import 'lens.dart';
import 'qi.dart';
import 'theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Th.of(context); // (follows the app: the small Home ends the moment Chapter 1 is done)
    if (FirstSteps.due || FirstSteps.small) return const FirstHome();
    // Chapter 1 is done: the whole Home comes, with a word about it
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (FirstSteps.takeOpened()) app.toast(app.first.opened, 6500);
    });
    final size = MediaQuery.sizeOf(context);
    // v14 tablets: the phone's Home in a centred column on the painting (Josh, 23 Dec 2026: the word mastery card beside
    // or under it is gone; the counts are in Statistics). A phone lying down gets the same pieces in two panes.
    final tablet = size.shortestSide >= 600 || (size.width >= 900 && size.height >= 540);
    return Home14(maxW: tablet ? 600 : double.infinity);
  }
}

/// the incense stick of the cultivation days: lit (with smoke) once today has some practice
class Incense extends StatelessWidget {
  final bool lit;
  final double size;
  const Incense({super.key, required this.lit, this.size = 32});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final body = _body(p);
    // smoke curls up from the lit stick
    return lit ? Stack(clipBehavior: Clip.none, children: [body, Positioned(left: 0, top: 0, child: QiSmoke(size: size))]) : body;
  }

  Widget _body(Pal p) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: lit ? null : p.fgA(.07),
        gradient: lit
            ? const LinearGradient(
                begin: Alignment(-.3, -1),
                end: Alignment(.3, 1),
                colors: [Color(0xfff2a15c), Color(0xffd9573a)],
              )
            : null,
        boxShadow: sh(
          lit
              ? const [BoxShadow(color: Color(0xffd9573a), offset: Offset(0, 6), blurRadius: 14, spreadRadius: -6)]
              : null,
        ),
      ),
      child: Center(
        child: SizedBox(
          width: size * .53,
          height: size * .6,
          child: Stack(
            children: [
              Positioned.fill(
                child: Icon2(I.incense, size: size * .6, color: lit ? Colors.white : p.mute),
              ),
              Positioned.fill(
                child: Opacity(
                  opacity: lit ? 1 : .35,
                  child: Icon2(I.smoke, size: size * .6, color: lit ? Colors.white : p.mute),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 太极 for the cultivation days: black and white once today has some practice, faint grey before
class TaiJi extends StatelessWidget {
  final bool lit;
  final double size;
  const TaiJi({super.key, required this.lit, this.size = 18});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    return CustomPaint(size: Size.square(size), painter: _TaiJiPainter(lit, p.dark, p.fgA(.28), p.fgA(.10)));
  }
}

class _TaiJiPainter extends CustomPainter {
  final bool lit, dark;
  final Color dim, faint;
  _TaiJiPainter(this.lit, this.dark, this.dim, this.faint);
  @override
  void paint(Canvas c, Size s) {
    final r = s.width / 2;
    final o = Offset(r, r);
    final yin = lit ? const Color(0xff15161b) : dim;
    final yang = lit ? Colors.white : faint;
    final edge = lit ? (dark ? Colors.white.withValues(alpha: .85) : const Color(0xff15161b)) : dim;
    c.drawCircle(o, r, Paint()..color = yang);
    // the dark half: the right half circle, swelling into the top small circle, carved by the bottom one
    final half = Path()..addArc(Rect.fromCircle(center: o, radius: r), -math.pi / 2, math.pi);
    final top = Path()..addOval(Rect.fromCircle(center: Offset(r, r / 2), radius: r / 2));
    final bot = Path()..addOval(Rect.fromCircle(center: Offset(r, r * 1.5), radius: r / 2));
    final shape = Path.combine(PathOperation.difference, Path.combine(PathOperation.union, half..close(), top), bot);
    c.drawPath(shape, Paint()..color = yin);
    c.drawCircle(Offset(r, r * .5), r * .16, Paint()..color = yang);
    c.drawCircle(Offset(r, r * 1.5), r * .16, Paint()..color = yin);
    c.drawCircle(o, r - .6, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..color = edge);
  }

  @override
  bool shouldRepaint(_TaiJiPainter o) => o.lit != lit || o.dark != dark || o.dim != dim;
}

/// the HSK picker (Home and Stats): six levels, or nine past the gate (then just the numbers)
class LevelLens extends StatelessWidget {
  final int level;
  final ValueChanged<int> onPick;
  final bool showPct;
  final bool compact;
  const LevelLens({super.key, required this.level, required this.onPick, this.showPct = true, this.compact = false});
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final lv = app.vocab.levels;
    final nine = lv.length > 6;
    final h = (compact ? 52.0 : 60.0) * th.fsd - (showPct ? 0 : 14);
    return Compact(
      child: LensRow(
        count: lv.length,
        selected: lv.indexOf(level),
        height: h,
        padding: const EdgeInsets.all(2),
        onSelect: (i) => onPick(lv[i]),
        lens: (c, sel, drag) => HskLens(lc: p.l(lv[sel])),
        item: (c, i, on) {
          final l = lv[i];
          final pc = app.pctTxt(app.summary(app.by(l)).p);
          final selectedText = p.dark ? Colors.white : p.fg;
          final selectedNumber = p.dark ? Color.lerp(p.l(l), Colors.white, .55)! : p.l(l);
          return Press(
            onTap: on ? null : () => onPick(l),
            scale: .95,
            label: 'HSK $l, ${t.memoWord} $pc',
            selected: on,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (!nine)
                  Text(
                    'HSK',
                    style: F.s(9.5, w: FontWeight.w700, c: on ? selectedText : p.soft, ls: .2, h: 1.1),
                  ),
                Text(
                  '$l',
                  style: F.s(nine ? 16 : 20, w: on ? FontWeight.w800 : FontWeight.w500, c: on ? selectedNumber : p.fg, h: 1.05),
                ),
                if (showPct)
                  Text(
                    pc,
                    style: F.s(10, w: FontWeight.w700, c: on ? selectedText : p.soft, feat: F.tab, h: 1.2),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
