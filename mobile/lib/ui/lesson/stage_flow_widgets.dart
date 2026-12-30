part of 'stage_flow.dart';

/// a word of the stage's opening: hanzi, pinyin, meaning; a tap says it
class _WordRow extends StatelessWidget implements RowEdge {
  final Word w;
  const _WordRow({required this.w});
  @override
  double get edge => 16 + 74 + 12;
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    return Press(
      onTap: app.canSay(w.h, pinyin: w.p) ? () => lessonSay(w.h, py: w.p) : null,
      scale: .985,
      label: '${w.h}, ${w.p}, ${app.m1(w)}',
      child: Container(
        constraints: const BoxConstraints(minHeight: 60),
        padding: const EdgeInsets.fromLTRB(16, 8, 14, 8),
        child: Row(
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 74),
              child: Text(w.h, locale: const Locale('zh', 'CN'), style: F.s(25, family: F.hz, w: FontWeight.w700, c: p.fg, h: 1.3)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(app.m1(w), maxLines: 2, overflow: TextOverflow.ellipsis, style: F.s(16, w: FontWeight.w600, c: p.fg, h: 1.3)),
                  Text(w.p, style: F.s(16, c: p.soft, h: 1.3)),
                ],
              ),
            ),
            if (app.canSay(w.h, pinyin: w.p)) Icon2(I.speaker, size: 20, color: p.soft),
          ],
        ),
      ),
    );
  }
}

/// one wrong answer explained: what was asked, the right sentence (the pattern's words in the accent), its own reason;
/// where there is no reason of its own nothing is said (no line that fits every question)
class _Why extends StatelessWidget {
  final QItem x;
  final String yours, right, why;
  final GPoint? p;
  const _Why({required this.x, required this.yours, required this.right, this.why = '', this.p});
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final t = app.t;
    final ask = x.kind == QKind.listen ? '' : (x.kind == QKind.picHear ? x.say : (x.kind == QKind.shadow ? '' : x.ask));
    final askHan = ask.runes.any((r) => isHan(String.fromCharCode(r)));
    final hanRight = right.runes.any((r) => isHan(String.fromCharCode(r)));
    final w = x.w;
    final lines = x.kind == QKind.shadow ? (yours.isEmpty ? t.lsNoAns : t.lsLineScore(int.tryParse(yours) ?? 0)) : '';
    final easy = PyScope.of(context);
    // a word's own meaning is its reason; one already shown as the answer is not said twice
    final word = w == null || right.contains(app.m1(w)) ? '' : right == w.h ? '${w.p}, ${app.m1(w)}' : app.dna.meansThat('${w.h} (${w.p})', app.m1(w));
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (x.kind == QKind.see)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: SizedBox(width: 160, child: StoryPic(x.claim, radius: 14)),
              ),
            if (ask.isNotEmpty) Text(ask, style: F.s(16, family: askHan ? F.hz : F.ui, c: p.soft, h: 1.4)),
            if (ask.isNotEmpty) PyLine(ask, size: 14),
            if (this.p != null && hanRight && ChapterQuiz.partOf(x.kind) == 3)
              KeyLine(right, this.p!, size: 20)
            else
              Text(right, style: F.s(hanRight ? 20 : 17, family: hanRight ? F.hz : F.ui, w: FontWeight.w700, c: p.fg, h: 1.4)),
            // (the word's reason under it has its reading; a list has its own)
            if (easy && hanRight && (this.p == null || ChapterQuiz.partOf(x.kind) != 3) && (right != w?.h || why.isNotEmpty) && !right.contains(RegExp('[a-zA-Z=·]')))
              PyLine(right),
            if (lines.isNotEmpty) Text(lines, style: F.s(14, c: p.soft, h: 1.4)),
            if (why.isNotEmpty || word.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(why.isNotEmpty ? pyInText(context, why) : word, style: F.s(16, c: p.fg, h: 1.4)),
              ),
          ],
        ),
      ),
    );
  }
}

/// the score of a line said back: a plain number out of 100 in a ring whose colour is its band (80+ good, 60+ near,
/// below not yet), nothing that moves (Josh, 20 Dec 2026: "langsung nilainya 1-100, tanpa ada animasi")
class TiruScore extends StatelessWidget {
  /// 1–100 (plan v10.3: never 0); null = said without a score ("–")
  final int? score;
  final bool small;
  const TiruScore(this.score, {super.key, this.small = false});
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final sc = score?.clamp(1, 100);
    final c = sc == null ? p.fgA(.3) : (sc >= ChapterQuiz.shadowPass ? p.good : (sc >= LessonGrader.shadowHard ? p.gold : p.bad));
    final d = small ? 36.0 : 64.0;
    return Semantics(
      label: sc == null ? app.t.lsNoScore : app.t.lsLineScore(sc),
      excludeSemantics: true,
      child: SizedBox(
        width: d,
        height: d,
        child: CustomPaint(
          painter: _ScoreRing(sc == null ? 1 : sc / 100, c, p.fgA(p.dark ? .2 : .1), small ? 3 : 6),
          child: Center(
            child: Text(sc == null ? '–' : '$sc', textScaler: TextScaler.noScaling, style: F.s(small ? 14 : 20, w: FontWeight.w800, c: p.fg)),
          ),
        ),
      ),
    );
  }
}

class _ScoreRing extends CustomPainter {
  final double v, w;
  final Color c, track;
  const _ScoreRing(this.v, this.c, this.track, this.w);
  @override
  void paint(Canvas cv, Size z) {
    final r = Rect.fromLTWH(w / 2, w / 2, z.width - w, z.height - w);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round;
    cv.drawArc(r, 0, math.pi * 2, false, paint..color = track);
    cv.drawArc(r, -math.pi / 2, math.pi * 2 * v, false, paint..color = c);
  }

  @override
  bool shouldRepaint(_ScoreRing o) => o.v != v || o.c != c || o.track != track || o.w != w;
}

/// a page that is read: [top] scrolls, [low] rests on the bottom edge. It goes to the edges of the window, so nothing
/// is cut at its sides
class RestPage extends StatelessWidget {
  final double room;
  final List<Widget> top, low;

  /// a page to speak on: [low] stands on the ground, down to the window's edge
  final bool speak;
  const RestPage({super.key, required this.room, required this.top, required this.low, this.speak = false});
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final full = MediaQuery.sizeOf(context).width;
    final first = top.firstOrNull;
    if (first is GroundPart) {
      return SizedBox(
        height: room,
        child: LayoutBuilder(
          builder: (context, box) => OverflowBox(
            minWidth: full,
            maxWidth: full,
            child: GroundScroll(
              side: math.max(0.0, (full - box.maxWidth) / 2),
              ground: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [first!, const SizedBox(height: 6), ...low]),
              children: top.sublist(1),
            ),
          ),
        ),
      );
    }
    if (speak) {
      // (the page keeps 16 dp and the system bar free under itself; the ground goes on behind them)
      final all = room + MediaQuery.paddingOf(context).bottom + 16;
      return SizedBox(
        height: room,
        child: OverflowBox(
          minHeight: all,
          maxHeight: all,
          alignment: Alignment.topCenter,
          child: SpeakBody(
            inset: 0,
            top: (side) => HeadScroll(
              padding: EdgeInsets.fromLTRB(side, 0, side, 20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: top),
            ),
            act: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: low),
          ),
        ),
      );
    }
    return SizedBox(
      height: room,
      child: LayoutBuilder(
        builder: (context, box) {
          final side = math.max(0.0, (full - box.maxWidth) / 2);
          return OverflowBox(
            minWidth: full,
            maxWidth: full,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: HeadScroll(
                    padding: EdgeInsets.fromLTRB(side, 0, side, 28),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: top),
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: p.bg,
                    boxShadow: [BoxShadow(color: p.bg, blurRadius: 14, spreadRadius: 4, offset: const Offset(0, -4))],
                  ),
                  // (never taller than most of the page: what does not fit scrolls, it does not go under the edge; K-M1)
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: room * .72),
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(horizontal: side),
                      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: low),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// the microphone of a line: one tap listens, a second (or the pause at the end) stops; red while it listens with
/// one line of text, no sound level and no words appearing. Listens 4 s + 0.45 s a character, 30 s at most
/// (15 s cut the longest HSK 5–6 lines short, audit 22 Dec 2026).
class TiruMic extends StatefulWidget {
  final String target;
  final bool enabled, small;

  /// the page's own microphone (84 dp, its line of text under it); [note] stands there while nothing else is to say
  final bool big;
  final String? note;
  final void Function(int score, SpeakResult r) onScore;

  /// the microphone could not be used: refused, no recognizer, or the recognizer failed. A try where nothing was
  /// heard is not trouble (QA R-M1): it shows "nothing heard, try again" and stays a try
  final VoidCallback? onTrouble;

  /// a try in which nothing at all was heard, while the microphone seems fine
  final VoidCallback? onSilence;

  /// recognizer errors after which nothing could be heard at all: the offline model failed (-1), the audio input
  /// failed (3, ERROR_AUDIO), the permission was taken away (9). No match (7), silence (6) and a stop (5) are not.
  static const brokenErrs = {'-1', '3', '9'};

  /// a new value starts listening (the mic card's "try again")
  final int poke;
  const TiruMic({
    super.key,
    required this.target,
    required this.onScore,
    this.onTrouble,
    this.onSilence,
    this.poke = 0,
    this.enabled = true,
    this.small = false,
    this.big = false,
    this.note,
  });

  /// how long it listens for [target]
  static int limitMs(String target) => math.min(30000, 4000 + 450 * target.runes.where((r) => isHan(String.fromCharCode(r))).length);

  @override
  State<TiruMic> createState() => _TiruMicState();
}

class _TiruMicState extends State<TiruMic> {
  bool busy = false, nothing = false;
  String err = '';

  @override
  void initState() {
    super.initState();
    unawaited(app.prepareSpeech());
  }

  @override
  void didUpdateWidget(TiruMic old) {
    super.didUpdateWidget(old);
    if (widget.poke != old.poke && !busy) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !busy && widget.enabled) _tap();
      });
    }
  }

  @override
  void dispose() {
    if (busy) Native.I.listenStop();
    super.dispose();
  }

  Future<void> _tap() async {
    if (busy) {
      Hx.tick();
      Native.I.listenStop();
      return;
    }
    app.stopSpeaking();
    setState(() {
      busy = true;
      nothing = false;
      err = '';
    });
    final r = await app.hear(widget.target, limitMs: TiruMic.limitMs(widget.target), onEvent: (ev) {
      if (ev['t'] == 'err') err = '${ev['v']}';
    });
    if (!mounted) return;
    setState(() => busy = false);
    if (r == null) {
      // refused, or the phone cannot listen (a stop or a pause says nothing)
      if (app.micBlocked || !app.canListen || app.listenBroke) widget.onTrouble?.call();
      return;
    }
    if (r.heard.isEmpty) {
      setState(() => nothing = true);
      TiruMic.brokenErrs.contains(err) ? widget.onTrouble?.call() : widget.onSilence?.call();
      return;
    }
    // something was heard: the plain score runs 1–100 (Josh, 20 Dec 2026)
    final sc = math.max(1, speakScore(r, widget.target));
    sc >= ChapterQuiz.shadowPass ? Hx.ok() : Hx.no();
    widget.onScore(sc, r);
  }

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final d = widget.small ? 44.0 : (widget.big ? 88.0 : 52.0);
    final on = widget.enabled || busy;
    final fill = widget.small ? Colors.transparent : (busy && !p.isGround ? p.bad : (on ? p.sky.primary : p.fgA(.14)));
    final ink = widget.small ? (busy ? p.bad : th.acc) : (on ? p.sky.onPrimary : p.soft);
    final btn = Press(
      onTap: on ? _tap : null,
      label: busy ? t.lsRecording : t.lsSay,
      child: SizedBox(
        width: d + (widget.big ? 16 : 4),
        height: d + (widget.big ? 16 : 4),
        child: Center(
          child: Container(
            width: d,
            height: d,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: fill,
              shape: BoxShape.circle,
              border: widget.small ? Border.all(color: busy ? p.bad : th.acc, width: 1.5) : null,
              // a ring of its own colour: the one thing to press on the page
              // (it opens while the phone listens)
              boxShadow: widget.big ? [BoxShadow(color: fill.withValues(alpha: fill.a * (busy ? .32 : .16)), spreadRadius: busy ? 12 : 8)] : null,
            ),
            child: Icon2(busy ? I.pause : I.mic, size: widget.small ? 20 : (widget.big ? 36 : 24), color: ink),
          ),
        ),
      ),
    );
    if (widget.small) return btn;
    if (widget.big) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          btn,
          const SizedBox(height: 8),
          Semantics(
            liveRegion: busy || nothing,
            child: Text(
              busy ? t.lsRecording : (nothing ? speakErrText(err) : t.lsSay),
              textAlign: TextAlign.center,
              style: F.s(17, w: FontWeight.w700, c: busy && !p.isGround ? p.bad : p.fg, h: 1.3),
            ),
          ),
          if (widget.note != null && !busy && !nothing)
            Text(widget.note!, textAlign: TextAlign.center, style: F.s(16, c: p.soft, h: 1.35)),
        ],
      );
    }
    return Row(
      children: [
        btn,
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            busy ? t.lsRecording : (nothing ? speakErrText(err) : t.lsSay),
            style: F.s(13.5, w: busy || nothing ? FontWeight.w700 : FontWeight.w500, c: busy ? p.bad : p.soft, h: 1.35),
          ),
        ),
      ],
    );
  }
}

/// a pairing: the words on the left, their meanings mixed on the right; a tap on a word, then on a meaning, pairs
/// them (a tap on a paired word frees it). [onDone] gets, per word in order, whether its pair is right.
class MatchBox extends StatefulWidget {
  final List<Word> words;
  final int seed;
  final bool enabled;
  final void Function(List<bool> right) onDone;
  const MatchBox({super.key, required this.words, required this.onDone, this.seed = 0, this.enabled = true});
  @override
  State<MatchBox> createState() => _MatchBoxState();
}

class _MatchBoxState extends State<MatchBox> {
  late final List<int> order = List.generate(widget.words.length, (k) => k)..shuffle(math.Random(widget.seed));

  /// word index → meaning index (into [order]'s words)
  final pair = <int, int>{};
  int? left;

  void _tapLeft(int k) {
    if (!widget.enabled) return;
    Hx.tick();
    setState(() {
      if (pair.containsKey(k)) {
        pair.remove(k);
        left = null;
      } else {
        left = k;
      }
    });
  }

  void _tapRight(int m) {
    if (!widget.enabled || left == null || pair.containsValue(m)) return;
    Hx.tick();
    setState(() {
      pair[left!] = m;
      left = null;
    });
    if (pair.length == widget.words.length) {
      widget.onDone([for (var k = 0; k < widget.words.length; k++) pair[k] == k]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final done = !widget.enabled;
    // a word and its pinyin: the meanings beside them are as tall, so the two columns stay level
    final ts = MediaQuery.textScalerOf(context);
    final tall = PyScope.of(context) ? ts.scale(F.snap(25)) * 1.5 + ts.scale(F.snap(14)) * 1.3 + 18 : 0.0;
    Widget cell(String text, {String? py, required bool hz, required bool on, required bool used, Color? edge, VoidCallback? onTap}) =>
        Press(
          onTap: onTap,
          label: text,
          selected: on,
          child: Container(
            constraints: BoxConstraints(minHeight: math.max(math.max(lessonTap + 4, tall), (AnsRoom.of(context) ?? 0) - 8)),
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            alignment: Alignment.centerLeft,
            decoration: BoxDecoration(
              color: on ? Color.alphaBlend(th.acc.withValues(alpha: .14), p.cardC) : p.cardC,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: edge ?? (on || used ? th.acc : p.line), width: on ? 2 : 1),
            ),
            child: WithPy(
              hz && PyScope.of(context) ? py : null,
              OneWord(
                text,
                each: !hz,
                style: hz ? F.s(25, family: F.hz, w: FontWeight.w600, c: p.fg) : F.s(16, w: FontWeight.w600, c: p.fg, h: 1.3),
              ),
            ),
          ),
        );
    String tag(int k) => pair[k] == null ? '' : '${pair.keys.toList().indexOf(k) + 1}';
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            children: [
              for (var k = 0; k < widget.words.length; k++)
                cell(
                  pair[k] == null ? widget.words[k].h : '${widget.words[k].h}  ${tag(k)}',
                  py: widget.words[k].p,
                  hz: true,
                  on: left == k,
                  used: pair.containsKey(k),
                  edge: done ? (pair[k] == k ? p.good : p.bad) : null,
                  onTap: () => _tapLeft(k),
                ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            children: [
              for (final m in order)
                cell(
                  pair.containsValue(m)
                      ? '${app.m1(widget.words[m])}  ${tag(pair.entries.firstWhere((e) => e.value == m).key)}'
                      : app.m1(widget.words[m]),
                  hz: false,
                  on: false,
                  used: pair.containsValue(m),
                  onTap: () => _tapRight(m),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// a quick round: one meaning question after another, no feedback in between; [onDone] gets right/wrong per question
class SpeedBox extends StatefulWidget {
  final List<QItem> parts;
  final bool enabled;
  final void Function(List<bool> right) onDone;
  const SpeedBox({super.key, required this.parts, required this.onDone, this.enabled = true});
  @override
  State<SpeedBox> createState() => _SpeedBoxState();
}

class _SpeedBoxState extends State<SpeedBox> {
  int k = 0;
  final got = <bool>[];

  void _pick(int x) {
    if (!widget.enabled || k >= widget.parts.length) return;
    got.add(x == widget.parts[k].ans);
    if (got.length == widget.parts.length) {
      widget.onDone(List.of(got));
      setState(() {});
      return;
    }
    setState(() => k++);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.parts.isEmpty) return const SizedBox.shrink();
    final p = Th.of(context).p;
    final at = math.min(k, widget.parts.length - 1);
    final q = widget.parts[at];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('${at + 1} / ${widget.parts.length}', textAlign: TextAlign.center, style: F.s(14, w: FontWeight.w700, c: p.soft)),
        Text(q.ask, textAlign: TextAlign.center, style: F.s(52, raw: true, family: F.hz, w: FontWeight.w700, c: p.fg, h: 1.3)),
        PyLine(q.ask, py: q.w?.p, size: 20, align: TextAlign.center),
        const SizedBox(height: 16),
        Choices(
          key: ValueKey('sp$at'),
          opts: q.opts,
          ans: q.ans,
          picked: null,
          hanzi: false,
          onPick: _pick,
        ),
      ],
    );
  }
}

/// the pattern's line in pieces with a gap before, between and after them: a tap on a gap puts the key word there
class DropBox extends StatelessWidget {
  final List<String> pieces;

  /// the pinyin of each piece, written under it (HSK 1)
  final List<String>? py;
  final String word;
  final int? picked;
  final int right;
  final void Function(int gap) onPick;
  const DropBox({super.key, this.py, required this.pieces, required this.word, required this.right, required this.onPick, this.picked});
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    Widget gap(int k) {
      final chosen = picked == k;
      final edge = picked == null ? th.acc : (k == right ? p.good : (chosen ? p.bad : p.line));
      return Press(
        onTap: picked == null ? () => onPick(k) : null,
        label: '${t.lsGapHere} ${k + 1}',
        child: Container(
          constraints: const BoxConstraints(minWidth: lessonTap, minHeight: lessonTap),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: chosen ? Color.alphaBlend(th.acc.withValues(alpha: .14), p.cardC) : null,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: edge, width: 1.5),
          ),
          child: Align(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              chosen || (picked != null && k == right) ? word : '＋',
              style: F.s(chosen || (picked != null && k == right) ? 20 : 16, family: F.hz, w: FontWeight.w700, c: th.acc),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Wrap(
        spacing: 6,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (var k = 0; k <= pieces.length; k++) ...[
            gap(k),
            if (k < pieces.length) WithPy(py?[k], Text(pieces[k], style: F.s(21, family: F.hz, c: p.fg))),
          ],
        ],
      ),
    );
  }
}
