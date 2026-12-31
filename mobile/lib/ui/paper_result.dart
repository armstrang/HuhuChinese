part of 'paper.dart';

/// The result of a written paper (Josh, 23 Dec 2026, mock v1): the score with its line, the parts, Laoshi's advice, then
/// only what is worth doing again; every question with its script is one tap away.

/// opens ten questions of one kind: the quiz with the level's words, or the BCT home's own quiz
void trainKind(int L, String q) {
  if (paperBct(L)) {
    app.setStudy('bct');
    app.setBctBook(L == 102 ? 'b' : 'a');
    app.bctPendingWeak = q;
    app.go('home');
    return;
  }
  app.setStudy('hsk');
  final lm = app.lm;
  final met = app.by(L).where((d) => lm.has(d.id)).toList();
  final kind = q == 'l' && !lm.ttsReady() ? 'm' : q;
  final items = lm.quizRound(met.length >= 10 ? met : app.by(L).toList(), 10, kind);
  if (items.isEmpty) return;
  app.mockMode = false;
  app.runner.pending = Pending('quiz', items);
  app.go('quiz');
}

/// what a section practises when it is the weakest one
String _secQ(String sec, int L) => switch (sec) {
  'listen' => 'l',
  'read' => 't',
  _ => 'f',
};

const _secHan = {'listen': '听', 'read': '读', 'write': '写'};

/// at most three things, the most telling first: the weakest section, the kind of question behind the misses, the pace
({String head, List<Advice> items}) paperAdvice(PaperRun r, PaperScore s) {
  final d = app.dna;
  final t = app.t;
  String nm(String k) => L10.text(t.partN[k]);
  if (s.parts.isEmpty) return (head: app.dna.headAll, items: const []);
  final parts = [...s.parts]..sort((a, b) => a.score - b.score);
  final weak = parts.first;
  final pct = s.max > 0 ? s.total / s.max : 0.0;
  final bct = paperBct(r.L);
  final head = weak.score == 100
      ? d.headAll
      : bct || r.redo
      ? d.headOpen(nm(weak.k))
      : pct >= .85
      ? d.headTop
      : s.pass
      ? d.headPass(nm(weak.k))
      : pct >= .45
      ? d.headNear(nm(weak.k))
      : d.headLow;
  final out = <Advice>[];
  if (!bct && !r.redo && pct >= .85 && r.L < 6 && app.levelOpen(r.L + 1)) {
    out.add((han: '升', title: d.nextExam('HSK ${r.L + 1}'), sub: d.nextExamD, onTap: () => app.startPaper(r.L + 1, short: r.short)));
  }
  if (weak.score < 85) {
    out.add((
      han: _secHan[weak.k] ?? '练',
      title: d.train(nm(weak.k)),
      sub: d.weakest(weak.right, weak.n),
      onTap: () => trainKind(r.L, _secQ(weak.k, r.L)),
    ));
  }
  // the kind of question missed most often, when it is not simply the weakest section again
  final kinds = <String, (int, int)>{};
  for (final sec in r.secs) {
    for (final pg in sec.pages) {
      final k = switch (pg.u.k) {
        'ord' || 'po' || 'mk' => 'order',
        'gap' || 'gapw' || 'cz' || 'ins' || 'form' => 'gap',
        'rq' || 'mt' => 'text',
        'py' => 'han',
        'picr' || 'pair' => 'word',
        'es' || 'el' => null,
        _ => 'ear',
      };
      if (k == null) continue;
      for (final i in pg.qi) {
        final o = kinds[k] ?? (0, 0);
        kinds[k] = (o.$1 + (paperRight(r, pg, i) == true ? 1 : 0), o.$2 + 1);
      }
    }
  }
  final low = [
    for (final e in kinds.entries)
      if (e.value.$2 >= 3 && e.value.$1 / e.value.$2 < .67) e.key,
  ]..sort((a, b) => (kinds[a]!.$1 / kinds[a]!.$2).compareTo(kinds[b]!.$1 / kinds[b]!.$2));
  for (final k in low) {
    if (out.length >= 3) break;
    if (k == 'ear' && weak.k == 'listen' || k == 'han' && weak.k == 'write' || k == 'text' && weak.k == 'read') continue;
    out.add(switch (k) {
      'order' => (
        han: '语',
        title: d.orderT,
        sub: d.orderD,
        onTap: bct
            ? () => trainKind(r.L, 'c')
            : () {
                app.setStudy('hsk');
                app.gramLevel = r.L;
                app.go('grammar');
              },
      ),
      'gap' => (han: '填', title: d.gapT, sub: d.gapD, onTap: () => trainKind(r.L, 'c')),
      'text' => (han: '义', title: d.readT, sub: d.readD, onTap: () => trainKind(r.L, 't')),
      'han' => (han: '字', title: d.hanT, sub: d.hanD, onTap: () => trainKind(r.L, 'f')),
      'word' => (han: '词', title: d.wordT, sub: d.wordD, onTap: () => trainKind(r.L, 'm')),
      _ => (han: '听', title: d.earT, sub: d.earD, onTap: () => trainKind(r.L, 'l')),
    });
  }
  final time = r.secs.fold<int>(0, (a, x) => a + x.sec);
  if (out.length < 3 && pct < .7 && r.used < time * .35) out.add((han: '慢', title: d.slowT, sub: d.slowD, onTap: null));
  if (out.isEmpty) out.add((han: '日', title: d.dailyT, sub: d.dailyD, onTap: () => app.go('home')));
  return (head: head, items: out);
}

class _PaperResult extends StatefulWidget {
  final PaperRun run;
  final String title;
  final VoidCallback onAgain, onRedo;
  const _PaperResult({required this.run, required this.title, required this.onAgain, required this.onRedo});
  @override
  State<_PaperResult> createState() => _PaperResultState();
}

class _PaperResultState extends State<_PaperResult> {
  final _open = <String>{}; // pages open in the full list
  final _more = <String>{}; // wrong questions with their script open
  String? _sec;
  bool _all = false;

  PaperRun get r => widget.run;

  String _tr(Map<String, String> m) => m[app.lang] ?? m['en'] ?? m['id'] ?? '';

  List<(PPage, int)> _wrong(PSec s) => [
    for (final pg in s.pages)
      for (final i in pg.qi)
        if (paperRight(r, pg, i) != true) (pg, i),
  ];

  @override
  void initState() {
    super.initState();
    // the section with the most to redo stands open
    var most = 0;
    for (final s in r.secs) {
      final n = _wrong(s).length;
      if (n > most) {
        most = n;
        _sec = s.k;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final t = app.t;
    final d = app.dna;
    final s = paperScore(r);
    final bct = paperBct(r.L);
    final cut = (s.max * .6).round();
    final n = r.total, right = s.parts.fold<int>(0, (a, x) => a + x.right);
    final wrongN = n - right;
    final adv = paperAdvice(r, s);
    final hasMk = r.secs.any((x) => x.pages.any((g) => g.u.k == 'mk'));
    final hasEs = r.secs.any((x) => x.pages.any((g) => paperEssay(g.u.k)));
    return CalmPage(
      title: widget.title,
      onBack: _close,
      bottom: wrongN > 0
          ? BottomAct(label: d.redo(wrongN), onTap: widget.onRedo, link: r.redo ? t.tourDone : d.again, onLink: r.redo ? _close : widget.onAgain)
          : BottomAct(label: d.again, onTap: widget.onAgain, link: t.tourDone, onLink: _close),
      children: [
        if (r.redo)
          ScoreHero(value: right, max: n, verdict: d.outOf(n), sub: d.redoRound)
        else if (bct)
          ScoreHero(value: s.total, max: s.max, verdict: d.outOf(s.max), sub: d.mins(math.max(1, (r.used / 60).round())))
        else
          ScoreHero(
            value: s.total,
            max: s.max,
            cut: cut,
            cutLabel: d.passAt(cut),
            good: s.pass,
            verdict: s.pass ? d.passed : d.notYet,
            sub: s.pass ? d.over(s.total - cut) : d.short(cut - s.total),
          ),
        PartRow([for (final x in s.parts) (L10.text(t.partN[x.k]), '${x.right}', '${x.n}')]),
        LaoshiAdvice(head: adv.head, items: adv.items),
        if (wrongN > 0 && !_all) ...[
          CalmH(d.toRedo(wrongN)),
          CalmList([
            for (final sec in r.secs)
              if (_wrong(sec) case final bad when bad.isNotEmpty) ...[
                CalmRow(
                  title: L10.text(t.partN[sec.k]),
                  end: '${bad.length}',
                  open: _sec == sec.k,
                  onTap: () => setState(() => _sec = _sec == sec.k ? null : sec.k),
                ),
                if (_sec == sec.k)
                  for (final (pg, i) in bad) _wrongRow(context, pg, i),
              ],
          ]),
        ],
        if (_all) ...[
          CalmH(t.mkRevT),
          for (final sec in r.secs)
            for (final pg in sec.pages) _pageReview(context, pg),
        ],
        QuietLink(_all ? d.seeWrong : d.seeAll, onTap: () => setState(() => _all = !_all)),
        for (final x in [
          if (r.done() == 0 && !r.redo) app.pap.blank,
          if (!r.redo && !r.secs.any((x) => x.k == 'listen')) app.pap.noEar,
          if (hasMk) t.ppGuide,
          if (hasEs) bct ? t.ppBctEsGuide : t.ppEsGuide,
          if (bct && !r.redo) t.ppBctNoPass,
        ])
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 0, 6, 8),
            child: Text(x, style: F.s(14, c: p.soft, h: 1.4)),
          ),
      ],
    );
  }

  void _close() => app.go(app.backTarget());

  /// the choice behind a letter: its hanzi, or its picture
  ({String text, String img}) _opt(PPage pg, int qi, String a) {
    final u = pg.u;
    for (final o in u.img) {
      if (o.a == a && u.k != 'mk') return (text: '', img: o.z);
    }
    if (u.k == 'mt') return (text: a, img: '');
    for (final o in [...u.opt, if (u.qs.isNotEmpty) ...u.qs[qi].opt]) {
      if (o.a == a) return (text: o.z, img: '');
    }
    return (text: a, img: '');
  }

  /// what an essay's guide mark stands on
  Widget _essayLine(PUnit u, String got) {
    final m = paperEssayMark(u, got);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(app.pap.essay((m.mark * 100).round(), m.used, m.of, m.han, m.min, m.sents), style: F.s(14, w: FontWeight.w600, c: Th.pal(context).fg, h: 1.35)),
    );
  }

  static final _gapRe = RegExp(r'（\s*）|\{\}');

  Widget _wrongRow(BuildContext context, PPage pg, int qi) {
    final p = Th.pal(context);
    final t = app.t;
    final u = pg.u;
    final key = pg.key(qi);
    final q = u.qs.isEmpty ? null : u.qs[qi];
    final got = (r.ans[key] ?? '').trim();
    final essay = u.k == 'mk' || paperEssay(u.k);
    // a picture and a word, √ or ×: said in words, with the picture beside it (Josh, 23 Dec 2026, mock s3)
    final tf = u.k == 'tf';
    ({String text, String img}) opt(String a) =>
        tf ? (text: a == '√' ? app.dna.fits : app.dna.fitsNot, img: '') : _opt(pg, qi, a);
    final right = opt(paperAnswer(pg, qi));
    final mine = got.isEmpty ? null : opt(got);
    final green = Pal.mix(p.good, .86, p.fg);
    final hz = F.s(18, family: F.hz, w: FontWeight.w600, c: p.fg, h: 1.45);
    // what was asked, as short as it can be said
    final asked = q != null && q.ask.isNotEmpty
        ? q.ask
        : u.ask.isNotEmpty
        ? u.ask
        : u.word.isNotEmpty
        ? u.word
        : q != null && u.k != 'ord' && !(u.k == 'pic')
        ? q.z
        : u.say.isNotEmpty
        ? u.say.last.z
        : q?.z.replaceAll('/', '\n') ?? '';
    // a dialogue: one line a speaker
    final ask = asked.replaceAll(RegExp(r'\s*/\s*(?=[男女问][：:])'), '\n');
    final gap = q != null && right.img.isEmpty && _gapRe.hasMatch(ask);
    final open = _more.contains(key);
    final script = <String>[
      for (final l in u.say) '${l.w.isEmpty ? '' : '${l.w}：'}${l.z}',
      ...u.head,
      if (u.text.isNotEmpty) u.text.replaceAll('__', '').replaceAll('|', '　').replaceAll('/', '\n'),
      if (u.k == 'mt' || u.k == 'po')
        for (final o in u.opt) '${o.a}  ${o.z}',
    ];
    final tr = [_tr(u.tr), if (q != null) _tr(q.tr)].where((x) => x.isNotEmpty).toSet().join('\n');
    Widget pic(String name, {bool off = false}) => Opacity(
      opacity: off ? .45 : 1,
      child: SizedBox(width: 56, height: 56, child: SceneImg(name, radius: 10)),
    );
    return Press(
      onTap: () => setState(() => open ? _more.remove(key) : _more.add(key)),
      scale: .99, wash: true,
      selected: open,
      label: [
        '${pg.first + pg.qi.indexOf(qi)}',
        ask,
        '${t.mkYour}: ${mine == null ? t.mkNone : (mine.img.isNotEmpty ? app.pap.scene(mine.img) : mine.text)}',
        if (!essay) '${t.mkAns}: ${right.img.isNotEmpty ? app.pap.scene(right.img) : right.text}',
      ].join('. '),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 13, 16, 13),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 32,
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('${pg.first + pg.qi.indexOf(qi)}', style: F.s(16, c: p.soft, feat: F.tab)),
              ),
            ),
            if (tf && q != null && q.img.isNotEmpty) ...[pic(q.img), const SizedBox(width: 14)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (gap)
                    Text.rich(
                      TextSpan(
                        style: hz,
                        children: [
                          TextSpan(text: ask.substring(0, _gapRe.firstMatch(ask)!.start)),
                          TextSpan(text: right.text, style: TextStyle(color: green, fontWeight: FontWeight.w700)),
                          TextSpan(text: ask.substring(_gapRe.firstMatch(ask)!.end)),
                        ],
                      ),
                      locale: const Locale('zh', 'CN'),
                    )
                  else if (ask.isNotEmpty)
                    Text(ask, locale: const Locale('zh', 'CN'), style: hz),
                  if (tf && q != null && _tr(q.tr).isNotEmpty) Text(_tr(q.tr), style: F.s(14, c: p.soft, h: 1.35)),
                  const SizedBox(height: 4),
                  if (tf)
                    Wrap(
                      spacing: 12,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon2(I.check, size: 15, color: green, width: 2.8),
                            const SizedBox(width: 7),
                            Flexible(child: Text(right.text, style: F.s(16, w: FontWeight.w700, c: green, h: 1.4))),
                          ],
                        ),
                        Text(
                          mine == null ? t.mkNone : mine.text,
                          style: F
                              .s(16, c: p.soft, h: 1.4)
                              .copyWith(decoration: mine == null ? null : TextDecoration.lineThrough, decorationColor: p.soft),
                        ),
                      ],
                    )
                  else if (essay) ...[
                    if (paperEssay(u.k) && mine != null) _essayLine(u, got),
                    Text(mine == null ? t.mkNone : got, style: F.s(16, family: mine == null ? F.ui : F.hz, c: p.soft, h: 1.4)),
                    for (final x in u.ex.take(1))
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text('${t.ppModel}: $x', maxLines: open ? null : 3, overflow: open ? null : TextOverflow.ellipsis, style: F.s(16, family: F.hz, c: green, h: 1.45)),
                      ),
                  ] else if (right.img.isNotEmpty)
                    Row(
                      children: [
                        if (mine != null && mine.img.isNotEmpty) ...[pic(mine.img, off: true), const SizedBox(width: 18)],
                        Icon2(I.check, size: 16, color: green, width: 2.8),
                        const SizedBox(width: 8),
                        pic(right.img),
                      ],
                    )
                  else ...[
                    Text(
                      mine == null ? t.mkNone : mine.text,
                      locale: mine == null ? null : const Locale('zh', 'CN'),
                      style: F
                          .s(16, family: mine == null ? F.ui : F.hz, c: p.soft, h: 1.4)
                          .copyWith(decoration: mine == null ? null : TextDecoration.lineThrough, decorationColor: p.soft),
                    ),
                    if (!gap)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 5, right: 8),
                            child: Icon2(I.check, size: 15, color: green, width: 2.8),
                          ),
                          Expanded(
                            child: Text(right.text, locale: const Locale('zh', 'CN'), style: F.s(16, family: F.hz, w: FontWeight.w700, c: green, h: 1.45)),
                          ),
                        ],
                      ),
                  ],
                  if (open) ...[
                    if (script.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(u.say.isEmpty ? t.ppText : t.ppHeard, style: F.s(14, w: FontWeight.w700, c: p.soft)),
                      for (final l in script) Text(l, locale: const Locale('zh', 'CN'), style: F.s(16, family: F.hz, c: p.fg, h: 1.5)),
                    ],
                    if (tr.isNotEmpty && !tf)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(tr, style: F.s(14, c: p.soft, h: 1.4)),
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// a page as it was: what was heard or read, and each question with both answers
  Widget _pageReview(BuildContext context, PPage pg) {
    final p = Th.pal(context);
    final t = app.t;
    final u = pg.u;
    final open = _open.contains(u.id);
    final script = <String>[
      for (final l in u.say) '${l.w.isEmpty ? '' : '${l.w}：'}${l.z}',
      ...u.head,
      if (u.text.isNotEmpty) u.text.replaceAll('__', '').replaceAll('|', '　').replaceAll('/', '\n'),
      if (u.k == 'mt' || u.k == 'po')
        for (final o in u.opt) '${o.a}  ${o.z}',
    ];
    final model = u.k == 'mk' || paperEssay(u.k);
    final allRight = [for (final i in pg.qi) paperRight(r, pg, i)].every((x) => x == true);
    String optText(PPage pg, int qi, String a) {
      if (u.k == 'tf') return a == '√' ? app.dna.fits : app.dna.fitsNot;
      if (u.img.isNotEmpty) return '$a  ${app.pap.scene(_opt(pg, qi, a).img)}';
      final o = _opt(pg, qi, a);
      return o.text == a ? a : '$a  ${o.text}';
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Paper(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Press(
              onTap: () => setState(() => open ? _open.remove(u.id) : _open.add(u.id)),
              label: '${pg.first}, ${pg.part.zh}, ${allRight ? app.dna.passed : t.mkWrongN(pg.n - pg.qi.where((i) => paperRight(r, pg, i) == true).length)}',
              selected: open,
              child: SizedBox(
                height: 48,
                child: Row(
                  children: [
                    Text(
                      '${pg.first}${pg.n > 1 ? '–${pg.first + pg.n - 1}' : ''}',
                      style: F.s(16, w: FontWeight.w800, c: p.fg, feat: F.tab),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(pg.part.zh, maxLines: 1, overflow: TextOverflow.ellipsis, style: F.s(16, family: F.hz, c: p.soft)),
                    ),
                    Icon2(allRight ? I.check : I.close, size: 16, color: allRight ? p.good : p.bad, width: 2.4),
                    const SizedBox(width: 10),
                    AnimatedRotation(
                      turns: open ? .25 : 0,
                      duration: motion(context, MD.fast),
                      child: Icon2(I.chevRight, size: 16, color: p.soft, width: 2),
                    ),
                  ],
                ),
              ),
            ),
            if (open) ...[
              if (script.isNotEmpty) ...[
                Text(u.say.isEmpty ? t.ppText : t.ppHeard, style: F.s(14, w: FontWeight.w700, c: p.soft)),
                const SizedBox(height: 4),
                for (final l in script) Text(l, style: F.s(16, family: F.hz, c: p.fg, h: 1.5)),
                if (_tr(u.tr).isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(_tr(u.tr), style: F.s(14, c: p.soft, h: 1.4)),
                  ),
                const SizedBox(height: 10),
              ],
              for (final qi in pg.qi)
                () {
                  final ok = paperRight(r, pg, qi) == true;
                  final got = r.ans[pg.key(qi)];
                  final q = u.qs.isEmpty ? null : u.qs[qi];
                  final lines = <String>[
                    if (q != null && q.z.isNotEmpty) q.z.replaceAll('{}', '（${q.py}）').replaceAll('/', '　'),
                    if (q != null && q.ask.isNotEmpty) q.ask,
                    if (u.ask.isNotEmpty) u.ask,
                  ];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 32,
                          child: Text('${pg.first + pg.qi.indexOf(qi)}', style: F.s(16, w: FontWeight.w800, c: ok ? p.good : p.bad, feat: F.tab)),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (final l in lines) Text(l, style: F.s(16, family: F.hz, c: p.fg, h: 1.45)),
                              if (q != null && _tr(q.tr).isNotEmpty) Text(_tr(q.tr), style: F.s(14, c: p.soft, h: 1.35)),
                              const SizedBox(height: 3),
                              if (paperEssay(u.k) && got != null && got.isNotEmpty) _essayLine(u, got),
                              Text(
                                '${t.mkYour}: ${got == null || got.isEmpty ? t.mkNone : optText(pg, qi, got)}',
                                style: F.s(14, w: FontWeight.w600, c: ok ? p.good : p.bad),
                              ),
                              if (!ok || model)
                                Text(
                                  '${model ? t.ppModel : t.mkAns}: ${model ? u.ex.join('　') : optText(pg, qi, paperAnswer(pg, qi))}',
                                  style: F.s(14, w: FontWeight.w600, c: p.fg),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }(),
            ],
          ],
        ),
      ),
    );
  }
}
