/// Soul Sea (识海, soul.js + soul-page.js): the realm, the soul orb, the five elements (五行), today's trial,
/// cultivation days, rest numbers, the realm history. Every number comes from the memory model and the answer log on
/// this phone (LM.soul, LM.challenge, LM.streak, LM.restGain).
library;


import 'package:flutter/material.dart';

import '../app/app.dart';
import '../engine/learn.dart';
import '../i18n/l10.dart';
import 'calm_kit.dart';
import 'flat.dart';
import 'focus.dart';
import 'glass.dart';
import 'huhu_tour_overlay.dart';
import 'icons.dart';
import 'kit.dart';
import 'live.dart' show lowRoom;
import 'soul_dial.dart';
import 'realm.dart';
import 'splash.dart' show Rise;
import 'stats.dart';
import 'theme.dart';
import 'rewards.dart' show CollectionRow, openReward;
import '../data/reward_data.dart' show rwById;
import 'stage.dart' show ZoomSwap;

// ---------------------------------------------------------------- the five elements
/// [element, hanzi, attribute] in the order of the rows (earth first: the realm's root)
const el5 = [
  ('earth', '土', 'root'),
  ('wood', '木', 'cult'),
  ('water', '水', 'sense'),
  ('metal', '金', 'dao'),
  ('fire', '火', 'insight'),
];

/// the wheel: clockwise from the top, along the generating cycle 木→火→土→金→水
const elWheel = [
  ('wood', '木', 'cult'),
  ('fire', '火', 'insight'),
  ('earth', '土', 'root'),
  ('metal', '金', 'dao'),
  ('water', '水', 'sense'),
];
const atz = {
  'root': ('根基', 'gēnjī'),
  'cult': ('修为', 'xiūwéi'),
  'sense': ('神识', 'shénshí'),
  'dao': ('道心', 'dàoxīn'),
  'insight': ('悟性', 'wùxìng'),
};
const elp = {'earth': 'tǔ', 'wood': 'mù', 'water': 'shuǐ', 'metal': 'jīn', 'fire': 'huǒ'};

/// an element as a flat picture: the pine, the flame, the mountain, the gem, the drop
(FShape, Pig) elIcon(String k) => switch (k) {
  'wood' => (FI.pine, Pig.mal),
  'fire' => (FI.flame, Pig.cin),
  'earth' => (FI.peak, Pig.och),
  'metal' => (FI.gem, Pig.az),
  _ => (FI.drop, Pig.az),
};

Color elColor(Pal p, String k) => switch (k) {
  'wood' => p.elWood,
  'fire' => p.elFire,
  'earth' => p.elEarth,
  'metal' => p.elMetal,
  _ => p.elWater,
};

/// the wheel's own order picks its weakest/strongest the same way (first found wins ties)
(String?, String?) weakStrongWheel(Json s) {
  final known = elWheel.where((e) => s[e.$3] != null).toList();
  if (known.length < 2) return (null, null);
  var lo = known[0], hi = known[0];
  for (final e in known.skip(1)) {
    if ((s[e.$3] as num) < (s[lo.$3] as num)) lo = e;
    if ((s[e.$3] as num) > (s[hi.$3] as num)) hi = e;
  }
  if (s[lo.$3] == s[hi.$3]) return (null, null);
  return (lo.$3, hi.$3);
}

// ---------------------------------------------------------------- the page
class SoulScreen extends StatefulWidget {
  const SoulScreen({super.key});
  @override
  State<SoulScreen> createState() => _SoulScreenState();
}

class _SoulScreenState extends State<SoulScreen> {
  int? _sel;
  final _scroll = ScrollController();
  int _top = app.scrollTop;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// (a page inside this screen opens and closes as every page does)
  @override
  Widget build(BuildContext context) => ZoomSwap(name: app.soulTab == 1 ? 'stats' : 'sea', depth: app.soulTab == 1 ? 1 : 0, child: _shown(context));

  Widget _shown(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final lm = app.lm;
    if (_top != app.scrollTop) {
      _top = app.scrollTop;
      if (_scroll.hasClients) scrollSoft(_scroll, 0, motion(context, MD.step), curve: Curves.easeOut);
    }
    final r = lm.realm();
    final st = app.memo('stage', () => lm.stage());
    final s = app.memo('soul', lm.soul);
    final pad = MediaQuery.paddingOf(context);

    final words = (s['words'] as num?)?.toInt() ?? 0;
    // the realm is the title; a tap opens its road
    final head = HuhuTourAnchor(
      id: 'stats.top',
      child: Builder(
        builder: (context) {
          final ink = skyInkOf(context);
          final pct = ((st?.share ?? 0).clamp(0.0, 1.0) * 100).floor();
          return Row(
            children: [
              Expanded(
                child: Press(
                  onTap: () => app.openRealm?.call(context),
                  scale: .98,
                  label: '${L10.text(t.realmM[r])}, ${t.realmL}',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: FittedBox(fit: BoxFit.scaleDown, child: Text(
                              L10.text(t.realmM[r.clamp(0, t.realmM.length - 1)]),
                              maxLines: 1,
                              style: F.s(25, w: FontWeight.w700, c: ink.fg, h: 1.15, ls: -.3),
                            )),
                          ),
                          const SizedBox(width: 6),
                          Icon2(I.chevRight, size: 20, color: ink.fg, width: 2.6),
                          // the title worn (称号, rewards.dart): a small seal-red tag beside the name
                          if (app.rw.title case final id? when rwById[id] != null)
                            Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: Press(
                                onTap: () => openReward(context, id),
                                scale: .94,
                                label: rwById[id]!.zh,
                                child: Hit48(
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(color: p.sky.ground, borderRadius: BorderRadius.circular(6)),
                                    child: Text(rwById[id]!.zh, style: F.s(14, family: F.brush, c: const Color(0xFFFFF6EA))),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          r < 1 ? app.flat.untested : '${L10.text(t.stageM[(st?.i ?? 0).clamp(0, t.stageM.length - 1)])}, ${app.flat.towards(pct, r < 6 ? r + 1 : null)}',
                          maxLines: 1,
                          style: F.s(16, c: ink.fg, h: 1.3),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              RoundBtn(icon: I.share, onTap: () => app.openShare?.call(context), label: t.shareL),
              const SizedBox(width: 8),
              RoundBtn(
                label: t.helpT,
                onTap: () => app.openInfo?.call(context, 'soul'),
                child: Text('?', style: F.s(20, w: FontWeight.w700, c: Th.pal(context).fg)),
              ),
            ],
          );
        },
      ),
    );

    if (app.soulTab == 1) {
      return StatsScreen(
        embedded: true,
        onBack: () {
          if (app.backHook != null && app.backHook!()) return;
          if (app.screen == 'stats') {
            app.soulTab = 0;
            app.go('soul');
          } else {
            setState(() => app.soulTab = 0);
            app.changed();
          }
        },
      );
    }

    final pendingEl = app.soulPendingEl;
    if (pendingEl != null) {
      app.soulPendingEl = null;
      final idx = elWheel.indexWhere((e) => e.$3 == pendingEl);
      if (idx >= 0) _sel = idx;
    }
    final sel = _sel ?? defaultEl(s);
    final dial = Column(
      children: [
        HuhuTourAnchor(
          id: 'stats.dial',
          child: SoulDial(
            s: s,
            realm: r,
            stage: st?.i ?? 0,
            sel: sel,
            onPick: (i) => setState(() => _sel = i),
          ),
        ),
        if (words == 0)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
            child: Builder(
              builder: (c) => Text(t.orbEmpty, textAlign: TextAlign.center, style: F.s(14, c: skyInkOf(c).fg, h: 1.4)),
            ),
          ),
      ],
    );
    final low = lowRoom(context);
    final ground = ElGround(s: s, sel: sel, onPick: (i) => setState(() => _sel = i));
    return Stack(
      children: [
        ScenePage(
          controller: _scroll,
          gap: 34,
          end: low ? 16 : pad.bottom + 98,
          head: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [head, const SizedBox(height: 10), Rise(1, child: dial)],
          ),
          // (a phone lying down: the dial fills the left half, so the element and its button open the right one)
          ground: low ? const SizedBox(height: 8) : ground,
          children: [
            if (low) ...[
              Container(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                decoration: BoxDecoration(color: p.sky.ground, borderRadius: BorderRadius.circular(24)),
                child: GroundZone(child: ground),
              ),
              const SizedBox(height: 12),
            ],
            const SoulProgress(),
            const SizedBox(height: 12),
            CalmList([
              CalmRow(icon: (FI.bars, Pig.az), title: t.stTitle, sub: app.flat.statsD, onTap: () => app.openStatsFull()),
            ]),
            const SizedBox(height: 12),
            // the collection of rewards and the look backs (Josh, Dec 2026: the guidance, trial, days, rest and history
            // cards went; the guidance stays in the realm sheet, the days in the header's calendar)
            const CollectionRow(),
          ],
        ),
        FloatTitle(controller: _scroll, title: t.tabSoul, onBack: () => app.go('home'), split: true),
      ],
    );
  }
}
