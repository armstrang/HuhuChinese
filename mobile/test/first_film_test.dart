// A film of a learner's first minutes for Josh to judge before a build (FILM=1; frames, sounds and touches into
// test/preview/first/, not committed; joined with ffmpeg).
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/first_steps.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/ui/first_lesson.dart';
import 'package:xueci/ui/shell.dart';
import 'package:xueci/ui/tone_line.dart';

import 'screens_test.dart' show bootApp, loadFonts;

void main() {
  setUpAll(loadFonts);

  testWidgets('the first minutes', skip: Platform.environment['FILM'] == null, timeout: const Timeout(Duration(minutes: 20)), (t) async {
    final len = (json.decode(Platform.environment['FILM_LEN']!) as Map).cast<String, num>();
    final log = <List<Object>>[];
    var n = 0;
    await t.runAsync(() async {
      await bootApp({'hsk16_theme': '"light"'}, lang: 'id');
      await app.loadStrokes();
    });
    Native.androidTest = true;
    Native.callTest = (m, a) async {
      if (m != 'voicePlay') return null;
      final name = ((a as Map)['name'] as String).substring(6);
      log.add([n, 'say', name]);
      await Future<void>.delayed(Duration(milliseconds: (len[name]! * 1000).round()));
      return true;
    };
    addTearDown(() {
      Native.callTest = null;
      Native.androidTest = null;
    });
    t.view.physicalSize = const Size(412, 892) * 1.6;
    t.view.devicePixelRatio = 1.6;
    addTearDown(t.view.reset);
    app.deviceCores = 8;
    Future<void> film(double s) async {
      for (var i = 0; i < s * 30; i++) {
        await t.pump(const Duration(microseconds: 33333));
        await expectLater(find.byType(XueCiApp), matchesGoldenFile('preview/first/f${(n++).toString().padLeft(4, '0')}.png'));
      }
    }

    Future<void> tap(Finder f, double after) async {
      final o = t.getCenter(f.hitTestable().last);
      log.add([n, 'tap', o.dx, o.dy]);
      await film(.12);
      await t.tapAt(o);
      await film(after);
    }

    Future<void> trace(int tone) async {
      final r = t.getRect(find.byType(ToneTrace));
      Offset at(double u) => Offset(r.left + 16 + u * (r.width - 32), r.top + 16 + toneAt(tone, u) * (r.height - 32));
      final g = await t.startGesture(at(.02));
      for (var k = 0; k <= 26; k++) {
        final o = at(.02 + .97 * k / 26);
        await g.moveTo(o);
        log.add([n, 'move', o.dx, o.dy]);
        await film(1 / 30);
      }
      await g.up();
      await film(1.7);
    }

    final c = app.first;
    await t.pumpWidget(const XueCiApp());
    await film(3.2);
    await tap(find.text(c.never), 2.6);
    await tap(find.text(c.bye), 1.9);
    await tap(find.text(c.hello), 2.4);
    await tap(find.text(c.go), 2.4);
    final s = t.state<FirstLessonPageState>(find.byType(FirstLessonPage));
    s.jump(0, 2);
    await film(2.4);
    await tap(find.text(c.thanks), 2.2);
    s.jump(0, 5);
    await film(2.0);
    for (final zh in ['你好', '谢谢', '再见']) {
      await tap(find.bySemanticsLabel(RegExp('^$zh, ')), 3.6);
    }
    await tap(find.text(c.go), 3.0);
    s.jump(1, 0);
    await film(2.2);
    await trace(1);
    await tap(find.text(c.go), 2.4);
    await trace(4);
    await tap(find.text(c.go), 2.0);
    await tap(find.text('4 · ${c.toneName(4)}'), 2.0);
    s.jump(4, 0);
    await film(4.0);
    await tap(find.text(c.go), 4.0);
    s.jump(4, 7);
    await film(3.6);
    await tap(find.text(app.first.rest[0].toUpperCase() + app.first.rest.substring(1)), 2.6);
    s.jump(0, 99);
    await film(.6);
    await tap(find.text(c.enough), 1.4);
    await tap(find.text(c.save), 2.2);
    await tap(find.text(c.more), 2.2);
    File('test/preview/first/log.json').writeAsStringSync(json.encode(log));
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 100));
  });
}
