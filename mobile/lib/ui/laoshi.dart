/// Laoshi Huhu (老师): Kabut Hidup zero-scroll click-click pavilion UI, subtle living orb aura,
/// 5-axis radial ink radar, 7-day forgetting weather chart with comfort threshold, continuous
/// ink-bead timeline, calligraphic 田字格 leech dissector, 10 mastery scrolls, and post-session
/// closure strip. Zero AI branding, zero TTS voice, zero chat box.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/laoshi.dart';
import '../app/laoshi_coach.dart';
import '../app/laoshi_coach_i18n.dart';
import '../app/laoshi_counsel.dart';
import '../app/laoshi_i18n.dart';
import '../app/stats_analytics.dart' show AdvStats;
import '../app/syllabus.dart';
import '../app/haptics.dart';
import '../app/lesson.dart' show LessonNav;
import '../app/runner.dart' show Run;
import '../data/bct_topics.dart' show bctTopicName;
import '../data/pinyin.dart' show bareSyl, tone;
import '../data/words.dart' show Word;
import 'backup_sheet.dart';
import 'focus.dart' show Capsule;
import 'glass.dart';
import 'huhu_art.dart';
import 'huhu_tour_overlay.dart';
import 'icons.dart';
import 'kit.dart';
import 'laoshi_counsel_sheet.dart';
import 'lesson.dart' show lessonChapter;
import 'motion.dart';
import 'qi.dart';
import 'live.dart' show PaperLight;
import 'theme.dart';
import 'widgets.dart' show MainBtn;
import 'word_ui.dart';
import 'write_sheet.dart';

part 'laoshi_stages.dart';
part 'laoshi_painters.dart';
part 'laoshi_pages.dart';

/// Huhu's face with his name: the way to him on Home's orb and on the roof of the BCT tower (Josh, 23 Dec 2026: without
/// it nobody sees that the orb is Laoshi Huhu). The control around it carries the label.
class LaoshiSign extends StatelessWidget {
  final bool bct, small;
  const LaoshiSign({super.key, this.bct = false, this.small = false});
  static double heightOf(bool small) => small ? 42 : 50;
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final d = heightOf(small);
    final dark = p.dark;
    List<BoxShadow>? drop(double a) => th.low
        ? null
        : [BoxShadow(color: Colors.black.withValues(alpha: a), blurRadius: 10, offset: const Offset(0, 3))];
    return ExcludeSemantics(
      child: SizedBox(
        height: d,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.centerLeft,
          children: [
            Padding(
              padding: EdgeInsets.only(left: d / 2),
              child: Container(
                padding: EdgeInsets.fromLTRB(d / 2 + 6, small ? 5 : 8, small ? 11 : 14, small ? 5 : 8),
                decoration: BoxDecoration(
                  color: p.cardC,
                  border: Border.all(color: dark ? p.sky.goldBar.withValues(alpha: .7) : p.line, width: 1),
                  borderRadius: BorderRadius.circular(99),
                  boxShadow: drop(.16),
                ),
                child: Compact(
                  max: 1.15,
                  child: Text(
                    LaoshiCopy(app.lang).brand,
                    maxLines: 1,
                    style: F.s(small ? 13 : 14, w: FontWeight.w800, c: p.fg, h: 1.2),
                  ),
                ),
              ),
            ),
            Container(
              width: d,
              height: d,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: p.sky.mint,
                border: Border.all(color: dark ? p.sky.goldBar : p.cardC, width: dark ? 1.5 : 3),
                boxShadow: drop(.22),
              ),
              child: ClipOval(
                child: Center(child: HuhuMascot(pose: HuhuPose.study, bct: bct, size: d * .84)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The glass ball of Home's orb and its slow breath, on the shared `qiT` clock: lit from the top left, so the words'
/// lights stand out on the painting by day as by night.
class LaoshiOrbAura extends StatelessWidget {
  final LaoshiMood mood;
  final Widget child;
  final double pad;

  const LaoshiOrbAura({
    super.key,
    required this.mood,
    required this.child,
    this.pad = 6,
  });

  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p, sp = p.sky;
    final dark = p.dark;
    final glass = RadialGradient(
      center: const Alignment(-.3, -.4),
      radius: 1.05,
      colors: dark
          ? [Color.lerp(p.cardC, sp.halo, .42)!, Color.lerp(p.cardC, sp.halo, .16)!, p.cardC]
          : [p.cardC, Color.lerp(p.cardC, sp.halo, .3)!, Color.lerp(p.cardC, sp.goldBar, .3)!],
      stops: const [0, .5, 1],
    );
    final tint = switch (mood) {
      LaoshiMood.calm => sp.skytInk,
      LaoshiMood.alert => sp.primary,
      LaoshiMood.gentle => sp.mintInk,
      LaoshiMood.triumph => sp.goldBar,
      LaoshiMood.warm => sp.goldBar,
    };
    final calm = calmOf(context) || noBlur;
    return ValueListenableBuilder<double>(
      valueListenable: qiT,
      builder: (c, t, ch) {
        final phase = calm ? 0.5 : (0.5 + 0.5 * math.sin(t * 1.45));
        final alpha = 0.16 + 0.14 * phase;
        return Container(
          padding: EdgeInsets.all(pad),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: (dark ? sp.goldBar : sp.primary).withValues(alpha: .5 + .2 * phase), width: 1.8),
            gradient: glass,
            boxShadow: noBlur
                ? null
                : [
                    BoxShadow(
                      color: tint.withValues(alpha: alpha),
                      blurRadius: 12 + 6 * phase,
                      spreadRadius: 1.5 * phase,
                    ),
                  ],
          ),
          child: ch,
        );
      },
      child: child,
    );
  }
}

/// Calibrated post-session reflection strip embedded cleanly inside HSK & BCT Done summaries.
class LaoshiClosingStrip extends StatelessWidget {
  final int ok;
  final int total;
  final bool bct;

  const LaoshiClosingStrip({
    super.key,
    required this.ok,
    required this.total,
    this.bct = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final sp = p.sky;
    final copy = LaoshiCopy(app.lang);
    final res = LaoshiEngine.closureRemark(app, ok: ok, total: total, bct: bct);
    final badgeBg = switch (res.mood) {
      LaoshiMood.triumph => sp.pc,
      LaoshiMood.gentle => sp.mint,
      _ => sp.skyt,
    };
    final badgeInk = switch (res.mood) {
      LaoshiMood.triumph => sp.onPc,
      LaoshiMood.gentle => sp.mintInk,
      _ => sp.skytInk,
    };
    return Press(
      onTap: () => app.go('laoshi'),
      scale: 0.975,
      label: '${copy.brand}: ${res.text}',
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          decoration: BoxDecoration(
            color: p.sunk,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.line, width: 1),
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: badgeBg,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  copy.sealZh,
                  textScaler: TextScaler.noScaling,
                  style: F.s(13, family: F.hz, w: FontWeight.w700, c: badgeInk, h: 1),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      copy.brand,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: F.s(12, w: FontWeight.w700, c: p.fg),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      res.text,
                      style: F.s(12.5, c: p.soft, h: 1.35),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon2(I.chevRight, size: 16, color: p.soft),
            ],
          ),
        ),
      ),
    );
  }
}

class LaoshiScreen extends StatefulWidget {
  const LaoshiScreen({super.key});

  @override
  State<LaoshiScreen> createState() => _LaoshiScreenState();
}

/// true while a page of Laoshi Huhu other than the main one is open: its own button stands where the tab bar was
final laoshiSub = ValueNotifier<bool>(false);

/// the pages of Laoshi Huhu: the main one, and what opens from it
enum LaoshiView { main, proof, ready, forget, five, mirror, words, tools }

class _LaoshiScreenState extends State<LaoshiScreen> {
  LaoshiView _view = LaoshiView.main;
  LaoshiView _from = LaoshiView.main; // where the open page goes back to
  int _mirrorSub = 0; // 0=5 Pilar Radar, 1=7 Hari Weather
  int _leechIdx = 0;
  int _chapter = 0; // 0=Dasar, 1=Suara, 2=Kerja
  bool get _bct => app.bctMode;
  String? _focusEl;
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _consumeHooks();
    if (_bct) {
      app.ensureBct().then((_) {
        if (mounted) setState(() {});
      });
    }
    app.addListener(_onApp);
  }

  @override
  void didUpdateWidget(covariant LaoshiScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _consumeHooks();
  }

  @override
  void dispose() {
    app.removeListener(_onApp);
    if (app.backHook == _back) app.backHook = null;
    _scroll.dispose();
    super.dispose();
  }

  void _onApp() {
    if (!mounted) return;
    _consumeHooks();
    setState(() {});
  }

  void _consumeHooks() {
    if (app.laoshiFocusEl != null) {
      _focusEl = app.laoshiFocusEl;
      app.laoshiFocusEl = null;
      _view = LaoshiView.mirror;
      _from = LaoshiView.main;
    }
    if (app.laoshiInitTab != null) {
      _view = const [LaoshiView.main, LaoshiView.mirror, LaoshiView.words, LaoshiView.tools][app.laoshiInitTab!.clamp(0, 3)];
      _from = LaoshiView.main;
      app.laoshiInitTab = null;
    }
  }

  void _open(LaoshiView v) {
    setState(() {
      _from = _view == v ? LaoshiView.main : _view;
      _view = v;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  bool _back() {
    if (_view == LaoshiView.main) return false;
    setState(() {
      _view = _from;
      _from = LaoshiView.main;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
    return true;
  }

  Future<void> _runAction(LaoshiAction action, {String? payload, List<Word> words = const []}) async {
    switch (action) {
      case LaoshiAction.writeSheet:
        final snap = LaoshiEngine.compute(app, bctMode: _bct, focusElOverride: _focusEl);
        final item = snap.leeches.isNotEmpty ? snap.leeches.first : null;
        if (item != null && mounted) {
          await openWriteSheet(context, hanzi: item.hanzi, pinyin: item.pinyin, meaning: item.meaning);
        } else if (mounted) {
          final lvWords = app.by(app.lm.baseLevel().clamp(1, 6));
          if (lvWords.isNotEmpty) {
            final w = lvWords.first;
            await openWriteSheet(context, hanzi: w.h, pinyin: w.p, meaning: app.m1(w));
          }
        }
      case LaoshiAction.backup:
        if (mounted) openBackup(context);
      default:
        await runLaoshiAction(action, payload: payload, words: words);
    }
  }

  void _toMain() {
    setState(() {
      _view = LaoshiView.main;
      _from = LaoshiView.main;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    if (app.screen == 'laoshi') app.backHook = _back;
    final copy = LaoshiCopy(app.lang);
    final cc = CoachCopy(app.lang);
    final snap = LaoshiEngine.compute(app, bctMode: _bct, budgetMin: _bct ? null : 20, focusElOverride: _focusEl);
    var view = _view;
    final found = view == LaoshiView.proof ? LaoshiCoach.find(app, bct: _bct) : null;
    if (view == LaoshiView.proof && found == null) view = LaoshiView.main;
    final sub = view != LaoshiView.main;
    if (laoshiSub.value != sub) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        laoshiSub.value = sub;
        app.changed(); // the tab bar goes and comes
      });
    }
    Widget stage(String title, Widget child) => _page(context, title, [
      Paper(padding: const EdgeInsets.fromLTRB(16, 14, 16, 16), child: child),
    ]);
    return AnimatedSwitcher(
      duration: throughIn(context),
      reverseDuration: throughOut(context),
      transitionBuilder: fadeThrough,
      layoutBuilder: (cur, prev) => Stack(fit: StackFit.expand, children: [...prev.take(0), ?cur]),
      child: KeyedSubtree(
        key: ValueKey('$view$_bct'),
        child: switch (view) {
          LaoshiView.main => _main(context, snap),
          LaoshiView.proof => _proof(context, found!),
          LaoshiView.mirror => stage(
            cc.mirrorT,
            _MirrorStage(
              snap: snap,
              copy: copy,
              subTab: _mirrorSub,
              scrollable: false,
              onSubTab: (i) => setState(() => _mirrorSub = i),
              onSwitchToMemory: () => _open(LaoshiView.words),
              onRun: _runAction,
            ),
          ),
          LaoshiView.words => stage(
            cc.wordsT,
            _MemoryStage(
              snap: snap,
              copy: copy,
              selectedIdx: _leechIdx.clamp(0, math.max(0, snap.leeches.length - 1)),
              scrollable: false,
              onSelect: (i) => setState(() => _leechIdx = i),
              onWrite: (l) => openWriteSheet(context, hanzi: l.hanzi, pinyin: l.pinyin, meaning: l.meaning),
              onRun: _runAction,
            ),
          ),
          LaoshiView.tools => stage(
            cc.toolsT,
            _ScrollsStage(
              snap: snap,
              copy: copy,
              chapter: _chapter,
              scrollable: false,
              onChapter: (c) => setState(() => _chapter = c),
              onOpenScroll: (s) {
                LaoshiEngine.markScrollSeen(app, s.id);
                _runAction(s.action);
              },
              onSnooze: (s) {
                LaoshiEngine.snoozeScroll(app, s.id);
                setState(() {});
              },
            ),
          ),
          _ => _answer(context, snap, view),
        },
      ),
    );
  }
}

/// opens the practice behind an action (what needs a sheet stays with the screen)
Future<void> runLaoshiAction(LaoshiAction action, {String? payload, List<Word> words = const []}) async {
  switch (action) {
    case LaoshiAction.session:
      app.setStudy('hsk');
      app.startSession(false);
    case LaoshiAction.quick:
      app.setStudy('hsk');
      app.startSession(false, quick: true);
    case LaoshiAction.preempt:
      app.setStudy('hsk');
      app.startPreemptReview();
    case LaoshiAction.leechDrill:
      if (words.isNotEmpty) {
        app.setStudy('hsk');
        app.startTargetedCards(words);
      } else if (!app.bctMode) {
        app.setStudy('hsk');
        app.go('card');
      } else {
        app.setStudy('bct');
        app.bctPendingAct = 'review';
        app.go('home');
      }
    case LaoshiAction.ear:
      app.go('ear');
    case LaoshiAction.quiz:
      app.setStudy('hsk');
      if (words.isNotEmpty) {
        app.startTargetedQuiz(words);
      } else {
        app.go('quiz');
      }
    case LaoshiAction.grammar:
      await app.ensureGram();
      app.gramLevel = app.lm.baseLevel().clamp(1, 6);
      app.go('grammar');
    case LaoshiAction.shadowHsk:
      app.go('shadowing');
    case LaoshiAction.dailyTalk:
      await app.ensureDailyTalk();
      app.go('dailytalk');
    case LaoshiAction.hskk:
      app.setStudy('hsk');
      app.go('hskk');
    case LaoshiAction.placement:
      app.setStudy('hsk');
      app.go('placement');
    case LaoshiAction.bt:
      app.setStudy('hsk');
      app.go('bt');
    case LaoshiAction.exam:
      app.setStudy('hsk');
      app.mockMode = true;
      app.mockPick = 'hsk';
      app.go('quiz');
    case LaoshiAction.stats:
      if (app.bctMode) {
        app.setStudy('bct');
        app.go('bctstats');
      } else {
        app.setStudy('hsk');
        app.go('stats');
      }
    case LaoshiAction.bctReview:
      await app.ensureBct();
      app.setStudy('bct');
      app.bctPendingAct = 'review';
      app.go('home');
    case LaoshiAction.bctNew:
      await app.ensureBct();
      app.setStudy('bct');
      app.bctPendingAct = 'cards';
      app.go('home');
    case LaoshiAction.bctTopic:
      await app.ensureBct();
      app.setStudy('bct');
      if (payload != null && payload.isNotEmpty) {
        app.bctPendingTopic = payload;
      } else {
        app.bctPendingAct = 'cards';
      }
      app.go('home');
    case LaoshiAction.bctTalk:
      app.setStudy('bct');
      app.go('talk');
    case LaoshiAction.shadowBct:
      app.setStudy('bct');
      app.go('bctshadow');
    case LaoshiAction.bctMock:
      await app.ensureBct();
      app.setStudy('bct');
      app.mockMode = true;
      app.mockPick = 'bct';
      app.mockSec = null;
      app.go('quiz');
    case LaoshiAction.writeSheet || LaoshiAction.backup:
      break; // sheets: the screen opens them itself
  }
}
