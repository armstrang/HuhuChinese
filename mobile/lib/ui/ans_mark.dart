/// What a judged answer is, the same in the quiz, the lesson, Sharp Ear and the papers (27 Dec 2026): "Right" and a round
/// tick, "Your pick" and a round cross; never the colour alone.
library;

import 'package:flutter/material.dart';

import '../app/app.dart';
import 'glass.dart';
import 'icons.dart';
import 'theme.dart';

class AnsMark extends StatelessWidget {
  final bool ok;

  /// its word beside it: only in a row, and not when the text is large ([AnsMark.roomFor])
  final bool word;
  final double size;

  /// an answer's own clock (0–1); without one the mark is there at once
  final Animation<double>? t;
  const AnsMark({super.key, required this.ok, this.word = false, this.size = 26, this.t});

  static bool roomFor(BuildContext c) => MediaQuery.textScalerOf(c).scale(1) <= 1.25;

  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final c = ok ? p.good : p.bad;
    Widget dot = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: c, shape: BoxShape.circle),
      child: Icon2(ok ? I.check : I.close, size: size * .54, color: p.cardC, width: 3.2),
    );
    if (t case final a?) {
      dot = AnimatedBuilder(
        animation: a,
        child: dot,
        builder: (_, child) => Transform.scale(scale: Curves.easeOutBack.transform((a.value / .35).clamp(0.0, 1.0)), child: child),
      );
    }
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (word) ...[
            Text(ok ? app.flat.rightS : app.flat.yourPick, maxLines: 1, style: F.s(14, w: FontWeight.w700, c: c)),
            const SizedBox(width: 8),
          ],
          dot,
        ],
      ),
    );
  }
}
