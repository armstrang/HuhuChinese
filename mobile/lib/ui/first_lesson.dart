/// A small lesson of Stage 0 (Josh, 26 Dec 2026): one page, one thing. A sound comes first, the learner guesses from what
/// they see, and one short line tells why. A wrong guess costs nothing: it shakes, the sound plays again, try another.
/// The pages are data in app/first_steps.dart; the rules are in docs/first-steps.md.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../app/app.dart';
import '../app/first_steps.dart';
import '../app/haptics.dart' show Hx;
import '../app/syllabus.dart';
import 'answer_room.dart' show HillsUnder;
import 'calm_kit.dart';
import 'first_art.dart';
import 'first_goal.dart';
import 'glass.dart';
import 'huhu_cub.dart';
import 'icons.dart';
import 'kit.dart' show GoBtn, GoodSeal, Hit48, Paper;
import 'lesson/motion_fx.dart';
import 'live.dart' show LiveHead, askStop, lowRoom;
import 'motion.dart';
import 'run_view.dart' show OptBtn;
import 'shell.dart' show ToastHost;
import 'sky.dart' show PaintedSky;
import 'theme.dart';
import 'tone_line.dart';
import 'turn.dart';
import 'widgets.dart' show OneWord;

/// opens lesson [index]; [onHsk1] runs when the last one is finished and HSK 1 begins
void openStage0Lesson(BuildContext context, int index, {VoidCallback? onHsk1}) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      settings: const RouteSettings(name: 'syllabus_stage0'),
      builder: (_) => FirstLessonPage(index: index, onHsk1: onHsk1),
    ),
  );
}

/// past the small lessons to Chapter 1 (Josh, 30 Dec 2026: "tidak bisa dilewati"): asked once, the lessons stay on the map.
/// Says whether it was skipped
Future<bool> skipFirstLessons(BuildContext context, {VoidCallback? onYes}) async {
  final c = app.first;
  if (!await askStop(context, title: c.skipT, body: c.skipD, stay: c.leaveStay, go: c.toCh1)) return false;
  if (!context.mounted) return false;
  onYes?.call();
  firstHush();
  if (FirstSteps.goalDue) {
    await openFirstGoal(context);
    if (!context.mounted) return false;
  }
  SyllabusEngine.skipStage0(app);
  app.changed();
  return true;
}

class FirstLessonPage extends StatefulWidget {
  final int index;
  final VoidCallback? onHsk1;
  const FirstLessonPage({super.key, required this.index, this.onHsk1});
  @override
  State<FirstLessonPage> createState() => FirstLessonPageState();
}

class FirstLessonPageState extends State<FirstLessonPage> with TickerProviderStateMixin {
  late int at = widget.index;
  late List<FPage> pages = firstLesson(at);

  /// the page shown; pages.length = the end
  int i = 0;

  /// this page's question is answered
  bool done = false;

  /// wrong picks of this page, and the last pick (it pops or shakes)
  final wrong = <int>{};
  int? picked;
  bool playing = false, mute = false;
  int _token = 0;
  Timer? _auto;

  /// both sounds of a pair heard
  final heard = <int>{};

  /// the sentence being put in order
  final order = <int>[];

  /// where the talk stands, and what was said
  int turn = 0;
  final said = <FWord>[];

  /// the voice's way along a tone line while it is heard
  late final AnimationController voice = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  /// a character writing itself
  late final AnimationController write = AnimationController(vsync: this, duration: const Duration(milliseconds: 1900));

  /// a page taller than the phone: the button comes into view by itself
  ScrollController _scroll = ScrollController();

  /// old scroll controllers kept alive until their leaving animation ends
  final _oldScrolls = <ScrollController, Timer>{};
  void _show() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted || !_scroll.hasClients || _scroll.positions.length != 1 || _scroll.position.maxScrollExtent < 1) return;
    scrollSoft(_scroll, _scroll.position.maxScrollExtent, motion(context, MD.base)); // (jumps with animations off)
  });

  FPage get page => pages[i];
  bool get ended => i >= pages.length;

  @override
  void initState() {
    super.initState();
    unawaited(app.loadStrokes().then((_) => mounted ? setState(() {}) : null));
    _enter();
  }

  @override
  void dispose() {
    _auto?.cancel();
    firstHush();
    for (final e in _oldScrolls.entries) {
      e.value.cancel();
      e.key.dispose();
    }
    _oldScrolls.clear();
    _scroll.dispose();
    voice.dispose();
    write.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------- the sound
  Future<void> say(FWord w, {bool slow = false, VoidCallback? then}) async {
    final tk = ++_token;
    setState(() => playing = true);
    if (w.tone > 0 && !calmOf(context)) {
      // the ink keeps the reader's pace: a third tone takes longer
      voice.duration = Duration(milliseconds: ((w.tone == 3 ? 850 : 600) / (slow ? .7 : 1)).round());
      voice.forward(from: 0);
    }
    final ok = await firstSay(w, slow: slow);
    if (!mounted || tk != _token) return;
    setState(() {
      playing = false;
      mute = !ok;
    });
    then?.call();
  }

  void _soon(int ms, VoidCallback f) {
    _auto?.cancel();
    _auto = Timer(Duration(milliseconds: ms), () {
      if (mounted) f();
    });
  }

  FWord? get _sound => ended
      ? null
      : switch (page) {
          FGuess(:final w) || FSay(:final w) || FTrace(:final w) || FTone(:final w) || FSound(:final w) => w,
          FChat(:final turns) => turn < turns.length ? turns[turn].$1 : null,
          _ => null,
        };

  void _enter() {
    done = false;
    wrong.clear();
    picked = null;
    heard.clear();
    order.clear();
    turn = 0;
    said.clear();
    write.value = 0;
    voice.value = 0;
    if (ended) return;
    if (page is FPict || page is FBuildHan) {
      _soon(700, () {
        final w = page is FPict ? (page as FPict).w : null;
        if (calmOf(context)) {
          write.value = 1;
        } else {
          write.forward(from: 0);
        }
        if (w != null) say(w, then: () => setState(() => done = true));
      });
      return;
    }
    final w = _sound;
    if (w != null) _soon(520, () => say(w));
  }

  void next() {
    _auto?.cancel();
    _token++;
    firstHush();
    // (the page that leaves keeps its own controller until it is gone)
    final old = _scroll;
    _scroll = ScrollController();
    _oldScrolls[old] = Timer(const Duration(milliseconds: 800), () {
      _oldScrolls.remove(old);
      old.dispose();
    });
    setState(() {
      playing = false;
      i++;
      _enter();
    });
    if (ended) {
      SyllabusEngine.completeStage0Lesson(app, at);
      // a day of practice like any other
      app.lm.addDay();
      app.runner.studied();
      Hx.win();
    }
  }

  /// in tests: straight to a page
  @visibleForTesting
  void jump(int l, int k) => setState(() {
    at = l;
    pages = firstLesson(l);
    i = math.min(k, pages.length);
    _me = false;
    _enter();
  });

  void _right([FWord? w]) {
    Hx.ok();
    setState(() => done = true);
    _show();
    if (w != null) _soon(260, () => say(w));
  }

  void _pick(int k, bool ok, FWord w) {
    if (done) return;
    setState(() => picked = k);
    if (ok) {
      _right(w);
    } else {
      Hx.no();
      setState(() => wrong.add(k));
      _soon(520, () => say(w));
    }
  }

  /// the options turned round by the page's place, so the right one is not always on top
  List<int> _order(int n) => [for (var k = 0; k < n; k++) (k + i + at + 1) % n];

  // ---------------------------------------------------------------- the frame
  Future<void> _leave() async {
    if (!ended && i > 0) {
      final c = app.first;
      await askStop(context, title: c.leaveT, body: c.leaveD, stay: c.leaveStay, go: c.leaveGo, onLeave: () => Navigator.of(context).pop());
      return;
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final mq = MediaQuery.of(context);
    final c = app.first;
    return PopScope(
      canPop: ended || i == 0,
      onPopInvokedWithResult: (did, _) {
        if (!did) _leave();
      },
      child: Scaffold(
        backgroundColor: p.bg,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const PaintedSky(ask: true),
            if (ended) _end(context) else PaleSky(on: !p.dark, child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(math.max(12, mq.padding.left), mq.padding.top + 8, math.max(18, mq.padding.right), 6),
                      child: LiveHead(
                        marks: [for (var k = 0; k < pages.length; k++) k < i || (k == i && done) ? true : null],
                        i: i,
                        title: c.lesson(at).$1,
                        onClose: _leave,
                        trailing: SyllabusEngine.isStage0Done(app)
                            ? null
                            : Padding(
                                padding: const EdgeInsets.only(left: 6),
                                child: Press(
                                  onTap: _skip,
                                  scale: .95,
                                  label: c.skipHome,
                                  // a paper of its own, like the ✕: beside the count bare words read "1/6 skipped"
                                  child: Hit48(
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                      decoration: BoxDecoration(color: p.cardC, borderRadius: BorderRadius.circular(999)),
                                      child: Text(c.skip, style: F.s(16, w: FontWeight.w700, c: p.fg, h: 1.25)),
                                    ),
                                  ),
                                ),
                              ),
                      ),
                    ),
                    Expanded(
                      child: PageTurn(row: at, id: '$at-$i', at: i, child: _room(context)),
                    ),
                  ],
                ),
              ),
            )),
            // (the shell's own notes lie under this page: "media sound is off" must be seen here)
            const Positioned(left: 0, right: 0, top: 0, child: ToastHost(at: 6)),
          ],
        ),
      ),
    );
  }

  /// what is seen above, what is touched below; on a phone lying down side by side
  Widget _room(BuildContext context) {
    final mq = MediaQuery.of(context);
    final low = lowRoom(context);
    final (stage, line, answers, action) = _parts(context);
    final foot = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        HillsUnder(child: line),
        if (answers != null) ...[SizedBox(height: low ? 8 : 14), answers],
        SizedBox(height: low ? 8 : 14),
        // the button's place is kept, so nothing moves when it comes
        AnimatedOpacity(
          opacity: action == null ? 0 : 1,
          duration: motion(context, MD.base),
          child: action ?? const ExcludeSemantics(child: SizedBox(height: 56)),
        ),
      ],
    );
    final side = math.max(16.0, mq.padding.left), sideR = math.max(16.0, mq.padding.right);
    final bottom = mq.padding.bottom + 14;
    if (low) {
      return Padding(
        padding: EdgeInsets.fromLTRB(side, 4, sideR, bottom),
        child: Row(
          children: [
            Expanded(child: stage),
            const SizedBox(width: 18),
            Expanded(child: Center(child: SingleChildScrollView(controller: _scroll, child: foot))),
          ],
        ),
      );
    }
    return LayoutBuilder(
      builder: (c, bc) => SingleChildScrollView(
        controller: _scroll,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Padding(
              padding: EdgeInsets.fromLTRB(side, 6, sideR, bottom),
              child: _StageOver(room: bc.maxHeight - 6 - bottom, least: math.min(240, bc.maxHeight * .35), children: [stage, foot]),
            ),
          ),
        ),
      ),
    );
  }

  Widget get _go => GoBtn(label: app.first.go, wide: true, onTap: next);

  /// the line under the stage: the question; then why, or that it was not that one
  Widget _line(String q, {String? note, String? head}) {
    final p = Th.pal(context);
    final c = app.first;
    final bad = !done && picked != null && wrong.contains(picked);
    return Semantics(
      liveRegion: true,
      child: AnimatedSwitcher(
        transitionBuilder: fadeSwap,
        duration: motion(context, MD.fast),
        child: Padding(
          key: ValueKey('$done$bad'),
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: done && note != null
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(padding: const EdgeInsets.only(top: 1), child: Icon2(I.check, size: 22, color: p.good)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            if ((head ?? c.right).isNotEmpty) TextSpan(text: '${head ?? c.right} ', style: F.s(17, w: FontWeight.w800, c: p.good, h: 1.35)),
                            TextSpan(text: note),
                          ],
                        ),
                        style: F.s(17, w: FontWeight.w600, c: p.fg, h: 1.35),
                      ),
                    ),
                  ],
                )
              : Text(
                  bad ? c.almost : q,
                  textAlign: TextAlign.center,
                  style: F.s(bad ? 17 : 20, w: FontWeight.w800, c: bad ? p.bad : p.fg, h: 1.3),
                ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------- the pages
  /// (what is seen, the line, the answers, the button)
  (Widget, Widget, Widget?, Widget?) _parts(BuildContext context) {
    final c = app.first;
    final p = Th.pal(context);
    switch (page) {
      case FGuess(:final w, :final scene, :final q, :final opts, :final note):
        return (
          _Stage(sun: true, child: _HuhuSpeaks(w: w, pose: done ? FScene.happy : scene, playing: playing, mean: done && w.mean == opts.first ? w.mean : null, sayPy: done && at == 2 ? w.say : null, onTap: () => say(w))),
          _line(mute ? c.noSound : q, note: note),
          _opts(opts, w),
          done ? _go : null,
        );
      case FSay(:final w):
        return (
          _Stage(sun: true, child: _HuhuSpeaks(w: w, pose: FScene.wave, playing: playing, mean: w.mean, onTap: () => say(w))),
          Column(
            children: [
              Text(c.sayT, textAlign: TextAlign.center, style: F.s(20, w: FontWeight.w800, c: p.fg, h: 1.3)),
              const SizedBox(height: 4),
              Text(c.sayD, textAlign: TextAlign.center, style: F.s(16, c: p.soft, h: 1.4)),
            ],
          ),
          QuietLink(c.replay, onTap: () => say(w)),
          GoBtn(label: c.said, wide: true, onTap: next),
        );
      case FTrace(:final w, :final note):
        return (
          _Stage(
            child: Column(
              children: [
                _ToneWord(w, onTap: () => say(w), playing: playing),
                const SizedBox(height: 8),
                Expanded(
                  child: ToneTrace(
                    tone: w.tone,
                    voice: voice,
                    open: !playing,
                    label: '${c.toneN(w.tone)}, ${c.toneName(w.tone)}. ${c.trace}',
                    onDone: () => _right(w),
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              Text(
                done ? c.traced : note,
                textAlign: TextAlign.center,
                style: F.s(20, w: FontWeight.w800, c: done ? p.good : p.fg, h: 1.3),
              ),
              const SizedBox(height: 4),
              Text(done ? c.toneWhy : c.trace, textAlign: TextAlign.center, style: F.s(16, c: p.soft, h: 1.4)),
            ],
          ),
          done ? QuietLink(c.replay, onTap: () => say(w)) : QuietLink(c.skipTrace, onTap: () => setState(() => done = true)),
          done ? _go : null,
        );
      case FTone(:final w, :final tones):
        return (
          _Stage(sun: true, child: _HuhuSpeaks(w: w, hidden: !done, pose: done ? FScene.happy : FScene.ask, playing: playing, mean: w.mean, onTap: () => say(w))),
          _line(mute ? c.noSound : c.whichTone, note: '${c.toneN(w.tone)}, ${c.toneName(w.tone)}.'),
          _Grid([
            for (final t in tones)
              _tile(
                t,
                t == w.tone,
                w,
                label: '${c.toneN(t)}, ${c.toneName(t)}',
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(width: 92, height: tones.length > 2 ? 48 : 70, child: ToneLine(tone: t, color: p.t(t), width: 8)),
                    const SizedBox(height: 4),
                    Text('$t · ${c.toneName(t)}', textAlign: TextAlign.center, style: F.s(16, w: FontWeight.w700, c: p.fg)),
                  ],
                ),
              ),
          ]),
          done ? _go : null,
        );
      case FMouth(:final a, :final b):
        return (
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (k, w) in [a, b].indexed) ...[
                if (k > 0) const SizedBox(height: 12),
                Expanded(child: _mouth(k, w, k == 1)),
              ],
            ],
          ),
          Text(c.twoSounds, textAlign: TextAlign.center, style: F.s(20, w: FontWeight.w800, c: p.fg, h: 1.3)),
          null,
          done ? _go : null,
        );
      case FSound(:final w, :final other):
        final pair = [w, other]..sort((x, y) => x.py.length.compareTo(y.py.length));
        return (
          _Stage(sun: true, child: _HuhuSpeaks(w: w, hidden: !done, pose: done ? FScene.happy : FScene.ask, playing: playing, mean: w.mean, onTap: () => say(w))),
          _line(mute ? c.noSound : c.whichSound, note: '${w.zh} ${w.py} = ${w.mean}.'),
          _Grid([
            for (final (k, x) in pair.indexed)
              _tile(
                k,
                x == w,
                w,
                label: x.py,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(x.py, style: F.s(35, w: FontWeight.w700, c: p.fg, h: 1.1)),
                ),
              ),
          ]),
          done ? _go : null,
        );
      case FPict(:final w, :final note):
        return (
          _Stage(
            child: _Written(w: w, thing: w.zh, write: write, inks: [p.fg], onTap: () => say(w)),
          ),
          Column(
            children: [
              Text(note, textAlign: TextAlign.center, style: F.s(20, w: FontWeight.w800, c: p.fg, h: 1.3)),
              const SizedBox(height: 4),
              Text('${w.zh} ${w.py} = ${w.mean}', textAlign: TextAlign.center, style: F.s(17, c: lowRoom(context) ? p.fg : p.soft, h: 1.4)),
            ],
          ),
          null,
          done ? _go : null,
        );
      case FRead(:final w, :final pics):
        return (
          _Stage(
            child: Center(
              child: FittedBox(
                child: Text(w.zh, locale: const Locale('zh', 'CN'), textScaler: TextScaler.noScaling, style: F.s(210, family: F.hz, w: FontWeight.w700, c: p.fg, h: 1.15)),
              ),
            ),
          ),
          _line(c.whichPic, note: '${w.zh} ${w.py} = ${w.mean}.'),
          _Grid([
            for (final k in _order(pics.length))
              _tile(k, k == 0, w, label: _thingName(pics[k]), child: Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: FittedBox(child: Thing(pics[k], size: 92)))),
          ], across: pics.length),
          done ? _go : null,
        );
      case FBuildHan(:final w, :final a, :final b, :final q, :final opts, :final note):
        final strokes = (w.zh == '休') ? const [2, 4] : const [4, 4];
        return (
          _Stage(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  flex: 2,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [Thing(a, size: 74), const SizedBox(height: 4), Text('+', style: F.s(25, w: FontWeight.w700, c: p.soft, h: 1)), const SizedBox(height: 4), Thing(b, size: 74)],
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Flexible(
                  flex: 3,
                  child: _Written(w: w, write: write, inks: [p.t(4), p.t(3)], parts: strokes, onTap: () => say(w)),
                ),
              ],
            ),
          ),
          _line(q, note: '${w.zh} ${w.py} = ${w.mean}. $note', head: ''),
          _opts(opts, w),
          done ? _go : null,
        );
      case FOrder(:final w, :final tiles, :final note):
        final large = MediaQuery.textScalerOf(context).scale(1) > 1.3;
        return (
          _Stage(
            sun: true,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // (at the largest text on a small phone there is no room for him: the sentence and its pieces come first)
                Flexible(
                  child: LayoutBuilder(
                    builder: (c, room) => room.maxHeight < 40
                        ? const SizedBox.shrink()
                        : FittedBox(fit: BoxFit.scaleDown, child: HuhuCub(size: 210, pose: done ? FScene.happy : FScene.ask, talking: playing)),
                  ),
                ),
                SizedBox(height: large ? 4 : 10),
                // what is built stands on paper of its own: Huhu's sun is pale at night too, and white words vanish on it
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: large ? 4 : 8),
                  decoration: BoxDecoration(color: p.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: p.line, width: 1.2)),
                  // one line: a second one took the room of the picture and of the tiles
                  child: FittedBox(fit: BoxFit.scaleDown, child: Text(w.mean, textAlign: TextAlign.center, style: F.s(large ? 20 : 25, w: FontWeight.w800, c: p.fg, h: 1.25))),
                ),
                SizedBox(height: large ? 6 : 14),
                _slots(w, tiles),
              ],
            ),
          ),
          _line(c.order, note: note),
          _pieces(w, tiles),
          done ? _go : null,
        );
      case FChat(:final turns):
        final over = turn >= turns.length;
        return (
          _Stage(sun: true, child: _talk(turns)),
          Text(over ? c.right : c.answerHuhu, textAlign: TextAlign.center, style: F.s(20, w: FontWeight.w800, c: over ? p.good : p.fg, h: 1.3)),
          over ? null : _replies(turns[turn]),
          over ? _go : null,
        );
    }
  }

  String _thingName(String ch) {
    final c = app.first;
    return switch (ch) { '人' => c.person, '山' => c.mountain, '木' => c.tree, '水' => c.water, _ => c.mouth };
  }

  Widget _opts(List<String> opts, FWord w) {
    final p = Th.pal(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (n, k) in _order(opts.length).indexed) ...[
          if (n > 0) SizedBox(height: lowRoom(context) ? 6 : 10),
          Kick(
            kind: picked != k ? KickKind.none : (k == 0 ? KickKind.pop : KickKind.shake),
            child: OptBtn(
              key: ValueKey('$at-$i-$k'),
              n: n + 1,
              label: Text(opts[k], style: F.s(17, w: FontWeight.w700, c: p.fg, h: 1.3)),
              picked: picked == k,
              state: done && k == 0 ? true : (wrong.contains(k) ? false : null),
              dim: done && k != 0,
              onTap: done || wrong.contains(k) ? null : () => _pick(k, k == 0, w),
            ),
          ),
        ],
      ],
    );
  }

  Widget _tile(int k, bool ok, FWord w, {required String label, required Widget child}) {
    final p = Th.pal(context);
    final good = done && ok, bad = wrong.contains(k);
    return Kick(
      kind: picked != k ? KickKind.none : (ok ? KickKind.pop : KickKind.shake),
      child: Press(
        onTap: done || bad ? null : () => _pick(k, ok, w),
        scale: .96,
        label: label,
        child: AnimatedOpacity(
          duration: motion(context, MD.fast),
          opacity: done && !ok ? .45 : 1,
          child: Container(
            constraints: const BoxConstraints(minHeight: 84),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            decoration: BoxDecoration(
              color: good ? Color.alphaBlend(p.good.withValues(alpha: .14), p.surface) : (bad ? Color.alphaBlend(p.bad.withValues(alpha: .10), p.surface) : p.surface),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: good ? p.good : (bad ? p.bad : p.line), width: good || bad ? 2 : 1.2),
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  Widget _mouth(int k, FWord w, bool curl) {
    final p = Th.pal(context);
    final c = app.first;
    final on = heard.contains(k);
    return Press(
      onTap: () {
        setState(() {
          heard.add(k);
          if (heard.length > 1) done = true;
        });
        say(w);
      },
      scale: .98,
      label: '${w.py}, ${curl ? c.curl : c.smile}',
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: on ? Th.of(context).acc : p.line, width: on ? 2 : 1.2),
        ),
        child: Row(
          children: [
            Expanded(
              flex: 5,
              child: Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: ColoredBox(color: p.sky.skyt, child: MouthArt(curl: curl, line: p.t(4))),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 5,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: SizedBox(
                  width: 160,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(w.py, style: F.s(35, w: FontWeight.w800, c: p.fg, h: 1.1)),
                          const SizedBox(width: 12),
                          Icon2(I.speaker, size: 26, color: Th.of(context).acc),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text('${w.zh} · ${w.mean}', style: F.s(16, c: p.soft, h: 1.3)),
                      const SizedBox(height: 8),
                      Text(curl ? c.curl : c.smile, style: F.s(16, w: FontWeight.w700, c: p.fg, h: 1.3)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---- a sentence from tiles
  Widget _slots(FWord w, List<(String, String)> tiles) {
    final p = Th.pal(context);
    return Kick(
      kind: wrong.isNotEmpty && order.length == tiles.length ? KickKind.shake : (done ? KickKind.pop : KickKind.none),
      // one row, smaller when it has to be: a second row ran over the words under it (largest text, a narrow phone)
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var k = 0; k < tiles.length; k++) ...[
              if (k > 0) const SizedBox(width: 8),
              Press(
                onTap: done || k >= order.length ? null : _back(order[k]),
                scale: .96,
                label: k < order.length ? tiles[order[k]].$1 : '…',
                child: AnimatedContainer(
                  duration: motion(context, MD.fast),
                  constraints: const BoxConstraints(minWidth: 62, minHeight: 58),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: k < order.length ? p.surface : Color.alphaBlend(p.fgA(.05), p.surface),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: done ? p.good : p.line, width: done ? 2 : 1.4),
                  ),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: Text(
                      k < order.length ? tiles[order[k]].$1 : '',
                      locale: const Locale('zh', 'CN'),
                      style: F.s(30, family: F.hz, w: FontWeight.w700, c: p.fg, h: 1.2),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// a placed tile goes back (by what it is, not by where it stood: the row may have changed since)
  VoidCallback _back(int tile) => () => setState(() => order.remove(tile));

  Widget _pieces(FWord w, List<(String, String)> tiles) {
    final p = Th.pal(context);
    return Row(
      children: [
        for (final (n, k) in _order(tiles.length).indexed) ...[
          if (n > 0) const SizedBox(width: 10),
          Expanded(
            child: AnimatedOpacity(
              duration: motion(context, MD.fast),
              opacity: order.contains(k) ? .25 : 1,
              child: Press(
                onTap: done || order.contains(k) || order.length == tiles.length ? null : () => _place(k, w, tiles.length),
                scale: .95,
                label: '${tiles[k].$1}, ${tiles[k].$2}',
                child: Container(
                  constraints: const BoxConstraints(minHeight: 84),
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: p.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: p.line, width: 1.2)),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // (a word is never broken in two: at large text it gets smaller)
                      FittedBox(fit: BoxFit.scaleDown, child: Text(tiles[k].$1, locale: const Locale('zh', 'CN'), style: F.s(30, family: F.hz, w: FontWeight.w700, c: p.fg, h: 1.15))),
                      const SizedBox(height: 4),
                      if (tiles[k].$2.contains(' '))
                        Text(tiles[k].$2, textAlign: TextAlign.center, style: F.s(14, w: FontWeight.w600, c: p.soft, h: 1.25))
                      else
                        FittedBox(fit: BoxFit.scaleDown, child: Text(tiles[k].$2, style: F.s(14, w: FontWeight.w600, c: p.soft, h: 1.25))),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  void _place(int k, FWord w, int n) {
    Hx.snap();
    setState(() {
      wrong.clear();
      picked = null;
      order.add(k);
    });
    if (order.length < n) return;
    final ok = [for (var x = 0; x < n; x++) order[x] == x].every((x) => x);
    if (ok) return _right(w);
    Hx.no();
    setState(() {
      wrong.add(0);
      picked = 0;
    });
    _soon(900, () => setState(order.clear));
  }

  // ---- a talk
  Widget _talk(List<(FWord, FScene, FWord, FWord)> turns) {
    final over = turn >= turns.length;
    final k = math.min(turn, turns.length - 1);
    final now = turns[k].$1;
    final mine = said.isEmpty ? null : said.last;
    return Stack(
      fit: StackFit.expand,
      children: [
        Enter(
          key: ValueKey('h$k'),
          dy: 10,
          child: _HuhuSpeaks(w: now, pose: over ? FScene.happy : turns[k].$2, playing: playing && !_me, mean: now.mean, onTap: () => say(now)),
        ),
        // my answer comes up in the corner, from my side
        if (mine != null && (_me || over))
          Positioned(
            right: 0,
            bottom: 0,
            child: Enter(key: ValueKey('m${said.length}'), dy: 16, child: _Bubble(w: mine, mean: true, me: true, onTap: () => say(mine))),
          ),
      ],
    );
  }

  /// my own answer is being heard
  bool _me = false;

  Widget _replies((FWord, FScene, FWord, FWord) t) {
    final p = Th.pal(context);
    final two = (turn + at).isEven ? [t.$4, t.$3] : [t.$3, t.$4];
    return IgnorePointer(
      ignoring: _me,
      child: AnimatedOpacity(
        duration: motion(context, MD.fast),
        opacity: _me ? .35 : 1,
        child: _Grid([
          for (final w in two)
            Kick(
              kind: picked == two.indexOf(w) && w == t.$4 ? KickKind.shake : KickKind.none,
              child: Press(
                onTap: () => _reply(w, w == t.$3, two.indexOf(w)),
                scale: .96,
                label: '${w.zh}, ${w.py}',
                child: Container(
                  constraints: const BoxConstraints(minHeight: 92),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: p.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: picked == two.indexOf(w) && w == t.$4 ? p.bad : p.line, width: 1.4),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FittedBox(child: Text(w.zh, locale: const Locale('zh', 'CN'), style: F.s(25, family: F.hz, w: FontWeight.w700, c: p.fg, h: 1.2))),
                      const SizedBox(height: 3),
                      FittedBox(child: Text(w.py, style: F.s(16, c: p.soft, h: 1.3))),
                    ],
                  ),
                ),
              ),
            ),
        ]),
      ),
    );
  }

  void _reply(FWord w, bool ok, int k) {
    if (!ok) {
      Hx.no();
      setState(() => picked = k);
      final h = _sound;
      if (h != null) _soon(520, () => say(h));
      return;
    }
    Hx.ok();
    setState(() {
      picked = null;
      said.add(w);
      _me = true;
    });
    say(w, then: () {
      _soon(650, () {
        setState(() {
          _me = false;
          turn++;
          if (turn >= (page as FChat).turns.length) done = true;
        });
        final h = _sound;
        if (h != null) say(h);
      });
    });
  }

  // ---------------------------------------------------------------- the end
  /// the next lesson not done yet, or null
  int? get _next {
    final f = SyllabusEngine.stage0Flags(app);
    for (var k = 0; k < f.length; k++) {
      final n = (at + 1 + k) % f.length;
      if (!f[n] && n != at) return n;
    }
    return null;
  }

  Future<void> _onward() async {
    firstHush();
    // the goal is asked once, when the first lesson has been a success
    if (FirstSteps.goalDue) {
      await openFirstGoal(context);
      if (!mounted) return;
    }
    final n = _next;
    if (n != null) {
      setState(() {
        at = n;
        pages = firstLesson(n);
        i = 0;
        _me = false;
        _enter();
      });
      return;
    }
    Hx.seal();
    _hsk1();
  }

  void _hsk1() {
    Navigator.of(context).pop();
    widget.onHsk1 != null ? widget.onHsk1!() : app.go('syllabus');
  }

  Future<void> _skip() async {
    // (the page goes on under the question: whoever stays finds it as it was)
    final yes = await skipFirstLessons(
      context,
      onYes: () {
        _auto?.cancel();
        _token++;
      },
    );
    if (yes && mounted) _hsk1();
  }

  Future<void> _stop() async {
    firstHush();
    if (FirstSteps.goalDue) {
      await openFirstGoal(context);
      if (!mounted) return;
    }
    Navigator.of(context).pop();
  }

  /// what this lesson taught, to hear once more
  List<FWord> get _words {
    final out = <FWord>[];
    for (final p in pages) {
      final w = switch (p) {
        FGuess(:final w) || FTrace(:final w) || FPict(:final w) || FBuildHan(:final w) || FOrder(:final w) => w,
        _ => null,
      };
      if (w != null && !out.any((x) => x.zh == w.zh)) out.add(w);
      if (p is FMouth) out.addAll([p.a, p.b]);
    }
    return out.take(7).toList();
  }

  Widget _end(BuildContext context) {
    final c = app.first;
    final n = _next;
    return Stack(
      fit: StackFit.expand,
      children: [
        SunScene(
          key: ValueKey('end$at'),
          share: MediaQuery.textScalerOf(context).scale(1) > 1.25 ? .30 : .38,
          sun: 96,
          art: SizedBox(
            width: 230,
            height: lowRoom(context) ? 170 : 200,
            child: FittedBox(
              child: SizedBox(
                width: 230,
                height: 200,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.bottomCenter,
                  children: [
                    const HuhuCub(size: 186, pose: FScene.happy),
                    Positioned(right: 2, top: 4, child: Enter(delay: 260, scale: 1.7, child: Transform.rotate(angle: -.1, child: const GoodSeal(size: 58)))),
                  ],
                ),
              ),
            ),
          ),
          ground: Builder(
            builder: (context) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(c.done(at), textAlign: TextAlign.center, style: F.s(25, w: FontWeight.w700, c: Th.pal(context).fg, h: 1.2, ls: -.3)),
                ),
                const SizedBox(height: 14),
                GoBtn(
                  label: n != null ? c.next(c.lesson(n).$1) : (app.lm.baseLevel() > 1 ? app.mapc.fromStage0(app.lm.baseLevel().clamp(1, 6)) : c.toCh1),
                  wide: true,
                  onTap: _onward,
                ),
                QuietLink(c.enough, onTap: _stop),
              ],
            ),
          ),
          children: [
            CalmList([
              for (final w in _words)
                CalmRow(
                  title: w.zh,
                  hanTitle: true,
                  sub: '${w.py} · ${w.mean}',
                  trailing: Press(
                    onTap: () => say(w),
                    scale: .9,
                    label: '${c.replay}: ${w.zh}',
                    child: SizedBox(width: 48, height: 48, child: Center(child: Icon2(I.speaker, size: 22, color: Th.of(context).acc))),
                  ),
                ),
            ]),
          ],
        ),
        Positioned.fill(child: IgnorePointer(child: Confetti(key: ValueKey('c$at'), count: Confetti.lessonPieces, seed: at + 3))),
      ],
    );
  }
}

// ---------------------------------------------------------------- pieces
/// the stage takes the height the answers leave of [room], never under [least] (then the page scrolls)
class _StageOver extends MultiChildRenderObjectWidget {
  final double room, least;
  const _StageOver({required this.room, required this.least, required super.children});
  @override
  RenderObject createRenderObject(BuildContext context) => _RenderStageOver(room, least);
  @override
  void updateRenderObject(BuildContext context, _RenderStageOver renderObject) => renderObject.set(room, least);
}

class _StageOverData extends ContainerBoxParentData<RenderBox> {}

class _RenderStageOver extends RenderBox
    with ContainerRenderObjectMixin<RenderBox, _StageOverData>, RenderBoxContainerDefaultsMixin<RenderBox, _StageOverData> {
  _RenderStageOver(this._room, this._least);
  double _room, _least;
  static const gap = 16.0;
  void set(double r, double l) {
    if (r == _room && l == _least) return;
    _room = r;
    _least = l;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _StageOverData) child.parentData = _StageOverData();
  }

  @override
  void performLayout() {
    final w = constraints.maxWidth;
    final stage = firstChild!, foot = lastChild!;
    foot.layout(BoxConstraints.tightFor(width: w), parentUsesSize: true);
    final h = math.max(_least, _room - gap - foot.size.height);
    stage.layout(BoxConstraints.tightFor(width: w, height: h));
    (foot.parentData! as _StageOverData).offset = Offset(0, h + gap);
    size = constraints.constrain(Size(w, h + gap + foot.size.height));
  }

  @override
  void paint(PaintingContext context, Offset offset) => defaultPaint(context, offset);
  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) => defaultHitTestChildren(result, position: position);
}

/// where the page's one thing stands
class _Stage extends StatelessWidget {
  final Widget child;
  final bool sun;
  const _Stage({required this.child, this.sun = false});
  @override
  Widget build(BuildContext context) {
    // Huhu stands before his sun; what is written, traced or built stands on plain paper
    if (sun) return CustomPaint(painter: SunBack(Th.pal(context), 150), child: Padding(padding: const EdgeInsets.fromLTRB(12, 8, 12, 8), child: child));
    return Paper(padding: const EdgeInsets.all(18), child: child);
  }
}

/// a line in a speech bubble: hanzi, pinyin, and its meaning once it is known. A tap says it again
class _Bubble extends StatelessWidget {
  final FWord w;
  final bool me, mean, big;
  final String? sayPy, meaning;
  final VoidCallback onTap;
  const _Bubble({required this.w, required this.onTap, this.me = false, this.mean = false, this.big = false, this.sayPy, this.meaning});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final th = Th.of(context);
    final m = meaning ?? (mean ? w.mean : null);
    return Press(
      onTap: onTap,
      scale: .97,
      label: '${app.first.replay}: ${w.zh}, ${w.py}${m != null ? ', $m' : ''}',
      child: Container(
        padding: EdgeInsets.fromLTRB(big ? 22 : 16, big ? 14 : 10, big ? 16 : 12, big ? 14 : 10),
        decoration: BoxDecoration(
          color: me ? Color.alphaBlend(th.acc.withValues(alpha: .13), p.surface) : p.surface,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(24),
            topRight: const Radius.circular(24),
            bottomLeft: Radius.circular(me || big ? 24 : 6),
            bottomRight: Radius.circular(me ? 6 : 24),
          ),
          border: Border.all(color: p.line, width: 1.2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: big ? CrossAxisAlignment.center : CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(w.zh, locale: const Locale('zh', 'CN'), style: F.s(big ? 46 : 25, family: F.hz, w: FontWeight.w700, c: p.fg, h: 1.15)),
                  ),
                  SizedBox(height: big ? 4 : 1),
                  // one word of pinyin is never cut in the middle (large text, a phone lying down)
                  if ((sayPy ?? w.py).contains(' '))
                    Text(sayPy ?? w.py, style: F.s(big ? 20 : 16, w: FontWeight.w600, c: p.soft, h: 1.3))
                  else
                    FittedBox(fit: BoxFit.scaleDown, child: Text(sayPy ?? w.py, style: F.s(big ? 20 : 16, w: FontWeight.w600, c: p.soft, h: 1.3))),
                  if (m != null) OneWord(m, textAlign: big ? TextAlign.center : TextAlign.start, style: F.s(big ? 17 : 14, w: FontWeight.w700, c: me ? p.fg : p.good, h: 1.35)),
                ],
              ),
            ),
            SizedBox(width: big ? 14 : 10),
            Icon2(I.speaker, size: big ? 26 : 20, color: th.acc),
          ],
        ),
      ),
    );
  }
}

class _HuhuSpeaks extends StatelessWidget {
  final FWord w;
  final FScene pose;
  final bool playing;
  final String? mean, sayPy;

  /// only the sound: the word is not shown yet
  final bool hidden;
  final VoidCallback onTap;
  const _HuhuSpeaks({required this.w, required this.pose, required this.playing, required this.onTap, this.mean, this.sayPy, this.hidden = false});
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (c, bc) {
      final ts = MediaQuery.textScalerOf(c).scale(1);
      final small = bc.maxHeight < 250 + 110 * (ts - 1).clamp(0, 1);
      // large text on a short phone: the bubble shrinks as a whole rather than running over the edge
      Widget fit(double width, double height) => ConstrainedBox(
        constraints: BoxConstraints(maxHeight: math.max(0, height)),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: width),
            child: hidden ? _Sound(playing: playing, onTap: onTap) : _Bubble(w: w, big: true, meaning: mean, sayPy: sayPy, onTap: onTap),
          ),
        ),
      );
      final cub = FittedBox(
        fit: BoxFit.contain,
        alignment: Alignment.bottomCenter,
        child: HuhuCub(size: 200, pose: pose, talking: playing),
      );
      // little height: side by side
      if (small) {
        return Row(children: [Expanded(flex: 2, child: cub), const SizedBox(width: 8), Flexible(flex: 3, child: Center(child: fit((bc.maxWidth - 8) * .6, bc.maxHeight)))]);
      }
      return Column(
        children: [
          fit(bc.maxWidth, bc.maxHeight - 17 - 48),
          CustomPaint(size: const Size(26, 13), painter: _TailP(Th.pal(context).surface, Th.pal(context).line)),
          const SizedBox(height: 4),
          Expanded(child: cub),
        ],
      );
    },
  );
}

/// a bubble with nothing but its sound
class _Sound extends StatelessWidget {
  final bool playing;
  final VoidCallback onTap;
  const _Sound({required this.playing, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final acc = Th.of(context).acc;
    return Press(
      onTap: onTap,
      scale: .95,
      label: app.first.replay,
      child: AnimatedContainer(
        duration: motion(context, MD.base),
        width: 148,
        height: 108,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: playing ? Color.alphaBlend(acc.withValues(alpha: .16), p.surface) : p.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: playing ? acc : p.line, width: playing ? 2 : 1.2),
        ),
        child: Icon2(I.speaker, size: 48, color: acc),
      ),
    );
  }
}

/// the bubble's tail, down to who speaks
class _TailP extends CustomPainter {
  final Color c, line;
  _TailP(this.c, this.line);
  @override
  void paint(Canvas k, Size s) {
    final p = Path()
      ..moveTo(0, -1.4)
      ..lineTo(s.width / 2, s.height)
      ..lineTo(s.width, -1.4);
    k.drawPath(p, Paint()..color = c);
    k.drawPath(
      Path()
        ..moveTo(1, -.5)
        ..lineTo(s.width / 2, s.height)
        ..lineTo(s.width - 1, -.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = line,
    );
  }

  @override
  bool shouldRepaint(_TailP o) => o.c != c || o.line != line;
}

/// a tone's word over its line
class _ToneWord extends StatelessWidget {
  final FWord w;
  final bool playing;
  final VoidCallback onTap;
  const _ToneWord(this.w, {required this.onTap, required this.playing});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    return Press(
      onTap: onTap,
      scale: .97,
      label: '${app.first.replay}: ${w.zh}, ${w.py}, ${w.mean}',
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(w.zh, locale: const Locale('zh', 'CN'), style: F.s(46, family: F.hz, w: FontWeight.w700, c: p.fg, h: 1.15)),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(w.py, style: F.s(25, w: FontWeight.w800, c: p.t(w.tone), h: 1.15)),
                Text(w.mean, style: F.s(16, c: p.soft, h: 1.3)),
              ],
            ),
            const SizedBox(width: 16),
            Icon2(I.speaker, size: 26, color: Th.of(context).acc),
          ],
        ),
      ),
    );
  }
}

class _Written extends StatelessWidget {
  final FWord w;
  final String? thing;
  final Animation<double> write;
  final List<Color> inks;
  final List<int> parts;
  final VoidCallback onTap;
  const _Written({required this.w, this.thing, required this.write, required this.inks, this.parts = const [], required this.onTap});
  @override
  Widget build(BuildContext context) => Press(
    onTap: onTap,
    scale: .98,
    label: '${app.first.replay}: ${w.zh}, ${w.py}',
    child: Center(
      child: AspectRatio(
        aspectRatio: 1,
        child: FittedBox(
          child: AnimatedBuilder(
            animation: write,
            builder: (c, _) => WrittenHan(w.zh, size: 260, v: write.value, thing: thing, inks: inks, parts: parts),
          ),
        ),
      ),
    ),
  );
}

/// tiles two in a row ([across] when they all fit in one)
class _Grid extends StatelessWidget {
  final List<Widget> tiles;
  final int across;
  const _Grid(this.tiles, {this.across = 2});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var r = 0; r < tiles.length; r += across) ...[
        if (r > 0) const SizedBox(height: 10),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var k = r; k < math.min(r + across, tiles.length); k++) ...[
                if (k > r) const SizedBox(width: 10),
                Expanded(child: tiles[k]),
              ],
            ],
          ),
        ),
      ],
    ],
  );
}
