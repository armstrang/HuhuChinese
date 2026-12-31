/// HSK 1–6 Daily Conversation: 120 multi-turn everyday Mandarin scenarios (20 per level × 4 turns,
/// randomized detail variants, 4 languages) powered by on-device Local AI coaching & branching replies.
/// Graduated difficulty:
/// - HSK 1–2: Hanzi + Pinyin + Translation + Pinyin keyword hints
/// - HSK 3: Hanzi + Pinyin + Tap-to-peek Translation
/// - HSK 4–6: Pure Hanzi (NO Pinyin) + Tap-to-peek Translation + Hanzi-only keywords
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/daily_talk.dart';
import '../app/native.dart';
import '../app/speaking_i18n.dart';
import '../app/syllabus.dart';
import '../app/talk/nlu.dart' show TalkNlu;
import '../app/voice_pack.dart';
import '../app/haptics.dart';
import 'focus.dart' show Capsule;
import 'hskk.dart' show TalkList, talksDone;
import 'calm_kit.dart';
import 'glass.dart';
import 'icons.dart';
import 'kit.dart';
import 'level_lock.dart';
import 'live.dart' show dropLive, syncLive;
import 'theme.dart';
import 'word_ui.dart';
import 'stage.dart' show ZoomSwap;
import 'turn.dart';

/// the situation to open at once, set by the HSKK hub just before it goes here (read once)
String? dailyStart;

class DailyTalkScreen extends StatefulWidget {
  const DailyTalkScreen({super.key});
  @override
  State<DailyTalkScreen> createState() => _DailyTalkState();
}

class _DailyTalkState extends State<DailyTalkScreen> with WidgetsBindingObserver {
  DailyBank? _bank = app.dailyTalk;
  late bool _loading = _bank == null;
  late int _lv = app.trainLevel.clamp(1, 6);
  DailyScenario? _active;
  DailySession? _session;
  TalkNlu? _nlu;
  int _variantTick = 0;
  final Set<int> _peekedMsgs = {};

  final _scroll = ScrollController();
  int _runSeq = 0;
  bool _audioReview = false, _listening = false, _playing = false, _sending = false, _dragging = false;
  int _recordedMs = 0, _transcriptIndex = 0;
  // audit 14 Dec (I7): the play position ticks 8 times a second; it lives in its own notifier so only the scrubber
  // redraws, not the whole talk screen
  final _pos = ValueNotifier<int>(0);
  int get _positionMs => _pos.value;
  set _positionMs(int v) => _pos.value = v;
  List<int> _peaks = const [];
  List<String> _reviewHeard = const [];
  String _live = '';
  Timer? _playClock;
  final _recLevel = ValueNotifier<({double rms, int ms})>((rms: 0.0, ms: 0));
  static final _wordRe = RegExp(r'[\p{L}\p{N}]', unicode: true);

  /// whether a recording can be read here; asked again once the speech model has arrived, never in the middle of an answer
  void _askReview() {
    Native.I.talkAudioSupported().then((ok) {
      if (!mounted || _listening || _sending || _recordedMs > 0) return;
      setState(() => _audioReview = ok);
    });
  }

  @override
  void initState() {
    super.initState();
    app.backHook = _back;
    Native.I.talkRecEv = _onRecEv;
    Native.I.talkAudioDone = _onAudioDone;
    WidgetsBinding.instance.addObserver(this);
    // the offline speech model: downloaded from Play the first time, then loaded (not at app start)
    unawaited(app.prepareSpeech().then((r) {
      if (r == 'ready') _askReview();
    }));
    unawaited(VoicePack.instance.prepare()); // the chapter dialogues' recorded voices, when the pack is here
    _askReview();
    _pendingStart = dailyStart;
    dailyStart = null;
    if (_bank == null) {
      _loadBank();
    } else {
      _openPending();
    }
    app.loadTalkNlu().then((v) {
      if (mounted) _nlu = v;
    });
  }

  Future<void> _loadBank() async {
    final bank = await app.ensureDailyTalk();
    if (!mounted) return;
    setState(() {
      _bank = bank;
      _loading = false;
    });
    _openPending();
  }

  String? _pendingStart;

  /// the hub chose a situation: open it as soon as the bank is here
  void _openPending() {
    final id = _pendingStart;
    _pendingStart = null;
    if (id == null) return;
    final sc = _bank?.all.where((s) => s.id == id).firstOrNull;
    if (sc == null) return;
    _lv = sc.level;
    _fromHub = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _startScenario(sc);
    });
  }

  @override
  void dispose() {
    dropLive('dailytalk');
    if (app.backHook == _back) app.backHook = null;
    if (Native.I.talkRecEv == _onRecEv) Native.I.talkRecEv = null;
    if (Native.I.talkAudioDone == _onAudioDone) Native.I.talkAudioDone = null;
    app.dailyTalkActive = false;
    WidgetsBinding.instance.removeObserver(this);
    if (_listening) {
      if (_audioReview) {
        unawaited(Native.I.talkRecordStop());
      } else {
        Native.I.listenStop();
      }
    }
    _playClock?.cancel();
    _playClock = null;
    if (_audioReview) _clearAudio();
    app.stopSpeaking();
    _pos.dispose();
    _recLevel.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.paused) return;
    if (_listening) {
      if (_audioReview) {
        unawaited(Native.I.talkRecordStop());
      } else {
        unawaited(Native.I.listenStop());
      }
      setState(() {
        _runSeq++;
        _listening = false;
        _sending = false;
      });
    } else if (_playing) {
      _playClock?.cancel();
      _playClock = null;
      unawaited(Native.I.talkAudioPause());
      setState(() => _playing = false);
    }
  }

  void _onRecEv(Map ev) {
    if (!mounted || !_listening) return;
    if (ev['t'] == 'rms') {
      final v = ((ev['v'] as num?)?.toDouble() ?? 0.0).clamp(0.0, 1.0);
      final ms = (ev['ms'] as num?)?.toInt() ?? _recLevel.value.ms;
      _recLevel.value = (rms: v, ms: ms);
    }
  }

  void _onAudioDone() {
    if (!mounted || !_playing) return;
    _playClock?.cancel();
    _playClock = null;
    setState(() {
      _playing = false;
      _positionMs = _recordedMs;
    });
  }

  bool _back() {
    app.stopSpeaking();
    if (_active != null) {
      if (_listening) {
        if (_audioReview) {
          unawaited(Native.I.talkRecordStop());
        } else {
          Native.I.listenStop();
        }
      }
      _clearAudio();
      app.dailyTalkActive = false;
      setState(() {
        _runSeq++;
        _active = null;
        _session = null;
        _peekedMsgs.clear();
        _listening = false;
        _sending = false;
      });
      // opened from the hub: back goes straight home to it
      if (_fromHub) {
        app.go('hskk');
      } else {
        app.changed();
      }
      return true;
    }
    app.go('hskk');
    return true;
  }

  bool _fromHub = false;

  void _startScenario(DailyScenario sc) {
    app.stopSpeaking();
    _clearAudio();
    app.dailyTalkActive = true;
    _variantTick++;
    setState(() {
      _runSeq++;
      _active = sc;
      _peekedMsgs.clear();
      _session = DailySession(
        sc,
        lang: app.lang,
        seed: DateTime.now().microsecondsSinceEpoch + _variantTick,
        nlu: _nlu,
      );
      _listening = false;
      _sending = false;
      _live = '';
    });
    app.changed();
  }

  void _nextTopic() {
    final list = _bank?.byLevel(_lv) ?? const <DailyScenario>[];
    if (list.isEmpty) return;
    final curIdx = _active == null ? -1 : list.indexWhere((s) => s.id == _active!.id);
    final next = list[(curIdx + 1) % list.length];
    _startScenario(next);
  }

  void _clearAudio() {
    _playClock?.cancel();
    _playClock = null;
    _recordedMs = 0;
    _positionMs = 0;
    _playing = false;
    _dragging = false;
    _peaks = const [];
    _reviewHeard = const [];
    _transcriptIndex = 0;
    _recLevel.value = (rms: 0.0, ms: 0);
    if (_audioReview) unawaited(Native.I.talkAudioClear());
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scroll.hasClients) {
        scrollSoft(_scroll, _scroll.position.maxScrollExtent, motion(context, MD.base), curve: Curves.easeOut);
      }
    });
  }

  List<String> _cleanHypotheses(List<String>? heard) => [
    if (heard != null)
      for (final text in heard)
        if (_wordRe.hasMatch(text)) text.trim(),
  ];

  Future<void> _recordOrListen() async {
    if (_sending) return;
    if (_audioReview) {
      if (_listening) {
        await Native.I.talkRecordStop();
        return;
      }
      app.stopSpeaking();
      setState(() {
        _clearAudio();
        _listening = true;
      });
      final seq = _runSeq;
      final rec = await Native.I.talkRecord();
      if (!mounted || _runSeq != seq) return;
      setState(() {
        _listening = false;
        _recordedMs = (rec?['ms'] as num?)?.toInt() ?? 0;
        _peaks = (rec?['peaks'] as List?)?.whereType<int>().toList() ?? const [];
      });
      if (rec?['denied'] == true) {
        app.micPermissionDenied();
        return;
      }
      if (_recordedMs == 0) {
        app.toast(app.t.talkNoHear, 2500);
        return;
      }
      setState(() => _sending = true);
      await app.speechReadyWithin(); // the model may still be downloading or loading: bounded
      if (!mounted || _runSeq != seq) return;
      final heard = await Native.I.talkAudioSend(
        recordedMs: _recordedMs,
      );
      if (!mounted || _runSeq != seq) return;
      setState(() {
        _sending = false;
        _reviewHeard = _cleanHypotheses(heard);
        if (heard == null) {
          // nobody here can read a recording: from now on the phone listens while the learner speaks
          _clearAudio();
          _audioReview = false;
        }
      });
      if (heard == null) app.toast(app.calm.noEars, 5000);
      return;
    }

    // Live offline ASR fallback
    if (_listening) {
      Native.I.listenStop();
      return;
    }
    app.stopSpeaking();
    setState(() {
      _listening = true;
      _live = '';
      _reviewHeard = const [];
      _transcriptIndex = 0;
    });
    final seq = _runSeq;
    final heard = await app.listenRaw(
      limitMs: 30000,
      conversation: true,
      onEvent: (ev) {
        if (!mounted || _runSeq != seq || ev['t'] != 'partial') return;
        setState(() => _live = '${ev['v']}');
      },
    );
    if (!mounted || _runSeq != seq) return;
    setState(() {
      _listening = false;
      _live = '';
    });
    if (heard == null) {
      // nothing could listen: "not clear enough" would put it on the learner (QA O7)
      if (app.listenBroke) app.toast(app.calm.noEars, 5000);
      return;
    }
    final hyps = _cleanHypotheses(heard);
    if (hyps.isEmpty) {
      app.toast(app.t.talkNoHear, 2500);
      return;
    }
    setState(() => _reviewHeard = hyps);
  }

  Future<void> _togglePlay() async {
    if (_sending || _recordedMs == 0) return;
    if (_playing) {
      _playClock?.cancel();
      _playClock = null;
      await Native.I.talkAudioPause();
      if (mounted) setState(() => _playing = false);
      return;
    }
    final seq = _runSeq;
    if (_positionMs >= _recordedMs) {
      await Native.I.talkAudioSeek(0);
      if (!mounted || seq != _runSeq) return;
      _positionMs = 0;
    }
    final ok = await Native.I.talkAudioPlay();
    if (!mounted || seq != _runSeq || _recordedMs == 0 || _sending) return;
    if (!ok) {
      app.toast(app.t.talkNoHear, 2500);
      return;
    }
    setState(() => _playing = true);
    _playClock?.cancel();
    _playClock = Timer.periodic(const Duration(milliseconds: 125), (tm) async {
      try {
        final pos = await Native.I.talkAudioPosition();
        if (!mounted || seq != _runSeq || !tm.isActive || _recordedMs == 0 || _dragging) return;
        _positionMs = pos.clamp(0, _recordedMs);
        if (_positionMs >= _recordedMs) {
          tm.cancel();
          setState(() {
            _playing = false;
            _positionMs = _recordedMs;
          });
        }
      } catch (_) {
        tm.cancel();
        if (mounted && seq == _runSeq) setState(() => _playing = false);
      }
    });
  }

  void _sendReply() {
    final s = _session;
    if (s == null || _sending || _reviewHeard.isEmpty) return;
    final text = _reviewHeard[_transcriptIndex.clamp(0, _reviewHeard.length - 1)];
    setState(() {
      _clearAudio();
      final sc = s.submit(text);
      app.spkLog.spoke(app.lm.today(), sc * 10);
      app.lm.addDay();
      app.saveSpk();
    });
    if (s.over) {
      app.playSfx('done');
      SyllabusEngine.markMissionDoneByDailyId(app, s.scenario.id);
    }
    _scrollDown();
  }

  static String _fmtMs(int ms) {
    final sec = (ms / 1000).round().clamp(0, 99);
    return '0:${sec.toString().padLeft(2, '0')}';
  }

  /// (a page inside this screen opens and closes as every page does)
  @override
  Widget build(BuildContext context) => ZoomSwap(name: _session == null ? 'list' : (_session!.over ? 'end' : 'talk'), depth: _session == null ? 0 : (_session!.over ? 2 : 1), child: _shown(context));

  Widget _shown(BuildContext context) {
    final th = Th.of(context);
    final c = SpeakingCopy(app.lang);
    final bottom = MediaQuery.paddingOf(context).bottom;
    final sc = _active;
    final ses = _session;
    syncLive(this, 'dailytalk', sc != null && ses != null && !ses.over);
    if (sc == null || ses == null) return _picker(th, c, bottom);
    if (ses.over) return _summary(th, c, ses);
    final turn = math.min(ses.turnIndex + 1, sc.turns.length);
    final ink = skyInkOf(context);
    return SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                child: SkyZone(
                  child: Row(
                    children: [
                      RoundBtn(icon: I.back, onTap: _back, label: app.t.back),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TalkHead(sc.titleIn(app.lang), '${sc.roleIn(app.lang)}, HSK ${sc.level}'),
                      ),
                      const SizedBox(width: 10),
                      Semantics(
                        label: c.dailyTurnBadge(turn, sc.turns.length),
                        excludeSemantics: true,
                        child: Text('$turn/${sc.turns.length}', style: F.s(16, w: FontWeight.w700, c: ink.fg, feat: F.tab)),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: SpeakBody(
                  top: (side) => ListView(
                    controller: _scroll,
                    padding: EdgeInsets.fromLTRB(side, 8, side, 24),
                    children: [
                      for (var i = 0; i < ses.messages.length; i++) _bubble(i, ses.messages[i], ses, th, c),
                      if (ses.currentHint.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 2, bottom: 12),
                          child: WordHints(ses.currentHint, py: DailyDifficulty.forLevel(sc.level).showHintPinyin),
                        ),
                    ],
                  ),
                  act: Builder(builder: (context) => _controls(context, th)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// the situations of a level: the level on one row, one paper list under it
  Widget _picker(Th th, SpeakingCopy c, double bottom) {
    final p = th.p;
    final list = _bank?.byLevel(_lv) ?? const <DailyScenario>[];
    final done = talksDone(_lv);
    return ScenePage(
      mark: 'market',
      gap: 58,
      end: 28 + bottom,
      head: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Capsule(title: c.dailyTitle, onBack: _back),
          const SizedBox(height: 8),
          SegPill(
            wide: true,
            height: 48,
            items: [for (var lv = 1; lv <= 6; lv++) '$lv'],
            locked: {for (final l in app.closedLevels) l - 1},
            say: [for (var lv = 1; lv <= 6; lv++) levelSay(lv)],
            selected: _lv - 1,
            label: 'HSK',
            onSelect: (i) {
              if (!app.levelOpen(i + 1)) return openLevelLock(context, i + 1);
              Hx.tick();
              setState(() => _lv = i + 1);
            },
          ),
        ],
      ),
      children: [
        if (_loading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Center(child: CircularProgressIndicator.adaptive()),
          )
        else if (list.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 36),
            child: Text(c.dailyLoadErr, textAlign: TextAlign.center, style: F.s(16, c: p.soft)),
          )
        else ...[
          CalmH(app.flat.doneOf(list.where((s) => done.contains(s.id)).length, list.length)),
          PageTurn(id: _lv, at: _lv, child: TalkList(list: list, done: done, onTap: _startScenario)),
          QuietLine(app.t.talkNote),
        ],
      ],
    );
  }

  Widget _bubble(int idx, DailyMessage m, DailySession ses, Th th, SpeakingCopy c) {
    final p = th.p;
    if (!m.mine) {
      final showTr = ses.difficulty.showTransByDefault || _peekedMsgs.contains(idx);
      final canToggleTr = !ses.difficulty.showTransByDefault && m.tr.isNotEmpty;
      return Align(
        alignment: Alignment.centerLeft,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 10, right: 32),
          child: Semantics(
            button: canToggleTr,
            toggled: canToggleTr ? showTr : null,
            child: GestureDetector(
              onTap: canToggleTr
                  ? () => setState(() {
                      if (_peekedMsgs.contains(idx)) {
                        _peekedMsgs.remove(idx);
                      } else {
                        _peekedMsgs.add(idx);
                      }
                    })
                  : null,
              child: Container(
              decoration: BoxDecoration(
                color: p.cardC,
                border: Border.all(color: p.line),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(6),
                  topRight: Radius.circular(18),
                  bottomLeft: Radius.circular(18),
                  bottomRight: Radius.circular(18),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(14, 12, 18, 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExcludeSemantics(
                    excluding: _listening,
                    child: IgnorePointer(ignoring: _listening, child: Spk(m.zh, voice: m.voice)),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m.zh, style: F.s(20, family: F.hz, w: FontWeight.w600, c: p.fg, h: 1.4)),
                        if (m.py.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(m.py, style: F.s(16, c: p.fg, h: 1.35)),
                        ],
                        if (showTr && m.tr.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(m.tr, style: F.s(16, c: p.soft, h: 1.35)),
                        ] else if (canToggleTr) ...[
                          const SizedBox(height: 4),
                          Text(c.peekTr, style: F.s(14, w: FontWeight.w700, c: th.acc)),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            ),
          ),
        ),
      );
    }
    final ev = m.eval;
    return Align(
      alignment: Alignment.centerRight,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10, left: 36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              decoration: BoxDecoration(
                color: p.sky.primary,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(18),
                  topRight: Radius.circular(18),
                  bottomLeft: Radius.circular(18),
                  bottomRight: Radius.circular(6),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 13),
              child: Text(m.zh, style: F.s(20, family: F.hz, w: FontWeight.w600, c: p.sky.onPrimary, h: 1.4)),
            ),
            if (m.score != null)
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.end,
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        Text('${m.score}/10', style: F.s(16, w: FontWeight.w700, c: p.fg, feat: F.tab)),
                        if (ev != null)
                          for (final kw in ev.hitKw.take(3))
                            Text('✓ $kw', style: F.s(16, w: FontWeight.w600, c: p.fg)),
                      ],
                    ),
                    if (ev != null && ev.tip.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(ev.tip, textAlign: TextAlign.right, style: F.s(14, c: p.fg, h: 1.35)),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// the talk is over: its score on the ground, what made it, what a good answer was, the talk itself
  Widget _summary(Th th, SpeakingCopy c, DailySession ses) {
    final total = ses.totalScore;
    return CalmPage(
      title: ses.scenario.titleIn(app.lang),
      onBack: _back,
      bottom: BottomAct(label: c.dailyNextTopic, onTap: _nextTopic, link: c.dailyReplay, onLink: () => _startScenario(ses.scenario)),
      children: [
        ScoreHero(
          value: total,
          max: 100,
          cut: 80,
          cutLabel: app.dna.targetAt(80),
          good: total >= 80,
          verdict: total >= 80 ? c.dailyGood : (total >= 55 ? c.dailyFair : c.dailyKeepGoing),
        ),
        CalmList([
          CalmRow(title: c.aiRel, end: '${ses.avgRelevance}%'),
          CalmRow(title: c.aiFlu, end: '${ses.avgFluency}%'),
          CalmRow(title: c.aiPol, end: '${ses.avgPoliteness}%'),
        ]),
        CalmH(c.dailyModels),
        CalmList([
          for (final (ti, turn) in ses.scenario.turns.indexed)
            CalmRow(
              title: ses.fillZh(turn.sampleZh),
              hanTitle: true,
              sub: ses.fillTr(turn.sampleTrIn(app.lang)),
              trailing: Spk(ses.fillZh(turn.sampleZh), size: 28, voice: ses.voiceOf(ti, part: 'ex')),
            ),
        ]),
        CalmH(app.dna.seeTalk),
        for (var i = 0; i < ses.messages.length; i++) _bubble(i, ses.messages[i], ses, th, c),
      ],
    );
  }

  /// on the ground: [context] has its colours; the heard answer is checked on a white card ([th])
  Widget _controls(BuildContext context, Th th) {
    final p = th.p;
    final g = Th.pal(context);
    final t = app.t;
    final hasReview = _reviewHeard.isNotEmpty || (_audioReview && _recordedMs > 0);
    return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_listening) ...[
            if (_live.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(_live, textAlign: TextAlign.center, style: F.s(20, family: F.zh, c: g.fg, h: 1.4)),
              ),
            Center(child: BigMic(onTap: _recordOrListen, busy: true, seconds: 30)),
            if (_audioReview)
              ValueListenableBuilder<({double rms, int ms})>(
                valueListenable: _recLevel,
                builder: (_, v, _) => Text(
                  '${t.talkListeningRec} ${_fmtMs(v.ms)}',
                  textAlign: TextAlign.center,
                  style: F.s(16, w: FontWeight.w600, c: g.fg, feat: F.tab),
                ),
              )
            else
              Text(t.spkListening, textAlign: TextAlign.center, style: F.s(16, w: FontWeight.w600, c: g.fg)),
          ]
          else if (_sending)
            Padding(padding: const EdgeInsets.symmetric(vertical: 30), child: Center(child: CircularProgressIndicator(color: g.fg)))
          else if (hasReview)
            Paper(
              radius: 18,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_audioReview && _recordedMs > 0) ...[
                    Row(
                      children: [
                        Press(
                          onTap: _togglePlay,
                          label: _playing ? t.spkStop : t.listen,
                          child: Hit48(
                            Container(
                              width: 38,
                              height: 38,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(shape: BoxShape.circle, color: th.acc.withValues(alpha: .16)),
                              child: Icon2(_playing ? I.close : I.speaker, size: 17, color: th.acc),
                            ),
                          ),
                        ),
                        Expanded(
                          child: ValueListenableBuilder<int>(
                            valueListenable: _pos,
                            builder: (c, pos, _) => Slider(
                              value: pos.clamp(0, math.max(1, _recordedMs)).toDouble(),
                              max: math.max(1, _recordedMs).toDouble(),
                              activeColor: th.acc,
                              onChangeStart: (_) => _dragging = true,
                              onChanged: (v) => _positionMs = v.round(),
                              onChangeEnd: (v) async {
                                _dragging = false;
                                await Native.I.talkAudioSeek(v.round());
                              },
                            ),
                          ),
                        ),
                        Text(_fmtMs(_recordedMs), style: F.s(12.5, c: p.soft, feat: F.tab)),
                      ],
                    ),
                    if (_peaks.isNotEmpty) const SizedBox(height: 4),
                  ],
                  if (_reviewHeard.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Text(t.talkNoHear, textAlign: TextAlign.center, style: F.s(13.5, c: p.soft)),
                    )
                  else
                    for (var idx = 0; idx < _reviewHeard.length; idx++) ...[
                      if (idx > 0) const SizedBox(height: 6),
                      Press(
                        onTap: () => setState(() => _transcriptIndex = idx),
                        label: _reviewHeard[idx],
                        selected: idx == _transcriptIndex,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            color: idx == _transcriptIndex ? th.acc.withValues(alpha: .16) : p.fgA(.05),
                            border: Border.all(
                              color: idx == _transcriptIndex ? th.acc.withValues(alpha: .5) : p.line,
                            ),
                          ),
                          child: Text(_reviewHeard[idx], style: F.s(16, family: F.zh, c: p.fg, h: 1.35)),
                        ),
                      ),
                    ],
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: Tonal(label: t.talkRetrySpeech, wide: true, onTap: _recordOrListen)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: GoBtn(label: t.talkSend, wide: true, onTap: _reviewHeard.isEmpty ? null : _sendReply),
                      ),
                    ],
                  ),
                ],
              ),
            )
          else ...[
            Center(child: BigMic(onTap: _recordOrListen, seconds: 30)),
            Text(t.talkSpeak, textAlign: TextAlign.center, style: F.s(16, w: FontWeight.w600, c: g.fg)),
          ],
        ],
      );
  }
}
