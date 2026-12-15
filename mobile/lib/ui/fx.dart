/// Visual effects (glass.js): the frame watcher that steps "automatic" down to light effects once when screen changes
/// keep running slowly on this phone. (The v14 painted sky replaced the drifting light.)
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../app/app.dart';

/// a touch anywhere wakes the ambient qi clock (Shell's Listener bumps it)
final fxWake = ValueNotifier<int>(0);

/// An endless decoration loop (Home's breathing circle, the breakthrough glow) that sleeps like the qi field: it runs
/// while wanted and stops [idleAfter] after the last touch, resting at [rest]; a touch starts it again. Without this
/// a phone left on Home kept drawing 60 frames a second (audit a9b0d80, R4).
class IdleLoop {
  IdleLoop(this.c, {this.reverse = false, this.rest = .5}) {
    fxWake.addListener(_wake);
  }
  final AnimationController c;
  final bool reverse;
  final double rest;
  static Duration idleAfter = const Duration(seconds: 90);
  bool _want = false;
  Timer? _sleep;

  /// call from build or didChangeDependencies: on = the loop should play now
  void want(bool on) {
    _want = on;
    if (on) {
      _wake();
    } else {
      _sleep?.cancel();
      _sleep = null;
      if (c.isAnimating) c.stop();
    }
  }

  void _wake() {
    if (!_want) return;
    if (!c.isAnimating) reverse ? c.repeat(reverse: true) : c.repeat();
    _sleep?.cancel();
    _sleep = Timer(idleAfter, _rest);
  }

  void _rest() {
    _sleep = null;
    if (c.isAnimating) c.stop();
    c.value = rest;
  }

  void dispose() {
    _sleep?.cancel();
    fxWake.removeListener(_wake);
  }
}

// ---------------------------------------------------------------- the frame watcher
final _fw = (spans: <double>[], n: <int>[0], done: <bool>[false]);

/// round 7: off under `flutter test`, where frames include writing the screenshots (seconds on a slow CI machine):
/// it stepped the effects down halfway through a test and its toast lay over the button being tapped. A test of
/// the watcher itself turns it on.
bool watchFramesInTests = false;

/// called on every screen change: watches the frames of the next 320 ms
void watchFrames() {
  if (App.underTest && !watchFramesInTests) return;
  if (_fw.done[0] || app.fxPref != 'auto' || app.fx == 'low' || app.fxDown) return;
  final start = DateTime.now();
  late final TimingsCallback cb;
  cb = (List<FrameTiming> ts) {
    for (final f in ts) {
      _fw.spans.add(f.totalSpan.inMicroseconds / 1000);
    }
    if (DateTime.now().difference(start).inMilliseconds < 320) return;
    SchedulerBinding.instance.removeTimingsCallback(cb);
    if (++_fw.n[0] >= 4 && _fw.spans.length >= 30) {
      final s = [..._fw.spans]..sort();
      if (s[s.length >> 1] > 30) {
        _fw.done[0] = true;
        app.fxDown = true;
        app.store.set('xc_fxd', 1);
        app.changed();
        app.toast(app.t.fxDown);
      } else if (_fw.n[0] >= 12) {
        _fw.done[0] = true; // it ran well: stop watching for this session
      }
    }
  };
  SchedulerBinding.instance.addTimingsCallback(cb);
}
