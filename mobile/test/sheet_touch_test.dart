// Sheets and quick fingers (audit 27 Dec 2026): a tap inside a sheet that is still rising presses what it lands on and
// leaves the sheet alone; a sheet that may not be pulled away comes back up. Never an unseen sheet over the page.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/ui/glass.dart';
import 'package:xueci/ui/sheet.dart';
import 'package:xueci/ui/shell.dart';

import 'screens_test.dart' show bootApp, loadFonts, sample;

Future<void> _steps(WidgetTester t, int n) async {
  for (var i = 0; i < n; i++) {
    await t.pump(const Duration(milliseconds: 40));
  }
}

void main() {
  setUpAll(() async {
    noBlur = true;
    await loadFonts();
  });

  Future<void> open(WidgetTester t, Widget Function(BuildContext) body) async {
    await t.runAsync(() => bootApp({...sample(), 'xc_onb': '1'}, lang: 'id'));
    t.view.physicalSize = const Size(412, 892) * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(const XueCiApp());
    await t.pump(const Duration(seconds: 2));
    openSheet<void>(navKey.currentContext!, body);
  }

  Future<void> end(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 100));
  }

  double top(WidgetTester t) => t.getTopLeft(find.text('Judul')).dy;

  testWidgets('a tap in a rising sheet presses its button; the sheet stays', (t) async {
    var n = 0;
    await open(
      t,
      (c) => SheetBody(title: 'Judul', children: [
        Press(onTap: () => n++, label: 'tekan', child: const SizedBox(height: 60, child: Text('tekan'))),
        const SizedBox(height: 500),
      ]),
    );
    // on its way up: tapped as soon as the button is on the screen
    for (var i = 0; i < 40 && n == 0; i++) {
      await t.pump(const Duration(milliseconds: 8));
      final f = find.text('tekan').hitTestable();
      if (f.evaluate().isNotEmpty) await t.tap(f, warnIfMissed: false);
    }
    expect(n, 1);
    await _steps(t, 30);
    expect(find.text('Judul').hitTestable(), findsOneWidget);
    expect(top(t), lessThan(892));
    // and it can still be pulled away
    await t.fling(find.text('Judul'), const Offset(0, 500), 2500);
    await _steps(t, 30);
    expect(find.text('Judul'), findsNothing);
    expect(app.screen, 'home');
    expect(t.takeException(), isNull);
    await end(t);
  });

  testWidgets('a sheet that must stay comes back up when it is pulled down', (t) async {
    await open(t, (c) => const PopScope(canPop: false, child: SheetBody(title: 'Judul', children: [SizedBox(height: 300)])));
    await _steps(t, 30);
    final y = top(t);
    await t.fling(find.text('Judul'), const Offset(0, 500), 2500);
    await _steps(t, 40);
    expect(top(t), closeTo(y, 2));
    await end(t);
  });
}
