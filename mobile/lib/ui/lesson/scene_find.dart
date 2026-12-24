/// Cari di adegan (plan v10.4): the chapter's place picture with its things as dots; each word in turn, the learner
/// taps where its thing is. The first tap on each word counts (right or wrong), then the next word comes; the marks go
/// back as a pairing's do ("1" right, "0" wrong).
library;

import 'package:flutter/material.dart';

import '../../app/app.dart';
import '../../app/haptics.dart';
import '../../app/lesson.dart';
import '../glass.dart';
import '../icons.dart';
import '../theme.dart';
import 'common.dart';

class SceneFindBox extends StatefulWidget {
  final Lesson l;

  /// the words to find, in turn
  final List<String> targets;

  /// shows the pinyin of the word to find (the level's aid)
  final bool showPy;
  final bool enabled;
  final void Function(List<bool> right) onDone;
  const SceneFindBox({
    super.key,
    required this.l,
    required this.targets,
    required this.onDone,
    this.showPy = true,
    this.enabled = true,
  });
  @override
  State<SceneFindBox> createState() => SceneFindBoxState();
}

@visibleForTesting
class SceneFindBoxState extends State<SceneFindBox> {
  int k = 0;
  final right = <bool>[];

  /// what the last tap found (shown under the picture until the next word)
  String? lastTap;
  bool? lastOk;

  String get target => widget.targets[k];

  void tap(String h) {
    if (!widget.enabled || k >= widget.targets.length) return;
    final ok = h == target;
    ok ? Hx.ok() : Hx.no();
    setState(() {
      right.add(ok);
      lastTap = h;
      lastOk = ok;
      k++;
    });
    if (k >= widget.targets.length) widget.onDone(List.of(right));
  }

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final l = widget.l;
    final done = k >= widget.targets.length;
    final w = done ? null : LessonLex.of(app).byHan[target];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!done)
          Semantics(
            liveRegion: true,
            label: t.lsSceneFind(target),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Column(
                    children: [
                      Text(target, textAlign: TextAlign.center, style: F.s(30, family: F.hz, w: FontWeight.w600, c: p.fg, h: 1.3)),
                      if (widget.showPy && w != null && w.p.isNotEmpty)
                        Text(w.p, textAlign: TextAlign.center, style: F.s(14, c: p.soft)),
                    ],
                  ),
                ),
                if (lessonCanHear()) ...[
                  const SizedBox(width: 6),
                  Press(
                    onTap: () => lessonSay(target, py: w?.p),
                    label: target,
                    child: SizedBox(width: lessonTap, height: lessonTap, child: Center(child: Icon2(I.speaker, size: 20, color: th.acc))),
                  ),
                ],
              ],
            ),
          ),
        const SizedBox(height: 8),
        LessonPic(
          sceneId: l.sceneId,
          place: l.place,
          height: 190,
          spots: [for (final s in l.spots.values) if (s.h.isNotEmpty) LSpot(s.h, s.x, s.y)],
          onSpot: widget.enabled && !done ? tap : null,
        ),
        const SizedBox(height: 8),
        Text(
          lastOk == null ? t.lsSceneHow(k + 1, widget.targets.length) : (lastOk! ? t.lsRight : t.lsSceneWas(lastTap!)),
          textAlign: TextAlign.center,
          style: F.s(13.5, w: FontWeight.w700, c: lastOk == null ? p.soft : (lastOk! ? p.good : p.bad), h: 1.4),
        ),
      ],
    );
  }
}
