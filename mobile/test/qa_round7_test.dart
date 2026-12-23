// Round 7 (CI runs 143 and 146: "Bicara BCT: entry, thread, report" failed now and then on CI, never locally).
// Cause: the frame watcher (fx.dart) also ran under `flutter test`. There a frame includes writing a screenshot,
// which takes seconds on a slow CI machine, so after a few screen changes it judged the "phone" slow, stepped the
// effects down and showed "Tampilan dibuat lebih ringan…". That toast lay on the conversation's Send button, and in
// the real app any toast (also "Belum terdengar jelas. Coba lagi.") lay on the Send and mic row the same way: the
// tab bar is hidden during a talk, so a toast drops to 20 dp above the bottom edge.
// Fix: the watcher is off under tests (a test of it turns it on), and the talk composers mark themselves with
// [ToastFloor], so toasts rise above them.
import 'dart:ui' show FrameTiming;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/talk/dialog.dart' show lateDelivery;
import 'package:xueci/ui/fx.dart' show watchFramesInTests;
import 'package:xueci/ui/glass.dart' show noBlur;
import 'package:xueci/ui/qi.dart' show qiOn;
import 'package:xueci/ui/shell.dart' show XueCiApp, ToastHost;
import 'package:xueci/ui/talk.dart' show talkScenarioOverride, talkSeed, talkListen;
import 'package:xueci/ui/toast_floor.dart';
import 'package:xueci/ui/word_ui.dart' show BigMic;

import 'screens_test.dart' show bootApp, loadFonts, sample;

/// frames the engine would report on a slow machine: 120 ms each
List<FrameTiming> _slow(int n) => [
  for (var i = 0; i < n; i++)
    FrameTiming(
      vsyncStart: 0,
      buildStart: 0,
      buildFinish: 60000,
      rasterStart: 60000,
      rasterFinish: 120000,
      rasterFinishWallTime: 120000,
    ),
];

/// four screen changes, each followed by slow frames: ten at once, then one after the watcher's 320 ms (the engine
/// under test reports its own frames too, a few hundred ms each: that is what tripped it on CI)
Future<void> _slowScreens(WidgetTester t) async {
  for (final s in ['list', 'home', 'list', 'home']) {
    app.go(s);
    t.binding.platformDispatcher.onReportTimings?.call(_slow(10));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 340)));
    t.binding.platformDispatcher.onReportTimings?.call(_slow(1));
    await t.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _talk(WidgetTester t) async {
  t.view.physicalSize = const Size(412, 892) * 2.625;
  t.view.devicePixelRatio = 2.625;
  addTearDown(() {
    t.view.resetPhysicalSize();
    t.view.resetDevicePixelRatio();
    talkSeed = null;
    talkScenarioOverride = null;
    talkListen = null;
  });
  talkSeed = 5;
  talkScenarioOverride = lateDelivery;
  await t.runAsync(() async {
    await bootApp({...sample(), 'hsk16_theme': '"light"'}, lang: 'id');
    await app.loadTalkNlu();
  });
  app.canListen = true;
  app.go('talk');
  await t.pumpWidget(const XueCiApp());
  await t.pump(const Duration(milliseconds: 600));
  await t.pump(const Duration(milliseconds: 600));
  app.toastV.value = null; // the welcome back of the sample learner
  await t.pump(const Duration(milliseconds: 400));
}

/// the toast's capsule, if one shows
Rect? _toastRect(WidgetTester t) {
  final g = find.descendant(of: find.byType(ToastHost), matching: find.byType(GestureDetector));
  return g.evaluate().isEmpty ? null : t.getRect(g.first);
}

void main() {
  setUpAll(() async {
    noBlur = true;
    qiOn = false;
    await loadFonts();
  });

  testWidgets('the frame watcher stays off under tests: slow test frames change nothing and show no toast', (t) async {
    await t.runAsync(() => bootApp({...sample(), 'hsk16_theme': '"light"'}));
    expect(app.fxPref, 'auto');
    await t.pumpWidget(const XueCiApp());
    await t.pump(const Duration(milliseconds: 600));
    app.toastV.value = null;
    await _slowScreens(t);
    expect(app.fxDown, isFalse);
    expect(app.toastV.value?.msg, isNot(app.t.fxDown));
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 8));
  });

  testWidgets('a test of the watcher can still turn it on: slow frames step the effects down once', (t) async {
    watchFramesInTests = true;
    addTearDown(() => watchFramesInTests = false);
    await t.runAsync(() => bootApp({...sample(), 'hsk16_theme': '"light"'}));
    await t.pumpWidget(const XueCiApp());
    await t.pump(const Duration(milliseconds: 600));
    app.toastV.value = null;
    await _slowScreens(t);
    expect(app.fxDown, isTrue);
    expect(app.fx, 'low');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 8));
  });

  testWidgets('during a BCT talk a toast sits above the mic and Send, and both still take taps', (t) async {
    await _talk(t);
    final mic = find.byType(BigMic);
    expect(mic, findsOneWidget);
    final floorTop = 892 - toastFloor.value;
    expect(toastFloor.value, greaterThan(60), reason: 'the composer marked itself');
    expect(t.getRect(mic).top, greaterThanOrEqualTo(floorTop - .5));

    final fatal = WidgetController.hitTestWarningShouldBeFatal;
    WidgetController.hitTestWarningShouldBeFatal = true;
    addTearDown(() => WidgetController.hitTestWarningShouldBeFatal = fatal);

    app.toast('Tampilan dibuat lebih ringan supaya tetap lancar di HP ini, dan ini baris yang panjang.', 6000);
    await t.pump(const Duration(milliseconds: 400));
    await t.pump(const Duration(milliseconds: 400)); // the slide in has ended
    final r = _toastRect(t);
    expect(r, isNotNull);
    expect(r!.bottom, lessThanOrEqualTo(floorTop), reason: 'the toast rises above the composer');

    talkListen = ({onEvent, limitMs = 0}) async => ['真的非常抱歉，给您添麻烦了。'];
    await t.tap(mic); // fatal if the toast covered it
    await t.pump(const Duration(milliseconds: 400));
    app.toast('Belum terdengar jelas. Coba lagi.', 2500);
    await t.pump(const Duration(milliseconds: 400));
    await t.pump(const Duration(milliseconds: 400));
    final send = find.text(app.t.talkSend);
    expect(send, findsOneWidget);
    expect(_toastRect(t)!.bottom, lessThanOrEqualTo(t.getRect(send).top));
    await t.tap(send); // fatal if covered
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('4/10'), findsOneWidget, reason: 'the answer was sent');

    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 8));
  });

  testWidgets('leaving the talk gives the toast its usual place above the tab bar again', (t) async {
    await _talk(t);
    expect(toastFloor.value, greaterThan(0));
    // (Home keeps its toasts at the top, under the world switch)
    app.go('exam');
    await t.pump(const Duration(milliseconds: 600));
    await t.pump(const Duration(milliseconds: 600));
    expect(toastFloor.value, 0);
    app.toast('halo', 3000);
    await t.pump(const Duration(milliseconds: 400));
    await t.pump(const Duration(milliseconds: 400));
    expect(_toastRect(t)!.bottom, closeTo(892 - 86, 1), reason: 'above the tab bar, as before');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 8));
  });
}
