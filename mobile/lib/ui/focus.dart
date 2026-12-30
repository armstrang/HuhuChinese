/// The focused screens (List, Cards, Quiz, today's session, the placement test, the tribulation): one floating
/// glass capsule at the top (back · title · HSK · unit), then the task. The level and unit pickers open as glass
/// menus under the capsule.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/mastery.dart';
import '../i18n/l10.dart';
import 'glass.dart';
import 'icons.dart';
import 'kit.dart';
import 'live.dart' show lowRoom;
import 'motion.dart' show calmOf, HopTarget, fadeSwap;
import 'theme.dart';
import 'widgets.dart';

/// the capsule header shared by the focused screens, Stats and the Soul Sea
class Capsule extends StatelessWidget {
  final String title;
  final bool pickers;
  final List<Widget> trailing;
  final VoidCallback? onBack;

  /// pills before the level and unit pickers (the quiz type)
  final List<Widget> lead;

  /// at the right end of the pill row (a run's count)
  final Widget? pillTrail;

  /// v14: a short line under the title (what this page is)
  final String? sub;

  /// one pill at the right of the title (a level), on its own glass
  final Widget? side;

  /// a tap on the title itself (Settings: seven of them open the old secret)
  final VoidCallback? onTitle;
  const Capsule({
    this.side,
    this.onTitle,
    super.key,
    required this.title,
    this.sub,
    this.pickers = false,
    this.trailing = const [],
    this.onBack,
    this.lead = const [],
    this.pillTrail,
  });

  /// where the picker menus drop from (under the pill row)
  static double menuTop(BuildContext c) => MediaQuery.paddingOf(c).top + 10 + 48 + 4 + 8 + 44 + 8;

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final u = app.unit;
    final pills = [
      ...lead,
      if (pickers) ...[
        HeadPill(
          label: '${t.pickLv}: HSK ${app.level}',
          onTap: () => openLevelMenu(context),
          child: Text(
            'HSK ${app.level}',
            style: F.s(15, w: FontWeight.w700, c: th.acc),
          ),
        ),
        HeadPill(
          label: '${t.pickU}: ${u != 0 ? '${t.unit} $u' : t.allU}',
          onTap: () => openUnitMenu(context),
          // beside the quiz type there is less room: the unit's number alone
          child: Text(
            u != 0
                ? (lead.isNotEmpty ? u.toString().padLeft(2, '0') : '${t.unit} ${u.toString().padLeft(2, '0')}')
                : t.allShort,
            style: F.s(15, w: FontWeight.w700, c: p.fg),
          ),
        ),
      ],
    ];
    // v14 (prototype): a round mist back button, the Newsreader title with its line, trailing buttons in one
    // frosted capsule; the pickers as glass pills under it. Written on the painting
    final pk = skyInkOf(context);
    return SkyZone(
      child: Compact(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(
                children: [
                  HopTarget(child: RoundBtn(icon: I.back, onTap: onBack ?? () => backFrom(context), label: t.back)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: FoldTitle(
                        child: GestureDetector(
                          onTap: onTitle,
                          excludeFromSemantics: true,
                          behavior: HitTestBehavior.opaque,
                          child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            LayoutBuilder(
                              builder: (c, bc) {
                                final st = F.s(24, family: F.news, w: FontWeight.w500, c: pk.fg, ls: -.2, h: 1.15), line = F.s(14, c: pk.fg);
                                final x = lowRoom(c) ? sub : null;
                                // a phone lying down: under the title the line would stand on the hills, so it stands beside it,
                                // and where there is no room TalkBack still says it
                                final beside = x != null && textWidth(c, title, st) + 12 + textWidth(c, x, line) <= bc.maxWidth;
                                final name = FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(title, maxLines: 1, semanticsLabel: x == null || beside ? null : '$title, $x', style: st),
                                );
                                if (!beside) return name;
                                return Row(
                                  crossAxisAlignment: CrossAxisAlignment.baseline,
                                  textBaseline: TextBaseline.alphabetic,
                                  children: [Text(title, maxLines: 1, style: st), const SizedBox(width: 12), Text(x, maxLines: 1, style: line)],
                                );
                              },
                            ),
                            // one line that gives way a little on a narrow phone; two with large text (none under the title on
                            // a phone lying down: it would stand on the hills)
                            if (sub != null && !lowRoom(context))
                              MediaQuery.textScalerOf(context).scale(1) > 1.25
                                  ? Text(sub!, maxLines: 2, overflow: TextOverflow.ellipsis, style: F.s(14, c: pk.soft))
                                  : FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Text(sub!, maxLines: 1, style: F.s(14, c: pk.soft)),
                                    ),
                          ],
                        ),
                        ),
                      ),
                    ),
                  ),
                  if (side != null) ...[const SizedBox(width: 8), side!],
                  if (trailing.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Glass(
                      radius: 999,
                      frost: true,
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Row(mainAxisSize: MainAxisSize.min, children: trailing),
                    ),
                  ],
                ],
              ),
            ),
            if (pills.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        clipBehavior: pillTrail == null ? Clip.none : Clip.hardEdge,
                        // room for the pills' shadows inside the clip
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            for (var i = 0; i < pills.length; i++) ...[if (i > 0) const SizedBox(width: 8), pills[i]],
                          ],
                        ),
                      ),
                    ),
                    ?pillTrail,
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// a glass pill with a chevron that opens a menu (level, unit, quiz type)
class HeadPill extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  final String label;
  final Widget? icon;
  const HeadPill({super.key, required this.child, required this.onTap, required this.label, this.icon});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    return Press(
      onTap: onTap,
      scale: .95,
      label: label,
      child: Glass(
        radius: 999,
        height: 44,
        padding: EdgeInsets.fromLTRB(icon != null ? 6 : 16, 0, 12, 0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[icon!, const SizedBox(width: 8)],
            child,
            const SizedBox(width: 5),
            Icon2(I.chev, size: 14, color: p.soft),
          ],
        ),
      ),
    );
  }
}

/// the back arrow of a focused screen (a running HSK simulation warns first)
void backFrom(BuildContext context) {
  if (app.backHook != null && app.backHook!()) return;
  app.go(app.backTarget());
}

/// a glass menu that drops from under the capsule
Future<T?> openMenu<T>(BuildContext context, Widget Function(BuildContext) body, {double width = 440}) {
  final th = Th.of(context);
  final top = Capsule.menuTop(context);
  final dur = motion(context, MD.base);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: app.t.close,
    barrierColor: Colors.transparent,
    transitionDuration: dur,
    pageBuilder: (c, a1, a2) {
      final sw = MediaQuery.sizeOf(c).width;
      final leftPad = sw > 680 ? ((sw - 640) / 2).clamp(16.0, sw / 3) : 16.0;
      return Th(
        p: th.p,
        acc: th.acc,
        rc: th.rc,
        low: th.low,
        full: th.full,
        fs: th.fs,
        child: Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: EdgeInsets.fromLTRB(leftPad, top, 16, 16),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: width, maxHeight: math.max(80.0, MediaQuery.sizeOf(c).height - top - 24)),
              child: Material(
                type: MaterialType.transparency,
                child: _MenuBox(child: Builder(builder: body)),
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (c, a, _, child) => FadeTransition(
      opacity: a,
      child: ScaleTransition(
        alignment: Alignment.topLeft,
        scale: Tween(
          begin: .9,
          end: 1.0,
        ).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic)),
        child: child,
      ),
    ),
  );
}

class _MenuBox extends StatelessWidget {
  final Widget child;
  const _MenuBox({required this.child});
  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(18);
    return Glass(
      frost: true,
      borderRadius: r,
      radius: 18,
      padding: const EdgeInsets.all(6),
      child: child,
    );
  }
}

/// a small bar of a level's or unit's mastery (bands from deep green to red)
class MiniBar extends StatelessWidget {
  final MSum s;
  final double width;
  const MiniBar(this.s, {super.key, this.width = 76});
  @override
  Widget build(BuildContext context) {
    final p = Th.themePal(context);
    return SizedBox(
      width: width,
      height: 6,
      child: StackBar(
        [
          if (s.n > 0)
            for (var k = maxL; k >= 0; k--)
              if (s.lv[k] > 0) (s.lv[k] / s.n, levelColor(p, k)),
        ],
        height: 6,
        gap: 0,
        track: p.sNone,
      ),
    );
  }
}

void openLevelMenu(BuildContext context) {
  openMenu(context, (c) {
    final p = Th.pal(c);
    final t = app.t;
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
            child: Rich(t.allLv(app.fmt(app.masteredAll()), app.fmt(app.vocab.data.length)), style: F.s(12, c: p.soft)),
          ),
          for (final l in app.vocab.levels)
            Builder(
              builder: (c) {
                final s = app.summary(app.by(l));
                final on = app.level == l;
                return Press(
                  onTap: () {
                    Navigator.pop(c);
                    if (!on) app.setLevel(l);
                  },
                  scale: .97,
                  selected: on,
                  label: 'HSK $l, ${t.words(app.fmt(s.n))}, ${app.pctTxt(s.p)}',
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      color: on ? p.l(l).withValues(alpha: .12) : null,
                    ),
                    child: Row(
                      children: [
                        Dot(p.l(l), size: 10),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'HSK $l',
                                style: F.s(14.5, w: FontWeight.w700, c: p.fg),
                              ),
                              Text(t.words(app.fmt(s.n)), style: F.s(11.5, c: p.soft)),
                            ],
                          ),
                        ),
                        MiniBar(s),
                        const SizedBox(width: 10),
                        SizedBox(
                          width: 44,
                          child: Text(
                            app.pctTxt(s.p),
                            textAlign: TextAlign.right,
                            style: F.s(12.5, w: FontWeight.w700, c: p.fg, feat: F.tab),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          Container(height: 1, color: p.line, margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6)),
          Press(
            onTap: () {
              Navigator.pop(c);
              app.go('stats');
            },
            scale: .97,
            label: t.fullStats,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      t.fullStats,
                      style: F.s(14, w: FontWeight.w700, c: Th.of(c).acc),
                    ),
                  ),
                  Icon2(I.chevRight, size: 14, color: Th.of(c).acc),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  });
}

void openUnitMenu(BuildContext context) {
  openMenu(context, (c) {
    final p = Th.pal(c);
    final t = app.t;
    final L = app.level;
    final sa = app.summary(app.by(L));
    final units = app.vocab.units[L] ?? 1;
    final scale = MediaQuery.textScalerOf(c).scale(1).clamp(1.0, 1.8);
    final cols = scale >= 1.3 ? 3 : 4;
    Widget cell(int u, {bool all = false}) {
      final s = all ? sa : app.summary(app.unitItems(u));
      final on = app.unit == u;
      return Press(
        onTap: () {
          Navigator.pop(c);
          app.setUnit(u);
        },
        scale: .95,
        selected: on,
        label: all ? t.allU : '${t.unit} $u, ${app.pctTxt(s.p)}',
        child: Glass(
          solid: true,
          radius: 15,
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
          color: on ? Th.of(c).acc.withValues(alpha: .16) : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  all ? t.allU : '${t.uS}${u.toString().padLeft(2, '0')}',
                  maxLines: 1,
                  style: F.s(14, w: FontWeight.w800, c: p.fg),
                ),
              ),
              Text(
                all
                    ? '${t.words(app.fmt(s.n))} · ${app.pctTxt(s.p)} · ${plainText(t.matureOf(app.fmt(s.mature), app.fmt(s.n)))}'
                    : app.pctTxt(s.p),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: F.s(11, c: p.soft),
              ),
              const SizedBox(height: 5),
              MiniBar(s, width: double.infinity),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          cell(0, all: true),
          const SizedBox(height: 6),
          GridView.count(
            crossAxisCount: cols,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
            childAspectRatio: (1.25 / scale).clamp(.72, 1.25),
            children: [for (var u = 1; u <= units; u++) cell(u)],
          ),
        ],
      ),
    );
  });
}

/// iOS: once the large title has scrolled away, a small title fades in on a bar at the top (with the back
/// chevron); avoids Opacity over BackdropFilter by only engaging blur once fully opaque
/// v14 folding title: the large title folds away as its page scrolls (a little smaller, fading, sinking into the
/// top edge), while [FloatTitle] brings the small one in. Transform and opacity only, driven by the scroll position
/// itself (no animation of its own, so it follows the finger exactly). Outside a vertical scroll it stays as it is.
class FoldTitle extends StatefulWidget {
  final Widget child;
  const FoldTitle({super.key, required this.child});
  @override
  State<FoldTitle> createState() => _FoldTitleState();
}

class _FoldTitleState extends State<FoldTitle> {
  ScrollPosition? _pos;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final s = Scrollable.maybeOf(context);
    _pos = s != null && s.axisDirection == AxisDirection.down ? s.position : null;
  }

  @override
  Widget build(BuildContext context) {
    final pos = _pos;
    if (pos == null || calmOf(context)) return widget.child;
    return ListenableBuilder(
      listenable: pos,
      child: widget.child,
      builder: (c, child) {
        final px = pos.hasPixels ? pos.pixels : 0.0;
        final k = (px / 64).clamp(0.0, 1.0);
        // audit 14 Dec (C4): the same wrappers at the top too, so the title is not rebuilt each time the list
        // scrolls back to it
        return Opacity(
          opacity: 1 - k * .85,
          child: Transform.scale(scale: 1 - .1 * k, alignment: Alignment.centerLeft, child: child),
        );
      },
    );
  }
}

class FloatTitle extends StatelessWidget {
  final ScrollController controller;
  final String title;
  final VoidCallback? onBack;

  /// the page stands in two halves on a phone lying down: its own title stays in sight there
  final bool split;
  const FloatTitle({super.key, required this.controller, required this.title, this.onBack, this.split = false});
  @override
  Widget build(BuildContext context) {
    if (split && lowRoom(context)) return const SizedBox.shrink();
    final p = Th.themePal(context);
    final top = MediaQuery.paddingOf(context).top;
    return Positioned(
      left: 0,
      right: 0,
      top: 0,
      child: RepaintBoundary(
        child: ListenableBuilder(
          listenable: controller,
          builder: (c, _) {
            final off = controller.hasClients && controller.positions.length == 1 ? controller.offset : 0.0;
            // there or not there: a page that stops in between never keeps a half faded title over its words
            final on = off > 56;
            return IgnorePointer(
              ignoring: !on,
              child: AnimatedSwitcher(
                transitionBuilder: fadeSwap,
                duration: motion(context, MD.fast),
                child: !on
                    ? const SizedBox.shrink()
                    : AnnotatedRegion<SystemUiOverlayStyle>(
                        key: const ValueKey('float'),
                        value: p.bars(),
                        child: Glass(
                        frost: true,
                        radius: 0,
                        borderRadius: BorderRadius.zero,
                        rim: false,
                        child: SizedBox(
                          height: top + 48,
                          child: Padding(
                            padding: EdgeInsets.only(top: top),
                            child: Row(
                              children: [
                                Press(
                                  onTap: onBack ?? () => backFrom(context),
                                  scale: .9,
                                  label: app.t.back,
                                  child: SizedBox(
                                    width: 52,
                                    height: 48,
                                    child: Center(child: Icon2(I.back, size: 22, color: p.fg, width: 2.4)),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    title,
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: F.s(18, family: F.news, w: FontWeight.w500, c: p.fg),
                                  ),
                                ),
                                const SizedBox(width: 52),
                              ],
                            ),
                          ),
                        ),
                      )),
              ),
            );
          },
        ),
      ),
    );
  }
}
