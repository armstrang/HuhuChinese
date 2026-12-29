/// A row of choices with a glass lens under the chosen one (the HSK pickers and the tab bar, glass.js makeLens):
/// the lens slides with a little stretch when the choice changes, and can be dragged along the row; letting go
/// over another choice picks it.
library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'motion.dart' show calmOf;
import '../app/haptics.dart';


class LensRow extends StatefulWidget {
  final int count;
  final int selected;
  final ValueChanged<int> onSelect;
  final Widget Function(BuildContext c, int i, bool on) item;

  /// the width of each item for a chosen index (default: all equal)
  final List<double> Function(double total, int sel)? widths;
  final Widget Function(BuildContext c, int sel, bool drag) lens;
  final double height;
  final EdgeInsets padding;

  /// where a swipe of the pages stands, in this row's own steps (−1 = no swipe): the lens slides under the finger with
  /// them and the words change colour as it passes; past the last choice it fades away
  final ValueListenable<double>? pos;
  const LensRow({
    super.key,
    required this.count,
    required this.selected,
    required this.onSelect,
    required this.item,
    required this.lens,
    this.widths,
    this.height = 56,
    this.padding = const EdgeInsets.all(4),
    this.pos,
  });

  @override
  State<LensRow> createState() => _LensRowState();
}

class _LensRowState extends State<LensRow> with SingleTickerProviderStateMixin {
  late final AnimationController _a = AnimationController(vsync: this, duration: const Duration(milliseconds: 380));
  int _from = 0, _to = 0;
  double? _dragL; // the lens's left edge while dragged
  double _dragStart = 0, _x0 = 0;
  bool _moved = false;
  double _fromLeft = 0; // where the lens started this move (after a drag: where it was let go)
  bool _fromDrag = false;
  Timer? _dragTimer;
  // where the lens stands this frame: a new choice in the middle of its way starts from there
  double _now = 0;
  // where a swipe of the pages holds the lens, and where it let go of it
  double? _at, _left;

  void _onPos() {
    final v = widget.pos!.value;
    if (v < 0 && _at == null) return;
    setState(() {
      _left = v < 0 ? _at : null;
      _at = v < 0 ? null : v;
    });
  }

  @override
  void initState() {
    super.initState();
    _from = _to = widget.selected;
    _a.value = 1;
    widget.pos?.addListener(_onPos);
  }

  @override
  void didUpdateWidget(LensRow o) {
    super.didUpdateWidget(o);
    if (o.pos != widget.pos) {
      o.pos?.removeListener(_onPos);
      widget.pos?.addListener(_onPos);
    }
    if (o.count != widget.count) {
      final maxI = widget.count - 1;
      if (_from > maxI) _from = maxI;
      if (_to > maxI) _to = maxI;
    }
    if (widget.selected != _to) {
      if (_a.isAnimating && _to >= 0) {
        _fromLeft = _now;
        _fromDrag = true;
        _dragTimer?.cancel();
      } else if (_dragTimer?.isActive != true) {
        _fromDrag = false;
      }
      _from = _to;
      _to = widget.selected;
      // the pages carried it there: it stands where it is
      final there = _left != null && (_left! - _to).abs() < .5;
      _left = null;
      if (there) {
        _from = _to;
        _a.value = 1;
      } else if (calmOf(context)) {
        _a.value = 1;
      } else {
        _a.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _dragTimer?.cancel();
    widget.pos?.removeListener(_onPos);
    _a.dispose();
    super.dispose();
  }

  List<double> _w(double total, int sel) => widget.count <= 0
      ? const []
      : (widget.widths?.call(total, sel) ?? List.filled(widget.count, total / widget.count));

  (double, double) _rect(List<double> w, int i) {
    if (i < 0 || i >= w.length) return (0, 0);
    var l = 0.0;
    for (var k = 0; k < i; k++) {
      l += w[k];
    }
    return (l, w[i]);
  }

  int _nearest(List<double> w, double center) {
    var best = 0;
    var bd = double.infinity, x = 0.0;
    for (var k = 0; k < w.length; k++) {
      final m = x + w[k] / 2;
      if ((m - center).abs() < bd) {
        bd = (m - center).abs();
        best = k;
      }
      x += w[k];
    }
    return best;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.count <= 0) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (c, bc) {
        final total = math.max(0.0, bc.maxWidth - widget.padding.horizontal);
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onHorizontalDragStart: (d) {
            if (_to < 0) return;
            _dragTimer?.cancel();
            _fromDrag = false;
            final w = _w(total, _to);
            _dragStart = _rect(w, _to).$1;
            _x0 = d.localPosition.dx;
            _moved = false;
          },
          onHorizontalDragUpdate: (d) {
            final dx = d.localPosition.dx - _x0;
            if (_to < 0 || (!_moved && dx.abs() < 7)) return;
            _moved = true;
            final w = _w(total, _to);
            if (_to >= w.length) return;
            final lw = w[_to];
            setState(() => _dragL = (_dragStart + dx).clamp(0.0, math.max(0.0, total - lw)));
          },
          onHorizontalDragEnd: (d) => _end(total, vx: d.velocity.pixelsPerSecond.dx),
          onHorizontalDragCancel: () => _end(total),
          child: AnimatedBuilder(
            animation: _a,
            builder: (c, _) {
              final t = _a.value;
              final e = const Cubic(.3, 1.2, .5, 1).transform(t);
              final wFrom = _w(total, _from), wTo = _w(total, _to);
              final w = [for (var k = 0; k < widget.count; k++) ui.lerpDouble(wFrom[k], wTo[k], Curves.easeOutCubic.transform(t))!];
              final rTo = _rect(wTo, _to);
              final rFrom = _from < 0
                  ? rTo
                  : (_fromDrag ? (_fromLeft, _from < wFrom.length ? wFrom[_from] : rTo.$2) : _rect(wFrom, _from));
              double left, width;
              if (_dragL != null && _to >= 0 && _to < wTo.length) {
                left = _dragL!;
                width = wTo[_to];
              } else {
                left = ui.lerpDouble(rFrom.$1, rTo.$1, e)!;
                width = ui.lerpDouble(rFrom.$2, rTo.$2, e)!;
              }
              _now = left;
              // the stretch of a moving drop: wider and flatter half-way
              final bump = _dragL != null ? 1.0 : math.sin(math.pi * (t / .9).clamp(0, 1)) * (_from == _to && !_fromDrag ? 0 : 1);
              var sx = _dragL != null ? 1.1 : 1 + .18 * bump, sy = _dragL != null ? 1.16 : 1 - .1 * bump;
              final at = _at;
              var seen = _to >= 0 ? 1.0 : 0.0;
              if (at != null) {
                final last = widget.count - 1, x = at.clamp(0.0, last.toDouble());
                final a = _rect(w, x.floor()), b = _rect(w, x.ceil());
                left = ui.lerpDouble(a.$1, b.$1, x - x.floor())!;
                width = ui.lerpDouble(a.$2, b.$2, x - x.floor())!;
                seen = (1 - (at - last)).clamp(0.0, 1.0);
                sx = sy = 1;
              }
              return SizedBox(
                height: widget.height,
                child: Padding(
                  padding: widget.padding,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      if (seen > 0)
                        Positioned(
                          left: left,
                          width: width,
                          top: 0,
                          bottom: 0,
                          child: Opacity(
                            opacity: seen,
                            child: Transform(
                              alignment: Alignment.center,
                              transform: Matrix4.diagonal3Values(sx, sy, 1),
                              child: widget.lens(c, at == null ? _to : at.round().clamp(0, widget.count - 1), _dragL != null),
                            ),
                          ),
                        ),
                      Row(
                        children: [
                          for (var k = 0; k < widget.count; k++)
                            SizedBox(
                              width: w[k],
                              height: double.infinity,
                              child: widget.item(c, k, at == null ? k == _to : (at - k).abs() < .5),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _end(double total, {double vx = 0}) {
    if (_dragL == null) return;
    final w = _w(total, _to);
    final c = _dragL! + w[_to] / 2;
    var best = _nearest(w, c);
    // Respect crisp horizontal flings even when the finger stops slightly before midpoint.
    if (best == _to && vx.abs() > 380) {
      best = (_to + (vx > 0 ? 1 : -1)).clamp(0, widget.count - 1);
    }
    _fromLeft = _dragL!;
    _fromDrag = true;
    setState(() => _dragL = null);
    if (best != _to) {
      Hx.tick();
      widget.onSelect(best);
    } else {
      _from = _to;
      if (calmOf(context)) {
        _a.value = 1;
      } else {
        _a.forward(from: 0);
      }
    }
    _dragTimer?.cancel();
    _dragTimer = Timer(const Duration(milliseconds: 400), () {
      if (mounted) _fromDrag = false;
    });
  }
}
