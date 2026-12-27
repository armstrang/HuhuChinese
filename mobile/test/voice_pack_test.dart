// v2.1 chapter dialogue voices (HSK chapters and BCT modules): without the pack every caller falls back to the phone's TTS; with it the right clip
// (variant first) is asked for; every chapter dialogue has its cast voices in content/story/voices.tsv.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/daily_talk.dart';
import 'package:xueci/app/lesson.dart' show bctTalkWho;
import 'package:xueci/app/native.dart';
import 'package:xueci/app/voice_pack.dart';

const _cast = {'ni', 'wangdan', 'liuxiaolu', 'suhaimi', 'zhengximo', 'aina', 'shiyou'};
final _chapterTalk = RegExp(r'^(h[1-6]|b[ab])-\d\d$');

List<Map<String, dynamic>> _talks() => [
  for (final t in json.decode(File('../content/speak/daily_talk.json').readAsStringSync()) as List)
    if (_chapterTalk.hasMatch((t as Map)['id'] as String)) t.cast<String, dynamic>(),
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() {
    VoicePack.debugClips = null;
    VoicePack.gender = () => '';
    Native.callTest = null;
  });

  test('a recording follows the learner\'s speed, never past what stays clear', () {
    addTearDown(() => VoicePack.rate = () => 1);
    VoicePack.rate = () => 0.7 / 0.9;
    expect(VoicePack.speed(), closeTo(.78, .01));
    expect(VoicePack.speed(slow: true), .6);
    VoicePack.rate = () => 1.05 / 0.9;
    expect(VoicePack.speed(), closeTo(1.17, .01));
  });

  test('without the pack nothing plays: the caller speaks with TTS', () async {
    expect(VoicePack.instance.has('h1-01', 0), isFalse);
    expect(await VoicePack.instance.play('h1-01', 0), isFalse);
    expect(await VoicePack.instance.play('h1-01', 0, part: 'ex'), isFalse);
    expect(await const VoiceLine('h1-01', 3, variant: 1).play(), isFalse);
    await VoicePack.instance.stop(); // no phone: nothing to stop, no error
  });

  test('with the pack: the variant clip first, then the plain one, never a missing one', () async {
    VoicePack.debugClips = {'h1-01-0-zh', 'h1-01-0-ex', 'h1-01-3-zh-1'};
    final asked = <Object?>[];
    Native.callTest = (m, a) async {
      if (m != 'voicePlay') return null;
      asked.add((a as Map)['name']);
      return true;
    };
    expect(VoicePack.instance.clipFor('h1-01', 0, variant: 1), 'h1-01-0-zh');
    expect(VoicePack.instance.clipFor('h1-01', 3, variant: 1), 'h1-01-3-zh-1');
    expect(VoicePack.instance.has('h1-01', 3, variant: 0), isFalse);
    expect(VoicePack.instance.has('h1-01', 3), isFalse);
    expect(await VoicePack.instance.play('h1-01', 0, part: 'ex'), isTrue);
    expect(await VoicePack.instance.play('h1-01', 3, variant: 1), isTrue);
    expect(await VoicePack.instance.play('h1-01', 1), isFalse);
    expect(asked, ['h1-01-0-ex', 'h1-01-3-zh-1']);
  });

  test('Latihan bicara: a line plays its own clip, a line the pack left out is spoken with TTS', () async {
    // content/shadow/shadow.json names each line's clip; the talk id and the line number find the same name
    final book = json.decode(File('../content/shadow/shadow.json').readAsStringSync()) as Map;
    final name = RegExp(r'^[a-z0-9-]{1,40}$'); // VoicePack.kt plays only such names
    var n = 0;
    for (final t in book['talks'] as List) {
      final lines = (t as Map)['lines'] as List;
      for (var k = 0; k < lines.length; k++) {
        final clip = (lines[k] as Map)['clip'] as String;
        expect(clip, VoicePack.shadowClip(t['id'] as String, k));
        expect(name.hasMatch(clip), isTrue, reason: clip);
        n++;
      }
    }
    expect(n, 960);
    // shadow-pack-v1 left sh1-34-01 out (and five more): the caller speaks it with TTS
    VoicePack.debugClips = {'sh1-34-00', 'h1-01-0-zh'};
    final asked = <Object?>[];
    Native.callTest = (m, a) async {
      if (m != 'voicePlay') return null;
      asked.add([(a as Map)['name'], a['speed']]);
      return true;
    };
    expect(VoicePack.instance.hasClip('sh1-34-00'), isTrue);
    expect(VoicePack.instance.hasClip('sh1-34-01'), isFalse);
    expect(VoicePack.instance.hasClip(''), isFalse);
    expect(await VoicePack.instance.playClip('sh1-34-00', slow: true), isTrue);
    expect(await VoicePack.instance.playClip('sh1-34-01'), isFalse);
    expect(await VoicePack.instance.playClip(''), isFalse);
    // the review queue's line of a talk (talk id + line number) finds the clip too, never a part other than the line
    expect(VoicePack.instance.clipFor('sh1-34', 0), 'sh1-34-00');
    expect(VoicePack.instance.clipFor('sh1-34', 1), isNull);
    expect(VoicePack.instance.clipFor('sh1-34', 0, part: 'ex'), isNull);
    expect(await const VoiceLine('sh1-34', 0).play(), isTrue);
    expect(asked, [
      ['sh1-34-00', .75],
      ['sh1-34-00', 1.0],
    ]);
  });

  test('the flatmate (室友) is heard with 你\'s gender', () {
    VoicePack.debugClips = {'h3-28-0-zh-m', 'h3-28-0-zh-f', 'h3-28-2-zh-1-m', 'h3-28-2-zh-1-f'};
    VoicePack.gender = () => 'f';
    expect(VoicePack.instance.clipFor('h3-28', 0), 'h3-28-0-zh-f');
    expect(VoicePack.instance.clipFor('h3-28', 2, variant: 1), 'h3-28-2-zh-1-f');
    VoicePack.gender = () => 'm';
    expect(VoicePack.instance.clipFor('h3-28', 0), 'h3-28-0-zh-m');
    VoicePack.gender = () => ''; // no profile yet: the male clip
    expect(VoicePack.instance.clipFor('h3-28', 2, variant: 1), 'h3-28-2-zh-1-m');
    expect(VoicePack.instance.has('h3-28', 1), isFalse);
  });

  test('a dialogue session marks the lines a clip can say', () {
    final s = DailyScenario.fromJson(_talks().first);
    final ses = DailySession(s, seed: 1);
    final first = ses.messages.first;
    expect(first.voice?.talkId, s.id);
    expect(first.voice?.turn, 0);
    expect(first.voice?.variant, ses.variantIx);
    expect(ses.voiceOf(2, part: 'ex').part, 'ex');
    expect(ses.voiceOf(s.turns.length).turn, 4); // the closing line
  });

  test('every chapter dialogue has its voices (content/story/voices.tsv)', () {
    final map = <String, List<String>>{};
    for (final ln in File('../content/story/voices.tsv').readAsLinesSync()) {
      if (ln.trim().isEmpty || ln.startsWith('#')) continue;
      final p = ln.split('|').map((x) => x.trim()).toList();
      map[p[0]] = p.sublist(1, 3);
    }
    final talks = _talks();
    expect(talks.length, greaterThanOrEqualTo(208));
    for (final t in talks) {
      final id = t['id'] as String;
      expect(map[id], isNotNull, reason: '$id has no voice');
      for (final who in map[id]!) {
        // a stranger (a doctor, a clerk) is an unnamed role with a voice outside the cast: role:<hanzi>:<m|f>
        if (who.startsWith('role:')) {
          expect(RegExp(r'^role:[\u4e00-\u9fff]+:[mf]$').hasMatch(who), isTrue, reason: '$id: bad role $who');
          continue;
        }
        expect(_cast, contains(who), reason: '$id: $who is not a cast voice');
      }
      expect((t['turns'] as List).length, 4, reason: '$id: clips are named for turns 0..3 and the close as 4');
    }
    expect(map.keys.toSet(), talks.map((t) => t['id']).toSet());
    // a BCT module shows the name of the one who is heard
    expect(bctTalkWho, {for (final e in map.entries) if (e.key.startsWith('b')) e.key: e.value.first});
  });
}
