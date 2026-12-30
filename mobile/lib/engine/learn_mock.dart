part of 'learn.dart';

/// HSK simulation paper builder, scorer, and history persistence on [LM].
extension LMMock on LM {
  /// a word to swap into the sentence for "is this what you heard": same kind and length, another meaning
  Word? swapFor(Word d) {
    final n = charLen(d.h), dm = m1(d).toLowerCase();
    final c = by(d.l)
        .where((x) => x.id != d.id && charLen(x.h) == n && x.g == d.g && !d.z.contains(x.h) && m1(x).toLowerCase() != dm && x.pk != d.pk)
        .toList();
    return c.isEmpty ? null : c[(R() * c.length).floor()];
  }

  /// words that sound like it (same pinyin without tones, same length), for writing the character from pinyin
  List<Word> soundAlikes(Word d) {
    return (ix().byPk[d.pk] ?? const <Word>[])
        .where((x) => x.id != d.id && x.h != d.h && charLen(x.h) == charLen(d.h))
        .toList();
  }

  int get mockN => mockL <= 3 ? 3 : 4;

  QMat mockQ(Word d, String q) {
    final n = mockN;
    switch (q) {
      case 'l' || 'ls':
        final o = wordOpts(d, 'l', 0.3, n, false, true);
        return QMat(words: o, ans: o.indexOf(d));
      case 'm' || 'c':
        final o = wordOpts(d, q, 0.8, n, false, true);
        return QMat(words: o, ans: o.indexOf(d));
      case 't' || 'lt':
        return transOpts(d, 0.8, n);
      case 'lj':
        final x = R() < 0.5 ? swapFor(d) : null;
        return QMat(words: [x ?? d], ans: x == null ? 0 : 1);
      case 'wh':
        // the real paper has it written; typed with the phone's Chinese keyboard (the options stay for practice)
        if (mockL <= 6) return const QMat(typed: true);
        final seen = <String>{d.h};
        final o = <Word>[d];
        for (final x in [...shuf(soundAlikes(d)), ...wordOpts(d, 'f', 1)]) {
          if (o.length == n) break;
          if (seen.add(x.h)) o.add(x);
        }
        final s = shuf(o);
        return QMat(words: s, ans: s.indexOf(d));
      case 'wo':
        final p = ptPieces(d) ?? pieces(d, LM.piecesMax(d.l), commas: d.l >= 4);
        if (p == null) return question(d, 'm', 0.8);
        var s = shuf(p);
        for (var k = 0; k < 4 && s.join() == p.join(); k++) {
          s = shuf(p);
        }
        return QMat(parts: s);
    }
    return question(d, q, 0.8);
  }

  Mock mockExam(int l, {bool short = false}) {
    final L = math.min(l, 6);
    mockL = L;
    final paper = LM.mockPaper[L]!;
    final own = shuf(data.where((d) => d.l == l).toList());
    final low = shuf(data.where((d) => d.l < l).toList());
    // sentence questions take the level's sentences that show its grammar points first
    final ownG = grammarFirst(own, L);
    final used = <String>{};
    Word? take(bool Function(Word) ok, [bool g = false]) {
      final mine = g ? ownG : own;
      final first = R() < 0.7 || low.isEmpty ? mine : low;
      for (final src in [first, identical(first, mine) ? low : mine]) {
        for (final x in src) {
          if (!used.contains(x.id) && ok(x)) {
            used.add(x.id);
            return x;
          }
        }
      }
      return null;
    }

    final fit = <String, bool Function(Word)>{
      'l': (d) => said(d.h, d.p),
      'm': (_) => true,
      'c': LM.clozeOK,
      't': LM.clozeOK,
      'ls': LM.clozeOK,
      'lt': LM.clozeOK,
      'lj': (d) => LM.clozeOK(d) && charLen(d.z) <= 24,
      'wh': (d) => LM.clozeOK(d) && charLen(d.h) <= 2 && soundAlikes(d).isNotEmpty,
      'wo': (d) => ptPieces(d) != null || pieces(d, LM.piecesMax(d.l), commas: d.l >= 4) != null,
    };
    final parts = <({String k, int n, int sec})>[];
    final items = <Item>[];
    for (var s = 0; s < 3; s++) {
      final part = LM.mockSections[s];
      var n = paper.n[s];
      if (n == 0 || (part == 'listen' && !ttsReady())) continue;
      var sec = paper.min[s] * 60;
      if (short) {
        final m = math.max(3, (n / 3).round());
        sec = math.max(180, (sec * m / n / 60).round() * 60);
        n = m;
      }
      final mine = <Item>[];
      LM.split(n, LM.mockMix(part, L)).forEach((q, k) {
        for (var i = 0; i < k; i++) {
          var d = q == 'wo'
              ? (take((x) => ptPieces(x) != null, true) ?? take(fit[q]!, true))
              : take(fit[q]!, q == 'c' || q == 'lj');
          var qq = q;
          if (d == null && q != 'l' && q != 'm') {
            qq = part == 'listen' ? 'l' : (part == 'read' ? 'm' : 'wh');
            d = take(fit[qq]!);
          }
          if (d != null) mine.add(Item.q(d, qq, part: part));
        }
      });
      if (mine.isEmpty) continue;
      items.addAll(mine);
      parts.add((k: part, n: mine.length, sec: sec));
    }
    return Mock(l, parts, items, parts.fold<int>(0, (a, p) => a + p.sec), !ttsReady(), short);
  }

  MockScore mockScore(Mock m) {
    final parts = <MockPart>[];
    for (final p in m.parts) {
      final its = m.items.where((it) => it.part == p.k).toList();
      final right = its.where((it) => it.ok == true).length;
      parts.add(MockPart(p.k, its.length, right, jsRound((right / math.max(1, its.length)) * 100)));
    }
    final total = parts.fold<int>(0, (a, p) => a + p.score), max = parts.length * 100;
    return MockScore(parts, total, max, jsRound(max * 0.6), max > 0 && total >= max * 0.6);
  }

  /// history: [time, level, total, max, [listen, read, write scores or null], seconds used, 1 = the short paper]
  void mockSave(Mock m, MockScore r, num used) {
    int? by(String k) {
      for (final p in r.parts) {
        if (p.k == k) return p.score;
      }
      return null;
    }

    mocks = [
      ...mocks,
      [now(), m.L, r.total, r.max, [for (final k in const ['listen', 'read', 'write']) by(k)], jsRound(used), if (m.short) 1],
    ];
    if (mocks.length > 50) mocks = mocks.sublist(mocks.length - 50);
    ls.set('xc_mock', mocks);
  }

  /// the same history entry for a paper from the written bank (app/paper.dart); since Dec 2026 also the result per
  /// kind of question {kind: [right, asked]} at index 7 (index 6 then always holds 1 = short or 0)
  void mockSaveRaw(int L, int total, int max, List<int?> parts, num used, bool short, [Map<String, List<int>>? kinds]) {
    mocks = [
      ...mocks,
      [now(), L, total, max, parts, jsRound(used), if (short || kinds != null) short ? 1 : 0, ?kinds],
    ];
    if (mocks.length > 50) mocks = mocks.sublist(mocks.length - 50);
    ls.set('xc_mock', mocks);
    addDay();
  }
}
