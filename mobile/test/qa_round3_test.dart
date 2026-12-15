// QA retest, 15 Dec 2026 (phase 2 on main 8f132de): the engineer's third local round.
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/backup.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/app/speaking_i18n.dart';
import 'package:xueci/app/talk/dialog.dart';
import 'package:xueci/app/talk/nlu.dart';
import 'package:xueci/app/talk/practice.dart';
import 'package:xueci/app/talk/recognition.dart';
import 'package:xueci/data/store.dart';

import 'deep_audit_test.dart' show boot, connect;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  Native.off = true;

  group('damaged files no longer lock export and Drive', () {
    const keys = [
      'xc_lvl', 'xc_days', 'xc_tests', 'xc_goal', 'xc_w', 'xc_fit', 'hsk16_known', 'xc_schema', 'xc_mock', 'xc_game',
      'xc_dn', 'xc_ear', 'xc_res', 'xc_legacy',
    ];

    Directory damaged(String key) {
      final dir = Directory.systemTemp.createTempSync('xc_r3_');
      addTearDown(() => dir.deleteSync(recursive: true));
      File('${dir.path}/$key.json').writeAsStringSync('{"broken": ');
      File('${dir.path}/xc_mem.json').writeAsStringSync('{}');
      return dir;
    }

    for (final key in keys) {
      test('$key is moved aside and the key starts again', () {
        final dir = damaged(key);
        final s = Store(FileBackend(dir))..open();
        expect(s.checkForBackup(), isTrue);
        expect(s.canPersist, isTrue);
        expect(File('${dir.path}/$key.json').existsSync(), isFalse);
        expect(dir.listSync().whereType<File>().any((f) => f.path.contains('$key.json.') && f.path.endsWith('.damaged')),
            isTrue, reason: 'the damaged bytes are kept');
      });
    }

    test('learning keys are told once; rebuilt ones quietly', () {
      final dir = Directory.systemTemp.createTempSync('xc_r3_');
      addTearDown(() => dir.deleteSync(recursive: true));
      for (final k in ['xc_lvl', 'xc_days', 'xc_fit']) {
        File('${dir.path}/$k.json').writeAsStringSync('[');
      }
      final s = Store(FileBackend(dir))..open();
      var told = 0;
      s.onResetLearning = () => told++;
      s.checkForBackup();
      expect(s.resetLearning, {'xc_lvl', 'xc_days'});
      expect(told, 1);
    });

    test('a damaged schema is written again and runs no old migration', () {
      final dir = damaged('xc_schema');
      File('${dir.path}/mm_stats.json').writeAsStringSync('{"1:你":[3,0,9]}');
      final s = Store(FileBackend(dir))..open();
      s.migrate({'1:你'});
      expect(s.get('xc_schema'), Store.schema);
      expect(s.get('mm_stats'), {'1:你': [3, 0, 9]});
      expect(s.canPersist, isTrue);
      expect(s.resetLearning, isEmpty);
    });

    test('the app opens, tells the learner, and Drive brings the realm back', () async {
      final healthy = await boot();
      healthy.lm.lvInfo = {'lv': 3, 'src': 'test', 'r': 3, 'at': DateTime.now().millisecondsSinceEpoch, 'hist': []};
      final cloud = makeBackupBytes(healthy);

      final dir = damaged('xc_lvl');
      final a = await boot(FileBackend(dir));
      expect(a.store.canPersist, isTrue);
      expect(a.toastV.value?.msg, SpeakingCopy('id').storeResetLearning);
      connect(a);
      addTearDown(() {
        a.driveSync.dispose();
        Native.callTest = null;
      });
      Native.callTest = (m, v) async {
        if (m == 'driveDownload') return {'bytes': cloud};
        if (m == 'driveUpload') return {'ok': true, 'syncedAt': 1};
        return null;
      };
      expect(await a.driveSync.syncNow(a), isTrue);
      expect(a.lm.realm(), 3);
    });
  });

  test('是 before a number stays "is": 还是三天 is not 还十三天', () {
    expect(TalkNlu.repair('二十箱有现货，发货时间还是三天。', protectAmounts: true), '二十箱有现货，发货时间还是三天。');
    expect(TalkNlu.repair('交货期是五天'), '交货期是五天');
    expect(TalkNlu.repair('给您打久折'), '给您打九折');
    expect(TalkNlu.repair('星期屋'), '星期五');
  });

  test('BCT practice: 还是 "still" after another amount passes; 一块 "together" is not one yuan', () {
    final scenarios = <String, Scenario>{};
    for (int seed = 0; seed < 30; seed++) {
      for (final (s, _) in practicePool(PracticeLevel.a, Random(seed))) {
        if (s.practice != null) scenarios[s.practice!.example.zh] = s;
      }
    }
    final nlu = TalkNlu();
    void batch(String key, List<(bool, String)> entries) {
      final s = scenarios[key]!;
      for (final (expected, v) in entries) {
        final d = TalkDialog(s, forwardOnly: true)..open();
        final r = readTalkSpeech(nlu, d, [v]).primary;
        d.reply(r.text, r.frames);
        expect(d.st.end == 'good', expected, reason: v);
      }
    }

    batch('您好，二十箱有现货。', [
      (true, '二十箱有现货，发货时间还是三天。'),
      (true, '您好，二十箱有现货，运费还是五百元。'),
      (false, '您好，二十箱还是三十箱有现货？'),
      (false, '您好，二十箱，还是三十箱有现货？'),
      (false, '您好，有二十箱还是三十？'),
    ]);
    batch('可以，批发价是每件二十元。', [
      (true, '可以，我们一块定下来，批发价是每件二十元。'),
      (true, '可以，这一块批发价是每件二十元。'),
      (true, '可以，我们一块商量好了，批发价是每件二十元。'),
      (false, '可以，批发价是每件二十块还是二十五元？'),
      (false, '可以，批发价是每件二十元还是二十五块？'),
      (false, '可以，批发价是每件二十元或者二十五元。'),
    ]);
  });

  group('a changing notice', () {
    late App a;
    setUpAll(() async => a = await boot());

    testWidgets('a queued download line is replaced, then taken down once the model is ready', (tester) async {
      a.toast('other', 8000);
      a.toast('Mengunduh 10%', 60000, 'asr');
      a.toast('Mengunduh 60%', 60000, 'asr');
      expect(a.toastV.value?.msg, 'other');
      a.dropToast('asr');
      await tester.pump(const Duration(seconds: 9));
      expect(a.toastV.value, isNull, reason: 'nothing of the download waits behind it');
    });

    testWidgets('a showing download line updates in place and goes when dropped', (tester) async {
      a.toast('Mengunduh 10%', 60000, 'asr');
      a.toast('Mengunduh 60%', 60000, 'asr');
      expect(a.toastV.value?.msg, 'Mengunduh 60%');
      a.toast('after', 3000);
      a.dropToast('asr');
      expect(a.toastV.value?.msg, 'after');
      await tester.pump(const Duration(seconds: 4));
      expect(a.toastV.value, isNull);
    });
  });
}
