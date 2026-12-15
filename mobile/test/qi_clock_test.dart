// Audit 14 Dec (I8): the qi clock asks for about 30 frames a second while only the air moves, and every frame
// while the screen-change ink sweep plays.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/ui/glass.dart';
import 'package:xueci/ui/qi.dart';
import 'package:xueci/ui/theme.dart';

void main() {
  testWidgets('the air asks for ~30 frames a second; a sweep asks for every frame', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Th(
          p: Pal.lightP,
          acc: Colors.red,
          rc: Colors.red,
          low: false,
          full: true,
          fs: 1,
          child: const QiField(),
        ),
      ),
    );
    // let the ticker settle, then count frames over one second of 60 Hz vsyncs
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(microseconds: 16667));
    }
    var asked = 0;
    void count() => asked++;
    qiFastT.addListener(count);
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(microseconds: 16667));
    }
    expect(asked, inInclusiveRange(20, 40), reason: 'ambient frames in one second');
    qiSweep(Colors.black);
    asked = 0;
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(microseconds: 16667));
    }
    qiFastT.removeListener(count);
    expect(asked, greaterThanOrEqualTo(18), reason: 'the sweep runs every frame');
    await tester.pumpWidget(const SizedBox());
  });
}
