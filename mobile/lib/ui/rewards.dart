/// The collection (Koleksi, Dec 2026): the rewards of app/rewards.dart. A row in the Soul Sea opens the page; the page
/// shows the newest rewards and the three nearest; the medals (Huhu in a costume each), the titles (one can be worn),
/// the streak's treasures, the unit seals, the charm and the donors' awards open as a sheet each (Josh, 22 Dec 2026). A reward opens its sheet: the picture, what it took, when it came, its classical line.
/// New rewards arrive on Home in one sheet (a seal stamp and the "seal" buzz), then wait in the collection.
library;

import 'start_queue.dart' show startAsk;

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/haptics.dart';
import '../app/huhu_tour.dart';
import '../data/reward_data.dart';
import 'focus.dart';
import 'calm_kit.dart';
import 'glass.dart';
import 'icons.dart';
import 'kit.dart';
import 'motion.dart';
import 'sheet.dart';
import 'theme.dart';
import 'widgets.dart' show wholeScale;

/// a reward's picture; one not earned yet is its silhouette in ink (never faded)
class RwBadge extends StatelessWidget {
  static const _grey = ColorFilter.matrix([.3, .59, .11, 0, 30, .3, .59, .11, 0, 30, .3, .59, .11, 0, 30, 0, 0, 0, 1, 0]);
  final String id;
  final double size;
  final bool locked;

  /// how much of it is done: the picture is grey and its colours rise from the foot
  final double? share;
  const RwBadge(this.id, {super.key, this.size = 84, this.locked = false, this.share});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    // a donor's title not opened yet shows the scroll alone (its gold sunburst would read as a plain disc)
    final file = locked && id != rwPatronBadge && rwById[id]?.kind == RwKind.patron ? 'pLocked' : id;
    final img = Image.asset(
      'assets/badges/$file.webp',
      width: size,
      height: size,
      filterQuality: FilterQuality.medium,
      errorBuilder: (c, e, s) => SizedBox(width: size, height: size),
    );
    if (share case final v?) {
      return SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Opacity(opacity: p.dark ? .5 : .55, child: ColorFiltered(colorFilter: _grey, child: img)),
            ClipRect(
              child: Align(alignment: Alignment.bottomCenter, heightFactor: v.clamp(0.0, 1.0), child: img),
            ),
          ],
        ),
      );
    }
    if (!locked) return img;
    return ColorFiltered(
      colorFilter: ColorFilter.mode(Color.lerp(p.surface, p.soft, p.dark ? .32 : .42)!, BlendMode.srcIn),
      child: img,
    );
  }
}

/// a unit's seal: red with the level and the unit when every word of it is solid, an outline before
class UnitSeal extends StatelessWidget {
  final int level, unit;
  final bool on;
  final double size;
  const UnitSeal(this.level, this.unit, {super.key, required this.on, this.size = 44});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    const red = Color(0xFFC8372D), cream = Color(0xFFFBEEE6);
    return Transform.rotate(
      angle: on ? -.05 : 0,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: on ? red : null,
          borderRadius: BorderRadius.circular(size * .14),
          border: Border.all(color: on ? red : p.line, width: on ? 1 : 1.4),
        ),
        padding: EdgeInsets.all(size * .07),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(size * .08),
            border: on ? Border.all(color: cream.withValues(alpha: .7), width: 1) : null,
          ),
          alignment: Alignment.center,
          child: Text(
            '$unit',
            style: F.s(size * .4, raw: true, w: FontWeight.w800, c: on ? cream : p.soft, feat: F.tab, h: 1),
          ),
        ),
      ),
    );
  }
}

/// the Soul Sea's rows: the collection and the look backs
class CollectionRow extends StatelessWidget {
  const CollectionRow({super.key});
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final got = app.rw.got;
    final recent = (got.entries.toList()..sort((a, b) => b.value.compareTo(a.value)))
        .take(3)
        .map((e) => e.key)
        .toList();
    final title = app.rw.title;
    Widget row({required String label, required String sub, required Widget lead, required VoidCallback onTap}) =>
        Press(
          onTap: onTap,
          scale: .98, wash: true,
          label: '$label, $sub',
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                SizedBox(width: 72, height: 44, child: lead),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: F.s(16, w: FontWeight.w700, c: p.fg),
                      ),
                      const SizedBox(height: 2),
                      Text(sub, style: F.s(14, c: p.soft, h: 1.3)),
                    ],
                  ),
                ),
                Icon2(I.chevRight, size: 17, color: p.soft),
              ],
            ),
          ),
        );
    return Paper(
      padding: const EdgeInsets.fromLTRB(16, 4, 12, 4),
      child: Column(
        children: [
          row(
            label: t.rwT,
            sub: (title != null && rwById[title] != null)
                ? '${t.rwRowSub(app.rw.count, rwDefs.length)} · ${rwById[title]!.zh}'
                : t.rwRowSub(app.rw.count, rwDefs.length),
            lead: Stack(
              children: [
                if (recent.isEmpty) const Positioned(left: 0, top: 0, child: RwBadge('start', size: 44, locked: true)),
                for (var i = recent.length - 1; i >= 0; i--)
                  Positioned(left: i * 14.0, top: 0, child: RwBadge(recent[i], size: 44)),
              ],
            ),
            onTap: () => app.go('koleksi'),
          ),
          Divider(height: 1, color: p.line),
          row(
            label: t.wrT,
            sub: t.wrRowSub,
            lead: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: p.sky.pc, borderRadius: BorderRadius.circular(14)),
                alignment: Alignment.center,
                child: Text(
                  '顾',
                  style: F.s(22, family: F.brush, c: p.sky.onPc),
                ),
              ),
            ),
            onTap: () {
              app.recapOpen = null;
              app.go('recap');
            },
          ),
        ],
      ),
    );
  }
}

class RewardsScreen extends StatefulWidget {
  const RewardsScreen({super.key});
  @override
  State<RewardsScreen> createState() => _RewardsState();
}

class _RewardsState extends State<RewardsScreen> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    // what is already earned stands here as earned ("0 to go" waited for the next visit to Home); its sheet comes a
    // moment after the page
    app.rw.check();
    if (App.underTest) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && app.rw.pending.isNotEmpty) app.onRewards?.call();
    });
  }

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
    final rw = app.rw;
    final got = rw.got;
    final f = app.memo('rwFacts', rw.facts);
    final pad = MediaQuery.paddingOf(context);
    final w = MediaQuery.sizeOf(context).width;
    final cols = w >= 600 ? 4 : 3;
    final seals = rw.seals;
    final ch = rw.charm;

    Widget grid(Iterable<RwDef> defs, {int? n, bool prog = true}) => GridView.count(
      crossAxisCount: n ?? cols,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      mainAxisSpacing: 14,
      crossAxisSpacing: 10,
      childAspectRatio: MediaQuery.textScalerOf(context).scale(1) > 1.25 ? .62 : .74,
      children: [for (final d in defs) _Cell(d, got: got[d.id], prog: prog ? rw.progress(d, f) : null)],
    );
    Iterable<RwDef> of(RwKind k) => rwDefs.where((d) => d.kind == k);
    int have(RwKind k) => of(k).where((d) => got.containsKey(d.id)).length;

    // the newest six, then the three nearest (by how much of them is done); the rest waits in its group
    final mine = rwDefs.where((d) => got.containsKey(d.id)).toList()..sort((a, b) => got[b.id]!.compareTo(got[a.id]!));
    double share(RwDef d) {
      final x = rw.progress(d, f);
      return x == null || x.$2 <= 0 ? 0 : x.$1 / x.$2;
    }

    // (one already reached is given on the way to Home; here it would say "0 more")
    final open = rwDefs.where((d) => !got.containsKey(d.id) && share(d) > 0 && share(d) < 1).toList()
      ..sort((a, b) => share(b).compareTo(share(a)));
    // nobody starts with an empty page: the first day, the first week, the first hundred words
    final fresh = open.isEmpty && mine.isEmpty;
    if (fresh) open.addAll([for (final id in const ['start', 'r7', 'w100']) ...rwDefs.where((d) => d.id == id)]);
    // one target per kind of effort: of the word counts, and of the runs, only the next one
    String kind(RwDef d) => RegExp(r'^[wr]\d+$').hasMatch(d.id) ? d.id[0] : d.id;
    final seen = <String>{};
    final near = [
      for (final d in open)
        if (seen.add(kind(d))) d,
    ];
    final units = [
      for (final l in app.vocab.levels)
        if (l <= 6 || app.band) l,
    ];
    final allUnits = units.fold<int>(0, (n, l) => n + (app.vocab.units[l] ?? 0));

    void group(String title, Widget Function(BuildContext c) body) =>
        openSheet(context, (c) => SheetBody(title: title, children: [body(c)]));
    Widget groupRow(String title, String end, VoidCallback onTap) => CalmRow(title: title, end: end, onTap: onTap);

    // 护法 (Josh, Dec 2026): the donor's badge beside a short line, then the four titles; silhouettes with their names
    // until a donation, then all open
    final donor = got.containsKey(rwPatronBadge);
    Widget patron(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Press(
                onTap: () => openReward(context, rwPatronBadge),
                scale: .95,
                label: '${rwById[rwPatronBadge]!.zh}, ${tr(rwById[rwPatronBadge]!.name, app.lang)}${donor ? '' : ', ${t.rwLocked}'}',
                child: RwBadge(rwPatronBadge, size: 92, locked: !donor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '护法',
                            style: F.s(22, family: F.brush, c: donor ? p.fg : p.soft),
                          ),
                          TextSpan(
                            text: '  hùfǎ',
                            style: F.s(13, c: p.soft),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(donor ? t.rwPatronOn : t.rwPatronOff, style: F.s(14, c: p.soft, h: 1.4)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: w >= 600 ? 4 : 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 8,
            childAspectRatio: w >= 600 ? .74 : 1.05,
            children: [
              for (final d in rwPatron)
                if (d.id != rwPatronBadge) _Cell(d, got: got[d.id]),
            ],
          ),
          if (!donor && app.openDonate != null) ...[
            const SizedBox(height: 10),
            Tonal(label: t.rwPatronGo, onTap: () => app.openDonate?.call(context)),
          ],
        ],
    );
    Widget sealsOf(BuildContext c) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(t.rwSealWhy, style: F.s(14, c: p.soft, h: 1.4)),
        const SizedBox(height: 14),
        for (final l in units)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'HSK $l · ${t.rwSealsOf(seals.keys.where((k) => k.startsWith('$l-')).length, app.vocab.units[l] ?? 0)}',
                  style: F.s(13, w: FontWeight.w700, c: p.soft),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var u = 1; u <= (app.vocab.units[l] ?? 0); u++)
                      Semantics(
                        label: '${t.unit} $u, HSK $l${seals.containsKey('$l-$u') ? '' : ', ${t.rwLocked}'}',
                        child: UnitSeal(l, u, on: seals.containsKey('$l-$u'), size: 38),
                      ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );

    return Stack(
      children: [
        ScenePage(
          controller: _scroll,
          mark: 'moon',
          end: pad.bottom + 28,
          head: Capsule(title: t.rwT, sub: t.rwRowSub(rw.count, rwDefs.length)),
          children: [
            if (mine.isNotEmpty) ...[
              CalmH(app.flat.newest),
              Paper(
                padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
                child: grid(mine.take(cols)),
              ),
            ],
            if (near.isNotEmpty) ...[
              CalmH(fresh ? app.flat.firstOnes : t.rwNear),
              CalmList([for (final d in near.take(3)) _NearRow(d, rw.progress(d, f) ?? (0, 1))]),
            ],
            const SizedBox(height: 14),
            CalmList([
              groupRow(
                t.rwMedals,
                '${have(RwKind.medal)}/${of(RwKind.medal).length}',
                () => group(t.rwMedals, (c) => grid(of(RwKind.medal))),
              ),
              groupRow(
                t.rwTitles,
                '${have(RwKind.title)}/${of(RwKind.title).length}',
                () => group(t.rwTitles, (c) => grid(of(RwKind.title))),
              ),
              groupRow(
                t.rwRelics,
                '${have(RwKind.relic)}/${of(RwKind.relic).length}',
                () => group(t.rwRelics, (c) => grid(of(RwKind.relic))),
              ),
              groupRow(t.rwSeals, '${seals.length}/$allUnits', () => group(t.rwSeals, sealsOf)),
              // the charm mends a missed day of a run
              groupRow(t.rwCharmT, '${ch.h}/2', () => _charmSheet(context)),
              groupRow(t.dnT, donor ? '✓' : '', () => group(t.dnT, patron)),
            ]),
            const SizedBox(height: 14),
            QuietLine(t.rwNote),
          ],
        ),
        FloatTitle(controller: _scroll, title: t.rwT),
      ],
    );
  }

  void _charmSheet(BuildContext context) {
    final ch = app.rw.charm;
    openSheet(context, (c) {
      final p = Th.pal(c);
      final t = app.t;
      return SheetBody(
        title: t.rwCharmT,
        sub: '护身符',
        children: [
          Text(
            t.rwCharm(ch.h),
            style: F.s(20, w: FontWeight.w700, c: p.fg),
          ),
          const SizedBox(height: 8),
          Text(t.rwCharmWhy, style: F.s(16, c: p.soft, h: 1.45)),
          if (ch.k.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(t.rwCharmKept(ch.k.length), style: F.s(14, c: p.soft, h: 1.4)),
          ],
        ],
      );
    });
  }
}

/// a reward not earned yet with how far it is: its silhouette, name, what it takes, the bar
class _NearRow extends StatelessWidget implements RowEdge {
  final RwDef d;
  final (int, int) prog;
  const _NearRow(this.d, this.prog);
  @override
  double get edge => 14 + 72 + 14;
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final name = tr(d.name, app.lang), cond = tr(d.cond, app.lang);
    return Press(
      onTap: () => openReward(context, d.id),
      scale: .98, wash: true,
      label: '$name, $cond ${prog.$1}/${prog.$2}',
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
        child: Row(
          children: [
            RwBadge(d.id, size: 72, share: prog.$1 / prog.$2),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(name, style: F.s(17, w: FontWeight.w700, c: p.fg, h: 1.25)),
                  Text(cond, style: F.s(14, c: p.soft, h: 1.35)),
                  const SizedBox(height: 8),
                  FillBar(value: prog.$1 / prog.$2, color: p.sky.primary, height: 6),
                  const SizedBox(height: 6),
                  Text(_lack(d.id, prog.$2 - prog.$1), style: F.s(14, w: FontWeight.w700, c: p.sky.primary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _lack(String id, int n) {
    if (RegExp(r'^w\d+$').hasMatch(id)) return app.flat.lackW(n);
    if (RegExp(r'^r\d+$').hasMatch(id)) return app.flat.lackD(n);
    return app.flat.lack(n);
  }
}

class _Cell extends StatelessWidget {
  final RwDef d;
  final num? got;
  final (int, int)? prog;
  const _Cell(this.d, {this.got, this.prog});
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final on = got != null;
    final name = tr(d.name, app.lang);
    return Press(
      onTap: () => openReward(context, d.id),
      scale: .95,
      label: '${d.zh}, $name${on ? '' : ', ${t.rwLocked}'}',
      child: Column(
        children: [
          Expanded(
            child: FittedBox(child: RwBadge(d.id, size: 96, locked: !on)),
          ),
          const SizedBox(height: 6),
          SizedBox(
            // the same height for every name in a row, so the pictures line up
            height: MediaQuery.textScalerOf(context).scale(14) * 1.2 * 2 + 1,
            child: _Name(name, color: on ? p.fg : p.soft),
          ),
          if (!on && prog != null) ...[
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: FillBar(value: prog!.$1 / prog!.$2, color: th.acc, height: 4),
            ),
          ],
        ],
      ),
    );
  }
}

/// a reward's sheet: the picture, what it took, when it came, its line
Future<void> openReward(BuildContext context, String id) {
  final d = rwById[id];
  if (d == null) return Future.value();
  return openSheet(context, (c) {
    final th = Th.of(c);
    final p = th.p;
    final t = app.t;
    final at = app.rw.got[id];
    final q = rwQuotes[d.quote] ?? rwQuotes.values.first;
    final prog = at == null ? app.rw.progress(d, app.memo('rwFacts', app.rw.facts)) : null;
    final worn = app.rw.title == id;
    return SheetBody(
      children: [
        Center(child: RwBadge(id, size: 168, locked: at == null && prog == null, share: prog == null || prog.$2 <= 0 ? null : prog.$1 / prog.$2)),
        const SizedBox(height: 12),
        _RwName(d),
        const SizedBox(height: 14),
        Text(
          at != null ? t.rwGot(app.dateS(app.tDate(at))) : t.rwHow,
          textAlign: TextAlign.center,
          style: F.s(14, c: p.soft),
        ),
        const SizedBox(height: 2),
        Text(tr(d.cond, app.lang), textAlign: TextAlign.center, style: F.s(16, c: p.fg, h: 1.4)),
        if (prog != null) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: FillBar(value: prog.$1 / prog.$2, color: p.sky.primary, height: 6),
              ),
              const SizedBox(width: 10),
              Text(
                '${app.fmt(prog.$1)} / ${app.fmt(prog.$2)}',
                style: F.s(14, c: p.soft, feat: F.tab),
              ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        _QuoteBox(q),
        if (d.wearable && at != null) ...[
          const SizedBox(height: 16),
          worn
              ? Tonal(
                  label: t.rwTakeOff,
                  onTap: () {
                    app.rw.wear(null);
                    Navigator.of(c).pop();
                  },
                )
              : GoBtn(
                  label: t.rwWear,
                  wide: true,
                  onTap: () {
                    Hx.ok();
                    app.rw.wear(id);
                    Navigator.of(c).pop();
                  },
                ),
        ],
      ],
    );
  });
}

class _QuoteBox extends StatelessWidget {
  final RwQuote q;
  const _QuoteBox(this.q);
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    return Paper(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(q.zh, style: F.s(20, family: F.hz, w: FontWeight.w700, c: p.fg, h: 1.4)),
          const SizedBox(height: 2),
          Text(q.py, style: F.s(14, c: p.soft, h: 1.35)),
          const SizedBox(height: 6),
          Text(tr(q.mean, app.lang), style: F.s(16, c: p.fg, h: 1.45)),
          const SizedBox(height: 6),
          Text(q.src, style: F.s(14, family: F.hz, c: p.soft)),
        ],
      ),
    );
  }
}

/// a reward's name under its picture: what it means, then the hanzi and how they are read
class _RwName extends StatelessWidget {
  final RwDef d;
  final String? over;
  const _RwName(this.d, {this.over});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    return Column(
      children: [
        if (over != null) Text(over!, style: F.s(14, c: p.soft)),
        Semantics(
          header: true,
          child: Text(tr(d.name, app.lang), textAlign: TextAlign.center, style: F.s(25, w: FontWeight.w700, c: p.fg, h: 1.25, ls: -.3)),
        ),
        Text('${d.zh} ${d.py}', textAlign: TextAlign.center, style: F.s(14, c: p.soft, h: 1.4)),
      ],
    );
  }
}

/// new rewards, on Home: one stamps in big; several arrive as a small grid
Future<void> openNewRewards(BuildContext context) async {
  final ids = app.rw.pending.where(rwById.containsKey).toList();
  if (ids.isEmpty) return;
  app.rw.seen();
  Hx.seal();
  await openSheet(context, (c) {
    final p = Th.pal(c);
    final t = app.t;
    if (ids.length == 1) {
      final d = rwById[ids.first]!;
      return SheetBody(
        children: [
          Center(child: _Stamp(child: RwBadge(d.id, size: 180))),
          const SizedBox(height: 10),
          _RwName(d, over: t.rwNew1),
          const SizedBox(height: 10),
          Text(
            tr(d.cond, app.lang),
            textAlign: TextAlign.center,
            style: F.s(16, c: p.fg, h: 1.4),
          ),
          const SizedBox(height: 14),
          if (rwQuotes[d.quote] case final q?) _QuoteBox(q),
          const SizedBox(height: 16),
          GoBtn(
            label: t.rwOpenAll,
            wide: true,
            onTap: () {
              Navigator.of(c).pop();
              app.go('koleksi');
            },
          ),
        ],
      );
    }
    return SheetBody(
      title: t.rwNewN(ids.length),
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 12,
          children: [
            for (final id in ids.take(12))
              SizedBox(
                width: 92,
                child: Column(
                  children: [
                    _Stamp(child: RwBadge(id, size: 84)),
                    const SizedBox(height: 4),
                    _Name(tr(rwById[id]!.name, app.lang), color: p.fg),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        GoBtn(
          label: t.rwOpenAll,
          wide: true,
          onTap: () {
            Navigator.of(c).pop();
            app.go('koleksi');
          },
        ),
      ],
    );
  });
}

/// a badge lands like a seal: from a little larger, a short settle (a fade with remove animations)
class _Stamp extends StatelessWidget {
  final Widget child;
  const _Stamp({required this.child});
  @override
  Widget build(BuildContext context) {
    if (calmOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: motion(context, MD.slow),
      curve: Curves.easeOutBack,
      child: child,
      builder: (c, v, child) => Opacity(
        opacity: v.clamp(0.0, 1.0),
        child: Transform.scale(scale: 1.35 - .35 * v, child: child),
      ),
    );
  }
}

/// registered once: new rewards open their sheet on Home (or over the collection), a moment after it shows
void wireRewards() {
  app.onRewards = () {
    // in the start-up queue (audit 14 Dec, I11): never on top of another sheet
    startAsk(const Duration(milliseconds: 650), (c) {
      if (!const ['home', 'koleksi'].contains(app.screen) || app.rw.pending.isEmpty) return;
      if (HuhuTour.I.active) return HuhuTour.I.whenQuiet(() => app.onRewards?.call());
      openNewRewards(c);
    });
  };
}

/// a reward's name under its picture: two lines at most, a little smaller when a word would break in two
class _Name extends StatelessWidget {
  final String text;
  final Color color;
  const _Name(this.text, {required this.color});
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (c, bc) {
      final st = F.s(14, w: FontWeight.w600, c: color, h: 1.2);
      final k = wholeScale(c, text, st, bc.maxWidth, lines: 2, most: MediaQuery.textScalerOf(c).scale(14) / 14);
      return Text(
        text,
        maxLines: 2,
        textAlign: TextAlign.center,
        overflow: TextOverflow.ellipsis,
        textScaler: TextScaler.linear(k),
        style: st,
      );
    },
  );
}
