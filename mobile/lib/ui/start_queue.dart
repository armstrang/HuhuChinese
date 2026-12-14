// Audit 14 Dec (I11): the asks a start makes (the gate rite, the tour or what's new, new rewards, an exam's result)
// open one at a time. Each waits until no sheet or dialog is open, in the order it was asked, and a short pause
// after the last one closed. Only short one-shot timers: nothing ticks while an ask waits for a sheet to close.
import 'dart:async';
import 'package:flutter/widgets.dart';
import 'shell.dart' show navKey;

class _Ask {
  _Ask(this.open);
  final void Function(BuildContext c) open;
  bool due = false;
}

final _asks = <_Ask>[];
bool _calm = true;
Timer? _calmT;

/// How long after a sheet closes the next ask may open.
const startAskGap = Duration(milliseconds: 600);

/// Opens [open] [after] from now, once no sheet or dialog is open and every earlier ask has had its turn.
/// [open] checks its own conditions (Home showing, still due) and may open nothing.
void startAsk(Duration after, void Function(BuildContext c) open) {
  final a = _Ask(open);
  _asks.add(a);
  Timer(after, () {
    a.due = true;
    _pump();
  });
}

/// Asks still waiting (tests).
int get startAsksWaiting => _asks.length;

void _pump() {
  if (_asks.isEmpty || !_calm) return;
  final st = navKey.currentState;
  final c = navKey.currentContext;
  // no navigator, or a sheet or dialog is open: wait (startAskObserver pumps again when a route closes)
  if (st == null || c == null || !c.mounted || st.canPop()) return;
  final a = _asks.first;
  if (!a.due) return; // its own timer pumps again
  _asks.removeAt(0);
  a.open(c);
  // what it opened (if anything) holds the next one; otherwise the next one may follow at once
  if (_asks.isNotEmpty) scheduleMicrotask(_pump);
}

class _StartAskObserver extends NavigatorObserver {
  void _closed() {
    if (_asks.isEmpty) return;
    _calm = false;
    _calmT?.cancel();
    _calmT = Timer(startAskGap, () {
      _calm = true;
      _pump();
    });
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => _closed();

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) => _closed();
}

/// In MaterialApp.navigatorObservers.
final startAskObserver = _StartAskObserver();
