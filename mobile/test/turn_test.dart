// What changes inside a page (28 Dec 2026): one way everywhere, one of the two alive at a time, and nothing left behind
// however quickly it is tapped.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/ui/glass.dart' show Th;
import 'package:xueci/ui/stage.dart';
import 'package:xueci/ui/theme.dart' show Pal;
import 'package:xueci/ui/turn.dart';

import 'screens_test.dart' show bootApp, sample;

const _frame = Duration(microseconds: 16667);

void main() {
  late StateSetter set;

  Future<void> show(WidgetTester t, Widget Function() child, {bool still = false}) async {
    await t.runAsync(() => bootApp({...sample(), 'xc_onb': '1'}, lang: 'id'));
    app.lowRam = false;
    await t.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(size: const Size(800, 600), disableAnimations: still),
          child: StatefulBuilder(
            builder: (c, s) {
              set = s;
              return Th(
                p: Pal.byKey('light'),
                acc: const Color(0xFF7A2233),
                rc: const Color(0xFF7A2233),
                low: false,
                full: true,
                fs: 1,
                child: child(),
              );
            },
          ),
        ),
      ),
    );
    await t.pump();
  }

  double left(WidgetTester t, String s) => t.getTopLeft(find.text(s)).dx;

  testWidgets('the next one comes from the right, the one before from the left; only one is alive', (t) async {
    var at = 0;
    await show(t, () => Align(alignment: Alignment.topLeft, child: PageTurn(id: at, at: at, child: SizedBox(width: 300, height: 80, child: Text('page $at')))));
    final x0 = left(t, 'page 0');
    for (final (to, side) in [(1, 1), (0, -1)]) {
      set(() => at = to);
      await t.pump();
      expect(find.text('page $to'), findsOneWidget);
      expect(find.textContaining('page'), findsOneWidget, reason: 'the old one is only a picture');
      expect(find.text('page $to').hitTestable(), findsNothing, reason: 'nobody has seen it yet');
      for (var i = 0; i < 8; i++) {
        await t.pump(_frame);
      }
      expect((left(t, 'page $to') - x0) * side, greaterThan(2));
      await t.pump(const Duration(milliseconds: 250));
      expect(left(t, 'page $to'), x0);
      expect(find.text('page $to').hitTestable(), findsOneWidget);
    }
  });

  testWidgets('tapped on and on it never breaks, and ends on the last one', (t) async {
    var at = 0;
    await show(
      t,
      () => PageTurn(
        id: at,
        at: at,
        part: at ~/ 4,
        child: Column(
          children: [
            for (var k = 0; k < 4; k++) Trail(k: k, child: Glide(id: k, when: at.isEven, child: SizedBox(height: 40.0 + 10 * k, child: Text('p$at-$k')))),
          ],
        ),
      ),
    );
    for (final to in [1, 2, 3, 2, 4, 5, 1, 0, 6]) {
      set(() => at = to);
      for (var i = 0; i < 3 + to % 3; i++) {
        await t.pump(_frame);
      }
      expect(t.takeException(), isNull);
    }
    await t.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('p6-').hitTestable(), findsNWidgets(4));
    expect(t.binding.transientCallbackCount, 0, reason: 'no clock is left running');
  });

  testWidgets('remove animations: at once; little memory: the new one fades in where it stands', (t) async {
    var at = 0;
    Widget page() => Align(alignment: Alignment.topLeft, child: PageTurn(id: at, at: at, child: Text('page $at')));
    await show(t, page, still: true);
    set(() => at = 1);
    await t.pump();
    expect(find.text('page 1').hitTestable(), findsOneWidget);
    expect(t.binding.transientCallbackCount, 0);

    at = 0;
    await t.pumpWidget(const SizedBox());
    await show(t, page);
    app.lowRam = true;
    final x0 = left(t, 'page 0');
    set(() => at = 1);
    await t.pump();
    for (var i = 0; i < 6; i++) {
      await t.pump(_frame);
      expect(left(t, 'page 1'), x0);
    }
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('page 1').hitTestable(), findsOneWidget);
  });

  testWidgets('a piece left on the page glides to its new place, laid out there at once', (t) async {
    var some = false;
    await show(
      t,
      () => PageTurn(
        id: 0,
        child: Column(
          children: [
            if (!some) const SizedBox(height: 200, child: Text('gone')),
            Glide(id: 'a', when: some, child: const SizedBox(height: 50, child: Text('stays'))),
          ],
        ),
      ),
    );
    expect(t.getTopLeft(find.text('stays')).dy, 200);
    set(() => some = true);
    await t.pump();
    expect(find.text('stays'), findsOneWidget);
    await t.pump(const Duration(milliseconds: 300));
    expect(t.getTopLeft(find.text('stays')).dy, 0);
    expect(t.binding.transientCallbackCount, 0);
  });

  testWidgets('pages inside a page: three deep and back in one step, and turned round on the way', (t) async {
    stagePrepare = true;
    var name = 'a', deep = 0;
    await show(t, () => ZoomSwap(name: name, depth: deep, child: ColoredBox(color: const Color(0xFFFFFFFF), child: Center(child: Text('view $name')))));
    for (final (n, d) in [('b', 1), ('c', 2), ('a', 0), ('b', 1), ('a', 0), ('c', 2), ('b', 1), ('b2', 1), ('a', 0)]) {
      set(() {
        name = n;
        deep = d;
      });
      for (var i = 0; i < 9; i++) {
        await t.pump(_frame);
        expect(t.takeException(), isNull, reason: 'to $n');
      }
    }
    for (var i = 0; i < 60; i++) {
      await t.pump(_frame);
    }
    expect(find.text('view a').hitTestable(), findsOneWidget);
    expect(find.textContaining('view'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 100));
  });
}
