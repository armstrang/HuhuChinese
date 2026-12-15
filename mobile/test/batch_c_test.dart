// UI audit batch C (Josh, 14 Dec): 你 starts with no gender picked (Thai starts male, its lines change with
// gender); the goal and reminder sheet follows the first-start tour once, through the start-up queue.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/me.dart';
import 'package:xueci/ui/glass.dart';
import 'package:xueci/ui/kit.dart';
import 'package:xueci/ui/me_setup.dart';
import 'package:xueci/ui/qi.dart' show qiOn;
import 'package:xueci/ui/settings.dart' show openTour;
import 'package:xueci/ui/shell.dart';
import 'package:xueci/ui/splash.dart' show splashOn;

import 'screens_test.dart' show bootApp, loadFonts, sample;

Future<void> _settle(WidgetTester t, [int n = 12]) async {
  for (var i = 0; i < n; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(() async {
    noBlur = true;
    qiOn = false;
    splashOn = false;
    await loadFonts();
  });

  Future<void> openSetup(WidgetTester t) async {
    navKey.currentState!.push(
      MaterialPageRoute<void>(
        builder: (c) => Material(child: SingleChildScrollView(child: MeSetup(onDone: () {}))),
      ),
    );
    await _settle(t, 6);
  }

  testWidgets('你: no gender picked until the learner picks; Thai starts male', (t) async {
    await t.runAsync(() => bootApp({...sample(), 'xc_onb': '1'}, lang: 'id'));
    t.view.physicalSize = const Size(412, 892) * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(const XueCiApp());
    await t.pump(const Duration(seconds: 2));
    expect(Me.of(app), isNull);

    await openSetup(t);
    expect(t.widget<SegPill>(find.byType(SegPill)).selected, -1, reason: 'a gender was picked for the learner');
    // Save before a pick saves nothing
    await t.ensureVisible(find.text(app.t.meSave));
    await t.tap(find.text(app.t.meSave));
    await _settle(t);
    expect(Me.of(app), isNull, reason: 'saved without a gender');
    await t.ensureVisible(find.text(app.t.meFemale));
    await t.tap(find.text(app.t.meFemale));
    await t.pump(const Duration(milliseconds: 300));
    expect(t.widget<SegPill>(find.byType(SegPill)).selected, 1);
    await t.ensureVisible(find.text(app.t.meSave));
    await t.tap(find.text(app.t.meSave));
    await _settle(t);
    expect(Me.of(app)?.g, 'f');
    navKey.currentState!.pop();
    await _settle(t, 6);

    // Thai: 你's lines change with gender, so a first profile starts male
    await t.runAsync(() => bootApp({...sample(), 'xc_onb': '1'}, lang: 'th'));
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(const XueCiApp());
    await t.pump(const Duration(seconds: 2));
    expect(Me.of(app), isNull);
    await openSetup(t);
    expect(t.widget<SegPill>(find.byType(SegPill)).selected, 0, reason: 'Thai should start male');

    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 100));
  });

  testWidgets('the goal sheet follows the first-start tour once', (t) async {
    await t.runAsync(() => bootApp({'xc_onb': '1'}, lang: 'en'));
    t.view.physicalSize = const Size(412, 892) * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(const XueCiApp());
    await t.pump(const Duration(seconds: 2));
    expect(app.lm.goal, isNull);
    expect(app.screen, 'home');

    openTour(navKey.currentContext!, true);
    await _settle(t, 8);
    await t.tap(find.text(app.t.tourSkip));
    await _settle(t, 25);
    expect(find.text(app.t.gT), findsOneWidget, reason: 'the goal sheet did not follow the tour');

    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 100));
  });
}
