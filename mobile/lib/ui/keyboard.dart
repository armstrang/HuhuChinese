/// Room for the keyboard (UI/UX audit round 2, Dec 2026). The shell keeps `resizeToAvoidBottomInset: false` so the
/// painted sky never jumps when the keyboard opens; [KeyboardRoom] instead shrinks only the stage of screens by the
/// keyboard's height, the way a Scaffold that resizes would. Every screen inside then lays out above the keyboard and
/// a focused field scrolls into view on its own, with no padding of its own to add.
///
/// The screens inside see no bottom view inset any more (the room already makes it), so a screen that wants to know
/// whether the keyboard is open reads [KeyboardRoom.inset].
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'answer_room.dart' show HillsUnder;
import 'live.dart' show lowRoom;

class KeyboardRoom extends StatelessWidget {
  final Widget child;
  const KeyboardRoom({super.key, required this.child});

  /// the keyboard's height in logical pixels (0 when closed); outside a room, the view's own inset
  static double inset(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Inset>()?.kb ?? MediaQuery.viewInsetsOf(context).bottom;

  /// a keyboard taller than this counts as open (a floating or split keyboard reports a few pixels)
  static const open = 80.0;

  /// typing with little room above the keyboard (a small phone, any phone lying down): the page is what is asked and the
  /// field ([TypeTight]), the rest comes back when the keyboard closes
  static bool tight(BuildContext context) {
    final kb = inset(context);
    return kb > open && MediaQuery.sizeOf(context).height - kb < 520;
  }

  @override
  Widget build(BuildContext context) {
    final kb = MediaQuery.viewInsetsOf(context).bottom;
    return _Inset(
      kb: kb,
      child: Padding(
        // the OS animates the inset itself, so the room follows it frame by frame with no animation of its own
        padding: EdgeInsets.only(bottom: kb),
        child: MediaQuery.removeViewInsets(context: context, removeBottom: true, child: child),
      ),
    );
  }
}

class _Inset extends InheritedWidget {
  final double kb;
  const _Inset({required this.kb, required super.child});
  @override
  bool updateShouldNotify(_Inset old) => old.kb != kb;
}

/// how far a focused text field keeps clear of the keyboard's top edge, so the button under it shows too
const fieldScrollPadding = EdgeInsets.fromLTRB(20, 20, 20, 120);

/// a question that is typed, in the little room above the keyboard: what is asked stands whole over the field (beside it
/// on a phone lying down) and gets smaller before anything of it hides; only [rest] (help, "don't know") scrolls.
/// The keyboard opens by itself there and a test's clock runs, so the learner must not have to look for the word (D4,
/// 29 Dec 2026). The field needs a [GlobalKey]: it moves here from the usual page and must keep the keyboard
class TypeTight extends StatelessWidget {
  final Widget prompt, field;
  final List<Widget> rest;
  const TypeTight({super.key, required this.prompt, required this.field, required this.rest});

  /// the field is in sight anyway: nothing scrolls for it
  static const pad = EdgeInsets.all(4);

  @override
  Widget build(BuildContext context) {
    final low = lowRoom(context);
    Widget asked(double w, double h) => ConstrainedBox(
      constraints: BoxConstraints(maxHeight: h),
      child: FittedBox(fit: BoxFit.scaleDown, child: SizedBox(width: w, child: HillsUnder(child: prompt))),
    );
    final more = Expanded(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 4, bottom: 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rest),
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: LayoutBuilder(
        builder: (c, bc) => low
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: LayoutBuilder(builder: (c, half) => Center(child: asked(half.maxWidth, half.maxHeight))),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [field, more])),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [asked(bc.maxWidth, math.max(40, math.min(bc.maxHeight - 72, bc.maxHeight * .6))), const SizedBox(height: 10), field, more],
              ),
      ),
    );
  }
}
