/// Home (27 Dec 2026): what the scene of home_scene.dart holds. The chapter of now, its lesson and what waits to be
/// asked again on the ground; the day's words and the four practices on the sheet. Every state of it: a lesson under
/// way, all chapters done, a breakthrough open, the words done, a rest day, a learner on the first day.
///
/// Pull the page down: 学而时习之 appears; past 84 dp a tick and a toast. Let go: it springs back with the finger's speed.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';


import '../app/app.dart';
import '../app/first_steps.dart';
import '../app/haptics.dart';
import '../app/laoshi_i18n.dart';
import '../app/lesson.dart' show LessonMarks, LessonNav, ReviewQueue;
import '../app/syllabus.dart';
import '../app/syllabus_i18n.dart';
import '../i18n/l10.dart';
import 'flight.dart';
import 'glass.dart';
import 'icons.dart';
import 'kit.dart';
import 'live.dart' show lowRoom;
import 'motion.dart';
import 'orb.dart';
import 'sky.dart';
import 'stage.dart';
import 'splash.dart';
import 'calm_kit.dart' show CalmList, CalmRow, GroundZone;
import 'flat.dart';
import 'home_scene.dart';
import '../engine/learn.dart' show Plan;
import 'sheet.dart' show SheetBody, openSheet;
import 'level_end.dart' show levelEnd;
import 'syllabus_screen.dart' show launchSyllabusNextStep;
import 'lesson.dart' show lessonChapter;
import 'lesson/chapter_sheet.dart' show lessonCta, lessonNext;
import 'lesson/common.dart' show lessonCanHear, lessonCanShowItem, lessonCanTalk;
import 'theme.dart';
import 'world_shift.dart';
import 'exam_date.dart';
import 'huhu_tour_overlay.dart';

class Home14 extends StatefulWidget {
  /// tablets: the column at most this wide (centred)
  final double maxW;
  const Home14({super.key, this.maxW = double.infinity});
  @override
  State<Home14> createState() => _Home14State();
}

class _Home14State extends State<Home14> {
  final _scroll = ScrollController();
  bool _ticked = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _pullStart(DragStartDetails d) => _ticked = false;

  void _pullUpdate(DragUpdateDetails d) {
    final raw = sky.pull.value / .72 + d.delta.dy;
    // follows 1:1 at first, then harder (rubber), never up past the rest
    final p = raw <= 0 ? 0.0 : rubber(raw, 220, k: .9);
    sky.pull.jump(p);
    if (!_ticked && p > 84) {
      _ticked = true;
      Hx.tick();
      app.toast(app.t.pullToast);
    }
  }

  void _pullEnd(DragEndDetails d) {
    sky.pull.to(0, Spr.bounce, v: d.velocity.pixelsPerSecond.dy * .4, calm: calmOf(context));
  }

  /// a page taller than the screen scrolls first; the pull is for one that fits
  bool get _fits => !_scroll.hasClients || _scroll.position.maxScrollExtent <= .5;

  @override
  Widget build(BuildContext context) {
    Th.of(context);
    final mq = MediaQuery.of(context);
    final short = mq.size.height - mq.padding.vertical < 720;
    final t = app.t;
    final snap = SyllabusEngine.activeSnapshot(app);
    final part = app.dayPart();
    final rest = !app.isNewbie() && app.memo('plan', () => app.lm.plan()).rest;
    final greeting = app.isNewbie() && snap.inStage0 ? app.flat.welcome : rest ? app.flat.rest : '${L10.text(t.greetP[part])}!';
    final no = snap.inStage0 ? snap.stage0Done + 1 : snap.levelDone ? snap.chaptersTotal : _chapterNo(snap);
    final of = snap.inStage0 ? SyllabusEngine.stage0Total : snap.chaptersTotal;
    final ground = _Ground(short: short);
    final sheet = [
      Rise(3, child: _WordsCard(short: short)),
      const SizedBox(height: 8),
      HuhuTourAnchor(id: 'home.tiles', child: Rise(3, child: const _Tiles())),
    ];
    if (lowRoom(context)) {
      return LowHome(
        scene: (w) => HomeSceneBox(no: no, of: of, greeting: greeting, orb: (d) => _HomeOrb(size: d)),
        ground: ground,
        sheet: sheet,
      );
    }
    final page = HomeScene(
      controller: _scroll,
      maxW: widget.maxW,
      no: no,
      of: of,
      orb: (d) => _HomeOrb(size: d),
      greeting: greeting,
      ground: ground,
      sheet: sheet,
    );
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onVerticalDragStart: _pullStart,
      onVerticalDragUpdate: (d) => _fits ? _pullUpdate(d) : null,
      onVerticalDragEnd: _pullEnd,
      child: ValueListenableBuilder<double>(
        valueListenable: sky.pull,
        builder: (c, pull, child) => Transform.translate(offset: Offset(0, pull * .72), child: child),
        child: page,
      ),
    );
  }

  static int _chapterNo(ActivePathSnapshot s) => int.tryParse(RegExp(r'\d+').firstMatch(s.chapterTag)?.group(0) ?? '') ?? s.chaptersDone + 1;
}

// ---------------------------------------------------------------- a phone lying down
/// Home on a phone lying down (HSK and BCT): the scenery fills the left half, the ground and the sheet the right one,
/// which scrolls on its own; nothing under the tab bar
class LowHome extends StatelessWidget {
  final Widget Function(double w) scene;
  final Widget ground;
  final List<Widget> sheet;
  const LowHome({super.key, required this.scene, required this.ground, required this.sheet});

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final p = Th.pal(context);
    final w = mq.size.width, left = (w * .46).roundToDouble();
    final padR = math.max(20.0, mq.padding.right + 8);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: left,
          child: MediaQuery(
            data: mq.copyWith(size: Size(left, mq.size.height - 58), padding: mq.padding.copyWith(right: 0)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: scene(left)),
                // the tab bar's own room
                SizedBox(height: 58 + mq.padding.bottom, child: ColoredBox(color: p.bg)),
              ],
            ),
          ),
        ),
        Expanded(
          child: ColoredBox(
            color: p.bg,
            child: MediaQuery(
              data: mq.copyWith(size: Size(w - left, mq.size.height)),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ColoredBox(
                      color: p.sky.ground,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20, mq.padding.top + 14, padR, 14),
                        child: GroundZone(child: ground),
                      ),
                    ),
                    ColoredBox(
                      color: p.sky.ground,
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: p.bg, borderRadius: const BorderRadius.vertical(top: Radius.circular(24))),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(14, 12, padR - 6, mq.padding.bottom + 16),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: sheet),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Home with large text on an upright phone: fewer words, a smaller sun
bool homeBig(BuildContext context) => MediaQuery.textScalerOf(context).scale(1) > 1.25 && !lowRoom(context);

/// HSK | BCT: a lens on a spring that can also be dragged
/// BCT A or B, beside the world switch: the card, the tiles, the map and the practice follow it
class BctLevelSwitch extends StatelessWidget {
  /// a page that keeps its own choice; none = the app's (Home, the map)
  final String? book;
  final ValueChanged<String>? onPick;

  /// without the word "Level" before it
  final bool bare;
  const BctLevelSwitch({super.key, this.book, this.onPick, this.bare = false});
  @override
  Widget build(BuildContext context) {
    // Th.of: a change of the app (the level) builds it again under the const head
    final pk = skyInkOf(context);
    // a very narrow phone: the word would stand on the sun, and A | B says it alone (as in the city)
    final word = !bare && MediaQuery.sizeOf(context).width >= 350 && !lowRoom(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (word) ExcludeSemantics(
          child: Compact(max: 1.2, child: Text(app.calm.level, style: F.s(14, w: FontWeight.w700, c: pk.fg))),
        ),
        if (word) const SizedBox(width: 8),
        SegPill(
          items: const ['A', 'B'],
          selected: (book ?? app.bctBook) == 'b' ? 1 : 0,
          height: 36,
          onSky: true,
          label: app.t.bwBookL,
          onSelect: (i) {
            Hx.tick();
            (onPick ?? app.setBctBook)(i == 1 ? 'b' : 'a');
          },
        ),
      ],
    );
  }
}

class WorldSwitch extends StatefulWidget {
  final bool bct;
  const WorldSwitch({super.key, required this.bct});
  @override
  State<WorldSwitch> createState() => _WorldSwitchState();
}

class _WorldSwitchState extends State<WorldSwitch> with SingleTickerProviderStateMixin {
  late final AnimationController _x = AnimationController.unbounded(vsync: this, value: widget.bct ? 1 : 0);
  static const segW = 50.0;

  @override
  void didUpdateWidget(WorldSwitch o) {
    super.didUpdateWidget(o);
    if (o.bct != widget.bct && !_x.isAnimating) springTo(_x, widget.bct ? 1 : 0, Spr.lens, calm: calmOf(context));
  }

  @override
  void dispose() {
    _x.dispose();
    super.dispose();
  }

  void _pick(bool bct) {
    springTo(_x, bct ? 1 : 0, Spr.lens, calm: calmOf(context));
    // the whole screen changes world behind a wall of mist
    if (bct != app.bctMode) WorldShift.go(context, bct);
  }

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p.paper ?? th.p;
    // audit 14 Dec: the switch stays 44 dp to look at; a band above and below takes a finger that lands just
    // off it, so each half has a 48 dp finger area
    // QA retest 15 Dec: TalkBack gets each half as one 48 dp tall node laid over the switch, band included
    final halves = [
      for (final (i, l) in [(0, 'HSK'), (1, 'BCT')])
        Positioned(
          left: 4 + i * segW,
          width: segW,
          top: 0,
          bottom: 0,
          // semantics only: an empty box takes no touch
          child: Semantics(
            button: true,
            selected: (i == 1) == widget.bct,
            label: l,
            onTap: () => _pick(i == 1),
            child: const SizedBox.expand(),
          ),
        ),
    ];
    return NoPager(
      child: Semantics(
        container: true,
        label: app.t.worldL,
        child: Stack(
          children: [
            GestureDetector(
              behavior: HitTestBehavior.translucent,
              excludeFromSemantics: true,
              onTapUp: (d) {
                final x = d.localPosition.dx - 4;
                if (x >= 0 && x <= segW * 2) _pick(x > segW);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: ExcludeSemantics(
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(color: p.cardC, borderRadius: BorderRadius.circular(22)),
                    child: GestureDetector(
                      onHorizontalDragUpdate: (d) => _x.value = (_x.value + d.delta.dx / segW).clamp(-.15, 1.15),
                      onHorizontalDragEnd: (d) {
                        final v = d.velocity.pixelsPerSecond.dx / segW;
                        final to = (_x.value + v * .12).round().clamp(0, 1) == 1;
                        _pick(to);
                      },
                      child: SizedBox(
                        width: segW * 2,
                        child: Stack(
                          children: [
                            AnimatedBuilder(
                              animation: _x,
                              builder: (c, _) => Positioned(
                                left: _x.value.clamp(-.15, 1.15) * segW,
                                top: 0,
                                bottom: 0,
                                width: segW,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: p.pick,
                                    borderRadius: BorderRadius.circular(19),
                                  ),
                                ),
                              ),
                            ),
                            Row(
                              children: [
                                for (final (i, l) in [(0, 'HSK'), (1, 'BCT')])
                                  Expanded(
                                    child: Press(
                                      onTap: () => _pick(i == 1),
                                      scale: .94,
                                      selected: (i == 1) == widget.bct,
                                      label: l,
                                      child: Center(
                                        child: AnimatedBuilder(
                                          animation: _x,
                                          builder: (c, _) {
                                            final on = 1 - (_x.value - i).abs().clamp(0.0, 1.0);
                                            return Text(
                                              l,
                                              textScaler: TextScaler.noScaling,
                                              style: F.s(15, w: FontWeight.w700, c: Color.lerp(p.fg, p.onPick, on)),
                                            );
                                          },
                                        ),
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
              ),
            ),
            ...halves,
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- the orb where the sun was
class _HomeOrb extends StatelessWidget {
  final double size;
  const _HomeOrb({required this.size});
  @override
  Widget build(BuildContext context) {
    final r = app.lm.realm();
    final stage = app.realmStage(r)?.i ?? 0;
    final n = r == 0 ? 16 : 150;
    final t = app.t;
    return NoPager(
      child: Builder(
        // the box the flight starts from is the orb's own; it is hidden here while its copy is on the way
        builder: (c) => ValueListenableBuilder<double?>(
          valueListenable: Flight.t,
          builder: (c, v, child) => Opacity(opacity: v == null ? 1 : 0, child: child),
          child: WordOrb(
            count: n,
            home: true,
            realm: r,
            stage: stage,
            semanticsLabel: '${LaoshiCopy(app.lang).orbSemantics}, ${t.orbL(app.fmt(n))}',
            onTap: () => Flight.orbToLaoshi(c, realm: r, stage: stage, count: n),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- the ground: the chapter and its one button
class _Ground extends StatelessWidget {
  final bool short;
  const _Ground({required this.short});
  @override
  Widget build(BuildContext context) {
    final t = app.t;
    final f = app.flat;
    final copy = SyllabusCopy(app.lang);
    final snap = SyllabusEngine.activeSnapshot(app);
    void go() => launchSyllabusNextStep(context);

    // a new learner: one clear way in, the test as a quiet line (someone who told the welcome their level goes on to
    // that level's chapter, like anybody else)
    if (app.isNewbie() && snap.inStage0) {
      final d = app.dna;
      final at = SyllabusEngine.stage0Flags(app).indexWhere((x) => !x);
      final (name, can) = app.first.lesson(at < 0 ? 0 : at);
      return HomeGround(
        short: short,
        meta: f.lessonOf((at < 0 ? 0 : at) + 1, SyllabusEngine.stage0Total),
        aside: f.studied,
        asideLabel: '${d.studiedT} ${d.studiedD}',
        onAside: () => app.go('placement'),
        title: name,
        line: can,
        segs: SyllabusEngine.stage0Total,
        done: snap.stage0Done,
        cta: snap.stage0Done == 0 ? d.startZero : t.next,
        onGo: go,
      );
    }

    final P = app.memo('plan', () => app.lm.plan());
    final todo = !P.rest && P.newToday + P.revToday > 0;
    app.syncWidget(todo ? app.flat.waiting(P.revToday + P.newToday) : t.planDone);
    app.syncReminder();

    // the goal: the exam's countdown, else the goal itself; a tap opens it
    final ex = examPill(context);
    final gs = ex?.text ?? app.goalChip();
    final gl = ex == null ? gs : '$gs · ${app.goalChip()}';
    void goal() => app.openGoal?.call(context, false);

    // the chapter's guided lesson, or the end of the level: the ground's button. The day's words have their own row
    // under it (audit, 24 Dec 2026: with the lesson alone nobody was led to the words that fade)
    final lessonCh = lessonNext(app, snap);
    final wordsOnly = lessonCh == null && !snap.levelDone && snap.nextKind == NextPillarKind.words;

    // the lesson's six stages are what the bar and the line count; the pillars only when no lesson is under way
    final segs = lessonCh != null ? LessonMarks.stages : snap.pillarsTotal;
    final segsDone = lessonCh != null
        ? [for (var k = 0; k < segs; k++) if (LessonMarks.passedStages(app, lessonCh.id) & (1 << k) != 0) k].length
        : snap.pillarsDone;
    // a revisit and the review queue's round of the day; with both one line opens the choice
    final rvId = LessonMarks.dueRevisit(app);
    final rvCh = rvId == null ? null : lessonChapter(app, rvId);
    final rqId = ReviewQueue.nextChapter(app, talk: lessonCanTalk(), hear: lessonCanHear(), canShow: lessonCanShowItem);
    final rqCh = rqId == null ? null : lessonChapter(app, rqId);
    final rqN = rqCh == null ? 0 : ReviewQueue.nextRound(app, talk: lessonCanTalk(), hear: lessonCanHear(), canShow: lessonCanShowItem, bct: rqCh.id.startsWith('b')).$1;
    final both = rvCh != null && rqCh != null;
    final due = rvCh != null || rqCh != null;
    // every chapter of the level finished: how far the next level is, and what to do about it
    final end = !snap.isBct && snap.levelDone ? levelEnd() : null;
    final ctaLabel = end != null ? end.cta : lessonCh != null ? lessonCta(app, lessonCh.id).$1 : switch (snap.nextKind) {
      NextPillarKind.stage0 => copy.ctaStage0(snap.stage0Done + 1),
      NextPillarKind.words => copy.ctaWords(snap.chapterTag, P.newToday, P.revToday),
      NextPillarKind.grammar => copy.ctaGrammar(snap.chapterTag),
      NextPillarKind.mission => copy.ctaMission(snap.chapterTag),
      NextPillarKind.realmExam => copy.ctaRealmExam,
      NextPillarKind.nextChapter => copy.ctaNextChapter(snap.chapterTag),
    };
    final resting = P.rest && wordsOnly, over = !todo && wordsOnly && !P.rest;
    return HomeGround(
      short: short,
      meta: snap.inStage0
          ? f.lessonOf(math.min(snap.stage0Done + 1, SyllabusEngine.stage0Total), SyllabusEngine.stage0Total)
          : end != null
          ? (snap.level < app.lm.baseLevel() ? 'HSK ${app.lm.baseLevel()}' : snap.levelTag)
          : f.chapterOf(_Home14State._chapterNo(snap), snap.chaptersTotal),
      aside: gs,
      asideLabel: gl,
      onAside: goal,
      title: end != null ? end.title : snap.chapterTitle,
      waiting: !due ? null : both ? app.mapc.twoWait : rvCh != null ? t.lsBackTo(rvCh.titleOf(app.lang)) : t.lsReviewLine(rqN, rqCh!.titleOf(app.lang), ReviewQueue.minutes(rqN)).replaceFirst(RegExp('^回 ?·? ?'), ''),
      onWaiting: () => both ? _twoReviews(context, rvCh, rqCh, rqN) : rvCh != null ? LessonNav.open(app, rvCh.id, revisit: true) : LessonNav.open(app, rqCh!.id, review: true),
      line: end != null
          ? end.line
          : resting
          ? t.restLine
          : over
          ? t.doneSub(app.memo('dueTomorrow', dueTomorrow))
          : lessonCh != null
          ? app.dna.stepOf(math.min(segsDone + 1, segs), segs)
          : (snap.inStage0
                ? copy.stage0Meta(snap.stage0Done, SyllabusEngine.stage0Total)
                : copy.chapterMeta(snap.pillarsDone, wordsOnly ? _minutes(P) : 0)),
      share: end?.share,
      segs: end != null ? 0 : segs,
      done: segsDone,
      cta: resting ? t.restLight : over ? t.doneAdd : ctaLabel,
      onGo: resting ? () => app.startSession(false, quick: true) : over ? () => app.startSession(true) : end != null ? end.go : go,
    );
  }
}

int _minutes(Plan P) => math.max(1, ((P.revToday * P.sp.rev + P.newToday * P.sp.neu) / 60).round());

/// how many words the memory asks for tomorrow
int dueTomorrow() {
  final lm = app.lm;
  final t = lm.now() + 1440, r = lm.dr();
  var n = 0;
  lm.mem.forEach((id, e) {
    if (lm.idx[id] != null && lm.rEff(id, e, t) < r) n++;
  });
  return n;
}

/// the day's words on Home's sheet (a new learner has none yet: his first lessons bring them)
class _WordsCard extends StatelessWidget {
  final bool short;
  const _WordsCard({required this.short});
  @override
  Widget build(BuildContext context) {
    Th.of(context);
    final P = app.memo('plan', () => app.lm.plan());
    return WordsRow(rev: P.revToday, fresh: P.newToday, rest: P.rest, min: P.rest ? 0 : _minutes(P));
  }
}

/// the day's words, always one tap away under the lesson: what fades and what is new, mixed kinds of question
class WordsRow extends StatelessWidget {
  final int rev, fresh, min;
  final bool rest;

  /// BCT Home: its own round, and what the row says once nothing waits
  final VoidCallback? onTap;
  final String? doneSub;
  const WordsRow({super.key, required this.rev, required this.fresh, this.rest = false, required this.min, this.onTap, this.doneSub});
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final t = app.t;
    final m = app.mapc;
    final big = homeBig(context);
    final done = !rest && rev + fresh == 0;
    final title = rest ? t.planRestT : (done ? m.wordsDone : m.wordsToday);
    final sub = rest
        ? t.restLight
        : done
        ? doneSub ?? m.wordsMore(app.memo('dueTomorrow', dueTomorrow))
        : m.wordsCount(rev, fresh, 0);
    return Press(
      onTap: onTap ?? () => rest ? app.startSession(false, quick: true) : app.startSession(done),
      scale: .985,
      ripple: 18,
      label: '$title, $sub',
      child: Container(
        constraints: BoxConstraints(minHeight: big ? 64 : 52),
        padding: const EdgeInsets.fromLTRB(13, 5, 14, 5),
        decoration: BoxDecoration(
          color: p.cardC,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: p.line, width: 1),
        ),
        child: Row(
          children: [
            FlatIcon(rest ? FI.moon : FI.repeat, pig: rest ? Pig.az : Pig.cin, size: 30),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: F.s(16, w: FontWeight.w600, c: p.fg, h: 1.25)),
                  Text(sub, maxLines: big || MediaQuery.sizeOf(context).width < 350 ? 2 : 1, overflow: TextOverflow.ellipsis, style: F.s(14, c: p.soft, h: 1.25, feat: F.tab)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (done)
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(shape: BoxShape.circle, color: pigOf(p, Pig.mal).$1),
                child: Icon2(I.check, size: 15, color: p.cardC, width: 3),
              )
            else ...[
              if (!big && min > 0) ...[Text(app.flat.mins(min), style: F.s(14, c: p.soft, feat: F.tab)), const SizedBox(width: 8)],
              Icon2(I.chevRight, size: 16, color: p.soft, width: 2.2),
            ],
          ],
        ),
      ),
    );
  }
}

/// the revisit and the round of missed questions wait together: which one first
void _twoReviews(BuildContext context, SyllabusChapter revisit, SyllabusChapter round, int n) => openSheet(context, name: 'two', (c) {
  final m = app.mapc;
  void go(void Function() f) {
    Navigator.of(c).pop();
    f();
  }

  return SheetBody(
    title: m.twoWaitT,
    children: [
      CalmList([
        CalmRow(
          han: '回',
          title: app.t.lsBackTo(revisit.titleOf(app.lang)),
          sub: m.sealWay,
          onTap: () => go(() => LessonNav.open(app, revisit.id, revisit: true)),
        ),
        CalmRow(
          han: '错',
          title: m.roundT,
          sub: app.t.lsReviewSub(n, ReviewQueue.minutes(n)),
          onTap: () => go(() => LessonNav.open(app, round.id, review: true)),
        ),
      ]),
    ],
  );
});

// ---------------------------------------------------------------- the four practices
/// Cards · Quiz · Grammar · List, each with a live line (waiting cards, accuracy, points held, words)
class _Tiles extends StatelessWidget {
  const _Tiles();
  @override
  Widget build(BuildContext context) {
    final t = app.t;
    // a new learner and large text: the names alone, two by two
    final bare = app.isNewbie() || homeBig(context);
    final subs = [for (final x in t.tileSub) L10.text(x)];
    final live = app.memo('tileLive@${app.level}', app.tileLive);
    return TileGrid(
      short: false,
      label: t.studyL,
      tiles: [
        HanTile(
          han: '卡',
          name: t.card,
          sub: bare ? '' : subs[0],
          tone: Pastel.lav,
          onTap: () => app.go('card'),
        ),
        HanTile(
          han: '问',
          name: t.quiz,
          sub: bare ? '' : (live.acc >= 0 ? t.tileAcc(live.acc) : subs[1]),
          tone: Pastel.mint,
          onTap: () => app.go('quiz'),
        ),
        HanTile(
          han: '语',
          name: t.gram,
          sub: bare ? '' : (live.gTotal > 0 ? t.tileGram(live.gHeld, live.gTotal) : subs[2]),
          tone: Pastel.pea,
          onTap: () => app.go('grammar'),
        ),
        HanTile(
          han: '词',
          name: t.list,
          sub: bare ? '' : t.tileWords(app.fmt(live.words)),
          tone: Pastel.sky,
          onTap: () => app.go('list'),
        ),
      ],
    );
  }
}
