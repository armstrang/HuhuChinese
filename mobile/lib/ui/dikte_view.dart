/// Dikte / Dictation inside Sharp Ear (app/dikte.dart): hear a line of a chapter dialogue (the recorded voice when the
/// voice pack has it, else the phone's), then type its pinyin or put its hanzi pieces in order; each syllable or piece
/// is marked, the line's translation follows.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/daily_talk.dart';
import '../app/dikte.dart';
import '../app/haptics.dart';
import '../app/syllabus.dart' show SyllabusEngine;
import '../app/voice_pack.dart';
import 'answer_room.dart';
import 'calm_kit.dart';
import 'glass.dart';
import 'icons.dart';
import 'kit.dart';
import 'live.dart';
import 'practice_kit.dart';
import 'theme.dart';
import 'keyboard.dart';
import 'widgets.dart' show Tile;
import 'word_ui.dart' show speak;
import 'turn.dart';

/// the seed of the pieces' order; a screenshot test pins it so the pieces always stand in the same order
int? dikteSeed;

/// the mode picked last (kept while the app runs, not stored)
DkMode _lastMode = DkMode.pinyin;

class DikteView extends StatefulWidget {
  final int upTo;
  final ValueChanged<PracticeHead> onHead;
  const DikteView({super.key, required this.upTo, required this.onHead});
  @override
  State<DikteView> createState() => _DikteState();
}

class _DikteState extends State<DikteView> {
  late final dk = Dikte(app);
  DkMode mode = _lastMode;
  bool loading = true;
  DailyBank? bank;
  List<DikteLine>? run;
  int i = 0, right = 0;
  List<bool?> _done = const [];
  final _typed = TextEditingController();
  final _focus = FocusNode();
  List<String>? _pieces, _shuffled;
  final List<int> _pick = [];
  List<SylMark>? _marks; // pinyin mode, once checked
  List<bool>? _placed; // order mode, once checked
  int _saySeq = 0;

  /// the field moves when the keyboard opens or the phone turns, and keeps the keyboard
  final _fieldKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    Future.wait([Dikte.load(app.bundle), app.ensureDailyTalk()]).then((r) {
      if (!mounted) return;
      setState(() {
        loading = false;
        bank = r[1] as DailyBank?;
      });
      _head();
    }, onError: (_) {
      if (!mounted) return;
      setState(() => loading = false);
      _head();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _head();
    });
  }

  @override
  void dispose() {
    _saySeq++;
    _typed.dispose();
    _focus.dispose();
    app.stopSpeaking();
    unawaited(VoicePack.instance.stop());
    super.dispose();
  }

  void _head() => widget.onHead(
    run != null && i < run!.length
        ? PracticeHead(null, _leave, marks: _done, i: i)
        : PracticeHead(
            app.t.dkSub,
            run == null ? null : _leave,
            ended: run != null,
            hero: run == null ? null : ScoreHero(value: right, max: run!.length, verdict: app.dna.outOf(run!.length)),
            start: run == null ? app.t.dkGo(dkRoundN) : app.t.earAgain,
            onStart: !loading && app.canSpeak() && !_none ? _start : null,
          ),
  );

  bool get _none => Dikte.failed || dk.candidates(widget.upTo, mode).isEmpty;

  void _leave() {
    _saySeq++;
    app.stopSpeaking();
    setState(() => run = null);
    _head();
  }

  void _start() {
    final r = dk.round(widget.upTo, mode);
    if (r.isEmpty) return;
    setState(() {
      run = r;
      i = 0;
      right = 0;
      _done = List.filled(r.length, null);
    });
    _prepare();
    _head();
  }

  void _prepare() {
    _typed.clear();
    _pick.clear();
    _marks = null;
    _placed = null;
    final line = run![i];
    _pieces = mode == DkMode.order ? line.pieces(app.lm) : null;
    _shuffled = _pieces == null ? null : ([..._pieces!]..shuffle(dikteSeed == null ? null : math.Random(dikteSeed)));
    // a shuffle that left the order as it was asks nothing
    if (_shuffled != null && _pieces!.length > 1 && _shuffled!.join() == _pieces!.join()) {
      _shuffled = [..._pieces!.skip(1), _pieces!.first];
    }
    unawaited(_say());
  }

  /// the dialogue's recording for a whole line, the part's own for one sentence of it
  Future<void> _say({bool slow = false}) async {
    final seq = ++_saySeq;
    final r = run;
    if (r == null || i >= r.length) return;
    final line = r[i];
    app.stopSpeaking();
    final v = line.said;
    if (v != null && await v.play(slow: slow)) return;
    if (!mounted || seq != _saySeq) return;
    await speak(line.zh, slow: slow, id: 'dk$i');
  }

  void _check() {
    final r = run;
    if (_checked || r == null || i >= r.length) return;
    final line = r[i];
    if (mode == DkMode.pinyin) {
      if (_typed.text.trim().isEmpty) return;
      _focus.unfocus();
      final m = dk.answerPinyin(line, _typed.text, widget.upTo);
      final ok = m.every((x) => x == SylMark.right);
      ok ? Hx.ok() : Hx.no();
      setState(() {
        _marks = m;
        _done = [..._done]..[i] = ok;
        if (ok) right++;
      });
    } else {
      final sh = _shuffled;
      final ps = _pieces;
      if (sh == null || ps == null) return;
      final picked = [for (final k in _pick) if (k >= 0 && k < sh.length) sh[k]];
      final pl = dk.answerOrder(line, ps, picked, widget.upTo);
      final ok = pl.every((x) => x);
      ok ? Hx.ok() : Hx.no();
      setState(() {
        _placed = pl;
        _done = [..._done]..[i] = ok;
        if (ok) right++;
      });
    }
    _head();
  }

  void _next() {
    final r = run;
    if (!_checked || r == null || i >= r.length) return;
    _saySeq++;
    app.stopSpeaking();
    setState(() => i++);
    _head();
    if (i >= r.length) {
      Hx.win();
      return;
    }
    _prepare();
  }

  bool get _checked => _marks != null || _placed != null;

  @override
  Widget build(BuildContext context) {
    final String key;
    final Widget body;
    if (loading) {
      key = 'load';
      body = const PracticeSkeleton();
    } else if (run == null) {
      key = 'intro';
      body = _intro(context);
    } else if (i >= run!.length) {
      key = 'end';
      body = _end(context);
    } else {
      key = 'q$i';
      body = _q(context, run![i]);
    }
    final live = run != null && i < run!.length && !loading;
    return PageTurn(key: ValueKey(live), id: key, at: i, child: body);
  }

  Widget _intro(BuildContext context) {
    final t = app.t;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegPill(
          wide: true,
          height: 48,
          items: [t.dkModePy, t.dkModeHz],
          selected: mode.index,
          onSelect: (k) {
            setState(() => mode = _lastMode = DkMode.values[k]);
            _head();
          },
        ),
        const SizedBox(height: 14),
        if (!app.canSpeak())
          QuietLine(t.earNoTts)
        else if (_none)
          QuietLine(t.dkNone)
        else
          QuietLine(mode == DkMode.pinyin ? t.dkHowPy : t.dkHowHz),
      ],
    );
  }

  String _from(DikteLine line) {
    for (final ch in SyllabusEngine.chaptersFor(app, line.level)) {
      if (ch.talks.contains(line.talkId)) return app.t.dkFrom(ch.title[app.lang] ?? ch.title['en'] ?? ch.zhTag);
    }
    return '';
  }

  Widget _q(BuildContext context, DikteLine line) {
    final p = Th.of(context).p;
    final t = app.t;
    final from = _from(line);
    if (mode == DkMode.pinyin && !_checked && KeyboardRoom.tight(context)) {
      // typing with little room: the recording stays beside the field, "check" under it (the keyboard's Done checks too)
      return TypeTight(
        prompt: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            PlayDisc(onTap: _say),
            const SizedBox(width: 8),
            IntrinsicWidth(child: QuietLink(t.dkSlow, onTap: () => _say(slow: true))),
          ],
        ),
        field: _field(context),
        rest: [const SizedBox(height: 6), _checkBtn()],
      );
    }
    return LiveFit(
      near: true,
      rows: mode == DkMode.pinyin ? 0 : 2,
      keep: mode != DkMode.pinyin,
      prompt: Column(
        children: [
          PlayDisc(onTap: _say),
          QuietLink(t.dkSlow, onTap: () => _say(slow: true)),
          Text(
            mode == DkMode.pinyin ? t.dkQPy : t.dkQHz,
            textAlign: TextAlign.center,
            style: F.s(20, w: FontWeight.w800, c: p.fg, h: 1.25),
          ),
          if (from.isNotEmpty) Text(from, textAlign: TextAlign.center, style: F.s(14, c: p.soft)),
        ],
      ),
      answers: [if (mode == DkMode.pinyin) _typeArea(context) else Builder(builder: _orderArea)],
      foot: _checked
          ? LiveSheet(lines: [_feedback(context, line)], button: GoBtn(label: t.earNext, wide: true, onTap: _next))
          : null,
    );
  }

  Widget _typeArea(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _field(context),
      if (!_checked) ...[const SizedBox(height: 14), _checkBtn()],
    ],
  );

  Widget _checkBtn() => GoBtn(label: app.t.dkCheck, wide: true, icon: I.check, onTap: _typed.text.trim().isEmpty ? null : _check);

  Widget _field(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    return Tile(
      key: _fieldKey,
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: TextField(
        controller: _typed,
        focusNode: _focus,
        scrollPadding: KeyboardRoom.tight(context) ? TypeTight.pad : fieldScrollPadding,
        enabled: !_checked,
        autocorrect: false,
        enableSuggestions: false,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _check(),
        onChanged: (_) => setState(() {}),
        style: F.s(18, w: FontWeight.w600, c: p.fg),
        cursorColor: th.acc,
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: app.t.dkHint,
          hintStyle: F.s(18, c: p.soft),
        ),
      ),
    );
  }

  Widget _orderArea(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final parts = _shuffled ?? const <String>[];
    final big = roomy(context);
    final hz = F.s(big ? 25 : 19, w: FontWeight.w800, family: F.zh, c: p.fg);
    Widget piece(String s, VoidCallback? onTap, {bool placed = false, bool? ok}) => Press(
      onTap: onTap,
      scale: .94,
      label: s,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: big ? 16 : 13, vertical: big ? 13 : 9),
        decoration: BoxDecoration(
          color: ok == null ? p.surface : Color.alphaBlend((ok ? p.good : p.bad).withValues(alpha: .16), p.surface),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: ok == null ? p.line : (ok ? p.good : p.bad), width: ok == null ? 1 : 2),
        ),
        child: Text(s, style: placed && ok == null ? hz.copyWith(color: th.acc) : hz, locale: const Locale('zh', 'CN')),
      ),
    );
    final full = _pick.length == parts.length && parts.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          constraints: BoxConstraints(minHeight: big ? 132 : 58),
          padding: EdgeInsets.symmetric(horizontal: big ? 14 : 4, vertical: big ? 14 : 8),
          alignment: big ? Alignment.centerLeft : null,
          decoration: big
              ? BoxDecoration(color: p.cardC, borderRadius: BorderRadius.circular(24), border: Border.all(color: p.line))
              : BoxDecoration(border: Border(bottom: BorderSide(color: p.line, width: 1.5))),
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final (at, k) in _pick.indexed)
                piece(
                  parts[k],
                  _checked ? null : () => setState(() => _pick.remove(k)),
                  placed: true,
                  ok: _placed == null ? null : _placed![at],
                ),
            ],
          ),
        ),
        SizedBox(height: big ? 20 : 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            for (var k = 0; k < parts.length; k++)
              if (!_pick.contains(k)) piece(parts[k], _checked ? null : () => setState(() => _pick.add(k))),
          ],
        ),
        if (!_checked) ...[
          SizedBox(height: big ? 24 : 16),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: Tonal(label: t.orderClear, wide: true, onTap: _pick.isEmpty ? null : () => setState(_pick.clear)),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 3,
                child: GoBtn(label: t.dkCheck, wide: true, onTap: full ? _check : null),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _feedback(BuildContext context, DikteLine line) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final marks = _marks;
    final hz = line.hanzi;
    final int got, all;
    if (marks != null) {
      got = marks.where((m) => m == SylMark.right).length;
      all = marks.length;
    } else {
      got = _placed!.where((x) => x).length;
      all = _placed!.length;
    }
    final ok = got == all;
    Color ink(int k) => marks == null
        ? p.fg
        : switch (marks[k]) {
            SylMark.right => p.good,
            SylMark.tone => p.fg,
            SylMark.wrong => p.bad,
          };
    Color? bar(int k) => marks == null
        ? null
        : switch (marks[k]) {
            SylMark.right => p.good,
            SylMark.tone => p.gold,
            SylMark.wrong => p.bad,
          };
    final tr = line.part ? '' : dikteTr(_scenario(line.talkId), line.turn, app.lang);
    return Semantics(
      liveRegion: true,
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            marks != null ? t.dkSylN(got, all) : t.dkPieceN(got, all),
            style: F.s(15, w: FontWeight.w800, c: ok ? p.good : p.bad),
          ),
          const SizedBox(height: 10),
          // the line: each hanzi under its syllable, marked
          Wrap(
            spacing: 2,
            runSpacing: 8,
            children: [
              for (var k = 0; k < hz.length; k++)
                Container(
                  constraints: const BoxConstraints(minWidth: 34),
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(line.syl[k], style: F.s(13, w: FontWeight.w700, c: ink(k))),
                      Text(hz[k], style: F.s(24, family: F.hz, w: FontWeight.w600, c: p.fg, h: 1.25)),
                      if (bar(k) != null)
                        Container(
                          width: 22,
                          height: 3,
                          decoration: BoxDecoration(color: bar(k), borderRadius: BorderRadius.circular(2)),
                        ),
                    ],
                  ),
                ),
            ],
          ),
          if (marks != null && !ok) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 14,
              runSpacing: 4,
              children: [
                MarkKey(p.good, t.dkKRight),
                MarkKey(p.gold, t.dkKTone),
                MarkKey(p.bad, t.dkKWrong),
              ],
            ),
          ],
          if (tr.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(tr, style: F.s(14, c: p.soft, h: 1.4)),
          ],
        ],
      ),
    );
  }

  DailyScenario? _scenario(String id) {
    for (final s in bank?.all ?? const <DailyScenario>[]) {
      if (s.id == id) return s;
    }
    return null;
  }

  Widget _end(BuildContext context) {
    final t = app.t, d = app.dna;
    final n = run!.length;
    final ch = _done.indexed.where((x) => x.$2 == false).map((x) => run![x.$1]).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LaoshiAdvice(
          head: ch.isEmpty ? d.headAll : t.dkDone(right, n),
          items: [
            // the lines missed, to hear again slowly
            for (final x in ch.take(3))
              (
                han: '听',
                title: x.zh,
                sub: '${t.earPlay}, ${t.dkSlow.toLowerCase()}',
                onTap: () => speak(x.zh, slow: true, id: 'dkend'),
              ),
          ],
        ),
      ],
    );
  }
}
