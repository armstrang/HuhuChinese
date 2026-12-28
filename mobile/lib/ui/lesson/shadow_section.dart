/// The chapter sheet's "Latihan bicara" section (plan v10.4, HSK 1–3 only): the chapter's conversations under its
/// lesson, each with its title, first line, how many lines and who speaks, then "Baru" or its best average. Until the
/// lesson's 仿 Tiru stage is passed they are one quiet row with a lock that says what opens them (Josh, 22 Dec 2026:
/// four locked cards filled the page).
library;

import 'package:flutter/material.dart';

import '../../app/app.dart';
import '../../app/shadow.dart';
import '../../app/syllabus.dart' show SyllabusChapter;
import '../../app/syllabus_i18n.dart';
import '../py_scope.dart';
import '../calm_kit.dart';
import '../glass.dart';
import '../icons.dart';
import '../theme.dart';
import 'shadow_talk.dart';

class ShadowSection extends StatelessWidget {
  final SyllabusChapter ch;

  /// the book once loaded (null while it loads: the section waits, drawing nothing)
  final ShadowBook? book;
  final VoidCallback? onChanged;
  const ShadowSection({super.key, required this.ch, required this.book, this.onChanged});

  @override
  Widget build(BuildContext context) {
    final b = book;
    if (b == null || ch.level > 3) return const SizedBox.shrink();
    final p = Th.of(context).p;
    final t = app.t;
    final talks = b.forChapter(ch.id);
    final open = shadowOpen(app, ch.id);
    if (!open && talks.isNotEmpty) {
      final line = SyllabusCopy(app.lang).shadowLocked(talks.length);
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Press(
          label: '${t.shTitle}, ${t.shLocked}, $line',
          onTap: () => app.toast(t.shLockedMsg),
          scale: .985,
          child: CalmList([
            CalmRow(han: '声', title: t.shTitle, sub: line, trailing: Icon2(I.lock, size: 18, color: p.soft)),
          ]),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CalmH(t.shTitle),
          if (talks.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(t.shNone, style: F.s(16, c: p.soft, h: 1.4)),
            )
          else
            CalmList([for (final talk in talks) _row(context, talk)]),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, ShadowTalk talk) {
    final th = Th.of(context);
    final t = app.t;
    final best = ShadowMarks.best(app, talk.id);
    return CalmRow(
      title: talk.titleIn(app.lang),
      sub: '${talk.lines.first.zh}\n${PyScope.of(context) ? '${talk.lines.first.py}\n' : ''}${t.shLines(talk.lines.length, talk.whoIn(app.lang))}',
      trailing: Text(
        best == null ? t.shNew : t.shBest(best),
        style: F.s(14, w: FontWeight.w800, c: best == null ? th.acc : th.p.good),
      ),
      onTap: () => openShadowTalk(context, ch, talk, onDone: onChanged),
    );
  }
}
