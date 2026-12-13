import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/talk/dialog.dart';
import 'package:xueci/app/talk/nlu.dart';
import 'package:xueci/app/talk/recognition.dart';
import 'package:xueci/app/talk/practice.dart';

void main() {
  test('all 54 prompts move forward and flag conflicting details in either order', () {
    final nlu = TalkNlu();
    final variants = <String, Map<String, Scenario>>{};
    for (final level in PracticeLevel.values) {
      for (var seed = 0; seed < 30; seed++) {
        for (final (s, _) in practicePool(level, Random(seed))) {
          final goal = s.practice;
          if (goal != null) (variants[s.id] ??= {})[goal.prompt.zh] = s;
        }
      }
    }
    expect(variants, hasLength(27));
    for (final pair in variants.values) {
      expect(pair, hasLength(2));
      for (final s in pair.values) {
        final target = s.practice!.example.zh;
        final other = pair.values.firstWhere((x) => x != s).practice!.example.zh;
        final d = TalkDialog(s, forwardOnly: true);
        final prompt = d.open().zh;
        for (final choices in [[target, other], [other, target]]) {
          final result = readTalkSpeech(nlu, d, choices);
          expect(result.primary.text, choices.first);
          expect(result.alternative?.text, choices.last, reason: '${s.id} $choices');
        }
        expect(readTalkSpeech(nlu, d, [target, '学校。']).alternative, isNull);
        final next = d.reply('学校。', []).zh;
        expect(next, isNot(contains(prompt)));
        expect(d.over, isFalse);
        expect(d.reply('学校。', []).zh, isNot(next));
        d.reply(target, []);
        expect(d.st.end, 'good');
      }
    }
  });

  test('both levels offer fifteen distinct cases and two facts for each added case', () {
    final variants = <String, Set<String>>{};
    for (final level in PracticeLevel.values) {
      for (var seed = 0; seed < 30; seed++) {
        final pool = practicePool(level, Random(seed));
        expect(pool.map((item) => item.$1.id).toSet(), hasLength(15));
        for (final (scenario, hint) in pool) {
          expect(hint.isNotEmpty, isTrue);
          // v14 · mulus (Josh): B gets two words too, hanzi only and harder
          if (level == PracticeLevel.b) {
            expect(hint.split('|'), hasLength(2));
            expect(RegExp(r'[a-zA-Zāáǎàēéěèīíǐìōóǒòūúǔù]').hasMatch(hint), isFalse);
          }
          final goal = scenario.practice;
          if (goal == null) continue;
          final prompts = variants.putIfAbsent(scenario.id, () => {});
          if (!prompts.add(goal.prompt.zh)) continue;
          final dialog = TalkDialog(scenario);
          expect(dialog.turnScore(goal.example.zh, []), greaterThanOrEqualTo(8), reason: goal.example.zh);
          expect(dialog.practiceAccepted('学校。'), isFalse);
          dialog.reply(goal.example.zh, []);
          expect(dialog.over, isTrue);
        }
      }
    }
    expect(variants, hasLength(27));
    expect(variants.values.every((prompts) => prompts.length == 2), isTrue);
  });
}
