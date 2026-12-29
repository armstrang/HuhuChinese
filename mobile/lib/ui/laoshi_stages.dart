part of 'laoshi.dart';

/// The pages that open from Huhu Laoshi's main one (Josh, 23 Dec 2026, mocks p3, p4 and r03): the mirror (the weakest
/// skill largest, the pair that is mixed up side by side), the words that keep going wrong, the tools.
extension _LaoshiStages on _LaoshiScreenState {
  Widget _calmPage(BuildContext context, String title, List<Widget> children, {Widget? bottom}) => CalmPage(
    title: title,
    controller: _scroll,
    bottom: bottom,
    onBack: () {
      if (!_back()) app.go(app.backTarget());
    },
    children: children,
  );

  /// opens the practice that lifts one of the mirror's skills
  void _trainPillar(LaoshiPillar x) {
    switch (x.key) {
      case 'recall':
        _runAction(LaoshiAction.session);
      case 'listen':
        _runAction(LaoshiAction.ear);
      case 'meaning':
        trainKind(app.lm.baseLevel().clamp(1, app.band ? 7 : 6), 'm');
      case 'grammar':
        _runAction(LaoshiAction.grammar);
      case 'active':
        _runAction(LaoshiAction.dailyTalk);
      case 'bct_speak':
        _runAction(LaoshiAction.bctTalk);
      default:
        _runAction(LaoshiAction.bctNew);
    }
  }

  Widget _mirror(BuildContext context, LaoshiSnapshot snap) {
    final th = Th.of(context);
    final p = th.p;
    final d = app.dna, cc = CoachCopy(app.lang), copy = LaoshiCopy(app.lang);
    final weak = snap.pillars[snap.weakPillarIndex.clamp(0, snap.pillars.length - 1)];
    final rest = [
      for (final x in snap.pillars)
        if (x.key != weak.key) x,
    ]..sort((a, b) => a.score - b.score);
    final even = rest.isEmpty || rest.first.score - weak.score < 5;
    final found = LaoshiCoach.find(app, bct: _bct);
    final fx = snap.forensic;
    return _calmPage(context, cc.mirrorT, [
      Ground(
        child: Builder(
          builder: (context) {
            final g = Th.pal(context);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                MergeSemantics(
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final name = F.s(25, w: FontWeight.w700, c: g.fg, h: 1.2, ls: -.3);
                      final num = F.s(35, w: FontWeight.w700, c: g.fg, h: 1.1, ls: -.8, feat: F.tab);
                      final said = Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(app.flat.weakest1, style: F.s(16, w: FontWeight.w600, c: g.fg)),
                          Text(weak.label, style: name),
                        ],
                      );
                      final score = Text('${weak.score}%', style: num);
                      // (large text on a small phone: the number goes under the name before it breaks a word of it)
                      if (!wordsFit(context, weak.label, name, box.maxWidth - 12 - textWidth(context, '${weak.score}%', num))) {
                        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [said, score]);
                      }
                      return Row(crossAxisAlignment: CrossAxisAlignment.end, children: [Expanded(child: said), const SizedBox(width: 12), score]);
                    },
                  ),
                ),
                const SizedBox(height: 10),
                CutBar(value: weak.score / 100),
              ],
            );
          },
        ),
      ),
      Paper(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(even ? d.evenAll : d.behind(weak.label), style: F.s(16, c: p.fg, h: 1.4)),
            const SizedBox(height: 6),
            for (final x in rest)
              MergeSemantics(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 40),
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final st = F.s(16, c: p.fg, h: 1.25), ns = F.s(16, c: p.soft, feat: F.tab);
                      final name = Text(x.label, style: st), bar = FillBar(value: x.score / 100, color: p.sky.primary, height: 7);
                      final n = math.max(46.0, textWidth(context, '${x.score}%', ns));
                      final score = ConstrainedBox(
                        constraints: const BoxConstraints(minWidth: 46),
                        child: Text('${x.score}%', textAlign: TextAlign.right, style: ns),
                      );
                      // (large text: the name has its line, the bar stands under it)
                      if (!wordsFit(context, x.label, st, (box.maxWidth - 20 - n) * 4 / 11)) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(children: [Expanded(child: name), const SizedBox(width: 10), score]),
                              const SizedBox(height: 4),
                              bar,
                            ],
                          ),
                        );
                      }
                      return Row(
                        children: [
                          Expanded(flex: 4, child: name),
                          const SizedBox(width: 10),
                          Expanded(flex: 7, child: bar),
                          const SizedBox(width: 10),
                          score,
                        ],
                      );
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
      if (found != null && found.pairs.isNotEmpty) ...[
        CalmH(d.mixedUp),
        Paper(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(padding: const EdgeInsets.fromLTRB(12, 18, 12, 16), child: _MixedPair(found.pairs.first)),
              Padding(padding: const EdgeInsets.only(left: 16), child: Container(height: 1, color: p.line)),
              CalmRow(title: d.trainDiff, onTap: () => _open(LaoshiView.proof)),
            ],
          ),
        ),
      ] else if (fx.kind != ForensicKind.fresh) ...[
        const SizedBox(height: 12),
        CalmList([
          CalmRow(
            title: fx.headline,
            sub: fx.detail,
            onTap: fx.action == null && fx.kind != ForensicKind.visualTwin
                ? null
                : () => fx.kind == ForensicKind.visualTwin ? _open(LaoshiView.words) : _runAction(fx.action!),
          ),
        ]),
      ],
      const SizedBox(height: 8),
      QuietLink(
        snap.bct ? copy.openBctStats : copy.openSoulStats,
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
    ], bottom: BottomAct(label: d.train(weak.label), onTap: () => _trainPillar(weak)));
  }

  Widget _words(BuildContext context, LaoshiSnapshot snap) {
    final th = Th.of(context);
    final p = th.p;
    final d = app.dna, cc = CoachCopy(app.lang), copy = LaoshiCopy(app.lang);
    final all = snap.leeches;
    // nothing to show yet: what will stand here, and the way to begin
    if (all.isEmpty) {
      return _calmPage(
        context,
        cc.wordsT,
        [HuhuSays(copy.fxFreshHeadline), QuietLine(copy.fxFreshDetail)],
        bottom: BottomAct(label: cc.startNow, onTap: () => _runAction(_bct ? LaoshiAction.bctReview : LaoshiAction.session)),
      );
    }
    final at = _leechIdx.clamp(0, all.length - 1);
    final x = all[at];
    final drill = [
      if (x.word != null) x.word!,
      for (final l in all)
        if (l.word != null && l.word!.id != x.word?.id) l.word!,
    ];
    return _calmPage(
      context,
      cc.wordsT,
      [
        const SizedBox(height: 4),
        WordPills(place: 'laoshi-words', count: all.length, at: at, han: (i) => all[i].hanzi, label: (i) => '${all[i].hanzi}, ${all[i].meaning}', onPick: _pickWord),
        const SizedBox(height: 12),
        PageTurn(
          id: x.hanzi,
          at: at,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SkyBlock(
                padding: const EdgeInsets.fromLTRB(4, 8, 4, 22),
                child: Press(
                  onTap: () => speak(x.hanzi, pinyin: x.pinyin),
                  label: '${x.hanzi}, ${x.pinyin}, ${x.meaning}, ${app.t.earPlay}',
                  child: Column(
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          x.hanzi,
                          textScaler: TextScaler.noScaling,
                          locale: const Locale('zh', 'CN'),
                          style: F.s(120, family: F.hz, w: FontWeight.w700, c: p.fg, h: 1.18),
                        ),
                      ),
                      Text(x.pinyin, style: F.s(20, w: FontWeight.w700, c: p.fg)),
                      Text(x.meaning, textAlign: TextAlign.center, style: F.s(17, c: p.soft, h: 1.35)),
                    ],
                  ),
                ),
              ),
              Paper(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!x.isStarter && x.wrongCount > 0) ...[
                      Text(d.wrongOf(x.wrongCount), style: F.s(20, w: FontWeight.w800, c: p.fg)),
                      const SizedBox(height: 4),
                    ],
                    // known today and still often missed: it slips between days (never "remembers 100 %" beside it)
                    Text(
                      x.confusedWith != null ? d.mixD(x.confusedWith!) : (!x.isStarter && x.wrongCount >= 3 ? d.slipsD : x.tip),
                      style: F.s(16, c: p.soft, h: 1.45),
                    ),
                  ],
                ),
              ),
              if (x.morphemeSiblings.isNotEmpty) ...[
                const SizedBox(height: 12),
                Paper(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(d.sameChar, style: F.s(16, c: p.soft)),
                      for (final s in x.morphemeSiblings.take(2))
                        Press(
                          onTap: () => speak(s.hanzi, pinyin: s.pinyin),
                          label: '${s.hanzi}, ${s.meaning}',
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 50),
                            child: Row(
                              children: [
                                Text(s.hanzi, locale: const Locale('zh', 'CN'), style: F.s(20, family: F.hz, w: FontWeight.w700, c: p.fg)),
                                const SizedBox(width: 16),
                                Expanded(child: Text(s.meaning, textAlign: TextAlign.right, style: F.s(16, c: p.soft, h: 1.25))),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
      bottom: BottomAct(
        label: d.trainWord(x.hanzi),
        onTap: () {
          if (drill.isNotEmpty) {
            _runAction(LaoshiAction.leechDrill, words: drill);
          } else if (x.bctWord != null && x.bctWord!.s.isNotEmpty) {
            _runAction(LaoshiAction.bctTopic, payload: x.bctWord!.s);
          } else {
            _runAction(LaoshiAction.bctReview);
          }
        },
        link: d.writeIt,
        onLink: () => openWriteSheet(context, hanzi: x.hanzi, pinyin: x.pinyin, meaning: x.meaning),
      ),
    );
  }

  Widget _tools(BuildContext context, LaoshiSnapshot snap) {
    final p = Th.of(context).p;
    final d = app.dna, cc = CoachCopy(app.lang);
    final by = {for (final s in snap.scrolls) s.id: s};
    void go(LaoshiScroll s) {
      LaoshiEngine.markScrollSeen(app, s.id);
      _runAction(s.action);
    }

    // one pick on top: the pair that is mixed up, else the tool that would help and was never opened
    final found = LaoshiCoach.find(app, bct: _bct);
    final pick = found != null && found.cause.sound ? by['ear'] : snap.scrolls.where((s) => s.recommended).firstOrNull;
    final why = pick == null
        ? ''
        : found != null && found.pairs.isNotEmpty && pick.id == 'ear'
        ? cc.tellApart(found.pairs.first.a.h, found.pairs.first.b.h)
        : pick.why;
    List<Widget> group(String title, List<String> ids, (Color, Color) tone) => [
      CalmH(title),
      CalmList([
        for (final id in ids)
          if (by[id] != null && id != pick?.id) _tool(by[id]!, tone, go),
      ]),
    ];
    return _calmPage(context, cc.toolsT, [
      if (pick != null) ...[
        Paper(
          padding: EdgeInsets.zero,
          child: Press(
            onTap: () => go(pick),
            scale: .985, wash: true,
            label: '${d.todayTool}, ${pick.title}, $why',
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: Row(
                children: [
                  const HuhuFace(60),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(d.todayTool, style: F.s(14, c: p.soft)),
                        Text(pick.title, style: F.s(20, w: FontWeight.w800, c: p.fg, h: 1.25)),
                        Text(why, style: F.s(16, c: p.soft, h: 1.35)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon2(I.chevRight, size: 17, color: p.soft),
                ],
              ),
            ),
          ),
        ),
      ],
      ...group(d.toolsWords, const ['cards', 'grammar', 'write'], (p.sky.pc, p.sky.onPc)),
      ...group(d.toolsEar, const ['ear', 'dailytalk', 'shadow', 'bct_talk'], (p.sky.mint, p.sky.mintInk)),
      ...group(d.toolsExam, const ['sim', 'stats', 'backup'], (p.sky.lav, p.sky.lavInk)),
    ]);
  }

  Widget _tool(LaoshiScroll s, (Color, Color) tone, void Function(LaoshiScroll) go) => CalmRow(
    han: s.seal,
    tone: tone,
    title: s.title,
    // the simulations are our own questions: said where they are opened
    sub: s.id == 'sim' ? s.why : null,
    onTap: () => go(s),
  );
}

/// two words that are taken for each other, side by side in the colours of their tones; a tap says one
class _MixedPair extends StatelessWidget {
  final CoachPair pair;
  const _MixedPair(this.pair);
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    Widget side(Word w) => Expanded(
      child: Press(
        onTap: app.canSay(w.h, pinyin: w.p) ? () => speak(w.h, pinyin: w.p) : null,
        scale: .97,
        label: '${w.h}, ${w.p}, ${app.m1(w)}',
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                w.h,
                textScaler: TextScaler.noScaling,
                locale: const Locale('zh', 'CN'),
                style: F.s(60, family: F.hz, w: FontWeight.w700, c: w.s.length == 1 ? p.t(tone(w.s.first)) : p.fg, h: 1.15),
              ),
            ),
            const SizedBox(height: 4),
            Text(w.p, textAlign: TextAlign.center, style: F.s(17, w: FontWeight.w800, c: p.fg)),
            Text(app.m1(w), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: F.s(16, c: p.soft, h: 1.3)),
          ],
        ),
      ),
    );
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [side(pair.a), Container(width: 1, color: p.line), side(pair.b)],
      ),
    );
  }
}
