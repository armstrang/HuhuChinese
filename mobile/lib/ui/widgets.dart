/// Small shared pieces: buttons, chips, hanzi in tone colours, text with <b>, the grade badge.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../data/pinyin.dart';
import '../data/words.dart';
import '../i18n/l10.dart';
import 'glass.dart';
import 'splash.dart' show splashPlaying;
import 'theme.dart';

final _pyAposRe = RegExp(r'^[aeoāáǎàēéěèōóǒò]');

/// text with `<b>` from the interface texts
class Rich extends StatelessWidget {
  final String text;
  final TextStyle style;
  final TextAlign align;
  final int? maxLines;
  final Color? boldColor;
  const Rich(this.text, {super.key, required this.style, this.align = TextAlign.start, this.maxLines, this.boldColor});
  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      style: style,
      children: richSpans(text, bold: TextStyle(fontWeight: FontWeight.w800, color: boldColor)),
    ),
    textAlign: align,
    maxLines: maxLines,
    overflow: maxLines != null ? TextOverflow.ellipsis : null,
    semanticsLabel: plainText(text),
  );
}

/// the hanzi of a word, each character in its tone's colour (when the pinyin has one syllable per character)
class Hz extends StatelessWidget {
  final Word d;
  final double size;
  final FontWeight weight;
  final String family;
  final bool tones;
  const Hz(this.d, {super.key, this.size = 28, this.weight = FontWeight.w700, this.family = F.zh, this.tones = true});
  @override
  Widget build(BuildContext context) {
    final p = Th.themePal(context);
    final ch = d.h.runes.map(String.fromCharCode).toList();
    final style = F.s(size, w: weight, family: family, h: 1.15, c: p.fg);
    if (!tones || ch.length != d.s.length) return Text(d.h, style: style, locale: const Locale('zh', 'CN'));
    return Text.rich(
      TextSpan(
        children: [
          for (var i = 0; i < ch.length; i++)
            TextSpan(text: ch[i], style: style.copyWith(color: p.t(tone(d.s[i])))),
        ],
      ),
      locale: const Locale('zh', 'CN'),
      semanticsLabel: d.h,
    );
  }
}

/// pinyin of a word, syllables in tone colours
class Py extends StatelessWidget {
  final Word d;
  final double size;
  final FontWeight weight;
  const Py(this.d, {super.key, this.size = 15, this.weight = FontWeight.w600});
  @override
  Widget build(BuildContext context) {
    final p = Th.themePal(context);
    final st = F.s(size, w: weight, c: p.fg);
    return Text.rich(
      TextSpan(
        children: [
          for (var i = 0; i < d.s.length; i++) ...[
            if (i > 0 && _pyAposRe.hasMatch(d.s[i])) TextSpan(text: "'", style: st),
            TextSpan(text: d.s[i], style: st.copyWith(color: p.t(tone(d.s[i])))),
          ],
        ],
      ),
      semanticsLabel: d.p,
    );
  }
}

/// whether [text] fits in one line of [maxW] at the phone's text size (to show a shorter form, never a cut-off word)
bool textFits(BuildContext context, String text, TextStyle style, double maxW) => textWidth(context, text, style) <= maxW;

/// a style as a `Text` here will really draw it: what it leaves open (the space between letters) comes from around it
TextStyle asDrawn(BuildContext context, TextStyle style) => DefaultTextStyle.of(context).style.merge(style);

/// how wide [text] is in one line at the phone's text size
double textWidth(BuildContext context, String text, TextStyle style) {
  final tp = TextPainter(
    text: TextSpan(text: text, style: asDrawn(context, style)),
    maxLines: 1,
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  final w = tp.width;
  tp.dispose();
  return w;
}

/// how tall some texts stand under each other in [w] at the phone's text size ([each] = what stands round each of them,
/// [more] = what else stands there)
double textsTall(BuildContext context, TextStyle style, List<String> texts, double w, {double each = 0, double more = 0}) {
  var h = more;
  for (final x in texts) {
    final tp = TextPainter(
      text: TextSpan(text: x, style: asDrawn(context, style)),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: w);
    h += tp.height + each;
    tp.dispose();
  }
  return h;
}

/// a gap (＿＿) is one: at the end of a line it goes to the next one whole, or it would read as two gaps
String wholeGap(String s) => s.contains('＿＿') ? s.replaceAll(RegExp('＿(?=＿)'), '＿\u2060') : s;

/// the same as spans: the joiner has no letter spacing of its own, so the line stands as it did without it
const gapSpans = [TextSpan(text: '＿'), TextSpan(text: '\u2060', style: TextStyle(letterSpacing: 0)), TextSpan(text: '＿')];

/// a text that is one word gets smaller before it breaks in two (large text in a narrow box); more words wrap as always,
/// or with [each] get smaller together when one of them is too long for the box
class OneWord extends StatelessWidget {
  final String text;
  final TextStyle style;
  final TextAlign? textAlign;
  final bool each;
  const OneWord(this.text, {super.key, required this.style, this.textAlign, this.each = false});
  @override
  Widget build(BuildContext context) {
    final t = Text(text, style: style, textAlign: textAlign);
    if (each && text.trim().contains(' ') && !_thai.hasMatch(text)) {
      return LayoutBuilder(
        builder: (context, box) => wordsFit(context, text, style, box.maxWidth)
            ? t
            : Text(
                text,
                style: style,
                textAlign: textAlign,
                textScaler: TextScaler.linear(wholeScale(context, text, style, box.maxWidth, lines: 8, most: MediaQuery.textScalerOf(context).scale(1))),
              ),
      );
    }
    // (the number of a pair behind it, "colleague  2", counts with it)
    return text.trim().replaceFirst(RegExp(r'\s+\d+$'), '').contains(RegExp(r'\s')) || _thai.hasMatch(text)
        ? t
        : FittedBox(fit: BoxFit.scaleDown, alignment: textAlign == TextAlign.center ? Alignment.center : AlignmentDirectional.centerStart, child: t);
  }
}

final _thai = RegExp('[\u0E00-\u0E7F]');

/// true when no word of [text] is wider than [w]: none would be broken in two
bool wordsFit(BuildContext context, String text, TextStyle style, double w) =>
    text.split(RegExp(r'\s+')).every((x) => textFits(context, x, style, w));

/// the text size (at most [most], and a little less when it has to be) at which [text] stands whole in [lines] lines of
/// [w]: no word broken in two, nothing cut
double wholeScale(BuildContext context, String text, TextStyle style, double w, {required int lines, required double most}) {
  final st = asDrawn(context, style);
  final word = text.split(RegExp(r'\s+')).reduce((a, b) => a.length >= b.length ? a : b);
  for (var k = most; k > .86; k -= .06) {
    final one = TextPainter(text: TextSpan(text: word, style: st), maxLines: 1, textDirection: TextDirection.ltr, textScaler: TextScaler.linear(k))..layout();
    final all = TextPainter(text: TextSpan(text: text, style: st), maxLines: lines, textDirection: TextDirection.ltr, textScaler: TextScaler.linear(k))..layout(maxWidth: w);
    final ok = one.width <= w && !all.didExceedMaxLines;
    one.dispose();
    all.dispose();
    if (ok) return k;
  }
  return .86;
}

/// the face of a button: its colour comes and goes softly as it can be pressed or has to wait (no fading of the whole
/// button: faded words could not be read)
class BtnFace extends StatelessWidget {
  final bool on;
  final Color bg, fg;
  final double? width, height;
  final EdgeInsets padding;
  final Widget child;
  const BtnFace({super.key, required this.on, required this.bg, required this.fg, this.width, this.height, required this.padding, required this.child});
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final d = motion(context, MD.base);
    return AnimatedContainer(
      duration: d,
      curve: MD.enter,
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(color: on ? bg : p.waitBg, borderRadius: BorderRadius.circular(999)),
      child: AnimatedDefaultTextStyle(
        duration: d,
        curve: MD.enter,
        style: DefaultTextStyle.of(context).style.copyWith(color: on ? fg : p.waitFg),
        child: child,
      ),
    );
  }
}

/// foundation quality badge (道基): 下品 中品 上品 完美
class GradeBadge extends StatelessWidget {
  final int g;
  final bool small;
  const GradeBadge(this.g, {super.key, this.small = true});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final gc = switch (g) {
      2 => p.l(3),
      3 => p.l(5),
      4 => p.gold,
      _ => p.mute,
    };
    final name = LMNames.grades[g];
    return Container(
      padding: small ? const EdgeInsets.symmetric(horizontal: 8, vertical: 1) : const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      decoration: BoxDecoration(
        color: gc.withValues(alpha: .10),
        border: Border.all(color: gc, width: small ? 1 : 1.5),
        borderRadius: BorderRadius.circular(small ? 999 : 16),
        // (a flat ring round the best grade)
        boxShadow: g == 4 ? [BoxShadow(color: p.gold.withValues(alpha: .18), spreadRadius: 3)] : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(name, style: F.s(small ? 13 : 24, w: FontWeight.w900, family: F.hz, c: gc, ls: small ? 0 : 1)),
          if (!small) Text(L10.text(app.t.gradeM[g]), style: F.s(11.5, c: p.soft)),
        ],
      ),
    );
  }
}

class LMNames {
  static const grades = ['', '下品', '中品', '上品', '完美'];
}

/// a progress bar of segments (mastery bands)
class StackBar extends StatelessWidget {
  final List<(double, Color)> parts; // share 0–1, colour
  final double height;
  final double gap;
  final Color? track;
  const StackBar(this.parts, {super.key, this.height = 8, this.gap = 2, this.track});
  @override
  Widget build(BuildContext context) {
    final p = Th.themePal(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: Container(
        height: height,
        color: track ?? p.fgA(.09),
        // wait until splash finishes so the bar visibly sweeps in on cold start
        child: ValueListenableBuilder<bool>(
          valueListenable: splashPlaying,
          builder: (c, playing, _) => TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: playing ? 0.0 : 1.0),
            duration: playing ? Duration.zero : motion(c, MD.slow),
            curve: Curves.easeOutCubic,
            builder: (c, k, _) => LayoutBuilder(
              builder: (c, bc) => Row(
                children: [
                  for (final (s, col) in parts)
                    if (s > 0)
                      Container(
                        width: (bc.maxWidth * s * k - gap).clamp(0, bc.maxWidth),
                        margin: EdgeInsets.only(right: gap),
                        color: col,
                      ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// a small tile of inner glass (numbers, notes), with a margin like a Container
class Tile extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? margin, padding;
  final double radius;
  final Color? color;
  const Tile({super.key, required this.child, this.margin, this.padding, this.radius = 14, this.color});
  @override
  Widget build(BuildContext context) => Padding(
    padding: margin ?? EdgeInsets.zero,
    child: Glass(inner: true, solid: true, radius: radius, padding: padding, color: color, child: child),
  );
}

/// Smoothly rolls an integer counter toward [value] while respecting OS reduced-motion preferences.
class RollNum extends StatelessWidget {
  final int value;
  final TextStyle style;
  final String Function(int)? format;
  final TextAlign align;
  const RollNum(this.value, {super.key, required this.style, this.format, this.align = TextAlign.start});
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: value.toDouble()),
    duration: motion(context, MD.slow),
    curve: Curves.easeOutCubic,
    builder: (_, v, _) {
      final n = v.round();
      return Text(format != null ? format!(n) : '$n', textAlign: align, style: style);
    },
  );
}

/// Calm, tactile flow-state combo indicator shown during active practice when consecutive right answers >= 2.
class ComboPill extends StatelessWidget {
  final int combo;
  const ComboPill(this.combo, {super.key});
  @override
  Widget build(BuildContext context) {
    if (combo < 2) return const SizedBox.shrink();
    final th = Th.themeOf(context);
    final p = th.p;
    final hot = combo >= 5;
    final tint = hot ? p.sYellow : th.acc;
    final fg = p.dark ? Color.lerp(tint, Colors.white, .52)! : Color.lerp(tint, Colors.black, .22)!;
    return TweenAnimationBuilder<double>(
      key: ValueKey(combo),
      tween: Tween(begin: .84, end: 1.0),
      duration: motion(context, MD.base),
      curve: Curves.easeOutBack,
      builder: (_, s, child) => Transform.scale(scale: s, child: child),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3.5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          color: tint.withValues(alpha: p.dark ? .22 : .14),
          border: Border.all(color: tint.withValues(alpha: p.dark ? .55 : .36), width: 1.1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(shape: BoxShape.circle, color: fg),
            ),
            const SizedBox(width: 5),
            Text(
              app.t.comboN(combo),
              style: F.s(12, w: FontWeight.w800, c: fg, feat: F.tab, h: 1.1),
            ),
          ],
        ),
      ),
    );
  }
}

/// Serene one-shot concentric jade/gold ring pulse behind a completed session headline (zero lightning, respects motion).
class CalmRing extends StatelessWidget {
  final Widget child;
  final Color? color;
  final bool active;
  const CalmRing({super.key, required this.child, this.color, this.active = true});
  @override
  Widget build(BuildContext context) {
    if (!active || (MediaQuery.maybeDisableAnimationsOf(context) ?? false)) return child;
    final th = Th.themeOf(context);
    final c = color ?? th.acc;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (_, t, ch) => Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          if (t < 0.99)
            IgnorePointer(
              child: CustomPaint(
                size: const Size(124, 72),
                painter: _CalmRingPainter(t: t, color: c),
              ),
            ),
          ch!,
        ],
      ),
      child: child,
    );
  }
}

class _CalmRingPainter extends CustomPainter {
  final double t;
  final Color color;
  const _CalmRingPainter({required this.t, required this.color});
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = math.min(size.width, size.height) * 0.72;
    for (var i = 0; i < 2; i++) {
      final k = ((t - i * 0.18) / 0.82).clamp(0.0, 1.0);
      if (k <= 0 || k >= 1) continue;
      final r = 18.0 + maxR * k;
      final alpha = (1.0 - k) * (1.0 - k) * (i == 0 ? 0.34 : 0.22);
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0 - k * 1.1
          ..color = color.withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CalmRingPainter old) => old.t != t || old.color != color;
}

final _closing = RegExp(r'^[，。！？；：、”’）》】…,.!?;:)]');
final _opening = RegExp(r'[“‘（《【(]$');

/// the words a sentence was cut into, each with the marks that belong to it ("不好意思，"): one text, so that a word too
/// wide for its line breaks inside and still keeps its comma off the next line's start
List<(String, T?)> withMarks<T extends Object>(List<(String, T?)> cuts) {
  final out = <(String, T?)>[];
  for (final (s, w) in cuts) {
    if (out.isNotEmpty && (_closing.hasMatch(s) || _opening.hasMatch(out.last.$1) || (s.startsWith('＿') && out.last.$1.endsWith('＿')))) {
      final (a, b) = out.removeLast();
      out.add((a + s, b ?? w));
    } else {
      out.add((s, w));
    }
  }
  return out;
}

/// the pieces of a Chinese sentence for a [Wrap]: as in print, a closing mark never starts a line and an opening one
/// never ends it (each stays with its neighbour)
List<Widget> gluePieces(List<(String, Widget)> pieces) {
  final groups = <List<(String, Widget)>>[];
  for (final x in pieces) {
    final stay = groups.isNotEmpty && (_closing.hasMatch(x.$1) || _opening.hasMatch(groups.last.last.$1));
    stay ? groups.last.add(x) : groups.add([x]);
  }
  return [
    for (final g in groups) g.length == 1 ? g.first.$2 : Row(mainAxisSize: MainAxisSize.min, children: [for (final x in g) x.$2]),
  ];
}
