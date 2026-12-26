/// 护法: the donation sheet (the coin next to Settings, and once per realm after a breakthrough). Donations go through
/// Google Play Billing (Native.donProducts / donBuy, Donate.kt), unlock nothing, and are only counted on the phone
/// (App.donAdd, xc_dn). Off Google Play the sheet says so instead of showing prices.
library;

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/haptics.dart';
import '../app/native.dart';
import 'calm_kit.dart' show QuietLink;
import 'flat.dart' show FlatIcon, Pig;
import 'flat_shapes.g.dart' show FI;
import 'glass.dart';
import 'icons.dart';
import 'kit.dart';
import 'motion.dart';
import 'sheet.dart';
import 'theme.dart';
import 'widgets.dart';

Future<void> openDonate(BuildContext context) async {
  await openSheet(context, name: 'donate', (c) => const _Donate());
  // a first donation opens the 护法 badge and titles: their sheet comes once this one is closed (on Home)
  if (app.rw.pending.isNotEmpty) app.onRewards?.call();
}

class _Donate extends StatefulWidget {
  const _Donate();
  @override
  State<_Donate> createState() => _DonateState();
}

class _DonateState extends State<_Donate> {
  Map<String, String>? prices; // id → price in the phone's currency
  bool loading = true, busy = false;
  String? msg; // ok | pending | error
  int _pick = 1; // the chosen tile (一碗面 by default)

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final r = await Native.I.donProducts(App.donIds);
    if (!mounted) return;
    if (r != null && r.done > 0) {
      app.donAdd(r.done);
      app.rewardsCheck();
    }
    setState(() {
      loading = false;
      prices = r == null ? null : {for (final e in r.items) e.id: e.price};
    });
  }

  Future<void> _buy(String id) async {
    if (busy) return;
    setState(() {
      busy = true;
      msg = null;
    });
    final r = await Native.I.donBuy(id);
    if (!mounted) return;
    if (r == 'ok') {
      app.donAdd(1);
      app.rewardsCheck();
    }
    setState(() {
      busy = false;
      msg = r == 'cancel' ? null : r;
    });
  }

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final tiers = t.dnTier;
    List<dynamic> row(int i) => tiers.length > i ? tiers[i] as List : const ['', ''];
    // v14: three drawn tiles to choose from, then one button that names the choice; "later" weighs the same
    Widget tile(int i) {
      final id = App.donIds[i];
      final price = prices?[id];
      final on = _pick == i;
      return Expanded(
        child: Press(
          onTap: () => setState(() => _pick = i),
          selected: on,
          scale: .96,
          label: '${row(i)[0]} ${row(i)[1]}, ${price ?? ''}',
          child: Container(
            padding: const EdgeInsets.fromLTRB(6, 12, 6, 10),
            decoration: BoxDecoration(
              color: p.cardC,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: on ? p.sky.primary : p.line, width: on ? 2 : 1),
            ),
            child: Column(
              children: [
                GiftIcon(i, size: 44),
                const SizedBox(height: 6),
                Text(
                  '${row(i)[0]}',
                  style: F.s(15, w: FontWeight.w700, family: F.hz, c: p.fg),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('${row(i)[1]}', maxLines: 1, style: F.s(12, c: p.soft)),
                ),
                const SizedBox(height: 4),
                Text(
                  price ?? '…',
                  style: F.s(13, w: FontWeight.w800, c: p.fg, feat: F.tab),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final note = switch (msg) {
      'pending' => t.dnPending,
      'error' => t.dnErr,
      _ => null,
    };
    return SheetBody(
      icon: (FI.cup, Pig.mal),
      title: t.dnT,
      children: [
        if (msg == 'ok')
          const _Thanks()
        else ...[
          Lead(t.dnLead),
          Lead(t.dnUse),
          const SizedBox(height: 6),
          if (loading)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Text(
                t.dnLoad,
                textAlign: TextAlign.center,
                style: F.s(13.5, c: p.soft),
              ),
            )
          else if (prices == null)
            Tile(
              radius: 18,
              padding: const EdgeInsets.all(14),
              child: Text(t.dnNone, style: F.s(13.5, c: p.soft, h: 1.45)),
            )
          else ...[
            Row(
              children: [
                for (var i = 0; i < App.donIds.length; i++) ...[if (i > 0) const SizedBox(width: 8), tile(i)],
              ],
            ),
            const SizedBox(height: 14),
            GoBtn(
              label: t.dnWith('${row(_pick)[1]}'.replaceRange(0, 1, '${row(_pick)[1]}'[0].toLowerCase())),
              wide: true,
              icon: I.chevRight,
              onTap: busy || prices?[App.donIds[_pick]] == null ? null : () => _buy(App.donIds[_pick]),
            ),
            const SizedBox(height: 10),
            QuietLink(t.dnLater, onTap: () => Navigator.of(context).maybePop()),
          ],
        ],
        if (note != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              note,
              textAlign: TextAlign.center,
              style: F.s(14, w: FontWeight.w700, c: msg == 'error' ? p.bad : p.good, h: 1.4),
            ),
          ),
        if (app.patron && msg != 'ok')
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              t.dnCount(app.fmt(app.donN)),
              textAlign: TextAlign.center,
              style: F.s(13, w: FontWeight.w700, c: p.fg),
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Text(t.dnFree, textAlign: TextAlign.center, style: F.s(12, c: p.mute, h: 1.4)),
        ),
      ],
    );
  }
}

/// after a donation: a big 护法 seal falls in on a spring, 谢谢, and where the seal now lives
class _Thanks extends StatefulWidget {
  const _Thanks();
  @override
  State<_Thanks> createState() => _ThanksState();
}

class _ThanksState extends State<_Thanks> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController.unbounded(vsync: this);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final calm = calmOf(context);
      Hx.seal();
      springTo(_c, 1, const Spr(.42, .6), calm: calm);
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final t = app.t;
    return Column(
      children: [
        const SizedBox(height: 8),
        AnimatedBuilder(
          animation: _c,
          builder: (c, _) {
            final v = _c.value;
            return Opacity(
              opacity: v.clamp(0.0, 1.0),
              child: Transform.translate(
                offset: Offset(0, -40 * (1 - v)),
                child: Transform.rotate(
                  angle: -.06,
                  child: Transform.scale(
                    scale: 1.5 - .5 * v,
                    child: Container(
                      width: 96,
                      height: 96,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: p.sky.ground, borderRadius: BorderRadius.circular(18)),
                      child: Text(
                        '护\n法',
                        textAlign: TextAlign.center,
                        textScaler: TextScaler.noScaling,
                        style: F.s(34, family: F.brush, c: Pal.sealInk, h: 1),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 14),
        Text(
          '谢谢',
          locale: const Locale('zh', 'CN'),
          style: F.s(26, family: F.hz, w: FontWeight.w800, c: p.fg),
        ),
        const SizedBox(height: 6),
        Text(
          t.dnThanks,
          textAlign: TextAlign.center,
          style: F.s(14, c: p.fg, h: 1.4),
        ),
        const SizedBox(height: 4),
        Text(
          t.dnSealNote,
          textAlign: TextAlign.center,
          style: F.s(13, c: p.soft, h: 1.4),
        ),
        const SizedBox(height: 6),
      ],
    );
  }
}

/// what a tier is: a cup of tea, a bowl of noodles, a table for all
class GiftIcon extends StatelessWidget {
  final int i;
  final double size;
  const GiftIcon(this.i, {super.key, this.size = 40});
  @override
  Widget build(BuildContext context) => switch (i) {
    0 => FlatIcon(FI.cup, pig: Pig.mal, size: size),
    1 => FlatIcon(FI.bowl, size: size),
    _ => FlatIcon(FI.table, pig: Pig.och, size: size),
  };
}

/// the quiet invitation on a passed breakthrough (once per realm, never after the placement test or at the gate)
class DonateAsk extends StatelessWidget {
  final int realm;
  const DonateAsk(this.realm, {super.key});
  @override
  Widget build(BuildContext context) {
    if (!app.donAskOnce(realm)) return const SizedBox.shrink();
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 8),
      child: Press(
        onTap: () => app.openDonate?.call(context),
        scale: .98,
        label: '${t.dnAsk} ${t.dnAskBtn}',
        child: Tile(
          radius: 18,
          padding: const EdgeInsets.fromLTRB(14, 11, 12, 11),
          child: Row(
            children: [
              const FlatIcon(FI.cup, pig: Pig.mal, size: 26),
              const SizedBox(width: 10),
              Expanded(child: Text(t.dnAsk, style: F.s(13, c: p.soft, h: 1.4))),
              const SizedBox(width: 8),
              Text('${t.dnAskBtn} ›', style: F.s(13, w: FontWeight.w800, c: th.acc)),
            ],
          ),
        ),
      ),
    );
  }
}

/// a small 护法 seal for donors (Soul Sea, under the realm)
class PatronBadge extends StatelessWidget {
  const PatronBadge({super.key});
  @override
  Widget build(BuildContext context) {
    if (!app.patron) return const SizedBox.shrink();
    final p = Th.pal(context);
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Semantics(
        label: app.t.dnT,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: p.gold.withValues(alpha: .7), width: 1.2),
          ),
          child: Text('护法', style: F.s(12.5, w: FontWeight.w900, family: F.hz, c: p.gold, ls: 2)),
        ),
      ),
    );
  }
}
