/// Laoshi Huhu (老师): Kabut Hidup zero-scroll click-click pavilion UI, subtle living orb aura,
/// 5-axis radial ink radar, 7-day forgetting weather chart with comfort threshold, continuous
/// ink-bead timeline, calligraphic 田字格 leech dissector, 10 mastery scrolls, and post-session
/// closure strip. Zero AI branding, zero TTS voice, zero chat box.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/laoshi.dart';
import '../app/laoshi_counsel.dart';
import '../app/laoshi_i18n.dart';
import '../app/syllabus.dart';
import '../app/syllabus_i18n.dart';
import '../data/words.dart' show Word;
import 'backup_sheet.dart';
import 'flight.dart';
import 'glass.dart';
import 'huhu_tour_overlay.dart';
import 'icons.dart';
import 'kit.dart';
import 'laoshi_counsel_sheet.dart';
import 'motion.dart';
import 'orb.dart';
import 'qi.dart';
import 'theme.dart';
import 'word_ui.dart';
import 'write_sheet.dart';

part 'laoshi_stages.dart';
part 'laoshi_painters.dart';

/// Subtle mood-breathing aura around the Home / Laoshi / BCT Orb driven by the shared `qiT` clock.
class LaoshiOrbAura extends StatelessWidget {
  final LaoshiMood mood;
  final Widget child;
  final double pad;

  const LaoshiOrbAura({
    super.key,
    required this.mood,
    required this.child,
    this.pad = 6,
  });

  @override
  Widget build(BuildContext context) {
    final sp = Th.of(context).p.sky;
    final tint = switch (mood) {
      LaoshiMood.calm => sp.skytInk,
      LaoshiMood.alert => sp.primary,
      LaoshiMood.gentle => sp.mintInk,
      LaoshiMood.triumph => sp.goldBar,
      LaoshiMood.warm => sp.goldBar,
    };
    final calm = calmOf(context) || noBlur;
    return ValueListenableBuilder<double>(
      valueListenable: qiT,
      builder: (c, t, ch) {
        final phase = calm ? 0.5 : (0.5 + 0.5 * math.sin(t * 1.45));
        final alpha = 0.16 + 0.14 * phase;
        return Container(
          padding: EdgeInsets.all(pad),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: tint.withValues(alpha: 0.34 + 0.22 * phase), width: 1.5),
            boxShadow: noBlur
                ? null
                : [
                    BoxShadow(
                      color: tint.withValues(alpha: alpha),
                      blurRadius: 12 + 6 * phase,
                      spreadRadius: 1.5 * phase,
                    ),
                  ],
          ),
          child: ch,
        );
      },
      child: child,
    );
  }
}

/// Calibrated post-session reflection strip embedded cleanly inside HSK & BCT Done summaries.
class LaoshiClosingStrip extends StatelessWidget {
  final int ok;
  final int total;
  final bool bct;

  const LaoshiClosingStrip({
    super.key,
    required this.ok,
    required this.total,
    this.bct = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final sp = p.sky;
    final copy = LaoshiCopy(app.lang);
    final res = LaoshiEngine.closureRemark(app, ok: ok, total: total, bct: bct);
    final badgeBg = switch (res.mood) {
      LaoshiMood.triumph => sp.pc,
      LaoshiMood.gentle => sp.mint,
      _ => sp.skyt,
    };
    final badgeInk = switch (res.mood) {
      LaoshiMood.triumph => sp.onPc,
      LaoshiMood.gentle => sp.mintInk,
      _ => sp.skytInk,
    };
    return Press(
      onTap: () => app.go('laoshi'),
      scale: 0.975,
      label: '${copy.brand}: ${res.text}',
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          decoration: BoxDecoration(
            color: p.sunk,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.line, width: 1),
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: badgeBg,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  copy.sealZh,
                  textScaler: TextScaler.noScaling,
                  style: F.s(13, family: F.hz, w: FontWeight.w700, c: badgeInk, h: 1),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      copy.brand,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: F.s(12, w: FontWeight.w700, c: p.fg),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      res.text,
                      style: F.s(12.5, c: p.soft, h: 1.35),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon2(I.chevRight, size: 16, color: p.soft),
            ],
          ),
        ),
      ),
    );
  }
}

class LaoshiScreen extends StatefulWidget {
  const LaoshiScreen({super.key});

  @override
  State<LaoshiScreen> createState() => _LaoshiScreenState();
}

class _LaoshiScreenState extends State<LaoshiScreen> {
  int _tab = 0; // 0=Racikan, 1=Cermin, 2=Ingatan, 3=Gulungan
  int? _budget;
  int _mirrorSub = 0; // 0=5 Pilar Radar, 1=7 Hari Weather
  int _leechIdx = 0;
  int _chapter = 0; // 0=Dasar, 1=Suara, 2=Kerja
  late bool _bct;
  String? _focusEl;

  @override
  void initState() {
    super.initState();
    _bct = app.bctMode;
    _consumeHooks();
    app.addListener(_onApp);
  }

  @override
  void didUpdateWidget(covariant LaoshiScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _consumeHooks();
  }

  @override
  void dispose() {
    app.removeListener(_onApp);
    super.dispose();
  }

  void _onApp() {
    if (!mounted) return;
    _consumeHooks();
    setState(() {});
  }

  void _consumeHooks() {
    if (app.laoshiFocusEl != null) {
      _focusEl = app.laoshiFocusEl;
      app.laoshiFocusEl = null;
      _bct = false;
    }
    if (app.laoshiInitTab != null) {
      _tab = app.laoshiInitTab!.clamp(0, 3);
      app.laoshiInitTab = null;
    }
  }

  void _onWorldChanged(bool bct) {
    setState(() {
      _bct = bct;
      _focusEl = null;
      _leechIdx = 0;
    });
    if (bct) {
      app.ensureBct().then((_) {
        if (mounted) setState(() {});
      });
    }
  }

  Future<void> _runAction(LaoshiAction action, {String? payload, List<Word> words = const []}) async {
    switch (action) {
      case LaoshiAction.session:
        app.setStudy('hsk');
        app.startSession(false);
      case LaoshiAction.quick:
        app.setStudy('hsk');
        app.startSession(false, quick: true);
      case LaoshiAction.preempt:
        app.setStudy('hsk');
        app.startPreemptReview();
      case LaoshiAction.leechDrill:
        if (words.isNotEmpty) {
          app.setStudy('hsk');
          app.startTargetedCards(words);
        } else if (!_bct) {
          app.setStudy('hsk');
          app.go('card');
        } else {
          app.setStudy('bct');
          app.bctPendingAct = 'review';
          app.go('home');
        }
      case LaoshiAction.ear:
        app.go('ear');
      case LaoshiAction.quiz:
        app.setStudy('hsk');
        if (words.isNotEmpty) {
          app.startTargetedQuiz(words);
        } else {
          app.go('quiz');
        }
      case LaoshiAction.grammar:
        await app.ensureGram();
        app.gramLevel = app.lm.baseLevel().clamp(1, 6);
        app.go('grammar');
      case LaoshiAction.shadowHsk:
        app.go('shadowing');
      case LaoshiAction.dailyTalk:
        await app.ensureDailyTalk();
        app.go('dailytalk');
      case LaoshiAction.hskk:
        app.setStudy('hsk');
        app.go('hskk');
      case LaoshiAction.placement:
        app.setStudy('hsk');
        app.go('placement');
      case LaoshiAction.bt:
        app.setStudy('hsk');
        app.go('bt');
      case LaoshiAction.exam:
        app.setStudy('hsk');
        app.mockMode = true;
        app.mockPick = 'hsk';
        app.go('quiz');
      case LaoshiAction.writeSheet:
        final snap = LaoshiEngine.compute(app, bctMode: _bct, budgetMin: _budget, focusElOverride: _focusEl);
        final item = snap.leeches.isNotEmpty ? snap.leeches.first : null;
        if (item != null && mounted) {
          await openWriteSheet(context, hanzi: item.hanzi, pinyin: item.pinyin, meaning: item.meaning);
        } else if (mounted) {
          final lvWords = app.by(app.lm.baseLevel().clamp(1, 6));
          if (lvWords.isNotEmpty) {
            final w = lvWords.first;
            await openWriteSheet(context, hanzi: w.h, pinyin: w.p, meaning: app.m1(w));
          }
        }
      case LaoshiAction.stats:
        if (_bct) {
          app.setStudy('bct');
          app.go('bctstats');
        } else {
          app.setStudy('hsk');
          app.go('stats');
        }
      case LaoshiAction.bctReview:
        await app.ensureBct();
        app.setStudy('bct');
        app.bctPendingAct = 'review';
        app.go('home');
      case LaoshiAction.bctNew:
        await app.ensureBct();
        app.setStudy('bct');
        app.bctPendingAct = 'cards';
        app.go('home');
      case LaoshiAction.bctTopic:
        await app.ensureBct();
        app.setStudy('bct');
        if (payload != null && payload.isNotEmpty) {
          app.bctPendingTopic = payload;
        } else {
          app.bctPendingAct = 'cards';
        }
        app.go('home');
      case LaoshiAction.bctTalk:
        app.setStudy('bct');
        app.go('talk');
      case LaoshiAction.shadowBct:
        app.setStudy('bct');
        app.go('bctshadow');
      case LaoshiAction.bctMock:
        await app.ensureBct();
        app.setStudy('bct');
        app.mockMode = true;
        app.mockPick = 'bct';
        app.mockSec = null;
        app.go('quiz');
      case LaoshiAction.backup:
        if (mounted) openBackup(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final pk = p.skyInk();
    final sp = p.sky;
    final copy = LaoshiCopy(app.lang);
    final snap = LaoshiEngine.compute(
      app,
      bctMode: _bct,
      budgetMin: _budget,
      focusElOverride: _focusEl,
    );
    final mq = MediaQuery.of(context);
    final textScale = mq.textScaler.scale(14) / 14.0;

    return LayoutBuilder(
      builder: (context, bc) {
        final useScroll = bc.maxHeight < 720 || textScale > 1.25;
        final orbSize = useScroll ? 58.0 : 72.0;

        final header = SkyZone(
          mist: true,
          child: Row(
            children: [
              RoundBtn(
                icon: I.back,
                label: app.t.back,
                size: 44,
                onTap: () => app.go(app.backTarget()),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            copy.brand,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: F.s(18, family: F.news, w: FontWeight.w600, c: pk.fg, h: 1.1),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: sp.pc,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            copy.sealZh,
                            textScaler: TextScaler.noScaling,
                            style: F.s(12, family: F.hz, w: FontWeight.w700, c: sp.onPc, h: 1),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      snap.subTag,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: F.s(12, w: FontWeight.w600, c: pk.fg, h: 1.2),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _WorldToggle(
                bct: _bct,
                copy: copy,
                onSelect: _onWorldChanged,
              ),
            ],
          ),
        );

        final hero = _HeroBanner(
          snap: snap,
          copy: copy,
          orbSize: orbSize,
          onEnergyTap: (e) {
            LaoshiEngine.setEnergy(app, e);
            setState(() {});
          },
          onOpenCounsel: () {
            openLaoshiCounseling(
              context,
              snap: snap,
              onRun: _runAction,
              onChanged: () {
                if (mounted) setState(() {});
              },
            );
          },
        );

        final seals = _FourSeals(
          active: _tab,
          discoveredCount: snap.discoveredCount,
          copy: copy,
          onSelect: (idx) => setState(() => _tab = idx),
        );

        final stageContent = AnimatedSwitcher(
          duration: motion(context, MD.base),
          transitionBuilder: inkSwap,
          child: KeyedSubtree(
            key: ValueKey('${_bct ? 'bct' : 'hsk'}_$_tab'),
            child: switch (_tab) {
              0 => _PlanStage(
                  snap: snap,
                  copy: copy,
                  scrollable: !useScroll,
                  onBudget: (m) => setState(() => _budget = m),
                  onRun: _runAction,
                ),
              1 => _MirrorStage(
                  snap: snap,
                  copy: copy,
                  subTab: _mirrorSub,
                  scrollable: !useScroll,
                  onSubTab: (i) => setState(() => _mirrorSub = i),
                  onSwitchToMemory: () => setState(() => _tab = 2),
                  onRun: _runAction,
                ),
              2 => _MemoryStage(
                  snap: snap,
                  copy: copy,
                  selectedIdx: _leechIdx.clamp(0, math.max(0, snap.leeches.length - 1)),
                  scrollable: !useScroll,
                  onSelect: (i) => setState(() => _leechIdx = i),
                  onWrite: (l) => openWriteSheet(context, hanzi: l.hanzi, pinyin: l.pinyin, meaning: l.meaning),
                  onRun: _runAction,
                ),
              _ => _ScrollsStage(
                  snap: snap,
                  copy: copy,
                  chapter: _chapter,
                  scrollable: !useScroll,
                  onChapter: (c) => setState(() => _chapter = c),
                  onOpenScroll: (s) {
                    LaoshiEngine.markScrollSeen(app, s.id);
                    _runAction(s.action);
                  },
                  onSnooze: (s) {
                    LaoshiEngine.snoozeScroll(app, s.id);
                    setState(() {});
                  },
                ),
            },
          ),
        );

        final topPad = mq.padding.top + 8;
        final botPad = mq.padding.bottom + 94;

        final anchoredHeader = HuhuTourAnchor(id: 'laoshi.header', child: header);
        final anchoredHero = HuhuTourAnchor(id: 'laoshi.hero', child: hero);
        final anchoredSeals = HuhuTourAnchor(id: 'laoshi.tabs', child: seals);

        final innerColumn = useScroll
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  anchoredHeader,
                  const SizedBox(height: 10),
                  anchoredHero,
                  const SizedBox(height: 10),
                  anchoredSeals,
                  const SizedBox(height: 10),
                  HuhuTourAnchor(
                    id: 'laoshi.stage',
                    child: Paper(
                      radius: 24,
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                      child: stageContent,
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  anchoredHeader,
                  const SizedBox(height: 10),
                  anchoredHero,
                  const SizedBox(height: 10),
                  anchoredSeals,
                  const SizedBox(height: 10),
                  Expanded(
                    child: HuhuTourAnchor(
                      id: 'laoshi.stage',
                      child: Paper(
                        radius: 24,
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                        child: stageContent,
                      ),
                    ),
                  ),
                ],
              );

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: useScroll
                ? SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(16, topPad, 16, botPad),
                    child: innerColumn,
                  )
                : Padding(
                    padding: EdgeInsets.fromLTRB(16, topPad, 16, botPad),
                    child: innerColumn,
                  ),
          ),
        );
      },
    );
  }
}

class _WorldToggle extends StatelessWidget {
  final bool bct;
  final LaoshiCopy copy;
  final ValueChanged<bool> onSelect;

  const _WorldToggle({
    required this.bct,
    required this.copy,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p.paper ?? Th.of(context).p;
    final sp = p.sky;
    return Container(
      height: 44,
      padding: EdgeInsets.zero,
      decoration: BoxDecoration(
        color: p.cardC,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: p.line, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (isBct, label) in [(false, copy.worldHsk), (true, copy.worldBct)])
            Press(
              onTap: () => onSelect(isBct),
              scale: 0.94,
              selected: bct == isBct,
              label: label,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 46, minHeight: 44),
                child: Container(
                  margin: const EdgeInsets.all(3),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: bct == isBct ? sp.pc : Colors.transparent,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    label,
                    style: F.s(12.5, w: FontWeight.w700, c: bct == isBct ? sp.onPc : p.soft, h: 1),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  final LaoshiSnapshot snap;
  final LaoshiCopy copy;
  final double orbSize;
  final ValueChanged<LaoshiEnergy> onEnergyTap;
  final VoidCallback onOpenCounsel;

  const _HeroBanner({
    required this.snap,
    required this.copy,
    required this.orbSize,
    required this.onEnergyTap,
    required this.onOpenCounsel,
  });

  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final pk = p.skyInk();
    final sp = p.sky;
    final r = app.lm.realm();
    final st = app.realmStage(r);
    final stageIdx = st?.i ?? 0;

    final landingOrb = KeyedSubtree(
      key: Flight.laoshiOrb,
      child: SizedBox.square(
        dimension: orbSize,
        child: ValueListenableBuilder<double?>(
          valueListenable: Flight.t,
          builder: (c, v, child) {
            final op = v == null ? 1.0 : ((v - 0.62) / 0.28).clamp(0.0, 1.0);
            return Opacity(opacity: op, child: child);
          },
          child: LaoshiOrbAura(
            mood: snap.mood,
            pad: 4,
            child: snap.bct
                ? Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: sp.pc,
                      border: Border.all(color: sp.primary, width: 1.5),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      copy.sealZh,
                      textScaler: TextScaler.noScaling,
                      style: F.s(orbSize * 0.34, family: F.hz, w: FontWeight.w700, c: sp.onPc, h: 1),
                    ),
                  )
                : WordOrb(
                    count: 42,
                    home: false,
                    realm: r,
                    stage: stageIdx,
                    semanticsLabel: copy.orbSemantics,
                  ),
          ),
        ),
      ),
    );

    final energySpecs = <(LaoshiEnergy e, String seal, String label)>[
      (LaoshiEnergy.fresh, '清', copy.energyFresh),
      (LaoshiEnergy.normal, '平', copy.energyNormal),
      (LaoshiEnergy.tired, '倦', copy.energyTired),
    ];

    return SkyZone(
      mist: true,
      child: Glass(
        radius: 22,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                landingOrb,
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        snap.greeting,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: F.s(12.5, w: FontWeight.w700, c: pk.fg, h: 1.2),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        snap.verdict,
                        style: F.s(13.5, w: FontWeight.w500, c: pk.fg, h: 1.38),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  '${copy.energyLabel}:',
                  style: F.s(12, w: FontWeight.w700, c: pk.fg),
                ),
                for (final spec in energySpecs)
                  Press(
                    onTap: () => onEnergyTap(spec.$1),
                    scale: 0.94,
                    selected: snap.energy == spec.$1,
                    label: '${copy.energyLabel} ${spec.$3}',
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                      child: Center(
                        widthFactor: 1,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
                          decoration: BoxDecoration(
                            color: snap.energy == spec.$1 ? sp.pc : p.cardC,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: snap.energy == spec.$1 ? sp.primary : p.line,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                spec.$2,
                                textScaler: TextScaler.noScaling,
                                style: F.s(
                                  12.5,
                                  family: F.hz,
                                  w: FontWeight.w700,
                                  c: snap.energy == spec.$1 ? sp.onPc : p.soft,
                                  h: 1,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                spec.$3,
                                style: F.s(
                                  12,
                                  w: FontWeight.w700,
                                  c: snap.energy == spec.$1 ? sp.onPc : p.fg,
                                  h: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            if (!snap.hideMilestone && snap.milestoneLine != null) ...[
              const SizedBox(height: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    snap.milestoneLine!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: F.s(12, w: FontWeight.w700, c: pk.fg, feat: F.tab),
                  ),
                  const SizedBox(height: 5),
                  FillBar(
                    value: snap.milestonePct,
                    color: sp.goldBar,
                    track: sp.bandHi,
                    height: 4,
                  ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            Builder(
              builder: (context) {
                final cc = CounselCopy(app.lang);
                final pact = snap.activePact;
                final hasPact = pact != null;
                final title = hasPact
                    ? cc.heroPactLine(snap.activePactDay, cc.pactName(pact.kind))
                    : cc.heroBtnTitle;
                return Press(
                  onTap: onOpenCounsel,
                  scale: 0.975,
                  label: title,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(10, 7, 10, 7),
                      decoration: BoxDecoration(
                        color: hasPact ? sp.mint : p.cardC,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: hasPact ? sp.mintInk.withValues(alpha: 0.35) : p.line,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: hasPact ? p.cardC : sp.pc,
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: Text(
                              cc.sealZh,
                              textScaler: TextScaler.noScaling,
                              style: F.s(
                                13.5,
                                family: F.hz,
                                w: FontWeight.w700,
                                c: hasPact ? sp.mintInk : sp.onPc,
                                h: 1,
                              ),
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: F.s(
                                12.5,
                                w: FontWeight.w700,
                                c: hasPact ? sp.mintInk : p.fg,
                                h: 1.2,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon2(I.chevRight, size: 15, color: hasPact ? sp.mintInk : p.soft),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 6),
            Builder(
              builder: (context) {
                final sc = SyllabusCopy(app.lang);
                final active = SyllabusEngine.activeSnapshot(app);
                return Press(
                  onTap: () => app.go('syllabus'),
                  scale: 0.975,
                  label: '${sc.mapBtn} · ${active.chapterTag} ${active.chapterTitle}',
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(10, 7, 10, 7),
                      decoration: BoxDecoration(
                        color: p.cardC,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: p.line, width: 1),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              color: sp.pc,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              active.levelTag,
                              style: F.s(11.5, w: FontWeight.w800, c: sp.onPc, h: 1.1),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${active.chapterTag} · ${active.chapterTitle}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: F.s(12.5, w: FontWeight.w700, c: p.fg, h: 1.2),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            sc.mapBtn,
                            style: F.s(12, w: FontWeight.w800, c: p.soft, h: 1.1),
                          ),
                          const SizedBox(width: 2),
                          Icon2(I.chevRight, size: 14, color: p.soft),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _FourSeals extends StatelessWidget {
  final int active;
  final int discoveredCount;
  final LaoshiCopy copy;
  final ValueChanged<int> onSelect;

  const _FourSeals({
    required this.active,
    required this.discoveredCount,
    required this.copy,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final sp = p.sky;
    final items = [
      (0, '策', copy.sealPlan, null),
      (1, '镜', copy.sealMirror, null),
      (2, '字', copy.sealMemory, null),
      (3, '秘', copy.sealScrolls, '$discoveredCount/10'),
    ];
    return Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: Press(
              onTap: () => onSelect(items[i].$1),
              scale: 0.95,
              selected: active == items[i].$1,
              label: items[i].$4 == null ? items[i].$3 : '${items[i].$3} ${items[i].$4}',
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 7),
                  decoration: BoxDecoration(
                    color: active == items[i].$1 ? sp.pc : p.cardC,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: active == items[i].$1 ? sp.primary : p.line,
                      width: active == items[i].$1 ? 1.5 : 1,
                    ),
                    boxShadow: active == items[i].$1 && !noBlur
                        ? sh([
                            BoxShadow(
                              color: sp.shadow.withValues(alpha: 0.25),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ])
                        : null,
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (active == items[i].$1)
                        Positioned(
                          right: 4,
                          top: 0,
                          child: Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              color: sp.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                items[i].$2,
                                textScaler: TextScaler.noScaling,
                                style: F.s(
                                  16,
                                  family: F.hz,
                                  w: FontWeight.w700,
                                  c: active == items[i].$1 ? sp.onPc : p.fg,
                                  h: 1.05,
                                ),
                              ),
                              if (items[i].$4 != null) ...[
                                const SizedBox(width: 4),
                                Text(
                                  items[i].$4!,
                                  style: F.s(
                                    10.5,
                                    w: FontWeight.w700,
                                    c: active == items[i].$1 ? sp.onPc : p.soft,
                                    feat: F.tab,
                                    h: 1,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 3),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              items[i].$3,
                              maxLines: 1,
                              style: F.s(
                                11.5,
                                w: FontWeight.w700,
                                c: active == items[i].$1 ? sp.onPc : p.soft,
                                feat: F.tab,
                                h: 1.1,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

