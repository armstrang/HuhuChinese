/// The chapter sheet's "Latihan bicara" section (plan v10.4, HSK 1–3 only): the chapter's conversations under its
/// lesson, each with its title, first line, how many lines and who speaks, then "Baru" or its best average. Until the
/// lesson's 仿 Tiru stage is passed the rows are dashed and locked, and a tap says what opens them.
library;

import 'package:flutter/material.dart';

import '../../app/app.dart';
import '../../app/shadow.dart';
import '../../app/syllabus.dart' show SyllabusChapter;
import '../glass.dart';
import '../icons.dart';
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
            for (final talk in talks) _row(context, talk, open),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, ShadowTalk talk, bool open) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final best = ShadowMarks.best(app, talk.id);
    final right = !open ? t.shLocked : (best == null ? t.shNew : t.shBest(best));
    final box = Container(
      constraints: const BoxConstraints(minHeight: lessonTap + 16),
      padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
      decoration: BoxDecoration(
        color: open ? p.cardC : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        border: open ? Border.all(color: p.line) : null,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(talk.titleIn(app.lang), style: F.s(14.5, w: FontWeight.w800, c: open ? p.fg : p.soft)),
                const SizedBox(height: 2),
                Text(
                  talk.lines.first.zh,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: F.s(14, family: F.hz, c: open ? p.fg : p.soft, h: 1.3),
                ),
                const SizedBox(height: 2),
                Text(t.shLines(talk.lines.length, talk.whoIn(app.lang)), style: F.s(12, c: p.soft, h: 1.3)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          if (!open) ...[
            Icon2(I.lock, size: 16, color: p.soft),
            const SizedBox(width: 4),
          ],
          Text(
            right,
            style: F.s(12.5, w: FontWeight.w800, c: !open ? p.soft : (best == null ? th.acc : p.good)),
          ),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Press(
        label: '${talk.titleIn(app.lang)}, $right',
        onTap: () {
          if (!open) {
            app.toast(t.shLockedMsg);
            return;
          }
          openShadowTalk(context, ch, talk, onDone: onChanged);
        },
        child: open ? box : CustomPaint(foregroundPainter: _Dashes(p.soft), child: box),
      ),
    );
  }
}

/// the dashed edge of a locked row
class _Dashes extends CustomPainter {
  final Color c;
  _Dashes(this.c);
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(14)));
    final paint = Paint()
      ..color = c.withValues(alpha: .7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 9) {
        canvas.drawPath(m.extractPath(d, (d + 5).clamp(0, m.length)), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_Dashes old) => old.c != c;
}
