import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Round 7 (QA, CI 143/146): a toast sat on the conversation's Send and mic row (the tab bar is hidden there, so a
/// toast drops to 20 dp above the edge). A bottom bar wrapped in [ToastFloor] tells the toast how far from the
/// screen's bottom edge its top is; while it shows, toasts rise above it.
final toastFloor = ValueNotifier<double>(0);

/// marks a bottom bar that toasts must not cover (the BCT and daily talk composers)
class ToastFloor extends SingleChildRenderObjectWidget {
  const ToastFloor({super.key, required Widget super.child});
  @override
  RenderObject createRenderObject(BuildContext context) => _FloorBox();
}

class _FloorBox extends RenderProxyBox {
  double _set = -1; // what this bar last reported (-1 = nothing yet)
  bool _queued = false;

  // measured where it is painted: a bar that moves (keyboard, a taller row above) is painted again
  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    final view = owner?.rootNode;
    if (view is! RenderView || !hasSize) return;
    final h = view.size.height;
    final floor = (h - localToGlobal(Offset.zero).dy).clamp(0.0, h);
    if ((floor - _set).abs() < .5 || _queued) return;
    _queued = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _queued = false;
      if (!attached) return;
      _set = floor;
      toastFloor.value = floor;
    });
  }

  @override
  void detach() {
    // only the bar that set the floor takes it away (a new screen's bar may already have set its own)
    if (_set >= 0 && toastFloor.value == _set) {
      final mine = _set;
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (toastFloor.value == mine) toastFloor.value = 0;
      });
    }
    _set = -1;
    super.detach();
  }
}
