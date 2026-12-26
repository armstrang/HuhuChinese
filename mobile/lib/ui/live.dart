/// A round on its way, the same everywhere (HSK and BCT quiz and cards, grammar practice): one row on top, the question,
/// the answers near the thumb, what follows an answer on the bottom edge. Leaving in the middle asks first.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/app.dart';
import 'answer_room.dart';
import 'glass.dart';
import 'icons.dart';
import 'kit.dart';
import 'motion.dart';
import 'sheet.dart';
import 'sky.dart';
import 'theme.dart';
import 'widgets.dart';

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
Future<void> askLeave(BuildContext context, int left, VoidCallback onLeave) => _ask(context, app.calm.leaveD(left), onLeave);

/// the same question for a way out that does not know what is left (a widget's button)
Future<void> askLeaveBusy(BuildContext context, VoidCallback onLeave) => _ask(context, app.calm.leaveBusy, onLeave);

Future<void> _ask(BuildContext context, String body, VoidCallback onLeave) async {
  final cc = app.calm;
  final go = await openSheet<bool>(
    context,
    name: 'leave',
    (c) => SheetBody(
      title: cc.leaveT,
      children: [
        Text(body, style: F.s(15.5, c: Th.pal(c).fg, h: 1.5)),
        const SizedBox(height: 18),
        MainBtn(cc.leaveStay, wide: true, radius: 28, big: true, fit: true, onTap: () => Navigator.of(c).pop(false)),
        Center(
          child: Press(
            onTap: () => Navigator.of(c).pop(true),
            label: cc.leaveGo,
            child: Hit48(Text(cc.leaveGo, style: F.s(15, w: FontWeight.w800, c: Th.of(c).acc))),
          ),
        ),
      ],
    ),
  );
  if (go == true && context.mounted) onLeave();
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
    return SkyZone(
      child: Compact(
        child: Row(
          children: [
            HopTarget(
              child: RoundBtn(icon: I.close, onTap: onClose, label: '${app.t.back}, $title'),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ExcludeSemantics(
                // a long round (50, 100): one line that fills; a mark a question would be thinner than a hair
                child: n > 30
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: Container(
                          height: 4,
                          color: pk.fg.withValues(alpha: .22),
                          alignment: AlignmentDirectional.centerStart,
                          child: AnimatedFractionallySizedBox(
                            duration: motion(context, MD.base),
                            widthFactor: (at / n).clamp(0.0, 1.0),
                            heightFactor: 1,
                            child: ColoredBox(color: p.sky.goldBar),
                          ),
                        ),
                      )
                    : Row(
                  children: [
                    for (var k = 0; k < n; k++) ...[
                      if (k > 0) SizedBox(width: n > 12 ? 2 : 4),
                      Expanded(
                        child: AnimatedContainer(
                          duration: motion(context, MD.base),
                          height: 4,
                          decoration: BoxDecoration(
                            color: switch (marks[k]) {
                              true => p.sky.goldBar,
                              // (a dark painting over a light page: its accent would sink into it)
                              false => !p.dark && pk.fg != p.fg ? pk.fg : p.sky.primary,
                              _ => pk.fg.withValues(alpha: k == i ? .5 : .22),
                            },
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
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
      ? Glass(solid: true, radius: 28, padding: const EdgeInsets.fromLTRB(20, 22, 20, 22), child: widget.prompt)
      // a soft light of paper behind it keeps it readable on every painting
      : CustomPaint(
          painter: PaperLight(bg, inside: inside),
          child: Padding(
            padding: EdgeInsets.fromLTRB(widget.near ? 4 : 0, inside ? 26 : top, widget.near ? 4 : 0, widget.near ? 12 : (inside ? 26 : top)),
            child: widget.prompt,
          ),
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
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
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
                ),
              );
            },
          ),
        ),
        ?foot,
      ],
    );
  }
}

/// what follows an answer, on the bottom edge: [lines] over one button
class LiveSheet extends StatelessWidget {
  final List<Widget> lines;
  final Widget button;
  const LiveSheet({super.key, required this.lines, required this.button});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * (lowRoom(context) ? .84 : .56)),
    child: Enter(
      dy: 24,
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

/// a soft oval of the page's own colour behind words written on the painting: no edge, no card
class PaperLight extends CustomPainter {
  final Color c;

  /// it ends inside its box (a pane that cuts what stands over its edge)
  final bool inside;
  const PaperLight(this.c, {this.inside = false});
  @override
  void paint(Canvas canvas, Size s) {
    // (a wide screen: a smaller oval, so it stays a light and never looks like a cloud)
    final w = s.width * (inside || s.width > 460 ? .5 : .62), h = s.height * (inside ? .5 : .74);
    if (w <= 0 || h <= 0) return;
    canvas
      ..save()
      ..translate(s.width / 2, s.height / 2)
      ..scale(1, h / w);
    canvas.drawCircle(
      Offset.zero,
      w,
      Paint()
        ..shader = RadialGradient(
          colors: [c, c.withValues(alpha: .9), c.withValues(alpha: .55), c.withValues(alpha: 0)],
          stops: const [0, .5, .72, 1],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: w)),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(PaperLight o) => o.c != c || o.inside != inside;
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
  late final _a = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) widget.onDone();
    })
    ..forward();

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
      child: Row(
        children: [
          Semantics(
            liveRegion: true,
            child: Text(app.t.fbRight, style: F.s(17, w: FontWeight.w800, c: p.good)),
          ),
          const SizedBox(width: 14),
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
          const SizedBox(width: 14),
          Flexible(
            flex: 0,
            child: Text(app.calm.quizHold, style: F.s(14, c: p.soft)),
          ),
        ],
      ),
    );
  }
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
