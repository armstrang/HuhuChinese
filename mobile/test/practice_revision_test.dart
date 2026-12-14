import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:xueci/app/talk/dialog.dart';
import 'package:xueci/app/talk/nlu.dart';
import 'package:xueci/app/talk/recognition.dart';
import 'package:xueci/app/talk/practice.dart';

void main() {
  final catalog = <String, Scenario>{};
  for (int seed = 0; seed < 30; seed++) {
    for (final (s, _) in practicePool(PracticeLevel.a, Random(seed))) {
      if (s.practice != null) catalog[s.practice!.example.zh] = s;
    }
  }
  const quote = '可以，批发价是每件二十元。';
  const stock = '您好，二十箱有现货。';
  final nlu = TalkNlu();
  void check(String target, String words, bool accepted) {
    final dialog = TalkDialog(catalog[target]!, forwardOnly: true)..open();
    final r = readTalkSpeech(nlu, dialog, [words]).primary;
    expect(dialog.turnScore(r.text, r.frames) >= 8, accepted, reason: words);
    expect(dialog.practiceAccepted(r.text), accepted, reason: words);
    dialog.reply(r.text, r.frames);
    expect(dialog.st.end == 'good', accepted, reason: words);
  }

  test('BCT prices retain spoken fractions, including leading zero fen and informal jiao', () {
    for (final amount in ['二十块', '二十块钱', '20.00元', '２０元００分', '二十元整', '二十块一件', '20 元']) {
      check(quote, '可以，批发价是每件$amount。', true);
    }
    for (final amount in [
      '20元05分',
      '20元零1分',
      '二十元半',
      '二十块五毛二',
      '二十元一角五分',
      '二十块零五分',
      for (final d in '一二三四五六七八九'.split('')) ...['二十块$d', '二十块$d毛', '二十元零$d分'],
    ]) {
      check(quote, '可以，批发价是每件$amount。', false);
    }
  });
  test('Practice uses the corrected stock, ignores unrelated time and rejects questions', () {
    for (final marker in ['但是现在只剩', '实际只有', '改成', '最终只能提供', '改为', '现在只有']) {
      check(stock, '您好，二十箱有现货，$marker十箱。', false);
      check(stock, '您好，十箱有现货，$marker二十箱。', true);
    }
    for (final v in ['二十箱有现货吗', '二十箱有现货呢', '二十箱有现货，但不是二十箱，是十箱', '十箱有现货，改成二十箱吗', '二十箱有现货实际只有十箱']) {
      check(stock, '您好，$v。', false);
    }
    check(stock, '您好，二十箱有现货，送货改成三天。', true);
  });
  test('Practice feedback and recognition share one verdict and notice a change of transcript', () {
    for (final (target, wrong) in [
      (stock, '您好，二十箱有现货，实际只有十箱。'),
      (quote, '可以，批发价是每件二十块五。'),
      (quote, '可以，批发价是每件二十元零五分。'),
    ]) {
      final d = TalkDialog(catalog[target]!, forwardOnly: true)..open();
      for (final pair in [
        [target, wrong],
        [wrong, target],
      ]) {
        expect(readTalkSpeech(nlu, d, pair).alternative, isNotNull, reason: wrong);
      }
      expect(d.practiceSteps(target).detail, true);
      expect(d.practiceSteps(wrong).detail, false, reason: wrong);
      expect(d.practiceAccepted(wrong), false);
      expect(d.practiceAccepted(target), true);
    }
  });
}
