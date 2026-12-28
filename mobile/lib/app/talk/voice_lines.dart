/// Every line of Bicara BCT that can be heard, for its recordings (tool/talk_lines.dart, make_speak_voice.py) and the
/// test that holds the list against the dialogues.
library;

import 'dart:math';

import 'coach.dart' show modelSentences;
import 'dialog.dart';
import 'practice.dart';

/// the client's voice: a man or a woman, the same through one talk. The three long talks name their client; a short
/// one takes turns
String clientVoice(Scenario s) {
  if (s.practice == null) return s.id == 'wrongBatch' ? 'f' : 'm';
  return int.parse(s.id.split('-').last).isOdd ? 'm' : 'f';
}

/// [who]: 'm' or 'f' = the client, '' = a model sentence of the report; [lv] 101 BCT A, 102 BCT B
Iterable<({String who, int lv, String zh})> talkVoiceLines() sync* {
  final seen = <String>{};
  for (final level in PracticeLevel.values) {
    final lv = level == PracticeLevel.a ? 101 : 102;
    for (final (s, _) in [for (final n in const [0, 1, 2, 3]) ...practicePool(level, _Nth(n))]) {
      final who = clientVoice(s);
      for (final zh in s.practice == null ? TalkDialog.spokenBy(s) : [s.practice!.prompt.zh, ...TalkDialog.practiceReplies]) {
        if (seen.add('$who|$zh')) yield (who: who, lv: lv, zh: zh);
      }
      final model = s.practice?.example.zh;
      if (model != null && seen.add('|$model')) yield (who: '', lv: lv, zh: model);
    }
  }
  for (final zh in modelSentences) {
    if (seen.add('|$zh')) yield (who: '', lv: 101, zh: zh);
  }
}

/// a "random" that takes the n-th choice (the last one when there are fewer), so every detail of a task comes by
class _Nth implements Random {
  final int n;
  const _Nth(this.n);
  @override
  int nextInt(int max) => min(n, max - 1);
  @override
  bool nextBool() => false;
  @override
  double nextDouble() => 0;
}
