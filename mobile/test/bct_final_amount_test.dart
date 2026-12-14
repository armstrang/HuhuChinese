import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:xueci/app/talk/dialog.dart';
import 'package:xueci/app/talk/nlu.dart';
import 'package:xueci/app/talk/recognition.dart';
import 'package:xueci/app/talk/practice.dart';

void main() {
  test('BCT checks the final amount and complete currency across formats', () {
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
        final score = d.turnScore(r.text, r.frames);
        d.reply(r.text, r.frames);
        expect(d.st.end == 'good', expected, reason: v);
        expect(score >= 8, expected, reason: v);
      }
    }

    batch('可以，批发价是每件二十元。', [
      for (final val in [
        '二十元',
        '20元',
        '２０元',
        '20.00元',
        '20.0元',
        '二十点零元',
        '二十块钱',
      ])
        (true, '可以，批发价是每件$val。'),
      for (final val in [
        '二十一元',
        '1.20元',
        '20.50元',
        '二十元五角',
        '二十元一分',
        '20元5角',
        '120元',
        '1.20万元',
      ])
        (false, '可以，批发价是每件$val。'),
    ]);
    batch('您好，二十箱有现货。', [
      (true, '您好，二十箱有现货。'),
      (false, '您好，十箱有现货。'),
      (true, '您好，十箱有现货，说错了，其实是二十箱。'),
      (false, '您好，二十箱有现货，说错了，其实是十箱。'),
      (true, '您好，十箱有现货，不对，是二十箱有现货。'),
      (false, '您好，二十箱有现货，不对，是十箱有现货。'),
      (true, '您好，不是十箱，是二十箱有现货。'),
      (false, '您好，不是二十箱，是十箱有现货。'),
    ]);
  });
}
