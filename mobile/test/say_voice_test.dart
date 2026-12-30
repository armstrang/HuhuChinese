// Nothing is said by the phone's own voice any more (Josh, 28 Dec 2026): every word, and every sentence outside the word
// lists' examples, has a recording under the name the app asks for; an example is read by the learner, so it has the
// microphone and no speaker.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/chapter_quiz.dart';
import 'package:xueci/app/dikte.dart';
import 'package:xueci/app/lesson.dart' show LessonLex;
import 'package:xueci/app/lesson/reading.dart' show HanReader;
import 'package:xueci/app/native.dart';
import 'package:xueci/app/syllabus.dart';
import 'package:xueci/app/voice_pack.dart';
import 'package:xueci/data/pinyin.dart' show numbered;
import 'package:xueci/ui/lesson.dart' show loadLesson;
import 'package:xueci/ui/lesson/common.dart' show lineCanHear;
import 'package:xueci/ui/shell.dart' show navKey;
import 'package:xueci/ui/word_ui.dart' show Mic, Spk, WordExample, sayBoth, speak;

import 'dna_test.dart' show close, open, steps;
import 'peta_bab_test.dart' show boot;
import 'screens_test.dart' show bootApp, loadFonts;

Set<String> names(String f) => {for (final ln in File('../content/speak/$f.tsv').readAsLinesSync().skip(1)) ln.split('\t').first};

void main() {
  setUpAll(loadFonts);
  setUp(() => Native.I.ttsTest = 'ready');
  tearDown(() {
    VoicePack.debugClips = null;
    Native.callTest = null;
    Native.I.ttsTest = 'missing';
  });

  test('every word of the lists has its recording, read as its pinyin says', () async {
    final have = names('words');
    final miss = <String>[];
    void word(String h, String p) {
      if (!have.contains(VoicePack.wordClip(h, p))) miss.add('$h $p');
    }

    for (final w in json.decode(File('../content/vocab.json').readAsStringSync()) as List) {
      word('${w['h']}', '${w['p']}');
    }
    for (final w in json.decode(File('../content/bct/words.json').readAsStringSync()) as List) {
      word('${w['h']}', '${w['p']}');
    }
    expect(miss, isEmpty, reason: 'run make_say_voice.py word --list and make the pack again');
    // and a word with two readings is never said in the other one (designer D2)
    final other = <String>[];
    VoicePack.debugClips = {for (final f in ['words', 'say', 'clips']) ...names(f)};
    for (final w in json.decode(File('../content/vocab.json').readAsStringSync()) as List) {
      final (h, p) = ('${w['h']}', '${w['p']}');
      final c = VoicePack.instance.find(h, pinyin: p);
      if (c != VoicePack.wordClip(h, p)) other.add('$h $p: $c');
    }
    expect(other, isEmpty);
    expect(VoicePack.wordClip('长', 'zhǎng'), isNot(VoicePack.wordClip('长', 'cháng')));
    expect(numbered('lǜ'), 'lv4');
    expect(have, containsAll([VoicePack.syllableClip('hao3'), VoicePack.syllableClip('lv4')]));
    expect(have.every(RegExp(r'^[a-z0-9-]{1,40}$').hasMatch), isTrue);
  });

  test('the sentences of shadowing, the lessons and the dictation can be heard, 你\'s answers too, the readings are read', () async {
    await bootApp({'xc_onb': '1'}, lang: 'id');
    app.ttsTest = true;
    await app.ensureGram();
    await app.ensureDailyTalk();
    await app.ensureBct();
    final miss = <String>[];
    void line(String z) {
      if (!app.canSay(z)) miss.add(z);
    }

    for (var l = 1; l <= 6; l++) {
      expect(app.sayable(l).length, greaterThan(100));
      for (final e in app.sayable(l)) {
        line(e.zh);
      }
    }
    for (final id in [
      for (var l = 1; l <= 6; l++) ...SyllabusEngine.chaptersFor(app, l).map((c) => c.id),
      for (final b in ['a', 'b']) ...SyllabusEngine.bctModulesFor(app, b).map((m) => m.id),
    ]) {
      final l = (await loadLesson(app, id))!;
      for (final d in [...l.dialogue, ...l.second]) {
        // (a line with the learner's own name or country in it is the learner's to say)
        if (!lineCanHear(d) && !d.learner) miss.add(d.zh);
      }
      if (l.story case final s?) expect(app.canSay(s.text.zh), isFalse, reason: id);
      // (what is heard says 你, never the learner's name: a recording cannot know it)
      for (final m in [l.block.msg, l.block.reply, l.block.newLine]) {
        if (m != null) line(m.zh);
      }
    }
    for (final x in Dikte.lines) {
      expect(x.said!.available, isTrue, reason: x.zh);
      for (final p in x.parts()) {
        line(p.zh);
      }
    }
    expect(miss.toSet(), isEmpty, reason: 'run make_say_voice.py say --list and make the pack again');
  });

  test('a sentence without a recording is never one to say after (Josh, 30 Dec 2026)', () async {
    await bootApp({'xc_onb': '1'}, lang: 'id');
    app.ttsTest = true;
    await app.ensureGram();
    await app.ensureBct();
    final all = {for (final f in ['words', 'say', 'clips']) ...names(f)};
    final names2 = {...all, ...{for (final ln in File('../content/mock/clips.tsv').readAsLinesSync().skip(1)) ln.split('\t').first}};
    VoicePack.debugClips = names2;
    for (var l = 1; l <= 6; l++) {
      expect(app.sayable(l).length, greaterThan(100), reason: 'HSK $l');
      expect(app.sayable(l).every((e) => app.canSay(e.zh)), isTrue);
    }
    expect((app.bctSayable('a').length, app.bctSayable('b').length), (300, 300));
    for (final s in [...app.bctSayable('a'), ...app.bctSayable('b')]) {
      expect(app.canSay(s.z.trim()), isTrue, reason: s.z);
    }
    final (g, b) = (app.sayable(4).first.zh, app.bctSayable('b').first.z);
    VoicePack.debugClips = {...names2}..remove(VoicePack.instance.find(g))..remove(VoicePack.instance.find(b.trim()));
    expect(app.sayable(4).any((e) => e.zh == g), isFalse);
    expect(app.bctSayable('b').any((s) => s.z == b), isFalse);
  });

  test('a listening question and a tapped character are heard as they are read there', () async {
    await bootApp({'xc_onb': '1'}, lang: 'id');
    app.ttsTest = true;
    await app.ensureGram();
    await app.ensureDailyTalk();
    await app.ensureBct();
    final pack = VoicePack.instance, lex = LessonLex.of(app);
    final miss = <String>{};
    final asked = <String>{};
    for (final id in [
      for (var l = 1; l <= 6; l++) ...SyllabusEngine.chaptersFor(app, l).map((c) => c.id),
      for (final b in ['a', 'b']) ...SyllabusEngine.bctModulesFor(app, b).map((m) => m.id),
    ]) {
      final l = (await loadLesson(app, id))!;
      for (var seed = 1; seed < 20; seed++) {
        for (final q in ChapterQuiz.stage(app, l, LStage.kata, seed: seed).items) {
          if (q.kind != QKind.listen) continue;
          asked.add(q.say);
          if (pack.find(q.say, pinyin: q.sayPy) != VoicePack.wordClip(q.w!.h, q.w!.p)) miss.add('$id ${q.say} ${q.w!.p}');
        }
      }
      for (final d in [...l.dialogue, ...l.second]) {
        if (d.zh.contains('我叫')) continue; // the learner's own name
        for (var i = 0; i < d.zh.length; i++) {
          final r = lex.readAt(d.zh, i);
          if (r == null || app.canSay(r.word, pinyin: r.py) || app.canSay(d.zh[i], pinyin: r.syl)) continue;
          miss.add('$id ${r.word} ${r.py}');
        }
      }
    }
    expect(asked, containsAll(['长', '种', '生产线']));
    // (two characters of the conversations have neither a word nor a syllable recorded)
    expect(miss.where((m) => !m.endsWith('具 jù') && !m.endsWith('傅 fu')), isEmpty);
    expect(HanReader.syllables('Liú Xiǎolù'), ['Liú', 'Xiǎo', 'lù']);
    expect(HanReader.syllables("Zhāng Xī'ān"), ['Zhāng', 'Xī', 'ān']);
    // 没 is méi in 没有时间 and mò in 沉没; 得 děi, de
    expect(lex.readAt('我还没吃饭。', 2)!.syl, 'méi');
    expect(lex.readAt('谢谢你！', 1)!.word, '谢谢');
    expect(lex.readAt('谢谢你！', 3), isNull);
  });

  testWidgets('an example of the word list has the microphone and no speaker', (t) async {
    await boot(t, ui: '"light"', lang: 'id');
    app.ttsTest = true;
    app.canListen = true;
    // one that HSKK has a recording of, and one that nothing has
    final own = app.vocab.data.firstWhere((w) => w.l <= 3 && w.z.isNotEmpty && app.canSay(w.z));
    await open(t, const Size(412, 892), 1, () => app.go('home'));
    showDialog<void>(context: navKey.currentContext!, builder: (_) => Material(child: WordExample(own)));
    await steps(t, 20);
    expect(find.descendant(of: find.byType(WordExample), matching: find.byType(Mic)), findsOneWidget);
    expect(find.descendant(of: find.byType(WordExample), matching: find.byType(Spk)), findsNothing);
    await close(t);
  });

  testWidgets('a word is played as its pinyin says, two words one after the other, nothing without a recording', (t) async {
    final asked = <String>[];
    await boot(t, ui: '"light"', lang: 'id');
    app.ttsTest = true;
    Native.callTest = (m, a) async {
      if (m == 'voicePlay') asked.add((a as Map)['name'] as String);
      return m == 'voicePlay' ? true : null;
    };
    await t.runAsync(() => speak('长', pinyin: 'zhǎng'));
    await t.runAsync(() => speak('长', pinyin: 'cháng'));
    expect(asked, [VoicePack.wordClip('长', 'zhǎng'), VoicePack.wordClip('长', 'cháng')]);
    asked.clear();
    // no word of the lists: its syllable
    await t.runAsync(() => speak('甭', pinyin: 'béng'));
    expect(asked.length, lessThanOrEqualTo(1));
    asked.clear();
    sayBoth((h: '买', p: 'mǎi'), (h: '卖', p: 'mài'), id: 'x');
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(asked, [VoicePack.wordClip('买', 'mǎi'), VoicePack.wordClip('卖', 'mài')]);
    expect(await t.runAsync(() => speak('这句话没有录音，谁也没念过。')), isFalse);
    await open(t, const Size(412, 892), 1, () => app.go('home'));
    await steps(t, 4);
    await close(t);
  });

  test('no code asks the phone for its own voice', () {
    final bad = RegExp(r"TextToSpeech|TTS_SERVICE|openTtsSettings|speakScript|ttsStatus");
    for (final d in ['lib', 'android/app/src/main']) {
      for (final f in Directory(d).listSync(recursive: true).whereType<File>()) {
        if (!RegExp(r'\.(dart|kt|xml)$').hasMatch(f.path)) continue;
        expect(bad.firstMatch(f.readAsStringSync())?.group(0), isNull, reason: f.path);
      }
    }
  });
}
