// Home's endless loops (breathing circle, breakthrough glow) sleep 90 s after the last touch, like the qi field.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/data/json_off.dart';
import 'package:xueci/ui/fx.dart';

void main() {
  testWidgets('an idle loop stops after the last touch and a touch starts it again', (t) async {
    final c = AnimationController(vsync: const TestVSync(), duration: const Duration(seconds: 2));
    final loop = IdleLoop(c, rest: .5);
    loop.want(true);
    expect(c.isAnimating, isTrue);
    await t.pump(const Duration(seconds: 60));
    expect(c.isAnimating, isTrue);
    await t.pump(const Duration(seconds: 31));
    expect(c.isAnimating, isFalse);
    expect(c.value, .5);
    fxWake.value++;
    expect(c.isAnimating, isTrue);
    loop.want(false);
    expect(c.isAnimating, isFalse);
    fxWake.value++; // not wanted: a touch does not start it
    expect(c.isAnimating, isFalse);
    loop.dispose();
    c.dispose();
  });

  test('big data files decode off the screen thread with the same result', () async {
    expect(await decodeJsonOff('{"a":[1,2,{"b":"学"}]}'), {
      'a': [1, 2, {'b': '学'}],
    });
    expect(await offThread(() => 6 * 7), 42);
  });
}
