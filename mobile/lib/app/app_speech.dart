part of 'app.dart';

extension AppSpeech on App {
  // ---------------------------------------------------------------- speech
  bool get ttsOK => Native.I.ttsState == 'ready';
  bool canSpeak() => Native.I.isAndroid || Native.off && _ttsTest;
  set ttsTest(bool v) => _ttsTest = v;
  Future<List<TtsVoiceInfo>> loadTtsVoices() async {
    ttsVoices = await Native.I.ttsVoices();
    notifyListeners();
    return ttsVoices;
  }
  void setTtsRate(double rate) {
    final clamped = rate.clamp(0.65, 1.25).toDouble();
    if ((ttsRate - clamped).abs() < 0.005) return;
    ttsRate = clamped;
    saveUI();
    notifyListeners();
  }
  /// the phone's Mandarin voices as people: women, men, others (tts_voices.dart)
  List<TtsPerson> get voicePeople => ttsPeople(ttsVoices);
  /// a voice's name as people read it: Woman 1, Man 2 …
  String ttsVoiceLabel(String? id) {
    if (id == null || id.isEmpty || id == 'system' || id.startsWith('neural:')) return t.ttsVoiceDef;
    final k = voiceKey(id);
    final who = voicePeople.where((x) => x.key == k).firstOrNull;
    if (who == null) return t.ttsVoiceDef;
    final base = switch (who.sex) {
      VoiceSex.woman => t.ttsVoiceF1,
      VoiceSex.man => t.ttsVoiceM1,
      VoiceSex.other => dna.voiceOther1,
    };
    return base.replaceFirst('1', '${who.no}');
  }
  Future<void> setTtsVoice(String? name, {bool silent = false}) async {
    final clean = (name != null && name.isNotEmpty && name != 'system' && !name.startsWith('neural:'))
        ? name
        : null;
    ttsVoice = clean;
    saveUI();
    if (Native.I.isAndroid) {
      await Native.I.ttsSetVoice(clean);
      // which one speaks now has changed: the simulations' second voice is chosen beside it
      await loadTtsVoices();
    }
    notifyListeners();
    if (!silent) {
      speakText('你好，欢迎练习中文。', id: '_voice_preview');
    }
  }
  /// Speaks Mandarin text with normalization, polyphonic disambiguation (when [pinyin] is provided),
  /// and multi-segment natural pauses for dialogues and long passages.
  /// [pitch]: 1 = the voice as it is (the HSK simulation's 男 lower, 女 higher)
  bool speakText(String text, {String? pinyin, double? rate, bool slow = false, String? id, double pitch = 1.0}) {
    final raw = text.trim();
    if (raw.isEmpty || !canSpeak()) return false;
    final segs = ttsSegments(raw, pinyin: pinyin);
    if (segs.isEmpty) return false;
    final r = (rate ?? (slow ? math.max(0.6, ttsRate * 0.72) : ttsRate)).clamp(0.55, 1.35);
    final key = id ?? raw;
    activeTts.value = key;
    if (segs.length > 1) {
      Native.I.speakSegments(segs, rate: r, pauseMs: slow ? 460 : 320, id: key, pitch: pitch);
    } else {
      Native.I.speak(segs.first, rate: r, id: key, pitch: pitch);
    }
    return true;
  }
  void stopSpeaking() {
    activeTts.value = null;
    for (final f in _scripts.values.toList()) {
      f('stop', const {});
    }
    Native.I.stopSpeaking();
  }
  /// Plays a recording (the simulations' listening, HSKK prompts) as ONE native queue, so no line can cut off
  /// another and the engine keeps the time; completes once its last line has been said, or it was stopped or
  /// replaced. [onRow] hears the row of each line as it starts. Off Android it completes at once.
  Future<void> sayScript(List<TtsLine> lines, {required String id, void Function(int row)? onRow, double? rate}) {
    if (!canSpeak() || lines.isEmpty) return Future.value();
    final r = (rate ?? ttsRate).clamp(0.55, 1.35).toDouble();
    final out = <Map<String, Object?>>[];
    var chars = 0, gaps = 0;
    for (final l in lines) {
      final segs = ttsSegments(l.text);
      for (var j = 0; j < segs.length; j++) {
        final g = j == segs.length - 1 ? l.gapMs : 320;
        out.add({'t': segs[j], 'p': l.pitch, if (l.voice != null) 'v': l.voice, 'g': g, 'r': l.row});
        chars += segs[j].runes.length;
        gaps += g;
      }
    }
    if (out.isEmpty) return Future.value();
    _scripts.remove(id)?.call('stop', const {});
    final done = Completer<void>();
    Timer? guard;
    late final void Function(String, Map) handler;
    void end() {
      if (done.isCompleted) return;
      guard?.cancel();
      if (identical(_scripts[id], handler)) _scripts.remove(id);
      if (activeTts.value == id && !_scripts.containsKey(id)) activeTts.value = null;
      done.complete();
    }

    handler = (kind, ev) {
      if (kind == 'start') {
        final row = ev['row'];
        if (row is num) onRow?.call(row.toInt());
      } else if (kind == 'done' || kind == 'error' || kind == 'stop') {
        end();
      }
    };
    _scripts[id] = handler;
    activeTts.value = id;
    if (Native.off) {
      scheduleMicrotask(end);
      return done.future;
    }
    // only for an event that never came: about two characters a second at this speed, the silences, and some slack
    guard = Timer(Duration(milliseconds: (chars / (2.0 * r) * 1000).round() + gaps + 12000), end);
    unawaited(Native.I.speakScript(out, rate: r, id: id));
    return done.future;
  }
  TtsVoiceInfo? get _mainVoice => ttsVoices.where((v) => v.active).firstOrNull;
  /// the voice the man speaks with in a recording, or null = the main voice: the learner's pick ([ttsVoiceM]) when the
  /// phone still has it offline, else on 'auto' the first man's voice on the phone (offline only); with none, another
  /// voice as good as the main one that is not known to be a woman's
  String? get otherVoice {
    if (ttsVoiceM == 'same') return null;
    final now = _mainVoice;
    final offline = ttsVoices.where((v) => !v.builtin && v.offline);
    if (ttsVoiceM != 'auto') {
      return offline.any((v) => v.name == ttsVoiceM) && ttsVoiceM != now?.name ? ttsVoiceM : null;
    }
    if (now == null || voiceSex(now.name) == VoiceSex.man) return null;
    final man = _offlineOf(VoiceSex.man, now);
    if (man != null) return man;
    final c = offline
        .where((v) => !v.active && v.locale == now.locale && v.quality >= now.quality && voiceSex(v.name) == VoiceSex.other)
        .toList();
    return c.isEmpty ? null : c.first.name;
  }
  /// the voice the woman speaks with in a recording, or null = the main voice: only when the main voice is a man's
  String? get womanVoice {
    final now = _mainVoice;
    if (ttsVoiceM == 'same' || now == null || voiceSex(now.name) != VoiceSex.man) return null;
    return _offlineOf(VoiceSex.woman, now);
  }
  /// the first offline voice of [s] on the phone, one of the main voice's accent first
  String? _offlineOf(VoiceSex s, TtsVoiceInfo now) {
    final all = voicePeople.where((x) => x.sex == s && x.voice.offline && !x.voice.active).toList();
    return (all.where((x) => x.voice.locale == now.locale).firstOrNull ?? all.firstOrNull)?.voice.name;
  }
  /// what Settings shows for the man's voice: the pick, or on 'auto' the voice found (or "one voice")
  String ttsManLabel() {
    if (ttsVoiceM == 'same') return t.ttsManSame;
    final v = otherVoice;
    final name = v == null ? t.ttsManOne : ttsVoiceLabel(v);
    return ttsVoiceM == 'auto' ? '${t.ttsManAuto} · $name' : name;
  }
  /// sets the man's voice for the simulations and plays a short dialogue with it
  void setTtsVoiceM(String v) {
    ttsVoiceM = v;
    saveUI();
    notifyListeners();
    final m = otherVoice;
    unawaited(
      sayScript([
        TtsLine('您好，请问您贵姓？', gapMs: 600, voice: womanVoice),
        TtsLine('我姓王，很高兴认识您。', voice: m),
      ], id: '_voice_pair'),
    );
  }
  /// Hints upcoming Mandarin card/quiz items to the native speech bridge (currently a no-op for system TTS).
  void prefetchSpeech(Iterable<({String text, String? pinyin})> items, {double? rate}) {
    if (!Native.I.isAndroid || !ttsOK) return;
    final out = <String>[];
    for (final it in items) {
      final raw = it.text.trim();
      if (raw.isEmpty) continue;
      final segs = ttsSegments(raw, pinyin: it.pinyin);
      for (final s in segs) {
        if (s.isNotEmpty && !out.contains(s)) out.add(s);
        if (out.length >= 4) break;
      }
      if (out.length >= 4) break;
    }
    if (out.isEmpty) return;
    final r = (rate ?? ttsRate).clamp(0.55, 1.35);
    unawaited(Native.I.ttsPrefetch(out, rate: r));
  }
  /// Plays a crisp offline synthesized UI sound cue (tick, ok, combo, done, flip) when UI sound effects are enabled.
  void playSfx(String kind) {
    if (!sfx || !Native.I.isAndroid) return;
    unawaited(Native.I.playSfx(kind));
  }
  void setSfx(bool on) {
    if (sfx == on) return;
    sfx = on;
    saveUI();
    notifyListeners();
    if (on) playSfx('ok');
  }
  CharSounds get sounds => _sounds ??= CharSounds(vocab.data);
  /// the microphone was refused and has not worked since (a lesson then lets the learner go on without it)
  bool get micBlocked => _micDenied && !micOK;
  void micPermissionDenied() {
    micOK = false;
    toast(t.spkDenied, 5000);
    if (_micDenied) Future.delayed(const Duration(milliseconds: 1400), Native.I.openAppSettings);
    _micDenied = true;
    notifyListeners();
  }
  /// a page that prepares a speaking exercise: Android's question, or the app's settings once it no longer asks
  Future<void> askMic() async {
    final again = _micDenied;
    micOK = await Native.I.micRequest();
    if (micOK) {
      _micDenied = false;
    } else {
      if (again) unawaited(Native.I.openAppSettings());
      _micDenied = true;
    }
    notifyListeners();
  }
  /// the phone's own recognizer is missing: get the offline one ready, else the app that brings one
  Future<void> addRecognizer() async {
    await prepareSpeech();
    canListen = await Native.I.canListen();
    if (!canListen) unawaited(Native.I.openUrl('https://play.google.com/store/apps/details?id=com.google.android.googlequicksearchbox'));
    notifyListeners();
  }
  /// back from the phone's settings: what was allowed or installed there counts at once
  Future<void> recheckSpeech() async {
    if (!Native.I.isAndroid) return;
    final mic = await Native.I.micGranted(), ear = await Native.I.canListen();
    if (mic == micOK && ear == canListen) return;
    micOK = mic;
    canListen = ear;
    if (mic) _micDenied = false;
    notifyListeners();
  }
  /// readies the offline speech model when a speaking screen opens (v2.0.6): from Google Play it is downloaded the
  /// first time, with its progress on a notice; then it is loaded, never at app start. Calls during one prepare
  /// share it. 'ready', 'none' (the phone's own recognizer is used) or 'fail'.
  Future<String> prepareSpeech() {
    if (!Native.I.isAndroid) return Future.value('none');
    final running = _speechPrep;
    if (running != null) return running;
    final f = _speechPrep = _prepareSpeech();
    f.whenComplete(() {
      if (identical(_speechPrep, f)) _speechPrep = null;
    });
    return f;
  }
  /// [prepareSpeech] for a recording already made: waits at most [max]. While Play still downloads the model (or
  /// waits for Wi-Fi) the recording goes to the phone's own recognizer instead, never to a screen stuck on sending
  /// (QA audit 14 Dec). 'wait' = not ready in time.
  Future<String> speechReadyWithin([Duration max = const Duration(seconds: 15)]) =>
      prepareSpeech().timeout(max, onTimeout: () => 'wait');
  Future<String> _prepareSpeech() async {
    var shown = false; // this prepare put up a notice
    Timer? slow;
    // QA retest 15 Dec: one keyed notice, updated in place and taken down (also from the queue) once ready, so a
    // queued "downloading" line never shows for a minute after the model is there
    void show(String msg, int ms) {
      toast(msg, ms, 'asr');
      shown = true;
    }

    Native.I.asrEv = (ev) {
      switch (ev['t']) {
        case 'dl':
          slow?.cancel();
          show(t.spkPrepDl((ev['v'] as num?)?.toInt() ?? 0), 60000);
        case 'wifi':
          slow?.cancel();
          show(t.spkPrepWifi, 8000);
        case 'load':
          // loading takes about a second: say so only when it takes longer
          slow ??= Timer(const Duration(milliseconds: 700), () => show(t.spkPrep, 15000));
      }
    };
    final r = await Native.I.asrPrepare();
    slow?.cancel();
    Native.I.asrEv = null;
    dropToast('asr');
    if (r == 'fail' && shown) toast(t.spkPrepFail, 4000);
    if (r == 'ready' && !canListen) {
      canListen = true;
      notifyListeners();
    }
    return r;
  }
  /// listens once inside the app and marks [target]; [onEvent] gets the loudness and what was heard so far.
  /// Falls back to the phone's recognizer window when the phone can't listen inside apps. null when stopped/cancelled.
  Future<SpeakResult?> hear(String target, {void Function(Map ev)? onEvent, int limitMs = 15000, List<String> hotwords = const []}) async {
    final hw = hotwords.isNotEmpty ? hotwords : [target];
    final h = await listenRaw(onEvent: onEvent, limitMs: limitMs, hotwords: hw);
    if (h == null) return null;
    return scoreSpeech(target, h, spk, sounds);
  }
  /// listens once inside the app: the recognizer's guesses (best first), [] when nothing was heard, null when
  /// cancelled/paused or listening isn't possible (no permission, no recognizer: the learner was told)
  Future<List<String>?> listenRaw({
    void Function(Map ev)? onEvent,
    int limitMs = 15000,
    bool conversation = false,
    List<String> hotwords = const [],
  }) async {
    activeTts.value = null;
    // the model may still be downloading or loading: wait for it, unless the learner stops first
    if (Native.I.isAndroid) {
      final prep = await Native.I.untilListenStop(prepareSpeech());
      if (prep == null) return null;
    }
    Native.I.listenEv = onEvent;
    var h = await Native.I.listenIn(limitMs: limitMs, conversation: conversation, hotwords: hotwords);
    Native.I.listenEv = null;
    if (h != null && h.length == 1 && h.first == 'denied') {
      micPermissionDenied();
      return null;
    }
    if (h != null && h.length == 1 && h.first == '!') h = await Native.I.listen(t.spkPrompt);
    // null means the session was explicitly cancelled or paused (e.g. app backgrounded): do not score as silence.
    if (h == null) return null;
    if (h.length == 1 && h.first == '!') {
      canListen = false;
      toast(t.spkNone, 5000);
      notifyListeners();
      return null;
    }
    if (!micOK) {
      micOK = true;
      notifyListeners();
    }
    return h;
  }
  /// the talk model has been read (or failed to read): an answer is scored as it will be from now on
  bool get talkNluReady => _talkNlu != null;
  Future<TalkNlu> loadTalkNlu() {
    if (_talkNlu != null) return Future.value(_talkNlu!);
    return _talkNluFuture ??= () async {
      TalkModel? model;
      try {
        // not kept in the asset cache: read once, and a cached load that never finished cannot hold the next one
        final raw = await bundle.loadString('assets/data/talk_model.json', cache: false);
        model = await Isolate.run(() => TalkModel.fromJson(raw, soundFrom, soundTo));
      } catch (_) {
        model = null;
      }
      return _talkNlu = TalkNlu(model: model);
    }();
  }
  /// the BCT level picked on Home or on the Chapter Map
  void setBctBook(String bk) {
    bctBook = bk == 'b' ? 'b' : 'a';
    note['sy_bct'] = bctBook;
    saveNote();
    saveUI();
    changed();
  }
  Future<void> _initGram({bool lazy = false}) async {
    gprog = GProg(store, lm);
    bprog = BProg(store, lm);
    if (!lazy) {
      await ensureGram();
      if (lm.bct == null) await ensureBct();
      if (study == 'bct' && lm.bct == null) study = 'hsk';
    }
  }
  bool get gramLoading => gram == null && !_gramFailed;
  bool get bctLoading => lm.bct == null && !_bctFailed;
  Future<GBook?> ensureGram() {
    if (gram != null) return Future.value(gram);
    return _gramFut ??= () async {
      try {
        final g = await GBook.load(bundle, vocab);
        if (vocab.band) g.addBand(sealedX['gram'] as List?, vocab);
        gram = g;
        _gramFailed = false;
        if (g.levelsOf(gramBook).isEmpty) gramBook = 'h3';
        gpr = GPractice(lm, g);
        lm.grammarFirst = (pool, l) => gramFirst(g, pool, l);
        notifyListeners();
        return g;
      } catch (_) {
        gram = null;
        _gramFailed = true;
        _gramFut = null;
        notifyListeners();
        return null;
      }
    }();
  }
  Future<BctBank?> ensureBct() {
    if (lm.bct != null) return Future.value(lm.bct);
    return _bctFut ??= () async {
      try {
        final b = await BctBank.load(bundle);
        lm.bct = b;
        _bctFailed = false;
        notifyListeners();
        return b;
      } catch (_) {
        _bctFailed = true;
        _bctFut = null;
        notifyListeners();
        return null;
      }
    }();
  }
  Future<DailyBank?> ensureDailyTalk() {
    if (dailyTalk != null) return Future.value(dailyTalk);
    final generation = _profileGeneration;
    return _dailyTalkFut ??= () async {
      try {
        final b = await DailyBank.load(bundle, fill: Me.filler(this).fillTree);
        if (generation != _profileGeneration) return await ensureDailyTalk();
        dailyTalk = b;
        notifyListeners();
        return b;
      } catch (_) {
        if (generation != _profileGeneration) return ensureDailyTalk();
        _dailyTalkFut = null;
        notifyListeners();
        return null;
      }
    }();
  }
  /// 你's profile changed: the dialogues and lesson blocks are read again with the new name, gender and country
  void refillMe() {
    _profileGeneration++;
    dailyTalk = null;
    _dailyTalkFut = null;
    LessonBook.reset();
    notifyListeners();
  }
  /// the levels the grammar book shows (the advanced band as one level 7, after the gate)
  List<int> get gramLevels => gram?.levelsOf(gramBook) ?? const [];
  void _recordSpeaking(void Function(SpkLog) replay) {
    store.pendingAnswers?.add(() {
      replay(spkLog);
      saveSpk();
    });
  }
  void saveSpk() => store.set('xc_spk', spkLog.j);
  void setSpkLog(Map<String, dynamic> j) {
    spkLog = SpkLog(j, journal: _recordSpeaking);
    saveSpk();
  }
  void startPaper(int l) {
    paperL = l;
    go('paper');
    cameFrom['paper'] = 'exam';
  }
  Future<SpkBank> loadSpk() async => spkBank ??= await SpkBank.load(bundle, vocab);
  /// the HSKK levels open to this learner: Dasar at HSK 1–3, then one more with each HSK level
  int get hkOpenTo => hkOpen(lm.baseLevel());
  /// what an HSKK run should do when its screen opens: practice of one part, or a mock test
  ({int lv, String k, bool mock})? hkRun;
  void startHk(int lv, {String k = '', bool mock = false}) {
    hkRun = (lv: lv, k: k, mock: mock);
    if (screen != 'hkrun') hkFrom = screen == 'exam' ? 'exam' : 'hskk';
    go('hkrun');
  }
}
