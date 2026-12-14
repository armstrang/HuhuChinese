import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:xueci/app/talk/dialog.dart';
import 'package:xueci/app/talk/nlu.dart';
import 'package:xueci/app/talk/practice.dart';
import 'package:xueci/app/talk/recognition.dart';

// QA M6/N3/N4 (14 Dec 2026): 还是 meaning "still" is not a choice, 一块儿 is not one yuan, 两万三千五 is 23500.
void main() {
  test('readNumber: a bare last digit belongs to the unit before it', () {
    for (final (s, v) in [
      ('两万三千五', 23500), ('三千五', 3500), ('两万五', 25000), ('一万二', 12000), ('三百五', 350),
      ('一千二百五', 1250), ('十五', 15), ('二十五', 25), ('一百零五', 105), ('两万零五', 20005),
      ('三百二十五', 325), ('二十五万', 250000), ('三千五百', 3500), ('一百', 100), ('八五', 85),
    ]) {
      expect(TalkNlu.readNumber(s), v, reason: s);
    }
  });

  test('BCT practice: 还是 as "still" passes, a real choice still fails', () {
    final scenarios = <String, Scenario>{};
    for (int seed = 0; seed < 30; seed++) {
      for (final (s, _) in practicePool(PracticeLevel.a, Random(seed))) {
        if (s.practice != null) scenarios[s.practice!.example.zh] = s;
      }
    }
    final nlu = TalkNlu();
    void batch(String key, List<(bool, String)> entries) {
      final s = scenarios[key]!;
      for (final (expected, v) in entries) {
        final d = TalkDialog(s, forwardOnly: true)..open();
        final r = readTalkSpeech(nlu, d, [v]).primary;
        d.reply(r.text, r.frames);
        expect(d.st.end == 'good', expected, reason: v);
      }
    }

    batch('您好，二十箱有现货。', [
      (true, '还是老样子，二十箱有现货，三天内发货。'),
      (true, '您好，还是二十箱有现货。'),
      (false, '您好，二十箱还是三十箱有现货？'),
      (false, '您好，二十箱，还是三十箱有现货？'),
      (false, '您好，十箱或者二十箱有现货。'),
      (false, '您好，二十箱或三十箱有现货，三天内发货。'),
    ]);
    batch('可以，批发价是每件二十元。', [
      (true, '批发价还是每件二十元，五百件起订'),
      (true, '可以，我们一块儿定下来，批发价是每件二十元。'),
      (false, '可以，批发价是每件二十元还是二十五元？'),
      (false, '可以，批发价是每件二十元或者二十五元。'),
    ]);
  });
}
