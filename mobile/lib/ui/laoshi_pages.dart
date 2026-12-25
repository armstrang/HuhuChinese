part of 'laoshi.dart';

/// Laoshi Huhu's own pages (Dec 2026): what he found, the proof, today's practice, the answers, what came of it.

/// a tone as the line it draws: green for the one asked, red for the one it was taken for
class ToneLine extends StatelessWidget {
  final int tone;
  final Color color;
  final double width;
  const ToneLine(this.tone, {super.key, required this.color, this.width = 74});
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(size: Size(width, width * .4), painter: _TonePainter(tone, color)),
  );
}

class _TonePainter extends CustomPainter {
  final int t;
  final Color c;
  const _TonePainter(this.t, this.c);
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    Offset o(double x, double y) => Offset(x * w, y * h);
    final p = Path();
    switch (t) {
      case 1:
        p.moveTo(.1 * w, .2 * h);
        p.lineTo(.9 * w, .2 * h);
      case 2:
        p.moveTo(.1 * w, .82 * h);
        p.quadraticBezierTo(o(.5, .7).dx, o(.5, .7).dy, .9 * w, .14 * h);
      case 3:
        p.moveTo(.08 * w, .36 * h);
        p.cubicTo(.26 * w, .98 * h, .5 * w, 1.0 * h, .62 * w, .74 * h);
        p.quadraticBezierTo(.78 * w, .4 * h, .92 * w, .16 * h);
      case 4:
        p.moveTo(.1 * w, .14 * h);
        p.quadraticBezierTo(.5 * w, .3 * h, .9 * w, .9 * h);
      default:
        p.moveTo(.42 * w, .55 * h);
        p.lineTo(.58 * w, .55 * h);
    }
    canvas.drawPath(
      p,
      Paint()
        ..color = c
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_TonePainter o) => o.t != t || o.c != c;
}

/// the syllables where the two words part: (index, tone of a, tone of b); the first difference
(int, int, int) _parting(Word a, Word b) {
  final n = math.min(a.s.length, b.s.length);
  for (var i = 0; i < n; i++) {
    if (a.s[i].toLowerCase() != b.s[i].toLowerCase()) return (i, tone(a.s[i]), tone(b.s[i]));
  }
  return (0, a.s.isEmpty ? 0 : tone(a.s.first), b.s.isEmpty ? 0 : tone(b.s.first));
}

final _iniRe = RegExp(r'^(zh|ch|sh|[bpmfdtnlgkhjqxrzcsyw])');

/// the sounds that differ, as they are written (zh / z, an / ang)
(String, String) _sounds(CoachCause c, Word a, Word b) {
  final (i, _, _) = _parting(a, b);
  if (i >= a.s.length || i >= b.s.length) return ('', '');
  final x = bareSyl(a.s[i].toLowerCase()), y = bareSyl(b.s[i].toLowerCase());
  final ix = _iniRe.firstMatch(x)?.group(1) ?? '', iy = _iniRe.firstMatch(y)?.group(1) ?? '';
  return c == CoachCause.initial ? (ix, iy) : ('-${x.substring(ix.length)}', '-${y.substring(iy.length)}');
}

String _findingText(CoachCopy cc, CoachCase f) {
  final p = f.pairs.first;
  final (_, ta, tb) = _parting(p.a, p.b);
  final (sa, sb) = f.cause.sound && f.cause != CoachCause.tone ? _sounds(f.cause, p.a, p.b) : ('', '');
  return cc.finding(f.cause, ta: ta, tb: tb, a: sa, b: sb);
}

/// the two words of a finding side by side; a tap says the word
class _Pair extends StatelessWidget {
  final CoachPair pair;
  final CoachCause cause;
  const _Pair(this.pair, this.cause);
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final (_, ta, tb) = _parting(pair.a, pair.b);
    Widget side(Word w, int t, Color ink, Color bg) => Expanded(
      child: Press(
        onTap: app.canSpeak() ? () => speak(w.h) : null,
        scale: .97,
        label: '${w.h}, ${w.p}, ${app.m1(w)}',
        child: Container(
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(18)),
          child: Column(
            children: [
              SizedBox(
                height: 64,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    w.h,
                    textScaler: TextScaler.noScaling,
                    locale: const Locale('zh', 'CN'),
                    style: F.s(56, family: F.hz, w: FontWeight.w700, c: ink, h: 1.1),
                  ),
                ),
              ),
              if (cause == CoachCause.tone) ...[const SizedBox(height: 4), ToneLine(t, color: ink)],
              const SizedBox(height: 4),
              Text(w.p, textAlign: TextAlign.center, style: F.s(16, w: FontWeight.w800, c: p.fg)),
              Text(
                app.m1(w),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: F.s(14, c: p.soft, h: 1.3),
              ),
            ],
          ),
        ),
      ),
    );
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          side(pair.a, ta, p.good, p.sky.okBg),
          const SizedBox(width: 10),
          side(pair.b, tb, p.bad, p.sky.badBg),
        ],
      ),
    );
  }
}

/// Huhu in his round window
class _HuhuFace extends StatelessWidget {
  final double size;
  const _HuhuFace(this.size);
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: Th.of(context).p.sky.mint),
      child: ClipOval(
        child: Center(child: HuhuMascot(pose: HuhuPose.study, bct: app.bctMode, size: size * .92)),
      ),
    ),
  );
}

/// a row of a list card: a hanzi, a name with a line under it, what stands at its right
class _LRow extends StatelessWidget {
  final String? han;
  final String title;
  final String? sub, end;
  final bool last;
  const _LRow({this.han, required this.title, this.sub, this.end, this.last = false});
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final row = Container(
      constraints: const BoxConstraints(minHeight: 60),
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(border: last ? null : Border(bottom: BorderSide(color: p.line))),
      child: Row(
        children: [
          if (han != null) ...[HanMark(han!), const SizedBox(width: 13)],
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: F.s(16, w: FontWeight.w800, c: p.fg, h: 1.25)),
                if (sub != null) Text(sub!, style: F.s(13.5, c: p.soft, h: 1.35)),
              ],
            ),
          ),
          if (end != null) ...[const SizedBox(width: 10), Text(end!, style: F.s(14, c: p.soft))],
        ],
      ),
    );
    return MergeSemantics(child: row);
  }
}

class _Num extends StatelessWidget {
  final int n;
  const _Num(this.n);
  @override
  Widget build(BuildContext context) {
    final s = Th.of(context).p.sky;
    return Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: s.pc, shape: BoxShape.circle),
      child: Text('$n', textScaler: TextScaler.noScaling, style: F.s(14, w: FontWeight.w800, c: s.onPc, h: 1)),
    );
  }
}

class _Chip extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  const _Chip(this.text, this.onTap);
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    return Press(
      onTap: onTap,
      scale: .96,
      label: text,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: p.cardC,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: p.line),
        ),
        child: Center(widthFactor: 1, heightFactor: 1, child: Text(text, style: F.s(14.5, w: FontWeight.w700, c: p.fg))),
      ),
    );
  }
}

class _H extends StatelessWidget {
  final String text;
  const _H(this.text);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 20, 4, 9),
    child: Semantics(header: true, child: Text(text, style: F.s(14.5, w: FontWeight.w600, c: Th.of(context).p.soft))),
  );
}

/// a bar with a value at its right, and an upright mark where the safe line is
class _Skill extends StatelessWidget {
  final String name;
  final int value;
  final String? text;
  final Color? color;
  const _Skill(this.name, this.value, {this.text, this.color});
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final c = color ?? (value >= 60 ? p.good : p.bad);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(name, style: F.s(15, w: FontWeight.w700, c: p.fg))),
                Text(text ?? '$value%', style: F.s(15, w: FontWeight.w800, c: p.fg, feat: F.tab)),
              ],
            ),
            const SizedBox(height: 7),
            LayoutBuilder(
              builder: (context, bc) => SizedBox(
                height: 16,
                child: Stack(
                  children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 4,
                      child: FillBar(value: (value / 100).clamp(0.0, 1.0), color: c, track: p.fgA(.10), height: 8),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

extension on _LaoshiScreenState {
  // ---------------------------------------------------------------- the frame of every page
  Widget _page(BuildContext context, String title, List<Widget> children, {Widget? bottom}) {
    final mq = MediaQuery.of(context);
    final side = math.max(16.0, (mq.size.width - 640) / 2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            controller: _scroll,
            padding: EdgeInsets.fromLTRB(
              side,
              mq.padding.top + 10,
              side,
              bottom == null ? (lowRoom(context) ? 16 : mq.padding.bottom + 98) : 20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HuhuTourAnchor(
                  id: 'laoshi.header',
                  child: Capsule(
                    title: title,
                    onBack: () {
                      if (!_back()) app.go(app.backTarget());
                    },
                  ),
                ),
                const SizedBox(height: 12),
                ...children,
              ],
            ),
          ),
        ),
        if (bottom != null)
          BottomPaper(
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 640), child: bottom),
            ),
          ),
      ],
    );
  }

  Widget _main(BuildContext context, LaoshiSnapshot snap) {
    final th = Th.of(context);
    final p = th.p;
    final cc = CoachCopy(app.lang);
    final bct = _bct;
    final newbie = !bct && app.isNewbie();
    final light = !bct && LaoshiCoach.light(app);
    final done = newbie ? null : LaoshiCoach.doneToday(app, bct: bct);
    final any = newbie || light ? null : LaoshiCoach.find(app, bct: bct);
    // its round of today is over: the pair waits for tomorrow
    final found = any != null && LaoshiCoach.restsToday(app, any.cause, bct: bct) ? null : any;
    final track = found == null ? null : LaoshiCoach.trackOf(app, found.cause, bct: bct);
    final good = track != null && track.rounds.last.$2 * 5 >= track.rounds.last.$3 * 4 ? track.rounds.last : null;
    final gap = app.lm.sinceLast()?.gap ?? 0;
    // the exam's day and a rest day: something light at most, and the head says why
    final off = newbie ? null : LaoshiCoach.dayOff(app, bct: bct);
    final exam = bct ? LaoshiCoach.bctExamDays(app) : LaoshiCoach.examDays(app);
    final examName = bct ? 'BCT ${app.bctBook.toUpperCase()}' : 'HSK ${LaoshiCoach.ready(app).level}';
    final head = off == 'exam'
        ? cc.examToday(examName)
        : done != null && found == null
        ? cc.headDone(done.$1, done.$2)
        : off != null
        ? cc.headRest
        : found != null
        ? (good != null
              ? cc.headAgain(found.pairs.first.a.h, found.pairs.first.b.h, good.$2, good.$3)
              : _findingText(cc, found))
        : bct
        ? (snap.weakestBctTopic != null && app.bctInfo.seen > 0 ? cc.bctWeak(bctTopicName(snap.weakestBctTopic!, app.lang)) : cc.bctHead)
        : newbie
        ? cc.headNew
        : light
        ? (gap >= 2 && LaoshiEngine.energyOf(app) != LaoshiEnergy.tired ? cc.headBack(gap) : cc.headLight)
        : cc.headFew;
    // the head says what comes first of today's advice, and the exam when it is near
    final bctPlan = bct ? LaoshiCoach.bctPlan(app, snap) : null;
    final plan = newbie || light || off != null || done != null
        ? null
        : (bctPlan ?? LaoshiCoach.plan(app, snap, LaoshiCoach.minutesOf(app)));
    final first = plan?.parts.firstOrNull;
    final advice = first == null || exam == 0
        ? null
        : exam != null && exam <= 90
        ? cc.headExam(examName, exam, first)
        : first.kind == CoachPartKind.cause
        ? null
        : cc.headOf(first);
    final last = LaoshiCoach.lastResult(app, bct: bct);
    final rl = LaoshiCoach.ready(app).level;
    return _page(context, LaoshiCopy(app.lang).brand, [
      HuhuTourAnchor(
        id: 'laoshi.hero',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HuhuSays(advice ?? head),
            // the pair is a row of today's advice, its proof a tap away
            if (found != null && done != null && off == null) ...[
              Paper(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Pair(found.pairs.first, found.cause),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Text(cc.proofLine(found.n, found.total, found.days), style: F.s(14.5, c: p.fg, h: 1.4)),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: TextLink(cc.seeProof, onTap: () => _open(LaoshiView.proof)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ] else if (done != null && any != null && off == null) ...[
              Paper(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                child: _LRow(
                  han: '再',
                  title: cc.onceMore(any.pairs.first.a.h, any.pairs.first.b.h),
                  sub: cc.onceMoreD,
                  end: cc.tomorrow,
                  last: true,
                ),
              ),
              const SizedBox(height: 12),
            ] else if (done == null && !bct && !newbie && !light && (first == null || first.kind == CoachPartKind.lesson)) ...[
              Paper(child: Text(cc.fewLine, style: F.s(14.5, c: p.soft, h: 1.45))),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
      HuhuTourAnchor(
        id: 'laoshi.stage',
        child: newbie || (bctPlan != null && bctPlan.parts.isEmpty)
            ? _steps(context, snap, cc)
            : bctPlan != null
            ? _bctPractice(context, bctPlan, cc, again: done != null)
            : _practice(context, snap, cc, again: done != null),
      ),
      _H(cc.ask),
      HuhuTourAnchor(
        id: 'laoshi.tabs',
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (!bct && !newbie) ...[
              _Chip(cc.qForget, () => _open(LaoshiView.forget)),
              _Chip(cc.qReady(rl), () => _open(LaoshiView.ready)),
            ],
            if (bct) _Chip(app.dna.readyBct(app.bctBook.toUpperCase()), () => _open(LaoshiView.ready)),
            _Chip(bct || newbie ? cc.otherTrouble : cc.qMore, () => _counsel(snap)),
          ],
        ),
      ),
      const SizedBox(height: 14),
      CalmList([
        if (last != null)
          CalmRow(han: '验', title: cc.resultT, sub: cc.resultLine(last.cause, CoachTrack.pct(last.before)!, CoachTrack.pct(last.now)!)),
        CalmRow(han: '镜', title: cc.mirrorT, onTap: () => _open(LaoshiView.mirror)),
        CalmRow(han: '字', title: cc.wordsT, onTap: () => _open(LaoshiView.words)),
        CalmRow(han: '秘', title: cc.toolsT, onTap: () => _open(LaoshiView.tools)),
      ], indent: true),
    ]);
  }

  /// today's practice: its parts with their reasons, one button for all of them
  Widget _practice(BuildContext context, LaoshiSnapshot snap, CoachCopy cc, {bool again = false}) {
    final p = Th.of(context).p;
    final min = LaoshiCoach.minutesOf(app);
    final plan = LaoshiCoach.plan(app, snap, min);
    // everything of today is behind the learner
    if (plan.parts.isEmpty && (again || plan.light)) return const SizedBox();
    final tired = LaoshiEngine.energyOf(app) == LaoshiEnergy.tired;
    final big = MediaQuery.textScalerOf(context).scale(1) > 1.25;
    final pick = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SegPill(
          items: [for (final m in LaoshiCoach.minuteChoices) '$m'],
          selected: LaoshiCoach.minuteChoices.indexOf(min),
          height: 40,
          label: '${cc.today}, ${cc.minutes}',
          onSelect: (i) {
            Hx.tick();
            LaoshiCoach.setMinutes(app, LaoshiCoach.minuteChoices[i]);
          },
        ),
        const SizedBox(width: 8),
        Text(cc.minutes, style: F.s(14, c: p.soft)),
      ],
    );
    final title = Semantics(header: true, child: Text(again ? cc.moreToday : (plan.light ? cc.today : cc.adviceToday), style: F.s(18, w: FontWeight.w800, c: p.fg)));
    return Paper(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (plan.light)
            title
          else if (big) ...[
            title,
            const SizedBox(height: 8),
            FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: pick),
          ] else
            Row(children: [Expanded(child: title), pick]),
          const SizedBox(height: 4),
          for (final (i, x) in plan.parts.indexed)
            _row(
              cc,
              x,
              i == plan.parts.length - 1,
              onTap: x.kind == CoachPartKind.cause ? () => _open(LaoshiView.proof) : null,
            ),
          const SizedBox(height: 8),
          MainBtn(
            cc.start(plan.minutes),
            wide: true,
            radius: 28,
            big: true,
            fit: true,
            onTap: () {
              if (LaoshiCoach.start(app, plan)) return;
              final after = plan.after;
              if (after != null) openCoachPart(context, after, _runAction);
            },
          ),
          _energyLink(context, cc, tired: tired || plan.light),
        ],
      ),
    );
  }

  /// BCT: today's advice; each part opens on its own, the button opens the first
  Widget _bctPractice(BuildContext context, CoachPlan plan, CoachCopy cc, {bool again = false}) {
    final p = Th.of(context).p;
    void open(CoachPart x) => openCoachPart(context, x, _runAction);
    final first = plan.parts.first;
    return Paper(
      padding: EdgeInsets.fromLTRB(16, 14, 16, plan.light ? 6 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MergeSemantics(
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(again ? cc.moreToday : cc.today, style: F.s(20, w: FontWeight.w800, c: p.fg)),
                  ),
                ),
                Text(app.dna.totalMin(plan.parts.fold<int>(0, (a, x) => a + x.minutes)), style: F.s(16, c: p.soft, feat: F.tab)),
              ],
            ),
          ),
          const SizedBox(height: 4),
          for (final (i, x) in plan.parts.indexed)
            _row(cc, x, i == plan.parts.length - 1, onTap: x.kind == CoachPartKind.cause ? () => _open(LaoshiView.proof) : () => open(x)),
          const SizedBox(height: 8),
          GoBtn(label: app.dna.startWith(coachPartText(first).$2), wide: true, onTap: () => open(first)),
          if (plan.light) _energyLink(context, cc, tired: true),
        ],
      ),
    );
  }

  Widget _row(CoachCopy cc, CoachPart x, bool last, {VoidCallback? onTap}) {
    final (han, title, why) = coachPartText(x);
    return _Why(
      han: han,
      title: title,
      // large text: the reasons step aside, so the one button stays on the screen (a tap still opens the proof)
      sub: homeBig(context) ? '' : why,
      end: cc.min(x.minutes),
      bar: x.kind == CoachPartKind.weak ? x.weak!.pct : null,
      last: last,
      onTap: onTap,
    );
  }

  /// lighter today, or back to the usual amount
  Widget _energyLink(BuildContext context, CoachCopy cc, {required bool tired}) {
    final text = tired ? cc.normal : cc.lighter;
    return Center(
      child: Press(
        onTap: () => LaoshiEngine.setEnergy(app, tired ? LaoshiEnergy.fresh : LaoshiEnergy.tired),
        label: text,
        child: Hit48(Text(text, textAlign: TextAlign.center, style: F.s(14.5, w: FontWeight.w800, c: Th.of(context).acc))),
      ),
    );
  }

  /// a new learner: the steps in their order, the button opens the first that is not done
  Widget _steps(BuildContext context, LaoshiSnapshot snap, CoachCopy cc) {
    final p = Th.of(context).p;
    // only a little time: what fits in five minutes
    var spent = 0;
    final list = [
      for (final (i, x) in snap.steps.indexed)
        if (!_short || i == 0 || (spent += x.minutes) + snap.steps.first.minutes <= 5) x,
    ];
    final next = list.where((s) => !s.done).firstOrNull ?? list.firstOrNull;
    final total = list.fold<int>(0, (a, x) => a + x.minutes);
    return Paper(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MergeSemantics(
            child: Row(
              children: [
                Expanded(child: Semantics(header: true, child: Text(cc.today, style: F.s(20, w: FontWeight.w800, c: p.fg)))),
                Text(app.dna.totalMin(total), style: F.s(16, c: p.soft, feat: F.tab)),
              ],
            ),
          ),
          const SizedBox(height: 4),
          for (final (i, s) in list.indexed)
            _Why(
              han: _stepHan(s.action),
              title: s.title,
              sub: s.detail,
              end: s.done ? '✓' : cc.min(s.minutes),
              last: i == list.length - 1,
              onTap: () => _runAction(s.action, payload: s.payload, words: s.targetWords),
            ),
          if (next != null) ...[
            const SizedBox(height: 8),
            GoBtn(
              label: app.dna.startWith(next.title),
              wide: true,
              onTap: () => _runAction(next.action, payload: next.payload, words: next.targetWords),
            ),
          ],
          if (_short || total > 5)
            QuietLink(_short ? cc.normal : app.dna.onlyFive, onTap: () => _setShort(!_short))
          else
            const SizedBox(height: 8),
        ],
      ),
    );
  }

  static String _stepHan(LaoshiAction a) => switch (a) {
    LaoshiAction.bctReview || LaoshiAction.session || LaoshiAction.quick || LaoshiAction.preempt => '词',
    LaoshiAction.bctTopic || LaoshiAction.bctNew || LaoshiAction.leechDrill => '卡',
    LaoshiAction.bctTalk || LaoshiAction.dailyTalk => '谈',
    LaoshiAction.shadowBct || LaoshiAction.shadowHsk => '声',
    LaoshiAction.bctMock || LaoshiAction.exam || LaoshiAction.placement => '考',
    LaoshiAction.grammar => '语',
    LaoshiAction.writeSheet => '写',
    LaoshiAction.ear => '耳',
    _ => '学',
  };

  Widget _proof(BuildContext context, CoachCase f) {
    final p = Th.of(context).p;
    final th = Th.of(context);
    final cc = CoachCopy(app.lang);
    final rest = f.total - f.counts.values.fold<int>(0, (a, b) => a + b);
    final causes = f.counts.keys.toList()..sort((a, b) => f.counts[b]!.compareTo(f.counts[a]!));
    final tones = {
      for (final x in f.pairs) ...[_parting(x.a, x.b).$2, _parting(x.a, x.b).$3],
    }.where((t) => t > 0).take(3).toList();
    return _page(
      context,
      cc.proofT,
      [
        Paper(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(cc.wrongN(f.total, f.days), style: F.s(18, w: FontWeight.w800, c: p.fg)),
              const SizedBox(height: 4),
              for (final c in causes)
                _Skill(
                  cc.causeName(c),
                  (f.counts[c]! * 100 / f.total).round(),
                  text: '${f.counts[c]}',
                  color: c == f.cause ? p.bad : p.gold,
                ),
              if (rest > 0) _Skill(cc.otherWrong, (rest * 100 / f.total).round(), text: '$rest', color: p.soft),
            ],
          ),
        ),
        _H(cc.mixed),
        Paper(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
          child: Column(
            children: [
              for (final (i, x) in f.pairs.indexed)
                Container(
                  constraints: const BoxConstraints(minHeight: 60),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    border: i == f.pairs.length - 1 ? null : Border(bottom: BorderSide(color: p.line)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(text: x.a.h),
                                  TextSpan(text: '  ${cc.becomes}  ', style: F.s(14, c: p.soft)),
                                  TextSpan(text: x.b.h),
                                ],
                              ),
                              locale: const Locale('zh', 'CN'),
                              style: F.s(22, family: F.hz, w: FontWeight.w700, c: p.fg, h: 1.3),
                            ),
                            Text('${x.a.p} · ${x.b.p}, ${cc.times(x.n)}', style: F.s(14, c: p.soft, h: 1.35)),
                          ],
                        ),
                      ),
                      if (app.canSpeak()) ...[Spk(x.a.h, pinyin: x.a.p, size: 44), Spk(x.b.h, pinyin: x.b.p, size: 44)],
                    ],
                  ),
                ),
            ],
          ),
        ),
        _H(cc.how),
        Paper(
          child: f.cause == CoachCause.tone
              ? Column(
                  children: [
                    for (final (i, t) in tones.indexed)
                      Padding(
                        padding: EdgeInsets.only(top: i == 0 ? 0 : 12),
                        child: Row(
                          children: [
                            ToneLine(t, color: p.t(t), width: 64),
                            const SizedBox(width: 14),
                            Expanded(child: Text(cc.toneHow(t), style: F.s(15, c: p.fg, h: 1.45))),
                          ],
                        ),
                      ),
                  ],
                )
              : Text(f.cause.sound ? cc.soundHow : cc.shapeHow, style: F.s(15, c: p.fg, h: 1.5)),
        ),
      ],
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MainBtn(
            cc.trainPairs(f.pairs.length),
            wide: true,
            radius: 28,
            big: true,
            fit: true,
            onTap: () => _bct ? startBctCoach(f) : LaoshiCoach.startCause(app),
          ),
          Press(
            onTap: () {
              _back();
              LaoshiCoach.dismiss(app, f.cause, bct: _bct);
              app.toast(cc.notMineOk);
            },
            label: cc.notMine,
            child: Hit48(Text(cc.notMine, style: F.s(14.5, w: FontWeight.w800, c: th.acc))),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- answers
  Widget _answer(BuildContext context, LaoshiSnapshot snap, LaoshiView v) {
    final p = Th.of(context).p;
    final cc = CoachCopy(app.lang);
    late final String q, verdict, detail, advice;
    var body = <Widget>[];
    CounselPactKind? pact;
    VoidCallback? act;
    String? actL;
    switch (v) {
      case LaoshiView.forget:
        final f = LaoshiCoach.forget(app);
        final k = f.late >= math.max(12, f.words * .15) ? 0 : (f.fresh >= 60 ? 1 : (f.known >= 85 ? 2 : 3));
        q = cc.qForget;
        verdict = cc.forgetV(k);
        detail = cc.forgetD(k, f.known, f.late, f.fresh, f.words);
        body = [
          _LRow(title: cc.stillKnown, end: '${f.known}%'),
          _LRow(title: cc.pastDay, end: cc.words(f.late)),
          _LRow(title: cc.newWeek, end: cc.words(f.fresh), last: true),
        ];
        if (k == 2) {
          advice = cc.wordsD;
          act = () => _open(LaoshiView.words);
          actL = cc.wordsT;
        } else {
          pact = CounselPactKind.recovery;
          advice = cc.advCalm;
        }
      default:
        final f = LaoshiCoach.five(app, snap);
        q = cc.qFive;
        verdict = cc.fiveV(f.needs <= f.fits * .6 ? 0 : (f.needs <= f.fits ? 1 : 2));
        detail = cc.fiveD(f.fits, f.needs);
        final most = math.max(1, math.max(f.fits, f.needs));
        body = [
          _Skill(cc.fits, (f.fits * 100 / most).round(), text: cc.qs(f.fits), color: p.good),
          _Skill(cc.needs, (f.needs * 100 / most).round(), text: cc.qs(f.needs), color: f.needs > f.fits ? p.bad : p.gold),
        ];
        advice = cc.fiveAdv;
        act = () {
          LaoshiCoach.setMinutes(app, 5);
          app.toast(cc.used);
          _toMain();
        };
        actL = cc.useFive;
    }
    return _calmPage(
      context,
      q,
      [
        HuhuSays(verdict),
        Paper(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (detail.isNotEmpty) Text(detail, style: F.s(17, c: p.fg, h: 1.45)),
              const SizedBox(height: 6),
              ...body,
            ],
          ),
        ),
        if (pact != null) CalmH(cc.adviceT) else const SizedBox(height: 12),
        Paper(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Text(advice, style: F.s(17, c: p.fg, h: 1.45)),
        ),
      ],
      bottom: BottomAct(
        label: actL ?? cc.use,
        onTap:
            act ??
            () {
              LaoshiCounsel.setPact(app, pact!, v.name);
              app.toast(cc.used);
              _toMain();
            },
        link: app.dna.askOther,
        onLink: () => _askOther(context, snap, v),
      ),
    );
  }

  /// the other questions, one tap away
  void _askOther(BuildContext context, LaoshiSnapshot snap, LaoshiView v) {
    final cc = CoachCopy(app.lang);
    final rd = LaoshiCoach.ready(app);
    openSheet(context, name: 'askother', (c) {
      Widget row(String text, VoidCallback onTap) => CalmRow(
        title: text,
        onTap: () {
          Navigator.of(c).pop();
          onTap();
        },
      );
      return SheetBody(
        title: cc.ask,
        children: [
          CalmList([
            if (v != LaoshiView.ready) row(_bct ? app.dna.readyBct(app.bctBook.toUpperCase()) : cc.qReady(rd.level), () => _open(LaoshiView.ready)),
            if (!_bct && v != LaoshiView.forget) row(cc.qForget, () => _open(LaoshiView.forget)),
            if (!_bct && v != LaoshiView.five) row(cc.qFive, () => _open(LaoshiView.five)),
            row(cc.otherTrouble, () => _counsel(snap)),
          ]),
        ],
      );
    });
  }

  /// ready for the exam? The answer, how far it is, then three steps in their order (mock n7)
  Widget _ready(BuildContext context, LaoshiSnapshot snap) {
    final th = Th.of(context);
    final p = th.p;
    final cc = CoachCopy(app.lang), d = app.dna;
    final bct = _bct;
    final book = app.bctBook.toUpperCase();
    final rd = LaoshiCoach.ready(app);
    final days = bct ? LaoshiCoach.bctExamDays(app) : LaoshiCoach.examDays(app);
    final min = math.max(5, app.lm.plan().minutes);

    /// the exam's own words, and the level under it that has to stand first
    int pct(int l) => (((app.realmStage(l)?.share ?? 0) * 100).round()).clamp(0, 100);
    final info = app.bctInfo;
    final own = bct
        ? (100 * (app.bctBook == 'b' ? info.solidB : info.solidA) / math.max(1, app.bctBook == 'b' ? info.totalB : info.totalA)).round()
        : pct(rd.level);
    final under = !bct && rd.level > 1 ? pct(rd.level - 1) : 100;
    final base = under < 80;
    final ok = bct ? own >= 60 : rd.read >= 60 && rd.write >= 60 && rd.listen >= 60;
    // the chapters still open at the exam's level, spread over the days that are left before the two papers
    final chs = bct ? const <SyllabusChapter>[] : SyllabusEngine.chaptersFor(app, rd.level);
    final open = chs.where((c) => !LessonMarks.finished(app, c.id)).toList();
    final room = days == null ? 0 : math.max(1, days - 14);
    final next = open.firstOrNull;
    final steps = <(String, String, VoidCallback)>[
      if (bct) ...[
        (d.wordsOf('BCT $book'), d.minADay(min), () => _runAction(LaoshiAction.bctReview)),
        (d.talkClientT, LaoshiCopy(app.lang).scrollTitle('bct_talk'), () => _runAction(LaoshiAction.bctTalk)),
      ] else ...[
        if (base) (d.finishLevel(rd.level - 1), d.minADay(min), () => _runAction(LaoshiAction.session)),
        if (next != null)
          (
            d.goChapter(rd.level),
            days == null || room ~/ open.length < 1 ? d.chaptersLeft(open.length) : d.oneChapter(room ~/ open.length),
            () => LessonNav.open(app, next.id),
          )
        else if (!base)
          (d.finishLevel(rd.level), d.minADay(min), () => _runAction(LaoshiAction.session)),
      ],
      (d.twoPapers, d.twoPapersD, () => app.startPaper(bct ? (app.bctBook == 'b' ? 102 : 101) : math.min(6, rd.level))),
    ];
    final shown = base ? under : own;
    final shownText = bct
        ? d.bctShare(book, own)
        : base
        ? d.levelNow(rd.level - 1, under)
        : d.levelGood(rd.level, own);
    return _calmPage(
      context,
      bct ? d.readyBct(book) : cc.qReady(rd.level),
      [
        HuhuSays(cc.readyV(ok, days)),
        Paper(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (days != null)
                MergeSemantics(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('$days', textScaler: TextScaler.noScaling, style: F.s(46, w: FontWeight.w800, c: p.fg, h: 1.05, ls: -1.4, feat: F.tab)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text(d.daysToExam, textAlign: TextAlign.right, style: F.s(16, c: p.soft)),
                        ),
                      ),
                    ],
                  ),
                )
              else
                Text(d.noExamDate, style: F.s(17, w: FontWeight.w700, c: p.fg)),
              const SizedBox(height: 10),
              FillBar(value: shown / 100, color: th.acc, height: 10),
              const SizedBox(height: 10),
              Text(shownText, style: F.s(16, c: p.soft, h: 1.4)),
            ],
          ),
        ),
        CalmH(d.inOrder),
        CalmList([
          for (final (i, (title, sub, go)) in steps.indexed)
            Press(
              onTap: go,
              scale: .985,
              label: '${i + 1}. $title, $sub',
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 13, 16, 13),
                child: Row(
                  children: [
                    _Num(i + 1),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: F.s(17, w: FontWeight.w700, c: p.fg, h: 1.3)),
                          Text(sub, style: F.s(16, c: p.soft, h: 1.35)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ]),
      ],
      bottom: BottomAct(label: d.startStep1, onTap: steps.first.$3, link: d.askOther, onLink: () => _askOther(context, snap, LaoshiView.ready)),
    );
  }

  void _counsel(LaoshiSnapshot snap) => openLaoshiCounseling(
    context,
    snap: snap,
    onRun: _runAction,
    onChanged: () => app.changed(),
  );
}

/// the pairs of a BCT finding, on the BCT study screen
void startBctCoach(CoachCase found) {
  app.setStudy('bct');
  app.bctPendingCoach = found;
  app.go('home');
}

/// opens what comes after the questions: a lesson, its revisit or its missed questions, a pattern's page, or the step
/// agreed on
void openCoachPart(BuildContext context, CoachPart x, Future<void> Function(LaoshiAction, {String? payload, List<Word> words}) run) {
  switch (x.kind) {
    case CoachPartKind.cause:
      // HSK asks its pairs inside the round; this is BCT's
      startBctCoach(x.found!);
    case CoachPartKind.weak:
      app.setStudy('bct');
      app.bctPendingWeak = x.weak!.q;
      app.go('home');
    case CoachPartKind.lesson:
      final ch = SyllabusEngine.activeSnapshot(app).hskChapter;
      if (ch != null) LessonNav.open(app, ch.id);
    case CoachPartKind.revisit:
      LessonNav.open(app, x.chapter, revisit: true);
    case CoachPartKind.missed:
      LessonNav.open(app, x.chapter, review: true);
    case CoachPartKind.gram:
      app.setStudy('hsk');
      app.gramLevel = x.gram!.p.l;
      app.gramPoint = x.gram!.p.id;
      app.go('grammar');
    default:
      final s = x.step;
      if (s != null) run(s.action, payload: s.payload, words: s.targetWords);
  }
}

/// a part of today's advice in words: its sign, what to do, why
(String, String, String) coachPartText(CoachPart x) {
  final cc = CoachCopy(app.lang);
  String chapter() => lessonChapter(app, x.chapter)?.titleOf(app.lang) ?? '';
  switch (x.kind) {
    case CoachPartKind.cause:
      final found = x.found!;
      final pair = found.pairs.first;
      return (
        found.cause.sound ? '音' : '形',
        cc.tellApart(pair.a.h, pair.b.h),
        found.way == 1 ? cc.whyOther : cc.whyPair(found.cause, pair),
      );
    case CoachPartKind.weak:
      final w = x.weak!;
      final han = switch (w.q) {
        'l' => '听',
        'c' => '句',
        'f' => '写',
        't' => '读',
        _ => '词',
      };
      return (han, cc.train(w.q), cc.whyWeak(w.pct, w.sims));
    case CoachPartKind.easy:
      return ('词', cc.review(x.words), cc.easyWhy);
    case CoachPartKind.due:
      final why = x.heavyDay > 0
          ? cc.whyHeavy(
              cc.day(AdvStats.isoWeekdayOf(app.memo('advStats', () => AdvStats.compute(app.lm)).todayEpochDay + x.heavyDay)),
              x.heavyN,
            )
          : (x.soon ? cc.whySoon : cc.whyDue);
      return ('词', cc.review(x.words), why);
    case CoachPartKind.gram:
      return (x.gram!.han, cc.pattern(x.gram!.han == '法' ? x.gram!.p.zh : x.gram!.han), cc.whyGram(x.gram!.wrong, x.gram!.asked));
    case CoachPartKind.revisit:
      return ('回', cc.revisitT(chapter()), cc.whyRevisit);
    case CoachPartKind.missed:
      return (x.lines >= x.words ? '说' : '回', cc.missedT(x.words, x.lines), cc.whyMissed(x.words, x.lines));
    case CoachPartKind.lesson:
      return ('课', cc.goOn(SyllabusEngine.activeSnapshot(app).hskChapter?.titleOf(app.lang) ?? ''), cc.whyLesson);
    case CoachPartKind.step:
      return ('学', x.step!.title, x.step!.detail);
  }
}

/// one piece of advice: its sign, what to do and for how long, why; [bar] = a result in % against the 60 % mark
class _Why extends StatelessWidget {
  final String han, title, sub, end;
  final int? bar;
  final bool last;
  final VoidCallback? onTap;
  const _Why({required this.han, required this.title, required this.sub, required this.end, this.bar, this.last = false, this.onTap});
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final b = bar;
    final body = Container(
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: last ? null : BoxDecoration(border: Border(bottom: BorderSide(color: p.line))),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: p.sky.pc, borderRadius: BorderRadius.circular(13)),
              child: Text(
                han,
                textScaler: TextScaler.noScaling,
                locale: const Locale('zh', 'CN'),
                style: F.s(han.length > 1 ? 16 : 21, family: F.hz, w: FontWeight.w700, c: p.sky.onPc, h: 1.1),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: Text(title, style: F.s(16.5, w: FontWeight.w800, c: p.fg, h: 1.25))),
                    const SizedBox(width: 10),
                    Text(end, style: F.s(14, c: p.soft, h: 1.45)),
                    if (sub.isEmpty && onTap != null) ...[const SizedBox(width: 6), Icon2(I.chevRight, size: 17, color: p.soft)],
                  ],
                ),
                if (sub.isNotEmpty) const SizedBox(height: 2),
                if (sub.isNotEmpty) Row(
                  children: [
                    Expanded(child: Text(sub, style: F.s(14.5, c: p.soft, h: 1.4))),
                    if (onTap != null) Icon2(I.chevRight, size: 17, color: p.soft),
                  ],
                ),
                if (b != null) ...[
                  const SizedBox(height: 7),
                  LayoutBuilder(
                    builder: (context, bc) => SizedBox(
                      height: 14,
                      child: Stack(
                        children: [
                          Positioned(
                            left: 0,
                            right: 0,
                            top: 4,
                            child: FillBar(value: (b / 100).clamp(0.0, 1.0), color: p.bad, track: p.fgA(.10), height: 6),
                          ),
                          Positioned(left: bc.maxWidth * .6 - 1, top: 0, bottom: 0, child: Container(width: 2, color: p.fg)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Align(
                    alignment: const Alignment(.35, 0),
                    child: Text(CoachCopy(app.lang).safeMark, style: F.s(13, c: p.soft)),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return MergeSemantics(child: body);
    return Press(onTap: onTap, scale: .985, label: '$title, $end, $sub', child: body);
  }
}

/// the end of a round Laoshi put together: did it help, what was reviewed, what comes next
class LaoshiDone extends StatelessWidget {
  final Run r;
  const LaoshiDone(this.r, {super.key});

  @override
  Widget build(BuildContext context) {
    app.runner.close();
    final p = Th.of(context).p;
    final cc = CoachCopy(app.lang);
    final x = LaoshiCoach.finish(app, r);
    final mq = MediaQuery.of(context);
    final side = math.max(16.0, (mq.size.width - 640) / 2);
    final snap = LaoshiEngine.compute(app, bctMode: false);
    final dueNext = snap.forecast7.length > 1 ? snap.forecast7[1] : 0;
    final pair = x.pairs.firstOrNull;
    final after = x.after;
    final afterT = after == null ? null : coachPartText(after).$2;
    Widget dots(String name, (int, int) v) => MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Row(
          children: [
            Expanded(
              flex: 4,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(name, maxLines: 1, style: F.s(15, c: p.fg)),
              ),
            ),
            Expanded(
              flex: 6,
              child: ExcludeSemantics(
                child: Wrap(
                  spacing: 5,
                  runSpacing: 5,
                  children: [
                    for (var i = 0; i < math.min(20, v.$2); i++)
                      Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i < v.$1 ? p.good : null,
                          border: i < v.$1 ? null : Border.all(color: p.soft, width: 1.5),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(cc.of(v.$1, v.$2), style: F.s(15, w: FontWeight.w800, c: p.fg)),
          ],
        ),
      ),
    );
    final next = <Widget>[
      if (x.cause != null && pair != null)
        x.solved
            ? _LRow(han: '验', title: cc.recheck, sub: cc.recheckD, end: cc.inWeek)
            : _LRow(
                han: '再',
                title: cc.onceMore(pair.a.h, pair.b.h),
                sub: x.changed ? cc.otherWayD : (x.worse ? cc.worseD : cc.onceMoreD),
                end: cc.tomorrow,
              ),
      if (dueNext > 0) _LRow(han: '词', title: cc.review(dueNext), sub: cc.dueTomorrowD, end: cc.tomorrow, last: true),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(side, mq.padding.top + 28, side, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CustomPaint(
                  painter: PaperLight(p.bg),
                  child: Column(
                    children: [
                      const _HuhuFace(112),
                      const SizedBox(height: 12),
                      Semantics(
                        header: true,
                        liveRegion: true,
                        child: Text(
                          cc.doneOf(x),
                          textAlign: TextAlign.center,
                          style: F.s(25, w: FontWeight.w800, c: p.fg, h: 1.25),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(cc.doneSub(x.minutes), textAlign: TextAlign.center, style: F.s(15, c: p.soft)),
                      const SizedBox(height: 18),
                    ],
                  ),
                ),
                if (x.cause != null && pair != null)
                  Paper(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          cc.tellApart(pair.a.h, pair.b.h),
                          locale: const Locale('zh', 'CN'),
                          style: F.s(17, w: FontWeight.w800, c: p.fg),
                        ),
                        if (x.before.$2 > 0) dots(cc.before, x.before),
                        dots(cc.now, x.today),
                      ],
                    ),
                  ),
                if (x.weakQ != null) ...[
                  const SizedBox(height: 12),
                  Paper(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(cc.train(x.weakQ!), style: F.s(17, w: FontWeight.w800, c: p.fg)),
                        dots(cc.now, x.weak),
                      ],
                    ),
                  ),
                ],
                if (x.due > 0) ...[
                  const SizedBox(height: 12),
                  Paper(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                    child: _LRow(
                      han: '词',
                      title: cc.reviewed(x.due),
                      sub: cc.reviewedD(x.dueRight, x.missed?.h),
                      last: true,
                    ),
                  ),
                ],
                if (next.isNotEmpty) ...[
                  _H(cc.nextT),
                  Paper(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2), child: Column(children: next)),
                ],
              ],
            ),
          ),
        ),
        BottomPaper(
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  MainBtn(
                    afterT ?? cc.finish,
                    wide: true,
                    radius: 28,
                    big: true,
                    fit: true,
                    onTap: () {
                      if (after == null) {
                        app.go('laoshi');
                      } else {
                        openCoachPart(context, after, runLaoshiAction);
                      }
                    },
                  ),
                  if (after != null)
                    Press(
                      onTap: () => app.go('laoshi'),
                      label: cc.finish,
                      child: Hit48(Text(cc.finish, style: F.s(14.5, w: FontWeight.w800, c: Th.of(context).acc))),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
