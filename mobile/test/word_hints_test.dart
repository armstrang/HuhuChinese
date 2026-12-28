// The word hints of a talk: with the pinyin where the level still has it (HSK 1–3), word and meaning alone from HSK 4.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/ui/calm_kit.dart' show WordHints;
import 'package:xueci/ui/glass.dart' show Th;
import 'package:xueci/ui/theme.dart';

import 'screens_test.dart' show loadFonts;

void main() {
  setUpAll(loadFonts);
  const raw = '垃圾 · lājī · sampah | 分类 · memilah';
  Future<void> show(WidgetTester t, bool py) => t.pumpWidget(
    Th(
      p: Pal.byKey('light'),
      acc: const Color(0xFF7A2233),
      rc: const Color(0xFF7A2233),
      low: false,
      full: true,
      fs: 1,
      child: Directionality(textDirection: TextDirection.ltr, child: Center(child: WordHints(raw, py: py))),
    ),
  );
  testWidgets('with the pinyin', (t) async {
    await show(t, true);
    expect(find.text('lājī · sampah'), findsOneWidget);
    expect(find.text('memilah'), findsOneWidget);
  });
  testWidgets('without: the meaning stays, also where a hint never had pinyin', (t) async {
    await show(t, false);
    expect(find.text('sampah'), findsOneWidget);
    expect(find.textContaining('lājī'), findsNothing);
    expect(find.text('memilah'), findsOneWidget);
  });
}
