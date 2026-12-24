/// A lesson of Stage 0 (tones, tone changes, strokes, the first sentences): read, listen, answer one question; the next
/// lesson opens from its button, the last one leads to HSK 1 (audit, 24 Dec 2026: it could be "done" without an answer).
library;

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/haptics.dart' show Hx;
import '../app/syllabus.dart';
import '../app/syllabus_i18n.dart';
import 'calm_kit.dart';
import 'glass.dart';
import 'icons.dart';
import 'kit.dart' show Paper;
import 'run_view.dart' show OptBtn;
import 'sky.dart' show PaintedSky;
import 'theme.dart';

/// opens lesson [index]; [onHsk1] runs when the last open lesson was finished and HSK 1 begins
void openStage0Lesson(BuildContext context, int index, {VoidCallback? onHsk1}) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      settings: const RouteSettings(name: 'syllabus_stage0'),
      builder: (_) => Stage0Page(index: index, onHsk1: onHsk1),
    ),
  );
}

class Stage0Page extends StatefulWidget {
  final int index;
  final VoidCallback? onHsk1;
  const Stage0Page({super.key, required this.index, this.onHsk1});
  @override
  State<Stage0Page> createState() => _Stage0PageState();
}

class _Stage0PageState extends State<Stage0Page> {
  late int at = widget.index;
  int? _picked;
  final _scroll = ScrollController();
  final _say = GlobalKey();

  /// the answers turned round by the lesson's number, so the right one (written first in the copy) is not always on top
  List<int> _order(int n) {
    final r = (at + 1) % n;
    return [for (var i = 0; i < n; i++) (i + r) % n];
  }

  void _hush() {
    final cur = app.activeTts.value;
    if (cur != null && cur.startsWith('s0_')) app.stopSpeaking();
  }

  @override
  void dispose() {
    _hush();
    _scroll.dispose();
    super.dispose();
  }

  void _pick(int i, int ans) {
    if (_picked == ans) return;
    setState(() => _picked = i);
    // the line under the answers may stand below the button's edge
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final c = _say.currentContext;
      if (c != null) Scrollable.ensureVisible(c, duration: motion(context, MD.base), alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd);
    });
    if (i != ans) return;
    SyllabusEngine.completeStage0Lesson(app, at);
  }

  /// the next lesson not done yet, or null
  int? get _next {
    final f = SyllabusEngine.stage0Flags(app);
    for (var i = 0; i < f.length; i++) {
      final k = (at + 1 + i) % f.length;
      if (!f[k] && k != at) return k;
    }
    return null;
  }

  void _go() {
    _hush();
    final n = _next;
    if (n != null) {
      setState(() {
        at = n;
        _picked = null;
      });
      if (_scroll.hasClients) _scroll.jumpTo(0);
      return;
    }
    Navigator.of(context).pop();
    Hx.seal();
    widget.onHsk1 != null ? widget.onHsk1!() : app.go('syllabus');
  }

  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final m = app.mapc;
    final copy = SyllabusCopy(app.lang);
    final (title, sub, body, question, opts, ans) = copy.stage0Lesson(at);
    final samples = copy.stage0AudioSamples(at);
    final right = _picked == ans;
    final n = right ? _next : null;
    return Scaffold(
      backgroundColor: p.bg,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const PaintedSky(live: false),
          CalmPage(
            key: ValueKey(at),
            controller: _scroll,
            title: copy.lessonN(at + 1),
            onBack: () => Navigator.of(context).pop(),
            bottom: BottomAct(
              label: right ? (n != null ? m.next(n + 1) : m.fromStage0(app.lm.baseLevel().clamp(1, 6))) : m.answerFirst,
              onTap: right ? _go : null,
            ),
            children: [
              SkySay(title, sub: sub),
              Paper(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                child: Text(body, style: F.s(17, c: p.fg, h: 1.55)),
              ),
              if (samples.isNotEmpty) ...[
                CalmH(copy.stage0ToneTitle),
                ValueListenableBuilder<String?>(
                  valueListenable: app.activeTts,
                  builder: (_, active, _) => CalmList([
                    for (final (i, (tag, zh, py, desc)) in samples.indexed) _sample(p, i, tag, zh, py, desc, active == 's0_${at}_$i'),
                  ]),
                ),
              ],
              CalmH(m.check),
              Paper(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(question, style: F.s(17, w: FontWeight.w800, c: p.fg, h: 1.35)),
                    ),
                    const SizedBox(height: 14),
                    for (final (k, i) in _order(opts.length).indexed) ...[
                      if (k > 0) const SizedBox(height: 10),
                      OptBtn(
                        key: ValueKey('$at-$i'),
                        n: k + 1,
                        label: Text(opts[i], style: F.s(16, w: FontWeight.w600, c: p.fg, h: 1.3)),
                        picked: _picked == i,
                        state: _picked == i ? i == ans : null,
                        onTap: right ? null : () => _pick(i, ans),
                      ),
                    ],
                    if (_picked != null)
                      Padding(
                        key: _say,
                        padding: const EdgeInsets.fromLTRB(4, 12, 4, 12),
                        child: Semantics(
                          liveRegion: true,
                          child: Text(
                            right ? m.rightOne : m.tryAgain,
                            style: F.s(16, w: FontWeight.w700, c: right ? p.good : p.bad),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sample(Pal p, int i, String tag, String zh, String py, String desc, bool playing) => Press(
    onTap: () => playing
        ? app.stopSpeaking()
        : app.speakText(zh, pinyin: py.split('→').last.trim(), slow: true, id: 's0_${at}_$i'),
    scale: .98,
    label: '$tag $zh $py, $desc',
    child: Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 16, 12),
      child: Row(
        children: [
          SizedBox(
            width: 70,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(zh, locale: const Locale('zh', 'CN'), style: F.s(30, family: F.hz, w: FontWeight.w700, c: p.fg)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(py, style: F.s(17, w: FontWeight.w700, c: p.fg, h: 1.3)),
                Text('$tag · $desc', style: F.s(14, c: p.soft, h: 1.35)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon2(I.speaker, size: 20, color: playing ? Th.of(context).acc : p.soft),
        ],
      ),
    ),
  );
}
