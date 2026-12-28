/// Step 5 写 (and the new situation in step 6, and the revisit's reply): a message from the other person, answered
/// in the learner's own words, typed or spoken. "Bantu" shows the key words and the start of a model answer (the
/// words then count Hard). An answer without the chapter's pattern where the model uses it is accepted, but the
/// pattern is not counted as used (5.1A: avoidance).
library;

import 'package:flutter/material.dart';

import '../../app/app.dart';
import '../../app/haptics.dart';
import '../../app/lesson.dart';
import '../glass.dart';
import '../theme.dart';
import 'common.dart';
import 'pattern_step.dart' show lessonPatternRight;

/// characters of the model answer shown by "Bantu"
const replyHelpChars = 2;

/// the words "Bantu" shows (plan v8 phase A): the task's key words, and the words of the model answer that start in
/// its first [replyHelpChars] characters
Set<String> replyHelped(Lesson l, OpenTask task) {
  final m = task.model.zh;
  return {
    for (final k in task.kw) ...l.wordsIn(k).map((w) => w.id),
    if (m.length > replyHelpChars)
      for (final w in l.wordsIn(m))
        if (m.indexOf(w.h) case final i when i >= 0 && i < replyHelpChars) w.id,
  };
}

/// the words a rejected answer [s] lacks: the task's key words not in it, or (a task with no key words) the model
/// answer's words not in it
Set<String> replyMissing(Lesson l, OpenTask task, String s) {
  if (task.kw.isNotEmpty) {
    return {for (final k in task.kw) if (!s.contains(k)) ...l.wordsIn(k).map((w) => w.id)};
  }
  return {for (final w in l.wordsIn(task.model.zh)) if (!s.contains(w.h)) w.id};
}

class ReplyBody extends StatefulWidget {
  final Lesson l;
  final OpenTask task;
  final VoidCallback onNext;

  /// who says the prompt (the lesson's other person when not given)
  final String? who;
  const ReplyBody({super.key, required this.l, required this.task, required this.onNext, this.who});
  @override
  State<ReplyBody> createState() => _ReplyBodyState();
}

class _ReplyBodyState extends State<ReplyBody> {
  bool helped = false;
  String? text;
  bool ok = false, avoided = false, used = false;

  void _answer(String s, {bool spoken = false, int score = 0}) {
    final l = widget.l;
    final task = widget.task;
    final right = task.accepts(s);
    right ? Hx.ok() : Hx.no();
    final p = l.pattern;
    var u = false, av = false;
    if (right && p != null) {
      if (p.fits(s)) {
        u = true;
        lessonPatternRight(l);
      } else if (p.fits(task.model.zh)) {
        av = true;
        l.evidence.avoided = true;
      }
    }
    if (right) {
      // plan v8 phase A: "Bantu" makes only the words it showed count Hard; the rest of the answer counts as usual
      final shown = helped ? replyHelped(l, task) : const <String>{};
      final ws = l.wordsIn(s);
      final g = LessonGrader(app);
      g.used(ws.where((w) => !shown.contains(w.id)), spoken: spoken);
      g.used(ws.where((w) => shown.contains(w.id)), helped: true, spoken: spoken);
      if (spoken) l.evidence.speak.add(score);
    } else {
      // only the key words the answer lacks, not every word of the model answer
      l.evidence.failed.addAll(replyMissing(l, task, s));
    }
    l.evidence.lastAnswer = s;
    setState(() {
      text = s;
      ok = right;
      avoided = av;
      used = u;
    });
  }

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final t = app.t;
    final l = widget.l;
    final task = widget.task;
    final m = task.model;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Bubble(
          who: widget.who ?? widget.task.who ?? l.other,
          zh: task.prompt.zh,
          py: task.prompt.py,
          tr: task.prompt.trIn(app.lang),
          showPy: !l.revisit,
          onPlay: app.canSay(task.prompt.zh) ? () => lessonSay(task.prompt.zh, py: task.prompt.py, voice: l.lineOf(task.prompt.zh)?.voice) : null,
        ),
        if (helped && text == null)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              [if (task.kw.isNotEmpty) task.kw.join(' · '), if (m.zh.length > replyHelpChars) '${m.zh.substring(0, replyHelpChars)}…']
                  .join('   '),
              style: F.s(19, family: F.hz, c: th.acc),
            ),
          ),
        if (text == null) ...[
          AnswerBox(
            target: m.zh.isNotEmpty ? m.zh : task.prompt.zh,
            hint: t.lsHint,
            ask: AnswerAsk(
              task.prompt.zh,
              who: widget.who ?? widget.task.who ?? l.other,
              sub: l.revisit ? '' : task.prompt.trIn(app.lang),
              onPlay: app.canSay(task.prompt.zh) ? () => lessonSay(task.prompt.zh, py: task.prompt.py, voice: l.lineOf(task.prompt.zh)?.voice) : null,
            ),
            onAnswer: _answer,
          ),
          if (!helped && !l.revisit)
            Center(
              child: TextButton(
                onPressed: () => setState(() => helped = true),
                style: TextButton.styleFrom(minimumSize: const Size(lessonTap * 2, lessonTap)),
                child: Text(t.lsHelp, style: F.s(14.5, w: FontWeight.w700, c: th.acc)),
              ),
            ),
        ] else ...[
          Bubble(who: l.learner, zh: text!, mine: true, showPy: false, showTr: false),
          Verdict(
            ok: ok,
            title: ok ? (m.zh.isNotEmpty && m.zh != text ? '${t.lsRight} · ${t.lsModel}' : t.lsRight) : t.lsAlmost,
            zh: m.zh.isNotEmpty && m.zh != text ? m.zh : null,
            py: m.zh != text ? m.py : null,
            tr: m.zh != text ? m.trIn(app.lang) : null,
            note: used ? t.lsPatUsed : (avoided ? t.lsAvoid : null),
          ),
          LMain(label: t.lsNext, onTap: widget.onNext),
        ],
      ],
    );
  }
}

class ReplyStep extends StatelessWidget {
  final Lesson l;
  final VoidCallback onNext;
  const ReplyStep({super.key, required this.l, required this.onNext});
  @override
  Widget build(BuildContext context) {
    final t = app.t;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StepHead(l.revisit ? revisitSeals[2] : lessonSeals[5], t.lsReplyT(castLabel(app, l.msgWho))),
        ReplyBody(l: l, task: l.reply, onNext: onNext, who: l.msgWho),
      ],
    );
  }
}
