// QA retest, 15 Dec 2026: the 48 dp finger bands of the segmented pills reach TalkBack too.
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/ui/glass.dart';
import 'package:xueci/ui/shell.dart';

import 'screens_test.dart' show bootApp, loadFonts, sample;

void main() {
  setUpAll(() async {
    noBlur = true;
    await loadFonts();
  });

  for (final (screen, labels) in [
    ('exam', ['Simulasi HSK', 'Simulasi HSKK', 'Terobosan']),
    ('home', ['HSK', 'BCT']),
  ]) {
    testWidgets('$screen: each segment is one 48 dp node TalkBack can press', (t) async {
      final h = t.ensureSemantics();
      await t.runAsync(() => bootApp({...sample(), 'xc_onb': '1'}, lang: 'id'));
      t.view.physicalSize = const Size(412, 892) * 2.625;
      t.view.devicePixelRatio = 2.625;
      app.deviceCores = 8;
      app.go(screen);
      await t.pumpWidget(const XueCiApp());
      await t.pump(const Duration(milliseconds: 800));
      final found = <String, Size>{};
      void walk(SemanticsNode n, Matrix4 m) {
        final mm = m.clone();
        if (n.transform != null) mm.multiply(n.transform!);
        final d = n.getSemanticsData();
        if (labels.contains(d.label) && d.hasAction(SemanticsAction.tap)) {
          found[d.label] = MatrixUtils.transformRect(mm, n.rect).size / 2.625;
        }
        n.visitChildren((c) {
          walk(c, mm);
          return true;
        });
      }

      walk(t.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!, Matrix4.identity());
      expect(found.keys.toSet(), labels.toSet());
      for (final e in found.entries) {
        expect(e.value.height, greaterThanOrEqualTo(47.5), reason: e.key);
      }
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 8));
      h.dispose();
    });
  }
}
