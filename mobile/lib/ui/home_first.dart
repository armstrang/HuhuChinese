/// Home for someone who has just begun (Josh, 26 Dec 2026): Huhu, where they are, one big button, and "More" for the rest.
/// It ends by itself after Chapter 1 ([FirstSteps.small]); nobody who already used the app ever sees it.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/first_i18n.dart';
import '../app/first_steps.dart';
import '../app/syllabus.dart';
import '../i18n/l10.dart' show L10;
import 'calm_kit.dart';
import 'glass.dart';
import 'huhu_cub.dart';
import 'icons.dart';
import 'kit.dart' show GoBtn, Paper, RoundBtn;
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
    final pk = skyInkOf(context);
    final mq = MediaQuery.of(context);
    final c = app.first;
    final low = lowRoom(context);
    final snap = SyllabusEngine.activeSnapshot(app);
    final n = snap.inStage0 ? SyllabusEngine.stage0DoneCount(app) : FirstCopy.lessons;
    final part = app.dayPart();
    final flags = [...SyllabusEngine.stage0Flags(app), false];
    if (!snap.inStage0) flags.fillRange(0, FirstCopy.lessons, true);
    final at = snap.inStage0 ? flags.indexWhere((x) => !x) : FirstCopy.lessons;
    final (name, sub) = snap.inStage0 ? c.lesson(at) : (c.ch1, snap.chapterTitle);

    final top = SkyZone(
      mist: true,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(L10.text(app.t.hiZh[part]), locale: const Locale('zh', 'CN'), style: F.s(17, w: FontWeight.w700, family: F.hz, c: pk.fg, h: 1.2)),
                const SizedBox(height: 2),
                Semantics(
                  header: true,
                  child: Text(L10.text(app.t.greetP[part]), style: F.s(25, w: FontWeight.w800, c: pk.fg, h: 1.15, ls: -.4)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          RoundBtn(icon: I.gear, label: app.t.setT, onTap: () => app.openSettings?.call(context)),
        ],
      ),
    );

    final cub = Rise(1, child: HuhuCub(size: 210, pose: n == FirstCopy.lessons ? FScene.happy : FScene.wave));

    final card = Rise(
      2,
      child: Paper(
        radius: 30,
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Path(flags: flags, at: at),
            const SizedBox(height: 16),
            Text(c.step(at + 1, FirstCopy.lessons + 1), style: F.s(16, w: FontWeight.w600, c: p.soft, h: 1.3)),
            const SizedBox(height: 2),
            Semantics(header: true, child: Text(name, style: F.s(25, w: FontWeight.w800, c: p.fg, h: 1.2, ls: -.3))),
            const SizedBox(height: 4),
            Text(sub, style: F.s(17, c: p.soft, h: 1.35)),
            const SizedBox(height: 18),
            GoBtn(label: n == 0 ? c.begin : c.go, wide: true, onTap: () => launchSyllabusNextStep(context)),
          ],
        ),
      ),
    );

    final more = Rise(
      3,
      child: Paper(
        radius: 22,
        padding: EdgeInsets.zero,
        child: CalmRow(title: c.more, sub: c.moreD, onTap: () => openMore(context)),
      ),
    );

    final sideL = math.max(16.0, mq.padding.left), sideR = math.max(16.0, mq.padding.right);
    if (low) {
      return NoPager(
        child: Padding(
          padding: EdgeInsets.fromLTRB(sideL, mq.padding.top + 8, sideR, mq.padding.bottom + 8),
          child: Row(
            children: [
              Expanded(child: Column(children: [top, Expanded(child: FittedBox(child: cub))])),
              const SizedBox(width: 20),
              Expanded(child: Center(child: SingleChildScrollView(child: Column(children: [card, const SizedBox(height: 10), more])))),
            ],
          ),
        ),
      );
    }
    return NoPager(
      child: LayoutBuilder(
        builder: (_, bc) {
          final tall = bc.maxHeight;
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: tall),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(sideL, mq.padding.top + 12, sideR, mq.padding.bottom + 16),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: tall - mq.padding.vertical - 28),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          top,
                          Column(
                            children: [
                              const SizedBox(height: 10),
                              SizedBox(height: (tall * .27).clamp(120.0, 260.0), child: FittedBox(child: cub)),
                              const SizedBox(height: 8),
                              SkyBlock(
                                padding: const EdgeInsets.fromLTRB(4, 4, 4, 12),
                                child: Text(c.homeSay(n), textAlign: TextAlign.center, style: F.s(17, w: FontWeight.w700, c: p.fg, h: 1.35)),
                              ),
                            ],
                          ),
                          Column(children: [card, const SizedBox(height: 10), more]),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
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
    final acc = Th.of(context).acc;
    return ExcludeSemantics(
      child: Row(
        children: [
          for (final (k, ok) in flags.indexed) ...[
            if (k > 0)
              Expanded(
                child: Container(height: 3, margin: const EdgeInsets.symmetric(horizontal: 3), decoration: BoxDecoration(color: flags[k - 1] ? acc : p.fgA(.12), borderRadius: BorderRadius.circular(2))),
              ),
            Container(
              width: k == at ? 30 : 24,
              height: k == at ? 30 : 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ok ? acc : (k == at ? acc.withValues(alpha: .16) : p.fgA(.07)),
                border: k == at ? Border.all(color: acc, width: 2.4) : null,
              ),
              child: ok
                  ? Icon2(I.check, size: 13, color: Pal.on(acc))
                  : k == flags.length - 1
                  ? Text('章', textScaler: TextScaler.noScaling, style: F.s(12, family: F.hz, w: FontWeight.w700, c: k == at ? acc : p.soft, h: 1))
                  : null,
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
          CalmRow(han: '说', title: 'HSKK', sub: c.mHskk, onTap: () => go(s, () => app.go('hskk'))),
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
