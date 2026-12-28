part of 'learn.dart';

/// Personal FSRS-6 parameter fitting and recall-calibration diagnostics on [LM].
/// [held] = no better fit, but the numbers used until now asked for too many reviews: [w] is what is left of them
typedef FitResult = ({List<double> w, double ll, double ll0, int n, bool held});

extension LMOptimizer on LM {
  int _countSpaced() {
    final lastT = <String, int>{};
    var n = 0;
    final l = allLog();
    final start = math.max(0, l.length - 12000);
    for (var i = start; i < l.length; i++) {
      final e = l[i];
      if (e.f & 1 != 0) continue;
      final m = mem[e.id];
      if (m != null && m.L != null) continue;
      final prev = lastT[e.id];
      if (prev != null && !sameDay(e.t, prev)) n++;
      lastT[e.id] = e.t;
    }
    return n;
  }

  List<List<List<int>>> seqs() {
    final by = <String, List<List<int>>>{};
    final l = allLog();
    final start = math.max(0, l.length - 12000);
    for (var i = start; i < l.length; i++) {
      final e = l[i];
      if (e.f & 1 != 0) continue;
      final m = mem[e.id];
      if (m != null && m.L != null) continue;
      (by[e.id] ??= []).add([e.t, e.g, e.f & 4 != 0 ? 1 : 0]);
    }
    return by.values.toList();
  }

  ({List<List<List<int>>> seqs, List<double> priors, List<double> dds, int spaced}) _seqsWithMeta() {
    final by = <String, List<List<int>>>{};
    final firstTime = <String, int>{};
    final l = allLog();
    final start = math.max(0, l.length - 12000);
    var spaced = 0;
    final lastT = <String, int>{};
    for (var i = start; i < l.length; i++) {
      final e = l[i];
      if (e.f & 1 != 0) continue;
      final m = mem[e.id];
      if (m != null && m.L != null) continue;
      final prev = lastT[e.id];
      if (prev != null && !sameDay(e.t, prev)) spaced++;
      lastT[e.id] = e.t;
      firstTime.putIfAbsent(e.id, () => e.t);
      (by[e.id] ??= []).add([e.t, e.g, e.f & 4 != 0 ? 1 : 0]);
    }
    // Reconstruct per-word difficulty (dd) and approximate prior character share at introduction time.
    final seqList = <List<List<int>>>[];
    final priors = <double>[];
    final dds = <double>[];
    final charFirst = <String, int>{};
    mem.forEach((id, e) {
      final w = idx[id];
      if (w == null || e.i == 0) return;
      for (final c in chars(w.h)) {
        final prev = charFirst[c];
        if (prev == null || e.i < prev) charFirst[c] = e.i;
      }
    });
    by.forEach((id, evs) {
      seqList.add(evs);
      final w = idx[id];
      if (w == null) {
        priors.add(0);
        dds.add(0);
      } else {
        final t0 = firstTime[id] ?? 0;
        final cs = chars(w.h).toSet();
        final known = cs.where((c) => (charFirst[c] ?? t0) < t0 - 2880).length;
        priors.add(cs.isEmpty ? 0 : known / cs.length);
        dds.add(wdiff(w));
      }
    });
    return (seqs: seqList, priors: priors, dds: dds, spaced: spaced);
  }

  /// [runner] runs the fit (the app passes Isolate.run, so the screen stays smooth)
  Future<Json?> optimize(
    bool force, {
    Future<FitResult> Function(FitResult Function())? runner,
  }) async {
    if (_fitting) return null;
    final meta = _seqsWithMeta();
    if (meta.spaced < LM.minFit && !force) return null;
    if (meta.spaced == 0) return null;
    final gen = _optGen;
    _fitting = true;
    try {
      final tzz = tz;
      final s = meta.seqs, pr = meta.priors, dd = meta.dds;
      final own = wMeta == null ? null : List<double>.of(W);
      // the fit, held back where it would ask for far more reviews; when it is no better than the defaults, the numbers
      // used until now are held back the same way
      FitResult job() {
        final f = fsrs.fitParams(s, tzz, priors: pr, dds: dd);
        final w = fsrs.easeFit(f.w, s, tzz, priors: pr, dds: dd);
        double lossOf(List<double> w) => fsrs.lossOf(w, s, tzz, priors: pr, dds: dd).ll / math.max(1, f.n);
        final ll = identical(w, f.w) ? f.ll : lossOf(w);
        if (ll >= f.ll0 - 0.002 && own != null) {
          final o = fsrs.easeFit(own, s, tzz, priors: pr, dds: dd);
          if (!identical(o, own)) return (w: o, ll: lossOf(o), ll0: f.ll0, n: f.n, held: true);
        }
        return (w: w, ll: ll, ll0: f.ll0, n: f.n, held: false);
      }

      final res = runner != null ? await runner(job) : job();
      if (_optGen != gen) return null;
      ls.set('xc_fit', {'at': now(), 'len': _logLen});
      final used = res.held || res.ll < res.ll0 - 0.002;
      if (used) {
        W = res.w.map((x) => jsRound(x * 1e4) / 1e4).toList();
        wMeta = {'w': W, 'n': res.n, 'at': now(), 'll': LM.r3(res.ll), 'll0': LM.r3(res.ll0)};
        ls.set('xc_w', wMeta);
      }
      return {'ll': res.ll, 'll0': res.ll0, 'n': res.n, 'used': used};
    } finally {
      _fitting = false;
    }
  }

  /// how good the memory model is for this learner: predicted vs real recall of every spaced review
  Json modelCheck() {
    final bands = [
      [0.0, 0.5],
      [0.5, 0.7],
      [0.7, 0.8],
      [0.8, 0.9],
      [0.9, 1.01],
    ].map((x) => {'a': x[0], 'b': x[1], 'n': 0, 'p': 0.0, 'y': 0}).toList();
    var n = 0;
    var pp = 0.0;
    var yy = 0;
    var ll = 0.0;
    final dec = _decay;
    final meta = _seqsWithMeta();
    for (var si = 0; si < meta.seqs.length; si++) {
      final q = meta.seqs[si];
      final pr = meta.priors[si], dd = meta.dds[si];
      List<double>? st;
      for (final a in q) {
        final t = a[0], g = a[1];
        final over = a.length > 2 && a[2] != 0;
        if (st != null && !sameDay(t, st[2])) {
          final p = cl(fsrs.rt((t - st[2]) / 1440, st[1], dec), 1e-4, 1 - 1e-4);
          final y = g > 1 ? 1 : 0;
          n++;
          pp += p;
          yy += y;
          ll -= y == 1 ? math.log(p) : math.log(1 - p);
          final b = bands.firstWhere((x) => p >= (x['a'] as double) && p < (x['b'] as double));
          b['n'] = (b['n'] as int) + 1;
          b['p'] = (b['p'] as double) + p;
          b['y'] = (b['y'] as int) + y;
        }
        st = step(st, g, t, st == null ? pr : 0.0, st == null ? dd : 0.0);
        if (over) st[0] = math.min(10.0, st[0] + 1.0);
      }
    }
    if (n == 0) return {'n': 0};
    return {
      'n': n,
      'pred': pp / n,
      'real': yy / n,
      'ece': bands.fold<double>(0, (s, b) => s + ((b['p'] as double) - (b['y'] as int)).abs()) / n,
      'll': ll / n,
      'own': wMeta != null,
      'bins': [
        for (final b in bands)
          if ((b['n'] as int) >= 10)
            {
              'a': b['a'],
              'b': math.min(1.0, b['b'] as double),
              'n': b['n'],
              'p': (b['p'] as double) / (b['n'] as int),
              'y': (b['y'] as int) / (b['n'] as int),
            },
      ],
    };
  }

  void maybeOptimize({
    Future<FitResult> Function(FitResult Function())? runner,
  }) {
    final o = ls.get('xc_fit', null);
    final l = _logLen;
    if (o is Map) {
      final lastAt = (o['at'] as num?)?.toInt() ?? 0;
      final lastLen = (o['len'] as num?)?.toInt() ?? 0;
      if (now() - lastAt < 1440) return;
      final enough = l < lastLen ||
          l - lastLen >= 100 ||
          (lastLen >= 28000 && allLog().where((e) => e.t > lastAt).length >= 100);
      if (!enough) return;
    }
    optimize(false, runner: runner).catchError((_) => null);
  }
}
