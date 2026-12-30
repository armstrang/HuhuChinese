part of 'run_view.dart';

// ---------------------------------------------------------------- a question
class _QView extends StatefulWidget {
  final Run r;
  final Item it;
  const _QView(this.r, this.it, {super.key});
  @override
  State<_QView> createState() => _QViewState();
}

class _QViewState extends State<_QView> {
  final _in = TextEditingController();
  final _focus = FocusNode();
  final _field = GlobalKey();
  final _nextKey = GlobalKey();

  /// the finger stopped the way on after a right answer: the sheet stays until Next
  bool _held = false;

  /// a right answer goes on by itself: not with a screen reader, not when there is something to read about it
  bool _auto(BuildContext context, Item it) =>
      quizAutoOn &&
      app.quizAuto &&
      !_held &&
      it.ok == true &&
      it.alt is! Word &&
      it.q != 'u' &&
      !MediaQuery.accessibleNavigationOf(context);

  /// Kenali in fast mode: on after every answer, nothing to read (the missed ones come back in the round and stand at its end)
  bool _fast(BuildContext context, Item it) =>
      app.quizFast && it.q == 'm' && it.done && widget.r.mode == 'quiz' && widget.r.mock == null && !widget.r.exam &&
      !MediaQuery.accessibleNavigationOf(context);

  Timer? _sayTimer;

  @override
  void initState() {
    super.initState();
    final it = widget.it;
    if (it.q == 'l' && !it.heard && app.ttsOK && widget.r.mock == null) {
      it.heard = true;
      _sayTimer = Timer(const Duration(milliseconds: 250), () {
        if (mounted && !it.done) speak(it.d.h, pinyin: it.d.p);
      });
    }
  }

  @override
  void dispose() {
    _sayTimer?.cancel();
    _in.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _submit() {
    final v = _in.text;
    if (v.trim().isEmpty) return;
    app.runner.qTyped(widget.it, v);
  }

  @override
  Widget build(BuildContext context) {
    final R = app.runner;
    final it = widget.it;
    final r = widget.r;
    R.qPrepare(it);
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final q = it.q!;
    final ans = it.done && !r.exam;
    final ok = it.ok == true;
    // the prompt sits alone in its glass card; the answers come below it, near the thumb (typing and putting
    // pieces in order stay inside the card)
    if (q == 'u') {
      return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.paddingOf(context).bottom + 24),
        child: _speakQ(context, it),
      );
    }
    final card = <Widget>[];
    final below = <Widget>[];
    var rows = 0;
    var tiles = false;
    final aid = r.mock != null ? 'mock' : 'practice';
    card.add(qPrompt(context, it, aid: aid));
    if (q == 'wo') {
      below.add(OrderPad(it));
      rows = 2;
    } else if (q == 'p' || (q == 'wh' && it.typed)) {
      // typed pinyin; on the HSK simulation also the character for the pinyin (书写 根据拼音写汉字), typed with the
      // phone's own Chinese keyboard
      final hz = q == 'wh';
      card.add(const SizedBox(height: 14));
      if (it.done) {
        card.add(
          Glass(
            inner: true,
            radius: 18,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Text(
              it.typedText ?? '',
              textAlign: TextAlign.center,
              style: F
                  .s(18, w: FontWeight.w700, c: ok ? p.good : p.bad)
                  .copyWith(decoration: ok ? null : TextDecoration.lineThrough),
            ),
          ),
        );
      } else {
        if (!_focus.hasFocus) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && !it.done) _focus.requestFocus();
          });
        }
        final tight = KeyboardRoom.tight(context);
        final field = Row(
            key: _field,
            children: [
              Expanded(
                child: Glass(
                  inner: !tight,
                  solid: tight,
                  radius: 18,
                  child: TextField(
                    controller: _in,
                    focusNode: _focus,
                    scrollPadding: tight ? TypeTight.pad : fieldScrollPadding,
                    autocorrect: false,
                    enableSuggestions: false,
                    textInputAction: TextInputAction.done,
                    keyboardType: hz ? TextInputType.text : TextInputType.visiblePassword,
                    onSubmitted: (_) => _submit(),
                    style: F.s(18, w: FontWeight.w700, c: p.fg),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: hz ? t.hzPh : t.pyPh,
                      hintStyle: F.s(16, c: p.mute),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GoBtn(label: t.pyCheck, short: true, onTap: _submit),
            ],
          );
        final help = Padding(
            padding: const EdgeInsets.fromLTRB(2, 8, 2, 0),
            child: Rich(hz ? t.hzHelp : t.pyHelp, style: F.s(13.5, c: p.soft, h: 1.4)),
          );
        final idk = Press(
            onTap: () => R.qTyped(it, null),
            scale: .97,
            label: t.idk,
            child: DottedBox(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  t.idk,
                  textAlign: TextAlign.center,
                  style: F.s(15, w: FontWeight.w700, c: p.soft),
                ),
              ),
            ),
          );
        if (tight) return TypeTight(prompt: qPrompt(context, it, aid: aid, tight: true), field: field, rest: [idk, help]);
        card.addAll([field, help]);
        below.add(idk);
      }
    } else {
      final n = q == 'lj' ? 2 : (it.words?.length ?? it.tones?.length ?? 0);
      // hanzi and tones read best as big tiles in a 2×2 grid; meanings and sentences as rows
      final tile = n == 4 && !const ['m', 't', 'lt', 'lj'].contains(q);
      tiles = tile;
      rows = tile ? 2 : n;
      Widget opt(int i) => Glide(id: i, when: ans, child: OptBtn(
        n: i + 1,
        tile: tile,
        label: tile
            ? qTileLabel(context, it, i, py: aid == 'mock' && app.lm.mockL <= 2)
            : qOptLabel(context, it, i, py: aid == 'mock' && app.lm.mockL <= 2),
        state: !ans ? null : (i == it.ans ? true : (i == it.pick ? false : null)),
        selected: r.exam && it.done && i == it.pick,
        picked: ans && i == it.pick,
        dim: ans && i != it.ans && i != it.pick,
        onTap: it.done ? null : () => R.qAnswer(it, i),
      ));
      if (tile && ans && !ok && (it.pick ?? -1) >= 0 && it.pick! < n && it.ans >= 0 && it.ans < n) {
        // after a miss only the two that matter stay, side by side: nothing hides behind the sheet
        final two = [it.ans, it.pick!]..sort();
        below.add(
          Row(
            children: [
              Expanded(child: opt(two[0])),
              const SizedBox(width: 10),
              Expanded(child: opt(two[1])),
            ],
          ),
        );
      } else if (tile) {
        for (var i = 0; i < n; i += 2) {
          if (i > 0) below.add(const SizedBox(height: 10));
          below.add(
            Row(
              children: [
                Expanded(child: opt(i)),
                const SizedBox(width: 10),
                Expanded(child: opt(i + 1)),
              ],
            ),
          );
        }
      } else {
        for (var i = 0; i < n; i++) {
          // after a miss only the two that matter stay: the answer and the learner's own pick
          if (ans && !ok && i != it.ans && i != it.pick && !_fast(context, it)) continue;
          if (below.isNotEmpty) below.add(const SizedBox(height: 10));
          below.add(opt(i));
        }
      }
    }
    return _fit(context, it, card, below, ans, ok, rows, tiles);
  }

  /// after an answer: scroll to the end, so Next sits above the tab bar (the page's bottom padding keeps it clear;
  /// ensureVisible would only bring it to the screen's edge, under the bar)
  void _toEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final pos = Scrollable.maybeOf(context)?.position;
      if (pos == null || pos.maxScrollExtent <= pos.pixels) return;
      pos.animateTo(pos.maxScrollExtent, duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
    });
  }

  /// speaking: the word big in its card, the result under it, the microphone in the thumb zone; the first try is
  /// the answer, later tries only show
  Widget _speakQ(BuildContext context, Item it) {
    final p = Th.pal(context);
    final t = app.t;
    final d = it.d;
    final big = math.min(96.0, math.max(60.0, MediaQuery.sizeOf(context).width * .22));
    final ch = d.h.runes.map(String.fromCharCode).toList();
    return SpeakArea(
      target: d.h,
      pinyin: d.p,
      onResult: (r) {
        app.runner.qSpoken(it, r);
        _toEnd();
      },
      top: (c, res, busy, heard) {
        // the pinyin, each syllable red when its hanzi was missed
        final py = res == null || ch.length != d.s.length || res.ok.length < d.s.length
            ? Py(d, size: 18)
            : Text.rich(
                TextSpan(
                  children: [
                    for (var i = 0; i < d.s.length; i++)
                      TextSpan(
                        text: d.s[i],
                        style: TextStyle(color: res.ok[i] ? p.good : p.bad),
                      ),
                  ],
                ),
                style: F.s(18, w: FontWeight.w700, c: p.fg),
              );
        return Glass(
          solid: true,
          radius: 24,
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 220),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  t.qSpeak,
                  textAlign: TextAlign.center,
                  style: F.s(15, c: p.soft),
                ),
                const SizedBox(height: 8),
                SpokenText(d.h, res?.ok, size: big, pinyin: d.p),
                const SizedBox(height: 6),
                py,
                const SizedBox(height: 2),
                Text(
                  app.m1(d),
                  textAlign: TextAlign.center,
                  style: F.s(15, c: p.soft),
                ),
                if (busy) ...[
                  const SizedBox(height: 14),
                  Text(
                    heard.isEmpty ? t.spkListening : heard,
                    textAlign: TextAlign.center,
                    style: F.s(
                      heard.isEmpty ? 15 : 20,
                      w: FontWeight.w700,
                      c: p.soft,
                      family: heard.isEmpty ? F.ui : F.zh,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
      after: it.done
          ? KeyedSubtree(
              key: _nextKey,
              child: GoBtn(label: t.next, wide: true, onTap: app.runner.next),
            )
          : null,
    );
  }

  /// practice: the question fills the top, the answers sit low (the thumb's side), what follows the answer stands on
  /// the bottom edge, so nothing scrolls away and Next never moves
  Widget _fit(BuildContext context, Item it, List<Widget> card, List<Widget> below, bool ans, bool ok, int rows, bool tile) {
    final q = it.q!;
    final boxed = q == 'p' || q == 'wh' && it.typed;
    final fast = _fast(context, it), auto = ans && !fast && _auto(context, it);
    void on() {
      if (mounted && identical(app.runner.run?.cur, it) && app.screen == r.mode) app.runner.next();
    }

    return FastNext(on: fast, ok: ok, onDone: on, child: Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) {
        if (auto) setState(() => _held = true);
      },
      child: LiveFit(
        boxed: boxed,
        near: _near(q),
        rows: rows,
        tile: tile,
        // a right answer that goes on by itself: the page stays as it is
        keep: auto || fast,
        prompt: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: card),
        answers: below,
        foot: auto ? AutoNext(onDone: on) : (ans && !fast ? _sheet(context, it, ok) : null),
      ),
    ));
  }

  /// what follows an answer, on the bottom edge: the word and its meaning, the pick, a sentence, Next
  Widget _sheet(BuildContext context, Item it, bool ok) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final R = app.runner;
    final q = it.q;
    final d = it.d;
    final picked = !ok &&
            q != 's' &&
            q != 'p' &&
            q != 't' &&
            it.words != null &&
            (it.pick ?? -1) >= 0 &&
            it.pick! < it.words!.length
        ? it.words![it.pick!]
        : null;
    final amb = q == 'c' && !ok && picked != null && !it.heard && R.ambLeft() > 0;
    Widget line(String s) => Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Text(s, style: F.s(16, c: p.soft, h: 1.4)),
    );
    final info = <Widget>[
      Semantics(
        liveRegion: true,
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              margin: const EdgeInsets.only(right: 10),
              alignment: Alignment.center,
              decoration: BoxDecoration(color: ok ? p.good : p.bad, shape: BoxShape.circle),
              child: Icon2(ok ? I.check : I.close, size: 13, color: p.cardC, width: 3.2),
            ),
            Expanded(
              child: Text(
                '${ok ? t.fbRight : t.fbNotYet}. ${q == 's' ? app.calm.reads(d.h, _said(d.s)) : app.calm.means(d.h, app.m1(d))}',
                style: F.s(17, w: FontWeight.w700, c: p.fg, h: 1.3),
              ),
            ),
            WriteBtn(d.h, pinyin: d.p, meaning: app.m1(d), size: 32),
            if (app.canSay(d.h, pinyin: d.p))
              Press(
                onTap: () => speak(d.h, pinyin: d.p),
                scale: .9,
                label: t.listenAgain,
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Center(child: Icon2(I.speaker, size: 22, color: th.acc)),
                ),
              ),
          ],
        ),
      ),
      // a tone question is about the sound: the right tones and the picked ones, the meaning after them
      if (q == 's') ...[
        if (!ok && it.tones != null && (it.pick ?? -1) >= 0 && it.pick! < it.tones!.length)
          line(app.calm.youPickedTone(_said(it.tones![it.pick!]))),
        line(app.calm.means(d.h, app.m1(d))),
      ],
      if (q == 'l' || q == 'f') Align(alignment: Alignment.centerLeft, child: Py(d, size: 16)),
      if (q == 'p' && !ok) Align(alignment: Alignment.centerLeft, child: Py(d, size: 18)),
      if (q == 'p' && !ok && it.timedOut) line(t.pyToneless),
      if (q == 'p' && ok && it.alt is Word) Rich(t.pyAlt((it.alt as Word).h), style: F.s(14, c: p.soft)),
      if (it.heard && q == 'c') line(t.ambDone),
      if (picked != null && !(it.heard && q == 'c')) line(app.calm.youPicked(picked.h, picked.p, app.m1(picked))),
      if (d.z.isNotEmpty) ...[
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _FbSentence(d: d),
                  if (app.tr(d).isNotEmpty) line(app.tr(d)),
                ],
              ),
            ),
            Mic(d, size: 34),
          ],
        ),
      ],
      if (amb)
        TextButton(
          style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(48, 48)),
          onPressed: () => R.qAmbig(it),
          child: Text(t.ambBtn, style: F.s(14, w: FontWeight.w700, c: th.acc)),
        ),
    ];
    return LiveSheet(
      lines: info,
      button: KeyedSubtree(
        key: _nextKey,
        child: GoBtn(label: t.next, wide: true, onTap: R.next),
      ),
    );
  }

  /// "chū, nada 1"; a longer word only its pinyin (the tones stand on it)
  String _said(List<String> syl) => syl.length == 1 ? '${syl[0]}, ${app.calm.toneN(tone(syl[0]))}' : pyOpt(syl);

  Run get r => widget.r;
}

/// the feedback's sentence: the word in the theme's colour
class _FbSentence extends StatelessWidget {
  final Word d;
  const _FbSentence({required this.d});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final st = F.s(18, family: F.hz, w: FontWeight.w500, c: p.fg, h: 1.45);
    final i = d.z.indexOf(d.h);
    return Text.rich(
      TextSpan(
        children: i < 0
            ? [TextSpan(text: d.z)]
            : [
                TextSpan(text: d.z.substring(0, i)),
                TextSpan(
                  text: d.h,
                  style: st.copyWith(color: p.sky.primary, fontWeight: FontWeight.w700),
                ),
                TextSpan(text: d.z.substring(i + d.h.length)),
              ],
      ),
      style: st,
      locale: const Locale('zh', 'CN'),
    );
  }
}

/// an option's label: a meaning, a translation, tones, same/different or hanzi ([py]: with pinyin under it, as the
/// HSK 1–2 paper prints it)
Widget qOptLabel(BuildContext context, Item it, int i, {bool py = false}) {
  final p = Th.pal(context);
  final q = it.q;
  if (q == 'lj') {
    return Text(
      i == 0 ? app.t.jdSame : app.t.jdDiff,
      style: F.s(15, w: FontWeight.w700, c: p.fg),
    );
  }
  if (it.tones != null) {
    return Text(
      pyOpt(it.tones![i]),
      style: F.s(15, w: FontWeight.w700, c: p.fg),
    );
  }
  final o = it.words![i];
  if (q == 'm') return Text(app.m1(o), style: F.s(16, c: p.fg));
  if (q == 't' || q == 'lt') {
    return Text(
      app.tr(o),
      style: F.s(14, w: FontWeight.w600, c: p.fg, h: 1.4),
    );
  }
  final hz = Text(
    o.h,
    style: F.s(20, w: FontWeight.w600, family: F.hz, c: p.fg),
    locale: const Locale('zh', 'CN'),
  );
  if (!py || q == 'wh' || q == 'l') return hz;
  return Row(
    children: [
      hz,
      const SizedBox(width: 10),
      Text(o.p, style: F.s(13, c: p.soft)),
    ],
  );
}

/// an option as a tile of the 2×2 grid: big hanzi (pinyin under it when asked) or big tone marks
Widget qTileLabel(BuildContext context, Item it, int i, {bool py = false}) {
  final p = Th.pal(context);
  if (it.tones != null) {
    final syl = it.tones![i];
    final tn = syl.length == 1 ? tone(syl.first) : 0;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            pyOpt(syl),
            style: F.s(28, w: FontWeight.w800, c: p.fg, h: 1.1),
          ),
          if (tn > 0)
            Text(
              tn == 5 ? app.t.toneNeutral : app.t.toneN(tn),
              style: F.s(13, w: FontWeight.w600, c: p.soft),
            ),
        ],
      ),
    );
  }
  final o = it.words![i];
  final hz = Text(
    o.h,
    maxLines: 1,
    style: F.s(35, w: FontWeight.w600, family: F.hz, c: p.fg, h: 1.1),
    locale: const Locale('zh', 'CN'),
  );
  return FittedBox(
    fit: BoxFit.scaleDown,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        hz,
        if (py && it.q != 'wh' && it.q != 'l') Text(o.p, style: F.s(13, c: p.soft)),
      ],
    ),
  );
}

/// a question's prompt (shared by Quiz, the session, the placement test, the tribulation and the HSK simulation);
/// [aid]: practice, test or mock (how much a sentence gap is helped, see [clozeAid])
/// a question that is read, not looked at: its text stands large at the left, right over the answers
bool _near(String q) => const {'f', 'c', 't'}.contains(q);

/// a meaning that is asked: the biggest thing on the screen, smaller as it gets longer
TextStyle askStyle(String m, Color c, {bool large = false}) =>
    F.s(large ? (m.length <= 40 ? 35 : 25) : m.length <= 9 ? 60 : m.length <= 14 ? 46 : (m.length <= 40 ? 35 : 25), w: FontWeight.w800, c: c, h: 1.14, ls: -.8);

/// [tight] = typed with little room over the keyboard: only what is asked, without the line that says what to do
Widget qPrompt(BuildContext context, Item it, {String aid = 'practice', bool tight = false}) {
  final d = it.d;
  final q = it.q!;
  final th = Th.of(context);
  final p = th.p;
  final t = app.t;
  final wide = MediaQuery.sizeOf(context).width;
  // the word has the top of the screen to itself, in practice and in a test
  final big = math.min(112.0, math.max(d.h.length > 3 ? 56.0 : 72.0, wide * (d.h.length > 3 ? .15 : (d.h.length > 2 ? .19 : .26))));
  final near = _near(q);
  final al = near ? TextAlign.start : TextAlign.center;
  Widget at(Widget w) => near ? Align(alignment: Alignment.centerLeft, child: w) : Center(child: w);
  Widget lead(String s) => tight
      ? const SizedBox.shrink()
      : Padding(
          padding: EdgeInsets.only(bottom: near ? 6 : 12),
          child: Text(
            s,
            textAlign: al,
            style: F.s(16, c: p.fg),
          ),
        );
  Widget rest() {
    final m = app.m(d).split(';').skip(1).map((x) => x.trim()).where((x) => x.isNotEmpty).join('; ');
    return m.isEmpty
        ? const SizedBox.shrink()
        : Text(m, textAlign: al, style: F.s(16, c: p.fg, h: 1.35));
  }

  // a short meaning is the biggest thing on the screen
  final m0 = app.m1(d);
  final large = MediaQuery.textScalerOf(context).scale(1) > 1.25;
  Widget m1() => Text(
    m0,
    textAlign: al,
    style: near
        ? askStyle(m0, p.fg, large: large)
        : F.s(25, w: FontWeight.w800, c: p.fg, h: 1.2),
  );
  final c = <Widget>[];
  // placement: read the hanzi (type its pinyin; then, for pm, pick its meaning)
  if (aid == 'pt' && (q == 'p' || q == 'pm')) {
    c.addAll([
      // (the second step picks the meaning)
      lead(it.extra == null ? t.ptRead : t.qMean),
      // plain ink: the tone colours would give the tones away (Josh, Dec 2026, UI/UX audit)
      Center(
        child: Hz(d, size: big, weight: FontWeight.w900, family: F.hz, tones: false),
      ),
    ]);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: c);
  }
  switch (q) {
    case 'p':
      c.addAll([lead(t.qPy), m1(), rest()]);
      if (it.d.z.contains(it.d.h)) {
        c.add(
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Center(child: ExampleText(d, gap: true)),
          ),
        );
      }
    case 't':
      c.addAll([
        lead(t.qTrans),
        at(ExampleText(d, size: 25)),
        if (aid == 'mock' ? app.lm.mockL <= 2 : d.l <= 3) at(ZpText(d, plainWord: true)),
      ]);
    case 'ls' || 'lt':
      c.addAll([lead(q == 'ls' ? t.qHeard : t.qHeardT), Center(child: _Play(it, d.z))]);
    case 'lj':
      final x = (it.words != null && it.words!.isNotEmpty) ? it.words!.first : d;
      c.addAll([
        lead(t.qJudge),
        Center(child: _Play(it, d.z)),
        const SizedBox(height: 10),
        Center(child: ExampleText(d, size: 20, fill: x.h, plainFill: true)),
        if (d.l <= 2) Center(child: ZpText(d, fill: x.p)),
      ]);
    case 'wh':
      c.addAll([lead(t.qPyHz), Center(child: ExampleText(d, size: 20, fill: '（${d.p}）'))]);
    case 'wo':
      c.add(lead(t.qOrder));
    case 'm':
      c.addAll([
        lead(t.qMean),
        Center(
          child: WriteIn(
            child: Hz(d, size: big, weight: FontWeight.w500, family: F.hz),
          ),
        ),
      ]);
    case 'f':
      c.addAll([lead(t.qHz), m1(), rest()]);
    case 's':
      c.addAll([
        lead(t.qTone),
        Center(
          child: WriteIn(
            child: Text(
              d.h,
              style: F.s(big, w: FontWeight.w500, family: F.hz, c: p.fg, h: 1.1),
              locale: const Locale('zh', 'CN'),
            ),
          ),
        ),
        Text(
          app.m1(d),
          textAlign: TextAlign.center,
          style: F.s(12.5, c: p.soft, style: app.lang == 'th' ? FontStyle.normal : FontStyle.italic),
        ),
      ]);
    case 'l':
      c.addAll([lead(t.qListen), Center(child: aid == 'mock' ? _Play(it, d.h, pinyin: d.p) : Spk(d.h, pinyin: d.p, size: 104))]);
    case 'lm':
      c.addAll([lead(t.ptListenM), Center(child: Spk(d.h, pinyin: d.p, size: 104))]);
    default:
      final help = clozeAid(d, aid);
      c.addAll([
        lead(t.qCloze),
        at(ExampleText(d, size: 25, gap: true)),
        if (help.py) at(ZpText(d, gap: true)),
        if (help.tr || (it.hint && !it.done))
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              app.tr(d),
              textAlign: al,
              style: F.s(16, c: p.soft, h: 1.4),
            ),
          )
        else if (aid == 'practice' && !it.done)
          at(
            TextButton(
              onPressed: () {
                it.hint = true;
                app.changed();
              },
              child: Text(
                t.showTr,
                style: F.s(13, w: FontWeight.w700, c: th.acc),
              ),
            ),
          ),
      ]);
  }
  return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: c);
}

/// the simulation's listening: the sentence plays by itself, and once more on a tap (twice in all, like the paper)
class _Play extends StatefulWidget {
  final Item it;
  final String text;
  final String? pinyin;
  const _Play(this.it, this.text, {this.pinyin});
  @override
  State<_Play> createState() => _PlayState();
}

class _PlayState extends State<_Play> {
  String? _uttId;
  bool _speaking = false;
  Timer? _auto;

  @override
  void initState() {
    super.initState();
    app.activeTts.addListener(_onTts);
    final it = widget.it;
    if (it.plays == 0 && app.ttsOK) {
      _auto = Timer(const Duration(milliseconds: 300), () {
        if (mounted && !it.done && it.plays == 0 && app.ttsOK) _play();
      });
    }
  }

  void _onTts() {
    if (!mounted) return;
    final active = _uttId != null && app.activeTts.value == _uttId;
    if (_speaking && !active) {
      setState(() {
        _speaking = false;
        _uttId = null;
      });
    }
  }

  void _play() {
    final it = widget.it;
    if (_speaking || it.plays >= 2 || it.done || !app.ttsOK) return;
    final id = 'mock_${it.hashCode}_${it.plays + 1}';
    setState(() {
      it.plays++;
      _uttId = id;
      _speaking = true;
    });
    // (nothing recorded: the button must not wait for an end that never comes)
    speak(widget.text, pinyin: widget.pinyin, id: id).then((ok) {
      if (!ok && mounted && _uttId == id) setState(() => _speaking = false);
    });
  }

  @override
  void dispose() {
    _auto?.cancel();
    app.activeTts.removeListener(_onTts);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final it = widget.it;
    final left = math.max(0, 2 - it.plays);
    final on = left > 0 && !it.done && app.ttsOK && !_speaking;
    final lbl = !app.ttsOK ? t.ttsNo : (left > 0 ? t.playN(left) : t.playDone);
    return Column(
      children: [
        Press(
          onTap: on ? _play : null,
          scale: .9,
          label: lbl,
          child: Container(
            width: 104,
            height: 104,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: on || _speaking ? p.sky.primary : p.fgA(.1),
              border: _speaking ? Border.all(color: p.sky.onPrimary.withValues(alpha: .7), width: 3) : null,
            ),
            child: Center(child: Icon2(I.speaker, size: 44, color: (on || _speaking) ? p.sky.onPrimary : p.mute)),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          lbl,
          textAlign: TextAlign.center,
          style: F.s(12.5, w: FontWeight.w700, c: (on || _speaking) ? p.soft : p.mute),
        ),
      ],
    );
  }
}

/// sentence building: tap the pieces in order; a placed piece goes back on a tap
/// sentence building: tap the pieces in order; [onDone] gets the order (the runner judges it when there is none)
class OrderPad extends StatefulWidget {
  final Item it;
  final void Function(List<String> order)? onDone;
  const OrderPad(this.it, {super.key, this.onDone});
  @override
  State<OrderPad> createState() => _OrderState();
}

class _OrderState extends State<OrderPad> {
  final List<int> _pick = [];

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final it = widget.it;
    final parts = it.parts ?? const <String>[];
    final end = _endPunctRe.firstMatch(it.d.z.trim())?.group(0) ?? '';
    final big = roomy(context);
    final hz = F.s(big ? 25 : 19, w: FontWeight.w800, family: F.zh, c: p.fg);
    Widget piece(String s, VoidCallback? onTap, {bool placed = false}) => Press(
      onTap: onTap,
      scale: .94,
      label: s,
      child: Tile(
        radius: 14,
        padding: EdgeInsets.symmetric(horizontal: big ? 16 : 13, vertical: big ? 13 : 9),
        child: Text(
          s,
          style: placed ? hz.copyWith(color: th.acc) : hz,
          locale: const Locale('zh', 'CN'),
        ),
      ),
    );
    final done = _pick.length == parts.length && parts.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // the sentence so far
        Container(
          constraints: BoxConstraints(minHeight: big ? 132 : 58),
          padding: EdgeInsets.symmetric(horizontal: big ? 14 : 4, vertical: big ? 14 : 8),
          alignment: big ? Alignment.centerLeft : null,
          decoration: big
              ? BoxDecoration(color: p.cardC, borderRadius: BorderRadius.circular(24), border: Border.all(color: p.line))
              : BoxDecoration(border: Border(bottom: BorderSide(color: p.line, width: 1.5))),
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final k in _pick)
                piece(parts[k], it.done ? null : () => setState(() => _pick.remove(k)), placed: true),
              if (done && end.isNotEmpty) Text(end, style: hz),
            ],
          ),
        ),
        SizedBox(height: big ? 20 : 14),
        // the pieces left
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            for (var k = 0; k < parts.length; k++)
              if (!_pick.contains(k)) piece(parts[k], it.done ? null : () => setState(() => _pick.add(k))),
          ],
        ),
        SizedBox(height: big ? 24 : 16),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: Tonal(label: t.orderClear, wide: true, onTap: _pick.isEmpty || it.done ? null : () => setState(_pick.clear)),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 3,
              child: GoBtn(label: t.orderDone, wide: true, onTap: done && !it.done
                    ? () => (widget.onDone ?? (o) => app.runner.qOrder(it, o))([for (final k in _pick) parts[k]])
                    : null),
            ),
          ],
        ),
      ],
    );
  }
}

/// a dashed outline (the "Don't know" button)
class DottedBox extends StatelessWidget {
  final Widget child;
  const DottedBox({super.key, required this.child});
  @override
  Widget build(BuildContext context) => CustomPaint(painter: _Dash(Th.pal(context).line), child: child);
}

class _Dash extends CustomPainter {
  final Color c;
  _Dash(this.c);
  @override
  void paint(Canvas canvas, Size s) {
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & s, const Radius.circular(14)));
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = c;
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 9) {
        canvas.drawPath(m.extractPath(d, math.min(d + 5, m.length)), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_Dash o) => o.c != c;
}

