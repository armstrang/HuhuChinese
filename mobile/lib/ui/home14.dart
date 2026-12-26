/// Home v14 "Kabut Hidup" (phones): the painting is the head of the screen and the information floats on it in mist
/// glass; below it, tidy paper. Top to bottom: the greeting (早安 and the date, the HSK | BCT switch) and the capsule
/// (cultivation days · 护法 · Settings); the realm in brush with its stage in words, and the word orb where the sun was;
/// today's practice (paper) under the wide Chapter Map button; four pastel tiles. The content sits in thumb reach: on a
/// tall phone the spare room goes to the sky (≤ 200 dp) and the mountains, the halo and the orb come down with it.
///
/// Pull the painting down: the layers move apart (.20 / .36 / .58), 学而时习之 appears; past 84 dp a tick and a
/// toast. Let go: the painting springs back with the finger's speed.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'backup_sheet.dart' show BkCloud, bkCloudLabel;

import '../app/app.dart';
import '../app/first_steps.dart';
import '../app/haptics.dart';
import '../app/laoshi.dart';
import '../app/laoshi_i18n.dart';
import '../app/lesson.dart' show LessonMarks, LessonNav, ReviewQueue;
import '../app/syllabus.dart';
import '../app/syllabus_i18n.dart';
import '../i18n/l10.dart';
import 'flight.dart';
import 'glass.dart';
import 'home.dart' show TaiJi;
import 'icons.dart';
import 'kit.dart';
import 'laoshi.dart';
import 'live.dart' show lowRoom;
import 'motion.dart';
import 'orb.dart';
import 'qi.dart';
import 'sky.dart';
import 'stage.dart';
import 'splash.dart';
import 'calm_kit.dart' show CalmList, CalmRow, CutBar;
import 'sheet.dart' show SheetBody, openSheet;
import 'level_end.dart' show levelEnd;
import 'syllabus_screen.dart' show launchSyllabusNextStep;
import 'lesson.dart' show lessonChapter;
import 'lesson/chapter_sheet.dart' show lessonCta, lessonNext;
import 'lesson/common.dart' show lessonCanHear, lessonCanShowItem, lessonCanTalk;
import 'theme.dart';
import 'world_shift.dart';
import 'exam_date.dart';
import 'recap.dart' show WrapPill;
import 'fx.dart' show IdleLoop;
import 'huhu_tour_overlay.dart';

class Home14 extends StatefulWidget {
  /// tablets: the column at most this wide (centred)
  final double maxW;
  const Home14({super.key, this.maxW = double.infinity});
  @override
  State<Home14> createState() => _Home14State();
}

class _Home14State extends State<Home14> {
  final _realmKey = GlobalKey();
  final _bodyKey = GlobalKey();
  final _scroll = ScrollController();
  double _orbY = -1; // the orb's centre, from the top of the content
  bool _ticked = false;
  // a tiny phone or very large text: Home scrolls (and the painting is not pulled)
  bool _over = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// after layout: where the realm sits decides the extra sky (the halo and mountains come down with the content);
  /// content taller than the screen makes Home scroll
  void _measure() {
    if (!mounted) return;
    final rb = _realmKey.currentContext?.findRenderObject() as RenderBox?;
    final bb = _bodyKey.currentContext?.findRenderObject() as RenderBox?;
    if (rb == null || bb == null || !rb.hasSize || !rb.attached) return;
    final top = rb.localToGlobal(Offset.zero, ancestor: bb).dy + (_scroll.hasClients ? _scroll.offset : 0);
    final w = bb.size.width;
    final sc = math.max(w / 412, 1.0);
    final cy = top - 46;
    final ex = (cy / sc - 168).clamp(0.0, 200.0);
    if ((sky.ex.value - ex).abs() > .5) sky.ex.value = ex;
    final over = _scroll.hasClients && _scroll.position.maxScrollExtent > .5;
    if ((_orbY - cy).abs() > .5 || over != _over) {
      setState(() {
        _orbY = cy;
        _over = over;
      });
    }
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

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final mq = MediaQuery.of(context);
    final bottom = mq.padding.bottom + 10 + 64 + 12; // above the tab bar
    final short = mq.size.height < 760;
    final big = homeBig(context);
    final orbS = big ? 104.0 : (short ? 128.0 : 156 + sky.ex.value * .5);
    if (lowRoom(context)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && sky.ex.value != 0) sky.ex.value = 0;
      });
      return LowPanes(
        left: [
          const HomeTop14(short: true),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: HuhuTourAnchor(id: 'home.realm', child: Rise(1, child: const _RealmMark(short: true))),
              ),
              const SizedBox(width: 8),
              // room for Huhu's sign, a little wider and lower than the orb
              const SizedBox(width: 150, height: 136, child: Align(alignment: Alignment.topRight, child: _HomeOrb(size: 128))),
            ],
          ),
        ],
        right: [
          HuhuTourAnchor(id: 'home.today', child: Rise(2, child: const _Today(short: true))),
          const SizedBox(height: 8),
          HuhuTourAnchor(id: 'home.tiles', child: Rise(3, child: const _Tiles(short: true))),
        ],
      );
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
    final pk = th.p.skyInk();
    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeTop14(short: short),
        if (!big) const Spacer(),
        SizedBox(height: big ? 26 : (short ? 10 : 18)),
        KeyedSubtree(
          key: _realmKey,
          child: HuhuTourAnchor(id: 'home.realm', child: Rise(1, child: _RealmMark(short: short))),
        ),
        SizedBox(height: short ? 12 : 18),
        HuhuTourAnchor(id: 'home.today', child: Rise(2, child: _Today(short: short))),
        SizedBox(height: short ? 8 : 10),
        HuhuTourAnchor(id: 'home.tiles', child: Rise(3, child: _Tiles(short: short))),
      ],
    );
    // the content and the orb move together (pull, scroll)
    final content = LayoutBuilder(
      builder: (c, bc) => SingleChildScrollView(
        controller: _scroll,
        physics: _over ? const ClampingScrollPhysics() : const NeverScrollableScrollPhysics(),
        // tablets: the column at most maxW wide and centred; its height is measured at that width
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: bc.maxHeight, maxWidth: widget.maxW),
            child: IntrinsicHeight(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  if (_orbY > 0)
                    Positioned(
                      right: 6 - sky.ex.value * .06,
                      top: math.max(mq.padding.top + 58, _orbY - orbS / 2),
                      width: orbS,
                      height: orbS,
                      // hidden while the opening's ink flies to it; it takes over as the points land
                      child: ValueListenableBuilder<double>(
                        valueListenable: splashOrb,
                        // audit 14 Dec (C4): always wrapped, so the orb is not rebuilt (and does not jump) as it lands
                        builder: (c, o, child) => Opacity(opacity: o.clamp(0.0, 1.0), child: child),
                        child: _HomeOrb(size: orbS),
                      ),
                    ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(16, mq.padding.top + (short ? 6 : 12), 16, bottom),
                    child: column,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onVerticalDragStart: _over ? null : _pullStart,
      onVerticalDragUpdate: _over ? null : _pullUpdate,
      onVerticalDragEnd: _over ? null : _pullEnd,
      child: Stack(
        key: _bodyKey,
        clipBehavior: Clip.none,
        children: [
          // 学而时习之 不亦说乎: the proverb behind the painting, shown by the pull
          ValueListenableBuilder<double>(
            valueListenable: sky.pull,
            builder: (c, pull, child) => pull <= 1
                ? const SizedBox.shrink()
                : Positioned(
                    left: 24,
                    right: 24,
                    top: mq.padding.top + 6 + pull * .28 - 14,
                    child: IgnorePointer(
                      child: Opacity(opacity: ss(36, 96, pull), child: child),
                    ),
                  ),
            child: Column(
              children: [
                Text(
                  '学而时习之 不亦说乎',
                  textAlign: TextAlign.center,
                  style: F.s(17, family: F.hz, w: FontWeight.w700, c: pk.fg, ls: 2),
                ),
                const SizedBox(height: 3),
                Text(
                  app.t.proverb,
                  textAlign: TextAlign.center,
                  style: F.s(12.5, c: pk.soft),
                ),
              ],
            ),
          ),
          Positioned.fill(
            child: ValueListenableBuilder<double>(
              valueListenable: sky.pull,
              builder: (c, pull, child) => Transform.translate(offset: Offset(0, pull * .72), child: child),
              child: content,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- a phone lying down
/// Home on a phone lying down (HSK and BCT): the painting's side with the greeting and the realm or the rank, the
/// practice and the tiles beside it; each side scrolls on its own when it has to, nothing under the tab bar
class LowPanes extends StatelessWidget {
  final List<Widget> left, right;
  const LowPanes({super.key, required this.left, required this.right});

  static EdgeInsets _pad(MediaQueryData mq) =>
      EdgeInsets.fromLTRB(0, mq.padding.top + 6, 0, mq.padding.bottom + 64);

  /// the height a side has before it scrolls
  static double roomOf(BuildContext context) {
    final mq = MediaQuery.of(context);
    return mq.size.height - _pad(mq).vertical;
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    const gap = 20.0;
    final padL = math.max(16.0, mq.padding.left), padR = math.max(16.0, mq.padding.right);
    final w = math.min(mq.size.width, 980 + padL + padR);
    final pane = (w - padL - padR - gap) / 2;
    Widget side(List<Widget> kids) => SizedBox(
      width: pane,
      // the pieces ask for the width they have to fit in: here it is the pane's
      child: MediaQuery(
        data: mq.copyWith(size: Size(pane + 32, mq.size.height)),
        child: LayoutBuilder(
          builder: (c, bc) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: bc.maxHeight),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: kids,
              ),
            ),
          ),
        ),
      ),
    );
    return Padding(
      padding: _pad(mq),
      child: Center(
        child: SizedBox(
          width: w - padL - padR,
          child: Row(children: [side(left), const SizedBox(width: gap), side(right)]),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- the greeting and the capsule
/// the greeting, the HSK | BCT switch and the capsule (Home and the BCT home)
/// today, in full where it fits, else the day and month alone: never cut off
class _Date extends StatelessWidget {
  final TextStyle style;
  const _Date(this.style);
  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final long = app.todayLong();
    final tp = TextPainter(
      text: TextSpan(text: long, style: style),
      textDirection: TextDirection.ltr,
      textScaler: mq.textScaler,
      maxLines: 1,
    )..layout();
    // the column beside the capsule, less the greeting's two characters (Home measures itself: no LayoutBuilder here)
    final room = math.min(mq.size.width, 640) - 32 - 10 - 198 - 10 - mq.textScaler.scale(28);
    final fits = tp.width <= room;
    tp.dispose();
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text(fits ? long : app.dateS(app.lm.dayDate(app.lm.today())), maxLines: 1, style: style),
    );
  }
}

class HomeTop14 extends StatelessWidget {
  final bool short;
  const HomeTop14({super.key, required this.short});
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final pk = th.p.skyInk();
    final t = app.t;
    final part = app.dayPart();
    final s = app.memo('streak', app.lm.streak);
    final hi = L10.text(t.hiZh[part]);
    final greet = L10.text(t.greetP[part]);
    Widget btn({required String label, required VoidCallback onTap, required Widget child, double w = 44}) => Press(
      onTap: onTap,
      scale: .9,
      label: label,
      child: SizedBox(
        width: w,
        height: 42,
        child: Center(child: child),
      ),
    );
    // large text: the worlds stand where the greeting was, so the four practices stay on the screen (mock n5)
    final big = homeBig(context);
    return SkyZone(
      mist: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: big ? const Align(alignment: Alignment.centerLeft, child: _Worlds()) : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // the wordmark's place for the opening's flight; seven taps here are the easter egg
                Press(
                  onTap: app.onWordmark,
                  scale: 1,
                  label: '$hi, ${app.todayLong()}',
                  child: MarkSlot(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          hi,
                          style: F.s(14, w: FontWeight.w700, family: F.hz, c: _hiColor(th.p)),
                        ),
                        const SizedBox(width: 10),
                        // Monday (the 1st, January's first week): the look back waits here in place of the date
                        Flexible(
                          child: switch (app.memo('wrapDue', app.wraps.due)) {
                            final w? => WrapPill(w),
                            _ => _Date(F.s(13, c: pk.soft)),
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Semantics(
                  header: true,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      greet,
                      maxLines: 1,
                      style: F.s(short ? 25 : 29, family: F.news, w: FontWeight.w500, c: pk.fg, ls: -.4, h: 1.1),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          // cultivation days · 护法 · backup · Settings in one capsule of mist glass
          HuhuTourAnchor(
            id: 'home.capsule',
            child: Rise(
              0,
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Glass(
                radius: 21,
                height: 42,
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Compact(
                  max: 1.15,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      btn(
                        label: L10.text(t.v('streakAria'), [app.fmt(s.days), s.today]),
                        onTap: () => app.openStreak?.call(context),
                        w: 56,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            QiSpin(
                              on: s.today,
                              child: TaiJi(lit: s.today, size: 15),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              app.fmt(s.days),
                              style: F.s(15, w: FontWeight.w600, c: pk.fg, feat: F.tab),
                            ),
                          ],
                        ),
                      ),
                      Container(width: 1, height: 18, color: pk.fg.withValues(alpha: .2)),
                      btn(
                        label: t.dnAria,
                        onTap: () => app.openDonate?.call(context),
                        w: 42,
                        child: _Coin(size: 22, color: th.p.sky.goldBar),
                      ),
                      Container(width: 1, height: 18, color: pk.fg.withValues(alpha: .2)),
                      // backup & sync within reach (Josh, Dec 2026): the cloud shows the state, a tap opens the sheet
                      ListenableBuilder(
                        listenable: app.driveSync,
                        builder: (_, _) => btn(
                          label: bkCloudLabel(),
                          onTap: () => app.openBackupSheet?.call(context),
                          w: 42,
                          child: BkCloud(color: pk.fg),
                        ),
                      ),
                      Container(width: 1, height: 18, color: pk.fg.withValues(alpha: .2)),
                      btn(
                        label: t.setT,
                        onTap: () => app.openSettings?.call(context),
                        w: 42,
                        child: Icon2(I.gear, size: 19, color: pk.fg),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          ),
        ],
      ),
          if (!big || app.bctMode) SizedBox(height: short ? 8 : 10),
          // the world at the left; in the BCT world its level at the right, one tap (Josh, 23 Dec 2026)
          if (!big || app.bctMode) Row(
            children: [
              if (!big) const _Worlds(),
              if (app.bctMode) ...[const Spacer(), const Rise(0, child: BctLevelSwitch())],
            ],
          ),
        ],
      ),
    );
  }

  Color _hiColor(Pal p) {
    final s = p.sky;
    // the prototype's --hi: the theme's ink colour, light on the jade and night skies
    // contrast measured on each sky (≥ 4.5:1 at 14 px)
    return switch (s.key) {
      'giok' || 'giokm' => const Color(0xFF8FF0C8),
      'malam' => const Color(0xFFFFC2AE),
      'sore' => const Color(0xFF122A44),
      _ => const Color(0xFF782E1B),
    };
  }
}

class _Worlds extends StatelessWidget {
  const _Worlds();
  @override
  Widget build(BuildContext context) =>
      HuhuTourAnchor(id: 'home.world', child: Rise(0, child: WorldSwitch(bct: app.bctMode)));
}

/// Home with large text on an upright phone: fewer words, a smaller orb
bool homeBig(BuildContext context) => MediaQuery.textScalerOf(context).scale(1) > 1.25 && !lowRoom(context);

/// the 护 coin: still (no pulse, no dot; donations stay honest)
class _Coin extends StatelessWidget {
  final double size;
  final Color color;
  const _Coin({required this.size, required this.color});
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color.lerp(color, Colors.white, .35)!, color],
      ),
      border: Border.all(color: Color.lerp(color, Colors.black, .25)!, width: 1),
    ),
    alignment: Alignment.center,
    child: Text(
      '护',
      textScaler: TextScaler.noScaling,
      style: F.s(size * .58, family: F.brush, c: Color.lerp(color, Colors.black, .62), h: 1),
    ),
  );
}

/// HSK | BCT: a lens on a spring that can also be dragged
/// BCT A or B, beside the world switch: the card, the tiles, the map and the practice follow it
class BctLevelSwitch extends StatelessWidget {
  /// a page that keeps its own choice; none = the app's (Home, the map)
  final String? book;
  final ValueChanged<String>? onPick;
  const BctLevelSwitch({super.key, this.book, this.onPick});
  @override
  Widget build(BuildContext context) {
    // Th.of: a change of the app (the level) builds it again under the const head
    final pk = Th.of(context).p.skyInk();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Compact(max: 1.2, child: Text(app.calm.level, style: F.s(14, w: FontWeight.w700, c: pk.fg))),
        ),
        const SizedBox(width: 8),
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
  static const segW = 58.0;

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
    final p = th.p;
    final pk = p.skyInk();
    // audit 14 Dec: the switch stays 32 dp to look at; a band above and below takes a finger that lands just
    // off it, so each half has a 48 dp finger area
    // QA retest 15 Dec: TalkBack gets each half as one 48 dp tall node laid over the switch, band included
    final halves = [
      for (final (i, l) in [(0, 'HSK'), (1, 'BCT')])
        Positioned(
          left: 3 + i * segW,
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
                final x = d.localPosition.dx - 3;
                if (x >= 0 && x <= segW * 2) _pick(x > segW);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: ExcludeSemantics(
                  child: Glass(
                    radius: 16,
                    height: 32,
                    padding: const EdgeInsets.all(3),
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
                                    color: th.acc,
                                    borderRadius: BorderRadius.circular(13),
                                    boxShadow: sh([
                                      BoxShadow(
                                        color: th.acc.withValues(alpha: .45),
                                        offset: const Offset(0, 4),
                                        blurRadius: 10,
                                        spreadRadius: -4,
                                      ),
                                    ]),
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
                                              style: F.s(12.5, w: FontWeight.w700, c: Color.lerp(pk.fg, Pal.on(th.acc), on)),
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
    final st = app.realmStage(r);
    final n = r == 0 ? 16 : 150, stage = st?.i ?? 0;
    final t = app.t;
    final small = size < 160;
    return NoPager(
      child: Builder(
        // the box the flight starts from is the orb's own
        builder: (c) {
          void open() => Flight.orbToLaoshi(c, realm: r, stage: stage, count: n);
          return Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              SizedBox.square(
                dimension: size,
                // the orb flies into Laoshi Huhu (Flight); it is hidden here while its copy is on the way
                child: ValueListenableBuilder<double?>(
                  valueListenable: Flight.t,
                  builder: (c, v, child) => Opacity(opacity: v == null ? 1 : 0, child: child),
                  child: LaoshiOrbAura(
                    mood: LaoshiEngine.moodOf(app),
                    pad: 4,
                    child: WordOrb(
                      count: n,
                      home: true,
                      realm: r,
                      stage: stage,
                      semanticsLabel: '${LaoshiCopy(app.lang).orbSemantics}, ${t.orbL(app.fmt(n))}',
                      onTap: open,
                    ),
                  ),
                ),
              ),
              // whose orb this is (Josh, 23 Dec 2026); the orb carries the label for TalkBack
              Positioned(
                right: small ? 0 : 4,
                bottom: -4,
                child: ExcludeSemantics(child: Press(onTap: open, scale: .96, child: LaoshiSign(small: small))),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------- the realm in brush, its stage seal
class _RealmMark extends StatelessWidget {
  final bool short;
  const _RealmMark({required this.short});
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final pk = th.p.skyInk();
    final t = app.t;
    final r = app.lm.realm();
    final st = app.realmStage(r);
    final unst = r > 0 && !app.memo('stability', app.lm.stability).ok;
    final open = r > 0 && app.lm.btOpen() && app.lm.canTest();
    // a soft halo of the sky behind dark ink; light ink (giok, night) gets a soft shade instead, so the bright mist
    // and the orb's glow behind it never wash it out
    final lightInk = pk.fg.computeLuminance() > .5;
    final halo = lightInk ? const Color(0x66000000) : th.p.sky.sky3.withValues(alpha: .7);
    final shadow = th.low
        ? null
        : [
            Shadow(color: halo, blurRadius: 16),
            Shadow(color: lightInk ? const Color(0x4D000000) : th.p.sky.sky3.withValues(alpha: .4), blurRadius: 3),
          ];
    final meaning = L10.text(t.realmM[r]);
    final note = unst ? t.unstT : (open ? t.stOpen : null);
    return Align(
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: .62,
        alignment: Alignment.centerLeft,
        child: Press(
          onTap: () => app.openRealm?.call(context),
          scale: .97,
          label:
              '${t.realmL} ${app.rn[r]}, $meaning${st != null && r > 0 ? ', ${L10.text(t.stageM[st.i])}' : ''}${note != null ? '. $note' : ''}',
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        app.rn[r],
                        textScaler: TextScaler.noScaling,
                        style: F.s(short ? 46 : 56, family: F.brush, c: pk.fg, h: 1).copyWith(shadows: shadow),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Compact(
                      max: 1.2,
                      child: Text(
                      // the stage in words (Josh, 22 Dec 2026: the small 初期 seal went, one name on the painting)
                      // a new learner has only begun; large text keeps the stage alone
                      app.isNewbie()
                          ? app.dna.justBegun
                          : r > 0 && st != null
                          ? (homeBig(context) ? L10.text(t.stageM[st.i]) : '$meaning · ${L10.text(t.stageM[st.i])}')
                          : meaning,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: F.s(14.5, w: FontWeight.w600, c: pk.fg, h: 1.25).copyWith(shadows: shadow),
                    )),
                    if (note != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        note,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: F
                            .s(12.5, w: FontWeight.w700, c: unst ? th.p.sky.primary : pk.fg)
                            .copyWith(shadows: shadow),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- the Chapter Map button, the head of the Today card
/// The way to the chapter map, as wide as the card (Josh, 22 Dec 2026: bright, so people see where the syllabus is):
/// the grid sign, its name, the level and an arrow that comes out of the colour. The colours drift slowly along it and
/// a soft light passes behind the words every 8 s, on the shared clock ([qiT]: it sleeps when nobody touches the
/// phone); with light effects or "remove animations" the button stands still.
/// Today's card with the Chapter Map button as its head (HSK Home and BCT Home)
class MapCard extends StatelessWidget {
  final String tag;
  final bool short;
  final Widget child;
  const MapCard({super.key, required this.tag, this.short = false, required this.child});
  @override
  Widget build(BuildContext context) => Glass(
    radius: 24,
    padding: EdgeInsets.zero,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _MapHead(tag: tag, short: short),
          Padding(
            padding: EdgeInsets.fromLTRB(18, short ? 11 : 16, 18, short ? 12 : 18),
            child: child,
          ),
        ],
      ),
    ),
  );
}

class _MapHead extends StatelessWidget {
  final String tag;
  final bool short;
  const _MapHead({required this.tag, required this.short});

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final m = th.p.sky.map;
    final copy = SyllabusCopy(app.lang);
    final still = th.low || !qiOn || calmOf(context);
    return HuhuTourAnchor(
      id: 'home.syllabus',
      child: Press(
        onTap: () => app.go('syllabus'),
        scale: .98,
        label: '${app.bctMode ? copy.titleBct : copy.titleHsk} · $tag',
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _MapPaint(m, still),
            child: Container(
              constraints: BoxConstraints(minHeight: short ? 52 : 60),
              padding: const EdgeInsets.fromLTRB(18, 8, 16, 8),
              child: Compact(
                max: 1.25,
                child: Row(
                  children: [
                    Icon2(I.grid, size: 23, color: m.on),
                    const SizedBox(width: 11),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(copy.mapBtn, maxLines: 1, style: F.s(19, w: FontWeight.w800, c: m.on, h: 1.2)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // BCT: the level stands in its own switch above
                    if (!app.bctMode) Text(tag, maxLines: 1, style: F.s(15, w: FontWeight.w800, c: m.on, h: 1.2)),
                    const SizedBox(width: 9),
                    CustomPaint(size: const Size(42, 26), painter: _MapArrow(m.arrow)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MapPaint extends CustomPainter {
  final MapInk m;
  final bool still;
  _MapPaint(this.m, this.still) : super(repaint: still ? null : qiT);

  @override
  void paint(Canvas canvas, Size s) {
    final u = still ? 0.0 : (qiT.value / 8) % 1;
    // one turn of the colours is twice the button's width along x; the slant (15°) repeats without a seam
    const cs = .9659, sn = .2588;
    final w2 = s.width * 2, from = Offset(-w2 * u, 0), len = w2 * cs;
    canvas.drawRect(
      Offset.zero & s,
      Paint()
        ..shader = ui.Gradient.linear(
          from,
          from + Offset(len * cs, len * sn),
          [m.a, m.b, m.c, m.b, m.a],
          const [0, .25, .5, .75, 1],
          TileMode.repeated,
        ),
    );
    if (still || u < .45 || u > .8) return;
    // the light: a slanted soft band, crossing in the middle of each turn
    final e = Curves.easeInOut.transform(((u - .45) / .35).clamp(0.0, 1.0));
    final w = s.width * .34, x = -w * 1.4 + (s.width + w * 2.4) * e;
    canvas.save();
    canvas.clipRect(Offset.zero & s);
    canvas.translate(x, 0);
    canvas.skew(-.325, 0);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w + s.height * .4, s.height),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(w, 0),
          const [Color(0x00FFFFFF), Color(0x12FFFFFF), Color(0x47FFFFFF), Color(0x12FFFFFF), Color(0x00FFFFFF)],
          const [0, .25, .5, .75, 1],
        ),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MapPaint o) => o.m != m || o.still != still;
}

/// three strokes to the right, each clearer than the one before
class _MapArrow extends CustomPainter {
  final Color c;
  _MapArrow(this.c);
  @override
  void paint(Canvas canvas, Size s) {
    final pn = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..shader = ui.Gradient.linear(
        Offset.zero,
        Offset(s.width, 0),
        [c.withValues(alpha: 0), c.withValues(alpha: .55), c, c],
        const [0, .55, .8, 1],
      );
    for (final x in const [4.0, 16.0, 28.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(x, 3)
          ..lineTo(x + 10, 13)
          ..lineTo(x, 23),
        pn,
      );
    }
  }

  @override
  bool shouldRepaint(_MapArrow o) => o.c != c;
}

/// the card's one action: a plain wide button in the theme's ink colour
class GoBtnFlat extends StatelessWidget {
  final String label;
  final double height;
  final VoidCallback? onTap;
  const GoBtnFlat({super.key, required this.label, required this.onTap, this.height = 50});
  @override
  Widget build(BuildContext context) {
    final sp = Th.of(context).p.sky;
    return Press(
      onTap: onTap,
      scale: .97,
      label: label,
      child: Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(color: sp.primary, borderRadius: BorderRadius.circular(999)),
        alignment: Alignment.center,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(label, maxLines: 1, style: F.s(15, w: FontWeight.w800, c: sp.onPrimary)),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- unified curriculum & today's practice (paper)
class _Today extends StatelessWidget {
  final bool short;
  const _Today({required this.short});
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final lm = app.lm;
    final part = app.dayPart();
    final copy = SyllabusCopy(app.lang);
    final snap = SyllabusEngine.activeSnapshot(app);

    // the Chapter Map button is the card's head, flush with its edges; the day's practice under it
    Widget card(Widget child) => MapCard(tag: snap.levelTag, short: short, child: child);
    final title = Text(
      L10.text(t.sessP[part]),
      style: F.s(short ? 19 : 21, family: F.news, w: FontWeight.w500, c: p.fg, ls: -.2, h: 1.15),
    );

    // a new learner: one clear way in, the test as a quiet row (Josh, 23 Dec 2026, mock n1)
    // (someone who told the welcome their level goes on to that level's chapter, like anybody else)
    if (app.isNewbie() && snap.inStage0) {
      final d = app.dna;
      final at = SyllabusEngine.stage0Flags(app).indexWhere((x) => !x);
      final (name, can) = app.first.lesson(at < 0 ? 0 : at);
      final first = snap.stage0Done == 0;
      return card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                name,
                style: F.s(short ? 18 : 20, w: FontWeight.w800, c: p.fg, h: 1.25),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              can,
              style: F.s(15, c: p.soft, h: 1.35),
            ),
            SizedBox(height: short ? 10 : 14),
            GoBtnFlat(label: first ? d.startZero : t.next, height: short ? 48 : 54, onTap: () => launchSyllabusNextStep(context)),
            SizedBox(height: short ? 6 : 12),
            Container(height: 1, color: p.line),
            Press(
              onTap: () => app.go('placement'),
              scale: .985,
              label: '${d.studiedT} ${d.studiedD}',
              child: Padding(
                padding: EdgeInsets.fromLTRB(0, short ? 6 : 12, 0, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(d.studiedT, style: F.s(16, w: FontWeight.w700, c: p.fg, h: 1.3)),
                          Text(d.studiedD, style: F.s(14, c: p.soft, h: 1.35)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon2(I.chevRight, size: 17, color: p.soft),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    final P = app.memo('plan', () => lm.plan());
    final todo = !P.rest && P.newToday + P.revToday > 0;
    final min = math.max(1, ((P.revToday * P.sp.rev + P.newToday * P.sp.neu) / 60).round());
    app.syncWidget(todo ? '${P.revToday}·${P.newToday}' : t.planDone);
    app.syncReminder();
    final pillC = p.sky.pc, pillInk = p.sky.onPc;
    Widget pill(String s, {Color? bg, Color? ink, VoidCallback? onTap, String? label}) {
      // audit 14 Dec: a fixed 26 dp height clipped the text at 160 %; one line, ellipsis if it must
      final w = Container(
        constraints: const BoxConstraints(minHeight: 26),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(color: bg ?? pillC, borderRadius: BorderRadius.circular(999)),
        child: Align(
          widthFactor: 1,
          heightFactor: 1,
          child: Text(
            s,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: F.s(12, w: FontWeight.w700, c: ink ?? pillInk),
          ),
        ),
      );
      return onTap == null
          ? w
          : Press(
              onTap: onTap,
              scale: .94,
              label: label ?? s,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Center(widthFactor: 1, child: w),
              ),
            );
    }

    // the chapter's guided lesson, or the end of the level: the card's button. The day's words have their own row under it
    // (audit, 24 Dec 2026: Home had only the lesson left, so nobody was led to the words that fade, and the lesson was
    // gone once the words were done or on a meditation day)
    final lessonCh = lessonNext(app, snap);
    final wordsOnly = lessonCh == null && !snap.levelDone && snap.nextKind == NextPillarKind.words;
    if (P.rest && wordsOnly) {
      return card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '闭关 ',
                          style: F.s(20, family: F.brush, c: p.elWater),
                        ),
                        TextSpan(text: t.planRestT),
                      ],
                    ),
                    style: F.s(short ? 18 : 20, family: F.news, w: FontWeight.w500, c: p.fg),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const _Breath(size: 56),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(t.restLine, style: F.s(13, c: p.soft, h: 1.35)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Tonal(label: t.restLight, onTap: () => app.startSession(false, quick: true)),
          ],
        ),
      );
    }
    if (!todo && wordsOnly) {
      final tm = app.memo('dueTomorrow', () => _dueTomorrow());
      return card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: title),
                pill('✓ ${t.doneT}', bg: p.sky.okBg, ink: p.good),
              ],
            ),
            const SizedBox(height: 6),
            Text(t.doneSub(tm), style: F.s(13, c: p.soft, h: 1.35)),
            const SizedBox(height: 10),
            Tonal(label: t.doneAdd, onTap: () => app.startSession(true)),
          ],
        ),
      );
    }

    // 2.1: the chapter's guided lesson until it is played to the end; a revisit due takes the meta line
    // its six stages are what the bar and the meta line count; the pillars only when no lesson is under way
    final segs = lessonCh != null ? LessonMarks.stages : snap.pillarsTotal;
    final segsDone = lessonCh != null
        ? [for (var k = 0; k < segs; k++) if (LessonMarks.passedStages(app, lessonCh.id) & (1 << k) != 0) k].length
        : snap.pillarsDone;
    final rvId = LessonMarks.dueRevisit(app);
    final rvCh = rvId == null ? null : lessonChapter(app, rvId);
    // plan v8: the review queue's round of the day; with a revisit due as well one line opens both (audit, 24 Dec 2026:
    // the revisit used to hide the round for good)
    final rqId = ReviewQueue.nextChapter(app, talk: lessonCanTalk(), hear: lessonCanHear(), canShow: lessonCanShowItem);
    final rqCh = rqId == null ? null : lessonChapter(app, rqId);
    final rqN = rqCh == null ? 0 : ReviewQueue.nextRound(app, talk: lessonCanTalk(), hear: lessonCanHear(), canShow: lessonCanShowItem, bct: rqCh.id.startsWith('b')).$1;
    final both = rvCh != null && rqCh != null;
    final rqText = rqCh == null ? '' : t.lsReviewLine(rqN, rqCh.titleOf(app.lang), ReviewQueue.minutes(rqN));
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

    final big = MediaQuery.textScalerOf(context).scale(1) > 1.25;
    final under = big || MediaQuery.sizeOf(context).width < 350;
    // the line under the bar: a revisit due, the review queue's round, else where the chapter stands
    final due = rvCh != null || rqCh != null;
    final dueText = both ? app.mapc.twoWait : rvCh != null ? '回 · ${t.lsBackTo(rvCh.titleOf(app.lang))}' : rqText;
    final Widget line = due
        ? Press(
            onTap: () => both ? _twoReviews(context, rvCh, rqCh, rqN) : rvCh != null ? LessonNav.open(app, rvCh.id, revisit: true) : LessonNav.open(app, rqCh!.id, review: true),
            label: both ? app.mapc.twoWait : rvCh != null ? t.lsBackTo(rvCh.titleOf(app.lang)) : rqText,
            child: ConstrainedBox(
              // audit 14 Dec: 48 dp to tap, two lines for long translated titles
              constraints: const BoxConstraints(minHeight: 48),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  dueText,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: F.s(13, w: FontWeight.w700, c: th.acc),
                ),
              ),
            ),
          )
        : Text(
            end != null
                ? end.line
                : lessonCh != null
                ? app.dna.stepOf(math.min(segsDone + 1, segs), segs)
                : (snap.inStage0
                      ? copy.stage0Meta(snap.stage0Done, SyllabusEngine.stage0Total)
                      : copy.chapterMeta(snap.pillarsDone, wordsOnly ? min : 0)),
            maxLines: end != null ? 2 : 1,
            overflow: TextOverflow.ellipsis,
            style: F.s(13, c: p.soft),
          );
    // the goal, quiet at the right end: the exam's countdown (red when behind), else the goal itself; a tap opens it
    final ex = examPill(context);
    final gs = ex?.text ?? app.goalChip();
    final goal = Press(
      onTap: () => app.openGoal?.call(context, false),
      scale: .96,
      label: ex == null ? gs : '$gs · ${app.goalChip()}',
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: 48, maxWidth: under ? double.infinity : math.min(MediaQuery.sizeOf(context).width * .42, 220)),
        child: Align(
          alignment: under ? Alignment.centerLeft : Alignment.centerRight,
          widthFactor: under ? null : 1,
          child: Text(
            gs,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: F.s(13, w: FontWeight.w600, c: ex?.ink ?? p.soft),
          ),
        ),
      ),
    );

    return card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              // large text: the name alone
              end != null ? end.title : (big ? snap.chapterTitle : '${snap.chapterTag} · ${snap.chapterTitle}'),
              maxLines: big ? 2 : 1,
              overflow: TextOverflow.ellipsis,
              style: F.s(short || big ? 16 : 18, w: FontWeight.w800, c: p.fg, h: 1.2),
            ),
          ),
          if (!big) SizedBox(height: short ? 8 : 12),
          // Slim segment bar: the lesson's six stages, else the pillars (large text: the line below says it)
          if (!big && end != null)
            (end.share != null ? CutBar(value: end.share!, cut: .8, color: p.gold) : const SizedBox.shrink())
          else if (!big) Row(
            children: [
              for (var k = 0; k < segs; k++) ...[
                if (k > 0) const SizedBox(width: 6),
                Expanded(
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: k < segsDone
                          ? p.good
                          : (k == segsDone ? p.gold : p.line),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ],
            ],
          ),
          // large text or a very narrow phone: the goal goes under the line
          if (under) ...[
            SizedBox(height: big ? 2 : 6),
            line,
            // large text leaves the goal to Settings, so the four practices stay on the screen (Josh, mock n5)
            if (!big) goal else const SizedBox(height: 10),
          ] else
            Row(
              children: [
                Expanded(child: line),
                const SizedBox(width: 10),
                goal,
              ],
            ),
          SizedBox(height: short ? 0 : 4),
          GoBtnFlat(label: big && lessonCh == null && end == null ? t.next : ctaLabel, height: short && !big ? 46 : 52, onTap: () => end != null ? end.go() : launchSyllabusNextStep(context)),
          if (!wordsOnly) ...[
            SizedBox(height: short || big ? 4 : 10),
            Container(height: 1, color: p.line),
            WordsRow(rev: P.revToday, fresh: P.newToday, rest: P.rest, min: min),
          ],
        ],
      ),
    );
  }

  static int _dueTomorrow() {
    final lm = app.lm;
    final t = lm.now() + 1440, r = lm.dr();
    var n = 0;
    lm.mem.forEach((id, e) {
      if (lm.idx[id] != null && lm.rEff(id, e, t) < r) n++;
    });
    return n;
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
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final m = app.mapc;
    final big = homeBig(context);
    final done = !rest && rev + fresh == 0;
    final title = rest ? t.planRestT : (done ? m.wordsDone : m.wordsToday);
    final sub = rest
        ? t.restLight
        : done
        ? doneSub ?? m.wordsMore(app.memo('dueTomorrow', () => _Today._dueTomorrow()))
        : m.wordsCount(rev, fresh, big ? 0 : min);
    return Press(
      onTap: onTap ?? () => rest ? app.startSession(false, quick: true) : app.startSession(done),
      scale: .985,
      label: '$title, $sub',
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: F.s(15, w: FontWeight.w700, c: p.fg, h: 1.25)),
                    Text(sub, maxLines: big ? 2 : 1, overflow: TextOverflow.ellipsis, style: F.s(13, c: p.soft, h: 1.3, feat: F.tab)),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              // the words ask for a round: the arrow in the accent, on its own ground; done: a tick
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(shape: BoxShape.circle, color: done ? p.sky.okBg : p.sky.pc),
                child: Icon2(done ? I.check : I.chevRight, size: 17, color: done ? p.good : p.sky.onPc, width: 2.2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// the meditation day's breathing circle: in for 4 s, out for 4 s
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

class _Breath extends StatefulWidget {
  final double size;
  const _Breath({required this.size});
  @override
  State<_Breath> createState() => _BreathState();
}

class _BreathState extends State<_Breath> with SingleTickerProviderStateMixin {
  late final AnimationController _a = AnimationController(vsync: this, duration: const Duration(seconds: 8));
  late final IdleLoop _loop = IdleLoop(_a, rest: .5);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (calmOf(context) || !qiOn) {
      _loop.want(false);
      _a.value = .5;
    } else {
      _loop.want(true);
    }
  }

  @override
  void dispose() {
    _loop.dispose();
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final t = app.t;
    return SizedBox.square(
      dimension: widget.size,
      child: AnimatedBuilder(
        animation: _a,
        builder: (c, _) {
          final v = _a.value;
          final s = .72 + .28 * math.sin(v * math.pi);
          return Stack(
            alignment: Alignment.center,
            children: [
              Transform.scale(
                scale: s,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: p.elWater.withValues(alpha: .18),
                    border: Border.all(color: p.elWater.withValues(alpha: .5), width: 1.5),
                  ),
                ),
              ),
              Text(
                L10.text(t.restBreath[v < .5 ? 0 : 1]),
                textAlign: TextAlign.center,
                style: F.s(10.5, w: FontWeight.w700, c: p.soft),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------- the four pastel tiles
/// Cards · Quiz · Grammar · List, each with a live line (waiting cards, accuracy, points held, words)
class _Tiles extends StatelessWidget {
  final bool short;
  const _Tiles({required this.short});
  @override
  Widget build(BuildContext context) {
    final t = app.t;
    // a new learner and large text: the names alone, two by two
    final bare = app.isNewbie() || homeBig(context);
    final short = this.short && !bare;
    final subs = [for (final x in t.tileSub) L10.text(x)];
    final live = app.memo('tileLive', app.tileLive);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        TileGrid(
      short: short,
      label: t.studyL,
      tiles: [
        HanTile(
          han: '卡',
          name: t.card,
          sub: bare ? '' : subs[0],
          tone: Pastel.lav,
          short: short,
          onTap: () => app.go('card'),
        ),
        HanTile(
          han: '问',
          name: t.quiz,
          sub: bare ? '' : (live.acc >= 0 ? t.tileAcc(live.acc) : subs[1]),
          tone: Pastel.mint,
          short: short,
          onTap: () => app.go('quiz'),
        ),
        HanTile(
          han: '语',
          name: t.gram,
          sub: bare ? '' : (live.gTotal > 0 ? t.tileGram(live.gHeld, live.gTotal) : subs[2]),
          tone: Pastel.pea,
          short: short,
          onTap: () => app.go('grammar'),
        ),
        HanTile(
          han: '词',
          name: t.list,
          sub: bare ? '' : t.tileWords(app.fmt(live.words)),
          tone: Pastel.sky,
          short: short,
          onTap: () => app.go('list'),
        ),
      ],
    ),
      ],
    );
  }
}
