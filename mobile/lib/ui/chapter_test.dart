/// The page of the test that skips a chapter or a BCT module (app/chapter_test.dart): it opens like every exam, asks
/// ten questions near the thumb, and its result names what was missed and what to do about it.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/chapter_test.dart';
import '../app/haptics.dart' show Hx;
import 'calm_kit.dart';
import 'glass.dart';
import 'kit.dart' show Hit48;
import 'live.dart';
import 'run_view.dart' show OptBtn;
import 'py_scope.dart';
import 'sky.dart' show PaintedSky;
import 'theme.dart';
import 'turn.dart';
import 'stage.dart' show ZoomSwap;

/// screenshots and tests: the same questions every time
@visibleForTesting
math.Random? skipSeed;

/// opens the test; [passed] runs once when it was passed, [learn] opens the chapter's own lesson (null: the chapter is
/// still locked)
void openSkipTest(BuildContext context, SkipTest test, {required VoidCallback passed, VoidCallback? learn}) {
  // no questions (a bank that is not loaded): say so, never a free pass
  if (test.build(app, random: skipSeed).isEmpty) {
    app.toast(app.mapc.noTest);
    return;
  }
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      settings: const RouteSettings(name: 'syllabus_testout'),
      builder: (_) => SkipTestPage(test: test, passed: passed, learn: learn),
    ),
  );
}

class SkipTestPage extends StatefulWidget {
  final SkipTest test;
  final VoidCallback passed;
  final VoidCallback? learn;
  const SkipTestPage({super.key, required this.test, required this.passed, this.learn});
  @override
  State<SkipTestPage> createState() => SkipTestPageState();
}

class SkipTestPageState extends State<SkipTestPage> {
  late List<SkipQuestion> qs = widget.test.build(app, random: skipSeed);
  int at = -1; // -1 the opening, then the question, qs.length the result
  int? pick; // the choice just taken; the next question waits a moment, so a double tap answers one question
  final List<int> picks = [];
  Timer? _t;

  int get need => SkipTest.need(qs.length);
  int get right => [for (var i = 0; i < picks.length; i++) if (picks[i] == qs[i].answer) i].length;
  List<SkipQuestion> get missed => [for (var i = 0; i < picks.length; i++) if (picks[i] != qs[i].answer) qs[i]];

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  void _start() => setState(() {
    picks.clear();
    pick = null;
    at = 0;
  });

  void _again() {
    final next = widget.test.build(app, random: skipSeed);
    if (next.isEmpty) return app.toast(app.mapc.noTest);
    qs = next;
    _start();
  }

  void _answer(int i) {
    if (pick != null || at < 0 || at >= qs.length) return;
    setState(() => pick = i);
    _t = Timer(const Duration(milliseconds: 260), () {
      if (!mounted) return;
      picks.add(i);
      setState(() {
        pick = null;
        at++;
      });
      if (at < qs.length) return;
      if (right >= need) {
        widget.test.pass(app, qs, missed);
        widget.passed();
        Hx.seal();
      }
    });
  }

  void _out(VoidCallback? then) {
    Navigator.of(context).pop();
    then?.call();
  }

  bool get _running => at >= 0 && at < qs.length;

  void _leave() => _running && picks.isNotEmpty ? askLeave(context, qs.length - picks.length, () => _out(null)) : _out(null);

  @override
  Widget build(BuildContext context) => PyScope(on: widget.test.level <= 2, child: PopScope(
    canPop: !(_running && picks.isNotEmpty),
    onPopInvokedWithResult: (did, _) {
      if (!did) _leave();
    },
    child: Scaffold(
      backgroundColor: Th.pal(context).bg,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const PaintedSky(live: false),
          ZoomSwap(name: at < 0 ? 'open' : (_running ? 'run' : 'end'), depth: at < 0 ? 0 : (_running ? 1 : 2), child: at < 0 ? _opening(context) : (_running ? _question(context) : _result(context))),
        ],
      ),
    ),
  ));

  // ---- it opens like every exam
  Widget _opening(BuildContext context) {
    final m = app.mapc, d = app.dna;
    final pat = [for (final q in qs) if (q.kind == SkipKind.gap) q].length;
    return CalmPage(
      title: m.testT,
      onBack: _leave,
      bottom: BottomAct(label: m.testGo, onTap: _start),
      children: [
        SkySay(d.qs(qs.length), over: widget.test.titleOf(app.lang), sub: m.testWhat),
        CalmList([
          CalmRow(
            han: '词',
            title: m.testWords,
            sub: qs.any((q) => q.kind == SkipKind.pinyin) ? m.testWordsD : m.testWordsD2,
            end: '${qs.length - pat}',
          ),
          if (pat > 0) CalmRow(han: '法', title: m.testPat, sub: m.testPatD, end: '$pat'),
        ]),
        const SizedBox(height: 14),
        QuietLine(m.testRule(need, qs.length)),
        QuietLine(m.testNew),
      ],
    );
  }

  // ---- one question a page
  Widget _question(BuildContext context) {
    final p = Th.pal(context);
    final m = app.mapc;
    final q = qs[at];
    final tile = q.kind == SkipKind.hanzi || q.kind == SkipKind.gap;
    final zh = const Locale('zh', 'CN');
    Widget opt(int i) {
      final s = q.options[i];
      return OptBtn(
        n: i + 1,
        tile: tile,
        selected: pick == i,
        onTap: pick == null ? () => _answer(i) : null,
        label: tile
            ? FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  children: [
                    Text(s, locale: zh, style: F.s(26, family: F.hz, w: FontWeight.w700, c: p.fg)),
                    PyLine(s),
                  ],
                ),
              )
            : Text(s, style: F.s(17, w: FontWeight.w600, c: p.fg, h: 1.3)),
      );
    }

    final near = q.kind == SkipKind.hanzi || q.kind == SkipKind.gap;
    final side = near ? CrossAxisAlignment.start : CrossAxisAlignment.center;
    final align = near ? TextAlign.start : TextAlign.center;
    return LiveFrame(
      head: LiveHead(
        // a test says nothing before its end: gold = answered
        marks: [for (var i = 0; i < qs.length; i++) i < picks.length ? true : null],
        i: at,
        title: m.testT,
        onClose: _leave,
      ),
      child: PageTurn(row: qs, id: at, at: at, child: LiveFit(
        near: near,
        rows: tile ? 2 : 4,
        tile: tile,
        extra: 48,
        prompt: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: side,
            children: [
              Text(
                switch (q.kind) {
                  SkipKind.meaning => m.askMeaning,
                  SkipKind.hanzi => m.askHanzi,
                  SkipKind.pinyin => m.askPinyin,
                  SkipKind.gap => m.askGap,
                },
                textAlign: align,
                style: F.s(16, c: p.soft),
              ),
              const SizedBox(height: 8),
              if (q.kind == SkipKind.hanzi)
                Text(q.prompt, style: F.s(25, w: FontWeight.w800, c: p.fg, h: 1.25))
              else if (q.kind == SkipKind.gap) ...[
                Text(q.prompt, locale: zh, style: F.s(25, family: F.hz, w: FontWeight.w700, c: p.fg, h: 1.45)),
                PyLine(q.prompt),
              ]
              else
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(q.prompt, locale: zh, style: F.s(64, family: F.hz, w: FontWeight.w700, c: p.fg, h: 1.2)),
                ),
              if (q.sub.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(q.sub, textAlign: align, style: F.s(17, c: p.soft, h: 1.4)),
              ],
            ],
          ),
        ),
        answers: [
          if (tile)
            for (var r = 0; r < q.options.length; r += 2) ...[
              if (r > 0) const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: opt(r)),
                  const SizedBox(width: 10),
                  Expanded(child: r + 1 < q.options.length ? opt(r + 1) : const SizedBox.shrink()),
                ],
              ),
            ]
          else
            for (var i = 0; i < q.options.length; i++) ...[if (i > 0) const SizedBox(height: 10), opt(i)],
          Center(
            child: Press(
              onTap: pick == null ? () => _answer(-1) : null,
              label: app.t.idk,
              child: Hit48(Text(app.t.idk, style: F.s(16, w: FontWeight.w800, c: Th.of(context).acc))),
            ),
          ),
        ],
      ),
    ));
  }

  // ---- what was missed, and what to do about it
  Widget _result(BuildContext context) {
    final m = app.mapc, d = app.dna;
    final ok = right >= need;
    final bad = missed;
    final words = [for (final q in bad) ?q.word];
    final bct = [for (final q in bad) ?q.bct];
    final points = [for (final q in bad) ?q.point];
    return CalmPage(
      title: m.testT,
      onBack: () => _out(null),
      bottom: ok
          ? BottomAct(label: m.toMap, onTap: () => _out(null))
          : BottomAct(
              label: widget.learn != null ? app.t.lsStart : m.toMap,
              onTap: () => _out(widget.learn),
              link: m.again,
              onLink: _again,
            ),
      children: [
        ScoreHero(
          value: right,
          max: qs.length,
          cut: need,
          cutLabel: d.passAt(need),
          verdict: ok ? d.passed : d.notYet,
          sub: d.outOf(qs.length),
          good: ok,
        ),
        if (bad.isNotEmpty) ...[
          CalmH(m.missedT),
          CalmList([
            for (final q in bad)
              CalmRow(
                title: q.py.isEmpty ? q.han : '${q.han}  ${q.py}',
                hanTitle: true,
                sub: q.py.isEmpty && widget.test.level <= 2 ? '${pyOf(q.han)}\n${q.mean}' : q.mean,
              ),
          ]),
        ],
        LaoshiAdvice(
          head: bad.isEmpty ? d.headAll : (ok ? m.passHead : (widget.learn != null ? m.failHead : m.failHeadLocked)),
          items: [
            if (words.isNotEmpty)
              (
                han: '词',
                title: m.missedWords,
                sub: m.missedWordsD,
                onTap: () => _out(() => app.startTargetedCards(words)),
              ),
            if (bct.isNotEmpty)
              (
                han: '词',
                title: m.missedWords,
                sub: m.missedWordsD,
                onTap: () => _out(() {
                  app.setStudy('bct');
                  app.setBctBook(widget.test.mod!.book);
                  app.bctPendingWords = [for (final w in bct) w.h];
                  app.go('home');
                }),
              ),
            if (points.isNotEmpty)
              (
                han: '法',
                title: m.patterns,
                sub: m.patternsD,
                onTap: () => _out(() {
                  app.gramLink = widget.test.mod != null ? 'bct' : 'hsk';
                  app.gramLevel = widget.test.mod != null ? (widget.test.mod!.book == 'b' ? 2 : 1) : widget.test.level;
                  app.gramPoint = points.first.id;
                  app.go('grammar');
                }),
              ),
          ],
        ),
      ],
    );
  }
}
