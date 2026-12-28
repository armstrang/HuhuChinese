import 'dart:async';

import 'package:flutter/material.dart' show Slider;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/ui/word_ui.dart' show BigMic;
import 'package:xueci/app/app.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/app/talk/dialog.dart';
import 'package:xueci/ui/shell.dart';
import 'package:xueci/ui/speech_setup.dart' show SpeechGate;
import 'package:xueci/ui/daily_talk.dart' show dailyStart;
import 'package:xueci/ui/talk.dart';

import 'screens_test.dart' show bootApp, loadFonts, sample;

Future<void> openTalk(WidgetTester tester, {Scenario? scenario = lateDelivery}) async {
  // the talk model is read before the screen opens, outside the test's fake clock (QA retest of 7bd17f5: no fixed
  // wait; an answer sent before the model is read now waits for it)
  await tester.runAsync(() async {
    await bootApp({...sample(), 'hsk16_theme': '"light"'}, lang: 'id');
    await app.loadTalkNlu();
  });
  tester.view.physicalSize = const Size(412, 892);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  talkSeed = 5;
  talkScenarioOverride = scenario;
  app.canListen = true;
  app.go('talk');
  await tester.pumpWidget(const XueCiApp());
  await tester.pump(const Duration(milliseconds: 700));
  await tester.pump(const Duration(seconds: 8));
  await tester.pump(const Duration(milliseconds: 700));
  await tester.pump();
}

void main() {
  setUpAll(() async {
    await loadFonts();
  });
  tearDown(() {
    talkSeed = null;
    talkScenarioOverride = null;
    Native.callTest = null;
    Native.talkAudioTest = null;
    talkListen = null;
  });

  testWidgets('late recording capability cannot redirect an active live Stop', (t) async {
    final supported = Completer<bool>();
    final live = Completer<String>();
    final commands = <String>[];
    Native.callTest = (method, args) async {
      commands.add(method);
      if (method == 'talkAudioSupported') return supported.future;
      if (method == 'listenStart') {
        expect((args as Map)['limitMs'], 30000);
        return live.future;
      }
      if (method == 'listenStop') live.complete('[]');
      return null;
    };
    await openTalk(t);
    await t.tap(find.byType(BigMic));
    await t.pump();
    expect(commands, contains('listenStart'));
    supported.complete(true);
    await t.pump(const Duration(milliseconds: 350));
    await t.tap(find.byType(BigMic));
    await t.pump();
    expect(commands.where((m) => m == 'listenStop'), hasLength(1));
    expect(commands, isNot(contains('talkRecordStop')));
    await t.pump(const Duration(seconds: 6));
  });

  for (final recorded in [true, false]) {
    testWidgets('permission denial stays visible (recorded=$recorded)', (t) async {
      Native.callTest = (method, args) async => switch (method) {
        'talkAudioSupported' => recorded,
        'talkRecord' => {'denied': true},
        'listenStart' => 'denied',
        _ => null,
      };
      await openTalk(t);
      await t.tap(find.byType(BigMic));
      await t.pump(const Duration(milliseconds: 500));
      expect(app.toastV.value?.msg, app.t.spkDenied);
      // the talk has not begun: the page says what the phone still needs, with another way to practise
      expect(find.byType(SpeechGate), findsOneWidget);
      expect(find.text(app.dna.noMicOther), findsOneWidget);
      expect(find.text(app.t.talkNoHear), findsNothing);
      await t.pump(const Duration(seconds: 6));
    });
  }

  testWidgets('recording can be played, replaced and then scored only on send', (t) async {
    final commands = <String>[];
    final seekPoints = <int>[];
    Native.talkAudioTest = (method, argument) async {
      commands.add(method);
      if (method == 'talkAudioSeek') seekPoints.add(argument as int);
      return switch (method) {
        'talkAudioSupported' || 'talkAudioPlay' => true,
        'talkRecord' => <Object?, Object?>{
          'ms': 1500,
          'peaks': [20, 45],
        },
        'talkAudioSend' => '["因为海关查验。"]',
        'talkAudioPosition' => 500,
        _ => null,
      };
    };
    await openTalk(t);
    await t.tap(find.byType(BigMic));
    await t.pump();
    expect(find.byType(Slider), findsOneWidget);
    expect(find.text('因为海关查验。'), findsOneWidget);
    expect(find.text('8/10'), findsNothing);
    t.widget<Slider>(find.byType(Slider)).onChangeEnd!(750);
    await t.pump();
    expect(seekPoints, [750]);
    await t.tap(find.text(app.t.talkPlay));
    await t.pump(const Duration(milliseconds: 130));
    expect(commands, contains('talkAudioPlay'));
    await t.tap(find.text(app.t.talkRedo));
    await t.pump();
    expect(commands.where((name) => name == 'talkRecord'), hasLength(2));
    await t.tap(find.text(app.t.talkSend));
    await t.pump(const Duration(milliseconds: 500));
    expect(commands.where((name) => name == 'talkAudioSend'), hasLength(2));
    expect(find.text('8/10'), findsOneWidget);
    expect(find.byType(Slider), findsNothing);
  });

  testWidgets('an unsupported recording keeps send disabled and live speech requires review', (t) async {
    Native.talkAudioTest = (method, _) async => switch (method) {
      'talkAudioSupported' => true,
      'talkRecord' => <Object?, Object?>{
        'ms': 1500,
        'peaks': [20],
      },
      'talkAudioSend' => '!',
      _ => null,
    };
    await openTalk(t);
    await t.tap(find.byType(BigMic));
    await t.pump();
    expect(find.textContaining('belum bisa membaca rekaman'), findsOneWidget);
    expect(find.text('8/10'), findsNothing);
    await t.tap(find.text('Bicara langsung'));
    await t.pump();
    talkListen = ({onEvent, limitMs = 0}) async => ['因为海关查验。'];
    await t.tap(find.byType(BigMic));
    await t.pump();
    expect(find.text('因为海关查验。'), findsOneWidget);
    expect(find.text('8/10'), findsNothing);
    await t.tap(find.text(app.t.talkSend));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('8/10'), findsOneWidget);
  });

  /// a page opening inside the screen takes touches once it stands
  Future<void> rest(WidgetTester t) async {
    for (var i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 60));
    }
  }

  testWidgets('level selection shows the recording limit before a scenario opens', (t) async {
    await openTalk(t, scenario: null);
    expect(find.text('BCT A'), findsOneWidget);
    expect(find.text('BCT B'), findsOneWidget);
    expect(find.text('Acak'), findsNothing);
    expect(find.textContaining('Maksimal 30 detik'), findsOneWidget);
    expect(find.byType(BigMic), findsNothing); // the microphone stands only where it listens
    await t.tap(find.text('BCT A'));
    await t.pump();
    await t.tap(find.text(app.mapc.clientGo));
    await rest(t);
    expect(find.text('BCT B'), findsNothing);
    expect(find.byKey(const ValueKey('talk-hints')), findsOneWidget); // v14: the hint words as chips
    var milliseconds = 0;
    talkListen = ({onEvent, limitMs = 0}) async {
      milliseconds = limitMs;
      return [];
    };
    await t.tap(find.byType(BigMic));
    await t.pump(const Duration(seconds: 8));
    expect(milliseconds, 30000);
  });

  Future<void> send(WidgetTester t, List<String> heard) async {
    talkListen = ({onEvent, limitMs = 0}) async => heard;
    await t.tap(find.byType(BigMic));
    await t.pump(const Duration(milliseconds: 500));
    await t.tap(find.text(app.t.talkSend));
    await t.pump(const Duration(milliseconds: 500));
    await rest(t);
  }

  testWidgets('scores the previewed transcript even if another candidate disagrees', (t) async {
    await openTalk(t);
    await send(t, ['周六送到。', '周四送到。']);
    expect(find.text('周六送到。'), findsOneWidget);
    expect(find.text('3/10'), findsOneWidget);
    expect(find.text('Mana yang kamu ucapkan?'), findsNothing);
    expect(find.byType(BigMic), findsOneWidget);
  });

  testWidgets('the learner can change the transcript before sending', (t) async {
    await openTalk(t);
    talkListen = ({onEvent, limitMs = 0}) async => ['周六送到。', '周四送到。'];
    await t.tap(find.byType(BigMic));
    await t.pump(const Duration(milliseconds: 500));
    final change = find.text(app.t.talkChooseSpeech);
    await t.tap(change);
    await t.pumpAndSettle();
    await t.tap(find.text('周四送到。'));
    await t.pumpAndSettle();
    expect(find.text('周四送到。'), findsOneWidget);
    expect(find.text('周六送到。'), findsNothing);
    await t.tap(find.text(app.t.talkSend));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('周四送到。'), findsOneWidget);
    expect(find.text('3/10'), findsNothing);
  });

  testWidgets('off-topic speech scores zero and repeated misses finish the session', (t) async {
    await openTalk(t);
    for (var i = 0; i < lateDelivery.patience; i++) {
      await send(t, ['苹果香蕉']);
    }
    expect(find.text(app.dna.adviceT), findsOneWidget);
    expect(find.byType(BigMic), findsNothing);
    final history = find.text(app.dna.seeTalk);
    await t.tap(history);
    await rest(t);
    expect(find.text('0/10'), findsWidgets);
    expect(find.text('苹果香蕉'), findsWidgets);
    await t.tap(find.text(app.t.talkBackResults));
    await rest(t);
    expect(find.text(app.dna.adviceT), findsOneWidget);
  });

  testWidgets('the wrong item scenario is accessible from the BCT screen', (t) async {
    await openTalk(t, scenario: wrongBatch);
    expect(find.textContaining('pesan yang biru'), findsOneWidget);
    talkListen = ({onEvent, limitMs = 0}) async => ['我们给您换成蓝色款，周四送到。'];
    await t.tap(find.byType(BigMic));
    await t.pump(const Duration(milliseconds: 500));
    await t.tap(find.text(app.t.talkSend));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('9/10'), findsOneWidget);
    expect(find.text('Barang salah'), findsNothing);
  });

  testWidgets('billing scores the submitted amount without an extra confirmation', (t) async {
    await openTalk(t, scenario: invoiceMismatch);
    await send(t, ['给您原路退二百元，发票我会重开。', '给您原路退一百元，发票我会重开。']);
    expect(find.text('9/10'), findsOneWidget);
    expect(find.text('Mana yang kamu ucapkan?'), findsNothing);
  });

  testWidgets('v14 chat: patience, steps lighting up and the 好 seal (screenshots into v14/)', (t) async {
    await openTalk(t);
    t.view.physicalSize = const Size(412, 892) * 2;
    t.view.devicePixelRatio = 2;
    await t.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(XueCiApp), matchesGoldenFile('v14/talk-0.png'));
    Future<void> say(List<String> heard) async {
      talkListen = ({onEvent, limitMs = 0}) async => heard;
      await t.tap(find.byType(BigMic));
      await t.pump(const Duration(milliseconds: 500));
      await t.tap(find.text(app.t.talkSend));
      for (var i = 0; i < 20; i++) {
        await t.pump(const Duration(milliseconds: 50));
      }
    }

    await say(['非常抱歉，因为海关查验，货物晚了。']);
    expect(find.text(app.t.stepApology), findsOneWidget);
    await expectLater(find.byType(XueCiApp), matchesGoldenFile('v14/talk-1.png'));
  });

  // audit 28 Dec 2026: a new Play install on mobile data has no speech model yet. Recordings had nobody to read them there,
  // and every answer came back as "not heard".
  testWidgets('daily talk: a recording nobody can read turns to live listening', (t) async {
    final rec = <Object?, Object?>{'ms': 1500, 'peaks': [20, 45]};
    final commands = <String>[];
    Native.androidTest = true;
    addTearDown(() => Native.androidTest = null);
    Native.callTest = (method, args) async {
      commands.add(method);
      return switch (method) {
        'talkAudioSupported' || 'canListen' || 'micGranted' => true,
        'asrPrepare' => 'none',
        'talkRecord' => rec,
        'talkAudioSend' => '!',
        'listenStart' => '["你好"]',
        _ => null,
      };
    };
    await t.runAsync(() async {
      await bootApp({...sample(), 'hsk16_theme': '"light"'}, lang: 'id');
      await app.loadTalkNlu();
      await app.ensureDailyTalk();
    });
    t.view.physicalSize = const Size(412, 892);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    app.canListen = true;
    app.micOK = true;
    dailyStart = app.dailyTalk!.byLevel(1).first.id;
    app.go('dailytalk');
    await t.pumpWidget(const XueCiApp());
    for (var i = 0; i < 60; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    await t.tap(find.byType(BigMic).hitTestable());
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(commands, contains('talkAudioSend'));
    expect(commands, isNot(contains('listenStart')));
    await t.tap(find.byType(BigMic).hitTestable());
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(commands, contains('listenStart'));
    expect(find.text('你好'), findsWidgets);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 30));
  });
}
