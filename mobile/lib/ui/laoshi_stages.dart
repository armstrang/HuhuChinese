part of 'laoshi.dart';

class _PlanStage extends StatelessWidget {
  final LaoshiSnapshot snap;
  final LaoshiCopy copy;
  final bool scrollable;
  final ValueChanged<int> onBudget;
  final Future<void> Function(LaoshiAction action, {String? payload, List<Word> words}) onRun;

  const _PlanStage({
    required this.snap,
    required this.copy,
    required this.scrollable,
    required this.onBudget,
    required this.onRun,
  });

  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final sp = p.sky;
    final isCalm = snap.energy == LaoshiEnergy.tired || snap.mood == LaoshiMood.gentle || snap.mood == LaoshiMood.calm;
    final primaryStep = snap.steps.isNotEmpty ? snap.steps.first : null;

    final listBody = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < snap.steps.length; i++)
          _StepRow(
            step: snap.steps[i],
            copy: copy,
            isFirst: i == 0,
            isLast: i == snap.steps.length - 1,
            onTap: () => onRun(snap.steps[i].action, payload: snap.steps[i].payload, words: snap.steps[i].targetWords),
          ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: scrollable ? MainAxisSize.max : MainAxisSize.min,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final m in snap.budgetOptions)
                  Press(
                    onTap: () => onBudget(m),
                    scale: 0.94,
                    selected: snap.budgetMin == m,
                    label: copy.minLabel(m),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 50, minHeight: 44),
                      child: Center(
                        widthFactor: 1,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: snap.budgetMin == m ? sp.pc : p.sunk,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: snap.budgetMin == m ? sp.primary : p.line, width: 1),
                          ),
                          child: Text(
                            copy.minLabel(m),
                            style: F.s(13, w: FontWeight.w700, c: snap.budgetMin == m ? sp.onPc : p.fg, feat: F.tab, h: 1),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: p.sunk,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.line, width: 1),
              ),
              child: Text(
                'FSRS-6 · ${snap.steps.length}×',
                style: F.s(11.5, w: FontWeight.w700, c: p.soft, feat: F.tab, h: 1),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (scrollable)
          Expanded(
            child: SingleChildScrollView(
              child: listBody,
            ),
          )
        else
          listBody,
        const SizedBox(height: 12),
        if (primaryStep != null)
          GoBtn(
            label: isCalm ? copy.startCalmCta(snap.budgetMin) : copy.startCta(snap.budgetMin),
            wide: true,
            onTap: () => onRun(primaryStep.action, payload: primaryStep.payload, words: primaryStep.targetWords),
          ),
      ],
    );
  }
}

class _StepRow extends StatelessWidget {
  final LaoshiStep step;
  final LaoshiCopy copy;
  final bool isFirst;
  final bool isLast;
  final VoidCallback onTap;

  const _StepRow({
    required this.step,
    required this.copy,
    required this.isFirst,
    required this.isLast,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final sp = p.sky;
    final activeColor = step.done ? p.good : sp.primary;

    final bead = step.done
        ? Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: p.good,
            ),
            child: Center(child: Icon2(I.check, size: 11, color: Pal.on(p.good))),
          )
        : isFirst
            ? Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: sp.primary,
                ),
                child: Center(
                  child: Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: sp.onPrimary,
                    ),
                  ),
                ),
              )
            : Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: p.cardC,
                  border: Border.all(color: activeColor, width: 2),
                ),
              );

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 24,
            child: Column(
              children: [
                Expanded(
                  child: isFirst
                      ? const SizedBox()
                      : Center(child: Container(width: 1.5, color: p.line)),
                ),
                bead,
                Expanded(
                  child: isLast
                      ? const SizedBox()
                      : Center(child: Container(width: 1.5, color: p.line)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 8),
              child: Press(
                onTap: onTap,
                scale: 0.975,
                label: '${step.title}. ${step.detail}',
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 54),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                    decoration: BoxDecoration(
                      color: p.sunk,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: isFirst ? sp.primary : p.line, width: 1),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      step.title,
                                      style: F.s(13.5, w: FontWeight.w700, c: p.fg, h: 1.2),
                                    ),
                                  ),
                                  if (step.done)
                                    Container(
                                      margin: const EdgeInsets.only(left: 6),
                                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                      decoration: BoxDecoration(color: sp.mint, borderRadius: BorderRadius.circular(8)),
                                      child: Text(copy.doneTag, style: F.s(11, w: FontWeight.w700, c: sp.mintInk, h: 1)),
                                    )
                                  else if (step.isNew)
                                    Container(
                                      margin: const EdgeInsets.only(left: 6),
                                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                      decoration: BoxDecoration(color: sp.lav, borderRadius: BorderRadius.circular(8)),
                                      child: Text(copy.newTag, style: F.s(11, w: FontWeight.w700, c: sp.lavInk, h: 1)),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                step.detail,
                                style: F.s(12, c: p.soft, h: 1.3),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          copy.minLabel(step.minutes),
                          style: F.s(12, w: FontWeight.w700, c: p.soft, feat: F.tab),
                        ),
                        const SizedBox(width: 4),
                        Icon2(I.chevRight, size: 16, color: p.soft),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MirrorStage extends StatelessWidget {
  final LaoshiSnapshot snap;
  final LaoshiCopy copy;
  final int subTab;
  final bool scrollable;
  final ValueChanged<int> onSubTab;
  final VoidCallback onSwitchToMemory;
  final Future<void> Function(LaoshiAction action, {String? payload, List<Word> words}) onRun;

  const _MirrorStage({
    required this.snap,
    required this.copy,
    required this.subTab,
    required this.scrollable,
    required this.onSubTab,
    required this.onSwitchToMemory,
    required this.onRun,
  });

  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final sp = p.sky;
    final radarSummary = snap.pillars.map((e) => '${e.label} ${e.score}%').join(', ');
    final weatherSummary = [
      for (var i = 0; i < math.min(snap.forecast7.length, snap.dayLabels.length); i++)
        '${snap.dayLabels[i]} ${snap.forecast7[i]}',
    ].join(', ');

    final innerContent = subTab == 0
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                label: '${copy.subRadar}: $radarSummary',
                child: SizedBox(
                  height: 174,
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _RadarPainter(
                        pillars: snap.pillars,
                        weakIdx: snap.weakPillarIndex,
                        lineColor: p.line,
                        fillColor: sp.primary,
                        dotBg: p.cardC,
                        labelColor: p.fg,
                        subColor: p.soft,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              _ForensicBox(
                forensic: snap.forensic,
                onTapAction: () {
                  if (snap.forensic.kind == ForensicKind.visualTwin) {
                    onSwitchToMemory();
                  } else if (snap.forensic.action != null) {
                    onRun(snap.forensic.action!);
                  }
                },
              ),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                label: '${copy.subWeather}: $weatherSummary',
                child: SizedBox(
                  height: 146,
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _WeatherPainter(
                        counts: snap.forecast7,
                        labels: snap.dayLabels,
                        cliffDay: snap.cliffDay,
                        barColor: sp.primary,
                        cliffColor: sp.goldBar,
                        mutedBarColor: p.sunk,
                        textColor: p.fg,
                        subColor: p.soft,
                        gridColor: p.line,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                decoration: BoxDecoration(
                  color: p.sunk,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: p.line, width: 1),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            snap.cliffDay > 0 && snap.cliffDay < snap.dayLabels.length
                                ? copy.weatherCliffMsg(snap.cliffCount, snap.dayLabels[snap.cliffDay])
                                : copy.weatherBalanced,
                            style: F.s(13, w: FontWeight.w700, c: p.fg, h: 1.25),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            copy.peakHourLine(snap.peakHour, snap.fsrsPersonalized, snap.fsrsReviewCount),
                            style: F.s(12, c: p.soft, h: 1.3),
                          ),
                        ],
                      ),
                    ),
                    if (snap.cliffDay > 0 && !snap.bct) ...[
                      const SizedBox(width: 8),
                      Press(
                        onTap: () => onRun(LaoshiAction.preempt),
                        scale: 0.94,
                        label: copy.preemptBtn(math.min(10, (snap.cliffCount / 3).ceil().clamp(6, 12))),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minWidth: 64, minHeight: 44),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: sp.pc,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: sp.primary, width: 1),
                            ),
                            child: Text(
                              copy.preemptBtn(math.min(10, (snap.cliffCount / 3).ceil().clamp(6, 12))),
                              style: F.s(12.5, w: FontWeight.w700, c: sp.onPc, h: 1),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: scrollable ? MainAxisSize.max : MainAxisSize.min,
      children: [
        Row(
          children: [
            for (final (idx, label) in [(0, copy.subRadar), (1, copy.subWeather)]) ...[
              if (idx > 0) const SizedBox(width: 8),
              Expanded(
                child: Press(
                  onTap: () => onSubTab(idx),
                  scale: 0.95,
                  selected: subTab == idx,
                  label: label,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: subTab == idx ? sp.pc : p.sunk,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: subTab == idx ? sp.primary : p.line, width: 1),
                      ),
                      child: Text(
                        label,
                        style: F.s(12.5, w: FontWeight.w700, c: subTab == idx ? sp.onPc : p.fg, h: 1),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        if (scrollable)
          Expanded(
            child: SingleChildScrollView(child: innerContent),
          )
        else
          innerContent,
        const SizedBox(height: 10),
        Tonal(
          height: 44,
          label: snap.bct ? copy.openBctStats : copy.openSoulStats,
          onTap: () {
            if (snap.bct) {
              app.setStudy('bct');
              app.go('bctstats');
            } else {
              app.soulPendingEl = snap.weakSoulEl;
              app.setStudy('hsk');
              app.go('soul');
            }
          },
        ),
      ],
    );
  }
}

class _ForensicBox extends StatelessWidget {
  final LaoshiForensic forensic;
  final VoidCallback onTapAction;

  const _ForensicBox({
    required this.forensic,
    required this.onTapAction,
  });

  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final sp = p.sky;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: p.sunk,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.line, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  forensic.headline,
                  style: F.s(13, w: FontWeight.w700, c: p.fg, h: 1.25),
                ),
              ),
              if (forensic.actionLabel != null) ...[
                const SizedBox(width: 8),
                Press(
                  onTap: onTapAction,
                  scale: 0.94,
                  label: forensic.actionLabel!,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: sp.pc,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        forensic.actionLabel!,
                        style: F.s(11.5, w: FontWeight.w700, c: sp.onPc, h: 1),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 4),
          Text(
            forensic.detail,
            style: F.s(12, c: p.soft, h: 1.35),
          ),
        ],
      ),
    );
  }
}

class _MemoryStage extends StatelessWidget {
  final LaoshiSnapshot snap;
  final LaoshiCopy copy;
  final int selectedIdx;
  final bool scrollable;
  final ValueChanged<int> onSelect;
  final Future<void> Function(LaoshiLeech leech) onWrite;
  final Future<void> Function(LaoshiAction action, {String? payload, List<Word> words}) onRun;

  const _MemoryStage({
    required this.snap,
    required this.copy,
    required this.selectedIdx,
    required this.scrollable,
    required this.onSelect,
    required this.onWrite,
    required this.onRun,
  });

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final sp = p.sky;
    if (snap.leeches.isEmpty) {
      return Center(child: Text(copy.fxFreshHeadline, style: F.s(13.5, c: p.soft)));
    }
    final cur = snap.leeches[selectedIdx];
    final hskDrillWords = [
      if (cur.word != null) cur.word!,
      for (final l in snap.leeches)
        if (l.word != null && l.word!.id != cur.word?.id) l.word!,
    ];

    final detailCard = AnimatedSwitcher(
      duration: motion(context, MD.fast),
      transitionBuilder: inkSwap,
      child: Container(
        key: ValueKey(cur.hanzi),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: p.sunk,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: p.line, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: p.cardC,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: p.line, width: 1),
                  ),
                  child: CustomPaint(
                    painter: _TianGridPainter(p.line),
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Text(
                            cur.hanzi,
                            style: F.s(26, family: F.hz, w: FontWeight.w700, c: p.fg, h: 1),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cur.pinyin,
                        style: F.s(14, w: FontWeight.w700, c: p.fg, h: 1.2),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        cur.meaning,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: F.s(13, w: FontWeight.w500, c: p.soft, h: 1.25),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Spk(cur.hanzi, pinyin: cur.pinyin, size: 44),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                SoftPill(
                  cur.isStarter ? copy.starterBadge : copy.recallBadge(cur.recallPct),
                  bg: cur.isStarter ? sp.mint : sp.pc,
                  ink: cur.isStarter ? sp.mintInk : sp.onPc,
                ),
                if (cur.confusedWith != null)
                  SoftPill(
                    copy.confusedTwinBadge(cur.confusedWith!),
                    bg: sp.lav,
                    ink: sp.lavInk,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              cur.tip,
              style: F.s(12.5, c: p.fg, h: 1.38),
            ),
            if (cur.morphemeAnchor != null && cur.morphemeSiblings.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                decoration: BoxDecoration(
                  color: p.cardC,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.line, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 20,
                          height: 20,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: sp.skyt,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '构',
                            textScaler: TextScaler.noScaling,
                            style: F.s(11, family: F.hz, w: FontWeight.w700, c: sp.skytInk, h: 1),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            copy.morphemeFamilyLabel(cur.morphemeAnchor!),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: F.s(11.5, w: FontWeight.w700, c: p.soft, h: 1.2),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 5,
                      children: [
                        for (final sib in cur.morphemeSiblings)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: p.sunk,
                              borderRadius: BorderRadius.circular(9),
                              border: Border.all(color: p.line, width: 1),
                            ),
                            child: Text(
                              '${sib.hanzi} · ${sib.meaning}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: F.s(11.5, w: FontWeight.w600, c: p.fg, h: 1.15),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Tonal(
                    height: 46,
                    label: copy.writeGridBtn,
                    onTap: () => onWrite(cur),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Press(
                    onTap: () {
                      if (hskDrillWords.isNotEmpty) {
                        onRun(LaoshiAction.leechDrill, words: hskDrillWords);
                      } else if (cur.bctWord != null && cur.bctWord!.s.isNotEmpty) {
                        onRun(LaoshiAction.bctTopic, payload: cur.bctWord!.s);
                      } else {
                        onRun(LaoshiAction.bctReview);
                      }
                    },
                    scale: 0.955,
                    ripple: 999,
                    rippleColor: onAccOf(th),
                    label: copy.slowDrillBtn,
                    child: Container(
                      height: 46,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: th.acc,
                        borderRadius: BorderRadius.circular(999),
                        boxShadow: sh([
                          BoxShadow(
                            color: th.acc.withValues(alpha: 0.35),
                            offset: const Offset(0, 8),
                            blurRadius: 18,
                            spreadRadius: -10,
                          ),
                        ]),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon2(I.play, size: 12, color: onAccOf(th), width: 2.3),
                          const SizedBox(width: 7),
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                copy.slowDrillBtn,
                                maxLines: 1,
                                style: F.s(14, w: FontWeight.w700, c: onAccOf(th), h: 1),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: scrollable ? MainAxisSize.max : MainAxisSize.min,
      children: [
        Row(
          children: [
            for (var i = 0; i < snap.leeches.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: Press(
                  onTap: () => onSelect(i),
                  scale: 0.94,
                  selected: i == selectedIdx,
                  label: snap.leeches[i].hanzi,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 58),
                    child: Container(
                      alignment: Alignment.center,
                      padding: const EdgeInsets.fromLTRB(6, 8, 6, 7),
                      decoration: BoxDecoration(
                        color: i == selectedIdx ? sp.pc : p.sunk,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: i == selectedIdx ? sp.primary : p.line, width: 1),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              snap.leeches[i].hanzi,
                              style: F.s(
                                18,
                                family: F.hz,
                                w: FontWeight.w700,
                                c: i == selectedIdx ? sp.onPc : p.fg,
                                h: 1,
                              ),
                            ),
                          ),
                          const SizedBox(height: 5),
                          Container(
                            width: 24,
                            height: 3,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(2),
                              color: snap.leeches[i].isStarter
                                  ? p.good
                                  : (snap.leeches[i].recallPct >= 85
                                      ? p.good
                                      : (snap.leeches[i].recallPct >= 65 ? sp.goldBar : p.bad)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 12),
        if (scrollable)
          Expanded(
            child: SingleChildScrollView(child: detailCard),
          )
        else
          detailCard,
      ],
    );
  }
}

class _ScrollsStage extends StatelessWidget {
  final LaoshiSnapshot snap;
  final LaoshiCopy copy;
  final int chapter;
  final bool scrollable;
  final ValueChanged<int> onChapter;
  final ValueChanged<LaoshiScroll> onOpenScroll;
  final ValueChanged<LaoshiScroll> onSnooze;

  const _ScrollsStage({
    required this.snap,
    required this.copy,
    required this.chapter,
    required this.scrollable,
    required this.onChapter,
    required this.onOpenScroll,
    required this.onSnooze,
  });

  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final sp = p.sky;
    final list = snap.scrolls.where((s) => s.chapter == chapter).toList();

    final rows = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < list.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          _ScrollRow(
            item: list[i],
            copy: copy,
            onOpen: () => onOpenScroll(list[i]),
            onSnooze: () => onSnooze(list[i]),
          ),
        ],
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: scrollable ? MainAxisSize.max : MainAxisSize.min,
      children: [
        Row(
          children: [
            for (var i = 0; i < copy.chapters.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: Press(
                  onTap: () => onChapter(i),
                  scale: 0.94,
                  selected: i == chapter,
                  label: copy.chapters[i],
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: Container(
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: BoxDecoration(
                        color: i == chapter ? sp.pc : p.sunk,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: i == chapter ? sp.primary : p.line, width: 1),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          copy.chapters[i],
                          style: F.s(12, w: FontWeight.w700, c: i == chapter ? sp.onPc : p.fg, h: 1),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        if (scrollable)
          Expanded(
            child: SingleChildScrollView(child: rows),
          )
        else
          rows,
      ],
    );
  }
}

class _ScrollRow extends StatelessWidget {
  final LaoshiScroll item;
  final LaoshiCopy copy;
  final VoidCallback onOpen;
  final VoidCallback onSnooze;

  const _ScrollRow({
    required this.item,
    required this.copy,
    required this.onOpen,
    required this.onSnooze,
  });

  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final sp = p.sky;
    final tag = item.discovered
        ? copy.discoveredTag
        : (item.snoozed ? copy.snoozedTag : (item.recommended ? copy.recommendedTag : null));
    final tagBg = item.discovered ? sp.mint : (item.recommended ? sp.lav : p.surface);
    final tagInk = item.discovered ? sp.mintInk : (item.recommended ? sp.lavInk : p.soft);

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
      decoration: BoxDecoration(
        color: p.sunk,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: item.recommended ? sp.primary : p.line, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: item.discovered ? sp.mint : sp.pc,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              item.seal,
              textScaler: TextScaler.noScaling,
              style: F.s(15, family: F.hz, w: FontWeight.w700, c: item.discovered ? sp.mintInk : sp.onPc, h: 1),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: F.s(13, w: FontWeight.w700, c: p.fg, h: 1.2),
                ),
                const SizedBox(height: 2),
                Text(
                  item.why,
                  style: F.s(11.5, c: p.soft, h: 1.3),
                ),
                if (tag != null) ...[
                  const SizedBox(height: 4),
                  SoftPill(tag, bg: tagBg, ink: tagInk),
                ],
              ],
            ),
          ),
          const SizedBox(width: 6),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Press(
                onTap: onOpen,
                scale: 0.94,
                label: '${copy.openToolBtn} ${item.title}',
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 56, minHeight: 44),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: sp.pc,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      copy.openToolBtn,
                      style: F.s(12, w: FontWeight.w700, c: sp.onPc, h: 1),
                    ),
                  ),
                ),
              ),
              if (!item.discovered && !item.snoozed)
                Press(
                  onTap: onSnooze,
                  scale: 0.94,
                  label: '${copy.snoozeBtn} ${item.title}',
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 56, minHeight: 44),
                    child: Center(
                      child: Text(
                        copy.snoozeBtn,
                        style: F.s(11.5, w: FontWeight.w600, c: p.soft, h: 1),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
