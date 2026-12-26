import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/ui/glass.dart';
import 'package:xueci/ui/kit.dart';
import 'package:xueci/ui/theme.dart';

void main() {
  testWidgets('the picked segment has its thumb in the very first frame, and just one after it', (t) async {
    const acc = Color(0xFF7A2233);
    await t.pumpWidget(
      MaterialApp(
        home: Th(
          p: Pal.byKey('light'),
          acc: acc,
          rc: acc,
          low: true,
          full: false,
          fs: 1,
          child: Center(
            child: SizedBox(
              width: 340,
              child: SegPill(items: const ['A', 'B', 'C'], selected: 1, wide: true, onSelect: (_) {}),
            ),
          ),
        ),
      ),
    );
    Finder thumb() => find.byWidgetPredicate(
      (w) => w is DecoratedBox && w.decoration is BoxDecoration && (w.decoration as BoxDecoration).color == Pal.byKey('light').pick,
    );
    expect(thumb(), findsOneWidget);
    final first = t.getRect(thumb());
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    expect(thumb(), findsOneWidget);
    // it must not jump when the measured thumb takes over
    final then = t.getRect(thumb());
    expect((then.left - first.left).abs(), lessThan(1), reason: '$first -> $then');
    expect((then.top - first.top).abs(), lessThan(1), reason: '$first -> $then');
    expect((then.height - first.height).abs(), lessThan(1), reason: '$first -> $then');
  });
}
