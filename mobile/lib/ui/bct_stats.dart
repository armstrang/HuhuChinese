/// BCT rank and statistics (v1.12, Josh: BCT has its own rank and numbers, apart from the HSK realms).
library;

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/bct_rank.dart';
import '../data/bct.dart';
import 'bct_tower.dart' show openRankPath;
import 'calm_kit.dart';
import 'flat.dart';
import 'focus.dart' show FloatTitle;
import 'icons.dart';
import 'live.dart' show lowRoom;
import 'sheet.dart';
import 'glass.dart';
import 'kit.dart';
import 'splash.dart' show Rise;
import 'syllabus_screen.dart' show SyllabusSoulCard;
import 'theme.dart';
import 'widgets.dart';
import 'niaga.dart';
import 'word_city.dart';

String rankMeaning(int r) => switch (r) {
  0 => app.t.br0,
  1 => app.t.br1,
  2 => app.t.br2,
  3 => app.t.br3,
  _ => app.t.br4,
};

String stageName(int s) => switch (s) {
  0 => app.t.brSt0,
  1 => app.t.brSt1,
  2 => app.t.brSt2,
  _ => app.t.brSt3,
};

/// a small seal with the rank's hanzi (the same gold as the tab bar's)
class RankSeal extends StatelessWidget {
  final int rank;
  final double size;

  /// a rank not reached yet: an empty seal drawn in ink (readable, not faded)
  final bool locked;
  const RankSeal({super.key, required this.rank, this.size = 56, this.locked = false});
  @override
  Widget build(BuildContext context) {
    final chars = BctRank.names[rank].characters.toList();
    final p = Th.of(context).p;
    return ExcludeSemantics(
      child: Transform.rotate(
        angle: -.045,
        child: Container(
          width: size,
          height: size,
          padding: EdgeInsets.all(size * .09),
          decoration: locked
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(size * .2),
                  border: Border.all(color: p.soft.withValues(alpha: .5), width: 1.2),
                )
              : BoxDecoration(
                  borderRadius: BorderRadius.circular(size * .2),
                  color: p.groundOf(true),
                ),
          child: FittedBox(
            child: MediaQuery.withNoTextScaling(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final c in chars)
                    Text(
                      c,
                      locale: const Locale('zh', 'CN'),
                      style: F.s(
                        size * .34,
                        w: FontWeight.w900,
                        family: F.hz,
                        c: locked ? p.soft : Pal.sealInk,
                        h: 1.02,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// the progress bar of a rank: four segments (awal, tengah, akhir, penuh)
class _Segs extends StatelessWidget {
  final double prog;
  final Color col;
  const _Segs({required this.prog, required this.col});
  @override
  Widget build(BuildContext context) {
    const cuts = [0.0, .25, .5, .8];
    const ends = [.25, .5, .8, 1.0];
    return Row(
      children: [
        for (var i = 0; i < 4; i++) ...[
          if (i > 0) const SizedBox(width: 4),
          Expanded(
            flex: ((ends[i] - cuts[i]) * 100).round(),
            child: StackBar([(((prog - cuts[i]) / (ends[i] - cuts[i])).clamp(0.0, 1.0), col)], height: 7),
          ),
        ],
      ],
    );
  }
}

/// the rank card on the BCT home: the seal, the rank, the stage and what is missing for the next one
class BctRankCard extends StatelessWidget {
  const BctRankCard({super.key});
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final i = app.bctInfo;
    final next = i.rank + 1;
    final String line;
    if (i.top) {
      line = t.brTop;
    } else if (i.waitExam) {
      line = t.brExam(i.examBook.toUpperCase());
    } else {
      line = t.brWords(app.fmt(i.solid), app.fmt(BctRank.thr[next]));
    }
    return Press(
      onTap: () => app.go('bctstats'),
      label: '${t.brTitle}: ${rankMeaning(i.rank)}, ${stageName(i.stage)}. $line',
      child: Glass(
        radius: 24,
        padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            RankSeal(rank: i.rank),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: rankMeaning(i.rank), style: F.s(18, w: FontWeight.w800, c: p.fg)),
                        TextSpan(text: '  ${stageName(i.stage)}', style: F.s(13.5, w: FontWeight.w700, c: p.soft)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  _Segs(prog: i.prog, col: p.bctAccent),
                  const SizedBox(height: 8),
                  Text(line, style: F.s(12.5, c: p.soft, h: 1.35)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BctStatsScreen extends StatefulWidget {
  const BctStatsScreen({super.key});
  @override
  State<BctStatsScreen> createState() => _BctStatsState();
}

class _BctStatsState extends State<BctStatsScreen> {
  final _scroll = ScrollController();
  int _top = app.scrollTop;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final i = app.bctInfo;
    if (_top != app.scrollTop) {
      _top = app.scrollTop;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) {
          scrollSoft(_scroll, 0, motion(context, MD.step), curve: Curves.easeOutCubic);
        }
      });
    }
    Widget bar(String label, int a, int b) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                label,
                style: F.s(16, w: FontWeight.w600, c: p.fg),
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(t.bstSolid(app.fmt(a), app.fmt(b)), textAlign: TextAlign.end, style: F.s(14, c: p.soft, feat: F.tab))),
            ],
          ),
          const SizedBox(height: 6),
          FillBar(value: b == 0 ? 0.0 : (a / b).clamp(0.0, 1.0), color: p.sky.primary, height: 8),
        ],
      ),
    );

    final pct = i.answers == 0 ? 0 : (100 * i.right / i.answers).round();
    final mocks = [
      for (final m in app.lm.mocks)
        if (m.length > 3 && (m[1] as num) >= 100) m,
    ].reversed.take(5).toList();
    final pad = MediaQuery.paddingOf(context);
    return Stack(
      children: [
        WordCity(
          frame: (context, {required books, required city, ground, words}) => ScenePage(
            controller: _scroll,
            gap: 12,
            end: lowRoom(context) ? 16 : pad.bottom + 98,
            head: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Builder(
                  builder: (context) {
                    final ink = skyInkOf(context);
                    return Row(
                      children: [
                        Expanded(
                          child: Press(
                            onTap: () => openRankPath(context),
                            scale: .98,
                            label: '${rankMeaning(i.rank)}, ${t.brTitle}',
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(rankMeaning(i.rank), maxLines: 1, style: F.s(25, w: FontWeight.w700, c: ink.fg, h: 1.15, ls: -.3)),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Icon2(I.chevRight, size: 20, color: ink.fg, width: 2.6),
                                  ],
                                ),
                                Text(
                                  app.flat.rankOf(i.rank + 1, BctRank.names.length),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: F.s(16, c: ink.fg, h: 1.3),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        books,
                      ],
                    );
                  },
                ),
                const SizedBox(height: 6),
                Rise(1, child: city),
              ],
            ),
            // a phone lying down: the city at the left, the chosen building on its ground over the list at the right
            ground: lowRoom(context) ? const SizedBox(height: 8) : ground,
            children: [
              if (lowRoom(context) && ground != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                  decoration: BoxDecoration(color: p.sky.ground, borderRadius: BorderRadius.circular(20)),
                  child: GroundZone(child: ground),
                ),
              if (words != null) ...[const SizedBox(height: 4), words, const SizedBox(height: 14)],
              CalmList([
                CalmRow(
                  icon: (FI.coin, Pig.och),
                  title: t.abT,
                  sub: [t.ab0, t.ab1, t.ab2, t.ab3].join(', '),
                  onTap: () => openSheet(
                    context,
                    name: 'niaga',
                    (c) => SheetBody(title: t.abT, icon: (FI.coin, Pig.och), children: const [NiagaAbacus()]),
                  ),
                ),
                CalmRow(
                  icon: (FI.bars, Pig.az),
                  title: t.ldT,
                  sub: app.flat.ledgerD,
                  onTap: () => openSheet(
                    context,
                    name: 'ledger',
                    (c) => SheetBody(title: t.ldT, icon: (FI.bars, Pig.az), sub: t.ldHint, children: const [NiagaLedger()]),
                  ),
                ),
              ]),
              CalmH(t.bstBooks),
              Paper(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    bar(t.bsBook('A'), i.solidA, i.totalA),
                    bar(t.bsBook('B'), i.solidB, i.totalB),
                    const SizedBox(height: 6),
                    Text(i.answers > 0 ? t.bstAcc(pct, app.fmt(i.answers)) : t.bstNoAns, style: F.s(16, c: p.soft, h: 1.4)),
                    if (i.due > 0) Text(t.bsDue(app.fmt(i.due)), style: F.s(16, c: p.soft, h: 1.4)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const SyllabusSoulCard(),
              CalmH(t.bstMocks),
              if (mocks.isEmpty)
                Paper(child: Text(t.bstNoMock, style: F.s(16, c: p.soft)))
              else
                CalmList([
                  for (final m in mocks)
                    CalmRow(
                      title: t.bsBook(bctBook((m[1] as num).toInt()).toUpperCase()),
                      sub: app.dateS(app.tDate(m[0] as num)),
                      end: '${m[2]}/${m[3]}',
                    ),
                ]),
            ],
          ),
        ),
        FloatTitle(controller: _scroll, title: t.niagaT, onBack: () => app.go('home')),
      ],
    );
  }
}
