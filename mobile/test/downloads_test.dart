// Downloads (Josh, 27 Dec 2026): the small button under Settings on Home, the sheet with what is still to come, the
// question about mobile data, the phone's Mandarin voice. Screenshots -> test/goldens/dl-* (not committed: look at them).
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/downloads.dart';
import 'package:xueci/app/downloads_i18n.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/ui/downloads.dart';
import 'package:xueci/ui/home_scene.dart' show HuhuBubble;
import 'package:xueci/ui/shell.dart';

import 'dna_test.dart' show close, open, steps;
import 'flat_screens_test.dart' show allLooks;
import 'peta_bab_test.dart' show boot;
import 'screens_test.dart' show loadFonts;

const mb = 1000000;
final calls = <(String, Object?)>[];
bool metered = false;
String tts = 'ready';
Map<String, Map<String, Object>> phone = {};

Map<String, Object> pk(String n, String s, {int d = 0, int t = 0, String e = ''}) => {'n': n, 's': s, 'd': d * mb, 't': t * mb, 'e': e};
void fresh({String voice = 'idle', String art = 'idle', String asr = 'idle'}) =>
    phone = {'voice': pk('voice', voice, t: 50), 'art': pk('art', art, t: 16), 'asr': pk('asr', asr, t: 60)};

/// Android tells of a change, as MainActivity does
Future<void> ev(WidgetTester t, Map<String, Object> p) async {
  phone[p['n'] as String] = p;
  Native.I.packEv!(p);
  await steps(t, 6);
}

void main() {
  setUpAll(loadFonts);
  setUp(() {
    calls.clear();
    metered = false;
    tts = 'ready';
    fresh();
    Downloads.I.reset();
    Native.androidTest = true;
    Native.I.ttsTest = tts;
    Native.callTest = (m, a) async {
      if (m.startsWith('pack')) calls.add((m, a));
      return switch (m) {
        'packStatus' => json.encode({'metered': metered, 'packs': [for (final i in Downloads.ids) phone[i]]}),
        'ttsStatus' => tts,
        _ => null,
      };
    };
  });
  tearDown(() {
    Native.androidTest = null;
    Native.callTest = null;
    Native.I.ttsTest = 'missing';
    Downloads.I.reset();
  });

  final c = const DownloadsCopy('id');
  Future<void> home(WidgetTester t, {String ui = '"light"', Size size = const Size(393, 852), double scale = 1, String lang = 'id', String to = 'home'}) async {
    await boot(t, ui: ui, lang: lang);
    Native.I.ttsTest = tts;
    await open(t, size, scale, () => app.go(to));
    await steps(t, 10);
  }

  Future<void> sheet(WidgetTester t) async {
    await t.tap(find.byType(DownloadBtn));
    await steps(t, 16);
  }

  Future<void> snap(WidgetTester t, String n) async {
    await t.runAsync(() => Future.delayed(const Duration(milliseconds: 60)));
    app.toastV.value = null;
    await steps(t, 8);
    expect(t.takeException(), isNull);
    await expectLater(find.byType(XueCiApp), matchesGoldenFile('goldens/dl-$n.png'));
  }

  testWidgets('the button is there while something is missing, and goes when all has come', (t) async {
    await home(t);
    expect(find.bySemanticsLabel('Unduhan, 3 belum ada'), findsOneWidget);
    expect(t.getSize(find.byType(DownloadBtn)), const Size(48, 48));
    await ev(t, pk('voice', 'dl', d: 25, t: 50));
    expect(find.bySemanticsLabel('Unduhan, 50%'), findsOneWidget);
    for (final n in Downloads.ids) {
      await ev(t, pk(n, 'here'));
    }
    expect(t.getSize(find.byType(DownloadBtn)), Size.zero);
    await close(t);
  });

  testWidgets('an APK that carries everything shows no button; only a missing voice brings it', (t) async {
    fresh(voice: 'here', art: 'here', asr: 'here');
    await home(t);
    expect(t.getSize(find.byType(DownloadBtn)), Size.zero);
    tts = 'none';
    await t.runAsync(() => Native.I.ttsStatus());
    app.changed();
    await steps(t, 4);
    expect(find.bySemanticsLabel('Unduhan, 1 belum ada'), findsOneWidget);
    await sheet(t);
    expect(find.text(c.subVoice), findsOneWidget);
    await t.tap(find.text(c.install));
    await steps(t, 24);
    expect(find.text(app.t.ttsAskT), findsOneWidget);
    await close(t);
  });

  testWidgets('packs this install cannot have are not listed', (t) async {
    fresh(voice: 'none', art: 'none', asr: 'none');
    await home(t);
    expect(t.getSize(find.byType(DownloadBtn)), Size.zero);
    expect(Downloads.I.packs, isEmpty);
    // and the sheet never says that everything is there
    expect(Downloads.I.complete, isFalse);
    expect(downloadsState(), '');
    await close(t);
  });

  testWidgets('on Wi-Fi one tap gets all of it, one by one works too', (t) async {
    await home(t);
    await sheet(t);
    calls.clear();
    await t.tap(find.text(c.all(126)));
    await steps(t, 8);
    expect(calls.last.$1, 'packFetch');
    expect(calls.last.$2, {'ids': Downloads.ids, 'data': false});
    await ev(t, pk('voice', 'dl', d: 21, t: 50));
    expect(find.text(c.of(21, 50)), findsOneWidget);
    await t.tap(find.text(c.stop));
    await steps(t, 4);
    expect(calls.last.$1, 'packCancel');
    expect(calls.last.$2, ['voice']);
    await close(t);
  });

  testWidgets('off Wi-Fi nothing starts before the answer', (t) async {
    metered = true;
    await home(t);
    await sheet(t);
    calls.clear();
    await t.tap(find.text(c.all(126)));
    await steps(t, 10);
    expect([for (final x in calls) x.$1], isNot(contains('packFetch')));
    expect(find.text(c.askD(126)), findsOneWidget);
    await t.tap(find.text(c.askWait));
    await steps(t, 8);
    expect(calls.last.$2, {'ids': Downloads.ids, 'data': false});
    for (final n in Downloads.ids) {
      await ev(t, pk(n, 'wait'));
    }
    expect(find.textContaining(c.waits), findsNWidgets(3));
    // changed their mind: now, with mobile data
    await t.tap(find.text(c.askNow));
    await steps(t, 4);
    expect(calls.last.$2, {'ids': Downloads.ids, 'data': true});
    await close(t);
  });

  testWidgets('a failed one says why and can be tried again', (t) async {
    fresh(voice: 'here', asr: 'here');
    await home(t);
    await sheet(t);
    await ev(t, pk('art', 'fail', e: 'full'));
    expect(find.text(c.failed('full')), findsOneWidget);
    await t.tap(find.text(c.again));
    await steps(t, 8);
    expect(calls.last.$2, {'ids': ['art'], 'data': false});
    await close(t);
  });

  testWidgets('Settings keeps a way in when nothing is missing', (t) async {
    fresh(voice: 'here', art: 'here', asr: 'here');
    await home(t, to: 'settings');
    await t.runAsync(Downloads.I.refresh);
    await steps(t, 4);
    await t.scrollUntilVisible(find.text(c.title), 200, scrollable: find.byType(Scrollable).first);
    await steps(t, 4);
    await t.tap(find.text(c.title));
    await steps(t, 16);
    expect(find.text(c.subAll), findsOneWidget);
    expect(find.text(c.here), findsWidgets);
    await close(t);
  });

  test('a pack that arrives tells whoever reads it, once', () async {
    final seen = <String>[];
    final old = Downloads.I.onHere;
    Downloads.I.onHere = seen.add;
    await Downloads.I.refresh();
    Native.I.packEv!(pk('art', 'dl', d: 4, t: 16));
    expect(Downloads.I.progress, .25);
    Native.I.packEv!(pk('art', 'here'));
    Native.I.packEv!(pk('art', 'here'));
    expect(seen, ['art']);
    expect(Downloads.I.progress, isNull);
    expect(Downloads.I.packs[1].mb, 16);
    Downloads.I.onHere = old;
  });

  for (final (name, ui, size, scale) in allLooks) {
    final lang = switch (name) { 'small' => 'vi', 'dark' => 'th', 'tablet' => 'en', _ => 'id' };
    testWidgets('looks $name', (t) async {
      tts = 'none';
      await home(t, ui: ui, size: size, scale: scale, lang: lang);
      await snap(t, 'home-$name');
      final btn = t.getRect(find.byType(DownloadBtn));
      final say = find.byType(HuhuBubble);
      if (say.evaluate().isNotEmpty) expect(btn.overlaps(t.getRect(say)), isFalse, reason: 'over Huhu\'s bubble');
      await sheet(t);
      await snap(t, 'list-$name');
      await ev(t, pk('voice', 'dl', d: 21, t: 50));
      await ev(t, pk('art', 'here'));
      await ev(t, pk('asr', 'fail', e: 'net'));
      await snap(t, 'busy-$name');
      metered = true;
      final k = DownloadsCopy(lang);
      await t.ensureVisible(find.text(k.again));
      await steps(t, 4);
      await t.tap(find.text(k.again));
      await steps(t, 12);
      await snap(t, 'data-$name');
      Navigator.of(navKey.currentContext!).pop();
      await steps(t, 16);
      app.study = 'bct';
      await t.runAsync(() => app.ensureBct());
      app.changed();
      await steps(t, 12);
      await snap(t, 'bct-$name');
      await close(t);
    });
  }
}
