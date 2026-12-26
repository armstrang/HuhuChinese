/// Home for someone who has just begun (Josh, 26 Dec 2026): Huhu, where they are, one big button, and "More" for the rest.
/// It ends by itself after Chapter 1 ([FirstSteps.small]); nobody who already used the app ever sees it.
library;


import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/first_i18n.dart';
import '../app/first_steps.dart';
import '../app/syllabus.dart';
import '../i18n/l10.dart' show L10;
import 'calm_kit.dart';
import 'flat_pal.dart' show cream;
import 'glass.dart';
import 'huhu_cub.dart';
import 'icons.dart';
import 'kit.dart' show GoBtn, RoundBtn;
import 'live.dart' show lowRoom;
import 'sheet.dart';
import 'splash.dart' show Rise;
import 'stage.dart' show NoPager;
import 'syllabus_screen.dart' show launchSyllabusNextStep;
import 'theme.dart';
import 'world_shift.dart' show WorldShift;

class FirstHome extends StatelessWidget {
  const FirstHome({super.key});

  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final c = app.first;
    final snap = SyllabusEngine.activeSnapshot(app);
    final n = snap.inStage0 ? SyllabusEngine.stage0DoneCount(app) : FirstCopy.lessons;
    final flags = [...SyllabusEngine.stage0Flags(app), false];
    if (!snap.inStage0) flags.fillRange(0, FirstCopy.lessons, true);
    final at = snap.inStage0 ? flags.indexWhere((x) => !x) : FirstCopy.lessons;
    final (name, sub) = snap.inStage0 ? c.lesson(at) : (c.ch1, snap.chapterTitle);

    final head = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Huhu greets and asks: his bubble
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 9, 16, 10),
              decoration: BoxDecoration(
                color: p.cardC,
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(18), topRight: Radius.circular(18), bottomLeft: Radius.circular(18), bottomRight: Radius.circular(5)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(header: true, child: Text('${L10.text(app.t.greetP[app.dayPart()])}!', style: F.s(17, w: FontWeight.w700, c: p.fg, h: 1.25))),
                  Text(c.homeSay(n), style: F.s(14, c: p.soft, h: 1.35)),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        RoundBtn(icon: I.gear, label: app.t.setT, onTap: () => app.openSettings?.call(context)),
      ],
    );
    final big = MediaQuery.textScalerOf(context).scale(1) > 1.25;
    return NoPager(
      child: SunScene(
        share: big ? .40 : .52,
        head: head,
        art: Rise(
          1,
          child: Padding(
            padding: EdgeInsets.only(top: lowRoom(context) ? 40 : 56),
            child: FittedBox(child: HuhuCub(size: 210, pose: n == FirstCopy.lessons ? FScene.happy : FScene.wave)),
          ),
        ),
        ground: Rise(
          2,
          child: Builder(
            builder: (context) {
              final g = Th.pal(context);
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(c.step(at + 1, FirstCopy.lessons + 1), style: F.s(14, w: FontWeight.w600, c: g.fg, h: 1.3)),
                  const SizedBox(height: 2),
                  Semantics(header: true, child: Text(name, style: F.s(25, w: FontWeight.w700, c: g.fg, h: 1.2, ls: -.3))),
                  const SizedBox(height: 3),
                  Text(sub, style: F.s(16, c: g.soft, h: 1.35)),
                  const SizedBox(height: 10),
                  _Path(flags: flags, at: at),
                  const SizedBox(height: 14),
                  GoBtn(label: n == 0 ? c.begin : c.go, wide: true, onTap: () => launchSyllabusNextStep(context)),
                ],
              );
            },
          ),
        ),
        children: [
          Rise(3, child: CalmList([CalmRow(han: '卡', title: c.more, sub: c.moreD, onTap: () => openMore(context))])),
        ],
      ),
    );
  }
}

/// the six small steps and Chapter 1: done, now, to come
class _Path extends StatelessWidget {
  final List<bool> flags;
  final int at;
  const _Path({required this.flags, required this.at});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    return ExcludeSemantics(
      child: Row(
        children: [
          for (final (k, ok) in flags.indexed) ...[
            if (k > 0) const SizedBox(width: 5),
            Expanded(
              child: Container(
                height: 5,
                decoration: BoxDecoration(color: ok ? cream : (k == at ? const Color(0x99FFF6EA) : p.sunk), borderRadius: BorderRadius.circular(3)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// everything else the app has, in plain words
void openMore(BuildContext context) {
  final c = app.first;
  final t = app.t;
  void go(BuildContext s, void Function() f) {
    Navigator.of(s).pop();
    f();
  }

  openSheet<void>(
    context,
    name: 'more',
    (s) => SheetBody(
      title: c.more,
      children: [
        Padding(padding: const EdgeInsets.fromLTRB(4, 0, 4, 14), child: Text(c.moreSay, style: F.s(16, c: Th.pal(s).soft, h: 1.4))),
        CalmList(indent: true, [
          CalmRow(han: '卡', title: t.card, sub: c.mCard, onTap: () => go(s, () => app.go('card'))),
          CalmRow(han: '问', title: t.quiz, sub: c.mQuiz, onTap: () => go(s, () => app.go('quiz'))),
          CalmRow(han: '语', title: t.gram, sub: c.mGram, onTap: () => go(s, () => app.go('grammar'))),
          CalmRow(han: '词', title: t.list, sub: c.mList, onTap: () => go(s, () => app.go('list'))),
        ]),
        const SizedBox(height: 12),
        CalmList(indent: true, [
          CalmRow(han: '说', title: app.flat.speak, sub: c.mHskk, onTap: () => go(s, () => app.go('hskk'))),
          CalmRow(han: '考', title: t.tabExam, sub: c.mExam, onTap: () => go(s, () => app.go('exam'))),
          CalmRow(han: '商', title: 'BCT', sub: c.mBct, onTap: () => go(s, () => WorldShift.go(context, true))),
        ]),
        const SizedBox(height: 12),
        CalmList([
          CalmRow(title: c.mTest, sub: c.mTestD, onTap: () => go(s, () => app.go('placement'))),
          CalmRow(title: c.mFull, sub: c.mFullD, onTap: () => go(s, FirstSteps.full)),
        ]),
      ],
    ),
  );
}
