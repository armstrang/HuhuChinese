part of 'hskk.dart';

/// every answer: what it was about, its score; open, the question with its meaning, what was heard and why
class HkAnswers extends StatefulWidget {
  final List<HkTask> tasks;
  const HkAnswers(this.tasks, {super.key});
  @override
  State<HkAnswers> createState() => _HkAnswersState();
}

class _HkAnswersState extends State<HkAnswers> {
  late int? _open = widget.tasks.isEmpty
      ? null
      : widget.tasks.indexed.reduce((a, b) => b.$2.score < a.$2.score ? b : a).$1;
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t, d = app.dna;
    const zh = Locale('zh', 'CN');
    return CalmList([
      for (final (i, x) in widget.tasks.indexed) ...[
        Press(
          onTap: () => setState(() => _open = _open == i ? null : i),
          scale: .985,
          selected: _open == i,
          label: '${hkKindShort(x.it.k)}, ${x.it.trIn(app.lang)}, ${x.score}',
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 16, 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(hkKindShort(x.it.k), style: F.s(14, c: p.soft)),
                      Text(
                        x.it.img.isNotEmpty || x.it.trIn(app.lang).isEmpty ? x.it.zh : x.it.trIn(app.lang),
                        maxLines: _open == i ? null : 1,
                        overflow: _open == i ? null : TextOverflow.ellipsis,
                        style: F.s(16, w: FontWeight.w700, c: p.fg, h: 1.35),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text('${x.score}', style: F.s(17, w: FontWeight.w800, c: x.score >= 60 ? p.fg : p.sky.primary, feat: F.tab)),
                const SizedBox(width: 8),
                AnimatedRotation(
                  turns: _open == i ? .25 : 0,
                  duration: motion(context, MD.fast),
                  child: Icon2(I.chevRight, size: 17, color: p.soft),
                ),
              ],
            ),
          ),
        ),
        if (_open == i)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (x.said != null)
                  _MarkedText(it: x.it, ok: x.said!.ok, size: 20)
                else ...[
                  if (x.it.k != 'p' && x.it.k != 'g') Text(x.it.zh, locale: zh, style: F.s(20, family: F.hz, w: FontWeight.w600, c: p.fg, h: 1.45)),
                  const SizedBox(height: 10),
                  Text(d.heard, style: F.s(14, c: p.soft)),
                  Text(
                    x.heard.isEmpty ? t.hkNothing : x.heard,
                    locale: x.heard.isEmpty ? null : zh,
                    style: F.s(17, family: x.heard.isEmpty ? F.ui : F.hz, c: p.fg, h: 1.5),
                  ),
                ],
                const SizedBox(height: 10),
                Text(hkWhy(x), style: F.s(16, c: p.soft, h: 1.4)),
              ],
            ),
          ),
      ],
    ]);
  }
}

// =================================================================== small pieces
class _Segments extends StatelessWidget {
  final int n, done;
  const _Segments({required this.n, required this.done});
  @override
  Widget build(BuildContext context) {
    final th = Th.themeOf(context);
    return Row(
      children: [
        for (var k = 0; k < n; k++) ...[
          if (k > 0) const SizedBox(width: 4),
          Expanded(
            child: Container(
              height: 5,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                color: k < done ? th.acc : th.p.line,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _KindDot extends StatelessWidget {
  final String k;
  final double size;
  const _KindDot(this.k, {this.size = 36});
  @override
  Widget build(BuildContext context) {
    final th = Th.themeOf(context);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(shape: BoxShape.circle, color: th.acc.withValues(alpha: .16), border: Border.all(color: th.acc.withValues(alpha: .5))),
        child: Text(_kindHan(k), style: F.s(size * .5, family: F.hz, w: FontWeight.w600, c: th.p.fg, h: 1)),
      ),
    );
  }
}

class _KwChip extends StatelessWidget {
  final String w;
  final bool on;
  const _KwChip(this.w, this.on);
  @override
  Widget build(BuildContext context) {
    final p = Th.themePal(context);
    return AnimatedContainer(
      duration: motion(context, MD.base),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: on ? p.good.withValues(alpha: .16) : Colors.transparent,
        border: Border.all(color: on ? p.good : p.line, width: on ? 1.4 : 1),
      ),
      child: Text(on ? '$w ✓' : w, style: F.s(16, family: F.zh, w: FontWeight.w600, c: on ? p.fg : p.soft)),
    );
  }
}

/// the text with every hanzi marked: right (the text's colour), missed or wrong (red, underlined); [live] while
/// reading: what is still ahead stays faint (never flashes red ahead of the reader's voice)
class _MarkedText extends StatelessWidget {
  final SpkItem it;
  final List<bool> ok;
  final double size;
  final bool live;
  const _MarkedText({required this.it, required this.ok, this.size = 22, this.live = false});
  @override
  Widget build(BuildContext context) {
    final p = Th.themePal(context);
    final ch = it.zh.runes.map(String.fromCharCode).toList();
    var lastOk = -1;
    for (var k = 0; k < ch.length && k < ok.length; k++) {
      if (ok[k] && isHan(ch[k])) lastOk = k;
    }
    final base = F.s(size, family: F.zh, w: FontWeight.w600, h: 1.75);
    return Text.rich(
      TextSpan(children: [
        for (var k = 0; k < ch.length; k++)
          TextSpan(
            text: ch[k],
            style: base.copyWith(
              color: !isHan(ch[k])
                  ? p.soft
                  : (k < ok.length && ok[k])
                  ? (live ? p.good : p.fg)
                  : (live && (lastOk < 0 || k > lastOk) ? p.mute : p.bad),
              decoration: !live && isHan(ch[k]) && k < ok.length && !ok[k] ? TextDecoration.underline : null,
              decorationColor: p.bad,
            ),
          ),
      ]),
      locale: const Locale('zh', 'CN'),
    );
  }
}

class _Clock extends StatelessWidget {
  final String label;
  final ValueNotifier<int> leftV;
  final int total;
  const _Clock({required this.label, required this.leftV, required this.total});
  @override
  Widget build(BuildContext context) {
    final p = Th.themePal(context);
    String mmss(int s) => '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';
    return RepaintBoundary(
      child: Glass(
        radius: 999,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(label, style: F.s(13, c: p.soft)),
            if (total > 0) ...[
              const SizedBox(width: 10),
              ValueListenableBuilder<int>(
                valueListenable: leftV,
                builder: (c, left, _) => Text(mmss(left), style: F.s(16, w: FontWeight.w800, c: left <= 10 ? p.gold : p.fg, feat: F.tab)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// the Pinyin switch under a text: a small pill that shows whether the pinyin is on
class _PyChip extends StatelessWidget {
  final bool on;
  final VoidCallback onTap;
  const _PyChip({required this.on, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final th = Th.themeOf(context);
    final p = th.p;
    final label = app.t.hkPinyin;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Press(
        onTap: onTap,
        scale: .95,
        label: label,
        selected: on,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: on ? th.acc : p.line, width: 1.2),
            color: on ? th.acc.withValues(alpha: .14) : null,
          ),
          child: Text(label, style: F.s(13.5, w: FontWeight.w700, c: on ? th.acc : p.soft)),
        ),
      ),
    );
  }
}

// =================================================================== the mock's result
class _HkResult extends StatelessWidget {
  final HkMock mock;
  final void Function(String k) onTrain;
  final VoidCallback onDone;
  const _HkResult({required this.mock, required this.onTrain, required this.onDone});
  @override
  Widget build(BuildContext context) {
    final t = app.t, d = app.dna;
    final parts = mock.partScores();
    final total = mock.total();
    final weak = parts.entries.isEmpty ? null : parts.entries.reduce((a, b) => b.value < a.value ? b : a);
    final hist = [for (final m in app.spkLog.mocks) if (m[1] == mock.lv) (m[2] as num).toInt()];
    // the sentence Laoshi says is about the answer that went worst
    final worst = mock.tasks.isEmpty ? null : mock.tasks.reduce((a, b) => b.score < a.score ? b : a);
    return CalmPage(
      title: t.hkMockTitle,
      onBack: onDone,
      bottom: BottomAct(
        label: weak == null || weak.value >= 90 ? t.tourDone : d.train(hkKindShort(weak.key)),
        onTap: weak == null || weak.value >= 90 ? onDone : () => onTrain(weak.key),
        link: weak == null || weak.value >= 90 ? null : t.tourDone,
        onLink: onDone,
      ),
      children: [
        ScoreHero(
          value: total,
          max: 100,
          cut: 60,
          cutLabel: d.targetAt(60),
          good: total >= 60,
          verdict: total >= 60 ? d.overTarget : d.underTarget,
          sub: hkName(mock.lv),
        ),
        PartRow([for (final e in parts.entries) (hkKindShort(e.key), '${e.value}', null)]),
        if (worst != null) LaoshiAdvice(head: worst.score >= 76 ? d.hkTop : hkWhy(worst), items: hkAdvice(mock.tasks, onTrain)),
        CalmH(d.yourAnswers),
        HkAnswers(mock.tasks),
        if (hist.length > 1) CalmH(t.hkHist),
        if (hist.length > 1)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(hist.reversed.take(8).join(', '), style: F.s(16, w: FontWeight.w700, c: Th.pal(context).soft, feat: F.tab)),
          ),
        _guide(context),
      ],
    );
  }
}
