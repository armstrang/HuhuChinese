// Round 9 (15 Dec 2026): about forty core screens compared with reference images, so a change nobody meant to make
// shows up in CI. The other screenshot tests keep making pictures to look at (`--update-goldens`) and compare nothing.
//
// The references live on the branch goldens-ref, never in main's history. CI's workflow "Refresh goldens" makes them
// on CI's own machine (same Flutter, same fonts) and pushes that branch; flutter.yml then checks them out into
// test/golden_ref/ and runs `flutter test --tags golden` without --update-goldens. Without references the file skips.
// A picture may differ in up to 0.1 % of its pixels (two local runs matched exactly; a 1 pt larger greeting moved
// 0.2-1 % of Home and its sheets and failed them all); beyond that the test fails and leaves the
// before/after/diff images in test/failures/.
//
// Kept still: the clock (screens_test's 19 Oct 2026, 09:00 UTC), the fonts (loaded from assets), the living layer
// (qiOn off), blur and the device (8 cores, so effects stay full). Pictures are drawn at 1× to stay small.
@Tags(['golden'])
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/ui/shell.dart';

import 'screens_test.dart' show bootApp, loadFonts, sample;

const _ref = 'test/golden_ref';
const _tolerance = .001; // a fraction of the pixels

class _Tolerant extends LocalFileComparator {
  _Tolerant(super.testFile);
  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final r = await GoldenFileComparator.compareLists(imageBytes, await getGoldenBytes(golden));
    if (r.passed || (r.diffPercent <= _tolerance && r.diffs != null)) {
      r.dispose();
      return true;
    }
    final err = await generateFailureOutput(r, golden, basedir);
    r.dispose();
    throw FlutterError(err);
  }
}

typedef _Case = ({
  String name,
  Map<String, String> saved,
  String lang,
  Size size,
  double fs,
  Future<void> Function()? prep,
  void Function()? before,
  void Function(BuildContext)? sheet,
});

_Case _c(
  String name, {
  Map<String, String>? saved,
  String lang = 'id',
  Size size = const Size(412, 892),
  double fs = 1,
  Future<void> Function()? prep,
  void Function()? before,
  void Function(BuildContext)? sheet,
}) => (name: name, saved: saved ?? sample(), lang: lang, size: size, fs: fs, prep: prep, before: before, sheet: sheet);

Map<String, String> _th(String theme, [Map<String, String>? base]) => {...(base ?? sample()), 'hsk16_theme': '"$theme"', 'xc_onb': '1'};

final _cases = <_Case>[
  // Home in every painting, a small phone, large text, a tablet, a new learner
  _c('home-new-light', saved: {'hsk16_theme': '"light"', 'xc_onb': '1'}, lang: 'en'),
  _c('home-light', saved: _th('light')),
  _c('home-sore', saved: _th('sore')),
  _c('home-dark', saved: _th('dark')),
  _c('home-giok', saved: _th('giok')),
  _c('home-giokm', saved: _th('giokm')),
  _c('home-black-small-th', saved: _th('black'), lang: 'th', size: const Size(360, 680)),
  _c('home-bigtext-vi', saved: _th('light'), lang: 'vi', size: const Size(360, 760), fs: 1.6),
  _c('home-tablet', saved: _th('light'), size: const Size(800, 1280)),
  // study
  _c('list', saved: _th('dark'), before: () => app.go('list')),
  _c('list-light', saved: _th('light'), before: () => app.go('list')),
  _c('card-front', saved: _th('light'), before: () => app.go('card')),
  for (final q in ['m', 's', 'c', 't', 'f'])
    _c('quiz-$q', saved: {..._th('dark'), 'hsk16_ui': '{"level":2,"qt":"$q"}'}, before: () => app.go('quiz')),
  _c('grammar-list', saved: _th('light'), size: const Size(412, 1300), before: () {
    app.gramLevel = 2;
    app.go('grammar');
  }),
  _c('grammar-point', saved: _th('light'), size: const Size(412, 1300), before: () {
    app.gramLevel = 1;
    app.gramPoint = '1-037';
    app.go('grammar');
  }),
  _c('syllabus', saved: _th('light'), size: const Size(412, 1300), before: () => app.go('syllabus')),
  _c('laoshi', saved: _th('light'), before: () => app.go('laoshi')),
  _c('ear', saved: _th('light'), before: () => app.go('ear')),
  // progress
  _c('stats', saved: _th('dark'), before: () => app.go('stats')),
  _c('soul', saved: _th('dark'), size: const Size(412, 1400), before: () => app.go('soul')),
  _c('soul-light', saved: _th('light'), size: const Size(412, 1400), before: () => app.go('soul')),
  _c('koleksi', saved: _th('light'), size: const Size(412, 1300), before: () => app.go('koleksi')),
  // tests
  _c('exam', saved: _th('dark'), before: () => app.go('exam')),
  _c('exam-light', saved: _th('light'), before: () => app.go('exam')),
  _c('hskk', saved: _th('dark'), prep: () => app.loadSpk(), before: () => app.go('hskk')),
  _c('hskk-light', saved: _th('light'), prep: () => app.loadSpk(), before: () => app.go('hskk')),
  _c('mock-intro', saved: {..._th('dark'), 'hsk16_ui': '{"level":3,"qt":"mock"}'}, before: () => app.go('quiz')),
  _c('placement-intro', saved: {'hsk16_theme': '"light"', 'xc_onb': '1'}, before: () => app.go('placement')),
  _c('bt-intro', saved: _th('dark', sample(strong: true)), size: const Size(412, 1100), before: () => app.go('bt')),
  // sheets
  _c('sheet-realm', saved: _th('dark'), sheet: (c) => app.openRealm!(c)),
  _c('sheet-settings', saved: _th('dark'), size: const Size(412, 1400), sheet: (c) => app.openSettings!(c)),
  _c('sheet-settings-light', saved: _th('light'), size: const Size(412, 1400), sheet: (c) => app.openSettings!(c)),
  _c('sheet-goal', saved: _th('dark'), size: const Size(412, 1400), sheet: (c) => app.openGoal!(c, false)),
  _c('sheet-streak', saved: _th('dark'), size: const Size(412, 1400), sheet: (c) => app.openStreak!(c)),
  _c('sheet-donate', saved: _th('dark'), size: const Size(412, 1400), sheet: (c) => app.openDonate!(c)),
  _c('sheet-backup', saved: _th('light'), size: const Size(412, 1400), sheet: (c) => app.openBackupSheet!(c)),
  // English and Thai text on the busiest screen
  _c('home-en', saved: _th('light'), lang: 'en'),
  _c('exam-th', saved: _th('light'), lang: 'th', before: () => app.go('exam')),
];

void main() {
  final dir = Directory(_ref);
  final hasRef = dir.existsSync() && dir.listSync().any((f) => f.path.endsWith('.png'));
  final skip = hasRef || autoUpdateGoldenFiles ? null : 'no reference images in $_ref (CI: branch goldens-ref)';

  setUpAll(() async {
    await loadFonts();
    final base = (goldenFileComparator as LocalFileComparator).basedir;
    goldenFileComparator = _Tolerant(base.resolve('golden_core_test.dart'));
  });

  test('the reference set is the one this file draws', () {
    if (!hasRef || autoUpdateGoldenFiles) return;
    final want = {for (final c in _cases) '${c.name}.png'};
    final have = {for (final f in dir.listSync()) f.uri.pathSegments.last}..removeWhere((n) => !n.endsWith('.png'));
    expect(have.difference(want), isEmpty, reason: 'references nobody draws: run "Refresh goldens"');
    expect(want.difference(have), isEmpty, reason: 'screens without a reference: run "Refresh goldens"');
  }, skip: skip);

  for (final c in _cases) {
    testWidgets('golden ${c.name}', skip: skip != null, (t) async {
      await t.runAsync(() async {
        await bootApp(c.saved, lang: c.lang);
        await c.prep?.call();
      });
      t.view.physicalSize = c.size;
      t.view.devicePixelRatio = 1;
      t.platformDispatcher.textScaleFactorTestValue = c.fs;
      app.deviceCores = 8;
      c.before?.call();
      await t.pumpWidget(const XueCiApp());
      await t.pump(const Duration(milliseconds: 600));
      if (c.sheet != null) {
        c.sheet!(navKey.currentContext!);
        await t.pump(const Duration(milliseconds: 100));
      }
      // the pictures are read off the disk beside the test's clock: wait for them, or a badge is there in one run and
      // missing in the next
      await t.runAsync(() async {
        for (final e in find.byType(Image).evaluate().toList()) {
          await precacheImage((e.widget as Image).image, e);
        }
      });
      await t.pump(const Duration(milliseconds: 700));
      await expectLater(find.byType(XueCiApp), matchesGoldenFile('golden_ref/${c.name}.png'));
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 8));
      t.platformDispatcher.clearTextScaleFactorTestValue();
      t.view.reset();
    });
  }
}
