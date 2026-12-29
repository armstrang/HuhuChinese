/// What is asked by ear has its recording on this phone (QA E1, 29 Dec 2026): nine business words whose reading was put
/// right had no clip yet, and the quiz asked them with nothing to hear. Here every third word, sentence and page of the
/// real lists has none, and no listening question of any kind may use them.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/bct_engine.dart';
import 'package:xueci/app/chapter_quiz.dart';
import 'package:xueci/app/dikte.dart';
import 'package:xueci/app/lesson.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/app/paper.dart';
import 'package:xueci/app/syllabus.dart';
import 'package:xueci/app/tone_pairs.dart';
import 'package:xueci/app/voice_pack.dart';
import 'package:xueci/engine/model.dart' show Item;
import 'package:xueci/engine/learn.dart' show Ans;
import 'package:xueci/ui/lesson.dart' show loadLesson;
import 'package:xueci/ui/lesson/common.dart' show lessonHears;

import 'lesson_test.dart' show bootLesson;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final every = VoicePack.testHas;
  late Set<String> cut;
  setUp(() async {
    Native.I.ttsTest = 'ready';
    app = await bootLesson(saved: {'xc_lvl': '{"r":3,"lv":3,"src":"test","at":1,"m":2,"pt":[1],"hist":[[3,1,"test"]]}'});
    app.ttsTest = true;
    // the words of the finding, then a third of everything
    const nine = ['冲压', '一带一路', '不定期', '当日', '不锈钢', '一期', '不正当竞争', '考察团', '检查表'];
    final by = app.lm.bct!.wordByHanzi;
    cut = {
      for (final h in nine) VoicePack.wordClip(h, by[h]!.p),
      for (final f in ['speak/words', 'speak/say', 'speak/clips', 'mock/clips'])
        for (final (i, ln) in File('../content/$f.tsv').readAsLinesSync().skip(1).indexed)
          if (i % 3 == 0 && !ln.startsWith('s-')) ln.split('\t').first,
    };
    VoicePack.testHas = (n) => !cut.contains(n) && every!(n);
  });
  tearDown(() {
    VoicePack.testHas = every;
    Native.I.ttsTest = 'missing';
  });
  bool heard(String zh, String py) => VoicePack.instance.find(zh, pinyin: py) != null;

  test('words: the mixed round, the listening round, placement, the breakthrough', () {
    final lm = app.lm, bad = <String>{};
    expect(app.ttsOK, isTrue);
    var l = 0;
    // words answered in every way
    for (final w in app.vocab.data.where((w) => w.l <= 2)) {
      for (final q in ['m', 'f', 's']) {
        lm.answer(w, Ans(q, true, ms: 2000));
      }
      for (var k = 0; k < 4; k++) {
        if (lm.pickType(w) == 'l') {
          l++;
          if (!heard(w.h, w.p)) bad.add('mixed ${w.h}');
        }
      }
    }
    expect(l, greaterThan(20));
    final round = lm.quizRound(app.vocab.data.where((w) => w.l <= 6).toList(), 200, 'l');
    expect(round.length, 200);
    for (final it in round) {
      if (!heard(it.d.h, it.d.p)) bad.add('round ${it.d.h}');
    }
    for (var n = 0; n < 6; n++) {
      for (final it in lm.btStart().items) {
        if (it.q == 'l' && !heard(it.d.h, it.d.p)) bad.add('breakthrough ${it.d.h}');
      }
      final st = lm.ptStart();
      for (Item? it = lm.ptNext(st); it != null; it = lm.ptNext(st)) {
        if (it.q == 'lm' && !heard(it.d.h, it.d.p)) bad.add('placement ${it.d.h}');
        lm.ptAnswer(st, it, 'ok');
      }
    }
    expect(bad, isEmpty, reason: '$bad');
  });

  test('business words and sentences', () {
    final lm = app.lm, bad = <String>{};
    for (final b in ['a', 'b']) {
      final words = lm.bct!.words.where((w) => w.b == b).toList();
      for (var n = 0; n < 40; n++) {
        final qs = BctEngine.buildQuiz(words: words, modes: [BctQuizKind.listen], prog: app.bprog, lang: 'id', rnd: math.Random(n), count: 10);
        expect(qs, isNotEmpty);
        for (final q in qs) {
          if (q.kind == BctQuizKind.listen && !heard(q.w.h, q.w.p)) bad.add('quiz ${q.w.h}');
        }
      }
      for (final w in words.where((w) => !heard(w.h, w.p)).take(50)) {
        if (BctEngine.buildQuestion(word: w, kind: BctQuizKind.listen, pool: words, lang: 'id', rnd: math.Random(1)) != null) bad.add('asked ${w.h}');
      }
      for (final it in lm.bctExam(b).items) {
        if (const {'l', 'ls', 'lt', 'lj'}.contains(it.q) && !heard(it.d.z, '')) bad.add('exam ${it.q} ${it.d.z}');
      }
    }
    expect(bad, isEmpty, reason: '$bad');
  });

  test('lessons, revisits and the review queue', () async {
    final a = app, bad = <String>{};
    var asked = 0;
    final mute = <(Lesson, QItem)>[];
    final ids = [
      for (var lv = 1; lv <= 6; lv++) for (final c in SyllabusEngine.chaptersFor(a, lv)) c.id,
      for (final b in ['a', 'b']) for (final m in SyllabusEngine.bctModulesFor(a, b)) m.id,
    ];
    for (final id in ids) {
      void check(ChapterQuiz z) {
        for (final q in z.items) {
          for (final x in [q, ...q.parts]) {
            final (zh, py) = switch (x.kind) {
              QKind.listen when x.ask.isEmpty => (x.say, x.w?.p ?? ''),
              QKind.dict => (x.dk!.zh, ''),
              QKind.picHear => (x.clip.isNotEmpty && VoicePack.instance.hasClip(x.clip) ? '' : x.say, ''),
              _ => ('', ''),
            };
            if (zh.isEmpty) continue;
            asked++;
            if (!heard(zh, py)) bad.add('$id ${x.kind.name} $zh');
          }
        }
      }

      final l = (await loadLesson(a, id))!;
      for (final s in LStage.values) {
        check(ChapterQuiz.stage(a, l, s, seed: 3, canHear: true, canSee: true, pics: true));
      }
      if (!id.startsWith('b')) check(ChapterQuiz.build(a, (await loadLesson(a, id, revisit: true))!, seed: 3));
      // a question missed while its clip was there, on a phone that lost it: it waits
      VoicePack.testHas = every;
      final z = ChapterQuiz.stage(a, l, LStage.kata, seed: 3, canHear: true, canSee: true, pics: true);
      VoicePack.testHas = (n) => !cut.contains(n) && every!(n);
      for (final q in z.items) {
        if (ReviewQueue.mute(a, q)) mute.add((l, q));
      }
    }
    expect(asked, greaterThan(150));
    expect(bad, isEmpty, reason: '$bad');
    expect(mute, isNotEmpty);
  }, timeout: const Timeout(Duration(minutes: 6)));

  test('from HSK 3 a word without its recording is read by its pinyin; what was asked by ear waits for a phone that can say it', () async {
    final l = (await loadLesson(app, 'h3-01'))!;
    List<QItem> ear() => [
      for (var seed = 1; seed <= 12; seed++) ...ChapterQuiz.stage(app, l, LStage.kata, seed: seed, canHear: true, canSee: true, pics: true).items.where((q) => q.kind == QKind.listen),
    ];
    VoicePack.testHas = every;
    final heardOnes = ear();
    expect(heardOnes, isNotEmpty);
    expect(heardOnes.every((q) => q.ask.isEmpty && lessonHears(q)), isTrue);
    ReviewQueue.missedAll(app, l, heardOnes.take(1));
    app.note['lq'] = {for (final e in (app.note['lq'] as Map).entries) e.key: {...e.value as Map, 'd': app.lm.today()}};
    int due({bool hear = true}) => ReviewQueue.dueCount(app, hear: hear);
    expect(due(), 1);
    expect(due(hear: false), 0, reason: 'nothing to read in it');
    VoicePack.testHas = (n) => !n.startsWith('w-') && every!(n);
    expect(due(), 0);
    final read = ear();
    expect(read, isNotEmpty);
    expect(read.every((q) => q.ask == q.w!.p && !lessonHears(q)), isTrue);
  });

  test('simulations, Sharp Ear, tone pairs, dictation', () async {
    final a = app, bad = <String>{};
    final bank = MockBank.parse(File('assets/data/mock.json').readAsStringSync());
    // a page is cut into several clips, so here one page in four lacks a line
    final pages = [for (final us in bank.by.values) ...us.where((u) => paperScript(u, [for (var i = 0; i < u.qs.length; i++) i]).isNotEmpty)];
    final gone = {
      for (final (i, u) in pages.indexed)
        if (i % 4 == 0)
          if (paperScript(u, [0]).lastOrNull case final x?) VoicePack.paperClip(u.id, x.line.w, x.line.z),
    };
    VoicePack.testHas = (n) => n.startsWith('x-') ? !gone.contains(n) && every!(n) : !cut.contains(n) && every!(n);
    var full = 0;
    for (final lv in bank.by.keys) {
      final plan = paperPlan[lv]!;
      for (var n = 0; n < 4; n++) {
        for (final short in [true, false]) {
          for (final p in buildPaper(bank, lv, short: short, rnd: math.Random(n)).secs.where((s) => s.k == 'listen').expand((s) => s.pages)) {
            final (u, qi) = (p.u, p.qi);
            full++;
            if (paperHeard(u)) continue;
            // only where no other page of the kind could be read whole
            final others = bank.of(lv, u.k).where(paperHeard).length;
            if (others > 0) bad.add('paper $lv ${u.id} $qi (${plan.length})');
          }
        }
      }
    }
    expect(full, greaterThan(100));
    await a.ear.load(rootBundle);
    for (final q in a.ear.round(6, n: 60)) {
      for (final w in [q.said, ?q.second]) {
        if (!heard(w.h, w.p)) bad.add('ear ${w.h}');
      }
    }
    for (final q in TonePairs(a).round(4, n: 60, seed: 2)) {
      if (!heard(q.word.h, q.word.p)) bad.add('tones ${q.word.h}');
    }
    await Dikte.load(rootBundle);
    for (final m in DkMode.values) {
      for (final x in Dikte(a).round(3, m, n: 60, seed: 2)) {
        if (!heard(x.zh, '')) bad.add('dictation ${x.zh}');
      }
    }
    expect(bad, isEmpty, reason: '$bad');
  });

  test('two business words that mean the same in any of the four languages never stand together', () {
    final words = app.lm.bct!.words;
    Set<String> senses(String h) => {
      for (final x in app.lm.bct!.wordByHanzi[h]!.t.entries)
        for (final s in x.value.split(RegExp('[,;/，；]'))) '${x.key} ${s.trim().toLowerCase()}',
    };
    final bad = <String>{};
    for (final (i, w) in words.indexed) {
      if (i % 9 != 0) continue;
      final q = BctEngine.buildQuestion(word: w, kind: BctQuizKind.recall, pool: words, lang: const ['id', 'en', 'th', 'vi'][i % 4], rnd: math.Random(i))!;
      for (final o in q.words) {
        if (o.h != w.h && senses(o.h).intersection(senses(w.h)).isNotEmpty) bad.add('${w.h} ${o.h}');
      }
    }
    expect(bad, isEmpty);
    expect(json.encode(senses('客户').intersection(senses('顾客')).toList()), contains('id'));
  });

  test('a word that is read, not heard, never has the meaning of its other reading among the choices', () {
    final lm = app.lm;
    final n = <String, int>{};
    for (final w in app.vocab.data) {
      n[w.h] = (n[w.h] ?? 0) + 1;
    }
    final bad = <String>{};
    for (final w in app.vocab.data.where((w) => n[w.h]! > 1)) {
      for (var k = 0; k < 20; k++) {
        for (final q in ['m', 'cm', 'pm']) {
          if (lm.question(w, q).words!.any((o) => o.id != w.id && o.h == w.h)) bad.add('$q ${w.h} ${w.p}');
        }
      }
    }
    expect(bad, isEmpty);
  });
}
