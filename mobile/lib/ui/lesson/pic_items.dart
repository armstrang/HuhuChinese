/// The lesson's picture items (content v2, mockup v8 "Dengar & pilih gambar", "Baca email / pengumuman",
/// "Gambar + kata → kalimat"): three word pictures to pick from, the chapter's notice or email printed as the paper
/// pages print theirs, and a word picture with the word to use.
library;

import 'package:flutter/material.dart';

import '../../app/app.dart';
import '../../app/lesson.dart';
import '../../app/paper.dart' show PUnit;
import '../ans_mark.dart';
import '../art_img.dart';
import '../glass.dart';
import '../kit.dart' show Paper;
import '../paper.dart' show PaperDoc;
import '../theme.dart';
import '../word_ui.dart' show Spk;
import '../py_scope.dart';
import 'common.dart';
import 'motion_fx.dart' show Kick, KickKind;
import 'shadow_step.dart' show lessonTapped;

/// three word pictures side by side, each with its hanzi under it; after the pick the right one gets a green ring
/// and a wrong pick a warm one (the pictures stay, so the learner sees what was said)
class PicChoices extends StatelessWidget {
  final List<String> opts;
  final int ans;
  final int? picked;
  final void Function(int k) onPick;
  const PicChoices({super.key, required this.opts, required this.ans, required this.picked, required this.onPick});

  /// a tile's least height; the picture takes the tile's width up to this
  static const tileMin = 132.0, picMost = 112.0;

  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    return LayoutBuilder(
      builder: (c, bc) {
        const gap = 8.0;
        final w = (bc.maxWidth - gap * (opts.length - 1)) / opts.length;
        final pic = (w - 16).clamp(56.0, picMost);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var k = 0; k < opts.length; k++) ...[
              if (k > 0) const SizedBox(width: gap),
              Expanded(
                child: Press(
                  onTap: () => picked == null ? onPick(k) : null,
                  label: opts[k],
                  child: Kick(
                    kind: picked == null ? KickKind.none : (k == ans ? KickKind.pop : (k == picked ? KickKind.shake : KickKind.none)),
                    child: _Marked(
                      ok: picked == null ? null : (k == ans ? true : (k == picked ? false : null)),
                      child: AnimatedContainer(
                      duration: motion(context, MD.base),
                      constraints: const BoxConstraints(minHeight: tileMin),
                      padding: const EdgeInsets.fromLTRB(6, 8, 6, 8),
                      decoration: BoxDecoration(
                        color: picked == null ? p.cardC : (k == ans ? p.sky.okBg : (k == picked ? p.sky.badBg : p.cardC)),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: picked != null && k == ans ? p.good : (picked == k ? p.bad : p.line),
                          width: picked != null && (k == ans || k == picked) ? 1.5 : 1,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ExcludeSemantics(child: ArtImg.han(opts[k], size: pic)),
                          // without its picture the word stands there large already: not a second time under it
                          if (ArtStore.I.has(ArtImg.wordPath(opts[k]))) ...[
                            const SizedBox(height: 6),
                            Text(opts[k],
                                textAlign: TextAlign.center,
                                locale: const Locale('zh', 'CN'),
                                style: F.s(17, family: F.hz, w: FontWeight.w600, c: p.fg, h: 1.2)),
                          ],
                          PyLine(opts[k], size: 14, align: TextAlign.center),
                        ],
                      ),
                    ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// a picture with its mark in the corner once it is judged
class _Marked extends StatelessWidget {
  final bool? ok;
  final Widget child;
  const _Marked({required this.ok, required this.child});
  @override
  Widget build(BuildContext context) => Stack(
    children: [
      SizedBox(width: double.infinity, child: child),
      if (ok case final x?) Positioned(right: 8, top: 8, child: AnsMark(ok: x, size: 24)),
    ],
  );
}

/// the chapter's notice or email as the paper pages print theirs: an email with its sender and subject over a line,
/// a notice with its title on top and who put it up at the foot
class NoticeDoc extends StatelessWidget {
  final LNotice n;
  const NoticeDoc(this.n, {super.key});

  /// the sender as shown: a cast member's name, or the role's hanzi (房东, 银行…)
  static String sender(App a, String who) => RegExp(r'^[\u3400-\u9fff]+$').hasMatch(who) ? who : castLabel(a, who);

  @override
  Widget build(BuildContext context) {
    final who = sender(app, n.who);
    final u = n.email
        ? PUnit(k: 'rq', id: 'lesson', look: 'email', head: ['发件人：$who', '主题：${n.title}'], text: n.body.zh)
        : PUnit(k: 'rq', id: 'lesson', look: 'notice', head: [n.title, who], text: n.body.zh);
    return Semantics(
      label: n.email ? '${n.title}, $who' : n.title,
      child: PaperDoc(u),
    );
  }
}

/// the chapter's reading (HSK 4–6): its words tap open, it can be heard, its meaning shows after the answer
class StoryDoc extends StatelessWidget {
  final Lesson l;
  final LStory s;
  final bool tr;
  const StoryDoc(this.l, this.s, {super.key, this.tr = false});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    return Paper(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(app.t.lsStoryT, style: F.s(16, w: FontWeight.w700, c: p.soft))),
              if (app.canSay(s.text.zh)) Spk(s.text.zh, size: 34) else const SizedBox(height: 48),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TapText(s.text.zh, size: 20, onWord: (w) => lessonTapped(l, w)),
          ),
          if (tr) ...[
            const SizedBox(height: 10),
            Text(s.text.trIn(app.lang), style: F.s(16, c: p.soft, h: 1.45)),
          ],
        ],
      ),
    );
  }
}

/// a picture and the word to use with it (Gambar + kata → kalimat)
class PicBuildCue extends StatelessWidget {
  final String pic, word;
  const PicBuildCue({super.key, required this.pic, required this.word});

  static const picSize = 132.0;

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    return Column(
      children: [
        ArtImg.han(pic, size: picSize),
        const SizedBox(height: 10),
        Semantics(
          label: '${app.t.lsPicWord}: $word',
          excludeSemantics: true,
          // a wrap, so the label goes over the word when large text leaves no room beside it (QA m6)
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Text(app.t.lsPicWord, style: F.s(13.5, w: FontWeight.w700, c: p.soft)),
              Container(
                constraints: const BoxConstraints(minHeight: lessonTap),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: th.acc.withValues(alpha: .14),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: th.acc, width: 1.5),
                ),
                child: Text(word, locale: const Locale('zh', 'CN'), style: F.s(22, family: F.hz, w: FontWeight.w600, c: p.fg)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
