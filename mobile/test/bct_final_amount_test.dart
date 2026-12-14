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
      (false, '您好，十箱或者二十箱有现货。'),
      (false, '您好，十或二十箱有现货。'),
      (false, '您好，二十箱或十箱有现货。'),
      (false, '您好，不是二十箱而是十箱有现货。'),
      (true, '您好，不是十箱而是二十箱有现货。'),
      (true, '您好，十箱有现货，说错了，其实是二十箱。'),
      (false, '您好，二十箱有现货，说错了，其实是十箱。'),
      (true, '您好，十箱有现货，不对，是二十箱有现货。'),
      (false, '您好，二十箱有现货，不对，是十箱有现货。'),
      (true, '您好，不是十箱，是二十箱有现货。'),
      (false, '您好，不是二十箱，是十箱有现货。'),
    ]);
  });
  test('Short BCT practice rejects conflicting quantities in both levels', () {
    final catalog = <String, Scenario>{};
    for (final level in PracticeLevel.values) {
      for (int seed = 0; seed < 30; seed++) {
        for (final (scenario, _) in practicePool(level, Random(seed))) {
          final goal = scenario.practice;
          if (goal != null) {
            catalog['${scenario.id} ${goal.prompt.zh}'] = scenario;
          }
        }
      }
    }
    final quantity = RegExp(r'([零一二两三四五六七八九十百千万0-9]+)(箱|件|元|天|年)');
    final nlu = TalkNlu();
    var checked = 0;
    for (final s in catalog.values) {
      final t = s.practice!.example.zh;
      final matches = quantity.allMatches(t).toList();
      if (matches.length != 1) continue;
      final m = matches.single;
      final unit = m[2]!;
      final n = TalkNlu.readNumber(m[1]!)!.toInt();
      String replace(String x) => t.replaceRange(m.start, m.end, x + unit);
      final dialog = TalkDialog(s, forwardOnly: true)..open();
      expect(dialog.practiceAccepted(t), isTrue, reason: t);
      for (final number in ['17', '23', '十七', '二十三', '２３']) {
        final c = replace(number);
        if (TalkNlu.readNumber(number) == n) continue;
        expect(dialog.practiceAccepted(c), isFalse, reason: c);
        for (final pair in [
          [c, t],
          [t, c],
        ]) {
          expect(
            readTalkSpeech(nlu, dialog, pair).alternative,
            isNotNull,
            reason: '$pair',
          );
        }
      }
      final wrong = <String>[];
      if (unit == '元') {
        wrong.addAll([
          replace('1.$n'),
          replace('$n万'),
          t.replaceFirst('元', '元五角'),
        ]);
      } else if (unit == '箱' || unit == '件') {
        wrong.addAll([
          replace('17$unit或$n'),
          t.replaceFirst('。', '，说错了，其实只有十$unit。'),
        ]);
      }
      for (final v in wrong) {
        final d = TalkDialog(s, forwardOnly: true)..open();
        final r = readTalkSpeech(nlu, d, [v]).primary;
        expect(d.turnScore(r.text, r.frames), lessThan(8), reason: v);
        d.reply(r.text, r.frames);
        expect(d.st.end, isNot('good'), reason: v);
        checked++;
      }
    }
    expect(checked, greaterThanOrEqualTo(46));
  });
}
