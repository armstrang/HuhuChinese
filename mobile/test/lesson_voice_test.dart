// The lesson plays the recordings the pack has (27 Dec 2026): the closing line and the lines with slots were spoken by
// the phone though their clips were there, and "play the dialogue" never used one.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/app/syllabus.dart';
import 'package:xueci/app/voice_pack.dart';
import 'package:xueci/ui/lesson.dart' show loadLesson;
import 'package:xueci/ui/lesson/common.dart' show lessonStopAudio, sayLines;

import 'screens_test.dart' show bootApp, sample;

/// the clip names make_voice.py gives every line of the talks (a flatmate's line: -m and -f)
Set<String> packNames() {
  final out = <String>{};
  final who = {
    for (final ln in File('../content/story/voices.tsv').readAsLinesSync())
      if (ln.isNotEmpty && !ln.startsWith('#')) ln.split('|')[0].trim(): ln.split('|')[1].trim(),
  };
  for (final t in json.decode(File('../content/speak/daily_talk.json').readAsStringSync()) as List) {
    final id = t['id'] as String;
    if (!who.containsKey(id)) continue;
    final lines = [...(t['turns'] as List).map((x) => x['zh'] as String), t['close']['zh'] as String];
    for (final (i, zh) in lines.indexed) {
      final base = '$id-$i-zh';
      for (final n in zh.contains('{') ? [for (var v = 0; v < (t['vars'] as List).length; v++) '$base-$v'] : [base]) {
        out.addAll(who[id] == 'shiyou' ? ['$n-m', '$n-f'] : [n]);
      }
    }
  }
  return out;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await bootApp({...sample(), 'xc_onb': '1'});
    app.ttsTest = true;
  });
  tearDown(() {
    VoicePack.debugClips = null;
    Native.callTest = null;
  });

  test('every line of the other person has its clip, in every chapter and module', () async {
    await app.ensureBct();
    VoicePack.debugClips = packNames();
    final ids = [
      for (var l = 1; l <= 6; l++) ...SyllabusEngine.chaptersFor(app, l).map((c) => c.id),
      for (final b in ['a', 'b']) ...SyllabusEngine.bctModulesFor(app, b).map((m) => m.id),
    ];
    var n = 0, close = 0;
    for (final id in ids) {
      final l = await loadLesson(app, id);
      if (l == null) fail('$id: no lesson');
      for (final d in [...l.dialogue, ...l.second].where((d) => !d.learner)) {
        expect(d.voice.available, isTrue, reason: '$id: ${d.talkId} turn ${d.turn} ${d.part}: ${d.zh}');
        n++;
        if (d.part == 'close') close++;
      }
      // your own lines stay the phone's: the pack has no clip of them
      expect(l.dialogue.where((d) => d.learner && d.voice.available), isEmpty);
    }
    expect(n, greaterThan(900));
    expect(close, greaterThan(180));
  });

  test('playing the dialogue: line by line, and it stops when something else is heard', () async {
    final l = (await loadLesson(app, 'h1-01'))!;
    VoicePack.debugClips = packNames();
    final asked = <String>[];
    Native.callTest = (m, a) async {
      if (m == 'voicePlay') asked.add((a as Map)['name'] as String);
      return m == 'voicePlay' ? true : null;
    };
    final others = l.dialogue.where((d) => !d.learner).toList();
    await sayLines(others.take(3));
    expect(asked, [for (final d in others.take(3)) VoicePack.instance.clipFor(d.talkId, d.voice.turn, variant: d.variant)]);
    asked.clear();
    final all = sayLines(others);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    lessonStopAudio();
    await all;
    expect(asked.length, 1);
  });
}
