// Regression tests for SRS scheduling (rEff, pickType, knownShare) and Store flush retry safety.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/bct_prog.dart';
import 'package:xueci/app/laoshi_i18n.dart';
import 'package:xueci/app/syllabus_i18n.dart';
import 'package:xueci/data/store.dart';
import 'package:xueci/data/words.dart';
import 'package:xueci/engine/fsrs.dart' as fsrs;
import 'package:xueci/engine/js.dart';
import 'package:xueci/engine/learn.dart';
import 'package:xueci/engine/model.dart';

Word _word(int l, int n, String h, String p, String m) =>
    Word(l: l, n: n, u: 1, h: h, p: p, s: [p], z: '$h。')..m['id'] = m;

class _FlakyBackend implements KvBackend {
  bool fail = true;
  int writes = 0;
  final Map<String, String> box = {};

  @override
  bool get prefersAsync => false;

  @override
  Map<String, String> loadAll() => Map.of(box);

  @override
  void write(Map<String, String?> changes) {
    writes++;
    if (fail) throw StateError('disk full');
    changes.forEach((k, v) => v == null ? box.remove(k) : box[k] = v);
  }

  @override
  Future<void> writeAsync(Map<String, String?> changes) async => write(changes);
}

void main() {
  test('rEff does not immediately re-queue a word passed today via unchecked card or hint', () {
    var nowMin = 20000;
    final w = _word(1, 1, '好', 'hǎo', 'baik');
    final vocab = Vocab([w]);
    final store = Store(MemoryBackend());
    store.open();
    final lm = LM(store, vocab, random: LcgRandom(42), clock: () => nowMin, tzOffset: 0);

    // Overall word & meaning are strong (30d), sound sub-skill is overdue (s=2d, last reviewed 5 days ago).
    lm.mem[w.id] = Mem(
      w: [5.0, 30.0, (nowMin - 2 * 1440).toDouble()],
      i: nowMin - 20 * 1440,
      m: [5.0, 30.0, (nowMin - 2 * 1440).toDouble(), 3, 4],
      f: [5.0, 30.0, (nowMin - 2 * 1440).toDouble(), 3, 4],
      s: [5.0, 2.0, (nowMin - 5 * 1440).toDouble(), 3, 2],
    );

    // Before review: overdue because sound sub-skill recall < 0.90.
    expect(lm.rEff(w.id, lm.mem[w.id]!, nowMin), lessThan(0.9));

    // Learner reviews the word in Cards mode (unchecked claim): updates e.w, leaves e.s untouched.
    lm.answer(w, Ans('cm', true, ms: 2000, claim: true, unchecked: true));

    // Immediately after passing today, the word must NOT stay ghost-due on the same day.
    expect(lm.rEff(w.id, lm.mem[w.id]!, nowMin), greaterThanOrEqualTo(0.9));

    // Next day: rEff catches the overdue sound sub-skill again.
    nowMin += 1440;
    expect(lm.rEff(w.id, lm.mem[w.id]!, nowMin), lessThan(0.9));
  });

  test('pickType prioritizes an overdue skill over non-overdue skills regardless of RNG jitter', () {
    const nowMin = 30000;
    final w = _word(1, 1, '学习', 'xué xí', 'belajar');
    final vocab = Vocab([w]);

    for (var seed = 1; seed <= 30; seed++) {
      final store = Store(MemoryBackend());
      store.open();
      final lm = LM(store, vocab, random: LcgRandom(seed), clock: () => nowMin, tzOffset: 0);
      lm.ttsReady = () => false;

      // m & f are fresh (R > 0.95), s is overdue (R ~ 0.85 < 0.90).
      lm.mem[w.id] = Mem(
        w: [5.0, 30.0, (nowMin - 1440).toDouble()],
        i: nowMin - 20 * 1440,
        m: [5.0, 30.0, (nowMin - 1440).toDouble(), 3, 4],
        f: [5.0, 30.0, (nowMin - 1440).toDouble(), 3, 4],
        s: [5.0, 2.0, (nowMin - 4320).toDouble(), 3, 2],
      );

      expect(lm.pickType(w), equals('s'));
    }
  });

  test('knownShare handles non-CJK words without NaN and updates when stability crosses 2.0', () {
    var nowMin = 10000;
    final w1 = _word(1, 1, '学', 'xué', 'belajar');
    final w2 = _word(1, 2, '学生', 'xué shēng', 'murid');
    final nonCjk = _word(1, 3, 'ABC', 'abc', 'huruf');
    final vocab = Vocab([w1, w2, nonCjk]);
    final store = Store(MemoryBackend());
    store.open();
    final lm = LM(store, vocab, random: LcgRandom(7), clock: () => nowMin, tzOffset: 0);

    expect(lm.knownShare(nonCjk), equals(0.0));

    // Start w1 below stability 2.0 and populate _charS cache.
    lm.mem[w1.id] = Mem(w: [5.0, 1.0, (nowMin - 2 * 1440).toDouble()], i: nowMin - 5 * 1440);
    expect(lm.knownShare(w2), equals(0.0));

    // Answering w1 correctly pushes its stability past 2.0 -> _charS must invalidate.
    lm.answer(w1, Ans('m', true, ms: 2000));
    expect(lm.mem[w1.id]!.w[1], greaterThanOrEqualTo(2.0));
    expect(lm.knownShare(w2), closeTo(0.5, 1e-9));
  });

  test('Store.flush tracks retry timer cleanly across repeated failures and recovers', () {
    final be = _FlakyBackend();
    final store = Store(be);
    store.open();
    store.put('xc_goal', '{"t":"none"}');

    // Repeated failed flushes should not crash or drop dirty keys.
    store.flush();
    store.flush();
    store.flush();
    expect(store.stalled, isTrue);

    // When disk space returns, flush succeeds and clears stalled state.
    be.fail = false;
    store.flush();
    expect(store.stalled, isFalse);
    expect(be.box['xc_goal'], equals('{"t":"none"}'));
  });

  test('LM.session prioritizes preferredDue active-chapter core words ahead of other due reviews', () {
    const nowMin = 40000;
    final wOther = _word(1, 1, '天', 'tiān', 'hari');
    final wCore = _word(1, 2, '人', 'rén', 'orang');
    final vocab = Vocab([wOther, wCore]);
    final store = Store(MemoryBackend());
    store.open();
    final lm = LM(store, vocab, random: LcgRandom(11), clock: () => nowMin, tzOffset: 0);
    lm.setGoal({'t': 'level', 'lv': 1, 'date': '2027-01-01', 'pace': 'min', 'n': 1});

    // wOther is much more overdue than wCore, but wCore is in preferredDue.
    lm.mem[wOther.id] = Mem(w: [5.0, 1.0, (nowMin - 10 * 1440).toDouble()], i: nowMin - 15 * 1440);
    lm.mem[wCore.id] = Mem(w: [5.0, 2.0, (nowMin - 3 * 1440).toDouble()], i: nowMin - 10 * 1440);

    // Force revToday = 1 via goal or check that preferredDue word is selected first.
    final items = lm.session(false, preferredDue: {wCore.id});
    final reviewIds = [for (final it in items) if (it.k == 'q') it.d.id];
    expect(reviewIds, contains(wCore.id));
  });

  test('pickType auto-deescalates leech words to basic meaning recognition until meaning recovers', () {
    const nowMin = 35000;
    final w = _word(2, 1, '决定', 'jué dìng', 'memutuskan');
    final vocab = Vocab([w]);
    final store = Store(MemoryBackend());
    store.open();
    final lm = LM(store, vocab, random: LcgRandom(5), clock: () => nowMin, tzOffset: 0);

    lm.stats[w.id] = [1, 7, 1];
    lm.mem[w.id] = Mem(
      w: [9.5, 0.8, (nowMin - 2 * 1440).toDouble()],
      i: nowMin - 20 * 1440,
      m: [9.5, 0.8, (nowMin - 2 * 1440).toDouble(), 1, 1],
      f: [9.5, 0.5, (nowMin - 5 * 1440).toDouble(), 1, 1],
      s: [9.5, 0.5, (nowMin - 5 * 1440).toDouble(), 1, 1],
    );

    expect(lm.isLeech(w.id, lm.mem[w.id]!), isTrue);
    expect(lm.pickType(w), equals('m'));
  });

  test('BProg.answer gives light HSK mastery prior on first BCT answer without touching xc_mem', () {
    const nowMin = 50000;
    final knownInHsk = _word(4, 1, '合同', 'hé tong', 'kontrak');
    final unseenInHsk = _word(4, 2, '报价', 'bào jià', 'penawaran');
    final vocab = Vocab([knownInHsk, unseenInHsk]);
    final store = Store(MemoryBackend());
    store.open();
    final lm = LM(store, vocab, random: LcgRandom(3), clock: () => nowMin, tzOffset: 0);

    // Master 合同 in HSK (level >= 10, s = 25d)
    lm.mem[knownInHsk.id] = Mem(
      w: [4.5, 25.0, (nowMin - 1440).toDouble()],
      i: nowMin - 30 * 1440,
      f: [4.5, 20.0, (nowMin - 1440).toDouble(), 3, 3],
      s: [4.5, 20.0, (nowMin - 1440).toDouble(), 3, 3],
    );
    expect(lm.levelOf(lm.mem[knownInHsk.id]), greaterThanOrEqualTo(10));

    final bprog = BProg(store, lm);
    bprog.answer('合同', true);
    bprog.answer('报价', true);

    expect(bprog.stab('合同'), greaterThan(bprog.stab('报价')));
    expect(lm.mem.containsKey(unseenInHsk.id), isFalse);
  });

  test('LaoshiCopy chapter-aware strings are populated in all 4 languages with no AI jargon', () {
    for (final lang in const ['id', 'en', 'th', 'vi']) {
      final copy = LaoshiCopy(lang);
      final texts = [
        copy.stepChapterWordsSub('Bab 1', 'Salam'),
        copy.stepChapterGrammarTitle('Bab 1'),
        copy.stepChapterGrammarSub('Salam'),
        copy.stepChapterMissionTitle('Bab 1'),
        copy.stepChapterMissionSub('Salam'),
      ];
      for (final t in texts) {
        expect(t, isNotEmpty);
        expect(t.toLowerCase().contains('ai '), isFalse);
      }
    }
  });

  test('FileBackend writes and verifies multi-byte UTF-8 Hanzi payloads atomically', () async {
    final dir = Directory.systemTemp.createTempSync('huhu_store_utf8_');
    try {
      final be = FileBackend(dir);
      final store = Store(be);
      store.open();
      store.put('xc_mem', '{"1:妈妈":{"w":[5,10,1000],"i":1000}}');
      expect(await store.persist(), isTrue);

      final reopened = Store(FileBackend(dir));
      reopened.open();
      expect(reopened.raw('xc_mem'), equals('{"1:妈妈":{"w":[5,10,1000],"i":1000}}'));
    } finally {
      dir.deleteSync(recursive: true);
    }
  });

  test('LM.restoreLevel(clear: true) clears stale level state on rollback', () {
    final vocab = Vocab([_word(1, 1, '好', 'hǎo', 'baik')]);
    final store = Store(MemoryBackend())..open();
    final lm = LM(store, vocab, random: LcgRandom(42), clock: () => 20000, tzOffset: 0);
    lm.restoreLevel({'lv': 2, 'src': 'test', 'pt': [20000], 'hist': [[20000, 90]]});
    expect(lm.lvInfo, isNotNull);
    expect(lm.lvInfo!['lv'], equals(2));
    expect(store.raw('xc_lvl'), isNotNull);

    // Default (clear: false) keeps existing state when incoming json is null (legacy backups)
    lm.restoreLevel(null);
    expect(lm.lvInfo, isNotNull);
    expect(lm.lvInfo!['lv'], equals(2));

    // Rollback (clear: true) resets level cleanly when snapshot had no level entry
    lm.restoreLevel(null, clear: true);
    expect(lm.lvInfo, isNull);
    expect(store.raw('xc_lvl'), isNull);
  });

  test('Full-Page Chapter Textbook & BCT Classroom copy exists in all 4 languages', () {
    for (final lang in const ['id', 'en', 'th', 'vi']) {
      final copy = SyllabusCopy(lang);
      for (final s in [
        copy.tabDialog,
        copy.tabVocab,
        copy.tabGrammar,
        copy.playDialogue,
        copy.togglePinyin,
        copy.toggleTrans,
        copy.noDialogueYet,
      ]) {
        expect(s, isNotEmpty, reason: 'missing textbook string for $lang');
      }
    }
  });

  test('optimize() discards stale fit if clearLog() runs mid-flight; maybeOptimize() handles rollover cap', () async {
    final store = Store(MemoryBackend());
    store.open();
    final words = [for (var i = 0; i < 6; i++) _word(1, i + 1, '词$i', 'ci$i', 'w$i')];
    var clock = 10000;
    final lm = LM(store, Vocab(words), random: LcgRandom(7), clock: () => clock, tzOffset: 0);
    // Build >= minFit spaced reviews across multiple days so optimize() runs the runner.
    for (var day = 0; day < 25; day++) {
      clock = 10000 + day * 1440;
      for (final w in words) {
        lm.answer(w, Ans('m', day % 4 != 0, ms: 1500));
      }
    }
    final staleW = List<double>.of(lm.W)..[0] = (lm.W[0] + 0.25).clamp(LM.lb(0), LM.ub(0));
    final res = await lm.optimize(
      true,
      runner: (job) async {
        lm.clearLog();
        return (w: staleW, ll: 0.1, ll0: 0.9, n: 150, held: false);
      },
    );
    expect(res, isNull, reason: 'fit started before clearLog() must be discarded');
    expect(lm.wMeta, isNull);

    // Rollover cap: with lastLen >= 28000 and >= 100 log entries after lastAt, maybeOptimize() still fires.
    clock = 100000;
    for (var day = 0; day < 25; day++) {
      clock = 100000 + day * 1440;
      for (final w in words) {
        lm.answer(w, Ans('m', true, ms: 1500));
      }
    }
    store.set('xc_fit', {'at': 99000, 'len': 29950});
    clock = 100000 + 30 * 1440;
    var ran = false;
    lm.maybeOptimize(
      runner: (job) async {
        ran = true;
        return (w: List<double>.of(lm.W), ll: 0.5, ll0: 0.5, n: 150, held: false);
      },
    );
    await Future<void>.delayed(Duration.zero);
    expect(ran, isTrue, reason: 'maybeOptimize() must re-fit after rollover cap when >=100 new logs exist');
  });

  // one answer in eight is a slip however fresh the word is: no schedule can mend that (audit, 28 Dec 2026: the fit took
  // it for forgetting and asked nearly every word every day)
  test('a fit to slips never asks for far more reviews, and heavy numbers from before are held back', () async {
    final store = Store(MemoryBackend());
    store.open();
    final words = [for (var i = 0; i < 60; i++) _word(1, i + 1, '词$i', 'ci$i', 'w$i')];
    var clock = 10000;
    final lm = LM(store, Vocab(words), random: LcgRandom(7), clock: () => clock, tzOffset: 0);
    final slip = LcgRandom(3);
    for (var day = 0; day < 40; day++) {
      clock = 10000 + day * 1440;
      for (final w in words) {
        lm.answer(w, Ans('m', slip.next() > .125, ms: 1500));
      }
    }
    double load(List<double> w) => fsrs.loadOf(w, lm.seqs(), 0);
    final most = fsrs.fitLoadMost(fsrs.recallOf(lm.seqs(), 0)) * load(fsrs.w0) + 1e-6;
    // what 2.0.9 could have saved: hardly any growth of a memory
    final heavy = List<double>.of(fsrs.w0)
      ..[8] = LM.lb(8)
      ..[10] = LM.lb(10)
      ..[20] = LM.ub(20);
    expect(load(heavy), greaterThan(most), reason: 'the numbers of this test are too light');
    lm.W = heavy;
    lm.wMeta = {'w': heavy, 'n': 500, 'at': clock, 'll': .3, 'll0': .4};
    final res = await lm.optimize(true);
    expect(res!['used'], isTrue);
    expect(load(lm.W), lessThanOrEqualTo(most * 1.01));
  });

  test('FSRS handles backwards clock jump, timezone shift, and 30k log cap without NaN or crash', () {
    final store = Store(MemoryBackend());
    store.open();
    final w = _word(1, 1, '天', 'tiān', 'w0');
    var clock = 50000;
    final lm = LM(store, Vocab([w]), random: LcgRandom(19), clock: () => clock, tzOffset: 0);

    lm.answer(w, Ans('m', true, ms: 1200));
    final first = lm.mem[w.id]!;
    expect(first.w[1].isFinite, isTrue);

    // Clock jumps backwards by 10,000 minutes
    clock = 40000;
    lm.answer(w, Ans('m', true, ms: 900));
    final afterBack = lm.mem[w.id]!;
    expect(afterBack.w[0].isFinite, isTrue);
    expect(afterBack.w[1].isFinite && afterBack.w[1] > 0, isTrue);
    expect(lm.rEff(w.id, afterBack, clock).isFinite, isTrue);

    // Timezone shift (e.g. UTC -> UTC+7 crossing midnight)
    final lmTz = LM(store, Vocab([w]), random: LcgRandom(19), clock: () => 50000, tzOffset: -420);
    expect(lmTz.rEff(w.id, lmTz.mem[w.id]!, 50000).isFinite, isTrue);

    // 30k log rollover cap keeps the newest 30,000 entries sorted chronologically
    final big = [for (var i = 0; i < 30500; i++) LogE(i, w.id, 'm', 3, 800, null, 0)];
    lm.restoreLogs(big);
    final kept = lm.allLog();
    expect(kept.length, equals(30000));
    expect(kept.first.t, equals(500));
    expect(kept.last.t, equals(30499));
  });
}
