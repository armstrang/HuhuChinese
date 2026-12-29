/// The frame of the app: theme, background, the screen of the moment, the tab bar, toasts, the back button.
library;

import 'start_queue.dart' show startAskObserver;
import 'toast_floor.dart';
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../app/app.dart';
import '../app/clock_mend.dart';
import '../app/downloads.dart';
import '../app/first_steps.dart';
import '../app/haptics.dart';
import '../app/huhu_tour.dart';
import '../i18n/l10.dart' show jsTruthy;
import '../app/bct_rank.dart';
import '../app/native.dart';
import 'bct_study.dart';
import 'bct_tower.dart' show BctTowerMark;
import 'daily_talk.dart';
import 'exam.dart';
import 'fx.dart';
import 'flight.dart' show SealFlight;
import 'frame_meter.dart';
import 'glass.dart';
import 'hskk.dart';
import 'home.dart';
import 'huhu_tour_overlay.dart';
import 'keyboard.dart';
import 'land_route.dart';
import 'kit.dart';
import 'live.dart';
import 'laoshi.dart';
import 'lens.dart';
import 'memory_fit.dart';
import 'screens.dart';
import 'gate_rite.dart' show realmSealColors;
import 'motion.dart';
import 'shadowing.dart';
import 'sky.dart';
import 'splash.dart';
import 'paper.dart';
import 'peek.dart';
import 'stage.dart';
import 'lesson.dart';
import 'syllabus_screen.dart';
import 'world_shift.dart';
import 'talk.dart';
import 'theme.dart';

final navKey = GlobalKey<NavigatorState>();

class XueCiApp extends StatefulWidget {
  const XueCiApp({super.key});
  @override
  State<XueCiApp> createState() => _XueCiAppState();
}

class _XueCiAppState extends State<XueCiApp> with WidgetsBindingObserver {
  // ColorScheme.fromSeed works out whole tonal palettes: made once per theme and level colour, not on every change
  ThemeData? _th;
  (Pal, Color)? _thKey;
  ThemeData _theme(Pal p, Color acc) {
    if (_th != null && _thKey == (p, acc)) return _th!;
    _thKey = (p, acc);
    var cs = ColorScheme.fromSeed(seedColor: acc, brightness: p.brightness, primary: acc);
    if (p.black) {
      cs = cs.copyWith(
        surface: Colors.black,
        surfaceContainerLowest: Colors.black,
        surfaceContainerLow: const Color(0xff0b0b0c),
        surfaceContainer: const Color(0xff121215),
        surfaceContainerHigh: const Color(0xff1a1a1e),
        surfaceContainerHighest: const Color(0xff222227),
      );
    }
    return _th = ThemeData(
      brightness: p.brightness,
      fontFamily: F.ui,
      fontFamilyFallback: F.fallback,
      colorScheme: cs,
      scaffoldBackgroundColor: p.bg,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      pageTransitionsTheme: PageTransitionsTheme(builders: {for (final x in TargetPlatform.values) x: const LandTransitions()}),
      textSelectionTheme: TextSelectionThemeData(cursorColor: acc, selectionHandleColor: acc),
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    wireSheets();
    // a donation paid while the app showed an error is counted a while after the start, off the opening's frames
    if (!App.underTest) Future<void>.delayed(const Duration(seconds: 8), app.donSweep);
    // smaller caches on a low-memory phone, asked once the first screen is up
    if (!App.underTest) WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(fitMemory(app)));
  }

  @override
  void didHaveMemoryPressure() => memoryPressure(app);

  @override
  void dispose() {
    Native.I.setBackupPreview(null);
    Native.I.onBackupOverflow = null;
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() => setState(() {});

  @override
  void didChangeLocales(List<Locale>? locales) {
    if (app.langPref == 'auto' && app.sysLang() != app.lang) app.setLang('auto', silent: true);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.paused ||
        s == AppLifecycleState.inactive ||
        s == AppLifecycleState.hidden ||
        s == AppLifecycleState.detached) {
      app.timesLeft++;
      app.lm.pause();
      app.store.flush();
      if (!App.underTest) unawaited(app.driveSync.syncIfDue(app, onBackground: true));
    }
    if (s == AppLifecycleState.resumed) {
      app.followTimeZone();
      mendClock(app);
      if (!App.underTest) unawaited(app.recheckSpeech());
      if (Native.I.isAndroid) unawaited(Downloads.I.refresh());
      if (!App.underTest) unawaited(app.driveSync.syncIfDue(app));
      if (!App.underTest) unawaited(app.donSweep(again: true));
      app.changed();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final platform = WidgetsBinding.instance.platformDispatcher.platformBrightness;
        final p = palFor(app.theme, platform, now: DateTime.fromMillisecondsSinceEpoch(app.nowMs())).world(app.bctMode);
        // one colour a world: HSK red (or jade), BCT blue
        final acc = p.sky.primary;
        final r = app.lm.realm();
        return MaterialApp(
          navigatorKey: navKey,
          navigatorObservers: [startAskObserver],
          debugShowCheckedModeBanner: false,
          title: 'Huhu Chinese',
          locale: Locale(app.lang),
          supportedLocales: const [Locale('id'), Locale('en'), Locale('th'), Locale('vi')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: _theme(p, acc),
          builder: (c, child) {
            final mq = MediaQuery.of(c);
            final fs = mq.textScaler.scale(1).clamp(.85, 1.6);
            return MediaQuery(
              data: mq.copyWith(textScaler: TextScaler.linear(fs)),
              child: Th(
                p: p,
                acc: acc,
                rc: p.realm(r, band: app.band),
                low: app.fx == 'low',
                full: app.fx == 'full',
                fs: fs,
                tick: app.tick,
                child: BackdropGroup(
                  child: AnnotatedRegion<SystemUiOverlayStyle>(
                    value: p.bars(),
                    child: child!,
                  ),
                ),
              ),
            );
          },
          home: const Shell(),
        );
      },
    );
  }
}

/// the bar stands on the four places it names, and nowhere else: a page opened from one of them has its way back at the
/// top and the whole height for itself (Josh, 28 Dec 2026)
bool _showTabs(BuildContext context) {
  final s = app.screen;
  final root = switch (s) {
    'home' || 'hskk' || 'exam' || 'bctstats' => true,
    'talk' => !app.talkActive,
    'soul' => app.soulTab == 0,
    _ => false,
  };
  return root &&
      MediaQuery.viewInsetsOf(context).bottom <= 80 &&
      !app.menuOpen &&
      !app.inExam &&
      app.mockPick.isEmpty &&
      !(s == 'home' && (FirstSteps.due || FirstSteps.small)) &&
      !runLive;
}

/// a round of Cards or Quiz on its way: nothing but the question (its own bottom edge holds Next)
bool get runLive {
  if (liveOn(app.screen)) return true;
  if (app.screen != 'quiz' && app.screen != 'card') return false;
  final r = app.runner.run;
  // the round is made with the screen's first frame
  if (r == null || r.mode != app.screen) return true;
  // a simulation, its opening and its result: their button stands on the bottom edge
  if (r.mock != null) return true;
  return (r.cur != null || r.coach != null) && r.brk == null;
}

/// screens whose main button stands on the bottom edge: a toast comes down from the top there, never over the button
/// Home's four practices stand right over the tab bar: a toast comes down over the open sky there, under the HSK | BCT
/// switch
bool toastOnSky(BuildContext c) => !runLive && (app.screen == 'home' || (app.screen == 'syllabus' && !lowRoom(c)));

bool toastOnTop() => runLive || (app.screen == 'home' && (FirstSteps.due || FirstSteps.small)) || const ['session', 'syllabus', 'laoshi', 'paper', 'grammar', 'ear', 'placement', 'bt'].contains(app.screen);

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  bool _readySent = false;
  String? _shown;
  double? _world;
  // the opening plays once, on a start that opens on Home
  late bool _splash = splashOn && app.screen == 'home';

  void _on() => setState(() {});

  int _splashN = 0;

  @override
  void initState() {
    super.initState();
    FrameMeter.boot();
    app.addListener(_on);
    splashReplay.addListener(_replay);
    // before Home is built, so its pieces start hidden
    splashT.value = _splash ? 0 : splashDone;
    splashPlaying.value = _splash;
  }

  // Settings › Play the opening: back on Home, its pieces hidden, the opening again
  void _replay() {
    if (splashReplay.value == null || !mounted || _splash) return;
    app.go('home');
    splashT.value = 0;
    splashOrb.value = 0;
    sky.rise.jump(0);
    splashPlaying.value = true;
    setState(() {
      _splash = true;
      _splashN++;
    });
  }

  @override
  void dispose() {
    _optTimer?.cancel();
    _optTimer = null;
    _scrollRest?.cancel();
    _scrollRest = null;
    _scrollsActive = 0;
    scrolling.value = false;
    app.removeListener(_on);
    splashReplay.removeListener(_replay);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final th = Th.themeOf(context);
    if (!_readySent) {
      _readySent = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Native.I.ready();
        // the tour, the goal sheet or a welcome wait until the opening is over
        if (mounted && !_splash) startTasks(context);
      });
    }
    final s = app.screen;
    final calm = calmOf(context);
    final prevShown = _shown;
    final prevWorld = _world;
    final gTarget = app.band && jsTruthy(app.lm.lvInfo?['gs']) ? 1.0 : 0.0;
    final wTarget = app.bctMode ? 1.0 : 0.0;
    if (s != prevShown) {
      _shown = s;
      _scrollRest?.cancel();
      _scrollsActive = 0;
      _setScrolling(false);
      if (!_splash) _scheduleTour(s, app.bctMode);
    }
    if (prevWorld != null && prevWorld != wTarget && !_splash) {
      _scheduleTour(s, app.bctMode);
    }
    _world = wTarget;
    final needsSkySync = s != prevShown ||
        (!sky.gating.value && sky.gate.target != gTarget) ||
        prevWorld != wTarget;
    if (needsSkySync) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (s != prevShown) {
          final closing = prevShown != null && rootIndex(prevShown) < 0;
          final tabMove = prevShown != null && rootIndex(prevShown) >= 0 && rootIndex(s) >= 0;
          final mode = SkyCtl.modeOf(s);
          sky.bare.value = SkyCtl.bareOf(s) || liveOn(s);
          final opening = !closing && rootIndex(s) < 0 && !calm;
          if (prevShown == null || closing) {
            sky.m.jump(mode);
          } else if (opening || (tabMove && !calm)) {
            // (the stage puts the painting in place)
          } else if (sky.m.target != mode) {
            sky.m.to(mode, Spr.glide, calm: calm);
          }
        }
        if (!sky.gating.value && sky.gate.target != gTarget) sky.gate.jump(gTarget);
        if (prevWorld == null) {
          sky.world.jump(wTarget);
        } else if (prevWorld != wTarget) {
          sky.world.to(wTarget, Spr.world, calm: calm);
        }
      });
    }
    final tabs = _showTabs(context);
    const lowClipScreens = {'quiz', 'card', 'exam', 'hskk', 'talk', 'stats', 'bctstats', 'laoshi', 'soul', 'list', 'grammar', 'koleksi', 'recap'};
    final lowClip = tabs && lowRoom(context) && lowClipScreens.contains(s);
    final lowBottom = lowClip ? TabBar2.lowReserve(context) : 0.0;
    final tabDur = motion(context, MD.base);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (did, _) {
        if (!did) back(context);
      },
      child: Listener(
        onPointerDown: (_) => fxWake.value++,
        child: Scaffold(
          backgroundColor: th.p.bg,
          resizeToAvoidBottomInset: false,
          body: Stack(
            children: [
              // v14: the painted sky, tall on Home and low elsewhere, fading into the page
              const Positioned.fill(child: _SkyHost()),
              // v14: the stage (swipes between the tab screens, pages that grow out of their buttons); it steps aside
              // while the gate's rite shows the sky alone
              // (round 2: the stage alone makes room for the keyboard, so fields stay in view and the sky stays still)
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.only(bottom: lowBottom),
                  child: ClipRect(
                    key: const ValueKey('stage_viewport'),
                    clipBehavior: lowClip ? Clip.hardEdge : Clip.none,
                    child: MediaQuery.removePadding(
                      context: context,
                      removeBottom: lowClip,
                      child: _Gated(
                        child: KeyboardRoom(
                          child: NotificationListener<ScrollNotification>(
                            onNotification: _scrollNote,
                            child: ScreenStage(
                              build: (s) => ValueListenableBuilder<String?>(
                                valueListenable: liveIn,
                                builder: (_, live, child) => PaleSky(on: SkyCtl.bareOf(s) || live == s, child: child!),
                                child: screenFor(s),
                              ),
                              keyOf: (s) => s == 'list' || focusScreens.contains(s)
                                  ? 'f:$s'
                                  : (s == 'home' && app.bctMode ? 'home:bct' : s),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: IgnorePointer(
                  ignoring: !tabs,
                  child: AnimatedSlide(
                    offset: tabs ? Offset.zero : const Offset(0, 1.2),
                    duration: tabDur,
                    curve: tabs ? Curves.easeOutCubic : Curves.easeInCubic,
                    child: AnimatedOpacity(
                      opacity: tabs ? 1 : 0,
                      duration: tabDur,
                      child: const _Gated(
                        child: Rise(4, child: RepaintBoundary(child: HuhuTourAnchor(id: 'shell.tabs', child: TabBar2()))),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: toastOnTop() || toastOnSky(context) ? 0 : null,
                bottom: toastOnTop() || toastOnSky(context) ? null : 0,
                child: const _Gated(child: RepaintBoundary(child: ToastHost())),
              ),
              // HSK ↔ BCT: the mist wall over everything
              const Positioned.fill(child: WorldShiftLayer()),
              const Positioned.fill(child: HuhuTourOverlay()),
              const Positioned.fill(child: FrameMeterView()),
              if (_splash)
                Positioned.fill(
                  child: RepaintBoundary(
                    child: Splash(
                      key: ValueKey(_splashN),
                      onDone: () {
                        if (!mounted) return;
                        splashPlaying.value = false;
                        setState(() => _splash = false);
                        startTasks(context);
                        _scheduleTour(app.screen, app.bctMode);
                      },
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _scheduleTour(String screen, bool bctMode) {
    // one thing at a time: no spotlight over a learner's first steps
    if (FirstSteps.due || FirstSteps.small) return;
    if ((screen == 'stats' || screen == 'soul') && app.soulTab != 0) return;
    HuhuTour.I.maybeScheduleForScreen(
      app,
      screen,
      bctMode: bctMode,
      canPresent: () => mounted && !_splash && !(navKey.currentState?.canPop() ?? false),
    );
  }
}

Widget screenFor(String s) => switch (s) {
  'home' => app.bctMode ? const BctStudyScreen() : const HomeScreen(),
  'laoshi' => const LaoshiScreen(),
  'stats' => const SoulScreenHost(),
  'soul' => const SoulScreenHost(),
  'hskk' => const HskkScreen(),
  'exam' => const ExamScreen(),
  'hkrun' => HkRunScreen(key: ValueKey('hkrun-${app.hkSeq}')),
  'paper' => PaperScreen(key: ValueKey('paper-${app.paperSeq}')),
  'talk' => const TalkScreen(),
  'shadowing' => const ShadowingScreen(),
  'bctshadow' => const ShadowingScreen(bctOnly: true),
  'dailytalk' => const DailyTalkScreen(),
  'syllabus' => const SyllabusScreen(),
  'lesson' => const LessonScreen(),
  _ => FocusScreenHost(mode: s),
};

/// Android's back button: an open tour or sheet closes first, then the screen goes back; on Home the app
/// leaves.
void back(BuildContext context) {
  if (HuhuTour.I.active) {
    HuhuTour.I.dismiss(app);
    return;
  }
  if (Peek.open) {
    Peek.close();
    return;
  }
  if (app.backHook != null && app.backHook!()) return;
  if (app.screen == 'home') {
    SystemNavigator.pop();
    return;
  }
  app.go(app.backTarget());
}

/// the tab bar (v14, prototype): a frosted pill with Study, HSKK (Bicara in the BCT world) and Tests, each a hanzi and
/// its name on one line; the open one sits on a pill of the theme's accent that stretches as it slides and can be
/// dragged. Beside it, apart, the realm's (or the rank's) seal.
class TabBar2 extends StatelessWidget {
  const TabBar2({super.key});
  static const tabs = ['home', 'hskk', 'exam'];
  static const height = 54.0;
  static const lowHeight = 52.0;
  static const lowGap = 8.0;

  /// Vertical space reserved below the clipped screen viewport in landscape so content stays clear of TabBar2.
  static double lowReserve(BuildContext context) => MediaQuery.paddingOf(context).bottom + lowHeight + lowGap + 4;

  /// the tab a screen belongs to (List, Cards and Quiz live under Study)
  static int tabOf(String s) => switch (s) {
    'home' || 'list' || 'card' || 'quiz' || 'grammar' || 'bct' || 'ear' => 0,
    'hskk' || 'talk' || 'shadowing' || 'bctshadow' || 'dailytalk' => 1,
    'exam' || 'paper' => 2,
    _ => -1,
  };

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final bct = app.bctMode;
    final names = [t.tabHsk, t.tabTalk, t.tabExam];
    const han = ['学', '说', '考'];
    final destinations = [tabs[0], bct ? 'talk' : tabs[1], tabs[2]];
    final cur = tabOf(app.screen);
    final bottom = MediaQuery.paddingOf(context).bottom;
    final w = MediaQuery.sizeOf(context).width;
    final barW = (w - 32).clamp(0, 460).toDouble();
    final low = lowRoom(context);
    final barH = low ? lowHeight : height;
    final gap = low ? lowGap : 10.0;
    final on = p.onPick;
    final atLeft = low && app.screen == 'home';
    return Padding(
      padding: EdgeInsets.only(bottom: bottom + gap, left: atLeft ? 10 : 0),
      // a phone lying down: on Home the bar stays under the scenery at the left, off the four practices
      child: AnimatedAlign(
        duration: motion(context, MD.step),
        curve: Curves.easeOutCubic,
        alignment: Alignment(atLeft ? -1 : 0, 0),
        heightFactor: 1,
        child: SizedBox(
          width: atLeft ? w * .46 - 22 : barW,
          height: barH,
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  container: true,
                  label: t.modesL,
                  child: Glass(
                    radius: 999,
                    frost: true,
                    steady: true,
                    child: Compact(
                      max: 1.1,
                      child: LensRow(
                        count: tabs.length,
                        selected: cur,
                        height: barH,
                        padding: EdgeInsets.all(low ? 4 : 5),
                        widths: (total, sel) {
                          final u = total / 3;
                          return [u, u, u];
                        },
                        onSelect: (i) => app.go(destinations[i]),
                        pos: pagerPos,
                        lens: (c, sel, drag) => sel < 0 ? const SizedBox() : const PriLens(),
                        item: (c, i, o) {
                          final col = o ? on : p.soft;
                          return Press(
                            onTap: () {
                              if (app.screen == destinations[i]) {
                                app.scrollTop++;
                                app.changed();
                              } else {
                                app.go(destinations[i]);
                              }
                            },
                            scale: .92,
                            label: names[i],
                            selected: o,
                            child: Center(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 6),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      AnimatedDefaultTextStyle(
                                        duration: motion(context, MD.base),
                                        style: F.s(15, family: F.hz, w: FontWeight.w700, c: col, h: 1),
                                        child: Text(han[i], locale: const Locale('zh', 'CN')),
                                      ),
                                      const SizedBox(width: 6),
                                      AnimatedDefaultTextStyle(
                                        duration: motion(context, MD.base),
                                        style: F.s(13, w: FontWeight.w600, c: col),
                                        child: Text(names[i], maxLines: 1),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SoulOrbButton(size: barH),
            ],
          ),
        ),
      ),
    );
  }
}

/// the Soul Sea button beside the tab bar: the realm's red seal (see _SoulStampState)
class SoulOrbButton extends StatefulWidget {
  final double size;
  const SoulOrbButton({super.key, this.size = 64});
  @override
  State<SoulOrbButton> createState() => _SoulStampState();
}

/// v1.6 (Josh): the Soul Sea's button is a red seal (印) with the realm's name written top to bottom, a little
/// askew like a stamp pressed by hand; a new realm stamps it again (≈250 ms; a fade with "remove animations"), a
/// thin gold line round it while the Soul Sea is open. HSK realm and BCT rank track separately so switching modes
/// never fires a false breakthrough stamp.
class _SoulStampState extends State<SoulOrbButton> with TickerProviderStateMixin {
  late final AnimationController _a = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 250),
    value: 1,
  );
  // v14 · hidup: words that grew land in the seal and it swells once
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 560));

  void _onPulse() {
    if (!mounted || calmOf(context)) return;
    Hx.seal();
    _pulse.forward(from: 0);
  }

  static int? _shownHsk;
  static int? _shownBct;

  @override
  void initState() {
    super.initState();
    app.addListener(_onApp);
    SealFlight.pulse.addListener(_onPulse);
    _shownHsk ??= app.lm.realm();
    _shownBct ??= app.bctInfo.rank;
  }

  void _onApp() {
    if (!mounted) return;
    final hsk = app.lm.realm();
    final bct = app.bctInfo.rank;
    final stamped = app.bctMode
        ? (_shownBct != null && _shownBct != bct)
        : (_shownHsk != null && _shownHsk != hsk);
    _shownHsk = hsk;
    _shownBct = bct;
    if (stamped) {
      if (calmOf(context)) {
        _a.value = 1;
      } else {
        _a.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    app.removeListener(_onApp);
    SealFlight.pulse.removeListener(_onPulse);
    _pulse.dispose();
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final t = app.t;
    final bct = app.bctMode;
    final on = bct ? app.screen == 'bctstats' : (app.screen == 'soul' || app.screen == 'stats');
    final r = app.lm.realm();
    final name = bct ? BctRank.names[app.bctInfo.rank] : (r >= 0 && r < app.rn.length ? app.rn[r] : app.rn.first);
    final calm = calmOf(context);
    final size = widget.size;
    final w = size * .93, hgt = size * .98;
    final chars = name.characters.toList();
    final fs = w * (chars.length > 2 ? .3 : .39);
    // v14: past the mortal world each realm has its own seal (飞升 turns gold once the gate is open)
    final rs = !bct && r >= 7 ? realmSealColors(r, open: app.band) : null;
    final sealInk = rs != null ? rs[2] : cream;
    final turn = motion(context, MD.step);
    // (it stands up straight as the Soul Sea opens out of it, and leans again when the sea has drained back)
    final seal = AnimatedRotation(
      turns: on ? 0 : -.07 / (2 * math.pi),
      duration: turn,
      curve: MD.enter,
      child: AnimatedContainer(
        duration: turn,
        width: w,
        height: hgt,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: rs != null ? rs[1] : th.p.sky.ground,
          border: on
              ? Border.all(color: th.p.sky.goldBar, width: 2.5)
              : (rs != null && rs[3].a > 0 ? Border.all(color: rs[3], width: 1.5) : null),
        ),
        alignment: Alignment.center,
        padding: EdgeInsets.all(w * .07),
        // the seal keeps its size with large text (the name is the picture, the label carries it for TalkBack)
        child: FittedBox(
          child: MediaQuery.withNoTextScaling(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final c in chars)
                  Text(
                    c,
                    locale: const Locale('zh', 'CN'),
                    style: F.s(fs, family: F.brush, c: sealInk, h: .98),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    return Press(
      onTap: () {
        if (on) {
          if (!bct && app.soulTab != 0) {
            app.go('soul');
          } else {
            app.scrollTop++;
            app.changed();
          }
        } else {
          // from the BCT home the rank tower becomes the word city
          if (bct && app.screen == 'home' && BctTowerMark.openCity()) return;
          app.go(bct ? 'bctstats' : 'soul');
        }
      },
      scale: .92,
      label: '${bct ? t.bstTitle : t.tabSoul} · $name',
      selected: on,
      child: RepaintBoundary(
        child: SizedBox(
          key: SealFlight.seal,
          width: size,
          height: size,
          child: Center(
            child: AnimatedBuilder(
              animation: Listenable.merge([_a, _pulse]),
              child: seal,
              builder: (c, child) {
                final v = Curves.easeOutBack.transform(_a.value.clamp(0, 1).toDouble());
                if (calm) return Opacity(opacity: _a.value, child: child);
                // pressed down from above: big and faint, then down onto the bar; a landing word swells it once
                final sw = _pulse.isAnimating ? math.sin(math.pi * _pulse.value) : 0.0;
                return Opacity(
                  opacity: (_a.value * 2).clamp(0, 1).toDouble(),
                  child: Transform.scale(scale: (1.45 - .45 * v) * (1 + .14 * sw), child: child),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// toasts: a frosted capsule above the tab bar
class ToastHost extends StatelessWidget {
  /// a fixed place this far under the status bar (a page pushed over the shell has a host of its own)
  final double? at;
  const ToastHost({super.key, this.at});
  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    // round 7: above a bottom bar that marks itself (the talk composers), never on its Send or mic; and whether the
    // tab bar shows is read when a toast comes (it was read once, so after a talk a toast sat on the tab bar)
    return ListenableBuilder(
      listenable: Listenable.merge([app.toastV, toastFloor, app]),
      builder: (c, _) {
        final v = app.toastV.value;
        final floor = toastFloor.value;
        final tabs = _showTabs(c);
        final low = lowRoom(c);
        final onSky = at == null && toastOnSky(c);
        final top = at != null || onSky || toastOnTop();
        final safe = MediaQuery.paddingOf(c);
        // on Home and the Chapter Map: on the sky, under the page's own bar (a phone lying down: in the scenery's half,
        // off the practices). In a round the question stands right under the head, so the notice covers the head for a
        // moment, never the question
        final pad = top
            ? EdgeInsets.fromLTRB(
                onSky && low ? 14 + safe.left : 24,
                safe.top + (at ?? (onSky ? (low ? 62 : (app.screen == 'home' ? 116 : 142)) : (runLive ? 6 : 66))),
                onSky && low ? MediaQuery.sizeOf(c).width * .54 + 14 : 24,
                0,
              )
            : EdgeInsets.fromLTRB(
                24,
                0,
                24,
                math.max(bottom + (tabs ? (low ? TabBar2.lowHeight + TabBar2.lowGap + 8 : 86) : 20), floor + 10),
              );
        return IgnorePointer(
        ignoring: v == null,
        child: AnimatedSwitcher(
          duration: motion(c, MD.base),
          reverseDuration: motion(c, MD.fast),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          // it comes from the edge it stands at
          transitionBuilder: (w, a) => FadeTransition(
            opacity: a,
            child: SlideTransition(
              position: Tween(begin: Offset(0, top ? -.2 : .3), end: Offset.zero).animate(a),
              child: w,
            ),
          ),
          child: v == null
              ? const SizedBox(key: ValueKey(0))
              : Padding(
                  key: ValueKey(v.id),
                  padding: pad,
                  child: GestureDetector(
                    onTap: () => app.toastV.value = null,
                    child: Semantics(
                      liveRegion: true,
                      button: true,
                      onTapHint: app.t.close,
                      child: Glass(
                        radius: v.ms > 2000 ? 22 : 999,
                        frost: true,
                        steady: true,
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                        child: Text(
                          v.msg,
                          textAlign: TextAlign.center,
                          style: F.s(14, w: FontWeight.w600, c: Th.themePal(c).fg, h: 1.35),
                        ),
                      ),
                    ),
                  ),
                ),
        ),
      );
      },
    );
  }
}

Timer? _optTimer;

/// work after the first frame: the tour or the goal sheet on a first start, a welcome back, the model fit
void startTasks(BuildContext context) {
  _optTimer?.cancel();
  _optTimer = Timer(const Duration(seconds: 6), () {
    _optTimer = null;
    app.maybeOptimize();
  });
  for (final f in app.startHooks) {
    f(context);
  }
}

/// hidden (state kept) while the gate's rite plays
class _Gated extends StatelessWidget {
  final Widget child;
  const _Gated({required this.child});
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: sky.gating,
    child: child,
    builder: (c, g, child) =>
        Visibility(visible: !g, maintainState: true, maintainAnimation: true, maintainSize: true, child: child!),
  );
}

/// v14 · sutra (Josh: "scroll is not smooth at 60 and 120 Hz"): any scroll on the stage (a finger or a fling) rests the
/// blur behind floating glass, the mist and the orb's turn until it has stopped for 120 ms
Timer? _scrollRest;
int _scrollsActive = 0;
// a scroll can start inside a layout (a page grew shorter under a scrolled list and springs back): then the change
// waits for the end of the frame, since listeners may not rebuild during one
void _setScrolling(bool v) {
  final b = SchedulerBinding.instance;
  if (b.schedulerPhase == SchedulerPhase.persistentCallbacks) {
    b.addPostFrameCallback((_) => scrolling.value = v);
  } else {
    scrolling.value = v;
  }
}

bool _scrollNote(ScrollNotification n) {
  if (n is ScrollStartNotification) {
    _scrollsActive++;
    _scrollRest?.cancel();
    _setScrolling(true);
  } else if (n is ScrollEndNotification) {
    _scrollsActive = math.max(0, _scrollsActive - 1);
    if (_scrollsActive == 0) {
      _scrollRest?.cancel();
      _scrollRest = Timer(const Duration(milliseconds: 120), () => scrolling.value = false);
    }
  }
  return false;
}

/// the painting, built again when the screen changes (it stirs only on Home). v14 · sutra: wherever it is still (every
/// screen but Home, and anything on the stage moving) it is drawn from a picture, so a scroll or a move never paints
/// the mountains again; when the painting itself changes (its shape, the world, the theme) the picture is made anew
class _SkyHost extends StatefulWidget {
  const _SkyHost();
  @override
  State<_SkyHost> createState() => _SkyHostState();
}

class _SkyHostState extends State<_SkyHost> {
  final _snap = SnapshotController();

  @override
  void initState() {
    super.initState();
    stageSnap.addListener(_sync);
    app.addListener(_sync);
    sky.all.addListener(_changed);
    _sync();
  }

  @override
  void dispose() {
    stageSnap.removeListener(_sync);
    app.removeListener(_sync);
    sky.all.removeListener(_changed);
    if (!sky.under.watched) sky.under.rest(0);
    _snap.dispose();
    super.dispose();
  }

  void _sync() => _snap.allowSnapshotting = stageSnap.allowSnapshotting || app.screen != 'home';

  void _changed() {
    if (_snap.allowSnapshotting) _snap.clear();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: SnapshotWidget(
      controller: _snap,
      mode: SnapshotMode.permissive,
      child: ListenableBuilder(
        listenable: app,
        builder: (c, _) => PaintedSky(live: app.screen == 'home'),
      ),
    ),
  );
}
