// Drive connect errors (Josh's phone, 15 Dec 2026: "OAuth Android belum terdaftar" under a plain "Hubungkan"):
// the message says what happened, the native detail shows small under it, the button reads "Coba lagi", and a
// later success clears both. Screenshots → test/goldens/bk-err-* (not committed: look at them).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/drive_sync.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/app/speaking_i18n.dart';
import 'package:xueci/ui/glass.dart';
import 'package:xueci/ui/shell.dart' show XueCiApp, navKey;

import 'screens_test.dart' show bootApp, loadFonts, sample, shot;

void main() {
  setUpAll(() async {
    noBlur = true;
    await loadFonts();
  });

  Future<void> boot(String theme, {String lang = 'id'}) =>
      bootApp({...sample(), 'hsk16_theme': '"$theme"', 'xc_onb': '1'}, lang: lang);

  const refused = DriveSyncStatus(
    available: true,
    errorCode: 'oauth_unconfigured',
    errorDetail: 'token GoogleAuthException: UNREGISTERED_ON_API_CONSOLE',
  );

  group('state', () {
    test('a new error brings its own detail; clearing drops both', () {
      final s = refused.copyWith(syncing: true);
      expect(s.errorDetail, refused.errorDetail, reason: 'unrelated change keeps the detail');
      final other = refused.copyWith(errorCode: 'offline');
      expect(other.errorCode, 'offline');
      expect(other.errorDetail, isNull, reason: 'an old detail never stays under a new message');
      final cleared = refused.copyWith(clearError: true);
      expect(cleared.errorCode, isNull);
      expect(cleared.errorDetail, isNull);
    });

    test('driveDetail trims, drops empty and caps the length', () {
      expect(driveDetail(null), isNull);
      expect(driveDetail({'detail': '  '}), isNull);
      expect(driveDetail({'detail': 7}), isNull);
      expect(driveDetail({'detail': ' sign-in 10 DEVELOPER_ERROR '}), 'sign-in 10 DEVELOPER_ERROR');
      expect(driveDetail({'detail': 'x' * 300})!.length, 120);
    });

    test('copy in four languages: retry differs from connect, the code line carries the detail', () {
      for (final l in ['id', 'en', 'th', 'vi']) {
        final c = SpeakingCopy(l);
        expect(c.bkDriveRetry, isNotEmpty, reason: l);
        expect(c.bkDriveRetry, isNot(c.bkDriveConnect), reason: l);
        expect(c.bkDriveErrCode('sign-in 10'), contains('sign-in 10'), reason: l);
        final msg = c.bkDriveErr('oauth_unconfigured');
        expect(msg, isNot(contains('OAuth')), reason: '$l: no jargon');
        expect(msg, contains(c.bkDriveRetry), reason: '$l: the message names the button');
      }
    });

    test('connect keeps the native detail; a later success clears it', () async {
      await boot('light');
      var answer = <String, Object?>{
        'ok': false,
        'error': 'oauth_unconfigured',
        'detail': 'sign-in 10 DEVELOPER_ERROR',
      };
      Native.callTest = (method, arg) async {
        switch (method) {
          case 'driveSignIn':
            return answer;
          case 'driveDownload':
            return {'bytes': null};
          case 'driveUpload':
            return {'ok': true, 'syncedAt': app.nowMs()};
        }
        return null;
      };
      addTearDown(() => Native.callTest = null);
      expect(await app.driveSync.connect(app), isFalse);
      expect(app.driveSync.state.connected, isFalse);
      expect(app.driveSync.state.errorCode, 'oauth_unconfigured');
      expect(app.driveSync.state.errorDetail, 'sign-in 10 DEVELOPER_ERROR');

      // cancelling the picker is no error: nothing red stays
      answer = {'ok': false, 'error': 'cancelled'};
      expect(await app.driveSync.connect(app), isFalse);
      expect(app.driveSync.state.errorCode, isNull);
      expect(app.driveSync.state.errorDetail, isNull);

      // an error without a detail shows none
      answer = {'ok': false, 'error': 'error'};
      expect(await app.driveSync.connect(app), isFalse);
      expect(app.driveSync.state.errorCode, 'error');
      expect(app.driveSync.state.errorDetail, isNull);

      answer = {'ok': true, 'email': 'tester@gmail.com'};
      expect(await app.driveSync.connect(app), isTrue);
      expect(app.driveSync.state.connected, isTrue);
      expect(app.driveSync.state.errorCode, isNull);
      expect(app.driveSync.state.errorDetail, isNull);
    });

    test('a sync error keeps its detail too', () async {
      await boot('light');
      Native.callTest = (method, arg) async {
        if (method == 'driveDownload') return {'error': 'error', 'detail': 'drive SecurityException: denied'};
        return null;
      };
      addTearDown(() => Native.callTest = null);
      app.driveSync.debugState(const DriveSyncStatus(available: true, connected: true, email: 'a@b.c'));
      expect(await app.driveSync.syncNow(app, manual: true), isFalse);
      expect(app.driveSync.state.errorCode, 'error');
      expect(app.driveSync.state.errorDetail, 'drive SecurityException: denied');
      expect(app.driveSync.state.connected, isTrue);
    });
  });

  testWidgets('the sheet after a refused connect: message, code, "Coba lagi" that connects again', (t) async {
    await t.runAsync(() => boot('light'));
    final c = SpeakingCopy('id');
    var asked = 0;
    Native.callTest = (method, arg) async {
      if (method == 'driveSignIn') {
        asked++;
        return {'ok': false, 'error': 'oauth_unconfigured', 'detail': 'sign-in 10 DEVELOPER_ERROR'};
      }
      return null;
    };
    addTearDown(() => Native.callTest = null);
    app.driveSync.debugState(refused);
    t.view.physicalSize = const Size(412, 892) * 2.625;
    t.view.devicePixelRatio = 2.625;
    addTearDown(t.view.reset);
    await t.pumpWidget(const XueCiApp());
    await t.pump(const Duration(milliseconds: 600));
    app.openBackupSheet!(navKey.currentContext!);
    await t.pump(const Duration(milliseconds: 100));
    await t.pump(const Duration(seconds: 1));

    expect(find.text(c.bkDriveErr('oauth_unconfigured')), findsOneWidget);
    expect(find.text(c.bkDriveErrCode('token GoogleAuthException: UNREGISTERED_ON_API_CONSOLE')), findsOneWidget);
    expect(find.text(c.bkDriveConnect), findsNothing);
    expect(find.text(c.bkDriveRetry), findsOneWidget);

    await t.tap(find.text(c.bkDriveRetry));
    await t.pump(const Duration(milliseconds: 100));
    await t.pump(const Duration(milliseconds: 500));
    expect(asked, 1);
    // the new answer's detail replaces the old one
    expect(find.text(c.bkDriveErrCode('sign-in 10 DEVELOPER_ERROR')), findsOneWidget);
    expect(find.text(c.bkDriveRetry), findsOneWidget);

    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 8));
  });

  testWidgets('without an error the button still says connect', (t) async {
    await t.runAsync(() => boot('light'));
    final c = SpeakingCopy('id');
    app.driveSync.debugState(const DriveSyncStatus(available: true));
    t.view.physicalSize = const Size(412, 892) * 2.625;
    t.view.devicePixelRatio = 2.625;
    addTearDown(t.view.reset);
    await t.pumpWidget(const XueCiApp());
    await t.pump(const Duration(milliseconds: 600));
    app.openBackupSheet!(navKey.currentContext!);
    await t.pump(const Duration(milliseconds: 100));
    await t.pump(const Duration(seconds: 1));
    expect(find.text(c.bkDriveConnect), findsOneWidget);
    expect(find.text(c.bkDriveRetry), findsNothing);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 8));
  });

  group('screens', () {
    for (final (name, theme, lang, fs) in [
      ('light-id', 'light', 'id', 1.0),
      ('dark-en', 'dark', 'en', 1.0),
      ('light-th-big', 'light', 'th', 1.6),
      ('black-vi', 'black', 'vi', 1.0),
    ]) {
      testWidgets('sheet $name', (t) async {
        await t.runAsync(() => boot(theme, lang: lang));
        app.driveSync.debugState(refused);
        await shot(t, 'bk-err-$name', fs: fs, after: () => app.openBackupSheet!(navKey.currentContext!));
      });
    }
  });
}
