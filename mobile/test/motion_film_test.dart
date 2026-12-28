// The moves of the stage as strips of frames (28 Dec 2026), to be looked at: FILM=1 writes test/goldens/mv-*.png.
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/ui/first_lesson.dart' show openStage0Lesson;
import 'package:xueci/ui/shell.dart';
import 'package:xueci/ui/splash.dart' show splashOn;
import 'package:xueci/ui/stage.dart' show stagePrepare;

import 'screens_test.dart' show bootApp, loadFonts, sample;

void main() {
  setUpAll(() async {
    splashOn = false;
    await loadFonts();
  });

  final theme = Platform.environment['FILM_THEME'] ?? 'light';
  testWidgets('film', skip: Platform.environment['FILM'] == null, (t) async {
    await t.runAsync(() => bootApp({...sample(), 'xc_onb': '1', 'hsk16_theme': '"$theme"'}, lang: 'id'));
    stagePrepare = true;
    t.view.physicalSize = const Size(412, 892);
    t.view.devicePixelRatio = 1;
    app.deviceCores = 8;
    await t.pumpWidget(const XueCiApp());
    await t.pump(const Duration(seconds: 2));
    app.toastV.value = null;
    await t.pump(const Duration(milliseconds: 400));
    Future<void> snap(String n, int i) => expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/mv-$theme-$n-${'$i'.padLeft(2, '0')}.png'));
    Future<void> film(String n, {int frames = 8, int every = 3}) async {
      for (var i = 0; i < frames; i++) {
        for (var k = 0; k < every; k++) {
          await t.pump(const Duration(microseconds: 16667));
        }
        await snap(n, i);
      }
      await t.pump(const Duration(seconds: 1));
      await t.pump(const Duration(seconds: 1));
      app.toastV.value = null;
      await t.pump(const Duration(milliseconds: 500));
    }

    await t.tap(find.text(app.t.tabTalk).last);
    await film('tab');
    await t.tap(find.text(app.t.tabHsk).last);
    await film('back');
    // a finger that pulls the next screen in, waits, and lets go
    final g = await t.startGesture(const Offset(330, 520));
    for (var i = 0; i < 6; i++) {
      await g.moveBy(const Offset(-34, 6));
      await t.pump(const Duration(milliseconds: 16));
      await snap('swipe', i);
    }
    await g.up();
    await film('let-go', frames: 6);
    app.go('home');
    await film('home0', frames: 1, every: 1);
    app.go('soul');
    await film('sea');
    await t.tap(find.text(app.t.tabHsk).last);
    await film('drain');
    await t.tap(find.text(app.t.quiz).first);
    await film('open', every: 3);
    app.go(app.backTarget());
    await film('close');
    app.go('list');
    await film('rise');
    app.go(app.backTarget());
    await film('fall');
    app.go('list');
    await film('list', frames: 1, every: 1);
    final e = await t.startGesture(const Offset(6, 430));
    for (var i = 0; i < 4; i++) {
      await e.moveBy(const Offset(6, 0));
    }
    for (var i = 0; i < 6; i++) {
      await e.moveBy(const Offset(32, 3));
      await t.pump(const Duration(milliseconds: 16));
      await snap('edge', i);
    }
    await e.up();
    await film('edge-go', frames: 5);
    // a button held, a row held, a quick tap
    app.go('home');
    await film('home1', frames: 1, every: 1);
    final h = await t.startGesture(t.getCenter(find.text(app.t.card).first));
    await t.pump(const Duration(milliseconds: 150));
    for (var i = 0; i < 9; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
    await snap('held', 0);
    await h.moveBy(const Offset(0, 60));
    await h.up();
    await film('released', frames: 1);
    app.go('exam');
    await film('exam', frames: 1, every: 1);
    // past the last screen of the row the page gives way
    app.go('home');
    await film('home2', frames: 1, every: 1);
    final o = await t.startGesture(const Offset(60, 560));
    for (var i = 0; i < 8; i++) {
      await o.moveBy(const Offset(30, 0));
      await t.pump(const Duration(milliseconds: 16));
    }
    await snap('past', 0);
    await o.up();
    await film('past-go', frames: 1);
    // a page pushed over the shell
    openStage0Lesson(navKey.currentContext!, 0);
    await film('push', every: 4);
    navKey.currentState!.pop();
    await film('pop', every: 3);
    // turned round on its way
    app.go('exam');
    for (var i = 0; i < 9; i++) {
      await t.pump(const Duration(microseconds: 16667));
    }
    await snap('turn', 0);
    app.go('home');
    for (var i = 1; i < 5; i++) {
      await t.pump(const Duration(microseconds: 16667));
      await snap('turn', i);
    }
    await t.pump(const Duration(seconds: 2));
    app.setStudy('bct');
    await t.runAsync(() => app.ensureBct());
    await film('bct0', frames: 1, every: 1);
    app.go('exam');
    await film('bct-tab');
    app.go('home');
    await film('bct1', frames: 1, every: 1);
    app.go('bctstats');
    await film('bct-sea');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 100));
  });
}
