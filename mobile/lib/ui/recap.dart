/// Kilas balik / the look back (app/wrap.dart): one page (Josh, 23 Dec 2026, mock p7): a sentence, the
/// answers day by day, what was earned, and what to do next. A pill on Home opens the one
/// waiting (Monday: the week; the 1st: the month; January's first week: the year); the Soul Sea keeps them all.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../app/app.dart';
import '../app/laoshi.dart';
import '../app/laoshi_coach.dart';
import '../app/laoshi_i18n.dart';
import '../app/wrap.dart';
import '../data/reward_data.dart';
import '../engine/learn.dart' show Json;
import 'calm_kit.dart';
import 'focus.dart';
import 'glass.dart';
import 'icons.dart';
import 'kit.dart';
import 'laoshi.dart' show coachPartText, openCoachPart, runLaoshiAction;
import 'share.dart' show drawRecap, openPngShare;
import 'rewards.dart' show RwBadge, openReward;
import 'theme.dart';

/// the period's name: "1–7 Des", "Desember 2026", "2026"
String wrapName(Recap w) {
  final a = app.lm.dayDate(w.from), b = app.lm.dayDate(w.to);
  return switch (w.kind) {
    'year' => '${a.year}',
    'month' => DateFormat.yMMMM(app.intlLoc).format(a),
    // Indonesian and Vietnamese: "12–18 Oktober" inside one month
    _ when a.month == b.month && (app.lang == 'id' || app.lang == 'vi') => '${a.day}–${DateFormat.MMMMd(app.intlLoc).format(b)}',
    _ => '${DateFormat.MMMd(app.intlLoc).format(a)} – ${DateFormat.MMMd(app.intlLoc).format(b)}',
  };
}

/// the pill on Home in place of the date while a look back waits
class WrapPill extends StatelessWidget {
  final Recap w;
  const WrapPill(this.w, {super.key});
  @override
  Widget build(BuildContext context) {
    final t = app.t;
    final label = switch (w.kind) {
      'year' => t.wrPillY(app.lm.dayDate(w.from).year),
      'month' => t.wrPillM,
      _ => t.wrPillW,
    };
    return SoftPill(
      '$label ›',
      label: label,
      onTap: () {
        app.recapOpen = w;
        app.wraps.markSeen(w);
        app.go('recap');
      },
    );
  }
}

class RecapScreen extends StatefulWidget {
  const RecapScreen({super.key});
  @override
  State<RecapScreen> createState() => _RecapState();
}

class _RecapState extends State<RecapScreen> {
  final _scroll = ScrollController();
  Recap? w = app.recapOpen;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = app.t;
    final pad = MediaQuery.paddingOf(context);
    final cur = w;
    if (cur == null) return _archive(context, math.max(16.0, (MediaQuery.sizeOf(context).width - 680) / 2), pad);
    return CalmPage(
      title: wrapName(cur),
      controller: _scroll,
      onBack: app.recapOpen == null ? () => setState(() => w = null) : null,
      trailing: [
        if (!cur.empty)
          Press(
            onTap: () => openPngShare(
              context,
              title: t.wrShareT,
              png: drawRecap(cur, wrapName(cur)),
              text: t.wrShareTxt(wrapName(cur)),
              label: '${t.wrT} · ${wrapName(cur)}',
            ),
            scale: .92,
            label: t.wrShareT,
            child: SizedBox(
              width: 48,
              height: 48,
              child: Center(child: Icon2(I.share, size: 21, color: Th.pal(context).fg)),
            ),
          ),
      ],
      children: _story(context, cur),
    );
  }

  /// the answers of each day of a week: [right, asked]
  List<(int, int)> _days(Recap w) => app.memo('wrDays${w.key}', () {
    final lm = app.lm;
    final out = [for (var i = w.from; i <= w.to; i++) (0, 0)];
    for (final list in [lm.logR, lm.logA]) {
      for (final e in list) {
        final d = lm.dayOf(e.t) - w.from;
        if (d < 0 || d >= out.length || e.f & (8 | 16 | 32) != 0) continue;
        out[d] = (out[d].$1 + (e.g > 1 ? 1 : 0), out[d].$2 + 1);
      }
    }
    return out;
  });

  List<Widget> _story(BuildContext context, Recap w) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final d = app.dna;
    final n = w.now;
    int v(Json? j, String k) => (j?[k] as num? ?? 0).toInt();
    if (w.empty) {
      return [
        SkySay(d.restWeek),
        Paper(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(t.wrEmpty, style: F.s(17, c: p.fg, h: 1.45)),
              const SizedBox(height: 16),
              GoBtn(label: t.wrStart, wide: true, onTap: () => app.startSession(false, quick: true)),
            ],
          ),
        ),
      ];
    }
    final span = w.to - w.from + 1;
    final week = w.kind == 'week';
    final days = week ? _days(w) : const <(int, int)>[];
    // a bar a day, a week (its Monday) or a month
    final bars = week
        ? [for (final (i, x) in days.indexed) (LaoshiCopy(app.lang).dayNames[i % 7], x.$2)]
        : [
            for (final r in w.parts)
              (
                (w.kind == 'year' ? DateFormat.MMM(app.intlLoc) : DateFormat.d(app.intlLoc)).format(app.lm.dayDate(v(r, 'from'))),
                v(r, 'a'),
              ),
          ];
    final most = bars.fold<int>(0, (a, x) => math.max(a, x.$2));
    // one bar stands out, or none
    final top = most > 0 && bars.where((x) => x.$2 == most).length == 1 ? bars.indexWhere((x) => x.$2 == most) : -1;
    // a week tells its best day, a longer time all of it
    final (ok, asked) = week && top >= 0 ? days[top] : (v(n, 'ok'), v(n, 'a'));
    final answers = asked == 0 ? '' : (ok == asked ? d.answersAll(app.fmt(asked)) : d.answersLine(app.fmt(asked), (ok * 100 / asked).round()));
    final faded = ((n['fd'] as List?) ?? const []).length;
    final tail = [if (v(n, 'so') > 0) d.solidNow(v(n, 'so')), if (faded > 0) d.fading(faded)].join(' ');
    final got = [
      for (final x in (n['rw'] as List?) ?? const [])
        if (rwById.containsKey('$x')) '$x',
    ];
    return [
      SkySay(week && v(n, 'd') >= span ? d.everyDay : d.daysOf(v(n, 'd'), span)),
      Paper(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (most > 0) ...[
              Semantics(
                label: [for (final (l, x) in bars) '$l $x'].join(', '),
                child: ExcludeSemantics(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final (i, (l, x)) in bars.indexed) ...[
                        if (i > 0) SizedBox(width: bars.length > 8 ? 4 : 9),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                height: x == 0 ? 6 : math.max(14, 92 * x / most),
                                decoration: BoxDecoration(
                                  color: x == 0 ? p.fgA(.10) : (i == top || top < 0 ? th.acc : th.acc.withValues(alpha: .5)),
                                  borderRadius: BorderRadius.circular(x == 0 ? 3 : 10),
                                ),
                              ),
                              const SizedBox(height: 7),
                              FittedBox(fit: BoxFit.scaleDown, child: Text(l, maxLines: 1, style: F.s(14, c: p.soft, h: 1.2))),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
            ],
            Text(
              [
                if (week && top >= 0) d.bestDay(DateFormat.EEEE(app.intlLoc).format(app.lm.dayDate(w.from + top))),
                if (answers.isNotEmpty) answers,
                if (tail.isNotEmpty) tail,
                if (answers.isEmpty && tail.isEmpty) t.wrMin(v(n, 'm')).replaceAll(RegExp('<[^>]*>'), ''),
              ].join(' '),
              style: F.s(17, c: p.fg, h: 1.45),
            ),
          ],
        ),
      ),
      if (got.isNotEmpty) ...[
        const SizedBox(height: 12),
        Paper(
          padding: EdgeInsets.zero,
          child: Press(
            onTap: () => got.length == 1 ? openReward(context, got.first) : app.go('koleksi'),
            scale: .985,
            label: '${d.newReward}, ${tr(rwById[got.first]!.name, app.lang)}',
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 16, 12),
              child: Row(
                children: [
                  RwBadge(got.first, size: 74),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(d.newReward, style: F.s(14, c: p.soft)),
                        Text(tr(rwById[got.first]!.name, app.lang), style: F.s(17, w: FontWeight.w800, c: p.fg, h: 1.3)),
                        if (got.length > 1) Text(d.moreRewards(got.length - 1), style: F.s(14, c: p.soft)),
                      ],
                    ),
                  ),
                  Icon2(I.chevRight, size: 17, color: p.soft),
                ],
              ),
            ),
          ),
        ),
      ],
      const SizedBox(height: 12),
      _next(context),
    ];
  }

  /// what Laoshi would do now, its first part a tap away
  Widget _next(BuildContext context) {
    final p = Th.pal(context);
    final d = app.dna;
    final plan = LaoshiCoach.plan(app, LaoshiEngine.compute(app, bctMode: false, budgetMin: 20), LaoshiCoach.minutesOf(app));
    final names = [for (final x in plan.parts.take(2)) coachPartText(x).$2];
    final then = names.length > 1 ? names[1] : null;
    return Paper(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const HuhuFace(62),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(d.nextUp, style: F.s(14, c: p.soft)),
                    Text(
                      names.isEmpty
                          ? app.t.wrStart
                          : (then == null || then.isEmpty ? names.first : '${names.first}, ${d.then('${then[0].toLowerCase()}${then.substring(1)}')}'),
                      style: F.s(17, w: FontWeight.w800, c: p.fg, h: 1.35),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          GoBtn(
            label: d.practise,
            wide: true,
            onTap: () {
              if (LaoshiCoach.start(app, plan)) return;
              final after = plan.after;
              if (after != null) {
                openCoachPart(context, after, runLaoshiAction);
              } else {
                app.startSession(false, quick: true);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _archive(BuildContext context, double hp, EdgeInsets pad) {
    final p = Th.pal(context);
    final t = app.t;
    final all = app.memo('wrArch', app.wraps.archive);
    return Stack(
      children: [
        ListView(
          controller: _scroll,
          padding: EdgeInsets.fromLTRB(hp, pad.top + 10, hp, pad.bottom + 96),
          children: [
            Capsule(title: t.wrArchive, sub: t.wrRowSub),
            if (all.isEmpty)
              Paper(
                child: Text(t.wrNoArch, style: F.s(14.5, c: p.soft, h: 1.45)),
              )
            else
              Paper(
                padding: const EdgeInsets.fromLTRB(16, 4, 12, 4),
                child: Column(
                  children: [
                    for (var i = 0; i < all.length; i++) ...[
                      if (i > 0) Divider(height: 1, color: p.line),
                      Press(
                        onTap: () => setState(() {
                          w = all[i];
                                        }),
                        scale: .98,
                        label: '${_kindName(all[i])}, ${wrapName(all[i])}',
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      wrapName(all[i]),
                                      style: F.s(15.5, w: FontWeight.w700, c: p.fg),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${_kindName(all[i])} · ${t.wrLine(all[i].now['d'], all[i].now['a'])}',
                                      style: F.s(12.5, c: p.soft),
                                    ),
                                  ],
                                ),
                              ),
                              Icon2(I.chevRight, size: 17, color: p.soft),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
        FloatTitle(controller: _scroll, title: t.wrArchive),
      ],
    );
  }

  String _kindName(Recap w) => switch (w.kind) {
    'year' => app.t.wrYear,
    'month' => app.t.wrMonth,
    _ => app.t.wrWeek,
  };
}
