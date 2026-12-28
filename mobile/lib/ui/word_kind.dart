/// The kinds of words in colour (Josh, 28 Dec 2026: verbs, adverbs, adjectives … each in a colour of their own, so a
/// sentence shows how it is built). Six groups, from content/grammar/classes.tsv; the pattern's own words stand on a marker,
/// so colour means one thing only. A colour never stands alone: opened word by word, each word says its kind.
library;

import 'package:flutter/material.dart';

import '../app/app.dart';
import 'glass.dart';
import 'theme.dart';

const wordKinds = ['n', 'v', 'a', 'd', 'm', 'f'];

/// the ink of a kind of word on the page's paper (every one ≥ 4.5 : 1 on the cards and on the marker)
Color kindInk(Pal p, String c) => switch (c) {
  'n' => p.dark ? const Color(0xFF93C0F7) : const Color(0xFF1B589E),
  'v' => p.dark ? const Color(0xFFFF9F92) : const Color(0xFFA8261C),
  'a' => p.dark ? const Color(0xFFF2C26B) : const Color(0xFF7F4B00),
  'd' => p.dark ? const Color(0xFFD8ADF3) : const Color(0xFF70348F),
  'm' => p.dark ? const Color(0xFF82D9BB) : const Color(0xFF00634D),
  _ => p.soft,
};

/// what each colour is called, in one line (or two): its name written in it. Only the kinds that are on the page
class KindLegend extends StatelessWidget {
  final Set<String> only;
  const KindLegend({super.key, this.only = const {'n', 'v', 'a', 'd', 'm', 'f'}});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context), f = app.flat;
    final has = [for (final c in wordKinds) if (only.contains(c)) c];
    return Semantics(
      label: '${f.kindsT}: ${has.map(f.kindOf).join(', ')}',
      excludeSemantics: true,
      child: Wrap(
        spacing: 14,
        runSpacing: 2,
        children: [
          for (final c in has)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 8, height: 8, decoration: BoxDecoration(color: kindInk(p, c), shape: BoxShape.circle)),
                const SizedBox(width: 6),
                Text(f.kindOf(c), style: F.s(14, w: FontWeight.w700, c: kindInk(p, c), h: 1.5)),
              ],
            ),
        ],
      ),
    );
  }
}
