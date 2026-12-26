/// The first thing a new learner sees (Josh, 26 Dec 2026), in place of the tour: Huhu and one question. "Never" goes
/// straight into the first lesson; "I have" asks how far, or offers the test or the old progress.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemNavigator;

import '../app/app.dart';
import '../app/first_steps.dart';
import '../app/huhu_tour.dart';
import 'backup_sheet.dart' show openBackup;
import 'calm_kit.dart';
import 'first_lesson.dart';
import 'glass.dart';
import 'huhu_cub.dart';
import 'icons.dart';
import 'kit.dart' show GoBtn, Paper, RoundBtn;
import 'live.dart' show lowRoom;
import 'shell.dart' show ToastHost;
import 'sky.dart' show PaintedSky;
import 'theme.dart';

Future<void> openWelcome(BuildContext context) => Navigator.of(context).push(
  PageRouteBuilder<void>(
    settings: const RouteSettings(name: 'welcome'),
    transitionDuration: motion(context, MD.slow),
    reverseTransitionDuration: motion(context, MD.base),
    pageBuilder: (_, _, _) => const WelcomePage(),
    transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
  ),
);

const _langs = {'id': 'Bahasa Indonesia', 'en': 'English', 'th': 'ภาษาไทย', 'vi': 'Tiếng Việt'};
const _short = {'id': 'Indonesia', 'th': 'ไทย'};

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});
  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  /// the second question: how far
  bool _far = false, _talk = false;

  @override
  void initState() {
    super.initState();
    Timer(const Duration(milliseconds: 700), _hello);
  }

  /// Huhu says it aloud: the first Mandarin the learner hears
  Future<void> _hello() async {
    if (!mounted || _far) return;
    setState(() => _talk = true);
    await firstSay(firstHello());
    if (mounted) setState(() => _talk = false);
  }

  void _never() {
    firstHush();
    FirstSteps.never();
    final nav = Navigator.of(context);
    // the lesson takes the welcome's place: back leads to Home
    nav.pushReplacement(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: 'syllabus_stage0'),
        builder: (_) => FirstLessonPage(index: 0, onHsk1: () => app.go('syllabus')),
      ),
    );
  }

  /// they know their way: no tour over Home either
  void _close([void Function()? then]) {
    for (final id in const ['home', 'syllabus']) {
      HuhuTour.I.markSeen(app, id);
    }
    Navigator.of(context).pop();
    then?.call();
  }

  /// their old progress: once some is on the phone, the welcome has nothing left to ask
  Future<void> _old() async {
    await openBackup(context);
    if (!mounted || !app.hasAnyProgress()) return;
    FirstSteps.known();
    _close();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: app,
    builder: (context, _) {
      final p = Th.pal(context);
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (did, _) {
          if (did) return;
          if (_far) {
            setState(() => _far = false);
          } else {
            SystemNavigator.pop();
          }
        },
        child: Scaffold(
          backgroundColor: p.bg,
          body: Stack(
            fit: StackFit.expand,
            children: [
              const PaintedSky(live: false),
              if (!_far) SkyVeil(from: MediaQuery.sizeOf(context).height * .36, to: MediaQuery.sizeOf(context).height * .52),
              AnimatedSwitcher(
                duration: motion(context, MD.step),
                reverseDuration: motion(context, MD.fast),
                child: _far ? _how(context) : _ask(context),
              ),
              const Positioned(left: 0, right: 0, top: 0, child: ToastHost()),
            ],
          ),
        ),
      );
    },
  );

  /// the four languages in the open (Josh, 26 Dec 2026): many phones in Indonesia speak English, and a small button for it
  /// was easy to miss. The phone's own language is already chosen; a tap changes every word on the page at once
  Widget _lang(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: app.first.langL,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: p.line),
        ),
        child: Row(
          children: [
            for (final e in _langs.entries)
              Expanded(
                child: Semantics(
                  selected: app.lang == e.key,
                  child: Press(
                    onTap: () {
                      if (app.lang != e.key) app.setLang(e.key, silent: true);
                    },
                    scale: .95,
                    label: e.value,
                    child: AnimatedContainer(
                      duration: motion(context, MD.base),
                      height: 48,
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: BoxDecoration(
                        color: app.lang == e.key ? th.acc : th.acc.withValues(alpha: 0),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Compact(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            _short[e.key] ?? e.value,
                            maxLines: 1,
                            style: F.s(16, w: FontWeight.w700, c: app.lang == e.key ? Pal.on(th.acc) : p.fg, h: 1.2),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _ask(BuildContext context) {
    final c = app.first;
    final p = Th.pal(context);
    final mq = MediaQuery.of(context);
    final low = lowRoom(context);
    final cub = Press(
      onTap: _hello,
      scale: .97,
      label: '${c.replay}: 你好',
      child: FittedBox(
        fit: BoxFit.contain,
        child: SizedBox(
          width: 300,
          height: 300,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              HuhuCub(size: 236, talking: _talk),
              Positioned(
                top: 0,
                right: 16,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                  decoration: BoxDecoration(
                    color: p.surface,
                    borderRadius: const BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24), bottomRight: Radius.circular(24), bottomLeft: Radius.circular(6)),
                    border: Border.all(color: p.line),
                  ),
                  child: Text('你好！', textScaler: TextScaler.noScaling, locale: const Locale('zh', 'CN'), style: F.s(30, family: F.hz, w: FontWeight.w700, c: p.fg, h: 1.2)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    final words = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (low) ...[_lang(context), const SizedBox(height: 12)],
        Text(c.hi, textAlign: TextAlign.center, style: F.s(17, c: p.soft)),
        const SizedBox(height: 4),
        Semantics(
          header: true,
          child: Text(
            c.ask,
            textAlign: TextAlign.center,
            style: F.s(low || MediaQuery.textScalerOf(context).scale(1) > 1.25 ? 25 : 35, w: FontWeight.w800, c: p.fg, h: 1.16, ls: -.5),
          ),
        ),
        SizedBox(height: low ? 14 : 18),
        GoBtn(label: c.never, wide: true, onTap: _never),
        const SizedBox(height: 6),
        Text(c.neverD, textAlign: TextAlign.center, style: F.s(16, c: p.soft, h: 1.35)),
        const SizedBox(height: 4),
        QuietLink(c.already, onTap: () => setState(() => _far = true)),
      ],
    );
    final side = math.max(20.0, mq.padding.left);
    if (low) {
      return Padding(
        key: const ValueKey('ask'),
        padding: EdgeInsets.fromLTRB(side, mq.padding.top + 8, math.max(20, mq.padding.right), mq.padding.bottom + 8),
        child: Row(
          children: [
            Expanded(child: cub),
            const SizedBox(width: 20),
            Expanded(child: Center(child: SingleChildScrollView(child: Paper(padding: const EdgeInsets.fromLTRB(20, 14, 20, 10), child: words)))),
          ],
        ),
      );
    }
    return LayoutBuilder(
      key: const ValueKey('ask'),
      builder: (_, bc) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: bc.maxHeight),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Padding(
                padding: EdgeInsets.fromLTRB(side, mq.padding.top + 8, math.max(20, mq.padding.right), mq.padding.bottom + 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(height: math.min(330, bc.maxHeight * .37), child: cub),
                    SizedBox(height: bc.maxHeight * .03),
                    _lang(context),
                    SizedBox(height: bc.maxHeight * .025),
                    words,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _how(BuildContext context) {
    final c = app.first;
    return CalmPage(
      key: const ValueKey('far'),
      title: '',
      bare: true,
      children: [
        SizedBox(height: MediaQuery.paddingOf(context).top + 4),
        Align(alignment: Alignment.centerLeft, child: RoundBtn(icon: I.back, label: app.t.back, onTap: () => setState(() => _far = false))),
        SkySay(c.where, sub: c.whereD),
        CalmList([
          for (var l = 1; l <= 6; l++)
            CalmRow(
              han: '$l',
              title: c.can(l),
              sub: 'HSK $l',
              onTap: () {
                FirstSteps.atLevel(l);
                _close(() => app.go('syllabus'));
              },
            ),
        ]),
        const SizedBox(height: 14),
        CalmList([
          CalmRow(
            title: c.unsure,
            sub: c.unsureD,
            onTap: () {
              FirstSteps.known();
              _close(() => app.go('placement'));
            },
          ),
          CalmRow(
            title: c.restore,
            sub: c.restoreD,
            onTap: _old,
          ),
        ]),
        const SizedBox(height: 20),
      ],
    );
  }
}
