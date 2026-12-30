/// A round on its way, the same everywhere (HSK and BCT quiz and cards, grammar practice): one row on top, the question,
/// the answers near the thumb, what follows an answer on the bottom edge. Leaving in the middle asks first.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/app.dart';
import 'answer_room.dart';
import 'calm_kit.dart' show QuietLink;
import 'glass.dart';
import 'icons.dart';
import 'kit.dart';
import 'motion.dart';
import 'sheet.dart';
import 'sky.dart';
import 'theme.dart';
import 'turn.dart';
import 'widgets.dart' show textWidth;

/// a round that runs inside another screen (BCT on Home, grammar practice): that screen's name, else null
final liveIn = ValueNotifier<String?>(null);

bool liveOn(String screen) => liveIn.value == screen;

/// called from the screen's build: [on] = a round runs there. The tab bar steps aside and the painting rests low and
/// bare behind the question.
void syncLive(State s, String screen, bool on) {
  if (liveOn(screen) == on || app.screen != screen) return;
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!s.mounted || app.screen != screen || liveOn(screen) == on) return;
    _setLive(on ? screen : null, calm: calmOf(s.context));
  });
}

/// the screen is going away
void dropLive(String screen) {
  if (!liveOn(screen)) return;
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!liveOn(screen)) return;
    liveIn.value = null;
    sky.bare.value = SkyCtl.bareOf(app.screen);
    sky.m.jump(SkyCtl.modeOf(app.screen));
    app.changed();
  });
}

void _setLive(String? screen, {required bool calm}) {
  liveIn.value = screen;
  sky.bare.value = screen != null || SkyCtl.bareOf(app.screen);
  sky.m.to(screen != null ? 1 : SkyCtl.modeOf(app.screen), Spr.glide, calm: calm);
  app.changed();
}

/// a phone lying on its side: the question and its answers stand side by side
bool lowRoom(BuildContext context) {
  final s = MediaQuery.sizeOf(context);
  return s.height < 500 && s.width > 560;
}

double liveWidth(BuildContext context) => lowRoom(context) ? 860 : 640;

/// "Leave this round?" with what is still open; the answers given are kept either way
Future<void> askLeave(BuildContext context, int left, VoidCallback onLeave) => askStop(context, body: app.calm.leaveD(left), onLeave: onLeave);

/// the same question for a way out that does not know what is left (a widget's button)
Future<void> askLeaveBusy(BuildContext context, VoidCallback onLeave) => askStop(
  context,
  // a simulation waits half-way on the Tests page: nothing of it is lost
  body: app.screen == 'paper' && !app.paperRound ? app.pap.leaveD : app.calm.leaveBusy,
  onLeave: onLeave,
);

/// the one question before something unfinished is left: staying is the button, leaving the quiet line under it. Says
/// whether it was left
Future<bool> askStop(BuildContext context, {String? title, required String body, String? stay, String? go, VoidCallback? onLeave}) async {
  final cc = app.calm;
  final stayL = stay ?? cc.leaveStay, goL = go ?? cc.leaveGo;
  final left = await openSheet<bool>(
    context,
    name: 'leave',
    (c) => SheetBody(
      title: title ?? cc.leaveT,
      children: [
        Text(body, style: F.s(16, c: Th.pal(c).fg, h: 1.45)),
        const SizedBox(height: 18),
        GoBtn(label: stayL, wide: true, onTap: () => Navigator.of(c).pop(false)),
        QuietLink(goL, onTap: () => Navigator.of(c).pop(true)),
      ],
    ),
  );
  if (left != true) return false;
  if (context.mounted) onLeave?.call();
  return true;
}

/// the one row over a round: leave, a segment per item, the count, one more button
class LiveHead extends StatelessWidget {
  /// per item: true right, false wrong, null not answered yet
  final List<bool?> marks;
  final int i;
  final String title;
  final VoidCallback onClose;
  final Widget? trailing;
  const LiveHead({
    super.key,
    required this.marks,
    required this.i,
    required this.title,
    required this.onClose,
    this.trailing,
  });
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final pk = skyInkOf(context);
    final n = marks.length;
    final at = math.min(i + 1, n);
    // what is done has the ground's colour, a miss the same colour lighter (red and green are only for right and wrong);
    // on a dark painting over a light page the accent would sink, so it is the sky's ink
    final done = !p.dark && pk.fg != p.fg ? pk.fg : p.sky.primary;
    return SkyZone(
      child: Compact(
        child: Row(
          children: [
            HopTarget(
              child: RoundBtn(icon: I.close, onTap: onClose, label: '${app.t.back}, $title'),
            ),
            const SizedBox(width: 10),
            Expanded(
              // a long round (50, 100): one line that fills; a mark a question would be thinner than a hair
              child: n > 30
                  ? Steps([at / n], on: done, off: pk.fg.withValues(alpha: .2))
                  : Steps(
                      [for (var k = 0; k < n; k++) marks[k] != null ? 1.0 : (k == i ? .5 : 0.0)],
                      missed: {for (var k = 0; k < n; k++) if (marks[k] == false) k},
                      on: done,
                      off: pk.fg.withValues(alpha: .2),
                    ),
            ),
            const SizedBox(width: 12),
            Semantics(
              label: app.t.qN(at, n),
              excludeSemantics: true,
              child: Text('$at/$n', style: F.s(15, w: FontWeight.w800, c: pk.fg, feat: F.tab)),
            ),
            if (trailing != null) ...[const SizedBox(width: 4), trailing!] else const SizedBox(width: 6),
          ],
        ),
      ),
    );
  }
}

/// the frame of a round: head, then its page
class LiveFrame extends StatelessWidget {
  final Widget head, child;
  const LiveFrame({super.key, required this.head, required this.child});
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top + 10),
    child: Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: liveWidth(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: head,
            ),
            Expanded(child: child),
          ],
        ),
      ),
    ),
  );
}

/// the question fills the top, the answers sit low, [foot] stands on the bottom edge, so nothing scrolls away and Next
/// never moves. On a big screen the two stay together; on a phone lying down they stand side by side.
class LiveFit extends StatefulWidget {
  final Widget prompt;
  final List<Widget> answers;
  final Widget? foot;

  /// the prompt in a card (typing, putting in order), else straight on the page
  final bool boxed;

  /// the prompt is read (a meaning, a sentence): at the left, and right over the answers that stay once it is answered;
  /// else one big word or a sound in the middle
  final bool near;

  /// how many answer rows grow with the page ([tile] = two tiles a row), and what else stands with them (answer_room.dart)
  final int rows;
  final bool tile;
  final double extra;

  /// the answers keep their size with a [foot] under them (nothing moves once it is answered)
  final bool keep;
  const LiveFit({
    super.key,
    required this.prompt,
    required this.answers,
    this.foot,
    this.boxed = false,
    this.near = false,
    this.rows = 0,
    this.tile = false,
    this.extra = 0,
    this.keep = false,
  });
  @override
  State<LiveFit> createState() => _LiveFitState();
}

class _LiveFitState extends State<LiveFit> {
  bool _scrolled = false;

  Widget _ask(Color bg, {bool inside = false, double top = 26}) => widget.boxed
      ? Glass(solid: true, radius: 24, padding: const EdgeInsets.fromLTRB(20, 22, 20, 22), child: widget.prompt)
      : Padding(
          padding: EdgeInsets.fromLTRB(widget.near ? 4 : 0, inside ? 26 : top, widget.near ? 4 : 0, widget.near ? 12 : (inside ? 26 : top)),
          child: widget.prompt,
        );

  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final foot = widget.foot;
    // an answered question makes room for what follows it
    final grow = foot == null || widget.keep;
    final pad = MediaQuery.paddingOf(context).bottom;
    final end = foot != null ? 14.0 : pad + 22;
    final answers = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: widget.answers);
    if (lowRoom(context)) {
      Widget pane(Widget w) => LayoutBuilder(
        builder: (c, bc) => SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(16, 10, 16, pad + 14),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: math.max(0, bc.maxHeight - 24 - pad)),
            child: Center(child: w),
          ),
        ),
      );
      // an answered question and its two answers (right, picked) stand whole beside what follows: the question's words
      // give way, nothing hangs over the edge
      final whole = foot != null && !widget.boxed && !widget.keep && MediaQuery.textScalerOf(context).scale(1) <= 1.3;
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (whole)
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 8, 16, pad + 14),
                child: LayoutBuilder(
                  builder: (c, bc) => Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: SizedBox(width: bc.maxWidth, child: Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: widget.prompt)),
                        ),
                      ),
                      const SizedBox(height: 6),
                      // (more answers than fit beside each other slide; some of the question always stays over them)
                      ConstrainedBox(
                        constraints: BoxConstraints(maxHeight: math.max(48, bc.maxHeight - 64)),
                        child: SingleChildScrollView(child: answers),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else Expanded(
            child: pane(
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [_ask(p.bg, inside: true), if (foot != null) ...[const SizedBox(height: 10), answers]],
              ),
            ),
          ),
          Expanded(child: foot != null ? Align(alignment: Alignment.bottomCenter, child: foot) : pane(answers)),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (c, bc) {
              final room = math.max(0.0, bc.maxHeight - 12 - end);
              final tall = room > 820;
              return NotificationListener<ScrollNotification>(
                onNotification: (x) {
                  final on = x.metrics.pixels > 1;
                  if (on != _scrolled) setState(() => _scrolled = on);
                  return false;
                },
                child: ClipRect(
                  clipper: const _OverFoot(),
                  child: SingleChildScrollView(
                  // the light behind the words has no edge of its own; once the page scrolls it stays under the head
                  clipBehavior: _scrolled ? Clip.hardEdge : Clip.none,
                  padding: EdgeInsets.fromLTRB(16, 12, 16, end),
                  child: AskPage(
                    room: room,
                    near: widget.near && !grow,
                    together: tall ? 56 : null,
                    rows: grow ? widget.rows : 0,
                    tile: widget.tile,
                    extra: widget.extra + 16,
                    prompt: _ask(p.bg, top: room < 560 ? 8 : 26),
                    answers: Padding(padding: const EdgeInsets.only(top: 16), child: answers),
                  ),
                )),
              );
            },
          ),
        ),
        ?foot,
      ],
    );
  }
}

/// what is longer than its room ends over what stands at the bottom, also while nothing has scrolled yet (the sides and the
/// top stay open: the light behind the words has no edge)
class _OverFoot extends CustomClipper<Rect> {
  const _OverFoot();
  @override
  Rect getClip(Size size) => Rect.fromLTRB(-400, -400, size.width + 400, size.height);
  @override
  bool shouldReclip(_OverFoot o) => false;
}

/// what follows an answer, on the bottom edge: [lines] over one button
class LiveSheet extends StatelessWidget {
  final List<Widget> lines;
  final Widget button;
  const LiveSheet({super.key, required this.lines, required this.button});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * (lowRoom(context) ? .84 : .56)),
    child: ComeUp(
      child: BottomPaper(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SingleChildScrollView(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: lines),
              ),
            ),
            const SizedBox(height: 14),
            button,
          ],
        ),
      ),
    ),
  );
}

/// tests switch the quiz's own way on off (a timer would answer for them)
bool quizAutoOn = true;

/// a right answer: a line that fills in 1.5 s, then the next question; a touch anywhere keeps the page
class AutoNext extends StatefulWidget {
  final VoidCallback onDone;
  const AutoNext({super.key, required this.onDone});
  @override
  State<AutoNext> createState() => _AutoNextState();
}

class _AutoNextState extends State<AutoNext> with SingleTickerProviderStateMixin {
  // (time to look at the answer, not an effect: with the phone's animations off it still lasts its second and a half)
  late final _a = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500), animationBehavior: AnimationBehavior.preserve)
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) widget.onDone();
    })
    ..forward();

  @override
  void initState() {
    super.initState();
    _a.value; // (it starts here, whether its line is drawn or not)
  }

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 6, 20, MediaQuery.paddingOf(context).bottom + 24),
      child: LayoutBuilder(builder: (context, room) {
        final hold = F.s(14, c: p.soft), right = F.s(17, w: FontWeight.w800, c: p.good);
        // large text in a narrow half: the two texts need the room of the line between them
        final bar = textWidth(context, app.t.fbRight, right) + textWidth(context, app.calm.quizHold, hold) + 60 < room.maxWidth;
        return Row(
        children: [
          Semantics(
            liveRegion: true,
            child: Text(app.t.fbRight, style: right),
          ),
          const SizedBox(width: 14),
          if (bar)
            Expanded(
            child: AnimatedBuilder(
              animation: _a,
              builder: (c, _) => ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: SizedBox(
                  height: 4,
                  child: Stack(
                    children: [
                      Positioned.fill(child: ColoredBox(color: p.fgA(.12))),
                      FractionallySizedBox(
                        widthFactor: _a.value,
                        heightFactor: 1,
                        child: ColoredBox(color: p.good),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (bar) const SizedBox(width: 14),
          bar ? Text(app.calm.quizHold, style: hold) : Expanded(child: Text(app.calm.quizHold, textAlign: TextAlign.end, style: hold)),
        ],
        );
      }),
    );
  }
}


/// Kenali's fast mode (Josh, 30 Dec 2026: learners who only want to refresh their words): in the head of the round, filled while on
class FastBtn extends StatelessWidget {
  const FastBtn({super.key});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context), on = app.quizFast;
    void flip() {
      app.quizFast = !on;
      app.saveUI();
      app.toast(on ? app.calm.fastOff : app.calm.fastOn, 2000, 'fast');
      app.changed();
    }

    return Semantics(
      toggled: on,
      child: RoundBtn(
        onTap: flip,
        label: app.calm.fast,
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(shape: BoxShape.circle, color: on ? p.pick : null),
          child: Icon2(I.fast, size: 20, color: on ? p.onPick : (p.paper ?? p).fg, width: 2.3),
        ),
      ),
    );
  }
}

/// goes on by itself while [on]: a right answer is seen for a moment, after a miss there is time to read the right one
class FastNext extends StatefulWidget {
  final bool on, ok;
  final VoidCallback onDone;
  final Widget child;
  const FastNext({super.key, required this.on, required this.ok, required this.onDone, required this.child});
  static const right = Duration(milliseconds: 350), miss = Duration(milliseconds: 1200);
  @override
  State<FastNext> createState() => _FastNextState();
}

class _FastNextState extends State<FastNext> {
  Timer? _t;

  void _set() {
    _t?.cancel();
    _t = widget.on ? Timer(widget.ok ? FastNext.right : FastNext.miss, () => mounted ? widget.onDone() : null) : null;
  }

  @override
  void initState() {
    super.initState();
    _set();
  }

  @override
  void didUpdateWidget(FastNext old) {
    super.didUpdateWidget(old);
    if (old.on != widget.on) _set();
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// "Leave the test?" is open over a question whose clock stands still
final testHidden = ValueNotifier<bool>(false);

/// a test's question: not to be read while its clock waits for that answer, or a timed test could be paused to think
/// (audit, 26 Dec 2026). It keeps its place and its state.
class HiddenWhileAsked extends StatelessWidget {
  final Widget child;
  const HiddenWhileAsked({super.key, required this.child});
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: testHidden,
    builder: (_, hidden, c) =>
        Visibility(visible: !hidden, maintainState: true, maintainAnimation: true, maintainSize: true, child: c!),
    child: child,
  );
}
