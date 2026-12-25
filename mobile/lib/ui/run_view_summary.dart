part of 'run_view.dart';

// ---------------------------------------------------------------- the end of a run
/// v14 · hidup: the end of a round, measured: the score ring sweeps, a 好 seal lands on a good round, how it went
/// against the last round of the same kind and how long it took, what grew, what to repeat; then one tap for the
/// misses again or another round
class _Summary extends StatefulWidget {
  final Run r;
  const _Summary(this.r);
  @override
  State<_Summary> createState() => _SummaryState();
}

class _SummaryState extends State<_Summary> {
  final _upKey = GlobalKey();
  bool _flown = false;

  /// the words that grew fly into the Soul Sea seal once the ring has filled
  void _fly(List<String> hanzi) {
    if (_flown || hanzi.isEmpty) return;
    _flown = true;
    Future.delayed(const Duration(milliseconds: 950), () {
      if (!mounted) return;
      final b = _upKey.currentContext?.findRenderObject() as RenderBox?;
      if (b == null || !b.attached || !b.hasSize) return;
      final p = Th.of(context).p;
      SealFlight.fly(context, from: b.localToGlobal(Offset.zero) & b.size, hanzi: hanzi, ink: p.fg, paper: p.cardC);
    });
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.r;
    final R = app.runner;
    R.close();
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final n = r.tot, ok = r.ok;
    final pct = n > 0 ? (ok / n * 100).round() : 0;
    final grown = [
      for (final e in r.before.entries)
        if (app.vocab.idx[e.key] case final d? when app.lvl(d) > math.max(e.value, 0)) d.h,
    ];
    final up = grown.length;
    if (up > 0) _fly(grown);
    final wrong = r.wrong.values.toList();
    final seen = <String>{};
    final pairs = r.conf
        .where((c) {
          final k = c.$1.compareTo(c.$2) < 0 ? '${c.$1}${c.$2}' : '${c.$2}${c.$1}';
          return seen.add(k);
        })
        .take(3)
        .toList();
    final kind = r.quick ? 'quick' : r.mode;
    final notes = <String>[];
    if (r.over > 0) notes.add(t.sumOver(r.over));
    final secs = (((r.t1 ?? nowMs()) - r.t0) / 1000).round();
    final good = n > 0 && pct >= 80;
    final ringC = good ? p.good : th.acc;
    final prev = r.prevPct;
    final delta = prev == null || n == 0 ? null : pct - prev;
    final quizLike = r.mode == 'quiz' || r.mode == 'card';
    final more = r.mode == 'card' ? app.cN : app.qN;

    Widget tile(String label, int v, Pastel tone, {Key? key}) {
      final (bg, ink) = pastelOf(p, tone);
      return Expanded(
        child: Container(
          key: key,
          constraints: const BoxConstraints(minHeight: 70),
          padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(18)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: F.s(12, c: ink),
              ),
              const SizedBox(height: 4),
              RollNum(
                v,
                style: F.s(26, w: FontWeight.w300, c: p.fg, feat: F.tab, ls: -.5),
              ),
            ],
          ),
        ),
      );
    }

    void again() => R.redoMissed(r);
    void another() {
      if (r.quick) {
        app.sessionQuick = false;
      } else if (r.mode == 'session') {
        app.sessionExtra = true;
      }
      R.reset();
      app.changed();
    }

    return Paper(
      radius: 28,
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Row(
                children: [
                  ResultRing(
                    value: n == 0 ? 0 : ok / n,
                    color: ringC,
                    size: 118,
                    child: n == 0
                        ? Text(
                            '好',
                            style: F.s(40, family: F.hz, w: FontWeight.w700, c: p.fg),
                          )
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              RollNum(
                                ok,
                                format: (v) => '$v',
                                style: F.s(36, w: FontWeight.w300, c: p.fg, feat: F.tab, ls: -1, h: 1),
                              ),
                              Text(
                                '/ $n',
                                style: F.s(12.5, c: p.soft, feat: F.tab),
                              ),
                            ],
                          ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.only(right: good ? 48 : 0),
                          child: Text(
                            L10.text(t.sumT[kind]),
                            style: F.s(22, family: F.news, w: FontWeight.w500, c: p.fg, h: 1.15),
                          ),
                        ),
                        if (n > 0) ...[
                          const SizedBox(height: 6),
                          RollNum(
                            pct,
                            format: (v) => '$v%',
                            style: F.s(15, w: FontWeight.w700, c: ringC, feat: F.tab),
                          ),
                          if (delta != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                delta > 0
                                    ? '↑ ${t.sumDeltaUp(delta)}'
                                    : (delta < 0 ? '↓ ${t.sumDeltaDown(-delta)}' : t.sumDeltaSame),
                                style: F.s(12.5, w: FontWeight.w600, c: delta > 0 ? p.good : p.soft),
                              ),
                            ),
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              t.sumTime(_mmss(secs)),
                              style: F.s(12.5, c: p.soft, feat: F.tab),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              if (good) const Positioned(right: -4, top: -6, child: Stamp(child: GoodSeal())),
            ],
          ),
          if (n > 0) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                tile(t.sumUp, up, Pastel.mint, key: _upKey),
                const SizedBox(width: 8),
                tile(t.sumCombo, r.bestCombo, Pastel.pea),
                const SizedBox(width: 8),
                tile(t.sumAgain, wrong.length, Pastel.lav),
              ],
            ),
          ] else
            _Note(t.sumEmpty),
          for (final x in notes) _Note(x),
          for (final x in r.notes) _Note(x, accent: true),
          if (pairs.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(t.sumConf, style: F.s(12.5, c: p.soft)),
                for (final (a, b) in pairs) SoftPill('${app.vocab.idx[a]?.h ?? ''} ↔ ${app.vocab.idx[b]?.h ?? ''}'),
              ],
            ),
          ],
          if (wrong.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              t.sumWrong,
              style: F.s(12.5, w: FontWeight.w600, c: p.soft),
            ),
            const SizedBox(height: 8),
            Wrap(spacing: 6, runSpacing: 6, children: [for (final d in wrong.take(12)) WordChip(w: d, short: true)]),
          ],
          const SizedBox(height: 14),
          LaoshiClosingStrip(ok: ok, total: n, bct: false),
          const SizedBox(height: 14),
          if (quizLike && wrong.isNotEmpty) ...[
            GoBtn(label: t.sumAgainN(wrong.length), wide: true, icon: I.chevRight, onTap: again),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Tonal(label: t.sumMoreN(more), onTap: another),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Tonal(label: t.sumHome, onTap: () => app.go('home')),
                ),
              ],
            ),
          ] else ...[
            GoBtn(
              label: quizLike
                  ? t.sumMoreN(more)
                  : (r.quick ? t.quickMore : (r.mode == 'session' ? t.sumSessionMore : t.sumMore)),
              wide: true,
              icon: I.chevRight,
              onTap: another,
            ),
            const SizedBox(height: 10),
            Tonal(label: t.sumHome, onTap: () => app.go('home')),
          ],
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  final String text;
  final bool accent;
  const _Note(this.text, {this.accent = false});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    // a short line sits centred, a paragraph reads from the left
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: SizedBox(
        width: double.infinity,
        child: Rich(
          text,
          style: F.s(14.5, c: accent ? p.fg : p.soft, h: 1.45),
          align: plainText(text).length > 72 ? TextAlign.start : TextAlign.center,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- rest (调息)
class _BreakView extends StatefulWidget {
  final Run r;
  const _BreakView(this.r);
  @override
  State<_BreakView> createState() => _BreakViewState();
}

class _BreakViewState extends State<_BreakView> with SingleTickerProviderStateMixin {
  late final AnimationController _b = AnimationController(vsync: this, duration: const Duration(seconds: 8));
  Timer? _sec;

  @override
  void initState() {
    super.initState();
    // the countdown redraws only this view, once a second
    _sec = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && widget.r.brk?.end != null) setState(() {});
    });
  }

  @override
  void dispose() {
    _sec?.cancel();
    _b.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final t = app.t;
    final R = app.runner;
    final b = widget.r.brk!;
    final f = b.f;
    final left = b.end != null ? math.max(0, ((b.end! - nowMs()) / 1000).ceil()) : 300;
    final done = b.end != null && left <= 0;
    if (b.end != null && !done && !calmOf(context)) {
      if (!_b.isAnimating) _b.repeat();
    } else {
      _b.stop();
    }
    final why = f['k'] == 'acc' ? t.brAcc(f['a'], f['b']) : (f['k'] == 'slow' ? t.brSlow : t.brTime(f['m']));
    final still = calmOf(context);
    return Glass(
      solid: true,
      radius: 30,
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '调息',
            textAlign: TextAlign.center,
            style: F.s(52, w: FontWeight.w900, family: F.hz, c: p.t(4)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              b.end != null ? (done ? t.brDone : t.brT2) : t.brT,
              textAlign: TextAlign.center,
              style: F.s(18, w: FontWeight.w800, c: p.fg),
            ),
          ),
          if (b.end != null) ...[
            if (!done)
              RepaintBoundary(
                child: AnimatedBuilder(
                  animation: _b,
                  builder: (c, _) {
                    final inhale = still ? true : _b.value < .5;
                    final v = inhale
                        ? Curves.easeInOut.transform(_b.value * 2)
                        : Curves.easeInOut.transform(2 - _b.value * 2);
                    return Column(
                      children: [
                        Center(
                          child: Transform.scale(
                            scale: still ? .82 : .62 + .38 * v,
                            child: Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [p.elWater.withValues(alpha: .42), p.elWater.withValues(alpha: .08)],
                                  stops: const [0, .72],
                                ),
                              ),
                            ),
                          ),
                        ),
                        Text(
                          _mmss(left),
                          textAlign: TextAlign.center,
                          style: F.s(24, w: FontWeight.w800, c: p.fg, feat: F.tab),
                        ),
                        Text(
                          inhale ? t.brIn : t.brOut,
                          textAlign: TextAlign.center,
                          style: F.s(13.5, w: FontWeight.w700, c: p.soft),
                        ),
                      ],
                    );
                  },
                ),
              )
            else
              Text(
                _mmss(left),
                textAlign: TextAlign.center,
                style: F.s(24, w: FontWeight.w800, c: p.fg, feat: F.tab),
              ),
            if (!done) _Note(t.brHow),
          ] else ...[
            _Note(why),
            _Note(t.brWhy),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: GhostBtn(t.brStop, wide: true, fontSize: 13, onTap: () => R.breakEnd(true))),
              if (b.end == null) ...[
                const SizedBox(width: 8),
                Expanded(child: GhostBtn(t.brGo, wide: true, fontSize: 13, onTap: R.breakStart)),
              ],
              const SizedBox(width: 8),
              Expanded(
                child: MainBtn(
                  b.end != null ? t.brCont : t.brSkip,
                  wide: true,
                  radius: 16,
                  fontSize: 13,
                  onTap: () => R.breakEnd(false),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- HSK simulation
/// the first page of a simulation: which HSK level (1-6), or which BCT paper (A / B)
class _MockPick extends StatelessWidget {
  const _MockPick();
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final bct = app.mockPick == 'bct';
    final now = math.min(app.lm.realm() == 0 ? 1 : app.lm.realm(), 6);
    void pick(VoidCallback f) {
      f();
      app.mockPick = '';
      app.runner.reset();
      app.changed();
    }

    Widget big(String top, String sub, VoidCallback onTap, {bool mark = false}) => Press(
      onTap: onTap,
      label: '$top. $sub',
      child: Glass(
        radius: 24,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Row(
          children: [
            Text(
              top,
              style: F.s(24, w: FontWeight.w900, c: th.acc),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(sub, style: F.s(14, c: p.soft, h: 1.35)),
            ),
          ],
        ),
      ),
    );

    Widget lvl(int l) {
      final on = l == now;
      return Expanded(
        child: Press(
          onTap: () {
            // levels the written bank covers sit the real paper (ui/paper.dart)
            if (paperPlan.containsKey(l)) {
              app.setLevel(l);
              app.startPaper(l);
              return;
            }
            pick(() => app.setLevel(l));
          },
          label: 'HSK $l${on ? ', ${t.mkPickNow}' : ''}',
          selected: on,
          child: Tile(
            radius: 22,
            color: on ? th.acc.withValues(alpha: .14) : null,
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'HSK',
                  style: F.s(12.5, w: FontWeight.w800, c: on ? th.acc : p.mute, ls: 1),
                ),
                Text(
                  '$l',
                  style: F.s(34, w: FontWeight.w900, c: on ? th.acc : p.fg, feat: F.tab),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    on ? t.mkPickNow : ' ',
                    maxLines: 1,
                    style: F.s(11.5, w: FontWeight.w700, c: th.acc),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final words = app.lm.bct?.words.length ?? 0;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16,
        MediaQuery.paddingOf(context).top + 10,
        16,
        MediaQuery.paddingOf(context).bottom + 24,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Capsule(title: bct ? t.exBct : t.exHsk),
              const SizedBox(height: 18),
              Text(
                bct ? t.mkPickBct : t.mkPickHsk,
                style: F.s(24, w: FontWeight.w800, c: p.fg, ls: -.3, h: 1.2),
              ),
              if (!bct) ...[const SizedBox(height: 6), Text(t.mkPickHskD, style: F.s(14, c: p.soft, h: 1.4))],
              const SizedBox(height: 18),
              if (!bct) ...[
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [lvl(1), const SizedBox(width: 10), lvl(2), const SizedBox(width: 10), lvl(3)],
                  ),
                ),
                const SizedBox(height: 10),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [lvl(4), const SizedBox(width: 10), lvl(5), const SizedBox(width: 10), lvl(6)],
                  ),
                ),
              ] else ...[
                if ((app.lm.bct?.of('a').length ?? 0) >= 70)
                  big(
                    'A',
                    t.mkPickBctA,
                    // the written BCT paper (ui/paper.dart) where the bank has it, else the older word-built one
                    () => paperPlan.containsKey(101) ? app.startPaper(101) : pick(() {
                      app.mockBook = 'a';
                      app.mockSec = null;
                    }),
                  ),
                if ((app.lm.bct?.of('b').length ?? 0) >= 150) ...[
                  const SizedBox(height: 10),
                  big(
                    'B',
                    t.mkPickBctB,
                    // the written BCT paper (ui/paper.dart) where the bank has it, else the older word-built one
                    () => paperPlan.containsKey(102) ? app.startPaper(102) : pick(() {
                      app.mockBook = 'b';
                      app.mockSec = null;
                    }),
                  ),
                ],
                if (words > 0) ...[
                  const SizedBox(height: 18),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: GhostBtn(
                      t.mkPickWords(app.fmt(words)),
                      fontSize: 13.5,
                      onTap: () => openBctWords(context, 'a'),
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MockPart extends StatelessWidget {
  final Run r;
  final String k;
  const _MockPart(this.r, this.k);
  @override
  Widget build(BuildContext context) {
    final t = app.t;
    final m = r.mock!;
    final i = m.m.parts.indexWhere((x) => x.k == k);
    if (i < 0 || i >= m.m.parts.length) return const SizedBox.shrink();
    final pp = m.m.parts[i];
    return Column(
      children: [
        Expanded(
          child: HeadScroll(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SkySay(
                  '${partHz[k]!.$1}\n${L10.text(t.partN[k])}',
                  over: t.mkPartT(i + 1, m.m.parts.length),
                  sub: L10.text((m.m.book.isNotEmpty ? t.mkBctPartD : t.mkPartD)[k], [pp.n]),
                ),
                QuietLine(t.mkTime((pp.sec / 60).round())),
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(16, 4, 16, MediaQuery.paddingOf(context).bottom + 14),
          child: GoBtn(label: t.mkPartGo, wide: true, onTap: () => app.runner.mockPart(k)),
        ),
      ],
    );
  }
}

class _MockRow extends StatelessWidget {
  final Item it;
  final int no;
  const _MockRow(this.it, this.no);
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final d = it.d;
    final q = it.q!;
    final ok = it.ok == true;
    final hz = F.s(15, w: FontWeight.w900, family: F.hz, c: p.fg);
    final shown = q == 'lj' ? ((it.words != null && it.words!.isNotEmpty) ? it.words!.first : d) : d;
    Widget ask = switch (q) {
      'l' => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Spk(d.h, size: 26),
          Text(t.tListen, style: F.s(12, c: p.soft)),
        ],
      ),
      'ls' || 'lt' => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Spk(d.z, size: 26),
          Flexible(child: ExampleText(d, size: 14)),
        ],
      ),
      'lj' => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Spk(d.z, size: 26),
          Flexible(child: ExampleText(d, size: 14, fill: shown.h)),
        ],
      ),
      'm' => Text(d.h, style: hz),
      'c' => ExampleText(d, size: 14, gap: true),
      'wh' => ExampleText(d, size: 14, fill: '（${d.p}）'),
      't' || 'wo' => ExampleText(d, size: 14),
      _ => Text(app.m1(d), style: F.s(13.5, c: p.fg)),
    };
    final right = switch (q) {
      'm' => app.m1(d),
      't' || 'lt' => app.tr(d),
      'p' => d.p,
      'lj' => shown == d ? t.jdSame : '${t.jdDiff} (${d.h} ≠ ${shown.h})',
      'wo' => d.z.trim().replaceAll(_endPunctRe, ''),
      _ => d.h,
    };
    String mine;
    if (q == 'p' || q == 'wo') {
      mine = (it.typedText ?? '').isNotEmpty
          ? it.typedText!
          : (it.pick == -3 && it.typedText == '' ? t.mkIdk : t.mkNone);
    } else if (q == 'lj') {
      mine = (it.pick ?? -1) < 0 ? t.mkNone : (it.pick == 0 ? t.jdSame : t.jdDiff);
    } else {
      final pick = it.pick ?? -1;
      final o = it.words != null && pick >= 0 && pick < it.words!.length ? it.words![pick] : null;
      mine = o == null
          ? (it.pick == -1 ? t.mkIdk : t.mkNone)
          : (q == 'm' ? app.m1(o) : (q == 't' || q == 'lt' ? app.tr(o) : o.h));
      if (it.tones != null && pick >= 0 && pick < it.tones!.length) mine = pyOpt(it.tones![pick]);
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 26,
            child: Text(
              '$no',
              style: F.s(12, w: FontWeight.w700, c: ok ? p.good : p.bad),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  children: [
                    Text(tName(q), style: F.s(11.5, c: p.soft)),
                    ask,
                  ],
                ),
                if (ok)
                  Text(
                    '✓ $right',
                    style: F.s(13, w: FontWeight.w700, c: Pal.mix(p.good, .8, p.fg)),
                  )
                else ...[
                  Text('${t.mkYour}: $mine', style: F.s(13, c: Pal.mix(p.bad, .8, p.fg))),
                  Text(
                    '${t.mkAns}: $right',
                    style: F.s(13, w: FontWeight.w700, c: Pal.mix(p.good, .8, p.fg)),
                  ),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 6,
                    children: [
                      Hz(d, size: 16, weight: FontWeight.w900, family: F.hz),
                      Py(d, size: 12.5),
                      Text('· ${app.m1(d)}', style: F.s(12.5, c: p.soft)),
                      Spk(d.h, size: 26),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// keyboard: Android's hardware keys 1–4 pick an option (keys.js)
KeyEventResult runKey(KeyEvent e) {
  if (e is! KeyDownEvent) return KeyEventResult.ignored;
  final R = app.runner;
  final r = R.run;
  final it = r?.cur;
  if (r == null || it == null || r.brk != null) return KeyEventResult.ignored;
  if (r.mock != null && (!r.mock!.started || !r.mock!.shown.contains(it.part))) {
    return KeyEventResult.ignored;
  }
  final k = e.logicalKey;
  final n = k == LogicalKeyboardKey.digit1
      ? 0
      : k == LogicalKeyboardKey.digit2
      ? 1
      : k == LogicalKeyboardKey.digit3
      ? 2
      : k == LogicalKeyboardKey.digit4
      ? 3
      : -1;
  final optCount = it.q == 'lj' ? 2 : (it.words?.length ?? it.tones?.length ?? 0);
  if (n >= 0 && it.k == 'q' && !it.done && !const {'p', 'wo', 'u', 'wh'}.contains(it.q) && n < optCount) {
    R.qAnswer(it, n);
    return KeyEventResult.handled;
  }
  return KeyEventResult.ignored;
}
