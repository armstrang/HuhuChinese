/// The collection (Koleksi, Dec 2026): the rewards of app/rewards.dart. A row in the Soul Sea opens the page; the page
/// shows the newest rewards and the three nearest; the medals (Huhu in a costume each), the titles (one can be worn),
/// the streak's treasures, the unit seals, the charm and the donors' awards open as a sheet each (Josh, 22 Dec 2026). A reward opens its sheet: the picture, what it took, when it came, its classical line.
/// New rewards arrive on Home in one sheet (a seal stamp and the "seal" buzz), then wait in the collection.
library;

import 'start_queue.dart' show startAsk;
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/haptics.dart';
import '../data/reward_data.dart';
import 'focus.dart';
import 'glass.dart';
import 'icons.dart';
import 'kit.dart';
import 'motion.dart';
import 'sheet.dart';
import 'theme.dart';

/// a reward's picture; one not earned yet is its silhouette in ink (never faded)
class RwBadge extends StatelessWidget {
  final String id;
  final double size;
  final bool locked;
  const RwBadge(this.id, {super.key, this.size = 84, this.locked = false});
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
          scale: .98,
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
                      Text(sub, style: F.s(13, c: p.soft, h: 1.3)),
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
    final hp = math.max(16.0, (w - 680) / 2);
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
      childAspectRatio: .74,
      children: [for (final d in defs) _Cell(d, got: got[d.id], prog: prog ? rw.progress(d, f) : null)],
    );
    Iterable<RwDef> of(RwKind k) => rwDefs.where((d) => d.kind == k);
    int have(RwKind k) => of(k).where((d) => got.containsKey(d.id)).length;

    // the newest six, then the three nearest (by how much of them is done); the rest waits in its group
    final mine = rwDefs.where((d) => got.containsKey(d.id)).toList()..sort((a, b) => got[b.id]!.compareTo(got[a.id]!));
    double share(RwDef d) {
      final x = rw.progress(d, f);
      return x == null ? 0 : x.$1 / x.$2;
    }

    final open = rwDefs.where((d) => !got.containsKey(d.id) && share(d) > 0).toList()
      ..sort((a, b) => share(b).compareTo(share(a)));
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
    Widget groupRow(String title, String sub, VoidCallback onTap, {bool last = false}) => Press(
      onTap: onTap,
      scale: .98,
      label: '$title, $sub',
      child: Container(
        constraints: const BoxConstraints(minHeight: 54),
        decoration: last ? null : BoxDecoration(border: Border(bottom: BorderSide(color: p.line))),
        child: Row(
          children: [
            Expanded(child: Text(title, style: F.s(16, w: FontWeight.w800, c: p.fg))),
            const SizedBox(width: 10),
            Text(sub, style: F.s(13.5, c: p.soft, feat: F.tab)),
            const SizedBox(width: 8),
            Icon2(I.chevRight, size: 16, color: p.soft),
          ],
        ),
      ),
    );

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
                    Text(donor ? t.rwPatronOn : t.rwPatronOff, style: F.s(13.5, c: p.soft, h: 1.4)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 8,
            childAspectRatio: w >= 600 ? .74 : .6,
            children: [
              for (final d in rwPatron)
                if (d.id != rwPatronBadge) _Cell(d, got: got[d.id], lines: 2),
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
        Text(t.rwSealWhy, style: F.s(13.5, c: p.soft, h: 1.4)),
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
        ListView(
          controller: _scroll,
          padding: EdgeInsets.fromLTRB(hp, pad.top + 10, hp, pad.bottom + 96),
          children: [
            Capsule(title: t.rwT, sub: t.rwRowSub(rw.count, rwDefs.length)),
            if (mine.isNotEmpty)
              Paper(
                padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _CardHead(t.rwHave),
                    const SizedBox(height: 14),
                    grid(mine.take(cols * 2)),
                  ],
                ),
              ),
            if (near.isNotEmpty) ...[
              const SizedBox(height: 12),
              Paper(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _CardHead(t.rwNear),
                    const SizedBox(height: 4),
                    for (final d in near.take(3)) _NearRow(d, rw.progress(d, f)!),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            Paper(
              padding: const EdgeInsets.fromLTRB(18, 2, 14, 2),
              child: Column(
                children: [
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
                  groupRow(t.dnT, donor ? '✓' : '', () => group(t.dnT, patron), last: true),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              t.rwNote,
              textAlign: TextAlign.center,
              style: F.s(12.5, c: skyInkOf(context).soft, h: 1.4),
            ),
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
        title: '护身符 · ${t.rwCharmT}',
        children: [
          Text(
            t.rwCharm(ch.h),
            style: F.s(20, w: FontWeight.w700, c: p.fg),
          ),
          const SizedBox(height: 8),
          Text(t.rwCharmWhy, style: F.s(14.5, c: p.soft, h: 1.45)),
          if (ch.k.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(t.rwCharmKept(ch.k.length), style: F.s(13.5, c: p.soft, h: 1.4)),
          ],
        ],
      );
    });
  }
}

class _CardHead extends StatelessWidget {
  final String text;
  const _CardHead(this.text);
  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(text, style: F.s(17, w: FontWeight.w800, c: Th.of(context).p.fg)),
  );
}

/// a reward not earned yet with how far it is: its silhouette, name, what it takes, the bar
class _NearRow extends StatelessWidget {
  final RwDef d;
  final (int, int) prog;
  const _NearRow(this.d, this.prog);
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final name = tr(d.name, app.lang), cond = tr(d.cond, app.lang);
    return Press(
      onTap: () => openReward(context, d.id),
      scale: .98,
      label: '$name, $cond ${prog.$1}/${prog.$2}',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            RwBadge(d.id, size: 46, locked: true),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(child: Text(name, style: F.s(15, w: FontWeight.w800, c: p.fg, h: 1.25))),
                      const SizedBox(width: 8),
                      Text('${app.fmt(prog.$1)}/${app.fmt(prog.$2)}', style: F.s(13, c: p.soft, feat: F.tab)),
                    ],
                  ),
                  Text(cond, style: F.s(13, c: p.soft, h: 1.35)),
                  const SizedBox(height: 6),
                  FillBar(value: prog.$1 / prog.$2, color: th.acc, height: 6),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  final RwDef d;
  final num? got;
  final (int, int)? prog;
  final int lines; // lines for the name (the donors' titles are longer)
  const _Cell(this.d, {this.got, this.prog, this.lines = 1});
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
          const SizedBox(height: 4),
          Text(
            d.zh,
            maxLines: 1,
            style: F.s(14, family: F.hz, w: FontWeight.w700, c: on ? p.fg : p.soft),
          ),
          SizedBox(
            // the same height for every name in a row, so the pictures line up
            height: lines > 1 ? MediaQuery.textScalerOf(context).scale(11.5) * 1.2 * lines + 1 : null,
            child: Text(
              name,
              maxLines: lines,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: F.s(11.5, c: p.soft, h: 1.2),
            ),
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
  final d = rwById[id]!;
  return openSheet(context, (c) {
    final th = Th.of(c);
    final p = th.p;
    final t = app.t;
    final at = app.rw.got[id];
    final q = rwQuotes[d.quote]!;
    final prog = at == null ? app.rw.progress(d, app.memo('rwFacts', app.rw.facts)) : null;
    final worn = app.rw.title == id;
    return SheetBody(
      title: tr(d.name, app.lang),
      children: [
        Center(child: RwBadge(id, size: 168, locked: at == null)),
        const SizedBox(height: 10),
        Center(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: d.zh,
                  style: F.s(24, family: F.brush, c: p.fg),
                ),
                TextSpan(
                  text: '  ${d.py}',
                  style: F.s(14, c: p.soft),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          at != null ? t.rwGot(app.dateS(app.tDate(at))) : t.rwHow,
          style: F.s(13, w: FontWeight.w700, c: p.soft),
        ),
        const SizedBox(height: 4),
        Text(tr(d.cond, app.lang), style: F.s(15.5, c: p.fg, h: 1.4)),
        if (prog != null) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: FillBar(value: prog.$1 / prog.$2, color: th.acc, height: 6),
              ),
              const SizedBox(width: 10),
              Text(
                '${app.fmt(prog.$1)} / ${app.fmt(prog.$2)}',
                style: F.s(13, c: p.soft, feat: F.tab),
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
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: p.sunk.withValues(alpha: .6),
        borderRadius: BorderRadius.circular(16),
        border: Border(left: BorderSide(color: const Color(0xFFC8372D).withValues(alpha: .8), width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            q.zh,
            style: F.s(19, family: F.hz, w: FontWeight.w600, c: p.fg, h: 1.45),
          ),
          const SizedBox(height: 4),
          Text(q.py, style: F.s(13, c: p.soft, h: 1.35)),
          const SizedBox(height: 8),
          Text(tr(q.mean, app.lang), style: F.s(14.5, c: p.fg, h: 1.45)),
          const SizedBox(height: 6),
          Text(
            q.src,
            style: F.s(12.5, family: F.hz, c: p.soft),
          ),
        ],
      ),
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
        title: t.rwNew1,
        children: [
          Center(child: _Stamp(child: RwBadge(d.id, size: 180))),
          const SizedBox(height: 10),
          Center(
            child: Text(
              d.zh,
              style: F.s(26, family: F.brush, c: p.fg),
            ),
          ),
          Center(
            child: Text('${d.py} · ${tr(d.name, app.lang)}', style: F.s(14, c: p.soft)),
          ),
          const SizedBox(height: 10),
          Text(
            tr(d.cond, app.lang),
            textAlign: TextAlign.center,
            style: F.s(14.5, c: p.fg, h: 1.4),
          ),
          const SizedBox(height: 14),
          _QuoteBox(rwQuotes[d.quote]!),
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
                    Text(
                      rwById[id]!.zh,
                      maxLines: 1,
                      style: F.s(14, family: F.hz, w: FontWeight.w700, c: p.fg),
                    ),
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

/// registered once: new rewards open their sheet on Home, a moment after it shows
void wireRewards() {
  app.onRewards = () {
    // in the start-up queue (audit 14 Dec, I11): never on top of another sheet
    startAsk(const Duration(milliseconds: 650), (c) {
      if (app.screen != 'home' || app.rw.pending.isEmpty) return;
      openNewRewards(c);
    });
  };
}
