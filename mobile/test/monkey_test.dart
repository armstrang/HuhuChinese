// A restless thumb (audit 27 Dec 2026): from four starting points it taps whatever can be tapped, goes back, scrolls,
// types, turns the phone, leaves the app and comes back. No exception, no overflow, never a page with nothing to touch.
// The walk is seeded, so a failure can be walked again: MONKEY=<seed> flutter test test/monkey_test.dart. GATE=1: a learner
// with every level open.
import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/ui/glass.dart' show Press;
import 'package:xueci/ui/shell.dart';

import 'screens_test.dart' show bootApp, clockMin, loadFonts, sample;

const _sizes = [Size(360, 640), Size(412, 892), Size(892, 412), Size(800, 1280)];

/// everything a finger can press on the screen now
List<Element> _targets() {
  final f = find.byWidgetPredicate(
    (w) =>
        w is Press && w.onTap != null ||
        w is GestureDetector && w.onTap != null ||
        w is TextButton && w.onPressed != null ||
        w is Switch && w.onChanged != null,
  );
  return f.hitTestable().evaluate().toList();
}

String _name(Element e) {
  final w = e.widget;
  if (w is Press && w.label != null) return w.label!;
  String? s;
  void look(Element x) {
    if (s != null) return;
    if (x.widget case final RichText r) s = r.text.toPlainText();
    x.visitChildren(look);
  }

  look(e);
  return '${w.runtimeType}:${s ?? '?'}'.replaceAll('\n', ' ');
}

/// a learner past the gate, with every level open (GATE=1 walks as one)
Map<String, String> pastGate([int r = 8]) {
  final at = clockMin - 1440 * 60;
  final lv = r > 9 ? 9 : r;
  return {
    ...sample(strong: true),
    'xc_onb': '1',
    'xc_lvl': '{"r":$r,"lv":$lv,"src":"bt","at":$at,"m":1,"pt":[$at],"gate":$at,"gs":$at,"hist":[[6,$at,"test"],[$r,$at,"bt"]]}',
  };
}

Future<List<String>> walk(WidgetTester t, int seed, int n) async {
  final r = math.Random(seed);
  final trail = <String>[], found = <String>[];
  final seen = <String>{};
  final old = FlutterError.onError;
  FlutterError.onError = (d) {
    final at = d.stack.toString().split('\n').where((l) => l.contains('package:xueci')).take(4).join(' < ');
    final more = RegExp(r'lib/ui/\S+\.dart:\d+').allMatches(d.toString()).map((m) => m[0]).take(1).join();
    final key = '${d.exceptionAsString().split('\n').first} | $at | $more';
    if (seen.add(key)) found.add('$key\n   after: ${trail.reversed.take(8).toList().reversed.join(' > ')}');
  };
  Future<void> wait(int k) async {
    for (var i = 0; i < k; i++) {
      await t.pump(const Duration(milliseconds: 60));
    }
  }

  void size(Size s, double fs) {
    t.view.physicalSize = s * 2;
    t.view.devicePixelRatio = 2;
    t.platformDispatcher.textScaleFactorTestValue = fs;
  }

  size(_sizes[seed % 2], seed % 3 == 0 ? 1.6 : 1);
  try {
    await t.pumpWidget(const XueCiApp());
    await wait(16);
    var empty = 0;
    for (var k = 0; k < n; k++) {
      final x = r.nextInt(100);
      final all = _targets();
      if (all.isEmpty) {
        if (++empty >= 60) {
          found.add('nothing to touch for a while on ${app.screen}\n   after: ${trail.reversed.take(8).toList().reversed.join(' > ')}');
          empty = 0;
          if (autoUpdateGoldenFiles) {
            await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/mk-empty-$seed-$k.png'));
          }
          unawaited(t.binding.handlePopRoute());
        }
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20))); // files being read
        await wait(6);
        continue;
      }
      empty = 0;
      if (x < 74) {
        final e = all[r.nextInt(all.length)];
        trail.add('${app.screen}/${_name(e)}');
        final b = e.renderObject! as RenderBox;
        if (Platform.environment['TRAIL'] != null) debugPrint(trail.last);
        await t.tapAt(b.localToGlobal(b.size.center(Offset.zero)));
        // sometimes a second tap at once
        if (x < 8) await t.tapAt(b.localToGlobal(b.size.center(Offset.zero)));
      } else if (x < 84) {
        trail.add('back');
        if (app.screen != 'home' || navKey.currentState!.canPop()) unawaited(t.binding.handlePopRoute());
      } else if (x < 91) {
        trail.add('drag');
        final v = t.view.physicalSize / t.view.devicePixelRatio;
        final g = await t.startGesture(Offset(v.width * (.2 + .6 * r.nextDouble()), v.height * .6));
        final d = r.nextBool() ? Offset(0, r.nextBool() ? -40 : 40) : Offset(r.nextBool() ? -30 : 30, 0);
        for (var i = 0; i < 6; i++) {
          await g.moveBy(d);
          await t.pump(const Duration(milliseconds: 16));
        }
        await g.up();
      } else if (x < 94) {
        final f = find.byType(EditableText).hitTestable();
        if (f.evaluate().isNotEmpty) {
          trail.add('type');
          await t.enterText(f.first, const ['ni3 hao3', '你好', 'a', '我想去北京。'][r.nextInt(4)]);
        }
      } else if (x < 96) {
        final s = _sizes[r.nextInt(_sizes.length)];
        final fs = r.nextInt(3) == 0 ? 1.6 : 1.0;
        trail.add('size ${s.width.round()}x${s.height.round()} $fs');
        size(s, fs);
      } else if (x < 98) {
        trail.add('leave and return');
        for (final s in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused, AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
          t.binding.handleAppLifecycleStateChanged(s);
        }
      } else if (x < 99) {
        final l = const ['id', 'en', 'th', 'vi'][r.nextInt(4)];
        // (nobody can change it under the open calendar, and Flutter's own date field breaks there)
        if (find.byType(DatePickerDialog).evaluate().isNotEmpty) continue;
        trail.add('lang $l');
        unawaited(app.setLang(l, silent: true));
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
      } else {
        // time for files to be read
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
      }
      await wait(2 + r.nextInt(9));
      if (k % 12 == 0) await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
    }
    await t.pumpWidget(const SizedBox());
    // (a theme picked in the last moment changes while the sun is down, then the sun comes up)
    await wait(60);
    await t.pump(const Duration(seconds: 30));
  } finally {
    FlutterError.onError = old;
  }
  return found;
}

void main() {
  setUpAll(() async {
    await loadFonts();
  });
  tearDown(() => Native.callTest = null);
  final one = int.tryParse(Platform.environment['MONKEY'] ?? '');
  final from = int.tryParse(Platform.environment['FROM'] ?? '') ?? 1;
  final many = int.tryParse(Platform.environment['MANY'] ?? '') ?? 8;
  final len = int.tryParse(Platform.environment['STEPS'] ?? '') ?? 260;
  final starts = <String, Map<String, String>>{
    'first start': {},
    'beginner': {'xc_onb': '1', 'xc_note': '{"bg":1,"gq":1,"sy":{"s0":["0","1","2","3","n0","n1","n2","n3","n4","n5"]}}'},
    'learner': {...sample(), 'xc_onb': '1'},
    'bct': {...sample(), 'xc_onb': '1', 'hsk16_ui': '{"sm":"bct"}'},
  };
  for (final s in one != null ? [one] : [for (var i = from; i < from + many; i++) i]) {
    final gate = Platform.environment['GATE'] == '1';
    final name = gate ? 'past the gate' : starts.keys.elementAt(s % 4);
    testWidgets('restless thumb $s, $name', (t) async {
      await t.runAsync(() async {
        rootBundle.clear(); // (a file still being read when the last walk ended would never arrive)
        await bootApp(gate ? pastGate(7 + s % 4) : starts[name]!, lang: const ['id', 'en', 'th', 'vi'][(s ~/ 4) % 4]);
        app.deviceCores = 8;
        if (gate) {
          expect(app.band, isTrue);
          app.setLevel(7 + s % 3);
        }
        await app.ensureGram();
        await app.ensureDailyTalk();
        Native.callTest = (m, a) async => switch (m) { 'voicePlay' || 'speak' => true, _ => null };
      });
      final bad = await walk(t, s, len);
      addTearDown(t.view.reset);
      expect(bad, isEmpty, reason: 'seed $s\n${bad.join('\n')}');
    }, timeout: const Timeout(Duration(minutes: 8)));
  }
}
