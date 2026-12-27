// A swipe between tabs and a tap in the middle of it (audit 27 Dec 2026): the screen asked for wins, stands alone and is
// alive. Before, the swipe's neighbour stayed on the stage: the page was drawn twice and stood as a still picture.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/ui/glass.dart';
import 'package:xueci/ui/shell.dart';
import 'package:xueci/ui/stage.dart';

import 'screens_test.dart' show bootApp, loadFonts, sample;

void main() {
  setUpAll(() async {
    noBlur = true;
    await loadFonts();
  });

  // (from, the swipe, held or let go, the screen opened meanwhile)
  for (final (name, dx, held, to) in [
    ('the neighbour it glides to', -60.0, false, 'hskk'),
    ('the neighbour under a finger still down', -40.0, true, 'hskk'),
    ('another tab', -60.0, false, 'exam'),
    ('a page', -60.0, false, 'list'),
    ('the neighbour after a swipe that springs back', -20.0, false, 'hskk'),
  ]) {
    testWidgets('a swipe, then $name is opened', (t) async {
      await t.runAsync(() => bootApp({...sample(), 'xc_onb': '1'}, lang: 'id'));
      t.view.physicalSize = const Size(412, 892) * 2;
      t.view.devicePixelRatio = 2;
      addTearDown(t.view.reset);
      await t.pumpWidget(const XueCiApp());
      await t.pump(const Duration(seconds: 2));
      expect(app.screen, 'home');

      final g = await t.startGesture(const Offset(330, 560));
      for (var i = 0; i < 5; i++) {
        await g.moveBy(Offset(dx, 0));
        await t.pump(const Duration(milliseconds: 16));
      }
      if (!held) await g.up();
      await t.pump(const Duration(milliseconds: 16));
      app.go(to);
      for (var i = 0; i < 40; i++) {
        await t.pump(const Duration(milliseconds: 40));
      }
      if (held) await g.up();
      for (var i = 0; i < 20; i++) {
        await t.pump(const Duration(milliseconds: 40));
      }
      expect(t.takeException(), isNull);
      expect(app.screen, to, reason: 'the swipe must not take the learner somewhere else');
      expect(stageSnap.allowSnapshotting, isFalse, reason: 'the page is a still picture');
      expect(blurLive.value, isTrue, reason: 'the stage rests');
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 100));
    });
  }
}
