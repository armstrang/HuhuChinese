// The land that carries the pages (28 Dec 2026, Josh: the way HSK turns into BCT, everywhere, only quicker): what every
// move must keep, whatever a finger does in the middle of it.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/ui/first_lesson.dart' show openStage0Lesson;
import 'package:xueci/ui/glass.dart' show Press;
import 'package:xueci/ui/land.dart';
import 'package:xueci/ui/shell.dart';
import 'package:xueci/ui/splash.dart' show splashOn;
import 'package:xueci/ui/stage.dart';

import 'screens_test.dart' show bootApp, loadFonts, sample;

const _frame = Duration(microseconds: 16667);

void main() {
  setUpAll(() async {
    splashOn = false;
    await loadFonts();
  });
  tearDown(() => stageTrace = null);

  Future<void> start(WidgetTester t, {Map<String, String> more = const {}}) async {
    await t.runAsync(() => bootApp({...sample(), 'xc_onb': '1', ...more}, lang: 'id'));
    stagePrepare = true; // what the phone does
    t.view.physicalSize = const Size(412, 892) * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    app.deviceCores = 8;
    await t.pumpWidget(const XueCiApp());
    await t.pump(const Duration(seconds: 2));
    app.toastV.value = null;
    await t.pump(const Duration(milliseconds: 400));
  }

  Future<void> frames(WidgetTester t, int n) async {
    for (var i = 0; i < n; i++) {
      await t.pump(_frame);
    }
  }

  Future<void> end(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 100));
  }

  /// one screen on the stage, its clocks running, no picture of it left
  void rests(WidgetTester t, String s, String why) {
    expect(app.screen, s, reason: why);
    expect(stageSnap.allowSnapshotting, isFalse, reason: '$why: still a picture');
    expect(pagerPos.value, -1, reason: why);
    expect(t.takeException(), isNull, reason: why);
  }

  test('an edge covers all of the screen at one end of its way and nothing at the other', () {
    const s = Size(412, 892);
    const inks = (Color(0xFFCC8899), Color(0xFFA8341F));
    final spots = [for (var x = 1.0; x < 412; x += 34) for (var y = 1.0; y < 892; y += 55) Offset(x, y)];
    for (final right in [true, false]) {
      final (all, none) = right ? (0.0, 412.0) : (412.0, 0.0);
      for (final (x, hit) in [(all, true), (none, false)]) {
        final (p, bands) = landBetween(s, x, inks, right: right, swell: landSwell(hit ? 1 : 0), pull: 1);
        expect(spots.every((o) => p.contains(o) == hit), isTrue, reason: 'right $right at $x');
        expect(bands, isEmpty, reason: 'no land is left lying about');
      }
    }
    expect(spots.every(landRise(s, 0, inks, swell: 0).$1.contains), isTrue);
    const c = Offset(360, 840);
    expect(spots.every(landRound(c, landReach(c, s), inks, swell: 0).$1.contains), isTrue);
  });

  testWidgets('every tab to every tab: about a third of a second, and it rests', (t) async {
    await start(t);
    for (final to in ['hskk', 'exam', 'soul', 'home', 'soul', 'exam', 'hskk', 'home', 'exam', 'home']) {
      final from = app.screen;
      app.go(to);
      var n = 0;
      await t.pump(_frame);
      while (stageSnap.allowSnapshotting || n < 3) {
        await t.pump(_frame);
        if (++n > 60) break;
      }
      expect(n * 16.7, lessThan(from == 'soul' || to == 'soul' ? 560 : 420), reason: '$from → $to took ${(n * 16.7).round()} ms');
      rests(t, to, '$from → $to');
    }
    await end(t);
  });

  testWidgets('a tab tapped again and again in the middle of the way: it turns round where it is', (t) async {
    await start(t);
    for (final way in [
      ['exam', 'home'],
      ['exam', 'home', 'exam'],
      ['exam', 'hskk', 'home'],
      ['soul', 'home'],
      ['soul', 'home', 'soul', 'exam'],
      ['exam', 'quiz', 'home'],
    ]) {
      for (final s in way) {
        app.go(s);
        await frames(t, 7);
        expect(t.takeException(), isNull, reason: '$way at $s');
      }
      await frames(t, 70);
      rests(t, way.last, '$way');
      app.go('home');
      await frames(t, 70);
    }
    await end(t);
  });

  testWidgets('pulled past the first and the last screen it gives a little and comes back', (t) async {
    await start(t);
    for (final (s, by) in [('home', 26.0), ('soul', -26.0)]) {
      app.go(s);
      await frames(t, 70);
      final g = await t.startGesture(Offset(by > 0 ? 40 : 370, 640));
      for (var i = 0; i < 9; i++) {
        await g.moveBy(Offset(by, 0));
        await t.pump(_frame);
      }
      expect(app.screen, s);
      await g.up();
      await frames(t, 70);
      rests(t, s, 'past $s');
    }
    await end(t);
  });

  testWidgets('a page pushed over the app comes up and goes down, and takes touches when it stands', (t) async {
    await start(t);
    openStage0Lesson(navKey.currentContext!, 0);
    await frames(t, 6);
    expect(t.takeException(), isNull);
    await frames(t, 40);
    expect(find.text('Halo').hitTestable(), findsOneWidget);
    expect(t.takeException(), isNull);
    while (navKey.currentState!.canPop()) {
      navKey.currentState!.pop();
      await frames(t, 40);
    }
    rests(t, 'home', 'back from the page');
    await end(t);
  });

  testWidgets('a quick tap is seen: the button dips and comes back', (t) async {
    await t.runAsync(() => bootApp({...sample(), 'xc_onb': '1'}, lang: 'id'));
    var taps = 0;
    await t.pumpWidget(
      MaterialApp(
        home: ListView(
          children: [
            Press(onTap: () => taps++, scale: .9, child: const SizedBox(key: ValueKey('b'), height: 60, child: ColoredBox(color: Color(0xFFFFFFFF)))),
          ],
        ),
      ),
    );
    final b = find.byKey(const ValueKey('b'));
    final w0 = t.getRect(b).width;
    await t.tap(b); // down and up in one frame, as in a list
    var least = w0;
    for (var i = 0; i < 40; i++) {
      await t.pump(_frame);
      least = [least, t.getRect(b).width].reduce((a, c) => a < c ? a : c);
    }
    expect(taps, 1);
    expect(least / w0, inInclusiveRange(.88, .95));
    expect(t.getRect(b).width, closeTo(w0, .5));
  });
}
