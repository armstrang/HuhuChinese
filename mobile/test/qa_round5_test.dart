// QA retest of main 7bd17f5 (15 Dec 2026), round 5: a move from v1.x cut off mid-write is finished on the next start
// (R4-1), 还是 is a choice only right after the first amount (R4-2), an about-amount still counts (R4-3), and the
// first BCT answer waits for the talk model (its test change is in screens_test and talk_recognition_screen_test).
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/app/talk/dialog.dart';
import 'package:xueci/data/store.dart';

/// remembers every batch written, in order
class _LogBackend extends MemoryBackend {
  _LogBackend([super.init]);
  final batches = <Map<String, String?>>[];
  @override
  void write(Map<String, String?> changes) {
    batches.add(Map.of(changes));
    super.write(changes);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  Native.off = true;
  const old = {'mm_stats': '{"1:爱":[3,1],"1:八":[2,0]}', 'hsk16_known': '["1:爱"]', 'xc_onb': '0', 'mm_lang': '"id"'};

  group('R4-1: a move from v1.x that was cut off is finished', () {
    test('Store: only the missing keys are taken, raw word stats are migrated again', () {
      // on disk: the schema, xc_onb (practised on since, so it differs) and the mark; mm_stats never landed
      final s = Store(MemoryBackend({'xc_schema': '3', 'xc_onb': '1', 'xc_legacy': '2'}))
        ..open(legacy: old, resume: true);
      expect(s.get('xc_onb', 0), 1, reason: 'what is already here stays');
      expect(s.get('mm_lang', ''), 'id');
      s.migrate({'1:爱', '1:八'});
      final st = s.get('mm_stats', {}) as Map;
      expect(st['1:爱'], [3, 1, 2], reason: 'a raw v1 row gets its level');
      expect(st['1:八'], [2, 0, 2]);
      expect(s.get('xc_schema', 0), Store.schema);
    });

    test('Store: rows that already moved are not touched again', () {
      final s = Store(MemoryBackend({'mm_stats': '{"1:爱":[9,0,13]}', 'xc_legacy': '2'}))
        ..open(legacy: old, resume: true);
      s.migrate({'1:爱', '1:八'});
      expect((s.get('mm_stats', {}) as Map)['1:爱'], [9, 0, 13]);
      expect(s.get('xc_onb', 1), 0, reason: 'a key that never landed comes in');
    });

    test('App: a first start marks the move, then takes the mark off once it is written', () async {
      final be = _LogBackend();
      final a = await App.boot(backend: be, sysLang: 'id', askLegacy: () async => old);
      expect(be.batches.first, {'xc_legacy': '2'}, reason: 'the mark goes down before anything of the move');
      expect(be.box.containsKey('xc_legacy'), isFalse);
      expect(be.box['xc_onb'], '0');
      expect((a.store.get('mm_stats', {}) as Map).keys, containsAll(['1:爱', '1:八']));
    });

    test('App: the start after an interrupted move fills in the rest and clears the mark', () async {
      final be = _LogBackend({'xc_schema': '3', 'xc_onb': '1', 'mm_lang': '"en"', 'xc_legacy': '2'});
      var asked = 0;
      final a = await App.boot(
        backend: be,
        sysLang: 'id',
        askLegacy: () async {
          asked++;
          return old;
        },
      );
      expect(asked, 1);
      expect(be.box.containsKey('xc_legacy'), isFalse);
      expect(be.box['xc_onb'], '1');
      expect(be.box['mm_lang'], '"en"');
      expect((a.store.get('mm_stats', {}) as Map)['1:爱'], [3, 1, 2]);
    });

    test('App: when the old data cannot be read on that start, the mark stays for the next one', () async {
      final be = _LogBackend({'xc_schema': '3', 'xc_onb': '1', 'xc_legacy': '2'});
      await App.boot(backend: be, sysLang: 'id', askLegacy: () async => const {'!': '1'});
      expect(be.box['xc_legacy'], '2');
      expect(be.box.containsKey('mm_stats'), isFalse);
    });

    test('App: progress with no mark is never asked again (R3-1 stays)', () async {
      var asked = 0;
      final be = _LogBackend({'mm_stats': '{"1:八":[1,0,2]}', 'xc_onb': '1'});
      await App.boot(
        backend: be,
        sysLang: 'id',
        askLegacy: () async {
          asked++;
          return old;
        },
      );
      expect(asked, 0);
    });
  });

  group('BCT practice 还是', () {
    test('R4-2: 还是 away from the first amount means "still"', () {
      for (final line in [
        '保修一年，交货还是三十天',
        '保修一年，交货时间还是三十天。',
        '二十箱有现货，发货时间还是三天',
        '起订量还是五百件',
        '每件二十元，运费还是五百元',
      ]) {
        expect(TalkDialog.debugHaishiChoice(line), isFalse, reason: line);
      }
    });

    test('R4-3: an about-amount on either side is still a choice', () {
      for (final line in [
        '二十箱还是三十多箱？',
        '二十多箱还是三十箱？',
        '十几天还是二十天？',
        '二十来件还是三十件',
        '二十箱，还是三十多箱？',
      ]) {
        expect(TalkDialog.debugHaishiChoice(line), isTrue, reason: line);
      }
    });

    test('earlier choices still read as choices', () {
      for (final line in [
        '二十箱还是三十箱',
        '二十箱呢，还是三十箱？',
        '一年还是六个月',
        '二十件还是三十个？',
        '每件二十元还是二十五',
        '打八折还是九折？',
        '您好，二十箱有现货，一年还是六个月？',
      ]) {
        expect(TalkDialog.debugHaishiChoice(line), isTrue, reason: line);
      }
    });
  });
}
