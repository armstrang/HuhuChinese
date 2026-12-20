/// Step 0 景 (and the revisit's first step): the place, the two people, what is happening and the task; the learner
/// tries an answer first, before any help (kept in `note['sl']` as `try`, shown again at the end).
library;

import 'package:flutter/material.dart';

import '../../app/app.dart';
import '../../app/lesson.dart';
import '../glass.dart';
import '../icons.dart';
import '../motion.dart' show Enter;
import '../theme.dart';
import 'common.dart';

class SceneStep extends StatefulWidget {
  final Lesson l;
  final VoidCallback onNext;
  const SceneStep({super.key, required this.l, required this.onNext});
  @override
  State<SceneStep> createState() => _SceneStepState();
}

class _SceneStepState extends State<SceneStep> {
  String? tried;
  final _box = GlobalKey<AnswerBoxState>();

  /// HSK 4–6 open the key words with Bantu (Josh, Dec 2026, round 2: shown at once at HSK 1–3)
  bool helped = false;

  /// what the answer box holds now (to mark the key words already in it)
  String text = '';

  /// a key word: said, and written into the answer once (UI round 3, Josh 20 Dec 2026: a word tapped again was
  /// written twice). The first try is not marked, so a key word used here never counts against the learner.
  void _key(LKey k) {
    if (lessonCanHear()) lessonSay(k.h, py: k.py);
    if (text.contains(k.h)) return;
    _box.currentState?.insert(k.h);
  }

  Set<String> get _used => {for (final k in widget.l.tryKeys) if (text.contains(k.h)) k.h};

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final l = widget.l;
    final (place, placeZh) = l.placeIn(app.lang);
    final q = l.tryTask.prompt;
    final hear = lessonCanHear();
    final talk = lessonCanTalk();
    final keys = l.revisit ? const <LKey>[] : l.tryKeys;
    final showKeys = keys.isNotEmpty && (l.keysOpen || helped);
    final playQ = hear ? () => lessonSay(q.zh, py: q.py, talkId: l.ch.dailyId) : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // round 2 (R6a): the picture settles like ink (1.03 → 1), the people come in after it, then the line; each
        // waits for the step's own way in (MD.fast)
        Enter(
          delay: MD.fast,
          ms: MD.slow,
          scale: 1.03,
          child: LessonPic(
            sceneId: l.sceneId,
            place: l.place,
            height: lessonSmall(context) ? 110 : 160,
            label: placeZh.isEmpty ? place : '$place · $placeZh',
          ),
        ),
        const SizedBox(height: 12),
        Enter(delay: MD.fast + MD.stagger, dy: 8, child: CastRow(l.cast)),
        const SizedBox(height: 12),
        Text(l.narr.isNotEmpty ? l.narr : t.lsAt(place), style: F.s(15, c: p.fg, h: 1.45)),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(padding: const EdgeInsets.only(top: 2, right: 8), child: Icon2(I.target, size: 20, color: th.acc)),
            Expanded(
              child: Text(
                l.revisit ? t.lsRevisitSub : (l.task.isNotEmpty ? l.task : t.lsTaskDef),
                style: F.s(16, w: FontWeight.w700, c: p.fg, h: 1.4),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Enter(
          delay: MD.fast + 2 * MD.stagger,
          dy: 12,
          child: Bubble(
            who: l.talkWhoFor(l.ch.dailyId),
            zh: q.zh,
            py: q.py,
            tr: q.trIn(app.lang),
            showPy: !l.revisit,
            showTr: !l.revisit,
            onPlay: playQ,
          ),
        ),
        if (tried == null) ...[
          if (showKeys) ...[
            Text(t.lsKeys, style: F.s(13.5, w: FontWeight.w700, c: p.soft)),
            const SizedBox(height: 8),
            KeyChips(keys: keys, onTap: _key, used: _used),
            const SizedBox(height: 12),
          ],
          Text(talk ? t.lsFreeNote : t.lsFreeNoteType, style: F.s(15, c: p.fg, h: 1.4)),
          const SizedBox(height: 8),
          AnswerBox(
            key: _box,
            target: l.tryTask.model.zh,
            hint: talk ? t.lsHintFree : t.lsHintFreeType,
            free: true,
            onSkip: widget.onNext,
            ask: AnswerAsk(
              q.zh,
              who: l.talkWhoFor(l.ch.dailyId),
              sub: l.revisit ? '' : q.trIn(app.lang),
              onPlay: playQ,
            ),
            extra: showKeys ? KeyChips(keys: keys, onTap: _key, compact: true, used: _used) : null,
            onText: (s) => setState(() => text = s),
            onAnswer: (text, {spoken = false, score = 0}) {
              LessonMarks.saveTry(app, l.ch.id, text);
              // the key words it used, for the lesson's record (help, never a mistake)
              l.evidence.helped.addAll([for (final h in _used) ?app.vocab.wordOf(h)?.id]);
              setState(() => tried = text);
            },
          ),
          if (keys.isNotEmpty && !showKeys)
            Center(
              child: TextButton(
                onPressed: () => setState(() => helped = true),
                style: TextButton.styleFrom(minimumSize: const Size(lessonTap * 2, lessonTap)),
                child: Text(t.lsHelp, style: F.s(14.5, w: FontWeight.w700, c: th.acc)),
              ),
            ),
        ] else ...[
          Bubble(who: l.learner, zh: tried!, mine: true, showPy: false, showTr: false),
          LMain(label: t.lsNext, onTap: widget.onNext),
        ],
      ],
    );
  }
}
