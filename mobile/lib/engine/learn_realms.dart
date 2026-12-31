part of 'learn.dart';

/// Realms, placement test, weekly stages, and tribulation trials on [LM].
extension LMRealms on LM {

  int realm() {
    final i = lvInfo;
    if (i == null) return 0;
    if (isInt(i['r'])) return (i['r'] as num).toInt();
    if (i['src'] == 'manual') return 0;
    if (i['m'] == 6) return 7;
    return (i['lv'] as num).toInt();
  }

  bool gateOpen() => lvInfo != null && LM._truthy(lvInfo!['gate']);
  int topLevel() => levels.last;
  int realmLevel(int r) => math.max(1, math.min(topLevel(), r));
  bool isFinal(int r) => r >= 10 || (r >= 7 && !gateOpen()) || r > topLevel();
  int baseLevel() {
    final r = realm();
    return r < 1 ? _handLevel() : realmLevel(r);
  }

  /// a level picked from a list, which older versions offered: it counts only for who really studied there. Without
  /// that everybody could open HSK 6 on the first day (Josh, 31 Dec 2026)
  int _handLevel() {
    final i = lvInfo;
    if (i == null || i['src'] != 'manual') return 1;
    final l = (i['lv'] as num).toInt();
    return l <= 1 || studied(l) ? l : 1;
  }

  /// this many of a level's words strong (level 7 of 20, days of reviews) = the learner has studied there. Words only
  /// met do not count: the word list is open at every level, and a few rounds there must not open the level itself
  static const studiedMin = 30;
  bool studied(int l) {
    if (mem.length < studiedMin) return false;
    var n = 0;
    for (final d in by(l)) {
      if (levelOf(mem[d.id]) >= 7 && ++n >= studiedMin) return true;
    }
    return false;
  }

  int curLevel() {
    final top = topLevel();
    for (var l = baseLevel(); l <= top; l++) {
      if (by(l).any((d) => !mem.containsKey(d.id))) return l;
    }
    return top;
  }

  /// history entries: [realm, time, 'test'|'bt', quality 1–4]
  void setRealm(int r, String src, [Json? extra]) {
    final e = <Object>[r, now(), src];
    if (extra != null && LM._truthy(extra['grade'])) e.add(extra['grade']);
    final prevR = realm();
    final old = lvInfo?['hist'];
    var hist = [...(old is List ? old : const []), e];
    if (hist.length > 30) hist = hist.sublist(hist.length - 30);
    final x = Map<String, dynamic>.from(extra ?? {});
    x.remove('grade');
    final next = <String, dynamic>{
      ...?lvInfo,
      ...x,
      'r': r,
      'lv': math.max(1, math.min(9, r)),
      'src': src,
      'at': now(),
      'hist': hist,
    };
    if (r > prevR && !x.containsKey('stab')) next.remove('stab');
    if (!x.containsKey('jp')) next.remove('jp');
    lvInfo = next;
    ls.set('xc_lvl', lvInfo);
  }

  void restoreLevel(Object? o, {bool clear = false}) {
    if (o is! Map) {
      if (clear && o == null) {
        lvInfo = null;
        ls.remove('xc_lvl');
      }
      return;
    }
    final lv = o['lv'], src = o['src'];
    if (!(lv is num && lv >= 1 && lv <= 9 && const ['test', 'manual', 'bt'].contains(src))) return;
    int? num_(Object? x) => isFin(x) ? jsRound(x as num) : null;
    final r = o['r'], m = o['m'], per = o['per'], th = o['th'], pt = o['pt'], hist = o['hist'];
    final info = <String, dynamic>{
      'lv': lv,
      'src': src,
      'at': isFin(o['at']) ? o['at'] : now(),
      'r': isInt(r) && (r as num) >= 0 && r <= 10 ? r : null,
      'hist': hist is List ? (() {
        final l = hist.where(LM.okHist).toList();
        return l.length > 30 ? l.sublist(l.length - 30) : l;
      })() : null,
      'm': isInt(m) && (m as num) >= 0 && m <= 6 ? m : null,
      'per': per is List && per.length == 6 && per.every(isFin) ? per : null,
      'th': th is List && th.length == 2 && th.every(isFin) && (th[1] as num) > 0
          ? [th[0], math.max(0.15, (th[1] as num).toDouble())]
          : null,
      'pt': pt is List ? (() {
        final l = pt.where(isFin).toList();
        return l.length > 5 ? l.sublist(l.length - 5) : l;
      })() : null,
      'gate': num_(o['gate']),
      'gs': LM._truthy(o['gs']) ? 1 : null,
      'stab': num_(o['stab']),
      'jp': num_(o['jp']),
    };
    info.removeWhere((k, v) => v == null);
    lvInfo = info;
    if (LM._truthy(info['gate'])) info['gs'] = 1;
    ls.set('xc_lvl', lvInfo);
  }

  void gateSeen() {
    if (lvInfo != null) {
      lvInfo!['gs'] = 1;
      ls.set('xc_lvl', lvInfo);
    }
  }

  Map<int, List<Word>> placementBank() {
    if (_pb != null) return _pb!;
    final pb = <int, List<Word>>{};
    final seen = <String>{};
    for (final l in LM.plv) {
      pb[l] = by(l).where((d) {
        final c = chars(d.h);
        return c.length <= 4 && (l < 3 || c.length >= 2) && (l == 1 || c.any((x) => !seen.contains(x))) && d.pm != 0 && LM.clozeOK(d);
      }).toList();
      for (final d in by(l)) {
        seen.addAll(chars(d.h));
      }
    }
    return _pb = pb;
  }

  List<String>? ptPieces(Word d) {
    final key = '${d.l}|${d.h}|${d.z}|${d.zp ?? ''}';
    if (_ptPiecesCache.containsKey(key)) return _ptPiecesCache[key];
    final l = d.l;
    final p = pieces(d, LM.piecesMax(l), commas: l >= 4);
    if (p == null || p.length < LM.ptMinPieces(l)) return _ptPiecesCache[key] = null;
    bool timeAt(int i) => i < p.length && LM._ptTimeWords.any((w) => p[i].startsWith(w));
    if (timeAt(0) || timeAt(1)) return _ptPiecesCache[key] = null;
    if (p.where((x) => LM._ptPreps.any((w) => x.startsWith(w))).length >= 2) return _ptPiecesCache[key] = null;
    return _ptPiecesCache[key] = p;
  }
  /// how hard a placement question is; a sentence gap up to HSK 4 shows its translation, so it counts as easier
  double itemB(int l, String q, Word? d) =>
      l - 0.5 + (q == 'c' && l <= 4 ? 0.0 : (LM.ptDQ[q] ?? 0)) + (l >= 5 ? 0.15 : 0) + (d != null ? wdiff(d) * 0.8 : 0);

  List<double> posterior(PtState st) {
    var post = [for (final t in LM.grid) -t / 3.5];
    for (final it in st.items) {
      final b = itemB(it.l!, it.q!, it.d);
      final g = LM.ptGuess(it), ok = it.r == 'ok', slip = LM.ptSlipFor(it.q);
      post = [for (var i = 0; i < post.length; i++) post[i] + math.log(LM.likelihood(ok, LM.pKnow(LM.grid[i], b), g, slip))];
    }
    final mx = maxOf(post);
    post = [for (final p in post) math.exp(p - mx)];
    final s = sumOf(post);
    return [for (final p in post) p / s];
  }

  PtState ptStart() {
    placementBank();
    return PtState();
  }

  /// Expected Fisher information for an item of difficulty [b] and guess rate [g] averaged over the current posterior.
  double _fisherInfo(List<double> post, double b, double g, double slip) {
    var info = 0.0;
    for (var i = 0; i < LM.grid.length; i++) {
      final w = post[i];
      if (w < 1e-6) continue;
      final pk = LM.pKnow(LM.grid[i], b);
      final p = pk * (1 - slip) + (1 - pk) * g;
      final dp = LM.ptK * pk * (1 - pk) * (1 - slip - g);
      info += w * (dp * dp) / math.max(1e-6, p * (1 - p));
    }
    return info;
  }

  /// the next question: three warm-ups (HSK 1, 2, 3), then aimed by Maximum Fisher Information near the estimate,
  /// ensuring boundary levels have enough evidence while avoiding wasting 20+ trivial items on advanced learners.
  Item? ptNext(PtState st) {
    final n = st.items.length;
    if (n >= LM.ptN) return null;
    final s = ptStats(st);
    final post = st.post!;
    double ge(int lv) {
      var a = 0.0;
      for (var i = 0; i < LM.grid.length; i++) {
        if (LM.grid[i] >= lv - 1e-9) a += post[i];
      }
      return a;
    }

    int l;
    if (n < 3) {
      l = n + 1;
    } else {
      // Score each level by expected Fisher information around the current posterior.
      var bestL = cli(jsRound(s.mean + 0.5), 1, 6);
      var bestI = -1.0;
      for (var k = 1; k <= 6; k++) {
        final b = k - 0.5 + (k >= 5 ? 0.15 : 0);
        final g = k >= 4 ? 0.15 : 0.35;
        final info = _fisherInfo(post, b, g, LM.ptSlip) * (0.9 + R() * 0.2);
        if (info > bestI) {
          bestI = info;
          bestL = k;
        }
      }
      l = bestL;
      if (s.mean >= 4.3) {
        final c5 = st.items.where((x) => x.l == 5).length, c6 = st.items.where((x) => x.l == 6).length;
        l = c5 == c6 ? (s.mean >= 5.5 ? 6 : 5) : (c5 < c6 ? 5 : 6);
      }
      // Every level up to just above the estimate gets enough verification questions (boundary levels prioritized).
      final top = cli(s.mean.floor() + 1, 1, 6);
      final short = [for (var k = 1; k <= top; k++) if (LM.ptShort(st, k, s.mean, ge(k))) k];
      if (short.isNotEmpty && R() < 0.7) l = short.last;
    }
    final mix = Map.of(LM.ptMix[l]!);
    if (!ptTts && mix.containsKey('lm')) {
      final w = mix.remove('lm')!;
      final k = l >= 5 ? 'pm' : 'p';
      mix[k] = (mix[k] ?? 0) + w;
    }
    int cnt(String q) => st.items.where((x) => x.l == l && x.q == q).length;
    // Precompute noisy sort keys once so comparator obeys strict weak ordering.
    final scoredTypes = <(double, String)>[
      for (final q in mix.keys) (cnt(q) / mix[q]! + (R() - 0.5) * 0.3, q),
    ];
    jsSort(scoredTypes, (a, b) => a.$1 - b.$1);
    for (final entry in scoredTypes) {
      final it = _ptItem(st, l, entry.$2);
      if (it != null) return it;
    }
    return _ptItem(st, l, 'm');
  }

  Item? _ptItem(PtState st, int l, String q) {
    var pool = _pb![l]!.where((d) => !st.used.contains(d.id)).toList();
    if (q == 'wo') {
      // sentences: from the whole level (a word list's own example sentences), one right order only
      pool = by(l).where((d) => !st.used.contains(d.id) && !st.sent.contains(d.z) && ptPieces(d) != null).toList();
      pool = grammarFirst(pool, l);
    } else if (q == 'c') {
      pool = pool.where(LM.clozeOK).toList();
    } else if (q == 'lm') {
      pool = pool.where((d) => said(d.h, d.p)).toList();
    }
    if (pool.isEmpty) return null;
    final fresh = pool.where((d) => !chars(d.h).any(st.chars.contains)).toList();
    final src = q != 'wo' && fresh.isNotEmpty ? fresh : pool;
    final d = src[(R() * math.min(src.length, q == 'wo' ? math.max(8, src.length ~/ 3) : src.length)).floor()];
    st.used.add(d.id);
    st.sent.add(d.z);
    st.chars.addAll(chars(d.h));
    final it = Item.q(d, q, l: l, limit: LM.ptSec(q));
    if (q == 'wo') {
      final pc = ptPieces(d)!;
      var sh = shuf(pc);
      for (var k = 0; k < 6 && sh.join() == pc.join(); k++) {
        sh = shuf(pc);
      }
      it.apply(QMat(parts: sh));
    } else {
      it.apply(question(d, q, l >= 4 ? 0.85 : 0.5, LM.ptOpts(l)));
    }
    return it;
  }

  void ptAnswer(PtState st, Item it, String r) {
    it.r = r;
    st.items.add(it);
  }

  PtResult ptResult(PtState st) {
    final s = ptStats(st);
    double ge(int l) {
      var a = 0.0;
      for (var i = 0; i < LM.grid.length; i++) {
        a += LM.grid[i] >= l - 1e-9 ? st.post![i] : 0;
      }
      return a;
    }

    final lvN = [for (final l in LM.plv) st.items.where((x) => x.l == l).length];
    final lvOk = [for (final l in LM.plv) st.items.where((x) => x.l == l && x.r == 'ok').length];
    bool pass(int l) {
      final n = lvN[l - 1], ok = lvOk[l - 1];
      final g = ge(l);
      if (n < LM._ptNeedAt(l, g)) return false;
      return g >= (l >= 5 ? 0.92 : 0.85) && ok / n >= (l >= 5 ? 0.8 : 0.75);
    }

    var m = 0;
    for (final l in LM.plv) {
      if (pass(l)) {
        m = l;
      } else {
        break;
      }
    }
    final per = [
      for (final l in LM.plv)
        jsRound(
          () {
            var a = 0.0;
            for (var i = 0; i < LM.grid.length; i++) {
              a += st.post![i] * LM.pKnow(LM.grid[i], l - 0.5);
            }
            return a;
          }() *
              100,
        ),
    ];
    final right = st.items.where((x) => x.r == 'ok').length, idk = st.items.where((x) => x.r == 'idk').length;
    return PtResult(m, math.min(6, m + 1), s.mean, s.sd, per, right, idk, st.items.length, lvN: lvN, lvOk: lvOk);
  }

  void restoreExtra(Json? o) {
    if (o == null) return;
    final t = o['tests'];
    if (t is List) {
      final l = t.where(isFin).map((x) => jsRound(x as num)).toList();
      tests = l.length > 30 ? l.sublist(l.length - 30) : l;
      ls.set('xc_tests', tests);
    }
    if (o['rest'] is List) setRest((o['rest'] as List).toList());
    if (o['days'] is List) {
      final l = (o['days'] as List).where(isInt).map((x) => (x as num).toInt()).toList();
      days0 = l.length > 730 ? l.sublist(l.length - 730) : l;
      ls.set('xc_days', days0);
    }
    if (o['mock'] is List) {
      final l = (o['mock'] as List)
          .where((x) => x is List && x.length >= 5 && isFin(x[0]) && x[1] is num && ((x[1] >= 1 && x[1] <= 9) || x[1] == 101 || x[1] == 102))
          .map((x) => x as List<dynamic>)
          .toList();
      mocks = l.length > 50 ? l.sublist(l.length - 50) : l;
      ls.set('xc_mock', mocks);
    }
    if (o.containsKey('amb')) {
      final a = o['amb'];
      amb = a is List ? a.whereType<String>().take(500).toSet() : {};
      ls.set('xc_amb', amb.toList());
    }
    if (o.containsKey('game')) {
      final g = o['game'];
      game = g is Map ? Map<String, dynamic>.from(g) : {};
      ls.set('xc_game', game);
    }
  }

  int nextTestAt() => tests.isNotEmpty ? tests.reduce(math.max) + LM.week : 0;
  bool canTest() => now() >= nextTestAt();
  void noteTest() {
    tests = [...tests, now()];
    if (tests.length > 30) tests = tests.sublist(tests.length - 30);
    ls.set('xc_tests', tests);
  }

  /// stage share = (solid words + ½ × the test's estimate for the words not solid yet) ÷ the level's words
  Float32List credit(int l) {
    final w = by(l);
    final p = testP(l);
    final c = Float32List(w.length);
    for (var j = 0; j < w.length; j++) {
      final e = mem[w[j].id];
      if (solid(e)) {
        c[j] = 1;
        continue;
      }
      if (p == null) continue;
      final ok = e != null ? LM.lastOk(e) : null;
      if (ok == false) continue;
      c[j] = 0.5 * (ok == true ? math.max(p[j], 0.9) : p[j]);
    }
    return c;
  }

  Stage? stage([int? r0]) {
    final r = r0 ?? realm();
    if (r < 1) return null;
    final l = realmLevel(r), w = by(l);
    if (isFinal(r)) {
      return Stage(i: 3, share: 1, solid: w.length, test: 0, testShare: 0, total: w.length, need: 0, fin: true);
    }
    final c = credit(l);
    var n = 0;
    var sum = 0.0, est = 0.0;
    for (var j = 0; j < c.length; j++) {
      sum += c[j];
      if (c[j] == 1) {
        n++;
      } else {
        est += c[j] * 2;
      }
    }
    final share = sum / w.length;
    final need = math.max(0, (w.length * 0.8 - sum).ceil());
    return Stage(
      i: share >= 0.8 ? 3 : (share >= 0.5 ? 2 : (share >= 0.25 ? 1 : 0)),
      share: share,
      solid: n,
      test: jsRound(est),
      testShare: (sum - n) / w.length,
      total: w.length,
      need: need,
    );
  }

  // ---------------------------------------------------------------- a stable realm
  Stab stability([int? r0]) {
    final r = r0 ?? realm();
    if (r < 2) return const Stab(ok: true);
    final p = realmLevel(r - 1), t = now(), t0 = t - 30 * 1440, pre = '$p:';
    final stab = lvInfo?['stab'];
    if (lvInfo != null && LM._truthy(stab) && t - (stab as num) < 30 * 1440) {
      return _stabCheck(p, pre, math.max(t0, stab.toInt()), t, true);
    }
    return _stabCheck(p, pre, t0, t, false);
  }

  Stab _stabCheck(int p, String pre, int t0, int t, bool after) {
    final seen = <String>{};
    var n = 0, c = 0;
    _forEachLogRev((e) {
      if (e.t < t0 || (after && e.t == t0)) return false;
      // Exclude mock/exam (8), placement (16), and hint (32) answers from realm-stability accuracy.
      if (!e.id.startsWith(pre) || e.f & 56 != 0 || !LM.quiz.contains(e.q)) return true;
      final k = '${e.id}@${dayOf(e.t)}';
      final m = mem[e.id];
      if (seen.contains(k) || m == null || dayOf(m.i) >= dayOf(e.t)) return true;
      seen.add(k);
      n++;
      if (e.g > 1) c++;
      return true;
    });
    var rs = 0.0;
    var rn = 0;
    for (final d in by(p)) {
      final e = mem[d.id];
      if (e == null) continue;
      rs += rNowE(e, t);
      rn++;
    }
    final double? acc = n > 0 ? c / n : null;
    final double? rec = rn > 0 ? rs / rn : null;
    final badAcc = n >= 15 && acc! < 0.7, badRec = !after && rn >= 20 && rec! < 0.6;
    return Stab(
      ok: !(badAcc || badRec),
      P: p,
      n: n,
      acc: acc,
      rn: rn,
      rec: rec,
      why: badAcc ? 'acc' : (badRec ? 'rec' : null),
    );
  }

  List<Word> stabWords([int n = 15]) {
    final s = stability();
    if (s.ok) return [];
    final t = now();
    final l = <(double, Word)>[for (final d in by(s.P!)) if (mem.containsKey(d.id)) (rNowE(mem[d.id], t), d)];
    jsSort(l, (a, b) => a.$1 - b.$1);
    return l.take(n).map((p) => p.$2).toList();
  }

  bool stabDone(int right, int total) {
    if (total == 0 || right / total < 0.8) return false;
    lvInfo = {...?lvInfo, 'stab': now()};
    ls.set('xc_lvl', lvInfo);
    return true;
  }

  bool btReady() {
    final r = realm();
    return r >= 1 && !isFinal(r) && stage(r)!.i == 3 && stability(r).ok;
  }

  bool btOpen() => btReady() || makeupOpen();
  bool makeupOpen() => realm() == 7 && !gateOpen() && levels.contains(6);

  Trib btStart() {
    placementBank();
    final r = realm(), makeup = makeupOpen(), l = makeup ? 6 : realmLevel(r);
    final hard = l >= 4 ? 0.85 : 0.6;
    final base = (l <= 6 && _pb![l] != null && _pb![l]!.length >= 40 ? _pb![l]! : by(l)).where(LM.clozeOK).toList();
    final pool = shuf(base.length >= 40 ? base : by(l));
    final used = <String>{};
    final items = <Item>[];
    final sts = <StrikeRes>[];
    Word? take(bool Function(Word) ok) {
      Word? d;
      for (final x in pool) {
        if (!used.contains(x.id) && ok(x)) {
          d = x;
          break;
        }
      }
      if (d == null) {
        for (final x in shuf(by(l))) {
          if (!used.contains(x.id) && ok(x)) {
            d = x;
            break;
          }
        }
      }
      if (d != null) used.add(d.id);
      return d;
    }

    for (final s in LM.strikes) {
      if (s.band && l < 7) continue;
      if (s.tts && !ttsReady()) {
        sts.add(StrikeRes(s.k, s.hz, s.py, 0, skipped: true));
        continue;
      }
      var n = 0;
      if (s.q == 'wo') {
        // 语: the realm's own sentences in order, those that show the level's grammar first
        final src = grammarFirst(by(l).where((x) => !used.contains(x.id) && ptPieces(x) != null).toList(), l);
        final top = shuf(src.take(math.max(8, src.length ~/ 3)).toList());
        final said = <String>{};
        for (final d in top) {
          if (n >= s.n) break;
          if (!said.add(d.z)) continue;
          used.add(d.id);
          final pc = ptPieces(d)!;
          var sh = shuf(pc);
          for (var k = 0; k < 6 && sh.join() == pc.join(); k++) {
            sh = shuf(pc);
          }
          items.add(Item.q(d, 'wo', l: l, strike: s.k)..apply(QMat(parts: sh)));
          n++;
        }
        sts.add(StrikeRes(s.k, s.hz, s.py, n));
        continue;
      }
      for (var i = 0; i < s.n; i++) {
        final d = take((x) => s.q == 'c' || s.q == 't' ? LM.clozeOK(x) : !s.tts || said(x.h, x.p));
        if (d == null) break;
        final it = Item.q(d, s.q, l: l, strike: s.k);
        if (s.timed) it.limit = LM.limitOf(l);
        it.apply(question(d, s.q, hard));
        items.add(it);
        n++;
      }
      sts.add(StrikeRes(s.k, s.hz, s.py, n, timed: s.timed));
    }
    return Trib(r, l, makeup, items, sts);
  }

  TribResult btFinish(Trib st) {
    final cut = LM.cutOf(st.L);
    final res = <StrikeRes>[];
    for (final s in st.strikes) {
      if (s.skipped) {
        res.add(StrikeRes(s.k, s.hz, s.py, s.n, timed: s.timed, skipped: true, right: 0, pass: true));
        continue;
      }
      final its = st.items.where((x) => x.strike == s.k).toList();
      final right = its.where((x) => x.r == 'ok').length;
      res.add(StrikeRes(s.k, s.hz, s.py, s.n, timed: s.timed, right: right, pass: right >= (its.length * 0.7).ceil()));
    }
    final n = st.items.length, right = st.items.where((x) => x.r == 'ok').length;
    final acc = n > 0 ? right / n : 0.0;
    final pass = res.every((x) => x.pass) && acc >= cut;
    noteTest();
    var grade = 0;
    var gate = false;
    if (pass) {
      grade = right == n && !res.any((x) => x.skipped)
          ? 4
          : (acc >= math.min(cut + 0.15, 0.97) ? 3 : (acc >= math.min(cut + 0.08, 0.93) ? 2 : 1));
      final th = testTh();
      final x = <String, dynamic>{'grade': grade};
      if (th != null && st.L <= 6) x['th'] = [LM.r2(math.max(th[0], st.L.toDouble())), LM.r2(math.min(th[1], 0.6))];
      if (st.makeup) {
        x['gate'] = now();
        setRealm(7, 'bt', x);
        gate = true;
      } else {
        if (st.r + 1 == 7) x['gate'] = now();
        setRealm(st.r + 1, 'bt', x);
        gate = st.r + 1 == 7;
      }
    }
    return TribResult(
      pass: pass,
      need: cut,
      acc: acc,
      right: right,
      n: n,
      grade: grade,
      gate: gate,
      strikes: res,
      r: realm(),
      makeup: st.makeup,
      weak: st.items.where((x) => x.r != 'ok').map((x) => x.d).toList(),
    );
  }

  /// the quality of each realm reached by a breakthrough: {realm: 1–4} (best kept)
  Map<int, int> grades() {
    final g = <int, int>{};
    final h = lvInfo?['hist'];
    if (h is List) {
      for (final e in h) {
        if (e is List && e.length > 3 && e[2] == 'bt' && LM._truthy(e[3])) {
          final r = (e[0] as num).toInt();
          g[r] = math.max(g[r] ?? 0, (e[3] as num).toInt());
        }
      }
    }
    return g;
  }

  // ---------------------------------------------------------------- the placement test is the way in
  List<num> ptTimes() {
    final i = lvInfo;
    if (i == null) return [];
    if (i['pt'] is List) return (i['pt'] as List).whereType<num>().toList();
    final hist = i['hist'];
    return i['src'] == 'test' || (hist is List && hist.any((h) => h is List && h.length > 2 && h[2] == 'test'))
        ? [(i['at'] as num?) ?? 0]
        : [];
  }

  String? ptOpen() {
    final t = ptTimes();
    if (t.isEmpty) return realm() == 0 ? (canTest() ? 'first' : 'wait') : null;
    if (t.length == 1 && now() - t[0] <= 14 * 1440 && lvInfo != null && lvInfo!['src'] == 'test' && lvInfo!['jp'] == null) {
      return 'retake';
    }
    return null;
  }

  num ptRetakeUntil() {
    final t = ptTimes();
    return t.length == 1 ? t[0] + 14 * 1440 : 0;
  }

  void placementDone(PtResult res) {
    final t = ptTimes();
    noteTest();
    var pt = [...t, now()];
    if (pt.length > 5) pt = pt.sublist(pt.length - 5);
    setRealm(math.min(6, res.m + 1), 'test', {
      'm': res.m,
      'per': res.per,
      'th': [LM.r2(res.mean), LM.r2(math.max(0.15, res.sd))],
      'pt': pt,
    });
  }

  /// the change-level test of a learner who has a realm (the Chapter Map, once in 14 days): it can only lift the realm,
  /// never lower it, and leaves the placement's own retake alone. True when it did.
  bool placementJump(PtResult res) {
    final r = math.min(6, res.m + 1);
    noteTest();
    if (r <= realm()) return false;
    final hasPt = lvInfo?['pt'] is List;
    setRealm(r, 'test', {
      'm': res.m,
      'per': res.per,
      'th': [LM.r2(res.mean), LM.r2(math.max(0.15, res.sd))],
      'jp': now(),
      if (!hasPt && ptTimes().isEmpty) 'pt': const <num>[],
    });
    return true;
  }

  // ---------------------------------------------------------------- what the placement test says about words
  List<double>? testTh() {
    final i = lvInfo;
    if (i == null) return null;
    if (i['th'] is List) return (i['th'] as List).map((x) => (x as num).toDouble()).toList();
    final per = i['per'];
    if (per is! List || i['src'] == 'manual') return null;
    var best = 0.0, err = 1e9;
    for (final t in LM.grid) {
      var e = 0.0;
      for (var k = 0; k < LM.plv.length; k++) {
        final d = LM.pKnow(t, LM.plv[k] - 0.5) - (per[k] as num) / 100;
        e += d * d;
      }
      if (e < err) {
        err = e;
        best = t;
      }
    }
    return [best, 0.5];
  }
  Float32List? testP(int l) {
    final th = testTh();
    if (th == null || l > 6) return null;
    final key = '$l:${th.join(',')}';
    if (_tp != null && _tp!.key == key) return _tp!.p;
    final m = th[0], sd = math.max(0.15, th[1]);
    final w = [
      for (final t in LM.grid)
        math.exp(-0.5 * ((t - m) / sd) * ((t - m) / sd)),
    ];
    final ws = sumOf(w);
    if (ws <= 0 || !ws.isFinite) return null;
    final words = by(l);
    final p = Float32List(words.length);
    for (var j = 0; j < words.length; j++) {
      final b = itemB(l, 'f', words[j]);
      var s = 0.0;
      for (var i = 0; i < LM.grid.length; i++) {
        if (w[i] > 1e-6) s += w[i] * LM.pKnow(LM.grid[i], b);
      }
      p[j] = s / ws;
    }
    _tp = (key: key, p: p);
    return p;
  }
}
