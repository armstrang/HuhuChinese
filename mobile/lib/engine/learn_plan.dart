part of 'learn.dart';

/// Cultivation days, five elements, guidance, goals, Stats insights, and backup/reset on [LM].
extension LMPlan on LM {
  /// JS new Date((day·1440 + TZ)·6e4 + EPOCH).getDay(): the weekday of that local day (1 Jan 2026 was a Thursday)
  int weekday(int day) => (day + 4) % 7;

  bool isRest(int day) => rest.contains(weekday(day));
  void setRest(List a) {
    final l = a.where((x) => isInt(x) && (x as num) >= 0 && x <= 6).map((x) => (x as num).toInt()).toList();
    rest = l.length > 2 ? l.sublist(0, 2) : l;
    ls.set('xc_rest', rest);
  }

  /// days with practice: from the answer log, plus the days a restored backup code brought
  Set<int> studyDays() {
    final s = <int>{...days0};
    for (final e in logA) {
      if (e.f & 16 == 0) s.add(dayOf(e.t));
    }
    for (final e in logR) {
      if (e.f & 16 == 0) s.add(dayOf(e.t));
    }
    return s;
  }

  /// today held practice that leaves no answer in the log: the first lessons, business words, grammar, speaking, a
  /// stage of a lesson, a paper (A-M1, 29 Dec 2026: ten days of only BCT or only grammar counted for nothing)
  void addDay() {
    ls.pendingAnswers?.add(addDay);
    onPractice?.call();
    final d = dayOf(now());
    if (days0.contains(d) || _loggedOn(d)) return;
    _keepDays([d]);
  }

  /// an answer of day [d] stands in the log (placement answers are no practice); the newest are read first
  bool _loggedOn(int d) {
    var yes = false;
    _forEachLogRev((e) {
      final x = dayOf(e.t);
      if (x == d && e.f & 16 == 0) yes = true;
      return !yes && x >= d;
    });
    return yes;
  }

  void _keepDays(Iterable<int> days) {
    days0 = ({...days0, ...days}.toList()..sort());
    if (days0.length > 730) days0 = days0.sublist(days0.length - 730);
    ls.set('xc_days', days0);
  }

  /// the day the run of [streak] broke at (the first day back it could not cover), or null with no practice
  int? streakGap() {
    final s = studyDays();
    if (s.isEmpty) return null;
    final today = dayOf(now());
    var d = s.contains(today) ? today : today - 1;
    var grace = -99;
    for (var k = 0; k < 3650; k++, d--) {
      if (s.contains(d) || keep.contains(d) || isRest(d)) continue;
      if (grace - d >= 7 || grace == -99) {
        grace = d;
        continue;
      }
      return d;
    }
    return null;
  }

  /// today's challenge: the weakest skill, a target a bit above the last 7 days (answers ×1.15, accuracy +10)
  Json challenge() {
    final today = dayOf(now());
    final ch = game['chal'];
    if (ch is! Map ||
        ch['day'] != today ||
        !LM.skq.containsKey(ch['k']) ||
        ch['n'] is! num ||
        ch['a'] is! num) {
      final cnt = {'m': 0, 'f': 0, 's': 0}, ok = {'m': 0, 'f': 0, 's': 0};
      final days = <int>{};
      _forEachLogRev((e) {
        final d = dayOf(e.t);
        if (d >= today) return true;
        if (today - d > 7) return false;
        if (e.f & 24 != 0) return true;
        for (final k in LM.skq.keys) {
          if (LM.skq[k]!.contains(e.q)) {
            cnt[k] = cnt[k]! + 1;
            if (e.g > 1) ok[k] = ok[k]! + 1;
            days.add(d);
          }
        }
        return true;
      });
      double? acc(String k) => cnt[k]! >= 8 ? ok[k]! / cnt[k]! : null;
      var k = 'm';
      final cand = sorted(['s', 'f', 'm'].where((x) => acc(x) != null), (a, b) => acc(a)! - acc(b)!);
      if (cand.isNotEmpty) {
        k = cand[0];
      } else if (cnt['m']! >= 8) {
        k = 'f';
      }
      final perDay = days.isNotEmpty ? cnt[k]! / days.length : 0.0;
      final nn = jsRound((perDay * 1.15) / 5) * 5;
      game['chal'] = {
        'day': today,
        'k': k,
        'n': cl(nn == 0 ? 10 : nn, 10, 30).toInt(),
        'a': acc(k) == null ? 75 : cl(jsRound((acc(k)! * 100 + 10) / 5) * 5, 70, 95).toInt(),
        'done': false,
      };
      ls.set('xc_game', game);
    }
    final c = game['chal'] as Map;
    var n = 0, o = 0;
    _forEachLogRev((e) {
      final d = dayOf(e.t);
      if (d < today) return false;
      if (d > today) return true;
      if (e.f & 24 != 0) return true;
      if (LM.skq[c['k']]!.contains(e.q)) {
        n++;
        if (e.g > 1) o++;
      }
      return true;
    });
    final acc = n > 0 ? jsRound((o / n) * 100) : 0;
    final done = n >= (c['n'] as num) && acc >= (c['a'] as num);
    if (done && c['done'] != true) {
      c['done'] = true;
      game['chalN'] = ((game['chalN'] as num?) ?? 0) + 1;
      ls.set('xc_game', game);
    }
    return {...c, 'cnt': n, 'acc': acc, 'done': c['done'] == true || done, 'total': (game['chalN'] as num?) ?? 0};
  }

  Json soul() {
    final t = now(), r = realm();
    final l = r < 1 ? baseLevel() : realmLevel(r);
    final st = stage(r < 1 ? l : r);
    final es = mem.values.toList();
    var x = 0.0;
    for (final e in es) {
      x += math.min(e.w[1], 365);
    }
    var rs = 0.0;
    for (final d in by(l)) {
      final e = mem[d.id];
      if (e != null) rs += rNowE(e, t);
    }
    final ks = sorted(
      es.where((e) => (e.k ?? 0) != 0 && e.i != 0).map((e) => (e.k! - e.i) / 1440).where((v) => v >= 0),
      byNum,
    );
    final dao = daoStat();
    int? v(num? y) => y == null ? null : jsRound(cl(y, 0, 100));
    return {
      'L': l,
      'root': v(st != null ? st.share * 100 : (es.isNotEmpty ? 0 : null)),
      'cult': v((100 * math.log(1 + x / 100)) / math.log(1 + (data.length * 120) / 100)),
      'cultDays': jsRound(x),
      'sense': v(es.isNotEmpty ? (rs / by(l).length) * 100 : null),
      'senseN': jsRound(rs),
      'senseOf': by(l).length,
      'dao': v(dao.n >= 5 ? dao.score * 100 : null),
      'daoN': dao.n,
      'daoOk': dao.c,
      'insight': v(ks.length >= 10 ? (100 * (30 - ks[ks.length >> 1])) / 26 : null),
      'insightDays': ks.length >= 10 ? jsRound(ks[ks.length >> 1]) : null,
      'words': es.length,
    };
  }
  double daysToSolid(Mem e, int t) {
    final dec = _decay;
    var d = e.w[0], s = e.w[1];
    var days = math.max(0.0, (e.w[2] + fsrs.ivl(s, 0.9, dec) * 1440 - t) / 1440);
    var n = 0;
    while (s < LM.solidS && n < 30) {
      final gap = math.max(1.0, fsrs.ivl(s, 0.9, dec));
      final st = fsrs.step(W, [d, s, 0], 3, gap * 1440, tz, 0, 0);
      d = st[0];
      s = st[1];
      if (s >= LM.solidS) break;
      days += gap;
      n++;
    }
    return math.min(365, days);
  }

  /// when the next stage (and 圆满) is likely: new solid words of the level over the last 14 days
  /// v14 · hidup: the level the realm's progress is counted on (the forecast's level)
  int progressLevel() {
    final r = realm();
    return r < 1 ? baseLevel() : realmLevel(r);
  }

  /// v14 · hidup: the words of level [l] that are solid now, counted by the week they first became solid (Mem.k);
  /// [weeks] + 1 week ends up to now, oldest first. Words solid before that time was kept count from the start.
  List<int> solidTrend(int l, {int weeks = 8}) {
    final t = now();
    final out = List<int>.filled(weeks + 1, 0);
    for (final d in by(l)) {
      final e = mem[d.id];
      if (!solid(e)) continue;
      final k = e!.k ?? 0;
      for (var i = 0; i <= weeks; i++) {
        if (k <= t - (weeks - i) * LM.week) out[i]++;
      }
    }
    return out;
  }

  /// v14 · hidup: right answers and answers per day for the last [days] days, oldest first (tests and placement left
  /// out, like the accuracy everywhere else)
  List<(int, int)> dailyAcc({int days = 14}) {
    final today = this.today();
    final ok = List<int>.filled(days, 0), all = List<int>.filled(days, 0);
    for (final list in [logR, logA]) {
      for (var i = list.length - 1; i >= 0; i--) {
        final e = list[i];
        final d = days - 1 - (today - dayOf(e.t));
        if (d < 0) break;
        if (d >= days || e.f & (8 | 16 | 32) != 0) continue;
        all[d]++;
        if (e.g > 1) ok[d]++;
      }
    }
    return [for (var i = 0; i < days; i++) (ok[i], all[i])];
  }

  /// v14 · hidup: how ready each skill of level [l] is now, in % (m meaning = reading, f recall = writing, s sound =
  /// listening): the mean recall of the skill's state over the level's words, unseen words counting 0
  Map<String, int> skillReady(int l) {
    final t = now(), dec = _decay;
    final ws = by(l);
    final sum = {'m': 0.0, 'f': 0.0, 's': 0.0};
    if (ws.isEmpty) return {'m': 0, 'f': 0, 's': 0};
    for (final d in ws) {
      final e = mem[d.id];
      if (e == null) continue;
      for (final k in const ['m', 'f', 's']) {
        final se = e.sk(k);
        if (se != null) sum[k] = sum[k]! + fsrs.rt((t - se[2]) / 1440, se[1], dec);
      }
    }
    return {for (final e in sum.entries) e.key: jsRound(100 * e.value / ws.length)};
  }

  Json? forecast() {
    final r = realm();
    final l = r < 1 ? baseLevel() : realmLevel(r);
    final st = stage(r < 1 ? l : r);
    if (st == null || st.fin) return null;
    final t = now(), p = testP(l);
    var n = 0.0;
    final w = by(l);
    for (var j = 0; j < w.length; j++) {
      final e = mem[w[j].id];
      if (e != null && e.k != null && t - e.k! < 14 * 1440 && solid(e)) n += p != null ? 1 - 0.5 * p[j] : 1;
    }
    final done = st.share * st.total, rate = n / 14;
    const tt = [0.25, 0.5, 0.8];
    final next = st.i < 3 ? math.max(0, (st.total * tt[st.i] - done).ceil()) : 0;
    return {
      'rate': rate,
      'week': jsRound(rate * 7),
      'next': next,
      'need': st.need,
      'dNext': rate > 0 && next != 0 ? (next / rate).ceil() : null,
      'dFull': rate > 0 && st.need != 0 ? (st.need / rate).ceil() : null,
    };
  }

  /// Exact joint probability to pass the tribulation now (all strikes ≥70% AND overall ≥cut),
  /// using per-skill recall and zero-guess sentence ordering via 1D convolution DP.
  int? btChance() {
    final r = realm(), makeup = makeupOpen();
    if (r < 1 || (isFinal(r) && !makeup)) return null;
    placementBank();
    final l = makeup ? 6 : realmLevel(r), t = now(), dec = _decay;
    final bank = l <= 6 && _pb![l] != null && _pb![l]!.length >= 20 ? _pb![l]! : by(l);
    final hard = l >= 4 ? 0.9 : 0.95;
    double skR(Mem? e, String k) {
      if (e == null) return 0.0;
      final se = e.sk(k);
      final base = rNowE(e, t);
      if (se == null) return base * 0.85;
      return 0.5 * base + 0.5 * fsrs.rt((t - se[2]) / 1440, se[1], dec);
    }

    var pM = 0.0, pF = 0.0, pS = 0.0, pTy = 0.0, pWo = 0.0;
    for (final d in bank) {
      final e = mem[d.id];
      final rm = skR(e, 'm'), rf = skR(e, 'f'), rs = skR(e, 's');
      pM += math.min(0.99, rm * hard + (1 - rm * hard) * 0.12);
      pF += math.min(0.99, rf * hard + (1 - rf * hard) * 0.12);
      pS += math.min(0.99, rs * hard + (1 - rs * hard) * 0.12);
      pTy += math.min(0.97, rf * (e != null && LM.okS(e.f) ? 0.88 : 0.62));
      pWo += math.min(0.96, (0.5 * rm + 0.5 * rf) * (l >= 5 ? 0.84 : 0.9));
    }
    final nBank = math.max(1, bank.length);
    pM /= nBank;
    pF /= nBank;
    pS /= nBank;
    pTy /= nBank;
    pWo /= nBank;

    // Exact 1D convolution DP over truncated strike binomial distributions.
    var dp = <double>[1.0];
    var totalN = 0;
    for (final s in LM.strikes) {
      if ((s.band && l < 7) || (s.tts && !ttsReady())) continue;
      final p = switch (s.q) {
        'p' => pTy,
        'wo' => pWo,
        'l' => pS,
        'c' => pF,
        _ => s.timed ? pM * 0.93 : pM,
      };
      final minK = (s.n * 0.7).ceil();
      final pmf = List<double>.filled(s.n + 1, 0.0);
      for (var k = minK; k <= s.n; k++) {
        var c = 1.0;
        for (var j = 0; j < k; j++) {
          c = (c * (s.n - j)) / (j + 1);
        }
        pmf[k] = c * math.pow(p, k) * math.pow(1 - p, s.n - k);
      }
      final nextDp = List<double>.filled(dp.length + s.n, 0.0);
      for (var a = 0; a < dp.length; a++) {
        final da = dp[a];
        if (da == 0) continue;
        for (var k = minK; k <= s.n; k++) {
          nextDp[a + k] += da * pmf[k];
        }
      }
      dp = nextDp;
      totalN += s.n;
    }
    final need = (totalN * LM.cutOf(l)).ceil();
    var prob = 0.0;
    for (var k = need; k < dp.length; k++) {
      prob += dp[k];
    }
    return jsRound(cl(prob, 0, 1) * 100);
  }

  bool validGoal(Object? g) {
    if (g is! Map) return false;
    final t = g['t'], pace = g['pace'];
    if (!const ['level', 'exam', 'none'].contains(t)) return false;
    if (t != 'none') {
      if (!levels.contains(g['lv'])) return false;
      final d = g['date'];
      if (d is! String || !LM._goalDateRe.hasMatch(d)) return false;
    }
    if (!const ['min', 'new', 'auto'].contains(pace)) return false;
    return pace == 'auto' || (g['n'] is num && (g['n'] as num) > 0);
  }

  /// the calendar date (local) of a day number
  DateTime dayDate(int day) => DateTime.utc(2026, 1, 1).add(Duration(days: day));
  int dayNumberOf(DateTime d) => DateTime.utc(d.year, d.month, d.day).difference(DateTime.utc(2026, 1, 1)).inDays;

  int daysTo(String date) {
    final p = date.split('-').map(int.parse).toList();
    return dayNumberOf(DateTime.utc(p[0], p[1], p[2])) - dayOf(now());
  }

  /// the date n days from today
  DateTime dayAfter(num n) => dayDate(dayOf(now()) + jsRound(n));

  /// days until every target word has been introduced (with a minutes budget the reviews take a growing share)
  int? finishDays(Json g, int nd, int remaining, double load, ({double rev, double neu}) sp) {
    if (g['pace'] != 'min') return nd > 0 ? (remaining / nd).ceil() : null;
    final perNew = sp.neu + 2.5 * sp.rev;
    var rem = remaining;
    var l = load;
    var d = 0;
    final gn = (g['n'] as num).toDouble();
    while (rem > 0 && d < 1500) {
      final n = cl(((gn * 60 - l * sp.rev) / perNew).floor(), 0, 40).toInt();
      if (n <= 0) return null;
      rem -= n;
      l += n * 0.08;
      d++;
    }
    return rem > 0 ? null : d;
  }

  /// the fewest minutes a day that still introduce every target word in time (null if even 4 hours can't)
  int? minutesFor(int remaining, double load, ({double rev, double neu}) sp, int limit) {
    int? fd(int m) => finishDays({'pace': 'min', 'n': m}, 0, remaining, load, sp);
    bool ok(int m) {
      final d = fd(m);
      return d != null && d <= limit;
    }

    if (!ok(240)) return null;
    var lo = 1, hi = 240;
    while (lo < hi) {
      final m = (lo + hi) >> 1;
      if (ok(m)) {
        hi = m;
      } else {
        lo = m + 1;
      }
    }
    return lo;
  }

  int _restPreMinutes(int today) {
    if (!isRest(today + 1)) return 0;
    return isRest(today + 2) ? 2880 : 1440;
  }

  Plan plan([Json? g0, bool useGoal = true]) {
    final g = useGoal ? (g0 ?? goal) : g0;
    final t = now(), today = dayOf(t), r = dr(g, false), sp = pace(), dec = _decay;
    var due = 0;
    var load = 0.0;
    var introT = 0;
    final pre = _restPreMinutes(today);
    mem.forEach((id, e) {
      if (rEff(id, e, t + pre, fuzz: true) < r) due++;
      load += 1 / math.max(1, fsrs.ivl(e.w[1], r, dec));
      if (e.i != 0 && e.p == null && dayOf(e.i) == today) introT++;
    });
    // Count ansT only for reviews (exclude today's first-time introductions so new cards don't steal review slots).
    var ansT = 0;
    var secT = 0.0;
    _forEachLogRev((e) {
      final d = dayOf(e.t);
      if (d < today) return false;
      if (d > today) return true;
      if (e.f & 16 != 0) return true;
      secT += e.ms / 10 + 4;
      final m = mem[e.id];
      if (m == null || m.i == 0 || dayOf(m.i) != today) ansT++;
      return true;
    });
    final p = Plan()
      ..t = g != null ? g['t'] as String : 'none'
      ..due = due
      ..introT = introT
      ..ansT = ansT
      ..minT = jsRound(secT / 60)
      ..sp = sp;
    int? remaining;
    var need = 0;
    int? days;
    var buffer = 0;
    if (g != null && g['t'] != 'none') {
      final lo = baseLevel(), glv = (g['lv'] as num).toInt();
      var rem = 0;
      for (var lv = lo; lv <= glv; lv++) {
        for (final d in by(lv)) {
          if (!mem.containsKey(d.id)) rem++;
        }
      }
      remaining = rem;
      days = daysTo(g['date']);
      buffer = g['t'] == 'exam' ? math.min(7, (math.max(0, days) / 4).floor()) : math.min(3, (math.max(0, days) / 5).floor());
      need = remaining > 0 ? (remaining / math.max(1, days - buffer)).ceil() : 0;
      p.lv = glv;
      p.date = g['date'];
    }
    p.remaining = remaining;
    p.need = need;
    p.days = days;
    final perNew = sp.neu + 2.5 * sp.rev;
    int nd;
    if (g != null && g['pace'] == 'min') {
      nd = cl((((g['n'] as num) * 60 - load * sp.rev) / perNew).floor(), 0, 40).toInt();
    } else if (g != null && g['pace'] == 'new') {
      nd = (g['n'] as num).toInt();
    } else {
      nd = remaining != null ? cl(need, 3, 40).toInt() : LM.freeNew(due, load);
    }
    if (remaining == 0) nd = 0;
    if (g != null && g['t'] == 'exam' && days != null && days <= 7) nd = 0;
    if (remaining != null && remaining > 0) nd = math.min(nd, remaining);
    p.newPerDay = nd;
    p.revPerDay = jsRound(load + nd * 2.5);
    p.minutes = math.max(1, jsRound((p.revPerDay * sp.rev + nd * sp.neu) / 60));
    p.needMin = remaining != null && remaining > 0 ? minutesFor(remaining, load, sp, math.max(1, days! - buffer)) : null;
    if (g != null && g['pace'] == 'min') {
      // Minutes budget: allocate overdue reviews FIRST so new words never starve existing memory.
      final remSec = math.max(0.0, (g['n'] as num) * 60 - secT);
      final revCap = (remSec / sp.rev).floor();
      p.revToday = math.min(due, revCap);
      final leftForNew = math.max(0.0, remSec - p.revToday * sp.rev);
      p.newToday = math.min(math.max(0, nd - introT), (leftForNew / sp.neu).floor());
    } else {
      p.newToday = math.max(0, nd - introT);
      final cap = math.max(0, math.max(20, jsRound(p.revPerDay * 1.5)) - ansT);
      p.revToday = math.min(due, cap);
    }
    if (g == null || g['t'] == 'none') {
      p.status = 'free';
    } else if (days! < 0) {
      p.status = 'past';
    } else if (remaining == 0) {
      p.status = 'review';
    } else if (g['t'] == 'exam' && days <= 7) {
      p.status = 'examweek';
    } else {
      final fd = finishDays(g, nd, remaining!, load, sp);
      p.finish = fd == null ? null : dayAfter(fd);
      p.status = fd != null && fd <= days - buffer ? 'ok' : 'behind';
      if (p.status == 'behind') {
        final fdays = fd == null ? (remaining / 20).ceil() + buffer : fd + buffer;
        p.fixDate = fdays > days ? dayAfter(fdays) : null;
      }
    }
    if (isRest(today)) {
      p.rest = true;
      p.newToday = 0;
      p.revToday = 0;
    }
    p.todayLeft = p.newToday * 2 + p.revToday;
    return p;
  }

  /// Today's session: due reviews (salvage-first descending R during backlog, ascending R otherwise, leech-capped),
  /// up to three old green words to confirm, spread to separate look-alikes, with new cards proportionally interleaved.
  List<Item> session(bool extra, {List<Word>? preferredNew, Set<String>? preferredDue}) {
    final p = plan(), t = now(), r = dr();
    final lo = curLevel();
    final g = goal;
    final src = LM.tsort(
      data.where((d) => d.l >= lo && (g == null || g['t'] == 'none' || d.l <= math.max((g['lv'] as num).toInt(), lo))),
    );
    var rev = <Word>[], conf = <Word>[];
    if (extra) {
      final all = <(double, Word, Mem)>[];
      mem.forEach((id, e) {
        final d = idx[id];
        if (d != null) all.add((rEff(id, e, t), d, e));
      });
      jsSort(all, (a, b) => a.$1 - b.$1);
      final td = dayOf(t);
      rev = all.where((x) => dayOf(x.$3.w[2].toInt()) != td).take(12).map((x) => x.$2).toList();
    } else {
      final pre = _restPreMinutes(dayOf(t));
      final tEff = pre > 0 ? t + pre : t;
      final dueList = <(double, Word, Mem)>[];
      final cfCand = <(Word, Mem)>[];
      mem.forEach((id, e) {
        final d = idx[id];
        if (d == null) return;
        final rr = rEff(id, e, tEff, fuzz: true);
        if (rr < r) dueList.add((rr, d, e));
        if (e.L == 1 && levelOf(e) > 13) cfCand.add((d, e));
      });
      // Backlog (> revToday): salvage highest-R due words first; normal day: most urgent (lowest R) first.
      if (dueList.length > p.revToday) {
        jsSort(dueList, (a, b) => b.$1 - a.$1);
      } else {
        jsSort(dueList, (a, b) => a.$1 - b.$1);
      }
      // Throttle leeches to max 2 per regular session so learners aren't crushed by hopeless cards in one sitting.
      final normal = <Word>[], leeches = <Word>[];
      for (final x in dueList) {
        if (isLeech(x.$2.id, x.$3)) {
          leeches.add(x.$2);
        } else {
          normal.add(x.$2);
        }
      }
      if (preferredDue != null && preferredDue.isNotEmpty) {
        final prio = <Word>[], rest = <Word>[];
        for (final w in normal) {
          if (preferredDue.contains(w.id)) {
            prio.add(w);
          } else {
            rest.add(w);
          }
        }
        normal
          ..clear()
          ..addAll(prio)
          ..addAll(rest);
      }
      final picked = <Word>[];
      final leechBudget = p.revToday <= 2 ? 0 : math.min(2, leeches.length);
      picked.addAll(normal.take(math.max(0, p.revToday - leechBudget)));
      picked.addAll(leeches.take(math.min(leechBudget, p.revToday - picked.length)));
      if (picked.length < p.revToday) {
        picked.addAll(normal.skip(picked.length - math.min(leechBudget, picked.length)).take(p.revToday - picked.length));
      }
      if (picked.length < p.revToday) {
        picked.addAll(leeches.skip(leechBudget).take(p.revToday - picked.length));
      }
      rev = picked;
      final revIds = rev.map((d) => d.id).toSet();
      final cf = cfCand.where((x) => !revIds.contains(x.$1.id)).toList();
      jsSort(cf, (a, b) => levelOf(b.$2) - levelOf(a.$2));
      conf = cf.take(3).map((x) => x.$1).toList();
    }
    final wantNew = extra ? 5 : p.newToday;
    final fresh = <Word>[];
    if (preferredNew != null && preferredNew.isNotEmpty && wantNew > 0) {
      fresh.addAll(pickNew(wantNew, preferredNew));
    }
    if (fresh.length < wantNew) {
      final usedIds = fresh.map((d) => d.id).toSet();
      fresh.addAll(pickNew(wantNew - fresh.length, [for (final d in src) if (!usedIds.contains(d.id)) d]));
    }
    final q = <Item>[for (final d in rev) Item.q(d, pickType(d))];
    for (final d in conf) {
      final e = mem[d.id]!;
      if (e.f == null) q.add(Item.q(d, 'f'));
      if (e.s == null) q.add(Item.q(d, 's'));
    }
    final items = spreadItems(q);
    if (fresh.isEmpty) return items;
    // Interleave new cards proportionally across the full session instead of clumping them at the start.
    final out = <Item>[];
    final stride = math.max(1, items.length ~/ fresh.length);
    var pos = 0;
    for (var k = 0; k < fresh.length; k++) {
      final take = k == 0 ? math.min(1, items.length - pos) : math.min(stride, items.length - pos);
      if (take > 0) {
        out.addAll(items.sublist(pos, pos + take));
        pos += take;
      }
      out.add(Item.card(fresh[k], isNew: true));
    }
    if (pos < items.length) out.addAll(items.sublist(pos));
    return out;
  }

  // ---------------------------------------------------------------- insights for Stats
  /// Lightweight recent skill accuracy table (used by both [updWeak] and [insights], zero FSRS replay).
  Map<String, Map<String, int>> _skillStats() {
    final acc = <String, int>{}, cnt = <String, int>{};
    var doneTypes = 0;
    _forEachLogRev((e) {
      final q = e.q;
      if (LM.quiz.contains(q)) {
        final c = cnt[q] ?? 0;
        if (c < 150) {
          cnt[q] = c + 1;
          acc[q] = (acc[q] ?? 0) + (e.g > 1 ? 1 : 0);
          if (c + 1 == 150 && const ['m', 'f', 's', 'l', 'c'].contains(q)) {
            doneTypes++;
            if (doneTypes >= 5) return false;
          }
        }
      }
      return true;
    });
    return {
      for (final q in const ['m', 'f', 's', 'l', 'c'])
        if ((cnt[q] ?? 0) > 0) q: {'n': cnt[q]!, 'p': jsRound((acc[q]! / cnt[q]!) * 100)},
    };
  }

  Json insights() {
    final t = now();
    final skills = _skillStats();
    var n7 = 0, ver = 0;
    _forEachLogRev((e) {
      if (t - e.t < 7 * 1440) n7++;
      if (e.f & 1 == 0) ver++;
      return true;
    });
    var rs = 0.0;
    var rn = 0;
    for (final e in mem.values) {
      rs += rNowE(e, t);
      rn++;
    }
    final prs = sorted(
      confs().entries.where((p) {
        if (p.value < 1) return false;
        final ab = p.key.split('|');
        return ab.length >= 2 && idx.containsKey(ab[0]) && idx.containsKey(ab[1]);
      }),
      (a, b) => b.value - a.value,
    ).take(3).map((e) {
      final ab = e.key.split('|');
      return [idx[ab[0]]!, idx[ab[1]]!, e.value];
    }).toList();
    final weakL = sorted(skills.entries.where((p) => p.value['n']! >= 10), (a, b) => a.value['p']! - b.value['p']!);
    final weak = weakL.isNotEmpty ? weakL[0] : null;
    final c = calib();
    return {
      'recall': rn > 0 ? jsRound((rs / rn) * 100) : null,
      'n7': n7,
      'cal': {'n': c.n, 'acc': c.acc},
      'skills': skills,
      'weak': weak != null && weak.value['p']! < 85 ? weak.key : null,
      'pairs': prs,
      'verified': ver,
      'total': _logLen,
      'spaced': _countSpaced(),
      'model': wMeta != null ? {'n': wMeta!['n'], 'at': wMeta!['at']} : null,
      'need': LM.minFit,
    };
  }

  void updWeak() {
    final s = _skillStats();
    double? a(String k) {
      final q = k == 'm' ? ['m'] : (k == 'f' ? ['f', 'c'] : ['s', 'l']);
      var n = 0;
      var p = 0.0;
      for (final x in q) {
        final v = s[x];
        if (v != null) {
          n += v['n']!;
          p += v['p']! * v['n']!;
        }
      }
      return n >= 10 ? p / n / 100 : null;
    }

    for (final k in const ['m', 'f', 's']) {
      final v = a(k);
      skillW[k] = v == null ? 0 : cl((0.9 - v) * 0.6, 0, 0.25);
    }
  }

  /// the gate opened and the sealed words joined the word list: drop everything built from it
  void bandAdded() {
    _wd = null;
    _pb = null;
    _ix = null;
    _tp = null;
    _charS = null;
    _byMeaning = null;
    _ptPiecesCache.clear();
  }

  // ---------------------------------------------------------------- backup, reset, history
  Map<String, Mem> exportMem() {
    flush();
    return mem;
  }

  /// extra: ids of sealed words that are not loaded yet (a code from a learner past the gate)
  Map<String, Mem>? importMem(Object? o, [Set<String>? extra]) {
    if (o is! Map) return null;
    final out = <String, Mem>{};
    o.forEach((id, v) {
      if (!idx.containsKey(id) && !(extra != null && extra.contains(id))) return;
      final c = LM.cleanEntry(v);
      if (c != null) out['$id'] = c;
    });
    return out;
  }

  void replace(Map<String, Mem>? m, {Object? goal_ = const _Missing(), Object? w, Object? wm}) {
    _optGen++;
    mem = m ?? {};
    if (goal_ is! _Missing) {
      goal = validGoal(goal_) ? Map<String, dynamic>.from(goal_ as Map) : null;
      ls.set('xc_goal', goal);
    }
    if (wm is Map && LM._validWList(wm['w'])) {
      W = fsrs.normalizeW((wm['w'] as List).map((x) => (x as num).toDouble()).toList());
      wMeta = {
        'w': W,
        'n': isFin(wm['n']) ? jsRound(wm['n'] as num) : 0,
        'at': isFin(wm['at']) ? jsRound(wm['at'] as num) : now(),
        if (isFin(wm['ll'])) 'll': LM.r3(wm['ll'] as num),
        if (isFin(wm['ll0'])) 'll0': LM.r3(wm['ll0'] as num),
      };
      ls.set('xc_w', wMeta);
    } else if (LM._validWList(w)) {
      W = fsrs.normalizeW((w as List).map((x) => (x as num).toDouble()).toList());
      wMeta = {'w': W, 'n': 0, 'at': now()};
      ls.set('xc_w', wMeta);
    } else {
      W = List.of(fsrs.w0);
      wMeta = null;
      ls.remove('xc_w');
    }
    _confMap = null;
    _charS = null;
    _last = null;
    sync(forceWrite: true);
  }

  void forget(String id) {
    mem.remove(id);
    _charS = null;
    _saveMem();
  }

  /// Clears answer logs only (used before applying a backup restore so old local logs don't mix with restored data).
  void clearLogs() {
    _optGen++;
    logR = [];
    logA = [];
    _logCache = null;
    _confMap = null;
    _medCache.clear();
    _last = null;
    ls.set('xc_log', []);
    ls.set('xc_logA', []);
    ls.remove('xc_fit');
  }

  /// Restores answer logs from a HUHU2 file/cloud backup or merged log list (capped at 30,000 entries).
  void restoreLogs(List<LogE> entries) {
    _optGen++;
    final sorted = List<LogE>.of(entries)..sort((a, b) => a.t.compareTo(b.t));
    final trimmed = sorted.length > 30000 ? sorted.sublist(sorted.length - 30000) : sorted;
    if (trimmed.length >= 2000) {
      final split = trimmed.length - 1000;
      logA = trimmed.sublist(0, split);
      logR = trimmed.sublist(split);
    } else {
      logA = [];
      logR = trimmed;
    }
    _logCache = null;
    _confMap = null;
    _medCache.clear();
    _last = null;
    ls.put('xc_logA', encodeLog(logA));
    ls.put('xc_log', encodeLog(logR));
  }

  void clearLog() {
    clearLogs();
    ls.remove('xc_bctl');
    W = List.of(fsrs.w0);
    wMeta = null;
    ls.remove('xc_w');
    days0 = [];
    ls.remove('xc_days');
    skillW = {'m': 0, 'f': 0, 's': 0};
  }

  void setGoal(Object? g) {
    goal = validGoal(g) ? Map<String, dynamic>.from(g as Map) : null;
    ls.set('xc_goal', goal);
  }

  void testsReset() {
    tests = [];
    ls.set('xc_tests', tests);
  }

  Mem? memOf(String id) => mem[id];
  bool has(String id) => mem.containsKey(id);
  double rNow(String id) => rNowE(mem[id], now());
  double? nextDue(String id) {
    final e = mem[id];
    if (e == null) return null;
    return (e.w[2] + fsrs.ivl(e.w[1], dr(), _decay) * 1440 - now()) / 1440;
  }

  List<double>? get params => wMeta != null ? W : null;
}
