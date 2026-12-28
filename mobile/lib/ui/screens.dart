/// The screens other than Home (filled in by their own files).
library;

import '../app/speaking_i18n.dart' show SpeakingCopy;
import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/downloads.dart';
import '../app/first_steps.dart';
import '../app/voice_pack.dart';
import '../app/huhu_tour.dart';
import '../app/lesson.dart' show ReviewQueue;
import '../app/native.dart';
import '../i18n/l10.dart' show jsTruthy;
import 'dart:async';

import 'art_img.dart';
import 'backup_sheet.dart' show openBackup, openBackupWithBytes;
import 'bct_stats.dart';
import 'bct_study.dart';
import 'donate.dart';
import 'focus.dart';
import 'fx.dart';
import 'goal.dart';
import 'grammar.dart';
import 'info.dart';
import 'lesson/common.dart' show lessonCanShowItem;
import 'live.dart' show askLeaveBusy, liveIn;
import 'settings.dart';
import 'shell.dart' show navKey;
import 'realm.dart';
import 'run_view.dart';
import 'share.dart';
import 'soul.dart';
import 'tests.dart';
import 'widget_sky.dart';
import 'rewards.dart';
import 'recap.dart';
import 'ear_screen.dart';
import 'exam_date.dart';
import 'start_queue.dart';
import 'welcome.dart';
import 'word_ui.dart' show ttsTrouble;

bool _asking = false;

/// something on the screen that would be lost, or left half done, by going somewhere else
bool get _underWay {
  final r = app.runner.run;
  return app.inExam ||
      const {'lesson', 'hkrun', 'shadowing', 'bctshadow'}.contains(app.screen) ||
      testRunning ||
      app.talkActive ||
      app.dailyTalkActive ||
      liveIn.value != null ||
      (r != null && r.cur != null && r.tot > 0);
}

/// A widget's button while something is under way: asks first and answers true ([go] runs on the learner's yes). Pages
/// and sheets lying over the screen close on the way.
bool askBusyLeave(VoidCallback go) {
  if (_asking) return true;
  final nav = navKey.currentState;
  final c = navKey.currentContext;
  if (nav == null || c == null) return false;
  Route<dynamic>? top;
  nav.popUntil((r) {
    top = r;
    return true;
  });
  // a page of its own over the screen: a chapter's skip test, a talk said line by line, a Stage 0 lesson
  final page = top is PageRoute && !top!.isFirst;
  if (!_underWay && !page) {
    nav.popUntil((r) => r.isFirst);
    return false;
  }
  _asking = true;
  askLeaveBusy(c, () {
    nav.popUntil((r) => r.isFirst);
    go();
  }).whenComplete(() => _asking = false);
  return true;
}

class SoulScreenHost extends StatelessWidget {
  const SoulScreenHost({super.key});
  @override
  Widget build(BuildContext context) => const SoulScreen();
}

class FocusScreenHost extends StatelessWidget {
  final String mode;
  const FocusScreenHost({super.key, required this.mode});
  @override
  Widget build(BuildContext context) => switch (mode) {
    'list' => const ListScreen(),
    'card' || 'quiz' || 'session' => RunScreen(mode: mode),
    'placement' => const PlacementScreen(),
    'bt' => const TribScreen(),
    'grammar' => const GrammarScreen(),
    'bct' => const BctStudyScreen(),
    'bctstats' => const BctStatsScreen(),
    'koleksi' => const RewardsScreen(),
    'recap' => const RecapScreen(),
    'ear' => const EarScreen(),
    'settings' => const SettingsScreen(),
    _ => const SizedBox(),
  };
}

void unused() => app;

/// the sheets Home and the other screens open, and the work after the first frame (registered once)
void wireSheets() {
  ReviewQueue.shows = lessonCanShowItem;
  app.openRealm = openRealmSheet;
  app.openShare = openShareSheet;
  app.openSettings = openSettings;
  app.onTtsMissing = ttsTrouble;
  app.openBackupSheet = openBackup;
  Downloads.I.onHere = (id) => switch (id) {
    'voice' => unawaited(VoicePack.instance.prepare()),
    'art' => unawaited(ArtStore.I.arrived()),
    _ => unawaited(app.recheckSpeech()),
  };
  app.openStreak = openStreak;
  app.openDonate = openDonate;
  wireRewards();
  app.openInfo = (c, topic) => openInfo(c, topic);
  app.openGoal = (c, first, [focus]) => openGoal(c, first, focus);
  app.onWordmark = () {
    final c = navKey.currentContext;
    if (c != null) eggTap(c);
  };
  if (app.startHooks.isNotEmpty) return; // once per App (tests boot several)
  app.beforeShow.add(leaveTest);
  app.beforeShow.add(watchFrames);
  app.startHooks.add((context) {
    // asked before anything below writes a word down
    final first = FirstSteps.due;
    app.syncRest();
    // Dec 2026: the charm, the rewards earned while away, the weeks to look back on, the real exam's result
    if (!App.underTest && !first) {
      app.charmTick();
      app.rewardsCheck();
      if (app.rw.pending.isNotEmpty) app.onRewards?.call();
      Timer(const Duration(seconds: 2), () {
        app.wraps.keep();
        app.changed();
      });
      // one question a start: the HSK exam's result first, else the BCT exam's (after any earlier ask has closed)
      startAsk(const Duration(milliseconds: 1500), (c) {
        if (!askExamResult(c)) askBctExamResult(c);
      });
      // Opt-in Google Drive Sync: quietly refresh status and sync if connected & due.
      app.driveSync.refreshStatus().then((_) => app.driveSync.syncIfDue(app));
    }
    // v1.4 the word widget: a tap on its hanzi opens that word in the List (at start, or while the app runs)
    app.askBusy = askBusyLeave;
    Native.I.openWord = app.openWidgetWord;
    Native.I.takeWord().then((w) {
      if (w != null && w.isNotEmpty) app.openWidgetWord(w);
    });
    // Open .huhulingo backup files directly from Files / Downloads / chat apps
    Native.I.onBackupOverflow = () => app.toast(SpeakingCopy(app.lang).backupQueueFull);
    Native.I.setBackupPreview((bytes) async {
      final c = navKey.currentContext;
      if (c != null && c.mounted) await openBackupWithBytes(c, bytes);
    });
    // v14: the realm widget's skies, painted by the app once per version of the painting (after the opening)
    if (Native.I.isAndroid) Timer(const Duration(seconds: 4), () => writeWidgetSkies());
    // v1.4: List, Cards and Quiz left the tab bar for the HSK tab (said once, to learners who knew the old bar)
    if (app.note['nav14'] == null) {
      app.note['nav14'] = 1;
      app.saveNote();
      if (!app.isNewbie()) Timer(const Duration(milliseconds: 1200), () => app.toast(app.t.navMoved, 7000));
    }
    // back after two or more days off: how much is still remembered (once a day)
    final s = app.lm.sinceLast();
    final day = app.lm.today();
    if (s != null && s.gap >= 2 && s.recall != null && app.note['back'] != day) {
      app.note['back'] = day;
      app.saveNote();
      // only where the day starts: over another page it would cover that page's controls
      Timer(const Duration(milliseconds: 900), () {
        if (app.screen == 'home') app.toast(app.t.backMsg(s.gap, s.recall), 6500);
      });
    }
    // the gate: its ceremony was not finished (or a v1.x breakthrough to 飞升 opened it)
    final lv = app.lm.lvInfo;
    if (app.band && lv != null && !jsTruthy(lv['gs'])) {
      startAsk(const Duration(milliseconds: 700), gateShow);
    }
    // first start: Huhu asks one question (Josh, 26 Dec 2026; the tour stays in Settings › Help)
    if (first) {
      startAsk(const Duration(milliseconds: 260), (c) {
        if (app.screen == 'home' && FirstSteps.due) openWelcome(c);
      });
    } else if (newsDue && !App.underTest) {
      startAsk(const Duration(milliseconds: 900), (c) {
        if (app.screen == 'home' && !HuhuTour.I.active) openNews(c);
      });
    }
  });
}
