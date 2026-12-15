// QA retest of main 7d13ae2 (15 Dec 2026), round 4: the old version's data never goes over progress (R3-1), counters
// of one kind make 还是 a choice (R3-2), 按一块算 is one yuan (R3-3), and TalkBack hears why Save waits (R3-4).
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/me.dart';
import 'package:xueci/app/speaking_i18n.dart';
import 'package:xueci/app/talk/dialog.dart';
import 'package:xueci/app/talk/nlu.dart';
import 'package:xueci/app/talk/practice.dart';
import 'package:xueci/app/talk/recognition.dart';
import 'package:xueci/data/store.dart';
import 'package:xueci/ui/glass.dart';
import 'package:xueci/ui/me_setup.dart';
import 'package:xueci/ui/qi.dart' show qiOn;
import 'package:xueci/ui/shell.dart';
import 'package:xueci/ui/splash.dart' show splashOn;

import 'screens_test.dart' show bootApp, loadFonts, sample;

void main() {
  group('R3-1: the old version never goes over progress', () {
    const old = {'mm_stats': '{"1:爱":[3,1]}', 'xc_onb': '0'};

    test('progress without a schema (its rewrite never landed) keeps its own data', () {
      final dir = Directory.systemTemp.createTempSync('xc_r4_');
      addTearDown(() => dir.deleteSync(recursive: true));
      // the damaged schema was moved aside on the start before; the rewrite never reached the disk
      File('${dir.path}/xc_schema.json.123.damaged').writeAsStringSync('{"broken": ');
      File('${dir.path}/mm_stats.json').writeAsStringSync('{"1:八":[1,0,2]}');
      File('${dir.path}/xc_onb.json').writeAsStringSync('1');
      final s = Store(FileBackend(dir))..open(legacy: old);
      expect((s.get('mm_stats', {}) as Map).keys, ['1:八']);
      expect(s.get('xc_onb', 0), 1);
    });

    test('any learning key counts, also a working copy', () {
      expect(Store.hasProgress({'xc_mem': '{}'}), isTrue);
      expect(Store.hasProgress({'hsk16_known': '[]'}), isTrue);
      expect(Store.hasProgress({'recovery_xc_log': '[]'}), isTrue);
      expect(Store.hasProgress({'xc_note': '{}'}), isTrue);
      expect(Store.hasProgress({}), isFalse);
      expect(Store.hasProgress({'xc_legacy': '1'}), isFalse);
      expect(Store.hasProgress({'xc_schema': '3'}), isFalse);
      expect(Store.hasProgress({'hsk16_theme': '"dark"', 'mm_lang': '"id"'}), isFalse);
    });

    test('a real first start still moves the old data; a failed move still adopts it', () {
      final first = Store(MemoryBackend({}))..open(legacy: old);
      expect((first.get('mm_stats', {}) as Map).keys, ['1:爱']);
      final retry = Store(MemoryBackend({'xc_schema': '3', 'xc_onb': '1', 'mm_stats': '{}'}))
        ..open(legacy: old, adopt: true);
      expect((retry.get('mm_stats', {}) as Map).keys, ['1:爱']);
    });
  });

  group('BCT practice', () {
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

    test('R3-2: two counters of one kind make 还是 a choice; another kind of amount stays "still"', () {
      batch('您好，二十箱有现货。', [
        (true, '二十箱有现货，发货时间还是三天。'),
        (false, '二十件还是三十个？'),
        (false, '您好，二十箱还是三十件有现货？'),
        (false, '二十箱还是三十箱'),
        (false, '三天还是五天发货'),
        (false, '您好，二十箱有现货，一年还是六个月？'),
      ]);
      batch('可以，批发价是每件二十元。', [(false, '可以，批发价是每件二十块还是二十五元？'), (false, '每件二十元还是二十五')]);
    });

    test('R3-3: 按一块算 is one yuan; 一块 meaning "together" stays', () {
      batch('可以，批发价是每件二十元。', [
        (true, '可以，我们一块安排，批发价是每件二十元。'),
        (true, '可以，这一块批发价是每件二十元。'),
        (false, '可以，批发价按一块算。'),
        (false, '可以，批发价是每件一块。'),
      ]);
    });

    test('the sentences QA keeps passing', () {
      for (final line in ['二十箱有现货，发货时间还是三天', '起订量还是五百件', '运费还是我们出', '付款方式还是三十天结']) {
        expect(TalkDialog.debugHaishiChoice(line), isFalse, reason: line);
      }
      for (final line in [
        '二十块还是二十五元？',
        '二十箱还是三十箱',
        '打八折还是九折？',
        '一年还是两年？',
        '三天还是五天发货',
        '每件二十元还是二十五',
        '二十件还是三十个？',
        '一年还是六个月',
      ]) {
        expect(TalkDialog.debugHaishiChoice(line), isTrue, reason: line);
      }
    });

    test('level B: a year or a discount offered as a choice is not an answer', () {
      final b = <String, Scenario>{};
      for (int seed = 0; seed < 30; seed++) {
        for (final (s, _) in practicePool(PracticeLevel.b, Random(seed))) {
          if (s.practice != null) b[s.practice!.example.zh] = s;
        }
      }
      for (final (key, line) in [('我们同意按原条款续签一年。', '我们同意续签一年还是两年？'), ('同意，这批订单可以打九折。', '同意，打八折还是九折？')]) {
        final d = TalkDialog(b[key]!, forwardOnly: true)..open();
        final r = readTalkSpeech(nlu, d, [line]).primary;
        d.reply(r.text, r.frames);
        expect(d.st.end == 'good', isFalse, reason: line);
      }
    });

    test('one-yuan prices are read as money, never as "together"', () {
      for (final (line, yuan) in [
        ('每件一块', '一元'),
        ('这一块五', '一点50元'),
        ('十一块钱', '十一元'),
        ('一块钱一个', '一元'),
        ('按一块算', '一元'),
      ]) {
        expect(TalkDialog.debugNormalize(line), contains(yuan), reason: line);
      }
      expect(TalkDialog.debugNormalize('我们一块安排'), contains('一块儿'));
    });
  });

  group('R3-4: TalkBack hears why Save waits', () {
    setUpAll(() async {
      noBlur = true;
      qiOn = false;
      splashOn = false;
      await loadFonts();
    });

    testWidgets('Save before a gender is said aloud', (t) async {
      await t.runAsync(() => bootApp({...sample(), 'xc_onb': '1'}, lang: 'id'));
      t.view.physicalSize = const Size(412, 892) * 2;
      t.view.devicePixelRatio = 2;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await t.pumpWidget(const XueCiApp());
      await t.pump(const Duration(seconds: 2));
      navKey.currentState!.push(
        MaterialPageRoute<void>(
          builder: (c) => Material(
            child: SingleChildScrollView(child: MeSetup(onDone: () {})),
          ),
        ),
      );
      for (var i = 0; i < 6; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      t.takeAnnouncements();
      await t.ensureVisible(find.text(app.t.meSave));
      await t.tap(find.text(app.t.meSave));
      await t.pump(const Duration(milliseconds: 100));
      final said = t.takeAnnouncements().map((a) => a.message).toList();
      expect(said, [SpeakingCopy('id').meGenderFirst]);
      expect(Me.of(app), isNull);
      await t.pump(const Duration(seconds: 1));
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 100));
    });
  });
}
