/// A small lesson of Stage 0, on the Chapter Map for who wants it (Josh, 31 Dec 2026: only an introduction, no quiz): one
/// page, one thing to see and hear, and "Continue" from the first moment. Nothing is asked, so nothing can keep anybody.
/// The pages are data in app/first_steps.dart; the rules are in docs/first-steps.md.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../app/app.dart';
import '../app/first_steps.dart';
import '../app/haptics.dart' show Hx;
import '../app/lesson.dart' show LessonNav;
import '../app/syllabus.dart';
import 'answer_room.dart' show HillsUnder;
import 'calm_kit.dart';
import 'first_art.dart';
import 'glass.dart';
import 'huhu_cub.dart';
import 'icons.dart';
import 'kit.dart' show GoBtn, GoodSeal, Paper;
import 'lesson/motion_fx.dart';
import 'live.dart' show LiveHead, lowRoom;
import 'motion.dart';
import 'shell.dart' show ToastHost;
import 'sky.dart' show PaintedSky;
import 'theme.dart';
import 'tone_line.dart';
import 'turn.dart';
import 'widgets.dart' show OneWord;

/// after the welcome: Stage 0 from its first lesson, then Chapter 1 (Josh, 31 Dec 2026)
void openFirstStart(NavigatorState nav) => nav.pushReplacement(
  MaterialPageRoute<void>(settings: const RouteSettings(name: 'first_start'), builder: (_) => const FirstLessonPage.start()),
);

/// opens lesson [index]; [onHsk1] runs when the last one is finished and HSK 1 begins
void openStage0Lesson(BuildContext context, int index, {VoidCallback? onHsk1}) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      settings: const RouteSettings(name: 'syllabus_stage0'),
      builder: (_) => FirstLessonPage(index: index, onHsk1: onHsk1),
    ),
  );
}

class FirstLessonPage extends StatefulWidget {
  final int index;
  final VoidCallback? onHsk1;

  /// at the start: "Skip" stands on every page, and the end or a skip leads to Chapter 1 (or Home)
  final bool start;
  const FirstLessonPage({super.key, required this.index, this.onHsk1}) : start = false;
  const FirstLessonPage.start({super.key}) : index = 0, onHsk1 = null, start = true;
  @override
  State<FirstLessonPage> createState() => FirstLessonPageState();
}

class FirstLessonPageState extends State<FirstLessonPage> with TickerProviderStateMixin {
  late int at = widget.index;
  late List<FPage> pages = firstLesson(at);

  /// the page shown; pages.length = the end
  int i = 0;
  bool playing = false, mute = false;

  /// the mouth touched last (-1 = none yet)
  int heard = -1;
  int _token = 0;
  Timer? _auto;

  /// the voice's way along a tone line while it is heard
  late final AnimationController voice = AnimationController(vsync: this, duration: const Duration(milliseconds: 900), value: 1);

  /// a character writing itself
  late final AnimationController write = AnimationController(vsync: this, duration: const Duration(milliseconds: 1900));

  FPage get page => pages[i];
  bool get ended => i >= pages.length;

  /// the lessons were skipped at the start: the way to Chapter 1 stands here
  bool skipped = false;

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
    voice.dispose();
    write.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------- the sound
  /// says [w]; nothing on the page waits for it
  Future<void> say(FWord w) async {
    final tk = ++_token;
    setState(() => playing = true);
    if (w.tone > 0 && !calmOf(context)) {
      // the ink keeps the reader's pace: a third tone takes longer
      voice.duration = Duration(milliseconds: w.tone == 3 ? 850 : 600);
      voice.forward(from: 0);
    }
    // (a phone that never says the sound has ended counts as silent)
    bool ok;
    try {
      ok = await firstSay(w).timeout(const Duration(seconds: 6), onTimeout: () => false);
    } catch (_) {
      ok = false; // (a player that breaks is a silent one)
    }
    if (!mounted || tk != _token) return;
    setState(() {
      playing = false;
      mute = !ok;
    });
  }

  void _soon(int ms, VoidCallback f) {
    _auto?.cancel();
    _auto = Timer(Duration(milliseconds: ms), () {
      if (mounted) f();
    });
  }

  void _enter() {
    heard = -1;
    write.value = 0;
    voice.value = 1;
    if (ended) return;
    switch (page) {
      case FPict(:final w) || FBuildHan(:final w):
        _soon(700, () {
          if (calmOf(context)) {
            write.value = 1;
          } else {
            write.forward(from: 0);
          }
          say(w);
        });
      case FShow(:final w) || FTone(:final w):
        _soon(520, () => say(w));
      case FMouth():
        _auto?.cancel();
    }
  }

  void next() {
    if (ended || _gone || skipped) return;
    _auto?.cancel();
    _token++;
    firstHush();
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
    if (l >= 0) {
      at = l;
      pages = firstLesson(l);
    }
    i = math.min(k, pages.length);
    _enter();
  });

  // ---------------------------------------------------------------- the frame
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final mq = MediaQuery.of(context);
    return Scaffold(
      backgroundColor: p.bg,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const PaintedSky(ask: true),
          if (ended || skipped)
            _end(context)
          else
            PaleSky(
              on: !p.dark,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(math.max(12, mq.padding.left), mq.padding.top + 8, math.max(18, mq.padding.right), 6),
                        child: LiveHead(
                          marks: [for (var k = 0; k < pages.length; k++) k < i ? true : null],
                          i: i,
                          title: app.first.lesson(at).$1,
                          onClose: _stop,
                        ),
                      ),
                      Expanded(child: PageTurn(row: at, id: '$at-$i', at: i, child: _room(context))),
                    ],
                  ),
                ),
              ),
            ),
          // (the shell's own notes lie under this page: "media sound is off" must be seen here)
          const Positioned(left: 0, right: 0, top: 0, child: ToastHost(at: 6)),
        ],
      ),
    );
  }

  /// what is seen above, what it says and the button below; on a phone lying down side by side
  Widget _room(BuildContext context) {
    final mq = MediaQuery.of(context);
    final low = lowRoom(context);
    final (stage, line) = _parts(context);
    final foot = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        HillsUnder(child: line),
        SizedBox(height: low ? 12 : 20),
        GoBtn(label: app.first.go, wide: true, onTap: next),
        if (widget.start) QuietLink(app.first.skip, onTap: _skip),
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
            Expanded(child: Center(child: SingleChildScrollView(child: foot))),
          ],
        ),
      );
    }
    return LayoutBuilder(
      builder: (c, bc) => SingleChildScrollView(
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

  /// one short line under the stage, and a smaller one
  Widget _line(String a, [String? b]) {
    final p = Th.pal(context);
    return Column(
      children: [
        Text(a, textAlign: TextAlign.center, style: F.s(20, w: FontWeight.w800, c: p.fg, h: 1.3)),
        if (b != null) ...[const SizedBox(height: 4), Text(b, textAlign: TextAlign.center, style: F.s(17, c: lowRoom(context) ? p.fg : p.soft, h: 1.4))],
      ],
    );
  }

  // ---------------------------------------------------------------- the pages
  /// (what is seen, the line)
  (Widget, Widget) _parts(BuildContext context) {
    final c = app.first;
    final p = Th.pal(context);
    final off = mute ? c.noSound : null;
    String is_(FWord w) => '${w.zh} ${w.py} = ${w.mean}';
    switch (page) {
      case FShow(:final w, :final scene, :final note):
        return (_Stage(sun: true, child: _HuhuSpeaks(w: w, pose: scene, playing: playing, spoken: at == 2, onTap: () => say(w))), _line(note, off));
      case FTone(:final w, :final note):
        return (
          _Stage(
            child: Column(
              children: [
                _ToneWord(w, onTap: () => say(w), playing: playing),
                const SizedBox(height: 8),
                Expanded(
                  child: Semantics(
                    label: '${c.toneN(w.tone)}, ${c.toneName(w.tone)}',
                    child: AnimatedBuilder(
                      animation: voice,
                      builder: (c, _) => ToneLine(tone: w.tone, ink: voice.value, color: p.t(w.tone == 5 ? 1 : w.tone), staff: true, width: 15, dot: voice.isAnimating),
                    ),
                  ),
                ),
              ],
            ),
          ),
          _line('${c.toneN(w.tone)}: ${c.toneName(w.tone)}', off ?? (widget.start && at == 1 && i == 0 ? '$note ${c.justHear}' : note)),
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
          _line(c.twoSounds, off),
        );
      case FPict(:final w, :final note):
        return (_Stage(child: _Written(w: w, thing: w.zh, write: write, inks: [p.fg], onTap: () => say(w))), _line(note, off ?? is_(w)));
      case FBuildHan(:final w, :final a, :final b, :final note):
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
                  child: _Written(w: w, write: write, inks: [p.t(4), p.t(3)], parts: w.zh == '休' ? const [2, 4] : const [4, 4], onTap: () => say(w)),
                ),
              ],
            ),
          ),
          _line(note, off ?? is_(w)),
        );
    }
  }

  Widget _mouth(int k, FWord w, bool curl) {
    final p = Th.pal(context);
    final c = app.first;
    final on = heard == k;
    return Press(
      onTap: () {
        setState(() => heard = k);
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

  /// past the rest of Stage 0 (it stays on the Chapter Map)
  void _skip() {
    if (_gone || skipped) return;
    _auto?.cancel();
    _token++;
    firstHush();
    setState(() {
      playing = false;
      skipped = true;
    });
  }

  /// Chapter 1, with Home behind it
  void _chapter1() {
    if (_gone) return;
    _stop();
    LessonNav.open(app, 'h1-01');
  }

  void _onward() {
    firstHush();
    final n = skipped ? null : _next;
    if (n != null) {
      setState(() {
        at = n;
        pages = firstLesson(n);
        i = 0;
        _enter();
      });
      return;
    }
    Hx.seal();
    widget.start ? _chapter1() : _hsk1();
  }

  void _hsk1() {
    if (_gone) return;
    _gone = true;
    Navigator.of(context).pop();
    widget.onHsk1 != null ? widget.onHsk1!() : app.go('syllabus');
  }

  /// closes this page once: a second tap while it slides away must never close what is under it
  bool _gone = false;
  void _stop() {
    if (_gone) return;
    _gone = true;
    firstHush();
    Navigator.of(context).pop();
  }

  /// what this lesson taught, to hear once more
  List<FWord> get _words {
    final out = <FWord>[];
    for (final p in pages) {
      final w = switch (p) {
        FShow(:final w) || FTone(:final w) || FPict(:final w) || FBuildHan(:final w) => w,
        FMouth() => null,
      };
      if (w != null && !out.any((x) => x.zh == w.zh)) out.add(w);
      if (p is FMouth) out.addAll([p.a, p.b]);
    }
    return out.take(7).toList();
  }

  Widget _end(BuildContext context) {
    final c = app.first;
    // at the start the last page, or a skip, leads to Chapter 1
    final n = skipped ? null : _next, go1 = widget.start && n == null;
    return Stack(
      fit: StackFit.expand,
      children: [
        SunScene(
          key: ValueKey('end$at$skipped'),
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
                    if (!skipped) Positioned(right: 2, top: 4, child: Enter(delay: 260, scale: 1.7, child: Transform.rotate(angle: -.1, child: const GoodSeal(size: 58)))),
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
                  child: Text(skipped ? c.ready1 : c.done(at), textAlign: TextAlign.center, style: F.s(25, w: FontWeight.w700, c: Th.pal(context).fg, h: 1.2, ls: -.3)),
                ),
                const SizedBox(height: 14),
                GoBtn(
                  label: go1 ? c.chapter1 : n != null ? c.next(c.lesson(n).$1) : app.mapc.fromStage0(app.lm.baseLevel().clamp(1, 6)),
                  wide: true,
                  onTap: _onward,
                ),
                if (skipped)
                  Padding(
                    padding: const EdgeInsets.only(top: 18, bottom: 6),
                    child: Text(c.later0, textAlign: TextAlign.center, style: F.s(16, c: Th.pal(context).fg, h: 1.45)),
                  ),
                QuietLink(go1 ? c.toHome : (widget.start ? c.skip : c.enough), onTap: go1 || !widget.start ? _stop : _skip),
              ],
            ),
          ),
          children: [
            if (!skipped) CalmList([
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
        if (!skipped) Positioned.fill(child: IgnorePointer(child: Confetti(key: ValueKey('c$at'), count: Confetti.lessonPieces, seed: at + 3))),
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
    // Huhu stands before his sun; what is written or built stands on plain paper
    if (sun) return CustomPaint(painter: SunBack(Th.pal(context), 150), child: Padding(padding: const EdgeInsets.fromLTRB(12, 8, 12, 8), child: child));
    return Paper(padding: const EdgeInsets.all(18), child: child);
  }
}

/// what Huhu says: hanzi, pinyin and its meaning. A tap says it again
class _Bubble extends StatelessWidget {
  final FWord w;
  final String py;
  final VoidCallback onTap;
  const _Bubble({required this.w, required this.py, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final line = Text(py, style: F.s(20, w: FontWeight.w600, c: p.soft, h: 1.3));
    return Press(
      onTap: onTap,
      scale: .97,
      label: '${app.first.replay}: ${w.zh}, ${w.py}, ${w.mean}',
      child: Container(
        padding: const EdgeInsets.fromLTRB(22, 14, 16, 14),
        decoration: BoxDecoration(color: p.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: p.line, width: 1.2)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FittedBox(fit: BoxFit.scaleDown, child: Text(w.zh, locale: const Locale('zh', 'CN'), style: F.s(46, family: F.hz, w: FontWeight.w700, c: p.fg, h: 1.15))),
                  const SizedBox(height: 4),
                  // one word of pinyin is never cut in the middle (large text, a phone lying down)
                  if (py.contains(' ')) line else FittedBox(fit: BoxFit.scaleDown, child: line),
                  OneWord(w.mean, textAlign: TextAlign.center, style: F.s(17, w: FontWeight.w700, c: p.good, h: 1.35)),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Icon2(I.speaker, size: 26, color: Th.of(context).acc),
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

  /// the pinyin as it is said (ní hǎo): only on the page that tells why
  final bool spoken;
  final VoidCallback onTap;
  const _HuhuSpeaks({required this.w, required this.pose, required this.playing, required this.spoken, required this.onTap});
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
            child: _Bubble(w: w, py: spoken ? w.say ?? w.py : w.py, onTap: onTap),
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
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // the sound is the lesson: large; the character only beside its meaning
                Text(w.py, style: F.s(46, w: FontWeight.w800, c: p.t(w.tone == 5 ? 1 : w.tone), h: 1.15)),
                Text('${w.zh} · ${w.mean}', style: F.s(17, c: p.soft, h: 1.3)),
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
