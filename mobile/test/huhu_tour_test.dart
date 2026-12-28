import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/huhu_tour.dart';
import 'package:xueci/app/huhu_tour_i18n.dart';
import 'package:xueci/ui/glass.dart';
import 'package:xueci/ui/huhu_tour_overlay.dart';

import 'package:xueci/ui/shell.dart';

import 'screens_test.dart' show bootApp, loadFonts, sample;

void main() {
  setUp(() {
    HuhuTour.I.clearMemory();
    HuhuTour.enableInTests = false;
  });

  tearDown(() {
    HuhuTour.I.clearMemory();
    HuhuTour.enableInTests = false;
  });

  test('HuhuTourCopy covers all 7 tour screens in all 4 languages', () {
    const tourIds = ['home', 'bct', 'syllabus', 'laoshi', 'hskk', 'exam', 'stats'];
    for (final lang in const ['id', 'en', 'th', 'vi']) {
      final copy = HuhuTourCopy(lang);
      expect(copy.badge, isNotEmpty);
      expect(copy.skip, isNotEmpty);
      expect(copy.next, isNotEmpty);
      expect(copy.done, isNotEmpty);
      expect(copy.replayRow, isNotEmpty);
      expect(copy.replayToast, isNotEmpty);
      for (final id in tourIds) {
        final steps = copy.stepsFor(id);
        expect(steps, isNotEmpty, reason: '$lang missing steps for $id');
        for (final s in steps) {
          expect(s.anchorId, isNotEmpty);
          expect(s.title, isNotEmpty);
          expect(s.body, isNotEmpty);
        }
      }
    }
  });

  test('HuhuTour maps screen routes and persists seen state in app.note[tg]', () async {
    await bootApp({'xc_onb': '1'}, lang: 'id');
    expect(HuhuTour.tourIdForScreen('home', bctMode: false), 'home');
    expect(HuhuTour.tourIdForScreen('home', bctMode: true), 'bct');
    expect(HuhuTour.tourIdForScreen('syllabus', bctMode: false), 'syllabus');
    expect(HuhuTour.tourIdForScreen('laoshi', bctMode: false), 'laoshi');
    expect(HuhuTour.tourIdForScreen('hskk', bctMode: false), 'hskk');
    expect(HuhuTour.tourIdForScreen('exam', bctMode: false), 'exam');
    expect(HuhuTour.tourIdForScreen('stats', bctMode: false), 'stats');
    expect(HuhuTour.tourIdForScreen('soul', bctMode: false), 'stats');
    expect(HuhuTour.tourIdForScreen('session', bctMode: false), isNull);

    expect(HuhuTour.I.isSeen(app, 'home'), isFalse);
    expect(HuhuTour.I.start(app, 'home'), isTrue);
    expect(HuhuTour.I.active, isTrue);
    expect(HuhuTour.I.index, 0);

    HuhuTour.I.next(app);
    expect(HuhuTour.I.index, 1);
    HuhuTour.I.prev();
    expect(HuhuTour.I.index, 0);

    HuhuTour.I.dismiss(app);
    expect(HuhuTour.I.active, isFalse);
    expect(HuhuTour.I.isSeen(app, 'home'), isTrue);
    expect(HuhuTour.I.start(app, 'home'), isFalse);

    HuhuTour.I.resetAll(app);
    expect(HuhuTour.I.isSeen(app, 'home'), isFalse);
    expect(HuhuTour.I.start(app, 'home'), isTrue);
    HuhuTour.I.dismiss(app);
  });

  testWidgets('HuhuTourOverlay spotlights registered anchors and advances cleanly', (t) async {
    await t.runAsync(() => bootApp({'xc_onb': '1'}, lang: 'id'));
    final p = palFor('light', Brightness.light);
    await t.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(size: Size(412, 892), disableAnimations: true),
          child: Th(
            p: p,
            acc: p.sky.primary,
            rc: p.realm(0),
            low: true,
            full: false,
            fs: 1.0,
            tick: 0,
            child: const Scaffold(
              body: Stack(
                children: [
                  Positioned(
                    top: 60,
                    left: 24,
                    width: 120,
                    height: 36,
                    child: HuhuTourAnchor(id: 'home.world', child: SizedBox.expand()),
                  ),
                  Positioned(
                    top: 60,
                    right: 24,
                    width: 160,
                    height: 42,
                    child: HuhuTourAnchor(id: 'home.capsule', child: SizedBox.expand()),
                  ),
                  Positioned(
                    top: 160,
                    left: 24,
                    right: 24,
                    height: 110,
                    child: HuhuTourAnchor(id: 'home.today', child: SizedBox.expand()),
                  ),
                  Positioned(
                    top: 290,
                    left: 24,
                    right: 24,
                    height: 64,
                    child: HuhuTourAnchor(id: 'home.tiles', child: SizedBox.expand()),
                  ),
                  Positioned(
                    bottom: 16,
                    left: 24,
                    right: 24,
                    height: 62,
                    child: HuhuTourAnchor(id: 'shell.tabs', child: SizedBox.expand()),
                  ),
                  Positioned.fill(child: HuhuTourOverlay()),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    expect(HuhuTour.I.start(app, 'home', force: true), isTrue);
    await t.pump();
    await t.pump(const Duration(milliseconds: 50));

    final copy = HuhuTourCopy('id');
    expect(copy.stepsFor('home').length, 7);
    expect(find.text(copy.badge), findsOneWidget);
    expect(find.text(copy.stepsFor('home')[0].title), findsOneWidget);
    expect(HuhuTour.I.rectFor('home.world'), isNotNull);

    await t.tap(find.text(copy.next));
    await t.pump();
    await t.pump(const Duration(milliseconds: 50));
    expect(find.text(copy.stepsFor('home')[1].title), findsOneWidget);

    await t.tap(find.text('‹'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 50));
    expect(find.text(copy.stepsFor('home')[0].title), findsOneWidget);

    await t.tap(find.text(copy.skip));
    await t.pump(const Duration(milliseconds: 50));
    app.store.flush();
    expect(HuhuTour.I.active, isFalse);
    expect(HuhuTour.I.isSeen(app, 'home'), isTrue);
  });

  // audit 28 Dec 2026: on a small phone with large text, or lying down, the card ran over its edge and its buttons
  // were out of reach, for learners who come from an older version (they meet the tours)
  for (final (name, size, fs, lang) in const [
    ('small', Size(360, 640), 1.6, 'vi'),
    ('low', Size(892, 412), 1.6, 'th'),
    ('low-id', Size(720, 360), 1.0, 'id'),
    ('en', Size(360, 680), 1.0, 'en'),
  ]) {
    testWidgets('every step of every tour can be read and answered: $name', (t) async {
      await t.runAsync(() async {
        await loadFonts();
        await bootApp({...sample(), 'xc_onb': '1'}, lang: lang);
      });
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      t.platformDispatcher.textScaleFactorTestValue = fs;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await t.pumpWidget(const XueCiApp());
      Future<void> wait([int n = 14]) async {
        for (var i = 0; i < n; i++) {
          await t.pump(const Duration(milliseconds: 60));
        }
      }

      await wait();
      final copy = HuhuTourCopy(lang);
      for (final (id, screen) in const [
        ('home', 'home'), ('bct', 'home'), ('syllabus', 'syllabus'), ('laoshi', 'laoshi'), ('hskk', 'hskk'), ('exam', 'exam'), ('stats', 'soul'),
      ]) {
        app.setStudy(id == 'bct' ? 'bct' : 'hsk');
        app.go(screen);
        await wait(30);
        expect(HuhuTour.I.start(app, id, force: true), isTrue);
        await wait();
        final n = copy.stepsFor(id).length;
        for (var i = 0; i < n; i++) {
          final last = find.text(i == n - 1 ? copy.done : copy.next).hitTestable();
          expect(last, findsOneWidget, reason: '$id step $i');
          expect(find.text(copy.skip).hitTestable(), findsOneWidget, reason: '$id step $i');
          if (autoUpdateGoldenFiles && i == 1) await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/tour-$name-$id.png'));
          await t.tap(last);
          await wait(12);
        }
        expect(HuhuTour.I.active, isFalse);
      }
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 30));
    });
  }
}
