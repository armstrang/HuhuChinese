/// The Tests tab (v1.4): every test in one place. The HSK simulation (the written HSK 3.0 paper, run_view.dart),
/// the HSKK mock test (hskk.dart) and the realm tests (placement and the tribulation, behind the realm sheet).
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/bct_rank.dart';
import '../app/hskk.dart' show hkPaper;
import '../app/paper.dart' show PaperKeep, paperShape;
import 'hskk.dart' show hkMockMin, hkKindShort, hkIcon;
import '../engine/learn.dart';
import '../i18n/l10.dart';
import 'bct_stats.dart' show rankMeaning;
import 'bct_tower.dart' show openRankPath;
import 'exam_date.dart' show bctExamPill, openBctExamSheet;
import 'calm_kit.dart';
import 'flat.dart';
import 'glass.dart';
import 'huhu_tour_overlay.dart';
import 'icons.dart';
import 'kit.dart';
import 'live.dart' show lowRoom;
import 'niaga.dart' show ledgerDays;
import 'splash.dart';
import 'theme.dart';
import 'turn.dart';
import 'widgets.dart' show textWidth;

class ExamScreen extends StatefulWidget {
  const ExamScreen({super.key});
  @override
  State<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends State<ExamScreen> {
  final _scroll = ScrollController();
  int _top = app.scrollTop;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Th.of(context);
    final t = app.t;
    final lm = app.lm;
    if (_top != app.scrollTop) {
      _top = app.scrollTop;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _scroll.hasClients) scrollSoft(_scroll, 0, motion(context, MD.step), curve: Curves.easeOutCubic);
      });
    }
    // the last written simulation at this level, and the last HSKK mock
    final hk = app.spkLog.mocks;
    final hasBct = (app.lm.bct?.of('a').length ?? 0) >= 70 || (app.lm.bct?.of('b').length ?? 0) >= 150;
    // the latest results of both mock tests together, newest first
    final recent = <({num at, String name, String score, bool short, int lv})>[
      for (final m in lm.mocks)
        if (m.length > 3)
          (
            at: m[0] as num,
            name: m[1] >= 101 ? (m[1] == 101 ? t.exBctA : t.exBctB) : '${t.exHsk.replaceAll('HSK', '').trim()} HSK ${m[1]}'.trim(),
            score: '${m[2]}/${m[3]}',
            short: _isShort(m),
            lv: (m[1] as num).toInt(),
          ),
      for (final m in hk)
        (at: m[0] as num, name: '${t.exHskk} ${_hkName((m[1] as num).toInt())}', score: '${m[2]}/100', short: false, lv: 0),
    ]..sort((a, b) => b.at.compareTo(a.at));
    void hsk() {
      app.mockMode = true;
      app.mockPick = 'hsk';
      app.go('quiz');
    }

    void bct() {
      app.mockMode = true;
      app.mockPick = 'bct';
      app.mockSec = null;
      app.go('quiz');
    }

    final hskWorld = !app.bctMode;
    // HSK world (Josh, alpha-64): one pill picks the test, the ground under it changes; BCT world: its own
    final (Widget ground, List<Widget> sheet) = hskWorld
        ? switch (_exTab) {
            1 => (const _HskkHero(), const [_HskkParts()]),
            2 => (const _BreakHero(), const [BreakParts()]),
            _ => (_MockHero(onStart: hsk), const [_AbilityCard()]),
          }
        : (_BctHero(onStart: bct), [if (hasBct) const _BctProgressCard(), const _RankCard(), const _BctParts()]);
    return ScenePage(
      controller: _scroll,
      mark: hskWorld ? 'hall' : 'bank',
      gap: 46,
      end: lowRoom(context) ? 16 : MediaQuery.paddingOf(context).bottom + 84,
      head: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: 48, child: Align(alignment: Alignment.centerLeft, child: ScreenTitle(title: hskWorld ? t.exTitle : t.exTitleBct))),
          if (hskWorld) ...[
            const SizedBox(height: 6),
            SegPill(
              wide: true,
              height: 48,
              items: ['HSK', 'HSKK', t.btT],
              selected: _exTab,
              label: t.exPick,
              onSelect: (i) => setState(() => _exTab = i),
            ),
          ],
        ],
      ),
      ground: HuhuTourAnchor(
        id: 'exam.hero',
        child: Rise(
          1,
          child: SoftSize(cut: false, child: PageTurn(id: hskWorld ? _exTab : -1, at: _exTab, child: ground)),
        ),
      ),
      children: [
        HuhuTourAnchor(
          id: 'exam.chart',
          child: PageTurn(id: hskWorld ? _exTab : -1, at: _exTab, child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!hskWorld || _exTab == 0) const _HalfPapers(),
              for (final (i, w) in sheet.indexed) ...[if (i > 0) const SizedBox(height: 10), w],
            ],
          )),
        ),
        if (recent.isNotEmpty) ...[
          CalmH(t.exHist),
          CalmList([
            // a written paper kept on this phone opens its review again
            for (final m in recent.take(5))
              CalmRow(
                title: m.name,
                sub: [app.dateS(app.tDate(m.at)), if (m.short) app.pap.shortTag].join(', '),
                end: m.score,
                onTap: m.lv > 0 && PaperKeep.doneAt(m.at) != null ? () => app.startPaper(m.lv, review: m.at) : null,
              ),
          ]),
        ],
      ],
    );
  }
}

bool _isShort(List m) => m.length > 6 && m[6] == 1;

/// the last score of a level: of a full paper if there is one, a short one is called that
String? _lastScore(int L) {
  final all = app.lm.mocks.where((m) => m.length > 3 && m[1] == L).toList();
  final m = all.where((m) => !_isShort(m)).lastOrNull ?? all.lastOrNull;
  return m == null ? null : '${m[2]}/${m[3]}${_isShort(m) ? ' (${app.pap.shortTag})' : ''}';
}

/// the simulation level the Tests page shows: the one chosen last, else the word list's
int get _simL => (app.simLv > 0 && app.levelOpen(app.simLv) ? app.simLv : app.trainLevel).clamp(1, 6);

/// papers left half-way: a tap goes on with them
class _HalfPapers extends StatelessWidget {
  const _HalfPapers();
  @override
  Widget build(BuildContext context) {
    final t = app.t, x = app.pap;
    final rows = [
      for (final l in PaperKeep.levels)
        if ((l >= 101) == app.bctMode)
          if (PaperKeep.half(l) case final j?) (l, j),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: CalmList([
        for (final (l, j) in rows)
          CalmRow(
            icon: (FI.clock, Pig.och),
            title: '${x.halfT}: ${l == 101 ? t.exBctA : (l == 102 ? t.exBctB : 'HSK $l')}',
            sub: _halfSub(j),
            onTap: () => app.startPaper(l),
          ),
      ]),
    );
  }

  static String _halfSub(Map j) {
    try {
      final secs = j['s'] as List;
      var n = 0;
      for (final s in secs) {
        for (final p in s['p'] as List) {
          n += (p[1] as List).length;
        }
      }
      return app.pap.halfAt((j['a'] as Map).values.where((v) => '$v'.trim().isNotEmpty).length, n);
    } catch (_) {
      return '';
    }
  }
}

String _hkName(int lv) => switch (lv) {
  1 => app.t.hkL1,
  2 => app.t.hkL2,
  _ => app.t.hkL3,
};

/// the breakthrough (雷劫): when it opens (圆满, 80 %) and where the realm stands now; the realm sheet holds the tests
int _exTab = 0; // the Ujian pill, kept while the app runs (not stored)

/// the Tests tab with the breakthrough in front
void openBreakTab() {
  _exTab = 2;
  app.go('exam');
}

/// the BCT rank exam: its paper and its words
class _RankCard extends StatelessWidget {
  const _RankCard();
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final t = app.t;
    final i = app.bctInfo;
    if (i.top) return CalmList([CalmRow(han: '升', title: t.exRankTop, sub: t.brTop)]);
    final next = i.rank + 1;
    final need = BctRank.thr[next];
    final book = BctRank.paper[next].isEmpty ? 'a' : BctRank.paper[next];
    final cut = (BctRank.cut[math.max(1, next)] * 100).round();
    return CalmList([
      CalmRow(
        han: '升',
        title: t.exRankT(rankMeaning(next)),
        sub: t.exRankNeed(app.fmt(need), book.toUpperCase(), cut),
        trailing: i.solid < need ? Icon2(I.lock, size: 17, color: p.soft, width: 2.2) : null,
        onTap: () => openRankPath(context),
      ),
    ]);
  }
}

/// the parts of a paper as rows: an icon, the name, how much, and how ready this skill is as a bar in its own colour
class _PartRows extends StatelessWidget {
  final List<(FShape, Pig, String, String, double?)> rows;
  final String? foot;
  const _PartRows(this.rows, {this.foot});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    return CalmList([
      for (final (ic, pig, n, q, v) in rows)
        RowAt(CalmRow.words, MergeSemantics(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 11, 16, 11),
            child: Row(
              children: [
                FlatIcon(ic, pig: pig, size: 30),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // (how much goes under the name when the two do not fit: a narrow phone with large text)
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 10,
                        children: [
                          Text(n, style: F.s(16, w: FontWeight.w600, c: p.fg, h: 1.3)),
                          Text(q, style: F.s(14, c: p.soft, feat: F.tab)),
                        ],
                      ),
                      if (v != null) ...[
                        const SizedBox(height: 6),
                        ExcludeSemantics(child: FillBar(value: v, color: pigOf(p, pig).$1, height: 5)),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        )),
      if (foot != null)
        Padding(padding: const EdgeInsets.fromLTRB(16, 11, 16, 12), child: Text(foot!, style: F.s(14, w: FontWeight.w600, c: p.fg, h: 1.35))),
    ]);
  }
}

(FShape, Pig) _secIcon(String k) => switch (k) {
  'listen' => (FI.ears, Pig.mal),
  'read' => (FI.book, Pig.az),
  _ => (FI.pencil, Pig.och),
};

/// what stands on the ground of each test: a small line with its value, the name, how long it is, the button(s)
class _TestHead extends StatelessWidget {
  final String meta, title, sub;
  final String? value;
  final Widget? more;
  final Widget button;
  const _TestHead({required this.meta, this.value, required this.title, required this.sub, this.more, required this.button});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final st = F.s(14, w: FontWeight.w600, c: p.fg, h: 1.3);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(meta, style: st)),
            if (value != null) Text(value!, style: st.copyWith(fontFeatures: F.tab)),
          ],
        ),
        const SizedBox(height: 3),
        Semantics(header: true, child: Text(title, style: F.s(25, w: FontWeight.w700, c: p.fg, h: 1.2, ls: -.3))),
        const SizedBox(height: 2),
        Text(sub, style: F.s(14, c: p.soft, h: 1.4)),
        ?more,
        const SizedBox(height: 14),
        button,
      ],
    );
  }
}

/// the same card in the BCT world, from what is already kept: the rank tower as five pillars (where the solid words
/// stand), the practice papers against the next rank's pass line, and the ledger's 14 days
class _BctProgressCard extends StatefulWidget {
  const _BctProgressCard();
  @override
  State<_BctProgressCard> createState() => _BctProgressCardState();
}

int _bprgTab = 0;

class _BctProgressCardState extends State<_BctProgressCard> {
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final i = app.bctInfo;
    final next = i.top ? i.rank : i.rank + 1;
    final book = BctRank.paper[next].isEmpty ? 'a' : BctRank.paper[next];
    final cut = (BctRank.cut[math.max(1, next)] * 100).round();
    final lv = book == 'b' ? 102 : 101;
    final all = [
      for (final m in app.lm.mocks)
        if (m.length > 3 && m[1] == lv && !(m.length > 6 && m[6] == 1)) m,
    ];
    final mocks = all.length > 8 ? all.sublist(all.length - 8) : all;
    final mk = [for (final m in mocks) (m[2] as num) / math.max(1, m[3] as num) * 100];
    final days = ledgerDays();
    final ins = days.fold<int>(0, (a, d) => a + d.$1), outs = days.fold<int>(0, (a, d) => a + d.$2);
    final now = app.lm.dayDate(app.lm.today());
    final Widget chart;
    final String line;
    Widget empty(String s) => SizedBox(
      height: 150,
      child: Center(
        child: Text(
          s,
          textAlign: TextAlign.center,
          style: F.s(13, c: p.soft, h: 1.4),
        ),
      ),
    );
    switch (_bprgTab) {
      case 1:
        chart = mk.isEmpty
            ? empty(t.prgNoMock)
            : TrendChart(
                values: mk,
                labels: [for (final m in mocks) app.dateS(app.tDate(m[0] as num))],
                color: p.sky.primary,
                pass: cut.toDouble(),
                passLabel: t.exRankLine(cut),
                maxY: 100,
                fmt: (v) => '${v.round()}',
                semantics: '${t.prgMock} BCT ${book.toUpperCase()}: ${mk.map((v) => v.round()).join(', ')}',
              );
        line = mk.isEmpty ? '' : t.prgMockLine('${mk.last.round()}', all.length);
      case 2:
        chart = ins + outs == 0
            ? empty(t.prgNoLedger)
            : TrendChart(
                values: [for (final d in days) d.$1.toDouble()],
                labels: [
                  for (var k = 0; k < days.length; k++)
                    k == days.length - 1 ? t.prgNow : app.dateS(now.subtract(Duration(days: days.length - 1 - k))),
                ],
                color: th.acc,
                bars: true,
                fmt: (v) => '+${v.round()}',
                semantics: '${t.ldT}: ${days.map((d) => '+${d.$1} −${d.$2}').join(', ')}',
              );
        line = ins + outs == 0 ? '' : t.prgLedgerLine(app.fmt(ins), app.fmt(outs));
      default:
        chart = const _RankPillars();
        line = i.top
            ? t.brTop
            : i.waitExam
            ? t.brExam(i.examBook.toUpperCase())
            : t.prgRankLine(app.fmt(i.toNext), rankMeaning(next));
    }
    return Paper(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            t.prgT,
            style: F.s(20, family: F.news, w: FontWeight.w500, c: p.fg),
          ),
          const SizedBox(height: 12),
          SegPill(
            wide: true,
            height: 48,
            items: [t.prgRank, t.prgMock, t.prgLedger],
            selected: _bprgTab,
            label: t.prgT,
            onSelect: (k) => setState(() => _bprgTab = k),
          ),
          const SizedBox(height: 10),
          PageTurn(id: _bprgTab, at: _bprgTab, child: chart),
          if (line.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              line,
              style: F.s(12.5, c: p.soft, h: 1.4, feat: F.tab),
            ),
          ],
        ],
      ),
    );
  }
}

/// the five ranks as pillars that rise like the tower's floors: passed ranks full, the current one filled to where
/// its solid words stand, a later one shows words already gathered for it in a lighter fill
class _RankPillars extends StatelessWidget {
  const _RankPillars();
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final i = app.bctInfo;
    double fill(int r) {
      if (r < i.rank) return 1;
      final lo = BctRank.thr[r], hi = BctRank.thr[r + 1];
      return ((i.solid - lo) / math.max(1, hi - lo)).clamp(0.0, 1.0);
    }

    return Semantics(
      label:
          '${t.prgRank}: ${BctRank.names[i.rank]}, ${t.brWords(app.fmt(i.solid), app.fmt(BctRank.thr[math.min(i.rank + 1, BctRank.thr.length - 1)]))}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 126,
            child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: motion(context, MD.ceremony),
          curve: Curves.easeOutCubic,
          builder: (c, k, _) => Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var r = 0; r < BctRank.names.length; r++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (r == i.rank)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                app.fmt((i.solid * k).round()),
                                maxLines: 1,
                                style: F.s(12, w: FontWeight.w700, c: p.fg, feat: F.tab),
                              ),
                            ),
                          ),
                        SizedBox(
                          height: 46.0 + r * 15,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: p.sunk.withValues(alpha: .7),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: r == i.rank ? th.acc : p.line, width: r == i.rank ? 1.4 : 1),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(9),
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: FractionallySizedBox(
                                  heightFactor: fill(r) * k,
                                  widthFactor: 1,
                                  child: ColoredBox(
                                    color: r < i.rank
                                        ? p.sky.primary
                                        : r == i.rank
                                        ? th.acc
                                        : th.acc.withValues(alpha: .4),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
          const SizedBox(height: 6),
          // the five names in one size: the longest word decides it, and a long name takes two lines
          LayoutBuilder(
            builder: (context, box) {
              const pad = 2.0;
              final names = [for (var r = 0; r < BctRank.names.length; r++) rankMeaning(r)];
              final st = F.s(12, w: FontWeight.w700, h: 1.15);
              final room = box.maxWidth / names.length - 2 * pad;
              final widest = [for (final n in names) for (final w in n.split(' ')) textWidth(context, w, st)].reduce(math.max);
              final size = math.min(12.0, 12 * room / widest);
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var r = 0; r < names.length; r++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: pad),
                        child: Text(
                          names[r],
                          textAlign: TextAlign.center,
                          style: F.s(size, raw: true, w: r == i.rank ? FontWeight.w700 : FontWeight.w500, c: r <= i.rank ? p.fg : p.soft, h: 1.15),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// v14 · hidup (Josh: "the Tests tab lacks a picture of the progress"): one card, three charts that draw
/// themselves: the level's solid words week by week (with the next two weeks dashed at the current pace and when
/// 圆满 is expected), the simulations against the pass mark, and accuracy day by day
class ProgressCard extends StatefulWidget {
  const ProgressCard({super.key});
  @override
  State<ProgressCard> createState() => _ProgressCardState();
}

int _prgTab = 0;

class _ProgressCardState extends State<ProgressCard> {
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final lm = app.lm;
    final l = lm.progressLevel();
    final tr = app.memo('trend$l', () => lm.solidTrend(l));
    final total = app.by(l).length;
    final fc = app.memo('forecast', lm.forecast);
    final rate = (fc?['rate'] as num?)?.toDouble() ?? 0;
    final dFull = (fc?['dFull'] as num?)?.toInt();
    final now = app.lm.dayDate(app.lm.today());
    final wk = tr.length > 1 ? tr.last - tr[tr.length - 2] : 0;
    final mocks = [
      for (final m in lm.mocks)
        if (m.length > 3 && m[1] == app.trainLevel.clamp(1, 6)) m,
    ];
    final mk = [
      for (final m in mocks.length > 8 ? mocks.sublist(mocks.length - 8) : mocks)
        (m[2] as num) / math.max(1, m[3] as num) * 100,
    ];
    final acc = app.memo('acc14', lm.dailyAcc);
    final days = acc.where((d) => d.$2 > 0).length;
    final sumOk = acc.fold<int>(0, (a, d) => a + d.$1), sumAll = acc.fold<int>(0, (a, d) => a + d.$2);
    String wkLabel(int i) =>
        i == tr.length - 1 ? t.prgNow : app.dateS(now.subtract(Duration(days: 7 * (tr.length - 1 - i))));
    final Widget chart;
    final String line;
    switch (_prgTab) {
      case 1:
        chart = mk.isEmpty
            ? SizedBox(
                height: 150,
                child: Center(
                  child: Text(
                    t.prgNoMock,
                    textAlign: TextAlign.center,
                    style: F.s(13, c: p.soft, h: 1.4),
                  ),
                ),
              )
            : TrendChart(
                values: mk,
                labels: [
                  for (final m in mocks.length > 8 ? mocks.sublist(mocks.length - 8) : mocks)
                    app.dateS(app.tDate(m[0] as num)),
                ],
                color: th.acc,
                pass: 60,
                passLabel: t.exPassLine,
                maxY: 100,
                fmt: (v) => '${v.round()}',
                semantics: '${t.prgMock}: ${mk.map((v) => v.round()).join(', ')}',
              );
        line = mk.isEmpty ? '' : t.prgMockLine('${mk.last.round()}', mocks.length);
      case 2:
        chart = sumAll == 0
            ? SizedBox(
                height: 150,
                child: Center(
                  child: Text(t.prgNoAcc, style: F.s(13, c: p.soft)),
                ),
              )
            : TrendChart(
                values: [for (final d in acc) d.$2 == 0 ? 0.0 : 100.0 * d.$1 / d.$2],
                labels: [
                  for (var i = 0; i < acc.length; i++)
                    i == acc.length - 1 ? t.prgNow : app.dateS(now.subtract(Duration(days: acc.length - 1 - i))),
                ],
                color: th.acc,
                bars: true,
                maxY: 100,
                fmt: (v) => '${v.round()}%',
                semantics:
                    '${t.prgAcc}: ${acc.map((d) => d.$2 == 0 ? '-' : '${(100 * d.$1 / d.$2).round()}%').join(', ')}',
              );
        line = sumAll == 0 ? '' : t.prgAccLine((100 * sumOk / sumAll).round(), days);
      default:
        chart = TrendChart(
          values: [for (final v in tr) v.toDouble()],
          labels: [for (var i = 0; i < tr.length; i++) wkLabel(i)],
          proj: rate > 0 ? [tr.last + rate * 7, tr.last + rate * 14] : const [],
          color: th.acc,
          fmt: (v) => app.fmt(v.round()),
          semantics: '${t.prgSolid}: ${tr.join(', ')}',
        );
        line =
            '${t.prgSolidLine(app.fmt(tr.last), app.fmt(total), l)}${dFull != null ? ' · ${t.prgEta(app.dateS(now.add(Duration(days: dFull))))}' : ''}';
    }
    return Paper(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // side by side, or the title on a line of its own when the text is large
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 6,
            children: [
              Text(
                t.prgT,
                style: F.s(20, family: F.news, w: FontWeight.w500, c: p.fg),
              ),
              if (wk > 0) SoftPill('↑ ${t.prgWeek(app.fmt(wk))}', bg: p.sky.mint, ink: p.sky.mintInk),
            ],
          ),
          const SizedBox(height: 12),
          SegPill(
            wide: true,
            height: 48,
            items: [t.prgSolid, t.prgMock, t.prgAcc],
            selected: _prgTab,
            label: t.prgT,
            onSelect: (i) => setState(() => _prgTab = i),
          ),
          const SizedBox(height: 10),
          PageTurn(id: _prgTab, at: _prgTab, child: chart),
          if (line.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              line,
              style: F.s(12.5, c: p.soft, h: 1.4, feat: F.tab),
            ),
          ],
        ],
      ),
    );
  }
}

/// the simulation of your level
class _MockHero extends StatelessWidget {
  final VoidCallback onStart;
  const _MockHero({required this.onStart});
  @override
  Widget build(BuildContext context) {
    final t = app.t, d = app.dna, f = app.flat;
    final L = _simL;
    final paper = paperShape(L);
    void go(bool short) {
      app.mockShort = short;
      app.saveUI();
      onStart();
    }

    return _TestHead(
      meta: f.lastScore,
      value: _lastScore(L) ?? f.noneYet,
      title: t.exSim(L),
      sub: '${t.exQs(paper.n.fold<int>(0, (a, b) => a + b))}, ${d.about(paper.min.fold<int>(0, (a, b) => a + b))}',
      button: TwoBtn(label: t.exStart, onTap: () => go(false), second: f.shortBtn, onSecond: () => go(true)),
    );
  }
}

/// how far the level is, and how ready each section of its paper (listening = sound, reading = meaning, writing =
/// recall): bars only, one number for the level
class _AbilityCard extends StatelessWidget {
  const _AbilityCard();
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final t = app.t, f = app.flat;
    final lm = app.lm;
    final L = _simL;
    final pct = app.levelPct(L);
    final paper = paperShape(L);
    final sk = app.memo('skr$L', () => lm.skillReady(L));
    const key = {'listen': 's', 'read': 'm', 'write': 'f'};
    final secs = [for (var i = 0; i < 3; i++) if (paper.n[i] > 0) i];
    int val(int i) => sk[key[LM.mockSections[i]]] ?? 0;
    var lo = secs.isEmpty ? -1 : secs.reduce((a, b) => val(b) < val(a) ? b : a);
    // the weakest is named only when it really trails (3 points or more behind the best)
    if (lo >= 0 && secs.map(val).reduce(math.max) - val(lo) < 3) lo = -1;
    final fc = app.memo('forecast', lm.forecast);
    final dFull = lm.realm() == L ? (fc?['dFull'] as num?)?.toInt() : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Paper(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: Text(f.ability(L), style: F.s(16, w: FontWeight.w700, c: p.fg))),
                  Text('$pct%', style: F.s(16, w: FontWeight.w700, c: p.fg, feat: F.tab)),
                ],
              ),
              const SizedBox(height: 6),
              CutBar(value: pct / 100, cut: pct >= 100 ? null : .8),
              if (pct < 80) ...[
                const SizedBox(height: 4),
                Text(f.upAt(dFull == null ? null : app.dateS(lm.dayDate(lm.today() + dFull))), style: F.s(14, c: p.soft, h: 1.35)),
              ],
            ],
          ),
        ),
        CalmH(f.readyH),
        _PartRows([
          for (final i in secs)
            () {
              final (ic, pig) = _secIcon(LM.mockSections[i]);
              return (ic, pig, L10.text(t.partN[LM.mockSections[i]]), t.exQs(paper.n[i]), val(i) / 100);
            }(),
        ], foot: lo < 0 || secs.length < 2 ? null : f.weakest(L10.text(t.partN[LM.mockSections[lo]]))),
      ],
    );
  }
}

int get _hkLv => app.hkLv.clamp(1, app.hkOpenTo);

/// the HSKK mock of the level you have opened
class _HskkHero extends StatelessWidget {
  const _HskkHero();
  @override
  Widget build(BuildContext context) {
    final t = app.t, f = app.flat;
    final lv = _hkLv;
    final last = [
      for (final m in app.spkLog.mocks)
        if (m.length > 2 && m[1] == lv) (m[2] as num).toInt(),
    ];
    final paper = hkPaper(lv);
    return _TestHead(
      meta: f.lastScore,
      value: last.isEmpty ? f.noneYet : '${last.last}/100',
      title: '${t.exHskk} ${_hkName(lv)}',
      sub: '${t.exQs(paper.fold<int>(0, (a, x) => a + x.$2))}, ${app.dna.about(hkMockMin(lv))}',
      button: TwoBtn(label: t.exStart, onTap: () => app.startHk(lv, mock: true)),
    );
  }
}

class _HskkParts extends StatelessWidget {
  const _HskkParts();
  @override
  Widget build(BuildContext context) => _PartRows([
    for (final x in hkPaper(_hkLv))
      () {
        final (ic, pig) = hkIcon(x.$1);
        return (ic, pig, hkKindShort(x.$1), app.t.exQs(x.$2), null);
      }(),
  ]);
}

/// the breakthrough of your realm: how far it is and what to do about it. An untested learner gets the placement test
/// the same way.
class _BreakHero extends StatelessWidget {
  const _BreakHero();
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final t = app.t, d = app.dna, f = app.flat;
    final lm = app.lm;
    final r = lm.realm();
    void go() => app.openRealm?.call(context);
    if (r == 0) {
      return _TestHead(meta: t.btT, title: t.exRealm, sub: t.exRealmD, button: TwoBtn(label: t.exRealm, onTap: go));
    }
    final pct = app.realmPct(r);
    final open = lm.btOpen();
    final last = lm.isFinal(r);
    final mk = lm.makeupOpen();
    final fc = app.memo('forecast', lm.forecast);
    final dFull = (fc?['dFull'] as num?)?.toInt();
    final l = lm.realmLevel(r);
    return _TestHead(
      meta: open ? d.isOpen.replaceRange(0, 1, d.isOpen[0].toUpperCase()) : f.ability(l),
      value: '$pct%',
      // (nothing is said about what lies past the last level)
      title: last || mk || l >= 6 ? app.mapc.last : app.mapc.up(l + 1),
      sub: last || open ? d.passRule((LM.cutOf(mk ? 6 : l) * 100).round()) : f.upAt(dFull == null ? null : app.dateS(lm.dayDate(lm.today() + dFull))),
      more: Padding(padding: const EdgeInsets.only(top: 6), child: CutBar(value: pct / 100, cut: last ? null : .8, color: p.sky.primary)),
      button: TwoBtn(
        label: open ? t.exBtGo : d.strengthen(l),
        onTap: open ? go : () => app.startSession(app.memo('plan', () => lm.plan()).status == 'done'),
        second: open ? null : t.exBtSee,
        onSecond: go,
      ),
    );
  }
}

/// what the breakthrough asks, each part with its own icon
class BreakParts extends StatelessWidget {
  const BreakParts({super.key});
  @override
  Widget build(BuildContext context) {
    final lm = app.lm, d = app.dna;
    final r = lm.realm();
    if (r == 0 || lm.isFinal(r)) return const SizedBox.shrink();
    final l = lm.makeupOpen() ? 6 : lm.realmLevel(r);
    final strikes = LM.strikes.where((s) => (!s.band || l >= 7) && (!s.tts || app.ttsOK)).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CalmH('${d.inTest}, ${d.passPct((LM.cutOf(l) * 100).round())}'),
        _PartRows([
          for (final s in strikes)
            () {
              final (ic, pig) = strikeIcon(s.k);
              return (ic, pig, strikeName(s.k), d.qs(s.n), null);
            }(),
        ]),
      ],
    );
  }
}

(FShape, Pig) strikeIcon(String k) => switch (k) {
  'shi' => (FI.slips, Pig.och),
  'yi' => (FI.pencil, Pig.och),
  'ting' => (FI.ears, Pig.mal),
  'du' => (FI.book, Pig.az),
  'yu' => (FI.puzzle, Pig.mal),
  _ => (FI.clock, Pig.cin),
};

/// a strike in one plain name: of "Recall · type the pinyin" what is done in it
String strikeName(String k) => L10.text(app.t.strike[k]).split(' · ').last.capital;

extension Capital on String {
  String get capital => isEmpty ? this : '${characters.first.toUpperCase()}${characters.skip(1)}';
}

/// Tests BCT: the practice paper the next rank asks for (BCT A up to the third rank, B after), and the real exam's date
class _BctHero extends StatelessWidget {
  final VoidCallback onStart;
  const _BctHero({required this.onStart});
  @override
  Widget build(BuildContext context) {
    final t = app.t, f = app.flat;
    final lv = _bctLv();
    final last = _lastScore(lv);
    final paper = paperShape(lv);
    final ex = bctExamPill(context);
    return _TestHead(
      meta: last == null ? t.exBctStyle : f.lastScore,
      value: last,
      title: lv == 102 ? t.exBctB : t.exBctA,
      sub: '${t.exQs(paper.n.fold<int>(0, (a, b) => a + b))}, ${app.dna.about(paper.min.fold<int>(0, (a, b) => a + b))}',
      button: TwoBtn(label: t.exStartBct, onTap: onStart, second: ex?.text ?? f.setDate, onSecond: () => openBctExamSheet(context)),
    );
  }
}

int _bctLv() {
  final i = app.bctInfo;
  final next = i.top ? i.rank : i.rank + 1;
  return BctRank.paper[next] == 'b' ? 102 : 101;
}

class _BctParts extends StatelessWidget {
  const _BctParts();
  @override
  Widget build(BuildContext context) {
    final t = app.t;
    final paper = paperShape(_bctLv());
    return _PartRows([
      for (var k = 0; k < 3; k++)
        if (paper.n[k] > 0)
          () {
            final (ic, pig) = _secIcon(LM.mockSections[k]);
            return (ic, pig, L10.text(t.partN[LM.mockSections[k]]), '${t.exQs(paper.n[k])}, ${t.exMin(paper.min[k])}', null);
          }(),
    ]);
  }
}
