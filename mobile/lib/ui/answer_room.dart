/// The room a question's answers take (Josh, 23 Dec 2026: "menyisakan ruang kosong banyak banget"): the answers fill
/// about half of the page, near the thumb, and grow with it; the question stands in the middle of what is over them.
/// One rule for every round: the HSK and BCT quiz, the lesson, Sharp Ear, grammar, the tests and the papers.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'live.dart' show lowRoom;
import 'motion.dart';
import 'sky.dart';
import 'turn.dart';

/// how tall one row of answers is on this page; null outside one (the answers keep their own size)
class AnsRoom extends InheritedWidget {
  final double h;
  const AnsRoom({super.key, required this.h, required super.child});
  static double? of(BuildContext c) => c.dependOnInheritedWidgetOfExactType<AnsRoom>()?.h;
  @override
  bool updateShouldNotify(AnsRoom o) => o.h != h;
}

/// one of [rows] answer rows on a page [room] tall where [avail] is left under the question ([extra] = what else stands
/// with the answers). Never so tall that the page has to scroll, never under a comfortable tap.
double ansRow(double room, double avail, int rows, {bool tile = false, double extra = 0}) {
  final gaps = 10.0 * (rows - 1);
  final want = (room * (rows > 4 ? .6 : (tile ? .46 : .48)) - gaps) / rows;
  final fit = (avail - extra - gaps) / rows;
  final h = math.min(want, fit);
  return tile ? h.clamp(104.0, 178.0) : h.clamp(52.0, rows <= 2 ? 104.0 : (rows == 3 ? 94.0 : 86.0));
}

/// a page with room to spare around pieces to put in order: a taller line, larger pieces
bool roomy(BuildContext context) => (AnsRoom.of(context) ?? 0) >= 88 && MediaQuery.textScalerOf(context).scale(1) <= 1.15;

/// an answer's words, larger in a taller row (not when the learner's own text size is large already)
class AnsText extends StatelessWidget {
  final Widget child;
  final bool tile;
  const AnsText({super.key, required this.child, this.tile = false});
  @override
  Widget build(BuildContext context) {
    final h = AnsRoom.of(context);
    final mq = MediaQuery.of(context);
    final s = mq.textScaler.scale(1);
    if (h == null || s > 1.15) return child;
    final k = tile ? (h >= 150 ? 1.25 : (h >= 124 ? 1.12 : 1.0)) : (h >= 78 ? 1.2 : (h >= 70 ? 1.12 : 1.0));
    return MediaQuery(data: mq.copyWith(textScaler: TextScaler.linear(s * k)), child: child);
  }
}

/// a question over its answers in a page [room] tall: the answers rest at the bottom, the question stands in the middle
/// of the rest ([near]: right over them); a page that is too short grows (its parent scrolls)
class AskPage extends StatelessWidget {
  final double room;
  final Widget prompt, answers;

  /// answer rows that grow with the page (0 = these answers have a size of their own), two tiles a row or one line
  final int rows;
  final bool tile;

  /// what else stands with the answers, about
  final double extra;
  final bool near;

  /// a tablet: question and answers together in the middle, this far apart
  final double? together;
  const AskPage({
    super.key,
    required this.room,
    required this.prompt,
    required this.answers,
    this.rows = 0,
    this.tile = false,
    this.extra = 0,
    this.near = false,
    this.together,
  });

  /// (what is left for the answers travels as a height over this: they may still be taller, then the page scrolls)
  static const _open = 1e6;

  /// the answers at the height they need
  Widget get _own => UnconstrainedBox(constrainedAxis: Axis.horizontal, child: answers);

  @override
  Widget build(BuildContext context) => _Ask(
    under: _HillsUnder.of(context),
    room: room,
    near: near,
    together: together,
    children: [
      Glide(id: 'ask', when: (near, rows), child: prompt),
      Trail(child: rows == 0
          ? _own
          : LayoutBuilder(
              builder: (c, bc) => AnsRoom(
                h: ansRow(room, bc.maxHeight - _open, rows, tile: tile, extra: extra),
                child: _own,
              ),
            )),
    ],
  );
}

/// where the question's words end decides where the hills of the painting stand: under them, never behind them. The
/// answers are solid cards, so the hills may go on behind those
class _HillsUnder {
  final Size page;
  final bool calm;
  const _HillsUnder(this.page, this.calm);
  static _HillsUnder of(BuildContext c) => _HillsUnder(MediaQuery.sizeOf(c), calmOf(c));

  /// the hills and the wave under them, over the place where the page's paper begins
  static const _tall = 54.0;
  static Object? _own;

  void place(Object who, double end) {
    _own = who;
    final at = math.max(0.0, end + _tall - SkyPainter.footOf(page, ask: true));
    if ((sky.under.target - at).abs() < 1) return;
    calm ? sky.under.jump(at) : sky.under.to(at, Spr.soft, eps: .2);
  }

  static void leave(Object who) {
    if (_own != who) return;
    _own = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_own != null) return;
      if (!sky.under.watched) return sky.under.rest(0);
      if (sky.under.target != 0) sky.under.to(0, Spr.soft, eps: .2);
    });
  }
}

/// words that stand on the painting outside a question's page (a first lesson, a card's quick check, the page about the
/// microphone): the hills step down under them. Words that stand on the paper already leave the hills where they are
class HillsUnder extends SingleChildRenderObjectWidget {
  const HillsUnder({super.key, required Widget super.child});
  @override
  RenderObject createRenderObject(BuildContext context) => _UnderBox(_HillsUnder.of(context));
  @override
  void updateRenderObject(BuildContext context, covariant RenderObject renderObject) => (renderObject as _UnderBox)
    ..under = _HillsUnder.of(context)
    .._tell();
}

class _UnderBox extends RenderProxyBox {
  _HillsUnder under;
  _UnderBox(this.under);

  /// how far the wave's edge hangs under the place where the paper begins
  static const _wave = 20.0;

  void _tell() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!attached || !hasSize) return;
      final top = localToGlobal(Offset.zero).dy;
      if (top >= SkyPainter.footOf(under.page, ask: true) + _wave) return _HillsUnder.leave(this);
      under.place(this, top + size.height);
    });
  }

  @override
  void performLayout() {
    super.performLayout();
    _tell();
  }

  @override
  void detach() {
    _HillsUnder.leave(this);
    super.detach();
  }
}

class _Ask extends MultiChildRenderObjectWidget {
  final double room;
  final bool near;
  final double? together;
  final _HillsUnder under;
  const _Ask({required this.under, required this.room, required this.near, required this.together, required super.children});
  @override
  _RenderAsk createRenderObject(BuildContext context) => _RenderAsk(room, near, together)..under = under;
  @override
  void updateRenderObject(BuildContext context, _RenderAsk renderObject) => renderObject
    ..under = under
    ..room = room
    ..near = near
    ..together = together;
}

class _Data extends ContainerBoxParentData<RenderBox> {}

abstract class _Two extends RenderBox
    with ContainerRenderObjectMixin<RenderBox, _Data>, RenderBoxContainerDefaultsMixin<RenderBox, _Data> {
  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _Data) child.parentData = _Data();
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
  @override
  void paint(PaintingContext context, Offset offset) => defaultPaint(context, offset);
  void put(RenderBox b, double y) => (b.parentData! as _Data).offset = Offset(0, y);
}

class _RenderAsk extends _Two {
  _RenderAsk(this._room, this._near, this._together);
  double _room;
  bool _near;
  double? _together;
  _HillsUnder? under;

  /// after the page is laid out: tells the painting where the words end
  void _tell() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final a = firstChild;
      if (!attached || a == null || !a.hasSize) return;
      under?.place(this, a.localToGlobal(Offset(0, a.size.height)).dy);
    });
  }

  @override
  void detach() {
    _HillsUnder.leave(this);
    super.detach();
  }

  set room(double v) {
    if (v == _room) return;
    _room = v;
    markNeedsLayout();
  }

  set near(bool v) {
    if (v == _near) return;
    _near = v;
    markNeedsLayout();
  }

  set together(double? v) {
    if (v == _together) return;
    _together = v;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final w = constraints.maxWidth;
    final a = firstChild!, b = lastChild!;
    a.layout(BoxConstraints.tightFor(width: w), parentUsesSize: true);
    final left = math.max(0.0, _room - a.size.height);
    b.layout(BoxConstraints(minWidth: w, maxWidth: w, maxHeight: AskPage._open + left), parentUsesSize: true);
    final ah = a.size.height, bh = b.size.height;
    final h = math.max(_room, ah + bh);
    size = constraints.constrain(Size(w, h));
    final free = h - ah - bh;
    if (_together case final g? when free > g) {
      put(a, (free - g) / 2);
      put(b, (free - g) / 2 + ah + g);
    } else {
      put(a, _near ? free : free / 2);
      put(b, h - bh);
    }
    _tell();
  }
}

/// [top] takes all that [bottom] leaves of a page [room] tall (between [least] and [most]): a card over its buttons
class FillPage extends StatelessWidget {
  final double room, least, most, gap;
  final Widget top, bottom;
  const FillPage({super.key, required this.room, required this.top, required this.bottom, this.least = 200, this.most = 760, this.gap = 16});
  @override
  Widget build(BuildContext context) => lowRoom(context)
      // a phone lying down: the card at the left, its buttons beside it
      ? Row(
          children: [
            Expanded(child: SizedBox(height: math.max(least, room), child: top)),
            SizedBox(width: gap),
            Expanded(child: bottom),
          ],
        )
      : _Fill(room, least, most, gap, [top, bottom]);
}

class _Fill extends MultiChildRenderObjectWidget {
  final double room, least, most, gap;
  const _Fill(this.room, this.least, this.most, this.gap, List<Widget> two) : super(children: two);
  @override
  _RenderFill createRenderObject(BuildContext context) => _RenderFill(room, least, most, gap);
  @override
  void updateRenderObject(BuildContext context, _RenderFill renderObject) => renderObject.set(room, least, most, gap);
}

class _RenderFill extends _Two {
  _RenderFill(this._room, this._least, this._most, this._gap);
  double _room, _least, _most, _gap;
  void set(double room, double least, double most, double gap) {
    if (room == _room && least == _least && most == _most && gap == _gap) return;
    _room = room;
    _least = least;
    _most = most;
    _gap = gap;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final w = constraints.maxWidth;
    final a = firstChild!, b = lastChild!;
    b.layout(BoxConstraints.tightFor(width: w), parentUsesSize: true);
    final top = (_room - b.size.height - _gap).clamp(_least, _most);
    a.layout(BoxConstraints.tight(Size(w, top)), parentUsesSize: true);
    size = constraints.constrain(Size(w, math.max(_room, top + _gap + b.size.height)));
    // (a tablet: both in the middle)
    final y = math.max(0.0, (size.height - top - _gap - b.size.height) / 2);
    put(a, y);
    put(b, y + top + _gap);
  }
}
