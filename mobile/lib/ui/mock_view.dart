part of 'run_view.dart';

/// A simulation's opening and result (Josh, 23 Dec 2026, mocks r04 and v1): how long, which part, start; then the score,
/// Laoshi's advice and only what is worth doing again.
class _MockIntro extends StatelessWidget {
  final Run r;
  final String title;
  const _MockIntro(this.r, {required this.title});
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final d = app.dna;
    final m = r.mock!.m;
    final bct = m.book.isNotEmpty;
    final paper = bct ? LM.bctPaper[m.L]! : paperShape(math.min(m.L, 6));
    final n = m.parts.fold<int>(0, (a, x) => a + x.n);
    final max = m.parts.length * 100;

    /// questions of a section on this length of paper
    int count(int i) => m.short ? math.max(3, (paper.n[i] / 3).round()) : paper.n[i];

    Widget row(String? k, String name, String sub, {required bool off}) {
      final on = app.mockSec == k;
      final c = Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: F.s(17, w: FontWeight.w700, c: p.fg)),
                Text(sub, style: F.s(14, c: p.soft)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          off
              ? Text(d.install, style: F.s(16, w: FontWeight.w700, c: th.acc))
              : Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: on ? p.pick : null,
                    border: on ? null : Border.all(color: p.soft.withValues(alpha: .7), width: 1.6),
                  ),
                  child: on ? Center(child: Icon2(I.check, size: 15, color: p.onPick, width: 3)) : null,
                ),
        ],
      );
      return Press(
        onTap: () => off ? openTtsGuide(context) : app.runner.mockSection(k),
        scale: .985,
        selected: on && !off,
        label: '$name, $sub${off ? ', ${d.install}' : ''}',
        child: Padding(padding: const EdgeInsets.fromLTRB(20, 14, 18, 14), child: c),
      );
    }

    return CalmPage(
      title: title,
      bottom: BottomAct(
        label: t.mkStart,
        onTap: app.runner.mockStart,
        link: m.short ? d.toFull : d.toShort,
        onLink: () => app.runner.mockLength(!m.short),
      ),
      children: [
        SkySay('${d.qs(n)}\n${d.about((m.sec / 60).round())}', sub: m.short ? d.shortOne : d.fullOne),
        if (bct)
          CalmList([
            row(null, t.mkBctSecAll, d.outOf(max), off: false),
            for (final (i, k) in LM.mockSections.indexed)
              if (paper.n[i] > 0 && !(k == 'listen' && m.skipped)) row(k, L10.text(t.partN[k]), d.qs(count(i)), off: false),
            if (m.skipped) row('listen', L10.text(t.partN['listen']), app.dna.voiceOff, off: true),
          ])
        else
          CalmList([
            for (final x in m.parts) CalmRow(title: L10.text(t.partN[x.k]), end: t.mkRows(x.n, (x.sec / 60).round())),
          ]),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Text(d.ourOwn, style: F.s(16, c: p.soft, h: 1.45)),
        ),
      ],
    );
  }
}

class _MockResult extends StatefulWidget {
  final Run r;
  final String title;
  const _MockResult(this.r, {required this.title});
  @override
  State<_MockResult> createState() => _MockResultState();
}

class _MockResultState extends State<_MockResult> {
  String? _sec;
  bool _all = false, _set = false;

  /// at most three things: the weakest section, the kinds behind the misses, the pace
  ({String head, List<Advice> items}) _advice(MockRun m) {
    final d = app.dna, t = app.t;
    final r = m.r!;
    final bct = m.m.book.isNotEmpty;
    final L = m.m.L;
    String nm(String k) => L10.text(t.partN[k]);
    final parts = [...r.parts]..sort((a, b) => a.score - b.score);
    final weak = parts.first;
    final pct = r.total / r.max;
    final head = weak.score == 100
        ? d.headAll
        : m.redo || bct && r.pass
        ? d.headOpen(nm(weak.k))
        : r.pass
        ? d.headPass(nm(weak.k))
        : pct >= .45
        ? d.headNear(nm(weak.k))
        : d.headLow;
    final its = m.m.items;
    void train(String q) => trainKind(L, app.runner.practiceQ(q));
    final out = <Advice>[
      if (weak.score < 85)
        (
          han: const {'listen': '听', 'read': '读', 'write': '写'}[weak.k] ?? '练',
          title: d.train(nm(weak.k)),
          sub: d.weakest(weak.right, weak.n),
          onTap: () => train(weak.k == 'listen' ? 'l' : weak.k == 'read' ? 't' : 'f'),
        ),
    ];
    for (final (q, a) in <(Set<String>, Advice)>[
      (
        {'wo'},
        (
          han: '语',
          title: d.orderT,
          sub: d.orderD,
          onTap: bct
              ? () => train('c')
              : () {
                  app.gramLevel = L;
                  app.go('grammar');
                },
        ),
      ),
      ({'c'}, (han: '填', title: d.gapT, sub: d.gapD, onTap: () => train('c'))),
      ({'t', 'lt'}, (han: '义', title: d.readT, sub: d.readD, onTap: () => train('t'))),
      ({'wh'}, (han: '字', title: d.hanT, sub: d.hanD, onTap: () => train('f'))),
    ]) {
      final all = its.where((it) => q.contains(it.q)).length;
      if (out.length < 3 && all >= 3 && its.where((it) => q.contains(it.q) && it.ok != true).length / all >= .34) out.add(a);
    }
    if (out.length < 3 && widget.r.timeUp) {
      out.add((han: '时', title: d.tempoT, sub: d.tempoD, onTap: null));
    } else if (out.length < 3 && pct < .7 && m.used < m.m.sec * .35) {
      out.add((han: '慢', title: d.slowT, sub: d.slowD, onTap: null));
    }
    if (out.isEmpty) out.add((han: '日', title: d.dailyT, sub: d.dailyD, onTap: () => app.go('home')));
    return (head: head, items: out);
  }

  @override
  Widget build(BuildContext context) {
    final R = app.runner;
    final r = widget.r;
    R.mockFinish();
    final p = Th.pal(context);
    final t = app.t, d = app.dna;
    final m = r.mock!;
    final res = m.r!;
    final bct = m.m.book.isNotEmpty;
    List<Item> of(String k) => m.m.items.where((it) => it.part == k).toList();
    List<Item> bad(String k) => of(k).where((it) => it.ok != true).toList();
    final wrong = m.m.items.where((it) => it.ok != true).toList();
    String? sec = _sec;
    if (!_set) {
      final by = [...res.parts]..sort((a, b) => bad(b.k).length - bad(a.k).length);
      sec = by.isEmpty ? null : by.first.k;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_set) setState(() { _set = true; _sec = sec; });
      });
    }
    final adv = _advice(m);
    final right = res.parts.fold<int>(0, (a, x) => a + x.right), n = res.parts.fold<int>(0, (a, x) => a + x.n);
    void again() {
      R.reset();
      app.changed();
    }

    return CalmPage(
      title: widget.title,
      bottom: wrong.isNotEmpty
          ? BottomAct(
              label: d.redo(wrong.length),
              onTap: () => bct ? R.mockRedo(m) : R.mockPractice(wrong),
              link: m.redo ? t.tourDone : d.again,
              onLink: m.redo ? () => backFrom(context) : again,
            )
          : BottomAct(label: d.again, onTap: again, link: t.tourDone, onLink: () => backFrom(context)),
      children: [
        if (m.redo)
          ScoreHero(value: right, max: n, verdict: d.outOf(n), sub: d.redoRound)
        else
          ScoreHero(
            value: res.total,
            max: res.max,
            cut: res.need,
            cutLabel: bct ? d.targetAt(res.need) : d.passAt(res.need),
            good: res.pass,
            verdict: bct ? (res.pass ? d.overTarget : d.underTarget) : (res.pass ? d.passed : d.notYet),
            sub: d.outOf(res.max),
          ),
        PartRow([for (final x in res.parts) (L10.text(t.partN[x.k]), '${x.right}', '${x.n}')]),
        LaoshiAdvice(head: adv.head, items: adv.items),
        if (wrong.isNotEmpty && !_all) ...[
          CalmH(d.toRedo(wrong.length)),
          CalmList([
            for (final x in res.parts)
              if (bad(x.k) case final list when list.isNotEmpty) ...[
                CalmRow(
                  title: L10.text(t.partN[x.k]),
                  end: '${list.length}',
                  open: _sec == x.k,
                  onTap: () => setState(() => _sec = _sec == x.k ? null : x.k),
                ),
                if (_sec == x.k)
                  for (final it in list) _WrongRow(it, m.m.items.indexOf(it) + 1),
              ],
          ]),
        ],
        if (_all) ...[
          CalmH(t.mkRevT),
          CalmList([
            for (final it in m.m.items)
              Padding(padding: const EdgeInsets.fromLTRB(20, 12, 16, 2), child: _MockRow(it, m.m.items.indexOf(it) + 1)),
          ]),
        ],
        QuietLink(_all ? d.seeWrong : d.seeAll, onTap: () => setState(() => _all = !_all)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Text(bct ? t.mkBctNote : t.mkNote, style: F.s(14, c: p.soft, h: 1.4)),
        ),
      ],
    );
  }
}

/// a question answered wrong: the sentence with the right word in it, what was chosen struck through
class _WrongRow extends StatelessWidget {
  final Item it;
  final int no;
  const _WrongRow(this.it, this.no);
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final t = app.t;
    final d = it.d;
    final q = it.q!;
    final green = Pal.mix(p.good, .86, p.fg);
    final hz = F.s(18, family: F.hz, w: FontWeight.w600, c: p.fg, h: 1.45);
    const zh = Locale('zh', 'CN');
    final o = it.words != null && (it.pick ?? -1) >= 0 && it.pick! < it.words!.length ? it.words![it.pick!] : null;
    final said = q == 'lj' ? ((it.words != null && it.words!.isNotEmpty) ? it.words!.first : d) : d;
    final sentence = const {'c', 'ls', 'wh', 'lj', 't', 'lt', 'wo'}.contains(q);
    final inWord = const {'c', 'ls', 'wh'}.contains(q) && d.z.contains(d.h);
    final (String? mine, bool mineZh) = switch (q) {
      'p' || 'wo' => ((it.typedText ?? '').isEmpty ? null : it.typedText, true),
      'lj' => ((it.pick ?? -1) < 0 ? null : (it.pick == 0 ? t.jdSame : t.jdDiff), false),
      'm' => (o == null ? null : app.m1(o), false),
      't' || 'lt' => (o == null ? null : app.tr(o), false),
      's' => (it.tones != null && (it.pick ?? -1) >= 0 && it.pick! < it.tones!.length ? pyOpt(it.tones![it.pick!]) : null, false),
      _ => (o?.h, true),
    };
    final (String? right, bool rightZh) = inWord
        ? (null, true)
        : switch (q) {
            'm' => (app.m1(d), false),
            't' || 'lt' => (app.tr(d), false),
            'p' || 's' => (d.p, false),
            'lj' => (said == d ? t.jdSame : '${t.jdDiff} (${d.h} ≠ ${said.h})', false),
            'wo' => (null, true),
            _ => (d.h, true),
          };
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 13, 16, 13),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 32,
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('$no', style: F.s(16, c: p.soft, feat: F.tab)),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (inWord)
                    Text.rich(
                      TextSpan(
                        style: hz,
                        children: [
                          TextSpan(text: d.z.substring(0, d.z.indexOf(d.h))),
                          TextSpan(text: d.h, style: TextStyle(color: green, fontWeight: FontWeight.w700)),
                          TextSpan(text: d.z.substring(d.z.indexOf(d.h) + d.h.length)),
                        ],
                      ),
                      locale: zh,
                    )
                  else
                    Text(sentence ? d.z : (q == 'f' || q == 'l' ? app.m1(d) : d.h), locale: zh, style: sentence || q != 'f' ? hz : F.s(17, w: FontWeight.w600, c: p.fg)),
                  const SizedBox(height: 4),
                  Text(
                    mine ?? t.mkNone,
                    locale: mineZh ? zh : null,
                    style: F
                        .s(16, family: mine != null && mineZh ? F.hz : F.ui, c: p.soft, h: 1.4)
                        .copyWith(decoration: mine == null ? null : TextDecoration.lineThrough, decorationColor: p.soft),
                  ),
                  if (right != null)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 5, right: 8),
                          child: Icon2(I.check, size: 15, color: green, width: 2.8),
                        ),
                        Expanded(
                          child: Text(right, locale: rightZh ? zh : null, style: F.s(16, family: rightZh ? F.hz : F.ui, w: FontWeight.w700, c: green, h: 1.45)),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            Spk(sentence ? d.z : d.h, size: 32),
          ],
        ),
      ),
    );
  }
}
