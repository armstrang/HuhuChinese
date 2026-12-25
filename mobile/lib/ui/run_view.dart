/// Cards, Quiz and today's session on screen (cards.js, quiz.js, summary.js, runner.js, mock.js): the card that turns
/// over, the question card, the end of a run, the rest break, the HSK simulation.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

import '../app/app.dart';
import '../app/paper.dart' show paperPlan, paperShape;
import '../app/haptics.dart';
import '../data/pinyin.dart';
import '../app/runner.dart';
import '../data/words.dart';
import '../engine/learn.dart';
import '../engine/model.dart';
import '../i18n/l10.dart';
import 'flight.dart' show SealFlight;
import 'focus.dart';
import 'bct_words.dart';
import 'calm_kit.dart';
import 'paper.dart' show trainKind;
import 'glass.dart';
import 'icons.dart';
import 'kit.dart';
import 'answer_room.dart';
import 'live.dart';
import 'laoshi.dart';
import 'motion.dart' show HopTarget, lerpD, calmOf, fadeThrough, throughIn, throughOut, topStack;
import 'theme.dart';
import 'tune.dart';
import 'widgets.dart';
import 'word_ui.dart';
import 'write_sheet.dart' show WriteBtn;
import 'keyboard.dart';

part 'mock_view.dart';
part 'run_view_questions.dart';
part 'run_view_summary.dart';

const partHz = {'listen': ('听力', 'tīnglì'), 'read': ('阅读', 'yuèdú'), 'write': ('书写', 'shūxiě')};

String _mmss(num s) => '${s ~/ 60}:${(s.round() % 60).toString().padLeft(2, '0')}';

/// the icon of a quiz type (pill and menu): line icons, black or white
Widget qtIcon(String q, Color c, {double size = 22}) {
  final ic = switch (q) {
    'f' => I.qWrite,
    's' => I.qTones,
    'l' => I.speaker,
    'c' => I.qGap,
    'p' => I.qKeys,
    't' => I.qTrans,
    'u' => I.mic,
    'mock' => I.qExam,
    qMix => I.qMix,
    _ => I.qBox,
  };
  final icon = Icon2(ic, size: size, color: c);
  if (q != 'm') return icon;
  return SizedBox(
    width: size,
    height: size,
    child: Stack(
      alignment: Alignment.center,
      children: [
        icon,
        Text(
          '汉',
          style: F.s(size * .5, w: FontWeight.w800, family: F.zh, c: c, h: 1),
        ),
      ],
    ),
  );
}

Map<String, (String, String, String)> qtNames() {
  final t = app.t;
  return {
    qMix: (app.mapc.mix, app.mapc.mixD, '混'),
    'm': (t.tMean, t.dMean, '汉→a'),
    'f': (t.tHz, t.dHz, 'a→汉'),
    's': (t.tTone, t.dTone, 'mā'),
    if (app.canSpeak()) 'l': (t.tListen, t.dListen, '♪→汉'),
    'c': (t.tCloze, t.dCloze, '汉＿'),
    't': (t.tTrans, t.dTrans, '句→a'),
  };
}

String tName(String q) => switch (q) {
  'm' => app.t.tMean,
  'f' => app.t.tHz,
  's' => app.t.tTone,
  'l' => app.t.tListen,
  'c' => app.t.tCloze,
  'p' => app.t.tPy,
  'u' => app.t.tSpeak,
  'ls' => app.t.qtLs,
  'lt' => app.t.qtLt,
  'lj' => app.t.qtLj,
  'wo' => app.t.qtWo,
  'wh' => app.t.qtWh,
  _ => app.t.tTrans,
};

/// how much help a sentence gap gets. The word's HSK level sets it: 1–2 the meaning and pinyin, 3–4 the meaning,
/// 5 up the sentence alone. In practice a word getting strong lets it go (pinyin from level 7, the meaning from 14).
/// Tests keep the level's help; the HSK simulation prints pinyin on HSK 1–2 papers only (the paper's level, not the
/// word's).
({bool py, bool tr}) clozeAid(Word d, String aid) {
  if (aid == 'mock') return (py: app.lm.mockL <= 2, tr: false);
  var py = d.l <= 2, tr = d.l <= 4;
  if (aid == 'practice') {
    final v = app.lvl(d);
    if (v >= 7) py = false;
    if (v >= 14) tr = false;
  }
  return (py: py, tr: tr);
}

final _pyOptAposRe = RegExp(r'^[aeoāáǎàēéěèōóǒò]', caseSensitive: false);
final _endPunctRe = RegExp(r'[。！？!?.]+$');


/// pinyin syllables written as one word (an apostrophe before a, e, o)
String pyOpt(List<String> a) {
  final b = StringBuffer();
  for (var i = 0; i < a.length; i++) {
    if (i > 0 && _pyOptAposRe.hasMatch(a[i])) b.write("'");
    b.write(a[i]);
  }
  return b.toString();
}

class RunScreen extends StatefulWidget {
  final String mode;
  const RunScreen({super.key, required this.mode});
  @override
  State<RunScreen> createState() => _RunScreenState();
}

class _RunScreenState extends State<RunScreen> {
  final _scroll = ScrollController();
  int _lastI = -1;
  String _prefetchKey = '';
  int _top = app.scrollTop;

  @override
  void dispose() {
    app.stopSpeaking();
    _scroll.dispose();
    if (app.backHook == _back) app.backHook = null;
    super.dispose();
  }

  void _prefetchUpcoming(Run r) {
    final key = '${r.hashCode}:${r.i}';
    if (_prefetchKey == key) return;
    _prefetchKey = key;
    if (r.cur == null || !app.ttsOK) return;
    final clips = <({String text, String? pinyin})>[];
    final end = math.min(r.items.length, r.i + 3);
    for (var j = r.i; j < end && clips.length < 4; j++) {
      final d = r.items[j].d;
      clips.add((text: d.h, pinyin: d.p));
      if (j == r.i && d.z.isNotEmpty) {
        clips.add((text: d.z, pinyin: null));
      }
    }
    app.prefetchSpeech(clips);
  }

  bool _back() {
    final r = app.runner.run;
    final m = r?.mock;
    if (app.screen == 'quiz' && m != null && m.started && m.r == null) {
      if (nowMs() - m.warned > 3500) {
        m.warned = nowMs();
        app.toast(app.t.mkLeave);
        return true;
      }
    }
    // a round with answers in it and questions left: ask, once
    if (r != null && m == null && !r.exam && r.brk == null && r.cur != null && r.mode == app.screen && !_leave) {
      final left = r.items.length - r.i - (r.cur!.done || r.cur!.st == 'back' ? 1 : 0);
      if (left > 0 && (r.i > 0 || r.cur!.done || r.cur!.st == 'back')) {
        askLeave(context, left, () {
          if (!mounted) return;
          _leave = true;
          backFrom(context);
        });
        return true;
      }
    }
    return false;
  }

  bool _leave = false;

  @override
  Widget build(BuildContext context) {
    if (app.screen == widget.mode) app.backHook = _back;
    if (widget.mode == 'quiz' && app.mockMode && app.mockPick.isNotEmpty) return const _MockPick();
    final R = app.runner;
    final r = R.ensure(widget.mode);
    R.prepare();
    _prefetchUpcoming(r);
    final t = app.t;
    if (r.i != _lastI || _top != app.scrollTop) {
      _lastI = r.i;
      _top = app.scrollTop;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) _scroll.jumpTo(0);
      });
    }
    final title = switch (widget.mode) {
      'card' => t.card,
      'quiz' => app.mockMode ? (app.mockBook.isNotEmpty ? t.mkBctT(app.mockBook.toUpperCase()) : t.tMock) : t.quiz,
      _ => t.session,
    };
    final it = r.cur;
    final m = r.mock;
    if (m != null && !m.started) return _MockIntro(r, title: title);
    if (m != null && it == null && r.brk == null) return _MockResult(r, title: title);
    Widget body;
    if (r.brk != null) {
      body = _BreakView(r);
    } else if (it == null) {
      body = m != null ? const SizedBox() : (r.coach != null ? const SizedBox() : _Summary(r));
    } else if (m != null && !m.shown.contains(it.part)) {
      body = _MockPart(r, it.part!);
    } else if (it.k == 'card') {
      body = CardPage(child: (room) => _CardView(r, it, key: ValueKey(it), room: room));
    } else {
      body = _QView(r, it, key: ValueKey(it));
    }
    // a run on its way: no tab bar and no title, the question on top, the answers near the thumb, Next always in sight
    if (m == null && it != null && r.brk == null && !r.exam) return _live(context, r, it, title, body);
    // the BCT practice's questions: its title and clock on top, the question and its answers fill the rest
    if (m != null && it != null && r.brk == null) {
      return Padding(
        padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top + 10),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: liveWidth(context)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [Capsule(title: title), const SizedBox(height: 12), SkyZone(child: _RunHead(r))],
                  ),
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: throughIn(context),
                    reverseDuration: throughOut(context),
                    layoutBuilder: (cur, prev) => Stack(fit: StackFit.expand, children: [...prev, ?cur]),
                    transitionBuilder: fadeThrough,
                    child: RepaintBoundary(key: ValueKey('${r.hashCode}:${r.i}:${m.shown.contains(it.part)}'), child: body),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    if (it == null && r.brk == null && r.coach != null) return LaoshiDone(r);
    final tabs = !['session'].contains(widget.mode) && !app.inExam;
    // Cards and Quiz: the count sits at the right of the pill row, only the progress line below it
    final trail = (widget.mode == 'card' || widget.mode == 'quiz') && m == null && it != null && r.brk == null;
    return Stack(
      children: [
        SingleChildScrollView(
          controller: _scroll,
          padding: EdgeInsets.fromLTRB(
            16,
            MediaQuery.paddingOf(context).top + 10,
            16,
            MediaQuery.paddingOf(context).bottom + (tabs ? 98 : 24),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // v14 · hidup: no level, unit or type pickers before a round: one line says what it is (a tap
                  // opens the Atur sheet), the count sits at its right
                  Capsule(
                    title: title,
                    sub: widget.mode == 'card' ? t.fcSub : null,
                    lead: [
                      if ((widget.mode == 'quiz' || widget.mode == 'card') && !app.mockMode)
                        ScopeChip(mode: widget.mode),
                    ],
                    pillTrail: trail ? _RunCount(r) : null,
                  ),
                  if (!trail) SizedBox(height: widget.mode == 'session' || it == null ? 12 : 4),
                  // the result card carries the count itself: no progress row above it
                  if (it != null || r.brk != null) _RunHead(r, barOnly: trail),
                  // the next card or question comes in alone (the old one leaves at once): one glass card drawn, not two
                  AnimatedSwitcher(
                    duration: throughIn(context),
                    reverseDuration: throughOut(context),
                    layoutBuilder: topStack,
                    transitionBuilder: fadeThrough,
                    child: RepaintBoundary(key: ValueKey('${r.hashCode}:${r.i}:${r.brk != null}'), child: body),
                  ),
                ],
              ),
            ),
          ),
        ),
        FloatTitle(controller: _scroll, title: title),
      ],
    );
  }

  Widget _live(BuildContext context, Run r, Item it, String title, Widget body) {
    final pad = MediaQuery.paddingOf(context);
    return Padding(
      padding: EdgeInsets.only(top: pad.top + 10),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: liveWidth(context)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _LiveHead(r, title: title),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: throughIn(context),
                  reverseDuration: throughOut(context),
                  layoutBuilder: (cur, prev) => Stack(fit: StackFit.expand, children: [...prev, ?cur]),
                  transitionBuilder: fadeThrough,
                  child: RepaintBoundary(
                    key: ValueKey('${r.hashCode}:${r.i}'),
                    child: body,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// the one row over a run on its way: leave, a segment per item, the count, and (Cards, Quiz) what the round is made of
class _LiveHead extends StatelessWidget {
  final Run r;
  final String title;
  const _LiveHead(this.r, {required this.title});
  @override
  Widget build(BuildContext context) {
    final t = app.t;
    final n = r.items.length;
    final i = math.min(r.i + 1, n);
    final pk = Th.pal(context).skyInk();
    return SkyZone(
      child: Compact(
        child: Row(
          children: [
            HopTarget(
              child: RoundBtn(icon: I.close, onTap: () => backFrom(context), label: '${t.back}, $title'),
            ),
            const SizedBox(width: 10),
            Expanded(child: _RunHead(r, bare: true)),
            const SizedBox(width: 12),
            Semantics(
              label: r.mode == 'card' ? t.cardN(i, n) : t.qN(i, n),
              excludeSemantics: true,
              child: Text('$i/$n', style: F.s(15, w: FontWeight.w800, c: pk.fg, feat: F.tab)),
            ),
            if ((r.mode == 'quiz' || r.mode == 'card') && !app.mockMode) ...[
              const SizedBox(width: 4),
              RoundBtn(
                icon: I.sliders,
                onTap: () => openTune(context, r.mode),
                label: r.mode == 'quiz' ? t.tuneT : t.tuneTc,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- the head of a run
/// the count at the right of the pill row (Cards: 3 / 20; Quiz: 3 / 12 over Right 2/2)
class _RunCount extends StatelessWidget {
  final Run r;
  const _RunCount(this.r);
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final t = app.t;
    final n = r.items.length;
    final i = math.min(r.i + 1, n);
    final top = Text(
      '$i / $n',
      style: F.s(13.5, w: FontWeight.w700, c: p.soft, feat: F.tab),
    );
    if (r.mode == 'card') return Padding(padding: const EdgeInsets.only(left: 10), child: top);
    return Padding(
      padding: const EdgeInsets.only(left: 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          top,
          Text(
            '${t.right} ${r.ok}/${r.tot}',
            style: F.s(13.5, w: FontWeight.w800, c: p.fg, feat: F.tab),
          ),
        ],
      ),
    );
  }
}

class _RunHead extends StatelessWidget {
  final Run r;
  final bool barOnly;

  /// the segments alone, inside [_LiveHead]'s row
  final bool bare;
  const _RunHead(this.r, {this.barOnly = false, this.bare = false});
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final n = r.items.length;
    final i = math.min(r.i + 1, n);
    final it = r.cur;
    final gap = bare && n > 12 ? 2.0 : 4.0;
    final showCombo = !bare && !r.exam && r.combo >= 2 && it != null && r.brk == null;
    // a thin progress line across the whole width, under the row
    Widget withBar(Widget row) => Padding(
      padding: bare ? EdgeInsets.zero : EdgeInsets.only(bottom: 14, top: barOnly ? 4 : 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!barOnly && !bare) ...[row, const SizedBox(height: 10)],
          // v14 (prototype): one segment per item, gold when right, red when wrong, filling on its own
          if (n <= 30 && r.mock == null)
            Builder(
              builder: (c) {
                // v14 · hidup: a segment fills the moment its item is answered
                bool done(int k) => k < r.i || r.items[k].done || r.items[k].st == 'back';
                bool good(int k) => r.items[k].k == 'card' || r.items[k].ok != false;
                // the run of right answers that ends at the newest one glows gold from three on
                final glow = <int>{};
                var last = -1;
                for (var k = n - 1; k >= 0; k--) {
                  if (done(k)) {
                    last = k;
                    break;
                  }
                }
                if (last >= 0) {
                  var j = last;
                  while (j >= 0 && done(j) && good(j) && r.items[j].k == 'q') {
                    j--;
                  }
                  if (last - j >= 3) {
                    for (var k = j + 1; k <= last; k++) {
                      glow.add(k);
                    }
                  }
                }
                final cur = r.cur;
                final plus = cur != null && cur.k == 'q' && cur.done && cur.ok == true && !r.exam ? r.i : -1;
                return LayoutBuilder(
                  builder: (c, bc) {
                    final w = (bc.maxWidth - gap * (n - 1)) / n;
                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Row(
                          children: [
                            for (var k = 0; k < n; k++) ...[
                              if (k > 0) SizedBox(width: gap),
                              Expanded(
                                child: _Seg(
                                  done: done(k),
                                  ok: done(k) && good(k),
                                  glow: glow.contains(k),
                                  track: p.fgA(.12),
                                  gold: p.sky.goldBar,
                                  bad: p.bad,
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (plus >= 0 && plus < n)
                          Positioned(
                            left: plus * (w + gap) + w / 2 - 20,
                            width: 40,
                            top: -6,
                            child: IgnorePointer(
                              child: _PlusOne(key: ValueKey(cur), gold: p.sky.goldBar),
                            ),
                          ),
                      ],
                    );
                  },
                );
              },
            )
          else
            TweenAnimationBuilder<double>(
              tween: Tween(end: (r.i / math.max(1, n)).clamp(0, 1).toDouble()),
              duration: motion(context, MD.step),
              curve: Curves.easeOutCubic,
              builder: (c, v, _) => ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: SizedBox(
                  height: 4,
                  child: Stack(
                    children: [
                      Positioned.fill(child: ColoredBox(color: p.fgA(.10))),
                      FractionallySizedBox(
                        widthFactor: v,
                        heightFactor: 1,
                        child: ColoredBox(color: p.sky.goldBar),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          if (showCombo)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Align(alignment: Alignment.centerRight, child: ComboPill(r.combo)),
            ),
        ],
      ),
    );
    final small = F.s(12.5, c: p.soft, feat: F.tab);
    if (r.mode == 'card') {
      return withBar(Row(children: [Text(t.cardN(i, n), style: small)]));
    }
    if (r.mode == 'session') {
      return withBar(
        Row(
          children: [
            Text(t.qN(i, n), style: small),
            const SizedBox(width: 8),
            const Spacer(),
            if (it != null && it.k == 'q')
              Flexible(
                child: Text(
                  tName(it.q!),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: F.s(13, w: FontWeight.w800, c: th.acc),
                ),
              ),
          ],
        ),
      );
    }
    final m = r.mock;
    if (m != null && m.started && it != null) {
      final k = it.part!;
      final its = m.m.items.where((x) => x.part == k).toList();
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          children: [
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  children: [
                    Text(
                      partHz[k]!.$1,
                      style: F.s(16, w: FontWeight.w900, family: F.hz, c: p.fg),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      L10.text(t.partN[k]),
                      style: F.s(14, w: FontWeight.w700, c: p.fg),
                    ),
                    const SizedBox(width: 6),
                    Text('${its.indexOf(it) + 1}/${its.length}', style: small),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            if (m.sec == k) ...[const _Clock(), const SizedBox(width: 12)],
            // (large text: the part's own count is enough)
            if (MediaQuery.textScalerOf(context).scale(1) <= 1.25) Text(t.qN(r.i + 1, n), style: small),
          ],
        ),
      );
    }
    final clockOn = r.exam && !(m != null && (!m.started || m.r != null));
    return withBar(
      Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (m != null && !clockOn)
            Text(t.qN(m.r != null ? n : 0, n), style: small)
          else if (r.exam) ...[
            const _Clock(),
            const SizedBox(width: 12),
            Text(t.qN(i, n), style: small),
          ] else ...[
            Text(t.qN(i, n), style: small),
            const Spacer(),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: '${t.right} '),
                  TextSpan(
                    text: '${r.ok}',
                    style: F.s(14, w: FontWeight.w800, c: p.fg),
                  ),
                  TextSpan(text: '/${r.tot}'),
                ],
              ),
              style: small,
            ),
          ],
        ],
      ),
    );
  }
}

/// one segment of a run's progress: fills from the left (.55 s) once its item is done
/// v14 · hidup: "+1" rising from the segment of a right answer, once
class _PlusOne extends StatelessWidget {
  final Color gold;
  const _PlusOne({super.key, required this.gold});
  @override
  Widget build(BuildContext context) {
    if (calmOf(context)) return const SizedBox.shrink();
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 750),
      curve: Curves.easeOutCubic,
      builder: (c, v, _) => Opacity(
        opacity: v < .2 ? v / .2 : ((1 - v) * 1.25).clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, -22 * v),
          child: Text(
            '+1',
            textAlign: TextAlign.center,
            style: F.s(13, w: FontWeight.w800, c: gold, feat: F.tab),
          ),
        ),
      ),
    );
  }
}

class _Seg extends StatelessWidget {
  final bool done, ok, glow;
  final Color track, gold, bad;
  const _Seg({
    required this.done,
    required this.ok,
    required this.track,
    required this.gold,
    required this.bad,
    this.glow = false,
  });
  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: motion(context, MD.step),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(3),
      boxShadow: glow ? [BoxShadow(color: gold.withValues(alpha: .75), blurRadius: 8, spreadRadius: .5)] : const [],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: SizedBox(
        height: glow ? 5 : 4,
        child: Stack(
          children: [
            Positioned.fill(child: ColoredBox(color: track)),
            Positioned.fill(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: done ? 1 : 0),
                duration: motion(context, MD.slow),
                curve: Curves.easeOutCubic,
                builder: (c, v, child) =>
                    FractionallySizedBox(alignment: Alignment.centerLeft, widthFactor: v, child: child),
                child: ColoredBox(color: ok ? (glow ? Color.lerp(gold, Colors.white, .18)! : gold) : bad),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Clock extends StatefulWidget {
  const _Clock();
  @override
  State<_Clock> createState() => _ClockState();
}

class _ClockState extends State<_Clock> {
  Timer? _t;
  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(milliseconds: 500), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = app.runner.secondsLeft();
    return Semantics(
      liveRegion: false,
      child: Text(
        _mmss(s),
        style: F.s(14, w: FontWeight.w800, c: s <= 30 ? Th.pal(context).bad : Th.pal(context).fg, feat: F.tab),
      ),
    );
  }
}

// ---------------------------------------------------------------- a card
class _CardView extends StatelessWidget {
  final Run r;
  final Item it;

  /// the page's height: the card takes what its buttons leave
  final double room;
  const _CardView(this.r, this.it, {super.key, required this.room});
  @override
  Widget build(BuildContext context) {
    final R = app.runner;
    R.cardStart(it);
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final d = it.d;
    final back = it.st == 'back';
    final checking = it.st == 'check';
    final front = _Face(
      child: Stack(
        children: [
          Positioned(
            top: 0,
            right: 0,
            left: 0,
            child: Align(
              alignment: Alignment.topRight,
              child: R.fresh(it)
                  ? Text(
                      t.newWord,
                      style: F.s(12.5, w: FontWeight.w800, c: th.acc),
                    )
                  : LevelLine(d),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  // large text on a phone lying down: one line that shrinks, never a word broken in two
                  fit: BoxFit.scaleDown,
                  child: Text(
                  d.h,
                  maxLines: 1,
                  style: F.s(
                    math.min(150, math.max(72, MediaQuery.sizeOf(context).width * (d.h.length > 2 ? .2 : .3))),
                    w: FontWeight.w500,
                    family: F.hz,
                    c: p.fg,
                    h: 1,
                  ),
                  locale: const Locale('zh', 'CN'),
                  textScaler: TextScaler.linear(th.fsd),
                  ),
                ),
                const SizedBox(height: 10),
                Spk(
                  d.h,
                  size: 46,
                  onSpoken: () {
                    if (it.st == 'front') it.heard = true;
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
    final backFace = _Face(
      scroll: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // no word picture here: only some words have one (Josh, 23 Dec 2026); a chapter's words are seen in its story
          WordHead(d, hz: 56, py: 20),
          const SizedBox(height: 8),
          WordBody(d, mean: 20),
        ],
      ),
    );
    return FillPage(
      room: room,
      top: _Deck(
        behind: !checking && r.i + 1 < r.items.length && r.items[r.i + 1].k == 'card',
        child: CardSwipe(
          enabled: it.st == 'front',
          onLeft: () => app.runner.cardDont(it),
          onRight: () => app.runner.cardKnow(it),
          child: CardFlip(on: back, front: front, back: backFace),
        ),
      ),
      // (the card shrinks and grows as what is under it does)
      bottom: SoftSize(
        child: _cardAct(context),
      ),
    );
  }

  Widget _cardAct(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final R = app.runner;
    if (it.st == 'front') {
      final row = CardAnswers(onDont: () => R.cardDont(it), onKnow: () => R.cardKnow(it));
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            t.fcHint,
            textAlign: TextAlign.center,
            style: F.s(15, c: p.soft, h: 1.35),
          ),
          const SizedBox(height: 12),
          row,
        ],
      );
    }
    if (it.st == 'check') {
      final c = it.check!;
      final tone = it.checkQ == 'cs';
      return CardCheck(
        ask: tone ? t.chkTone : t.chkMean,
        room: room,
        opts: tone ? [for (final x in c.tones!) pyOpt(x)] : [for (final x in c.words!) app.m1(x)],
        onPick: (i) => R.cardCheck(it, i),
      );
    }
    final msg = switch (it.res) {
      'ok' => t.resOk,
      'over' => t.resOver,
      'no' => t.resNo,
      _ => t.resTrust,
    };
    final (bg, fg) = switch (it.res) {
      'ok' => (p.good.withValues(alpha: .13), p.good),
      'over' => (p.bad.withValues(alpha: .12), p.bad),
      _ => (p.fgA(.06), p.soft),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
            child: Rich(
              msg,
              style: F.s(13.5, w: FontWeight.w700, c: fg, h: 1.4),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            if (it.res == 'trust') ...[
              Expanded(child: OopsBtn(onTap: () => R.cardOops(it))),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: GoBtn(label: t.next, onTap: R.next, wide: true, icon: I.chevRight),
            ),
          ],
        ),
      ],
    );
  }
}

/// the quick check after "I know it" (HSK and BCT cards): the question in one line, its answers as large as the page allows
class CardCheck extends StatelessWidget {
  final String ask;
  final double room;
  final List<String> opts;
  final void Function(int i) onPick;
  const CardCheck({super.key, required this.ask, required this.room, required this.opts, required this.onPick});
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    return AnsRoom(
      h: ansRow(room, room - 280, opts.length),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(ask, textAlign: TextAlign.center, style: F.s(16, w: FontWeight.w800, c: th.acc)),
          const SizedBox(height: 10),
          for (final (i, s) in opts.indexed) ...[
            if (i > 0) const SizedBox(height: 10),
            OptBtn(n: i + 1, label: Text(s, style: F.s(16, w: FontWeight.w600, c: th.p.fg)), onTap: () => onPick(i)),
          ],
        ],
      ),
    );
  }
}

/// a page of cards: [child] gets the height it has, and scrolls when that is too little
class CardPage extends StatelessWidget {
  final Widget Function(double room) child;
  const CardPage({super.key, required this.child});
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (c, bc) {
      final end = MediaQuery.paddingOf(context).bottom + 20;
      return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16, 12, 16, end),
        child: child(math.max(0, bc.maxHeight - 12 - end)),
      );
    },
  );
}

class _Face extends StatelessWidget {
  final Widget child;
  final bool scroll;
  const _Face({required this.child, this.scroll = false});
  @override
  Widget build(BuildContext context) => Glass(
    solid: true,
    radius: 32,
    padding: const EdgeInsets.all(22),
    // the back: centred in the card when it is short, scrolling when it is long (no empty half below the words)
    child: scroll
        ? LayoutBuilder(
            builder: (c, bc) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: bc.maxHeight),
                child: Align(alignment: Alignment.centerLeft, child: child),
              ),
            ),
          )
        : child,
  );
}

/// the card follows the finger sideways and tilts a little: let go far or fast to the right = I know it, to the left
/// = don't know (a tint and a word show which); otherwise it springs back
class CardSwipe extends StatefulWidget {
  final Widget child;
  final VoidCallback onLeft, onRight;
  final bool enabled;
  const CardSwipe({super.key, required this.child, required this.onLeft, required this.onRight, this.enabled = true});
  @override
  State<CardSwipe> createState() => _CardSwipeState();
}

class _CardSwipeState extends State<CardSwipe> with SingleTickerProviderStateMixin {
  late final AnimationController _a = AnimationController.unbounded(vsync: this);
  bool _gone = false, _buzzed = false;

  @override
  void didUpdateWidget(CardSwipe oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enabled && !oldWidget.enabled) {
      _gone = false;
      _buzzed = false;
      _a.value = 0;
    } else if (!widget.enabled && oldWidget.enabled && _a.value != 0) {
      _a.value = 0;
    }
  }

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  void _end(double v, double w) {
    if (_gone || !widget.enabled) return;
    final x = _a.value;
    final go = x.abs() > w * .26 || (v.abs() > 650 && (v.sign == x.sign || x.abs() < 12));
    final still = calmOf(context);
    if (!go) {
      if (still) {
        _a.value = 0;
      } else {
        _a.animateWith(SpringSimulation(const SpringDescription(mass: 1, stiffness: 380, damping: 26), x, 0, v));
      }
      return;
    }
    _gone = true;
    Hx.snap();
    final right = x != 0 ? x > 0 : v > 0;
    if (still) {
      _a.value = 0;
      right ? widget.onRight() : widget.onLeft();
      return;
    }
    _a.animateTo(right ? w * 1.25 : -w * 1.25, duration: const Duration(milliseconds: 190), curve: Curves.easeIn).then((
      _,
    ) {
      if (!mounted) return;
      _a.value = 0;
      _gone = false;
      right ? widget.onRight() : widget.onLeft();
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = Th.themePal(context);
    final t = app.t;
    return LayoutBuilder(
      builder: (c, bc) {
        final w = math.max(1.0, bc.maxWidth);
        return GestureDetector(
          onHorizontalDragUpdate: (!widget.enabled || _gone) ? null : (d) => _a.value += d.delta.dx,
          onHorizontalDragEnd: (!widget.enabled || _gone) ? null : (d) => _end(d.velocity.pixelsPerSecond.dx, w),
          onHorizontalDragCancel: (!widget.enabled || _gone) ? null : () => _end(0, w),
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: _a,
              child: widget.child,
              builder: (c, card) {
                final x = _a.value;
                final k = (x.abs() / (w * .26)).clamp(0.0, 1.0);
                final right = x > 0;
                if (k >= 1 && !_buzzed) {
                  _buzzed = true;
                  Hx.tick();
                } else if (k < 1) {
                  _buzzed = false;
                }
                return Transform(
                  alignment: Alignment.bottomCenter,
                  transform: Matrix4.identity()
                    ..translateByDouble(x, -7.0 * k, 0, 1)
                    ..rotateZ(x / w * .12),
                  child: Stack(
                    children: [
                      Positioned.fill(child: card!),
                      if (k > 0)
                        Positioned(
                          top: 22,
                          left: right ? 22 : null,
                          right: right ? null : 22,
                          child: IgnorePointer(
                            child: Opacity(
                              opacity: k,
                              child: Transform.rotate(
                                angle: right ? -.14 : .14,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: right ? p.sky.okBg : p.sky.badBg,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    right ? t.fcTagKnow : t.fcTagDont,
                                    style: F.s(14, w: FontWeight.w700, c: right ? p.good : p.bad),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

/// the next card waiting under the top one (a little lower, a little smaller), as a deck
class _Deck extends StatelessWidget {
  final Widget child;
  final bool behind;
  const _Deck({required this.child, required this.behind});
  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      if (behind)
        Positioned.fill(
          child: IgnorePointer(
            child: Transform.translate(
              offset: const Offset(0, 10),
              child: Transform.scale(
                scale: .955,
                alignment: Alignment.bottomCenter,
                child: const Glass(solid: true, radius: 32, child: SizedBox.expand()),
              ),
            ),
          ),
        ),
      Positioned.fill(child: child),
    ],
  );
}

/// the card turns over (a crisp 3D turn around the vertical axis with subtle depth lift and parchment flip cue)
class CardFlip extends StatefulWidget {
  final bool on;
  final Widget front, back;
  const CardFlip({super.key, required this.on, required this.front, required this.back});
  @override
  State<CardFlip> createState() => _CardFlipState();
}

class _CardFlipState extends State<CardFlip> {
  @override
  void didUpdateWidget(CardFlip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.on != oldWidget.on) {
      app.playSfx('flip');
    }
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: widget.on ? 1 : 0),
        duration: motion(context, MD.step),
        curve: Curves.easeOutCubic,
        builder: (c, v, _) {
          final showBack = v > .5;
          final a = v * math.pi;
          final lift = 1.0 + 0.03 * math.sin(a);
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 1 / 1400)
              ..scaleByDouble(lift, lift, 1.0, 1.0)
              ..rotateY(a),
            child: showBack
                ? Transform(alignment: Alignment.center, transform: Matrix4.rotationY(math.pi), child: widget.back)
                : widget.front,
          );
        },
      ),
    );
  }
}

/// "don't know" and "I know it" under a card: the same two colours in HSK and BCT
class CardAnswers extends StatelessWidget {
  final VoidCallback onDont, onKnow;
  const CardAnswers({super.key, required this.onDont, required this.onKnow});
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    return Row(
      children: [
        Expanded(child: _BigBtn(app.t.fcDont, color: Color.lerp(p.sky.badBg, p.surface, .12)!, fg: p.bad, onTap: onDont)),
        const SizedBox(width: 10),
        Expanded(child: _BigBtn(app.t.fcKnow, color: p.sky.okBg, fg: p.good, onTap: onKnow)),
      ],
    );
  }
}

/// "I was wrong", beside Next
class OopsBtn extends StatelessWidget {
  final VoidCallback onTap;
  const OopsBtn({super.key, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    return _BigBtn(app.t.oops, color: p.sky.badBg, fg: p.bad, onTap: onTap);
  }
}

class _BigBtn extends StatelessWidget {
  final String label;
  final Color color, fg;
  final VoidCallback onTap;
  const _BigBtn(this.label, {required this.color, required this.fg, required this.onTap});
  // v14 (prototype .cb): a soft pill of its colour, 54 tall, the word in the colour's ink
  @override
  Widget build(BuildContext context) => Press(
    onTap: onTap,
    scale: .96,
    ripple: 999,
    rippleColor: fg,
    label: label,
    child: Container(
      height: 54,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(999)),
      alignment: Alignment.center,
      child: Text(
        label,
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: F.s(15.5, w: FontWeight.w600, c: fg),
      ),
    ),
  );
}

/// an answer option (v14, prototype): a paper row (or a tile of the 2×2 grid). Judged: the right one turns green with a
/// ring of light growing out of it and a 对 seal stamped on it when it was the learner's pick; the wrong pick turns
/// red, shakes and gets a 错 seal; the rest step back ([dim]).
class OptBtn extends StatefulWidget {
  final int n;
  final Widget label;
  final VoidCallback? onTap;
  final bool? state; // true right, false the wrong pick, null neutral
  final bool selected;
  final bool tile; // a square-ish tile of the 2×2 grid (hanzi, tones)
  final bool picked; // the learner's own pick (a light tap of the phone when it was right)
  final bool dim; // answered, and this one neither the pick nor the answer
  const OptBtn({
    super.key,
    required this.n,
    required this.label,
    this.onTap,
    this.state,
    this.selected = false,
    this.tile = false,
    this.picked = false,
    this.dim = false,
  });
  @override
  State<OptBtn> createState() => _OptBtnState();
}

class _OptBtnState extends State<OptBtn> with SingleTickerProviderStateMixin {
  late final AnimationController _a = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  @override
  void initState() {
    super.initState();
    if (widget.state != null) _a.value = 1; // already judged: the mark stands
  }

  @override
  void didUpdateWidget(OptBtn o) {
    super.didUpdateWidget(o);
    if (o.state != null || widget.state == null) return;
    if (!widget.picked || calmOf(context)) {
      _a.value = 1;
    } else {
      _a.forward(from: 0);
    }
    if (widget.picked) {
      if (widget.state == true) {
        // the third right answer in a row: a little spin instead of the click (where the bar turns gold)
        final rc = app.runner.run?.recent ?? const <bool>[];
        final n = rc.length;
        final third = n >= 3 && rc[n - 1] && rc[n - 2] && rc[n - 3] && (n == 3 || !rc[n - 4]);
        (third ? Hx.streak : Hx.ok).play();
      } else {
        Hx.no();
      }
    }
  }

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final th = Th.themeOf(context);
    final p = th.p;
    final s = p.sky;
    final state = widget.state;
    final Color? fill = state == true ? s.okBg : (state == false ? s.badBg : (widget.selected ? s.pc : null));
    final Color? border = state == true ? p.good : (state == false ? p.bad : null);
    final r = widget.tile ? 22.0 : 18.0;
    final stamp = state == null || !widget.picked ? null : _Stamp(ok: state, t: _a, size: widget.tile ? 32 : 40);
    final inkC = state == true ? p.good : (state == false ? p.bad : null);
    final label = inkC == null
        ? widget.label
        : DefaultTextStyle.merge(
            style: TextStyle(color: inkC, fontWeight: FontWeight.w600),
            child: widget.label,
          );
    final Widget content = widget.tile
        ? SizedBox(
            height: math.max(84, (AnsRoom.of(context) ?? 0) - 20),
            child: Center(child: AnsText(tile: true, child: label)),
          )
        : ConstrainedBox(
            constraints: BoxConstraints(minHeight: math.max(30, (AnsRoom.of(context) ?? 0) - 34)),
            child: Row(
              children: [
                Expanded(child: AnsText(child: label)),
                if (stamp != null) const SizedBox(width: 44),
              ],
            ),
          );
    final body = Stack(
      clipBehavior: Clip.none,
      children: [
        // the ring of light round a right pick, growing out and fading (.9 s)
        if (state == true && widget.picked)
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _a,
                builder: (c, _) {
                  final t = _a.value;
                  if (t <= 0 || t >= 1) return const SizedBox.shrink();
                  final e = Curves.easeOutCubic.transform(t);
                  return Transform.scale(
                    scale: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(r + 16 * e),
                        boxShadow: [
                          BoxShadow(
                            color: p.good.withValues(alpha: .5 * (1 - e)),
                            spreadRadius: 16 * e,
                            blurRadius: 0,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        Glass(
          solid: true,
          radius: r,
          color: fill,
          padding: widget.tile ? const EdgeInsets.all(10) : EdgeInsets.symmetric(horizontal: 18, vertical: (AnsRoom.of(context) ?? 64) < 64 ? 11 : 17),
          shadow: state == true && widget.picked
              ? sh([
                  BoxShadow(
                    color: p.good.withValues(alpha: .35),
                    offset: const Offset(0, 16),
                    blurRadius: 30,
                    spreadRadius: -14,
                  ),
                ])
              : null,
          child: content,
        ),
        if (border != null)
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(r),
                  border: Border.all(color: border, width: 1.5, strokeAlign: BorderSide.strokeAlignInside),
                ),
              ),
            ),
          ),
        if (stamp != null)
          Positioned(
            right: widget.tile ? 8 : 10,
            top: widget.tile ? 8 : 0,
            bottom: widget.tile ? null : 0,
            child: Center(child: stamp),
          ),
      ],
    );
    final judgedHint = state == null ? null : (state ? app.t.ok : app.t.ng);
    return Semantics(
      liveRegion: widget.picked && state != null,
      hint: judgedHint,
      child: Press(
        onTap: widget.onTap,
        scale: .97,
        selected: widget.selected,
        child: RepaintBoundary(
          child: AnimatedOpacity(
            duration: motion(context, MD.step),
            opacity: widget.dim ? .45 : 1,
            child: AnimatedBuilder(
              animation: _a,
              child: body,
              builder: (c, child) {
                final t = (_a.value / .45).clamp(0.0, 1.0);
                // the wrong pick shakes (.4 s). Audit 14 Dec (C4): always wrapped, so the option is not rebuilt as
                // the shake starts and ends
                final shake = widget.state == false && widget.picked && t > 0 && t < 1;
                return Transform.translate(
                  offset: Offset(shake ? 7 * math.sin(t * math.pi * 3) * (1 - t) : 0, 0),
                  child: child,
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// the seal stamped on a judged pick: 对 (green) or 错 (red), pressed down from big and turned, settling askew
class _Stamp extends StatelessWidget {
  final bool ok;
  final Animation<double> t;
  final double size;
  const _Stamp({required this.ok, required this.t, this.size = 40});
  @override
  Widget build(BuildContext context) {
    final seal = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: ok ? const Color(0xFF2F7A55) : const Color(0xFFB4321F),
        borderRadius: BorderRadius.circular(size * .2),
        border: Border.all(color: Colors.white.withValues(alpha: .4), width: 1.5),
      ),
      alignment: Alignment.center,
      child: Text(
        ok ? '对' : '错',
        textScaler: TextScaler.noScaling,
        style: F.s(size * .62, family: F.brush, c: const Color(0xFFF6F1EA), h: 1),
      ),
    );
    final stamped = AnimatedBuilder(
      animation: t,
      child: seal,
      builder: (c, child) {
        final v = (t.value / .5).clamp(0.0, 1.0);
        if (v >= 1) return Transform.rotate(angle: -.122, child: child);
        // 0 → .55: from ×2.1 at −22° down to ×.9 at −5°; then ×1 at −7°
        final double sc, an, op;
        if (v < .55) {
          final k = Curves.easeOut.transform(v / .55);
          sc = lerpD(2.1, .9, k);
          an = lerpD(-.384, -.087, k);
          op = k;
        } else {
          final k = Curves.easeOut.transform((v - .55) / .45);
          sc = lerpD(.9, 1, k);
          an = lerpD(-.087, -.122, k);
          op = 1;
        }
        return Opacity(
          opacity: op,
          child: Transform.rotate(
            angle: an,
            child: Transform.scale(scale: sc, child: child),
          ),
        );
      },
    );
    if (!app.zhAid) return stamped;
    // HSK 1–2: what the seal says, in words under it (UI/UX audit, Dec 2026)
    final p = Th.of(context).p;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        stamped,
        const SizedBox(height: 3),
        FadeTransition(
          opacity: CurvedAnimation(parent: t, curve: const Interval(.3, .6)),
          child: Text(
            ok ? app.t.zhOk : app.t.zhNg,
            maxLines: 1,
            textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
            style: F.s(11.5, w: FontWeight.w700, c: ok ? p.good : p.bad, h: 1.1),
          ),
        ),
      ],
    );
  }
}

