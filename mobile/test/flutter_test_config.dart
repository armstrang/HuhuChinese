import 'dart:async';
import 'dart:io';

import 'package:xueci/app/voice_pack.dart';
import 'package:xueci/ui/bct_study.dart' show bctStudySeed;
import 'package:xueci/ui/live.dart';
import 'package:xueci/ui/shadowing.dart' show shadowSeed;
import 'package:xueci/ui/talk.dart' show talkSeed;

/// the clips of a phone with every pack, once a test turns the voice on (`Native.I.ttsTest = 'ready'`): the lists the packs
/// are made from, and the dialogues' clips, named by their place
final _clips = () {
  final out = <String>{};
  for (final f in const ['speak/clips', 'speak/words', 'speak/say', 'mock/clips']) {
    for (final ln in File('../content/$f.tsv').readAsLinesSync().skip(1)) {
      final i = ln.indexOf('\t');
      if (i > 0) out.add(ln.substring(0, i));
    }
  }
  return out;
}();
final _place = RegExp(r"^(h\d|b[ab]|sh\d)-\d\d-");

/// every test file: the quiz waits for the test, it does not go on by itself (quiz_auto_test switches it on)
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  quizAutoOn = false;
  shadowSeed = talkSeed = bctStudySeed = 5; // pictures of the speaking pages show the same sentences every time
  VoicePack.testHas = (n) => _place.hasMatch(n) && !n.contains('-ex') || _clips.contains(n);
  await testMain();
}
