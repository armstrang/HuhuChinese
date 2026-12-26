/// A row of choices with a glass lens under the chosen one (the HSK pickers and the tab bar, glass.js makeLens):
/// the lens slides with a little stretch when the choice changes, and can be dragged along the row; letting go
/// over another choice picks it.
library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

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

  @override
  void initState() {
    super.initState();
    _from = _to = widget.selected;
    _a.value = 1;
  }

  @override
  void didUpdateWidget(LensRow o) {
    super.didUpdateWidget(o);
    if (widget.selected != _to) {
      _from = _to;
      _to = widget.selected;
      if (calmOf(context)) {
        _a.value = 1;
      } else {
        _a.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _dragTimer?.cancel();
    _a.dispose();
    super.dispose();
  }

  List<double> _w(double total, int sel) =>
      widget.widths?.call(total, sel) ?? List.filled(widget.count, total / widget.count);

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
    return LayoutBuilder(
      builder: (c, bc) {
        final total = bc.maxWidth - widget.padding.horizontal;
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
            final lw = w[_to];
            setState(() => _dragL = (_dragStart + dx).clamp(0, total - lw));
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
              final rFrom = _from < 0 ? rTo : (_fromDrag ? (_fromLeft, wFrom[_from]) : _rect(wFrom, _from));
              double left, width;
              if (_dragL != null && _to >= 0) {
                left = _dragL!;
                width = wTo[_to];
              } else {
                left = ui.lerpDouble(rFrom.$1, rTo.$1, e)!;
                width = ui.lerpDouble(rFrom.$2, rTo.$2, e)!;
              }
              // the stretch of a moving drop: wider and flatter half-way
              final bump = _dragL != null ? 1.0 : math.sin(math.pi * (t / .9).clamp(0, 1)) * (_from == _to && !_fromDrag ? 0 : 1);
              final sx = _dragL != null ? 1.1 : 1 + .18 * bump, sy = _dragL != null ? 1.16 : 1 - .1 * bump;
              return SizedBox(
                height: widget.height,
                child: Padding(
                  padding: widget.padding,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      if (_to >= 0)
                        Positioned(
                          left: left,
                          width: width,
                          top: 0,
                          bottom: 0,
                          child: Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.diagonal3Values(sx, sy, 1),
                            child: widget.lens(c, _to, _dragL != null),
                          ),
                        ),
                      Row(
                        children: [
                          for (var k = 0; k < widget.count; k++)
                            SizedBox(
                              width: w[k],
                              height: double.infinity,
                              child: widget.item(c, k, k == _to),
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
