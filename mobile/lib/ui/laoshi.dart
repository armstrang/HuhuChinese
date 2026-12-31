/// Huhu Laoshi (老师): Kabut Hidup zero-scroll click-click pavilion UI, subtle living orb aura,
/// 5-axis radial ink radar, 7-day forgetting weather chart with comfort threshold, continuous
/// ink-bead timeline, calligraphic 田字格 leech dissector, 10 mastery scrolls, and post-session
/// closure strip. Zero AI branding, zero TTS voice, zero chat box.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/first_steps.dart';
import '../app/laoshi.dart';
import '../app/laoshi_coach.dart';
import '../app/laoshi_coach_i18n.dart';
import '../app/laoshi_counsel.dart';
import '../app/laoshi_i18n.dart';
import '../app/stats_analytics.dart' show AdvStats;
import '../app/syllabus.dart';
import '../app/haptics.dart';
import '../app/lesson.dart' show LessonMarks, LessonNav;
import '../app/runner.dart' show Run;
import '../data/bct_topics.dart' show bctTopicName;
import '../data/pinyin.dart' show bareSyl, tone;
import '../data/words.dart' show Word;
import 'backup_sheet.dart';
import 'calm_kit.dart';
import 'paper.dart' show trainKind;
import 'focus.dart' show Capsule;
import 'glass.dart';
import 'home14.dart' show homeBig;
import 'huhu_tour_overlay.dart';
import 'icons.dart';
import 'flat.dart' show FlatMark;
import 'kit.dart';
import 'laoshi_counsel_sheet.dart';
import 'lesson.dart' show lessonChapter;
import 'sheet.dart';
import 'syllabus_screen.dart' show launchSyllabusNextStep;
import 'live.dart' show lowRoom;
import 'theme.dart';
import 'word_ui.dart';
import 'write_sheet.dart';
import 'stage.dart' show ZoomSwap;
import 'turn.dart';
import 'widgets.dart' show textWidth, wordsFit;

part 'laoshi_stages.dart';
part 'laoshi_pages.dart';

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
    final res = LaoshiEngine.closureRemark(app, ok: ok, total: total, bct: bct);
    return LaoshiAdvice(
      head: res.text,
      items: [(han: '策', title: CoachCopy(app.lang).seeIt, sub: '', onTap: () => app.go('laoshi'))],
    );
  }
}

class LaoshiScreen extends StatefulWidget {
  const LaoshiScreen({super.key});

  @override
  State<LaoshiScreen> createState() => _LaoshiScreenState();
}

/// true while a page of Huhu Laoshi other than the main one is open: its own button stands where the tab bar was
final laoshiSub = ValueNotifier<bool>(false);

/// the pages of Huhu Laoshi: the main one, and what opens from it
enum LaoshiView { main, proof, ready, forget, five, mirror, words, tools }

class _LaoshiScreenState extends State<LaoshiScreen> {
  LaoshiView _view = LaoshiView.main;
  LaoshiView _from = LaoshiView.main; // where the open page goes back to
  int _leechIdx = 0;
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
    app.stopSpeaking();
    if (laoshiSub.value) {
      laoshiSub.value = false;
      WidgetsBinding.instance.addPostFrameCallback((_) => app.changed());
    }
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

  bool _short = false; // the BCT card shows what fits in five minutes
  void _setShort(bool v) => setState(() => _short = v);

  void _pickWord(int i) => setState(() => _leechIdx = i);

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
      case LaoshiAction.path:
        app.setStudy('hsk');
        if (mounted) await launchSyllabusNextStep(context);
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
    return ZoomSwap(
      name: view.name,
      depth: view == LaoshiView.main ? 0 : (_from == LaoshiView.main ? 1 : 2),
      child: PageTurn(
        id: _bct,
        at: _bct ? 1 : 0,
        child: switch (view) {
          LaoshiView.main => _main(context, snap),
          LaoshiView.proof => _proof(context, found!),
          LaoshiView.mirror => _mirror(context, snap),
          LaoshiView.words => _words(context, snap),
          LaoshiView.tools => _tools(context, snap),
          LaoshiView.ready => _ready(context, snap),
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
      if (!app.bctMode) app.gramLevel = app.lm.baseLevel().clamp(1, app.band ? 7 : 6);
      app.go('grammar');
    case LaoshiAction.shadowHsk:
      app.go('shadowing');
    case LaoshiAction.dailyTalk:
      await app.ensureDailyTalk();
      app.go('dailytalk');
    case LaoshiAction.hskk:
      app.setStudy('hsk');
      app.go('hskk');
    case LaoshiAction.path:
      app.setStudy('hsk');
      app.go('syllabus');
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
