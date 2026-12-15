/// Room for the keyboard (UI/UX audit round 2, Dec 2026). The shell keeps `resizeToAvoidBottomInset: false` so the
/// painted sky never jumps when the keyboard opens; [KeyboardRoom] instead shrinks only the stage of screens by the
/// keyboard's height, the way a Scaffold that resizes would. Every screen inside then lays out above the keyboard and
/// a focused field scrolls into view on its own, with no padding of its own to add.
///
/// The screens inside see no bottom view inset any more (the room already makes it), so a screen that wants to know
/// whether the keyboard is open reads [KeyboardRoom.inset].
library;

import 'package:flutter/widgets.dart';

class KeyboardRoom extends StatelessWidget {
  final Widget child;
  const KeyboardRoom({super.key, required this.child});

  /// the keyboard's height in logical pixels (0 when closed); outside a room, the view's own inset
  static double inset(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Inset>()?.kb ?? MediaQuery.viewInsetsOf(context).bottom;

  /// a keyboard taller than this counts as open (a floating or split keyboard reports a few pixels)
  static const open = 80.0;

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
