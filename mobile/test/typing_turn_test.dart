// QA's small keyboard faults of 29 Dec 2026 (K1, K2, K5, K6, K7): what is heard, asked or found stays in sight over the
// keyboard, and turning the phone while typing takes neither the text nor the keyboard away.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/dikte.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/app/paper.dart';
import 'package:xueci/ui/dikte_view.dart' show dikteSeed;
import 'package:xueci/ui/ear_screen.dart' show earMode;
import 'package:xueci/ui/glass.dart' show Press;
import 'package:xueci/ui/me_setup.dart';
import 'package:xueci/ui/paper.dart' show PaperScreen;
import 'package:xueci/ui/practice_kit.dart' show PlayDisc;
import 'package:xueci/ui/shell.dart';
import 'package:xueci/ui/splash.dart';
import 'package:xueci/ui/word_list.dart' show WordLine;

import 'screens_test.dart' show bootApp, loadFonts, sample;

const _up = Size(360, 640), _lying = Size(640, 360);

Future<void> _st(WidgetTester t, [int n = 6]) async {
  for (var i = 0; i < n; i++) {
    await t.pump(const Duration(milliseconds: 200));
  }
}

void _hold(WidgetTester t, Size s, double kb) {
  t.view.physicalSize = s * 2;
  t.view.padding = const FakeViewPadding(top: 48);
  t.view.viewInsets = FakeViewPadding(bottom: kb * 2);
}

Future<void> _open(WidgetTester t, Size s, double fs, {Future<void> Function()? before}) async {
  await t.runAsync(() async {
    await bootApp({...sample(), 'xc_onb': '1', 'hsk16_theme': '"light"'}, lang: 'id');
    await before?.call();
  });
  app.ttsTest = true;
  Native.I.ttsTest = 'ready';
  app.note['back'] = app.lm.today(); // no "welcome back" over it
  t.view.devicePixelRatio = 2;
  _hold(t, s, 0);
  t.platformDispatcher.textScaleFactorTestValue = fs;
  addTearDown(() {
    t.view.reset();
    t.platformDispatcher.clearAllTestValues();
  });
  await t.pumpWidget(const XueCiApp());
  await _st(t);
}

final _field = find.byType(EditableText);

/// the keyboard rises step by step, as on a phone
Future<void> _keyboard(WidgetTester t, Size s, double kb) async {
  await t.showKeyboard(_field.first);
  for (var k = 1; k < 6; k++) {
    _hold(t, s, kb / 5 * k);
    await t.pump(const Duration(milliseconds: 60));
  }
  await _st(t);
  expect(t.testTextInput.isVisible, isTrue, reason: 'the keyboard stays');
}

Future<void> _end(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 10));
}

/// an essay's words are drawn by chance: its picture is only written (--update-goldens), never compared
Future<void> _shot(String n) async {
  if (n.startsWith('es-') && !autoUpdateGoldenFiles) return;
  await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/tt-$n.png'));
}

void main() {
  setUpAll(() async {
    splashOn = false;
    dikteSeed = 3;
    await loadFonts();
  });
  tearDownAll(() => Native.I.ttsTest = 'missing');

  for (final fs in [1.0, 1.6]) {
    for (final (n, s, kb) in [('up', _up, 290.0), ('lying', _lying, 200.0)]) {
      testWidgets('K2 dictation $n $fs: the recording and the field stand over the keyboard, also after turning', (t) async {
        await _open(t, s, fs, before: () async {
          await Dikte.load(app.bundle);
          await app.ensureDailyTalk();
        });
        earMode = 2;
        app.go('ear');
        await _st(t, 10);
        final go = find.ancestor(of: find.text(app.t.dkGo(dkRoundN)), matching: find.byType(Press)).last;
        t.widget<Press>(go).onTap!();
        await _st(t, 10);
        await _keyboard(t, s, kb);
        await t.enterText(_field.first, 'ni3');
        void seen(Size s, double kb) {
          final room = s.height - kb;
          for (final f in [find.byType(PlayDisc), _field.first]) {
            final r = t.getRect(f);
            expect(r.top >= 24 && r.bottom <= room, isTrue, reason: '$f $r in 24–$room');
          }
        }

        await _st(t);
        await _shot('dk-$n-$fs');
        seen(s, kb);
        final (s2, kb2) = n == 'up' ? (_lying, 200.0) : (_up, 290.0);
        _hold(t, s2, kb2);
        await _st(t);
        expect(t.testTextInput.isVisible, isTrue, reason: 'turned');
        expect(find.text('ni3'), findsOneWidget);
        seen(s2, kb2);
        expect(t.takeException(), isNull);
        await _end(t);
      });
    }

    testWidgets('K7, K5 word list $fs: a word that was found stands over the keyboard; turning keeps the keyboard', (t) async {
      await _open(t, _up, fs);
      app.go('list');
      await _st(t, 8);
      await _keyboard(t, _up, 290);
      await t.enterText(_field.first, 'peng');
      await _st(t, 8);
      await _shot('list-$fs');
      final f = t.getRect(_field.first), w = t.getRect(find.byType(WordLine).first);
      expect(f.top >= 24 + 48, isTrue, reason: 'field $f under the title');
      expect(w.top + 60 * fs <= 640 - 290, isTrue, reason: 'first word $w');
      expect(t.testTextInput.isVisible, isTrue);
      _hold(t, _lying, 200);
      await _st(t);
      expect(t.testTextInput.isVisible, isTrue, reason: 'turned');
      expect(find.text('peng'), findsWidgets);
      await _end(t);
    });
  }

  testWidgets('K6 the name in the story: turning the phone keeps the name, the choice and the keyboard', (t) async {
    await _open(t, _up, 1);
    openMeSheet(navKey.currentContext!);
    await _st(t, 8);
    await t.tap(find.text(app.t.meFemale));
    await _st(t);
    await Scrollable.ensureVisible(t.element(_field.first), alignment: .5);
    await _st(t);
    await _keyboard(t, _up, 290);
    await t.enterText(_field.first, 'Sari');
    await _st(t);
    _hold(t, _lying, 200);
    await _st(t);
    expect(find.text('Sari'), findsWidgets);
    expect(t.testTextInput.isVisible, isTrue, reason: 'turned');
    await _shot('me-lying');
    _hold(t, _up, 290);
    await _st(t);
    expect(find.text('Sari'), findsWidgets);
    expect(t.takeException(), isNull);
    await _end(t);
  });

  for (final (n, s, kb) in [('393', const Size(393, 851), 290.0), ('412', const Size(412, 892), 300.0)]) {
    for (final lv in [5, 6, 102]) {
      testWidgets('K1 essay, level $lv on a $n phone: the task stays over the field while writing', (t) async {
        MockBank.testBank = MockBank.parse(File('assets/data/mock.json').readAsStringSync());
        await _open(t, s, 1);
        app.startPaper(lv);
        await _st(t, 8);
        final st = t.state(find.byType(PaperScreen)) as dynamic;
        for (final b in [app.t.mkStart, app.t.mkPartGo]) {
          await t.tap(find.text(b).last, warnIfMissed: false);
          await _st(t);
        }
        // straight to the first essay
        final r = st.run as PaperRun;
        r.si = r.secs.length - 1;
        r.pi = r.secs[r.si].pages.indexWhere((p) => p.u.k == 'es' || p.u.k == 'el');
        // ignore: invalid_use_of_protected_member
        (st as State).setState(() {});
        await _st(t, 6);
        final u = r.page.u;
        await _keyboard(t, s, kb);
        await t.enterText(_field.first, '我觉得这件事很重要。' * 8);
        await _st(t);
        await _shot('es-$lv-$n');
        final asked = u.words.isEmpty ? find.text(u.ask) : find.text(u.words.first);
        final q = t.getRect(asked.first);
        expect(q.top >= 24 && q.top < s.height - kb - 40, isTrue, reason: 'asked $q');
        expect(t.testTextInput.isVisible, isTrue);
        expect(t.takeException(), isNull);
        await _end(t);
      });
    }
  }
}
