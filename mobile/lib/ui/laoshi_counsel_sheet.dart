/// Talking a problem over with Huhu Laoshi (27 Dec 2026, in the app's one design): three pages, one thing on each. What
/// feels hard, what exactly, then what to try for three days.
library;

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/laoshi.dart';
import '../app/laoshi_counsel.dart';
import '../data/words.dart' show Word;
import 'calm_kit.dart';
import 'flat.dart' show FShape, Pig;
import 'flat_shapes.g.dart';
import 'glass.dart' show Th;
import 'kit.dart' show Paper;
import 'motion.dart';
import 'sky.dart' show PaintedSky;
import 'theme.dart';

Future<void> openLaoshiCounseling(
  BuildContext context, {
  required LaoshiSnapshot snap,
  required Future<void> Function(LaoshiAction action, {String? payload, List<Word> words}) onRun,
  required VoidCallback onChanged,
}) => Navigator.of(context).push<void>(
  MaterialPageRoute(
    settings: const RouteSettings(name: 'laoshi-counsel'),
    builder: (_) => _CounselPage(first: snap, onRun: onRun, onChanged: onChanged),
  ),
);

/// a problem's picture
(FShape, Pig) _sign(String topic) => switch (topic) {
  'overwhelmed' => (FI.cards, Pig.az),
  'burnout' => (FI.moon, Pig.az),
  'stagnant' => (FI.peak, Pig.cin),
  'exam_anxiety' => (FI.scroll, Pig.cin),
  'comeback' => (FI.repeat, Pig.cin),
  'tones_ear' => (FI.ears, Pig.mal),
  'hanzi_twins' => (FI.pencil, Pig.och),
  'grammar_flow' => (FI.puzzle, Pig.mal),
  'speak_block' => (FI.talk, Pig.cin),
  _ => (FI.cup, Pig.mal),
};

class _CounselPage extends StatefulWidget {
  final LaoshiSnapshot first;
  final Future<void> Function(LaoshiAction action, {String? payload, List<Word> words}) onRun;
  final VoidCallback onChanged;
  const _CounselPage({required this.first, required this.onRun, required this.onChanged});

  @override
  State<_CounselPage> createState() => _CounselPageState();
}

class _CounselPageState extends State<_CounselPage> {
  String? _topic, _option;
  bool _back = false;

  int get _at => _topic == null
      ? 0
      : _option == null
      ? 1
      : 2;

  /// one page back, or out of the talk
  void _leave() {
    if (_at == 0) return Navigator.of(context).pop();
    setState(() {
      _back = true;
      if (_at == 2) {
        _option = null;
      } else {
        _topic = null;
      }
    });
  }

  void _on({String? topic, String? option}) => setState(() {
    _back = false;
    _topic = topic ?? _topic;
    _option = option;
  });

  @override
  Widget build(BuildContext context) {
    final snap = LaoshiEngine.compute(app, bctMode: widget.first.bct, budgetMin: widget.first.budgetMin);
    final cc = CounselCopy(app.lang);
    return PopScope(
      canPop: _at == 0,
      onPopInvokedWithResult: (did, _) {
        if (!did) _leave();
      },
      child: Scaffold(
        backgroundColor: Th.pal(context).bg,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const PaintedSky(live: false),
            AnimatedSwitcher(
              duration: stepAxisIn(context),
              reverseDuration: stepAxisOut(context),
              layoutBuilder: topStack,
              transitionBuilder: stepAxis(back: _back),
              child: KeyedSubtree(
                key: ValueKey('$_at-$_topic-$_option'),
                child: switch (_at) {
                  0 => _what(snap, cc),
                  1 => _which(snap, cc),
                  _ => _try(snap, cc),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// what feels hard: what fits the learner now first, then the rest in two lists
  Widget _what(LaoshiSnapshot snap, CounselCopy cc) {
    final all = LaoshiCounsel.topics(app, snap, bct: snap.bct);
    final near = all.where((x) => x.suggested).take(3).toList();
    final rest = all.where((x) => !near.contains(x)).toList();
    Widget row(CounselTopic x) => CalmRow(icon: _sign(x.id), title: x.title, sub: x.subtitle, onTap: () => _on(topic: x.id));
    final pact = snap.activePact;
    return CalmPage(
      title: cc.sheetTitle,
      onBack: _leave,
      children: [
        HuhuSays(LaoshiCounsel.openingNote(app, snap, bct: snap.bct)),
        // the plan that is running, with the way to end it
        if (pact != null)
          CalmList([
            CalmRow(
              icon: (FI.clock, Pig.och),
              title: cc.pactName(pact.kind),
              sub: cc.pactDay(snap.activePactDay),
              trailing: QuietLink(
                cc.clearPactBtn,
                left: true,
                onTap: () {
                  LaoshiCounsel.clearPact(app);
                  widget.onChanged();
                  setState(() {});
                },
              ),
            ),
          ]),
        if (near.isNotEmpty) ...[CalmH(cc.fitsNow, first: pact == null), CalmList([for (final x in near) row(x)])],
        for (final (track, name) in [(CounselTrack.progress, cc.trackProgress), (CounselTrack.lesson, cc.trackLesson)])
          if (rest.any((x) => x.track == track)) ...[
            CalmH(name, first: pact == null && near.isEmpty && track == CounselTrack.progress),
            CalmList([
              for (final x in rest)
                if (x.track == track) row(x),
            ]),
          ],
      ],
    );
  }

  /// what exactly: three answers, and what the learner's record says about it
  Widget _which(LaoshiSnapshot snap, CounselCopy cc) {
    final cl = LaoshiCounsel.clarify(app, snap, _topic!);
    return CalmPage(
      title: cl.title,
      onBack: _leave,
      children: [
        HuhuSays(cl.question),
        CalmList([for (final o in cl.options) CalmRow(title: o.label, onTap: () => _on(option: o.id))]),
        CalmH(cc.dataHeading),
        Paper(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: _Words([cl.dataMirror]),
        ),
      ],
    );
  }

  /// what to try for three days: the plan and its button on the ground, the reasons under it
  Widget _try(LaoshiSnapshot snap, CounselCopy cc) {
    final cl = LaoshiCounsel.clarify(app, snap, _topic!);
    final rx = LaoshiCounsel.prescribe(app, snap, _topic!, _option!);
    void keep() {
      LaoshiCounsel.setPact(app, rx.pactKind, rx.topicId);
      widget.onChanged();
      Navigator.of(context).pop();
    }

    return CalmPage(
      title: cl.title,
      onBack: _leave,
      bottom: BottomAct(
        label: rx.actionLabel,
        onTap: () {
          keep();
          widget.onRun(rx.action, payload: rx.payload, words: rx.targetWords);
        },
        link: cc.savePactOnly,
        onLink: () {
          keep();
          app.toast(cc.pactSavedToast, 3200);
        },
      ),
      children: [
        HuhuSays(cc.tryThis),
        SkySay(rx.pactTitle, sub: rx.pactEffect),
        Paper(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: _Words([rx.empathy, rx.diagnosis]),
        ),
        CalmH(cc.langCultureHeading),
        Paper(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: _Words([rx.langCultureTip]),
        ),
      ],
    );
  }
}

/// a few lines to read
class _Words extends StatelessWidget {
  final List<String> parts;
  const _Words(this.parts);
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, x) in parts.indexed) ...[
        if (i > 0) const SizedBox(height: 10),
        Text(x, style: F.s(16, c: Th.pal(context).fg, h: 1.5)),
      ],
    ],
  );
}
