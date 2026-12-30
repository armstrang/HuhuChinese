part of 'hskk.dart';

// =================================================================== a run: practice or a mock test
class HkRunScreen extends StatefulWidget {
  const HkRunScreen({super.key});
  @override
  State<HkRunScreen> createState() => _HkRunState();
}

/// what the screen shows: the mock's opening, a part's card, listening to the text, getting ready, speaking, the
/// marks of one item, the end of a practice round, the mock's result
enum _Ph { load, intro, part, listen, prep, speak, result, end, mockEnd }

/// screenshots: a finished mock test to show
@visibleForTesting
HkMock? hkTestMock;

class _HkRunState extends State<HkRunScreen> {
  late final ({int lv, String k, bool mock}) run = app.hkRun ?? (lv: app.hkLv, k: hkKinds(app.hkLv).first, mock: false);
  _Ph ph = _Ph.load;
  List<HkTask> tasks = [];
  int i = 0;
  HkMock? mock;

  // the clock of the moment (getting ready, speaking); isolated in _leftV so 1s ticks never rebuild the screen
  Timer? _tick;
  Timer? _playTimer;
  final ValueNotifier<int> _leftV = ValueNotifier(0);
  int total = 0;
  int played = 0;
  bool _playingTts = false;
  int _playSeq = 0;
  int _speakSeq = 0;
  bool _askingLeave = false;
  bool showText = false, showPy = false, showTr = false;
  int? _speakStart;
  int? _speechBegin;
  List<String> _runes = const [];

  // listening
  bool busy = false;
  final level = ValueNotifier<double>(0);
  String partial = '';
  ({List<bool> ok, int frontier, double progress})? live; // a text read aloud: what has been read so far
  bool noListen = false;
  bool get _deaf => !app.canListen || app.micBlocked;

  HkTask get task => tasks[i];
  SpkItem get it => task.it;

  @override
  void initState() {
    super.initState();
    app.backHook = _back;
    _load();
    // the offline speech model: downloaded from Play the first time, then loaded (not at app start)
    unawaited(app.prepareSpeech());
  }

  @override
  void dispose() {
    _tick?.cancel();
    _playTimer?.cancel();
    _playSeq++;
    _speakSeq++;
    if (busy) Native.I.listenStop();
    app.stopSpeaking();
    Native.I.keepAwake(false);
    Native.I.listenEv = null;
    level.dispose();
    _leftV.dispose();
    if (app.backHook == _back) app.backHook = null;
    if (app.inExam) {
      app.inExam = false;
      WidgetsBinding.instance.addPostFrameCallback((_) => app.changed());
    }
    super.dispose();
  }

  Future<void> _load() async {
    Native.I.keepAwake(true); // a minute to prepare or to speak goes by without a touch
    SpkBank bank;
    try {
      bank = await app.loadSpk();
      await VoicePack.instance.prepare();
    } catch (_) {
      Native.I.keepAwake(false);
      if (mounted) app.go(app.hkFrom);
      return;
    }
    if (!mounted) return;
    final log = app.spkLog;
    if (run.mock && hkTestMock != null) {
      tasks = hkTestMock!.tasks;
      mock = hkTestMock;
      setState(() => ph = _Ph.mockEnd);
      return;
    }
    if (run.mock) {
      final ts = <HkTask>[];
      for (final (k, n) in hkPaper(run.lv)) {
        for (final x in log.take(_said(bank, k), n, mock: true)) {
          ts.add(HkTask(x));
        }
      }
      if (ts.isEmpty) {
        Native.I.keepAwake(false);
        app.go(app.hkFrom);
        return;
      }
      tasks = ts;
      mock = HkMock(run.lv, ts, app.lm.now());
      app.saveSpk();
      setState(() => ph = _Ph.intro);
    } else {
      _practiceRound(bank);
    }
  }

  /// what is heard needs its recording: a sentence edited since waits for its new one
  List<SpkItem> _said(SpkBank bank, String k) {
    final all = bank.of(run.lv, k), v = VoicePack.instance;
    if (!hkHeard(k) || !v.ready || all.every((x) => v.hasClip(VoicePack.lineClip(x.zh)))) return all;
    final some = [for (final x in all) if (v.hasClip(VoicePack.lineClip(x.zh))) x];
    return some.isEmpty ? all : some;
  }

  void _practiceRound(SpkBank bank) {
    final n = switch (run.k) {
      'r' || 'x' || 'a' || 'p' => 5,
      's' || 'q' => 2,
      _ => 1,
    };
    tasks = [for (final x in app.spkLog.take(_said(bank, run.k), n)) HkTask(x)];
    app.saveSpk();
    i = 0;
    if (tasks.isEmpty) {
      app.go(app.hkFrom);
      return;
    }
    _enter();
  }

  // ------------------------------------------------------------ flow
  void _enter() {
    _tick?.cancel();
    _playTimer?.cancel();
    _playSeq++;
    _speakSeq++;
    _playingTts = false;
    live = null;
    partial = '';
    played = 0;
    showText = false;
    showTr = false;
    showPy = it.lv == 1 && !run.mock;
    noListen = false;
    _runes = it.zh.runes.map(String.fromCharCode).toList();
    final k = it.k;
    if (hkHeard(k)) {
      setState(() => ph = _Ph.listen);
      unawaited(Native.I.audioWake());
      final seq = _playSeq;
      _playTimer = Timer(const Duration(milliseconds: 700), () {
        if (mounted && seq == _playSeq && !_askingLeave && ph == _Ph.listen && played == 0 && !_playingTts) _play();
      });
    } else {
      _countdown(_Ph.prep, hkPrepSec(k, it.lv), then: _speak);
    }
  }

  void _countdown(_Ph phase, int secs, {required VoidCallback then}) {
    _tick?.cancel();
    _leftV.value = secs;
    setState(() {
      ph = phase;
      total = secs;
    });
    _tick = Timer.periodic(const Duration(seconds: 1), (tm) {
      if (!mounted) return tm.cancel();
      final next = math.max(0, _leftV.value - 1);
      _leftV.value = next;
      if (next <= 0) {
        tm.cancel();
        then();
      }
    });
  }

  /// plays the item's recording, one at a time;
  /// a mock test then listens by itself.
  Future<void> _play({bool slow = false}) async {
    if (_playingTts || _askingLeave) return;
    final clip = VoicePack.lineClip(it.zh);
    final maxPlays = it.k == 's' ? (run.mock ? 1 : 2) : (run.mock ? 1 : 99);
    if (played >= maxPlays) return;
    final seq = ++_playSeq;
    setState(() {
      _playingTts = true;
      played++;
    });
    await VoicePack.instance.playClip(clip, slow: slow, at: run.mock ? 1 : null);
    if (!mounted || seq != _playSeq) return;
    setState(() => _playingTts = false);
    if (_askingLeave || ph != _Ph.listen) return;
    if (run.mock && played >= maxPlays) _speak();
  }

  Future<void> _speak() async {
    if (busy || _askingLeave) return;
    noListen = false;
    final seq = ++_speakSeq;
    _tick?.cancel();
    _playSeq++;
    _playingTts = false;
    app.stopSpeaking();
    if (!app.canListen) {
      setState(() {
        noListen = true;
        ph = _Ph.speak;
      });
      return;
    }
    final secs = hkAnswerSec(it.k, it.lv, chars: it.chars);
    _leftV.value = secs;
    setState(() {
      ph = _Ph.speak;
      busy = true;
      partial = '';
      total = secs;
    });
    _speakStart = DateTime.now().millisecondsSinceEpoch;
    _speechBegin = null;
    _tick = Timer.periodic(const Duration(seconds: 1), (tm) {
      if (!mounted) return tm.cancel();
      _leftV.value = math.max(0, _leftV.value - 1);
    });
    level.value = 0;
    final hotwords = <String>[
      ...it.kw,
      if (it.w != null) it.w!.h,
      if (it.zh.length <= 10) it.zh,
    ];
    final heard = await app.listenRaw(
      limitMs: secs * 1000 + 600,
      hotwords: hotwords,
      onEvent: (ev) {
        if (!mounted || seq != _speakSeq) return;
        switch (ev['t']) {
          case 'begin':
            _speechBegin ??= DateTime.now().millisecondsSinceEpoch;
          case 'rms':
            level.value = (((ev['v'] as num).toDouble() + 2) / 12).clamp(0.0, 1.0);
          case 'partial':
            final v = '${ev['v']}';
            setState(() {
              partial = v;
              if (it.k == 't') live = alignLivePrefix(it.zh, v, app.spk, app.sounds);
            });
            // a text read aloud: done when its last characters were read
            if (it.k == 't' && _readToEnd(live)) Native.I.listenStop();
        }
      },
    );
    _tick?.cancel();
    if (!mounted || seq != _speakSeq) return;
    final t0 = _speechBegin ?? _speakStart ?? 0;
    final used = math.max(1, ((DateTime.now().millisecondsSinceEpoch - t0) / 1000).round());
    busy = false;
    if (heard == null) {
      // Cancelled/paused (e.g. app backgrounded) or permission/recognizer missing: do NOT score 0 silently.
      // (a refused microphone too: a mock test stood still here, with nothing to press but the microphone, QA M7)
      setState(() => noListen = _deaf || app.listenBroke);
      return;
    }
    _mark(heard, used);
  }

  bool _readToEnd(({List<bool> ok, int frontier, double progress})? r) {
    if (r == null) return false;
    final idx = <int>[];
    final len = math.min(r.ok.length, _runes.length);
    for (var k = 0; k < len; k++) {
      if (isHan(_runes[k])) idx.add(k);
    }
    if (idx.length < 4) return false;
    final last = idx.sublist(idx.length - 3);
    return last.every((k) => r.ok[k]) && r.progress > .6;
  }

  /// on without an answer: nothing on the phone could listen, so the question carries no score (QA O6)
  void _mute() {
    task
      ..done = true
      ..mute = true;
    run.mock ? _nextMock() : _next();
  }

  void _mark(List<String> heard, int secs) {
    final t = task;
    t.secs = secs;
    t.heard = heard.isEmpty ? '' : hanDigits(heard.first);
    if (it.k == 's' || it.k == 'q' || it.k == 'a' || it.k == 'p' || it.k == 'g') {
      final ts = scoreTalkBest(heard, it, secs, app.sounds, app.vocab);
      t.talk = ts;
      t.score = ts.score;
    } else {
      final r = scoreSpeech(it.zh, heard, app.spk, app.sounds);
      t.said = r;
      t.score = heard.isEmpty ? 0 : (r.share(it.zh) * 100).round();
      if (r.heard.isNotEmpty) t.heard = r.heard;
    }
    t.done = true;
    app.spkLog.counted(it.lv, it.k);
    app.spkLog.spoke(app.lm.today(), t.score);
    if (t.heard.isNotEmpty) app.lm.addDay();
    app.saveSpk();
    if (run.mock) {
      _nextMock();
    } else {
      t.score >= 76 ? Hx.ok() : Hx.no();
      setState(() => ph = _Ph.result);
    }
  }

  void _nextMock() {
    if (i + 1 >= tasks.length) {
      _endMock();
      return;
    }
    final partChange = tasks[i + 1].it.k != it.k;
    i++;
    if (partChange) {
      setState(() => ph = _Ph.part);
    } else {
      _enter();
    }
  }

  void _endMock() {
    final m = mock!;
    if (m.heardAny) {
      app.spkLog.saveMock(m, app.lm.now());
      app.saveSpk();
    }
    app.inExam = false;
    app.changed();
    setState(() => ph = _Ph.mockEnd);
  }

  void _next() {
    if (i + 1 < tasks.length) {
      i++;
      _enter();
    } else {
      setState(() => ph = _Ph.end);
    }
  }

  void _retry() {
    final t = task;
    t
      ..done = false
      ..mute = false
      ..heard = ''
      ..score = 0
      ..said = null
      ..talk = null;
    _enter();
  }

  void _startMock() {
    app.inExam = true;
    app.changed();
    i = 0;
    setState(() => ph = _Ph.part);
  }

  bool _back() {
    if (busy && !run.mock) {
      Native.I.listenStop();
      return true;
    }
    if (run.mock && mock != null && ph != _Ph.intro && ph != _Ph.mockEnd) {
      _askLeave();
      return true;
    }
    app.go(app.hkFrom);
    return true;
  }

  Future<void> _askLeave() async {
    if (_askingLeave) return;
    _askingLeave = true;
    final pausedPh = ph;
    final pausedLeft = _leftV.value;
    final wasPlaying = _playingTts;
    testHidden.value = true;
    _tick?.cancel();
    _playSeq++;
    _playingTts = false;
    app.stopSpeaking();
    // an answer under way is cut off and not marked; after "stay" it is said again (QA M8: ✕ ended it unasked)
    final wasSpeaking = busy;
    if (busy) {
      _speakSeq++;
      busy = false;
      Native.I.listenStop();
    }
    final t = app.t;
    var yes = false;
    try {
      yes = await askStop(context, title: t.testLeaveT, body: t.hkLeave, stay: t.testLeaveStay, go: t.testLeaveGo);
    } finally {
      _askingLeave = false;
      testHidden.value = false;
    }
    if (!mounted) return;
    if (yes) {
      _speakSeq++;
      app.stopSpeaking();
      app.go(app.hkFrom);
    } else if (wasSpeaking && ph == _Ph.speak) {
      await _speak();
    } else if (pausedPh == _Ph.prep && ph == _Ph.prep && pausedLeft > 0) {
      _countdown(_Ph.prep, pausedLeft, then: _speak);
    } else if (pausedPh == _Ph.listen && ph == _Ph.listen && (wasPlaying || played == 0)) {
      // the question that was cut off is read again from its start and its play does not count: a mock test has only
      // one, and goes on to the microphone by itself after it (audit, 26 Dec 2026: it stood still here)
      if (wasPlaying) played = math.max(0, played - 1);
      _play();
    }
  }

  // ------------------------------------------------------------ view
  /// (a page inside this screen opens and closes as every page does)
  @override
  Widget build(BuildContext context) => ZoomSwap(name: switch (ph) { _Ph.load || _Ph.intro => 'intro', _Ph.end || _Ph.mockEnd => 'end', _ => 'run' }, depth: switch (ph) { _Ph.load || _Ph.intro => 0, _Ph.end || _Ph.mockEnd => 2, _ => 1 }, child: _shown(context));

  Widget _shown(BuildContext context) {
    final t = app.t;
    final title = run.mock ? '${t.hkMockTitle} · ${hkName(run.lv)}' : hkKindName(run.k);
    // the opening and the results are pages with a head of their own
    final page = const {_Ph.intro, _Ph.end, _Ph.mockEnd}.contains(ph);
    return SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          // (the opening and the results keep their own margins, measured on the window: a narrow box round them left
          // a tablet lying down a column of a few letters)
          constraints: BoxConstraints(maxWidth: page ? double.infinity : 680),
          child: Column(
            children: [
              if (!page)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                  child: LiveHead(
                    marks: [for (final (n, x) in tasks.indexed) n < i || x.done && n == i ? (run.mock || x.score >= 60) : null],
                    i: i,
                    title: title,
                    onClose: _back,
                  ),
                ),
              Expanded(
                child: PageTurn(id: '$ph$i', at: i, child: _body(context)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context) => switch (ph) {
    _Ph.load => const SizedBox(),
    _Ph.intro => _intro(context),
    _Ph.part => _partCard(context),
    _Ph.end => _practiceEnd(context),
    _Ph.mockEnd => _HkResult(mock: mock!, onTrain: (k) => app.startHk(run.lv, k: k), onDone: () => app.go(app.hkFrom)),
    _ => _item(context),
  };

  /// what is asked and said on the sky, what is pressed on the ground
  Widget _scroll(List<Widget> children, {required Widget bottom}) => SpeakBody(
    top: (side) => HiddenWhileAsked(child: ListView(padding: EdgeInsets.fromLTRB(side, 10, side, 24), children: children)),
    act: bottom,
  );

  // the mock's opening: how much, its parts, what the phone still needs
  Widget _intro(BuildContext context) {
    final p = Th.pal(context);
    final t = app.t, d = app.dna;
    return CalmPage(
      title: t.hkMockTitle,
      onBack: _back,
      bottom: BottomAct(label: t.hkStart, onTap: tasks.isEmpty ? null : _startMock),
      children: [
        SkySay('${d.qs(hkMockN(run.lv))}\n${d.about(hkMockMin(run.lv))}', over: hkName(run.lv)),
        CalmList([for (final (k, n) in hkPaper(run.lv)) CalmRow(han: _kindHan(k), title: hkKindName(k), sub: d.qs(n))]),
        if (SpeechSetup.missing) ...[CalmH(d.prepT), const SpeechSetup()],
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Text(d.ownClock, style: F.s(16, c: p.soft, h: 1.45)),
        ),
      ],
    );
  }

  Widget _partCard(BuildContext context) {
    final p = Th.pal(context);
    final t = app.t;
    final k = it.k;
    final n = tasks.where((x) => x.it.k == k).length;
    final how = switch (k) {
      'r' || 'x' => t.hkRepeatHow,
      'a' => t.hkHeardHow,
      'p' => t.hkPhotoHow,
      'g' => t.hkStoryHow,
      's' => t.hkRetellHow,
      't' => t.hkReadHow,
      _ => t.hkAnswerHow,
    };
    return _scroll(
      [
        const SizedBox(height: 40),
        Center(child: FlatIcon(hkIcon(k).$1, pig: hkIcon(k).$2, size: 64)),
        const SizedBox(height: 16),
        Text(hkKindName(k), textAlign: TextAlign.center, style: F.s(25, w: FontWeight.w700, c: p.fg)),
        const SizedBox(height: 6),
        Text(app.dna.qs(n), textAlign: TextAlign.center, style: F.s(16, w: FontWeight.w600, c: p.fg)),
        const SizedBox(height: 14),
        Text(how, textAlign: TextAlign.center, style: F.s(16, c: p.fg, h: 1.45)),
      ],
      bottom: GoBtn(label: t.next, wide: true, onTap: _enter),
    );
  }

  // one item: the prompt, then listening, then (practice) the marks
  Widget _item(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final k = it.k;
    final result = ph == _Ph.result;
    final kids = <Widget>[];
    final how = switch (k) {
      'r' || 'x' => t.hkRepeatHow,
      'a' => t.hkHeardHow,
      'p' => t.hkPhotoHow,
      'g' => t.hkStoryHow,
      's' => t.hkRetellHow,
      't' => t.hkReadHow,
      _ => t.hkAnswerHow,
    };
    kids.add(Text('${hkKindName(k)}. $how', style: F.s(16, c: p.fg, h: 1.4)));
    kids.add(const SizedBox(height: 12));

    // ---- the prompt
    if (hkHeard(k)) {
      final visible = result || showText;
      final canPlay = !_playingTts && !(k == 's' && played >= 2);
      kids.add(_Say(

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    k == 's' ? t.hkPlayed(played, run.mock ? 1 : 2) : '',
                    style: F.s(13, w: FontWeight.w700, c: p.soft),
                  ),
                ),
                if (!run.mock && ph != _Ph.speak) ...[
                  Tonal(label: t.hkSlow, onTap: canPlay ? () => _play(slow: true) : null),
                  const SizedBox(width: 8),
                  Tonal(label: t.hkPlay, lead: Icon2(I.speaker, size: 15, color: p.fg), onTap: canPlay ? () => _play() : null),
                ],
              ],
            ),
            if (visible) ...[
              const SizedBox(height: 12),
              if (task.said != null && result)
                _MarkedText(it: it, ok: task.said!.ok)
              else
                Text(it.zh, locale: const Locale('zh', 'CN'), style: F.s(k == 's' ? 19 : 23, family: F.zh, w: FontWeight.w600, c: p.fg, h: 1.6)),
              const SizedBox(height: 6),
              Text(it.py, style: F.s(13.5, c: p.soft, h: 1.45)),
            ] else if (!run.mock && ph != _Ph.speak) ...[
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(onPressed: () => setState(() => showText = true), child: Text(t.hkShowText, style: F.s(14, w: FontWeight.w700, c: th.acc))),
              ),
            ],
          ],
        ),
      ));
    } else if (k == 'p' || k == 'g') {
      // a picture: one sentence about it; a story: three or four pictures left to right (the model once marked)
      final pics = it.img.split(' ').where((x) => x.isNotEmpty).toList();
      kids.add(_Say(

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (pics.length == 1)
              SizedBox(height: 200, child: SceneImg(it.img, radius: 18, say: true))
            else
              Row(
                children: [
                  for (final (n, x) in pics.indexed) ...[
                    if (n > 0) const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        children: [
                          AspectRatio(
                            aspectRatio: 1,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: p.line)),
                              child: SceneImg(x, say: true),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text('${n + 1}', style: F.s(12, w: FontWeight.w800, c: p.soft)),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            if (result) ...[
              const SizedBox(height: 12),
              Text(it.zh, locale: const Locale('zh', 'CN'), style: F.s(20, family: F.zh, w: FontWeight.w600, c: p.fg, h: 1.5)),
              const SizedBox(height: 4),
              Text(it.py, style: F.s(13.5, c: p.soft, h: 1.4)),
              if (it.trIn(app.lang).isNotEmpty) ...[const SizedBox(height: 6), Text(it.trIn(app.lang), style: F.s(13.5, c: p.mute, h: 1.4))],
            ],
          ],
        ),
      ));
    } else if (k == 't') {
      kids.add(_Say(

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (result && task.said != null)
              _MarkedText(it: it, ok: task.said!.ok, size: 21)
            else if (live != null)
              _MarkedText(it: it, ok: live!.ok, size: 21, live: true)
            else
              Text(it.zh, locale: const Locale('zh', 'CN'), style: F.s(21, family: F.zh, w: FontWeight.w600, c: p.fg, h: 1.75)),
            if (showPy || result) ...[const SizedBox(height: 10), Text(it.py, style: F.s(13.5, c: p.soft, h: 1.45))],
            if (!run.mock && !result)
              Align(
                alignment: Alignment.centerLeft,
                child: _PyChip(on: showPy, onTap: () => setState(() => showPy = !showPy)),
              ),
          ],
        ),
      ));
    } else {
      // a question: its text (pinyin at Dasar), the study language in practice, the keywords
      kids.add(_Say(

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(it.zh, locale: const Locale('zh', 'CN'), style: F.s(20, family: F.zh, w: FontWeight.w600, c: p.fg, h: 1.5)),
                      if (it.lv <= 2 || showPy || result) ...[const SizedBox(height: 4), Text(it.py, style: F.s(13.5, c: p.soft, h: 1.4))],
                      if (!run.mock || result) ...[const SizedBox(height: 6), Text(it.trIn(app.lang), style: F.s(13.5, c: p.mute, h: 1.4))],
                    ],
                  ),
                ),
                IgnorePointer(ignoring: busy, child: Opacity(opacity: busy ? .4 : 1, child: Spk(it.zh, size: 30))),
              ],
            ),
            if (it.lv > 1 && !showPy && !result)
              Align(
                alignment: Alignment.centerLeft,
                child: _PyChip(on: false, onTap: () => setState(() => showPy = true)),
              ),
          ],
        ),
      ));
    }

    // ---- keywords (a retell after listening, a question always)
    if ((k == 's' && (ph == _Ph.speak || result)) || k == 'q') {
      final said = task.talk?.hit ?? [for (final w in it.kw) if (partial.isNotEmpty && saysWord(partial, w, app.sounds)) w];
      kids.addAll([
        const SizedBox(height: 14),
        Text(
          k == 'q' ? t.hkKwQ : t.hkKw,
          style: F.s(13, w: FontWeight.w700, c: p.soft),
        ),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [for (final w in it.kw) _KwChip(w, said.contains(w))]),
      ]);
    }

    // ---- what is being heard
    if (ph == _Ph.speak && partial.isNotEmpty && k != 't') {
      kids.addAll([
        const SizedBox(height: 14),
        Text(t.hkHeard, style: F.s(12.5, w: FontWeight.w700, c: p.mute)),
        const SizedBox(height: 4),
        Text(partial, locale: const Locale('zh', 'CN'), style: F.s(17, family: F.zh, c: p.fg, h: 1.5)),
      ]);
    }
    if (noListen) kids.addAll([const SizedBox(height: 14), _Note(app.micBlocked ? t.spkDenied : (app.canListen ? app.calm.noEars : t.hkNoListen), warn: true)]);

    // ---- the marks (practice)
    if (result) kids.addAll(_marks(context));

    // ---- the bottom: the clock and the main action
    return _scroll(kids, bottom: Builder(builder: _act));
  }

  /// the ground: the clock and what to press
  Widget _act(BuildContext context) {
    final p = Th.pal(context);
    final t = app.t;
    Widget bottom;
    if (ph == _Ph.listen) {
      bottom = run.mock
          ? _Clock(label: t.hkPlay, leftV: _leftV, total: 0)
          : GoBtn(label: t.hkSpeak, wide: true, icon: I.mic, onTap: _speak);
    } else if (ph == _Ph.prep) {
      bottom = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Clock(label: t.hkPrep, leftV: _leftV, total: total),
          const SizedBox(height: 10),
          GoBtn(label: t.hkReady, wide: true, icon: I.mic, onTap: _speak),
        ],
      );
    } else if (ph == _Ph.speak) {
      bottom = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (total > 0) ...[_Clock(label: t.hkLeft, leftV: _leftV, total: total), const SizedBox(height: 8)],
          BigMic(
            onTap: busy ? () => Native.I.listenStop() : (noListen && !app.canListen ? null : _speak),
            busy: busy,
            levelListenable: level,
            seconds: math.max(1, total),
          ),
          Text(busy ? t.hkListening : t.spkTap, textAlign: TextAlign.center, style: F.s(16, w: FontWeight.w600, c: p.fg)),
          if (noListen) ...[const SizedBox(height: 8), GroundBtn(t.next, onTap: _mute)],
        ],
      );
    } else {
      // the marks: try again, next
      bottom = Row(
        children: [
          Expanded(flex: 3, child: GoBtn(label: t.next, wide: true, onTap: _next)),
          const SizedBox(width: 10),
          Expanded(flex: 2, child: GroundBtn(t.hkRetry, onTap: _retry)),
        ],
      );
    }
    return bottom;
  }

  List<Widget> _marks(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final tk = task;
    final out = <Widget>[const SizedBox(height: 16)];
    out.add(Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ScoreRing(tk.score),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t.hkHeard, style: F.s(12.5, w: FontWeight.w700, c: p.mute)),
              const SizedBox(height: 2),
              Text(tk.heard.isEmpty ? t.hkNothing : tk.heard, style: F.s(tk.heard.isEmpty ? 14 : 16, family: tk.heard.isEmpty ? F.ui : F.zh, c: p.fg, h: 1.45)),
              if (tk.talk != null) ...[
                const SizedBox(height: 6),
                Text(t.hkSaid(tk.talk!.chars, tk.talk!.cpm), style: F.s(12.5, c: p.soft)),
                Text(t.hkBandN(tk.talk!.band, hkBand(it.lv)), style: F.s(12.5, c: p.soft)),
              ],
            ],
          ),
        ),
      ],
    ));
    if ((it.k == 's' || it.k == 't') && it.trIn(app.lang).isNotEmpty) {
      out.addAll([
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => setState(() => showTr = !showTr),
            child: Text(t.hkMeaning, style: F.s(14, w: FontWeight.w700, c: th.acc)),
          ),
        ),
        if (showTr) Text(it.trIn(app.lang), style: F.s(14, c: p.soft, h: 1.45)),
      ]);
    }
    if (it.k == 'r' || it.k == 'x' || it.k == 'a') {
      final tr = it.trIn(app.lang);
      if (tr.isNotEmpty) out.addAll([const SizedBox(height: 10), Text(tr, style: F.s(13.5, c: p.mute, h: 1.4))]);
    }
    return out;
  }

  Widget _practiceEnd(BuildContext context) {
    final d = app.dna, t = app.t;
    final said = [for (final x in tasks) if (!x.mute) x];
    final avg = said.isEmpty ? 0 : (said.fold<int>(0, (a, x) => a + x.score) / said.length).round();
    return CalmPage(
      title: hkKindName(run.k),
      onBack: _back,
      bottom: BottomAct(
        label: t.hkRetry,
        onTap: () {
          final b = app.spkBank;
          if (b != null) _practiceRound(b);
        },
        link: t.tourDone,
        onLink: () => app.go(app.hkFrom),
      ),
      children: [
        if (said.isEmpty)
          SkySay(t.lsNoScore, sub: app.calm.noEars)
        else ...[
          ScoreHero(value: avg, max: 100, cut: 60, cutLabel: d.targetAt(60), good: avg >= 60, verdict: avg >= 60 ? d.overTarget : d.underTarget, sub: d.qs(said.length)),
          LaoshiAdvice(head: hkWhy(said.reduce((a, b) => b.score < a.score ? b : a)), items: hkAdvice(said, null)),
        ],
        CalmH(d.yourAnswers),
        HkAnswers(tasks),
        _guide(context),
      ],
    );
  }
}

Widget _guide(BuildContext context) => Padding(
  padding: const EdgeInsets.fromLTRB(6, 14, 6, 6),
  child: Text(app.dna.guide, style: F.s(14, c: Th.pal(context).soft, h: 1.4)),
);

/// why an answer got its score, in one sentence
String hkWhy(HkTask x) {
  final d = app.dna;
  if (x.heard.trim().isEmpty && x.said == null) return d.hkSilent;
  if (x.score >= 76) return d.hkGood;
  if (x.it.k == 'q' || x.it.k == 'a') {
    // the question said back is no answer
    String han(String s) => s.runes.map(String.fromCharCode).where(isHan).join();
    final h = han(x.heard), q = han(x.it.zh);
    if (h.length >= 4 && q.contains(h)) return d.hkRepeat;
  }
  final talk = x.talk;
  if (talk != null && talk.miss.isNotEmpty && talk.hit.length < talk.miss.length) return d.hkFew;
  if (x.said != null) return app.t.hkRepeatHow;
  return d.hkShort;
}

/// Laoshi's advice after speaking: the weakest part ([onTrain] opens it), then how to make an answer longer
List<Advice> hkAdvice(List<HkTask> tasks, void Function(String k)? onTrain) {
  final d = app.dna;
  final by = <String, List<int>>{};
  for (final x in tasks) {
    (by[x.it.k] ??= []).add(x.score);
  }
  final avg = {for (final e in by.entries) e.key: (e.value.fold<int>(0, (a, b) => a + b) / e.value.length).round()};
  if (avg.isEmpty) return const [];
  final weak = avg.entries.reduce((a, b) => b.value < a.value ? b : a);
  final talks = tasks.where((x) => const {'q', 'a', 'g', 's', 'p'}.contains(x.it.k)).toList();
  return [
    if (onTrain != null && weak.value < 90)
      (han: _kindHan(weak.key), title: d.train(hkKindShort(weak.key)), sub: d.weakestScore(weak.value), onTap: () => onTrain(weak.key)),
    if (talks.isNotEmpty && talks.any((x) => x.score < 80)) (han: '句', title: d.reasonT, sub: d.reasonD, onTap: null),
    if (onTrain == null && weak.value < 60)
      (han: '读', title: app.t.hubShadow, sub: app.t.hkRepeatHow, onTap: () => app.go('shadowing')),
  ];
}

