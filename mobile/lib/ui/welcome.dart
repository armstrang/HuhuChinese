/// The first thing a new learner sees (Josh, 26 Dec 2026), in place of the tour: Huhu and one question. "Never" shows
/// Stage 0 and leads to Chapter 1; "I have" asks how far, or offers the test or the old progress.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemNavigator;

import '../app/app.dart';
import '../app/first_steps.dart';
import '../app/huhu_tour.dart';
import 'backup_sheet.dart' show openBackup;
import 'calm_kit.dart';
import 'first_lesson.dart' show openFirstStart;
import 'glass.dart';
import 'huhu_cub.dart';
import 'kit.dart' show GoBtn;
import 'live.dart' show lowRoom;
import 'shell.dart' show ToastHost, navKey;
import 'sky.dart' show PaintedSky;
import 'theme.dart';
import 'motion.dart' show fadeSwap;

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
  Timer? _helloT;

  @override
  void initState() {
    super.initState();
    _helloT = Timer(const Duration(milliseconds: 700), _hello);
  }

  @override
  void dispose() {
    _helloT?.cancel();
    firstHush();
    super.dispose();
  }

  bool _leaving = false;

  /// Huhu says it aloud: the first Mandarin the learner hears
  Future<void> _hello() async {
    if (!mounted || _far) return;
    setState(() => _talk = true);
    try {
      await firstSay(firstHello());
    } catch (_) {
    } finally {
      if (mounted) setState(() => _talk = false);
    }
  }

  /// the language and this one answer, then Stage 0, which can be skipped, then Chapter 1 or Home (Josh, 31 Dec 2026). The minutes a day are in Settings
  void _never() {
    if (_leaving) return;
    _leaving = true;
    firstHush();
    _noTour();
    FirstSteps.known();
    openFirstStart(Navigator.of(context));
  }

  /// no tour over Home for who starts from zero (it stays in Settings › Help); who studied before gets it on Home
  void _noTour() {
    for (final id in const ['home', 'syllabus']) {
      HuhuTour.I.markSeen(app, id);
    }
  }

  void _close([void Function()? then]) {
    if (_leaving) return;
    _leaving = true;
    firstHush();
    final nav = Navigator.of(context);
    if (nav.canPop()) nav.pop();
    then?.call();
  }

  /// their old progress: once some is on the phone, the welcome has nothing left to ask
  Future<void> _old() async {
    if (_leaving) return;
    await openBackup(context);
    if (!mounted || !app.hasAnyProgress()) return;
    FirstSteps.known();
    _noTour(); // (they know the app)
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
              AnimatedSwitcher(
                transitionBuilder: fadeSwap,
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
          color: p.isGround ? p.sky.pc : p.surface,
          borderRadius: BorderRadius.circular(999),
          border: p.isGround ? null : Border.all(color: p.line),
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
                        color: app.lang == e.key ? p.pick : p.pick.withValues(alpha: 0),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Compact(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            _short[e.key] ?? e.value,
                            maxLines: 1,
                            style: F.s(16, w: FontWeight.w700, c: app.lang == e.key ? p.onPick : p.fg, h: 1.2),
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
    final big = MediaQuery.textScalerOf(context).scale(1) > 1.25;
    return SunScene(
      key: const ValueKey('ask'),
      share: big ? .36 : .5,
      art: Padding(padding: const EdgeInsets.only(bottom: 4), child: cub),
      ground: Builder(
        builder: (context) {
          final g = Th.pal(context);
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _lang(context),
              SizedBox(height: low ? 10 : 18),
              Text(c.hi, textAlign: TextAlign.center, style: F.s(16, c: g.soft)),
              const SizedBox(height: 2),
              Semantics(
                header: true,
                child: Text(c.ask, textAlign: TextAlign.center, style: F.s(25, w: FontWeight.w700, c: g.fg, h: 1.18, ls: -.3)),
              ),
              SizedBox(height: low ? 12 : 18),
              GoBtn(label: c.never, wide: true, onTap: _never),
              const SizedBox(height: 7),
              Text(c.neverD, textAlign: TextAlign.center, style: F.s(14, c: g.soft, h: 1.35)),
              SizedBox(height: low ? 8 : 16),
              GroundBtn(c.already, onTap: () => setState(() => _far = true)),
            ],
          );
        },
      ),
    );
  }

  /// studied before: only the placement test opens a level (Josh, 31 Dec 2026: a list to pick from let people jump to the
  /// high ones), or the old progress; without either they start at HSK 1
  Widget _how(BuildContext context) {
    final c = app.first;
    return CalmPage(
      key: const ValueKey('far'),
      title: '',
      onBack: () => setState(() => _far = false),
      bottom: BottomAct(
        label: c.test,
        onTap: () {
          FirstSteps.known();
          _close(() {
            FirstSteps.toHome = true;
            app.go('placement');
          });
        },
      ),
      children: [
        SkySay(c.where, sub: c.whereD),
        CalmList([
          CalmRow(title: c.restore, sub: c.restoreD, onTap: _old),
          CalmRow(
            title: c.atOne,
            sub: c.atOneD,
            onTap: () {
              FirstSteps.known();
              _close(
                () => HuhuTour.I.maybeScheduleForScreen(
                  app,
                  'home',
                  bctMode: app.bctMode,
                  canPresent: () => !(navKey.currentState?.canPop() ?? true),
                  delay: const Duration(milliseconds: 700),
                ),
              );
            },
          ),
        ]),
        const SizedBox(height: 20),
      ],
    );
  }
}
