/// The Android side (MainActivity.kt):
/// speech ([SpeechEngine]), speaking recognition ([Listen]), BCT recording ([TalkRecording]),
/// the daily reminder, sharing, the home-screen widget — plus the move of v1.x progress. Every call is
/// safe without Android (tests, other platforms): it then does nothing and returns a neutral answer.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class TtsVoiceInfo {
  final String name, locale;
  final int quality;
  final bool offline, active, builtin;
  const TtsVoiceInfo({
    required this.name,
    required this.locale,
    required this.quality,
    required this.offline,
    required this.active,
    this.builtin = false,
  });
}

class Native {
  static const _ch = MethodChannel('xueci/native');
  static final Native I = Native._();
  Native._() {
    _ch.setMethodCallHandler((c) async {
      if (c.method == 'notifResult') {
        final n = _notif;
        _notif = null;
        if (n != null && !n.isCompleted) n.complete(c.arguments == true);
      }
      if (c.method == 'listenEv' && c.arguments is String) {
        try {
          listenEv?.call(json.decode(c.arguments as String) as Map);
        } catch (_) {}
      }
      if (c.method == 'asrEv' && c.arguments is String) {
        try {
          asrEv?.call(json.decode(c.arguments as String) as Map);
        } catch (_) {}
      }
      if (c.method == 'packEv' && c.arguments is String) {
        try {
          packEv?.call(json.decode(c.arguments as String) as Map);
        } catch (_) {}
      }
      if (c.method == 'talkRecEv' && c.arguments is String) {
        try {
          talkRecEv?.call(json.decode(c.arguments as String) as Map);
        } catch (_) {}
      }
      if (c.method == 'talkAudioDone') talkAudioDone?.call();
      if (c.method == 'ttsEv' && c.arguments is String) {
        try {
          ttsEv?.call(json.decode(c.arguments as String) as Map);
        } catch (_) {}
      }
      if (c.method == 'ttsDone') ttsDone?.call();
      if (c.method == 'openWord' && c.arguments is String) openWord?.call(c.arguments as String);
      if (c.method == 'backupQueueFull') onBackupOverflow?.call();
      if (c.method == 'backupAvailable') unawaited(_drainBackups());
      // Also accept a direct payload from an older Android host.
      if (c.method == 'openBackupFile' && c.arguments is Uint8List) {
        if (_incoming.length >= 4) {
          onBackupOverflow?.call();
          return null;
        }
        _incoming.add((c.arguments as Uint8List, false));
        unawaited(_drainBackups());
      }
      if (c.method == 'ttsReady') {
        if (c.arguments is String) _tts = c.arguments as String;
        ttsChanged?.call();
      }
      return null;
    });
  }

  /// in tests: replaces the platform
  static bool off = false;
  VoidCallback? ttsChanged;

  /// the last text spoken has been read out to the end (HSKK waits for it before listening)
  VoidCallback? ttsDone;

  /// rich TTS events: {t: start|done|stop|error|range|muted, id, code, start, end}
  void Function(Map ev)? ttsEv;

  /// while the app listens: {t: ready|begin|rms|partial|end|err, v}
  void Function(Map ev)? listenEv;

  /// while the offline speech model is readied ([asrPrepare]): {t: dl, v: percent} | {t: wifi} | {t: load}
  void Function(Map ev)? asrEv;

  /// one pack's state changed ([packStatus]): {n: voice|art|asr, s: here|none|idle|wait|dl|fail, d, t: bytes, e}
  void Function(Map ev)? packEv;

  /// while BCT audio is being recorded: {t: rms, v, ms}
  void Function(Map ev)? talkRecEv;

  /// fired when TalkRecording MediaPlayer completes or errors
  VoidCallback? talkAudioDone;

  Completer<bool>? _notif;

  /// in tests: answers a method call instead of the phone (null = not handled)
  static Future<Object?> Function(String method, Object? argument)? callTest;

  Future<T?> _call<T>(String m, [Object? a]) async {
    final fake = callTest;
    if (fake != null) {
      final r = await fake(m, a);
      if (r != null) return r as T?;
    }
    if (off || kIsWeb || !Platform.isAndroid) return null;
    try {
      return await _ch.invokeMethod<T>(m, a);
    } catch (_) {
      return null;
    }
  }

  /// the screen stays on while [on] (a simulation is being sat: a recording plays once and nobody touches the glass)
  bool awake = false;
  void keepAwake(bool on) {
    if (awake == on) return;
    awake = on;
    if (off || !isAndroid) return;
    _ch.invokeMethod<void>('keepAwake', {'on': on}).catchError((_) {});
  }

  /// v14 · sutra: one haptic word (Haptics.kt); false when the phone side is not there (tests, other platforms)
  bool haptic(String word, double scale) {
    if (callTest != null || off || kIsWeb || !Platform.isAndroid) return false;
    _ch.invokeMethod<void>('haptic', {'w': word, 's': scale}).catchError((_) {});
    return true;
  }

  /// the app's own files folder (the store lives in `files/store`)
  Future<String?> filesDir() => _call<String>('filesDir');

  /// Audit a9b0d80 (round 2): {low: ActivityManager.isLowRamDevice, total: bytes of RAM, heap: MB per app}; null off
  /// Android or when the call fails.
  Future<Map<Object?, Object?>?> memInfo() => _call<Map<Object?, Object?>>('memInfo');

  /// v14: draw the home-screen widgets again (their skies were just painted)
  Future<void> refreshWidgets() => _call<void>('refreshWidgets');

  /// Google Play's in-app review sheet (Play decides whether it shows; the answer never says what the person did)
  Future<bool> askReview() async => await _call<bool>('askReview') ?? false;

  Future<Map<String, String>?> legacy() async {
    final s = await _call<String>('legacy');
    if (s == null || s.isEmpty) return null;
    if (s == '!') return const {'!': '1'};
    try {
      final m = json.decode(s) as Map;
      return m.map((k, v) => MapEntry('$k', '$v'));
    } catch (_) {
      return null;
    }
  }

  Future<void> ready() => _call('ready');

  // ---- speech (Android TextToSpeech, zh-CN) ----
  String _tts = 'missing';
  String get ttsState => _tts;
  set ttsTest(String v) => _tts = v;
  String get ttsNow => _tts;
  Future<String> ttsStatus({bool force = false}) async =>
      _tts = await _call<String>('ttsStatus', force) ?? (off ? _tts : 'unsupported');

  Future<List<TtsVoiceInfo>> ttsVoices() async {
    final raw = await _call<String>('ttsVoices');
    if (raw == null || raw.isEmpty) return const [];
    try {
      final arr = json.decode(raw) as List;
      return [
        for (final e in arr.whereType<Map>())
          TtsVoiceInfo(
            name: '${e['name'] ?? ''}',
            locale: '${e['locale'] ?? ''}',
            quality: (e['quality'] as num?)?.toInt() ?? 0,
            offline: e['offline'] == true,
            active: e['active'] == true,
            builtin: e['builtin'] == true,
          ),
      ];
    } catch (_) {
      return const [];
    }
  }

  Future<void> ttsSetVoice(String? name) => _call('ttsSetVoice', name);
  Future<void> speak(String text, {double rate = 0.9, String? id, double pitch = 1.0}) =>
      _call('speak', {'text': text, 'rate': rate, if (pitch != 1.0) 'pitch': pitch, if (id != null && id.isNotEmpty) 'id': id});
  Future<void> speakSegments(List<String> segments, {double rate = 0.9, int pauseMs = 280, String? id, double pitch = 1.0}) =>
      _call('speakSegments', {
        'segments': segments,
        'rate': rate,
        'pauseMs': pauseMs,
        if (pitch != 1.0) 'pitch': pitch,
        if (id != null && id.isNotEmpty) 'id': id,
      });
  /// a whole recording in one native queue (no line can cut off another): each line {t text, p pitch, v voice or
  /// absent, g silence after in ms, r row}; its events come back through [ttsEv] with `sid` = [id]
  Future<void> speakScript(List<Map<String, Object?>> lines, {double rate = 0.9, required String id}) =>
      _call('speakScript', {'lines': lines, 'rate': rate, 'id': id});
  Future<void> ttsPrefetch(List<String> texts, {double rate = 0.9}) =>
      _call('ttsPrefetch', {'texts': texts, 'rate': rate});
  Future<void> playSfx(String kind) => _call('playSfx', kind);
  Future<void> stopSpeaking() => _call('stopSpeaking');
  Future<bool> openTtsSettings() async => (await _call<bool>('openTtsSettings')) ?? false;

  // ---- speaking practice ----
  Future<bool> canListen() async => (await _call<bool>('canListen')) ?? false;

  /// readies the offline speech model for a speaking screen (Google Play downloads it the first time, then it is
  /// loaded): 'ready', 'none' (no model for this install: the phone's own recognizer listens) or 'fail'
  Future<String> asrPrepare() async => await _call<String>('asrPrepare') ?? 'none';

  // ---- Huhu's own pictures (ArtPack.kt, lib/ui/art_img.dart) ----
  /// where the pictures are: {assets: true} (inside this APK: read each with [artRead]), {dir: path} (Play's
  /// on-demand pack folder) or null (not on the phone)
  Future<Map?> artLocate() => _call<Map>('artLocate');

  /// one picture from the APK's own assets ('words/82f9_679c.webp')
  Future<Uint8List?> artRead(String path) => _call<Uint8List>('artRead', path);

  /// asks Google Play for the picture pack, quietly: 'ready', 'wait' (Play waits for Wi-Fi), 'none' or 'fail'
  Future<String> artFetch() async => await _call<String>('artFetch') ?? 'none';

  // ---- the Downloads sheet (PackDownloads.kt, lib/app/downloads.dart) ----
  /// {metered, packs: [{n, s, d, t, e}]} of the three on-demand packs
  Future<String?> packStatus() => _call<String>('packStatus');

  /// gets [ids]; on a metered network only with [data], else they wait for Wi-Fi
  Future<void> packFetch(List<String> ids, {bool data = false}) => _call('packFetch', {'ids': ids, 'data': data});
  Future<void> packCancel(List<String> ids) => _call('packCancel', ids);

  Completer<void>? _stopWait;

  /// [f], or null as soon as [listenStop] is called (the learner stopped while the model was being readied)
  Future<T?> untilListenStop<T>(Future<T> f) async {
    final stop = _stopWait = Completer<void>();
    try {
      return await Future.any<T?>([f, stop.future.then((_) => null)]);
    } finally {
      if (identical(_stopWait, stop)) _stopWait = null;
    }
  }

  Future<List<String>?> listen(String prompt) async {
    final s = await _call<String>('listen', prompt);
    if (s == null) return null;
    if (s == '!') return const ['!'];
    try {
      return [for (final x in json.decode(s) as List) '$x'];
    } catch (_) {
      return null;
    }
  }

  Future<List<String>?> listenIn({int limitMs = 15000, bool conversation = false, List<String> hotwords = const []}) async {
    final args = (conversation || hotwords.isNotEmpty)
        ? {'limitMs': limitMs, 'conversation': conversation, if (hotwords.isNotEmpty) 'hotwords': hotwords}
        : limitMs;
    final s = await _call<String>('listenStart', args);
    if (s == null) return null;
    if (s == '!' || s == 'denied') return [s];
    try {
      return [for (final x in json.decode(s) as List) '$x'];
    } catch (_) {
      return null;
    }
  }

  @visibleForTesting
  static Future<Object?> Function(String method, Object? argument)? talkAudioTest;

  Future<T?> _talkCall<T>(String method, [Object? argument]) async {
    final mock = talkAudioTest;
    return mock == null ? _call<T>(method, argument) : await mock(method, argument) as T?;
  }

  // ---- chapter dialogue voices (v2.1, VoicePack.kt) ----
  /// the clip index json ({"v":1,"clips":[names]}) when the clips are on the phone, else null
  Future<String?> voiceIndex() => _call<String>('voiceIndex');

  /// plays one clip; true once it was heard (or stopped), false when it could not play
  Future<bool> voicePlay(String name, {double speed = 1}) async =>
      await _call<bool>('voicePlay', {'name': name, 'speed': speed}) ?? false;

  /// a recording or the phone's voice is about to play by itself: wakes the sound path (AudioWake.kt)
  Future<void> audioWake() => _call('audioWake');
  Future<void> voiceStop() => _call('voiceStop');

  // ---- the learner's own recordings of 你's lines (v2.1 你, OwnVoice.kt) ----
  /// keeps the last [talkRecord] as the line [name]; false when there was none or it could not be written
  Future<bool> ownKeep(String name) async => await _call<bool>('ownKeep', name) ?? false;

  /// plays the line [name]; true once heard (or stopped), false when there is no such recording
  Future<bool> ownPlay(String name) async => await _call<bool>('ownPlay', name) ?? false;
  Future<List<String>> ownList() async => [for (final x in await _call<List<Object?>>('ownList') ?? const []) '$x'];

  /// deletes the line [name], or every recording when null
  Future<void> ownDelete([String? name]) => _call('ownDelete', name);

  Future<bool> talkAudioSupported() async => await _talkCall<bool>('talkAudioSupported') ?? false;
  Future<bool> talkDownloadOnDevice() async => await _talkCall<bool>('talkDownloadOnDevice') ?? false;
  Future<Map<Object?, Object?>?> talkRecord() => _talkCall<Map<Object?, Object?>>('talkRecord');
  Future<void> talkRecordStop() => _talkCall('talkRecordStop');
  Future<bool> talkAudioPlay() async => await _talkCall<bool>('talkAudioPlay') ?? false;
  Future<void> talkAudioPause() => _talkCall('talkAudioPause');
  Future<void> talkAudioSeek(int ms) => _talkCall('talkAudioSeek', ms);
  Future<int> talkAudioPosition() async => await _talkCall<int>('talkAudioPosition') ?? 0;
  Future<void> talkAudioClear() => _talkCall('talkAudioClear');

  Future<List<String>?> talkAudioSend({int? recordedMs, List<String> hotwords = const []}) async {
    final arg = hotwords.isEmpty ? recordedMs : {'recordedMs': recordedMs, 'hotwords': hotwords};
    final result = await _talkCall<String>('talkAudioSend', arg);
    if (result == null || result == '!' || result == 'denied') return null;
    try {
      return [for (final text in json.decode(result) as List) '$text'];
    } catch (_) {
      return null;
    }
  }

  Future<void> listenStop() {
    final w = _stopWait;
    _stopWait = null;
    if (w != null && !w.isCompleted) w.complete();
    return _call('listenStop');
  }

  Future<bool> micGranted() async => (await _call<bool>('micGranted')) ?? false;

  /// asks for the microphone (Android's own question); false = refused, also when the phone no longer asks
  Future<bool> micRequest() async => (await _call<bool>('micRequest')) ?? false;
  Future<void> openAppSettings() => _call('openAppSettings');

  // ---- daily reminder ----
  Future<void> setReminder(Map<String, Object?> r) => _call('setReminder', json.encode(r));
  Future<void> markStudied() => _call('markStudied');
  Future<void> setRestDays(List<int> d) => _call('setRestDays', json.encode(d));
  Future<String> notifStatus() async => await _call<String>('notifStatus') ?? 'unsupported';
  Future<bool> requestNotifications() async {
    if (off || kIsWeb || !Platform.isAndroid) return false;
    final prev = _notif;
    if (prev != null && !prev.isCompleted) prev.complete(false);
    final c = _notif = Completer<bool>();
    await _call('requestNotifications');
    return c.future.timeout(const Duration(seconds: 60), onTimeout: () {
      if (identical(_notif, c)) _notif = null;
      return false;
    });
  }

  Future<void> openNotifSettings() => _call('openNotifSettings');
  Future<bool> canRemind() async => (await _call<bool>('canRemind')) ?? false;

  // ---- sharing, links, widget ----
  Future<bool> shareText(String text) async => (await _call<bool>('shareText', text)) ?? false;
  Future<bool> shareImage(Uint8List png, String text) async =>
      (await _call<bool>('shareImage', {'png': png, 'text': text})) ?? false;
  Future<void> openUrl(String url) => _call('openUrl', url);

  /// the app's page in the Play app (or Google Play in a browser), for Settings › Rate on Google Play
  Future<void> openPlayPage() => _call('openPlayPage');
  Future<void> setWidget(Map<String, Object?> data) => _call('setWidget', json.encode(data));
  Future<void> setWords(String data) => _call('setWords', data);
  Future<String?> takeWord() => _call<String>('takeWord');
  void Function(String id)? openWord;

  // ---- file backup (SAF + FileProvider) & Google Drive appDataFolder sync ----
  Future<bool> saveBackupFile(String filename, Uint8List bytes) async =>
      (await _call<bool>('saveBackupFile', {'name': filename, 'bytes': bytes})) ?? false;
  Future<bool> shareBackupFile(String filename, Uint8List bytes, String subject) async =>
      (await _call<bool>('shareBackupFile', {'name': filename, 'bytes': bytes, 'subject': subject})) ?? false;
  Future<Uint8List?> pickBackupFile() => _call<Uint8List>('pickBackupFile');
  Future<Uint8List?> takeBackupFile() => _call<Uint8List>('takeBackupFile');
  void Function()? onBackupOverflow;
  final _incoming = <(Uint8List, bool)>[];
  Future<void> Function(Uint8List bytes)? _preview;
  // A dismissed navigator may never complete the old sheet's Future.
  // A new host owns its own queue drain.
  Future<void> Function(Uint8List bytes)? _draining;
  bool _again = false;

  void setBackupPreview(Future<void> Function(Uint8List bytes)? preview) {
    _preview = preview;
    if (preview == null) _draining = null;
    if (preview != null) unawaited(_drainBackups());
  }

  Future<void> _drainBackups() async {
    final preview = _preview;
    if (preview == null) return;
    if (identical(_draining, preview)) {
      _again = true;
      return;
    }
    _draining = preview;
    try {
      while (identical(_preview, preview)) {
        _again = false;
        if (_incoming.isEmpty) {
          final bytes = await takeBackupFile();
          if (bytes != null) _incoming.add((bytes, true));
        }
        if (_incoming.isEmpty) {
          if (_again) continue;
          break;
        }
        if (!identical(_preview, preview)) {
          unawaited(_drainBackups());
          break;
        }
        final (bytes, needsAck) = _incoming.removeAt(0);
        try {
          await preview(bytes);
        } finally {
          if (needsAck) await _call<void>('finishBackupFile');
        }
      }
    } finally {
      if (identical(_draining, preview)) _draining = null;
    }
  }

  Future<Map<Object?, Object?>?> driveStatus() => _call<Map<Object?, Object?>>('driveStatus');
  Future<Map<Object?, Object?>?> driveSignIn() => _call<Map<Object?, Object?>>('driveSignIn');
  Future<void> driveSignOut() => _call<void>('driveSignOut');
  Future<Map<Object?, Object?>?> driveDownload() => _call<Map<Object?, Object?>>('driveDownload');
  Future<Map<Object?, Object?>?> drivePrevious() => _call<Map<Object?, Object?>>('drivePrevious');
  Future<Map<Object?, Object?>?> driveUpload(Uint8List bytes) => _call<Map<Object?, Object?>>('driveUpload', bytes);

  // ---- 护法: donations through Google Play Billing (Donate.kt) ----
  Future<({List<({String id, String price})> items, int done})?> donProducts(List<String> ids) async {
    final s = await _call<String>('donProducts', json.encode(ids));
    if (s == null) return null;
    try {
      final m = json.decode(s) as Map;
      if (m['ok'] != true) return null;
      return (
        items: [for (final e in m['items'] as List) (id: '${(e as Map)['id']}', price: '${e['price']}')],
        done: (m['done'] as num?)?.toInt() ?? 0,
      );
    } catch (_) {
      return null;
    }
  }

  Future<String> donBuy(String id) async => await _call<String>('donBuy', id) ?? 'error';

  /// v2.0.8: donations paid while the app thought they failed, consumed now (Donate.sweepOnOpen); 0 off Google Play
  Future<int> donSweep() async => await _call<int>('donSweep') ?? 0;

  List<String> sysLangs() => PlatformDispatcher.instance.locales.map((l) => l.toLanguageTag()).toList();

  bool get isAndroid => androidTest ?? (!off && !kIsWeb && Platform.isAndroid);

  /// in tests: behave as the Android app (the lesson's microphone paths)
  static bool? androidTest;
}
