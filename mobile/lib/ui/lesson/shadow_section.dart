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
import '../glass.dart';
import '../icons.dart';
import '../kit.dart' show HanMark;
import '../theme.dart';
import 'common.dart' show lessonTap;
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
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final talks = b.forChapter(ch.id);
    final open = shadowOpen(app, ch.id);
    if (!open && talks.isNotEmpty) {
      final line = SyllabusCopy(app.lang).shadowLocked(talks.length);
      return Press(
        label: '${t.shTitle}, ${t.shLocked}, $line',
        onTap: () => app.toast(t.shLockedMsg),
        child: Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
          constraints: const BoxConstraints(minHeight: 60),
          decoration: BoxDecoration(
            color: p.cardC,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: p.line),
          ),
          child: Row(
            children: [
              const HanMark('练'),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.shTitle, style: F.s(15, w: FontWeight.w800, c: p.fg)),
                    Text(line, style: F.s(12.5, c: p.soft, h: 1.35)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon2(I.lock, size: 17, color: p.soft),
            ],
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text('练', style: F.s(16, family: F.hz, w: FontWeight.w800, c: th.acc)),
              const SizedBox(width: 8),
              Expanded(child: Text(t.shTitle, style: F.s(16, w: FontWeight.w800, c: p.fg))),
            ],
          ),
          const SizedBox(height: 8),
          if (talks.isEmpty)
            Text(t.shNone, style: F.s(13.5, c: p.soft, h: 1.4))
          else
            for (final talk in talks) _row(context, talk),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, ShadowTalk talk) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final best = ShadowMarks.best(app, talk.id);
    final right = best == null ? t.shNew : t.shBest(best);
    final box = Container(
      constraints: const BoxConstraints(minHeight: lessonTap + 16),
      padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
      decoration: BoxDecoration(
        color: p.cardC,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.line),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(talk.titleIn(app.lang), style: F.s(14.5, w: FontWeight.w800, c: p.fg)),
                const SizedBox(height: 2),
                Text(
                  talk.lines.first.zh,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: F.s(14, family: F.hz, c: p.fg, h: 1.3),
                ),
                const SizedBox(height: 2),
                Text(t.shLines(talk.lines.length, talk.whoIn(app.lang)), style: F.s(12, c: p.soft, h: 1.3)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            right,
            style: F.s(12.5, w: FontWeight.w800, c: best == null ? th.acc : p.good),
          ),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Press(
        label: '${talk.titleIn(app.lang)}, $right',
        onTap: () => openShadowTalk(context, ch, talk, onDone: onChanged),
        child: box,
      ),
    );
  }
}
