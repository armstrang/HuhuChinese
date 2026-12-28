import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/data/pinyin.dart';

import 'screens_test.dart' show bootApp;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  TtsVoiceInfo v(String n, {bool off = true, bool on = false}) =>
      TtsVoiceInfo(name: n, locale: n.contains('-tw-') ? 'zh-TW' : 'zh-CN', quality: 400, offline: off, active: on);

  test('two men and two women, the default one first, one row for a voice that is both offline and online', () async {
    await bootApp({}, lang: 'id');
    app.ttsVoices = [
      v('cmn-cn-x-ccc-local'),
      v('cmn-cn-x-ccc-network', off: false),
      v('cmn-cn-x-cce-local'),
      v('cmn-cn-x-ccd-network', off: false),
      v('cmn-cn-x-ccd-local'),
      v('cmn-cn-x-ssa-local', on: true),
      v('cmn-tw-x-ctc-local'),
      v('vivo-voice-7'),
      v('zh-CN-SMTm00'),
    ];
    expect(
      [for (final x in app.voicePeople) (app.ttsVoiceLabel(x.voice.name), x.voice.name)],
      [
        ('Laki-laki 1', 'cmn-cn-x-cce-local'),
        ('Laki-laki 2', 'cmn-cn-x-ccd-local'),
        ('Perempuan 1', 'cmn-cn-x-ssa-local'),
        ('Perempuan 2', 'cmn-cn-x-ccc-local'),
        ('Perempuan 3', 'cmn-tw-x-ctc-local'),
        ('Suara 1', 'vivo-voice-7'),
        ('Laki-laki 3', 'zh-CN-SMTm00'),
      ],
    );
    // a man as the main voice: the woman of a simulation gets a woman's voice, the man keeps the main one
    app.ttsVoices = [v('cmn-cn-x-ccd-local', on: true), v('cmn-cn-x-cce-local'), v('cmn-cn-x-ssa-local')];
    app.ttsVoiceM = 'auto';
    expect(app.otherVoice, isNull);
    expect(app.womanVoice, 'cmn-cn-x-ssa-local');
    app.ttsVoices = const [];
  });

  test('a voice that cannot speak says so: the ask to install one, or a toast', () async {
    await bootApp({}, lang: 'id');
    final asked = <String>[];
    app.onTtsMissing = asked.add;
    app.activeTts.value = 'x';
    Native.I.ttsEv!({'t': 'error', 'code': -100, 'state': 'missing', 'sid': 'x'});
    expect(asked, ['missing']);
    expect(app.activeTts.value, isNull);
    Native.I.ttsEv!({'t': 'error', 'code': -6, 'sid': 'y'});
    expect(asked, ['missing']);
    expect(app.toastV.value?.msg, app.dna.voiceFail);
  });

  test('卷 alone is said juàn', () => expect(ttsNormalize('卷', pinyin: 'juàn'), '倦'));
}
