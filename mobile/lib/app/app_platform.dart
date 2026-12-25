part of 'app.dart';

extension AppPlatform on App {
  // A phone-local retry hint in the existing notes file. Never include it
  // in the cloud payload or the signature (that would retrigger uploads).
  bool get pendingDriveWrite => note['drivePending'] == true;
  void setPendingDriveWrite(bool pending) {
    if (pending == pendingDriveWrite) return;
    if (pending) {
      note['drivePending'] = true;
    } else {
      note.remove('drivePending');
    }
    store.set('xc_note', note);
  }
  int driveSig() => Object.hash(store.progressVer, _noteProgress);
  /// Marks Google Drive sync dirty when local progress changed (no-op when disconnected).
  void noteDriveDirty() {
    if (!driveSync.state.connected) return;
    final sig = driveSig();
    if (sig != _lastDirtySig) {
      _lastDirtySig = sig;
      driveSync.markDirty(this);
    }
  }
  /// the progress [sig] that just reached Google Drive (what the sync itself merged in is not new progress)
  void driveSynced(int sig) => _lastDirtySig = sig;
  int nowMs() => lm.now() * 60000 + fsrs.epochMs;
  int practisedN([Map<String, List<num>>? st]) =>
      (st ?? lm.stats).values.where((e) => e.length > 1 && e[0] + e[1] > 0).length;
  /// the last backup: a saved or shared file (`xc_bk`) or, while connected, the last Google Drive sync
  int bkLastAt() {
    final t = store.get('xc_bk', 0);
    final f = t is num && t.isFinite && t > 0 ? t.toInt() : 0;
    final ds = driveSync.state;
    return ds.connected && ds.lastSyncMs > f ? ds.lastSyncMs : f;
  }
  int? bkAge() {
    final t = bkLastAt();
    return t > 0 ? ((nowMs() - t) / 864e5).floor() : null;
  }
  /// worth a reminder: some real progress, and no backup yet or the last one is over a month old (a quiet dot)
  bool bkDue() {
    final a = bkAge();
    return practisedN() >= 30 && (a == null || a > 30);
  }
  void bkNoted() {
    store.set('xc_bk', nowMs());
    notifyListeners();
  }
  void loadRem() {
    final r = store.get('xc_rem', {});
    if (r is Map) {
      rem = {
        'on': r['on'] == true,
        'h': r['h'] is num ? (r['h'] as num).toInt() : 19,
        'm': r['m'] is num ? (r['m'] as num).toInt() : 0,
      };
    }
  }
  String remBody() {
    final p = memo('plan', () => lm.plan()), g = lm.goal;
    final min = math.max(5, p.minutes);
    return g != null && g['t'] != 'none'
        ? t.remGoal(min, g['t'] == 'exam' ? t.gExamChip(g['lv'], dateS(g['date'] as String)) : 'HSK ${g['lv']}')
        : t.remFree(min);
  }
  void syncReminder() {
    if (!canRemind) return;
    final o = {
      'on': rem['on'] == true,
      'h': rem['h'],
      'm': rem['m'],
      'title': t.remTitle,
      'body': remBody(),
      'channel': t.remChannel,
    };
    final k = json.encode(o);
    if (k == _remKey) return;
    _remKey = k;
    Native.I.setReminder(o);
  }
  void syncRest() {
    if (Native.I.isAndroid) Native.I.setRestDays(lm.rest);
  }
  String cardColour(int r) => r < 1 ? cardC[0] : (r > 9 || (r > 6 && !band) ? '#e6c36a' : cardC[r]);
  /// ready-made text for the widget (it cannot run the app's code): sent only when something changed
  void syncWidget(String today) {
    if (!Native.I.isAndroid) return;
    final r = lm.realm();
    final p = realmPct(r);
    final st = realmStage(r);
    final k = memo('streak', lm.streak);
    final adv = memo('advStats', () => AdvStats.compute(lm));
    final spk = SpeakingCopy(lang);
    final wCycle = spk.wWeekDays;
    final o = {
      'r': rn[r],
      'py': rpy[r],
      'm': L10.text(t.realmM[r]) + (r > 0 ? ' · ${realmHSK(r)}' : ''),
      'p': r > 0 ? p.clamp(0, 100) : 0,
      's': r > 0 && st != null ? '${sn[st.i]} ${L10.text(t.stageM[st.i])} · $p%' : t.rLine0,
      'tl': t.planT,
      't': plainText(today).trim(),
      'd': t.strDays(fmt(k.days)),
      'lit': k.today,
      'c': cardColour(r),
      'go': t.todoGo, // v14: the widget's Start (opens today's practice)
      // Study streak widget payload
      'streak': adv.currentStreak,
      'best': adv.bestStreak,
      'litDay': adv.todayEpochDay,
      'week': [for (final d in adv.weekStrip) d.state],
      'weekLbl': [for (final d in adv.weekStrip) wCycle[(d.isoWeekday - 1).clamp(0, 6)]],
      'wCycle': wCycle,
      'stUnit': spk.wStreakUnit,
      'stLit': spk.wStreakLit,
      'stRisk': spk.wStreakRisk,
      'stZero': spk.wStreakZero,
      'stBest': spk.wStreakBest(adv.bestStreak),
    };
    final j = json.encode(o);
    if (j != _widgetLast) {
      _widgetLast = j;
      Native.I.setWidget(o);
    }
    syncWords();
  }
  int get widgetLevel {
    final r = lm.realm();
    return r < 1 ? 1 : realmLv(r);
  }
  Map<String, Object?> wordsPayload() {
    final r = lm.realm();
    final l = widgetLevel;
    final t = this.t;
    return {
      'l': l,
      'r': rs[r.clamp(0, rs.length - 1)],
      'u': t.unit,
      'us': t.uS,
      'lb': [t.wPrevU, t.wNextU, t.wPrevW, t.wNextW],
      'w': [
        for (final d in by(l)) [d.u, d.h, d.s.join(' '), [for (final x in d.s) tone(x)].join(), m(d), d.z, tr(d)],
      ],
    };
  }
  /// the word widget opened a word: its level and unit in the List, the word found by its hanzi
  void openWidgetWord(String id) {
    // the practice it asks for is already on the screen
    if (id == '!session' && screen == 'session' && runner.run?.cur != null) return;
    // a test, a lesson or a talk is on its way: ask before it is dropped (audit, 24 Dec 2026)
    final ask = askBusy;
    if (ask == null || !ask(() => _openWidgetWord(id))) _openWidgetWord(id);
  }
  /// set by the screens: true when something is under way and the learner is being asked (then [go] runs on their yes)
  bool Function(VoidCallback go)? askBusy;
  void _openWidgetWord(String id) {
    // v14: the realm widget's Start
    if (id == '!session') {
      if (bctMode) setStudy('hsk');
      go('home');
      startSession(false);
      return;
    }
    final d = vocab.idx[id];
    if (d == null || !vocab.levels.contains(d.l)) return;
    level = d.l;
    unitBy[d.l] = d.u;
    q = d.h;
    shown = 60;
    saveUI();
    go('list');
  }
  void syncWords() {
    if (!Native.I.isAndroid) return;
    final l = widgetLevel;
    final k = '$l|$lang|${by(l).length}|${lm.realm()}';
    if (k == _wordsKey) return;
    _wordsKey = k;
    // a thousand words or more: built after the screen has settled, not inside the Home frame
    Timer(const Duration(milliseconds: 1500), () => Native.I.setWords(json.encode(wordsPayload())));
  }
  void changed() {
    noteDriveDirty();
    notifyListeners();
  }
  /// v14 Home: the words that are due now, most faded first (the chips under today's card)
  List<Word> dueWords(int n) => memo('dueW$n', () {
    final t = lm.now(), r = lm.dr();
    final l = <(double, Word)>[];
    lm.mem.forEach((id, e) {
      final d = lm.idx[id];
      if (d == null) return;
      final rr = lm.rEff(id, e, t);
      if (rr < r) l.add((rr, d));
    });
    l.sort((a, b) => a.$1.compareTo(b.$1));
    return [for (final x in l.take(n)) x.$2];
  });
  /// Memory is short: the engine's views are worked out again when next asked for.
  void forgetViews() => _memo.clear();
  /// The app came back: a new time zone (R9) starts the engine's views afresh.
  void followTimeZone() {
    if (lm.refreshTz()) _memo.clear();
  }
  T memo<T>(String key, T Function() f) {
    final v = store.progressVer, m = lm.now(), ts = ttsOK, bd = band;
    if (v != _memoVer || m != _memoMin || ts != _memoTts || bd != _memoBand) {
      _memo.clear();
      _memoVer = v;
      _memoMin = m;
      _memoTts = ts;
      _memoBand = bd;
    }
    if (_memo.containsKey(key)) return _memo[key] as T;
    final r = f();
    _memo[key] = r;
    return r;
  }
}
