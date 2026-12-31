/// A level above the learner's own (Josh, 31 Dec 2026: "selesaikan satu per satu untuk naik ke atas … yang lain
/// terkunci, cuma bisa dilihat"): what a tap on it says, and the two ways there. Which levels are closed is decided in
/// one place, [App.levelOpen].
library;

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/syllabus.dart';
import 'calm_kit.dart';
import 'icons.dart';
import 'kit.dart' show GoBtn;
import 'sheet.dart';

/// "HSK 3", or "HSK 3, locked": what TalkBack reads
String levelSay(int l) => app.levelOpen(l) ? 'HSK $l' : 'HSK $l, ${app.mapc.lockWord}';

/// why the level is closed, the way to it chapter by chapter, and the test for who knows it already
void openLevelLock(BuildContext context, int l) {
  final wait = app.lm.realm() >= 1 ? SyllabusEngine.realmJumpDaysLeft(app) : 0;
  openSheet<void>(context, name: 'levelLock', (c) {
    final m = app.mapc, base = app.lm.baseLevel().clamp(1, 6);
    // (the sheet may stand over another one: both go)
    void leave(void Function() then) {
      Navigator.of(c).popUntil((r) => r.isFirst);
      then();
    }

    return SheetBody(
      title: m.lockT(l),
      sub: [m.lockD, m.levelLocked(l), if (wait > 0) '${m.jumpWait(wait)}.'].join(' '),
      children: [
        const SizedBox(height: 16),
        GoBtn(
          label: m.toLv(base),
          wide: true,
          onTap: () => leave(() {
            app.setStudy('hsk');
            app.mapLv = null;
            app.go('syllabus');
          }),
        ),
        if (wait <= 0)
          QuietLink(
            m.jumpT,
            onTap: () => leave(() {
              app.setStudy('hsk');
              app.realmJumpPending = true;
              app.go('placement');
            }),
          ),
      ],
    );
  });
}

/// where "Practise" stands on a level that is still closed
class LockBtn extends StatelessWidget {
  final int level;
  const LockBtn(this.level, {super.key});
  @override
  Widget build(BuildContext context) {
    final s = app.mapc.lockWord;
    return GoBtn(
      label: '${s[0].toUpperCase()}${s.substring(1)}',
      semantics: app.mapc.lockT(level),
      icon: I.lock,
      short: true,
      onTap: () => openLevelLock(context, level),
    );
  }
}

/// a level in a sheet of levels: picked, or closed ([host] = the page the sheet stands on)
Widget lockRow(BuildContext host, BuildContext c, int l, {required bool on, required void Function() pick}) {
  final open = app.levelOpen(l);
  return PickRow(
    title: 'HSK $l',
    sub: open ? null : app.mapc.lockWord,
    on: on,
    idle: open ? null : I.lock,
    onTap: () {
      Navigator.of(c).pop();
      open ? pick() : openLevelLock(host, l);
    },
  );
}
