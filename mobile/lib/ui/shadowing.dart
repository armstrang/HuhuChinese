/// Sentence Shadowing Station:
/// - HSK mode (`bctOnly: false`, launched from HSKK): 5,334 HSK 1–6 sentences with graduated difficulty
///   (HSK 1–2: Pinyin + Meaning; HSK 3: Pinyin + Tap-to-Peek Meaning; HSK 4–6: Pure Hanzi, NO Pinyin + Tap-to-Peek).
/// - BCT mode (`bctOnly: true`, launched from Speak BCT): 1,100 BCT A/B sentences with graduated difficulty
///   (BCT A: Pinyin + Meaning; BCT B: Pure Hanzi, NO Pinyin + Tap-to-Peek).
/// Free practice only: never mutates FSRS memory states or schema keys.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/daily_talk.dart' show DailyDifficulty;
import '../app/speaking_i18n.dart';
import '../app/speech.dart';
import '../app/voice_pack.dart';
import 'calm_kit.dart';
import 'glass.dart';
import 'icons.dart';
import 'kit.dart' show RoundBtn;
import 'lesson/common.dart' show LMain, SpringIn;
import 'lesson/say_line.dart';
import 'lesson/stage_flow.dart' show TiruMic;
import 'live.dart';
import 'sheet.dart';
import 'theme.dart';
import 'word_ui.dart';

class _ShadowItem {
  final String badge, zh, py, tr;
  const _ShadowItem({required this.badge, required this.zh, required this.py, required this.tr});
}

/// the HSK level a round opens on, set by the HSKK hub just before it goes here (read once)
int? shadowStart;

/// the BCT book a round opens on, set by the BCT talk hub (read once)
String? shadowStartBook;

/// the sentence the opening shows: the round begins with it
String? shadowFirst;

/// tests: the same sentences every time (null = shuffled anew)
int? shadowSeed;

class ShadowingScreen extends StatefulWidget {
  final bool bctOnly;
  const ShadowingScreen({super.key, this.bctOnly = false});
  @override
  State<ShadowingScreen> createState() => _ShadowingState();
}

class _ShadowingState extends State<ShadowingScreen> {
  static const _roundSize = 10;
  static final _braceRe = RegExp('[{}]');
  final _rnd = math.Random(shadowSeed);

  // In HSK mode: _hskLv = 1..6. In BCT mode: _bctBook = 'a' | 'b'.
  late int _hskLv = (shadowStart ?? app.level).clamp(1, 6);
  String _bctBook = shadowStartBook ?? 'a';
  List<_ShadowItem> _round = const [];
  int _idx = 0;
  bool _loading = false;
  bool _done = false;
  bool _peekTr = false, _noMic = false;
  List<bool>? _ok, _tone;
  final Map<int, int> _scores = {};

  bool get _showPinyin => widget.bctOnly ? _bctBook == 'a' : DailyDifficulty.forLevel(_hskLv).showPinyin;
  bool get _autoShowTr => widget.bctOnly ? _bctBook == 'a' : DailyDifficulty.forLevel(_hskLv).showTransByDefault;

  @override
  void initState() {
    super.initState();
    shadowStart = null;
    shadowStartBook = null;
    _first = shadowFirst;
    shadowFirst = null;
    app.backHook = _back;
    unawaited(VoicePack.instance.prepare());
    _buildRound();
  }

  @override
  void dispose() {
    if (app.backHook == _back) app.backHook = null;
    app.stopSpeaking();
    super.dispose();
  }

  void _leave() {
    app.stopSpeaking();
    app.go(widget.bctOnly ? 'talk' : 'hskk');
  }

  bool _back() {
    // on the way with sentences said: leaving asks first
    if (!_done && _scores.isNotEmpty) {
      askLeave(context, _round.length - _idx, _leave);
    } else {
      _leave();
    }
    return true;
  }

  int _gen = 0;

  Future<void> _buildRound() async {
    final gen = ++_gen;
    app.stopSpeaking();
    if (!widget.bctOnly) {
      if (app.gram == null) {
        setState(() => _loading = true);
        try {
          await app.ensureGram();
        } catch (_) {}
        if (!mounted || gen != _gen) return;
      }
      final pool = [for (final e in app.sayable(_hskLv)) _ShadowItem(badge: 'HSK $_hskLv', zh: e.zh, py: e.py, tr: e.tr[app.lang] ?? e.tr['en'] ?? '')];
      pool.shuffle(_rnd);
      setState(() {
        _loading = false;
        _round = _pick(pool);
        _idx = 0;
        _done = false;
        _clear();
        _scores.clear();
      });
      return;
    }

    final book = _bctBook;
    var bank = app.lm.bct;
    if (bank == null) {
      setState(() => _loading = true);
      try {
        bank = await app.ensureBct();
      } catch (_) {}
      if (!mounted || gen != _gen) return;
    }
    final list = bank?.by[book] ?? const [];
    final pool = [
      for (final s in list)
        if (s.z.trim().isNotEmpty)
          _ShadowItem(
            badge: book == 'a' ? 'BCT A' : 'BCT B',
            zh: s.z.trim(),
            py: (s.zp ?? '').replaceAll(_braceRe, '').trim(),
            tr: s.t[app.lang] ?? s.t['en'] ?? s.t['id'] ?? '',
          ),
    ];
    pool.shuffle(_rnd);
    setState(() {
      _loading = false;
      _round = _pick(pool);
      _idx = 0;
      _done = false;
      _clear();
      _scores.clear();
    });
  }

  String? _first;

  /// a round out of [pool] (shuffled), the opening's sentence in front the first time
  List<_ShadowItem> _pick(List<_ShadowItem> pool) {
    final at = _first == null ? -1 : pool.indexWhere((x) => x.zh == _first);
    _first = null;
    if (at > 0) pool.insert(0, pool.removeAt(at));
    return pool.take(_roundSize).toList();
  }

  void _clear() {
    _peekTr = false;
    _ok = _tone = null;
  }

  void _pickBct(String book) {
    if (!mounted || _bctBook == book) return;
    _bctBook = book;
    _buildRound();
  }

  void _pickHskLv(int lv) {
    // (the level sheet can outlive its page)
    if (!mounted || _hskLv == lv) return;
    _hskLv = lv;
    _buildRound();
  }

  void _onSpoken(int sc, SpeakResult r) {
    if (_idx >= _round.length) return;
    // the first try of a sentence counts in the day's speaking
    if (_scores[_idx] == null) {
      app.spkLog.spoke(app.lm.today(), sc);
      app.lm.addDay();
      app.saveSpk();
    }
    setState(() {
      final prev = _scores[_idx];
      _scores[_idx] = prev == null ? sc : math.max(prev, sc);
      _ok = r.ok;
      _tone = r.toneOff;
    });
  }

  void _next() {
    app.stopSpeaking();
    if (_idx + 1 >= _round.length) {
      app.playSfx('done');
      setState(() => _done = true);
    } else {
      setState(() {
        _idx++;
        _clear();
      });
    }
  }

  int get _avgScore {
    if (_scores.isEmpty) return 0;
    final sum = _scores.values.fold<int>(0, (a, b) => a + b);
    return (sum / _scores.length).round();
  }

  static const _pass = 80;

  String get _title {
    final c = SpeakingCopy(app.lang);
    return widget.bctOnly ? c.shadowBctTitle : c.shadowHskTitle;
  }

  /// the level of the sentences, behind one button (it is chosen on the page before)
  void _pickLevel() => openSheet(context, name: 'shlv', (c) {
    Widget row(String name, bool on, void Function() pick) => PickRow(
      title: name,
      on: on,
      onTap: () {
        Navigator.of(c).pop();
        pick();
      },
    );
    return SheetBody(
      title: app.calm.pickLevel,
      children: [
        CalmList([
          if (widget.bctOnly) ...[
            row('BCT A', _bctBook == 'a', () => _pickBct('a')),
            row('BCT B', _bctBook == 'b', () => _pickBct('b')),
          ] else
            for (var lv = 1; lv <= 6; lv++) row('HSK $lv', _hskLv == lv, () => _pickHskLv(lv)),
        ]),
      ],
    );
  });

  @override
  Widget build(BuildContext context) {
    final c = SpeakingCopy(app.lang);
    final p = Th.pal(context);
    if (_done) return _end(c);
    if (_loading || _round.isEmpty) {
      return CalmPage(
        title: _title,
        onBack: _back,
        children: [
          const SizedBox(height: 60),
          if (_loading)
            const Center(child: CircularProgressIndicator.adaptive())
          else
            Text(c.shadowEmpty, textAlign: TextAlign.center, style: F.s(16, c: p.soft)),
        ],
      );
    }
    return LiveFrame(
      head: LiveHead(
        marks: [for (var k = 0; k < _round.length; k++) _scores[k] == null ? null : _scores[k]! >= _pass],
        i: _idx,
        title: _title,
        onClose: _back,
        trailing: RoundBtn(icon: I.sliders, onTap: _pickLevel, label: '${app.calm.pickLevel}: ${_round[_idx].badge}'),
      ),
      child: _run(c, _round[_idx]),
    );
  }

  /// one sentence at a time, large; the microphone at the thumb (the same pieces as 仿 Tiru)
  Widget _run(SpeakingCopy c, _ShadowItem item) {
    final t = app.t;
    final best = _scores[_idx];
    final passed = best != null && best >= _pass;
    final showTr = _autoShowTr || _peekTr || best != null;
    final low = lowRoom(context);
    final line = SpringIn(
      key: ValueKey('sh$_idx${item.zh}'),
      child: SayLine(
        ask: '${item.badge} · ${t.hkRepeatHow}',
        zh: item.zh,
        py: _showPinyin ? item.py : null,
        tr: showTr ? item.tr : null,
        ok: passed ? null : _ok,
        reveal: showTr || item.tr.isEmpty ? null : QuietLink(c.peekTr, left: true, onTap: () => setState(() => _peekTr = true)),
      ),
    );
    final act = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (passed)
          LMain(label: _idx + 1 >= _round.length ? c.finish : t.next, onTap: _next)
        else ...[
          MicBar(
            mic: TiruMic(
              key: ValueKey('shm$_idx${item.zh}'),
              target: item.zh,
              big: true,
              onScore: _onSpoken,
              onTrouble: () => setState(() => _noMic = true),
            ),
            onHear: app.canSay(item.zh) ? () => speak(item.zh) : null,
          ),
          if (_noMic) MicNote(t.lsMicTrouble),
          QuietLink(best == null ? c.shadowSkip : t.next, onTap: _next),
        ],
      ],
    );
    return LayoutBuilder(
      builder: (context, box) => SpeakBody(
        top: (side) => SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(side, 0, side, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: low ? 8 : ((box.maxHeight - 620) * .3).clamp(8.0, 72.0)),
              line,
              if (best != null) SayScore(score: best, passed: passed, again: sayAgain(item.zh, _ok, _tone), zh: item.zh),
            ],
          ),
        ),
        act: act,
      ),
    );
  }

  Widget _end(SpeakingCopy c) {
    final weak = [for (final e in _scores.entries) if (e.value < _pass) _round[e.key]];
    return CalmPage(
      title: _title,
      onBack: _back,
      bottom: BottomAct(label: c.shadowAgain, onTap: _buildRound, link: app.t.back, onLink: _back),
      children: [
        SkySay(
          _scores.isEmpty ? c.shadowDone : '${c.shadowAvg} $_avgScore',
          sub: _scores.isEmpty ? null : app.mapc.shadowSaid(_scores.length, _round.length),
        ),
        if (weak.isNotEmpty) ...[
          CalmH(app.mapc.shadowWeak),
          CalmList([
            for (final x in weak)
              CalmRow(
                title: x.zh,
                hanTitle: true,
                sub: x.tr,
                trailing: app.canSay(x.zh) ? Icon2(I.speaker, size: 18, color: Th.of(context).acc) : null,
                onTap: app.canSay(x.zh) ? () => speak(x.zh) : null,
              ),
          ]),
        ],
      ],
    );
  }
}
