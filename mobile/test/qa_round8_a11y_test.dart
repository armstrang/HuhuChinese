// Round 8 (15 Dec 2026): a labelled Press kept its name for TalkBack but lost its tap action, because the label
// leaves the child's nodes out (the GestureDetector's action with them). Switch Access and Voice Access only press
// nodes that say they can be tapped, so every labelled button in the app was out of their reach.
import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/ui/glass.dart';
import 'package:xueci/ui/shell.dart';

import 'screens_test.dart' show bootApp, loadFonts, sample;

SemanticsNode? _find(SemanticsNode n, String label) {
  if (n.getSemanticsData().label == label) return n;
  SemanticsNode? hit;
  n.visitChildren((c) {
    hit ??= _find(c, label);
    return hit == null;
  });
  return hit;
}

/// the buttons on a screen that say they are enabled but offer no tap
void _deaf(SemanticsNode n, List<String> out, String screen) {
  final d = n.getSemanticsData();
  final f = d.flagsCollection;
  if (!f.isHidden && f.isButton && f.isEnabled == Tristate.isTrue && !d.hasAction(SemanticsAction.tap)) {
    out.add('$screen: "${d.label.replaceAll('\n', ' ')}"');
  }
  n.visitChildren((c) {
    _deaf(c, out, screen);
    return true;
  });
}

void main() {
  setUpAll(() async {
    noBlur = true;
    await loadFonts();
  });

  Future<SemanticsNode> pressNode(WidgetTester t, Widget w, String label) async {
    await t.runAsync(() => bootApp(sample(), lang: 'id')); // a tap plays the app's haptic
    await t.pumpWidget(MaterialApp(home: Scaffold(body: Center(child: w))));
    return _find(t.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!, label)!;
  }

  testWidgets('a labelled Press offers tap and long press, and each runs once', (t) async {
    final h = t.ensureSemantics();
    var taps = 0, holds = 0;
    final n = await pressNode(
      t,
      Press(
        label: 'Mulai',
        onTap: () => taps++,
        onLongPress: () => holds++,
        child: const SizedBox(width: 120, height: 56, child: Text('Mulai sekarang')),
      ),
      'Mulai',
    );
    final d = n.getSemanticsData();
    expect(d.hasAction(SemanticsAction.tap), isTrue);
    expect(d.hasAction(SemanticsAction.longPress), isTrue);
    expect(d.flagsCollection.isButton, isTrue);
    t.binding.renderViews.first.owner!.semanticsOwner!.performAction(n.id, SemanticsAction.tap);
    t.binding.renderViews.first.owner!.semanticsOwner!.performAction(n.id, SemanticsAction.longPress);
    await t.pump(const Duration(milliseconds: 400));
    expect(taps, 1);
    expect(holds, 1);
    // a real finger still taps once too
    await t.tap(find.byType(Press));
    await t.pump(const Duration(milliseconds: 400));
    expect(taps, 2);
    h.dispose();
  });

  testWidgets('a labelled Press without onTap offers no tap and reads as disabled', (t) async {
    final h = t.ensureSemantics();
    final n = await pressNode(t, const Press(label: 'Terkunci', child: SizedBox(width: 120, height: 56)), 'Terkunci');
    final d = n.getSemanticsData();
    expect(d.hasAction(SemanticsAction.tap), isFalse);
    expect(d.flagsCollection.isEnabled, Tristate.isFalse);
    h.dispose();
  });

  testWidgets('a Press without a label keeps its child text and its tap', (t) async {
    final h = t.ensureSemantics();
    var taps = 0;
    final n = await pressNode(
      t,
      Press(onTap: () => taps++, child: const SizedBox(width: 120, height: 56, child: Text('Lanjut'))),
      'Lanjut',
    );
    expect(n.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    t.binding.renderViews.first.owner!.semanticsOwner!.performAction(n.id, SemanticsAction.tap);
    await t.pump(const Duration(milliseconds: 400));
    expect(taps, 1);
    h.dispose();
  });

  testWidgets('a small Press reaches 48 dp for TalkBack and the finger, without taking its neighbour\'s taps', (t) async {
    final h = t.ensureSemantics();
    final hits = <String>[];
    Widget b(String k) => Press(
      label: k,
      onTap: () => hits.add(k),
      child: const SizedBox(width: 40, height: 30),
    );
    // a row with room around the buttons (a parent only passes on touches inside itself)
    await pressNode(t, SizedBox(height: 80, child: Row(mainAxisSize: MainAxisSize.min, children: [b('A'), b('B')])), 'A');
    final owner = t.binding.renderViews.first.owner!.semanticsOwner!;
    for (final k in ['A', 'B']) {
      final r = _find(owner.rootSemanticsNode!, k)!.rect;
      expect(r.width, greaterThanOrEqualTo(48), reason: k);
      expect(r.height, greaterThanOrEqualTo(48), reason: k);
    }
    final a = t.getRect(find.byType(Press).first);
    // layout is unchanged: 40 × 30
    expect(a.size, const Size(40, 30));
    // 8 dp above A, inside its reach
    await t.tapAt(a.topCenter - const Offset(0, 8));
    await t.pump(const Duration(milliseconds: 400));
    // A's right edge: B is tested first and its margin covers this point, but the point lies on A
    await t.tapAt(a.centerRight - const Offset(1, 0));
    await t.pump(const Duration(milliseconds: 400));
    // well outside both: nothing
    await t.tapAt(a.topLeft - const Offset(0, 30));
    await t.pump(const Duration(milliseconds: 400));
    expect(hits, ['A', 'A']);
    h.dispose();
  });

  // every main screen: no enabled button without a tap action
  final screens = <String, void Function()>{
    'home': () => app.go('home'),
    'list': () => app.go('list'),
    'card': () => app.go('card'),
    'quiz': () => app.go('quiz'),
    'stats': () => app.go('stats'),
    'soul': () => app.go('soul'),
    'laoshi': () => app.go('laoshi'),
    'syllabus': () => app.go('syllabus'),
    'hskk': () => app.go('hskk'),
    'exam': () => app.go('exam'),
    'grammar': () {
      app.gramLevel = 3;
      app.go('grammar');
    },
  };
  for (final e in screens.entries) {
    testWidgets('round 8: every button on ${e.key} can be pressed by Switch Access', (t) async {
      final h = t.ensureSemantics();
      await t.runAsync(() => bootApp({...sample(), 'xc_onb': '1'}, lang: 'id'));
      t.view.physicalSize = const Size(412, 892) * 2.625;
      t.view.devicePixelRatio = 2.625;
      app.deviceCores = 8;
      e.value();
      await t.pumpWidget(const XueCiApp());
      await t.pump(const Duration(milliseconds: 800));
      final deaf = <String>[];
      _deaf(t.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!, deaf, e.key);
      expect(deaf, isEmpty);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 8));
      h.dispose();
    });
  }
}
