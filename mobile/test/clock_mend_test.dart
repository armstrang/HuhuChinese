import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/backup.dart';
import 'package:xueci/app/clock_mend.dart';
import 'package:xueci/app/deletions.dart';
import 'package:xueci/app/lesson/marks.dart';
import 'package:xueci/app/lesson/review_queue.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/app/syllabus.dart';
import 'package:xueci/data/store.dart';
import 'package:xueci/engine/js.dart';
import 'package:xueci/engine/learn.dart';

/// A phone whose date once stood far ahead: what was practised then comes back once the date is right (audit, 28 Dec 2026).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const right = 400 * 1440, wrong = right + 400 * 1440;
  var now = right;

  Future<App> boot(MemoryBackend b) async {
    Native.off = true;
    return app = await App.boot(backend: b, random: LcgRandom(3), clock: () => now, tzOffset: 0, sysLang: 'id');
  }

  void study(App a) {
    for (final w in a.by(1).take(12)) {
      a.lm.answer(w, Ans('m', true, ms: 3000));
    }
    a.gprog.answer('1-001', true);
    a.bprog.answer('发票', true);
    a.lm.noteTest();
    final today = a.lm.today();
    a.note['sl'] = {
      'h1-01': {'st': 9, 'd': today, 'rv': today + 3},
    };
    a.note[ReviewQueue.key] = {
      'q1': {'c': 'h1-01', 'i': {}, 'n': 0, 'd': today + 1, 'l': today, 'm': 1},
    };
    a.note['sy'] = {'rj': now};
    a.saveNote();
  }

  test('what was practised on a date far ahead comes back when the date is right', () async {
    now = right;
    final b = MemoryBackend({'xc_onb': '1'});
    var a = await boot(b);
    now = wrong;
    study(a);
    expect(mendClock(a), isFalse, reason: 'on that date nothing lies ahead');
    a.lm.pause();
    a.store.flush();

    now = right;
    a = await boot(b);
    final id = a.by(1).first.id, m = a.lm.mem[id]!;
    expect(m.w[2], now);
    expect(m.i, now);
    expect(m.m![2], now);
    expect(a.gprog.j['1-001']![2], now);
    expect(a.bprog.j['发票']![2], now);
    expect(a.lm.canTest(), isTrue);
    expect(SyllabusEngine.canRealmJump(a), isTrue);
    expect(LessonMarks.dueRevisit(a), 'h1-01');
    expect((a.note[ReviewQueue.key] as Map)['q1']['d'], a.lm.today());
    expect(mendClock(a), isFalse, reason: 'once is enough');
    now += 60 * 1440;
    expect(a.lm.plan().due, greaterThan(0));
  });

  test('a few days ahead, and a date that is wrong itself, are left alone', () async {
    now = right;
    final a = await boot(MemoryBackend({'xc_onb': '1'}));
    study(a);
    final id = a.by(1).first.id;
    now = right - 5 * 1440;
    expect(mendClock(a), isFalse);
    now = 10 * 1440; // January 2026: before this version was made
    expect(mendClock(a), isFalse);
    expect(a.lm.mem[id]!.w[2], right);
  });

  test('a backup from such a phone is mended as it comes in', () async {
    now = wrong;
    final other = await boot(MemoryBackend({'xc_onb': '1'}));
    study(other);
    other.note.remove(ReviewQueue.key); // its made-up question has nothing in it
    final bytes = makeBackupBytes(other);
    now = right;
    final a = await boot(MemoryBackend({'xc_onb': '1'}));
    expect(await applyRestore(a, (await readBackupBytes(a, bytes))!, mode: RestoreMode.merge, saveUndo: false), isTrue);
    expect(a.lm.mem[a.by(1).first.id]!.w[2], now);
    expect(a.lm.canTest(), isTrue);
  });

  test('a level started over on such a date does not take the words practised later at each sync', () async {
    now = wrong;
    final other = await boot(MemoryBackend({'xc_onb': '1'}));
    study(other);
    other.note.remove(ReviewQueue.key);
    Deletions.level(other, 1);
    final drive = makeBackupBytes(other);
    now = right;
    final a = await boot(MemoryBackend({'xc_onb': '1'}));
    for (var k = 0; k < 2; k++) {
      final w = a.by(1)[20 + k];
      a.lm.answer(w, Ans('m', true, ms: 3000));
      expect(await applyRestore(a, (await readBackupBytes(a, drive))!, mode: RestoreMode.merge, fromDrive: true, saveUndo: false), isTrue);
      expect(a.lm.mem.containsKey(w.id), isTrue);
    }
    expect(Deletions.of(a.note[Deletions.key]), isEmpty);
    // one made on a right date still holds
    Deletions.level(a, 1);
    expect(mendClock(a), isFalse);
    expect(Deletions.of(a.note[Deletions.key])['1']![1], now);
  });

  test('the weekly look backs go on after such a date', () async {
    now = right;
    final a = await boot(MemoryBackend({'xc_onb': '1'}));
    void day() {
      for (final w in a.by(1).take(5)) {
        a.lm.answer(w, Ans('m', true, ms: 3000));
      }
      a.wraps.keep();
    }

    for (var d = 0; d < 21; d++, now += 1440) {
      day();
    }
    now = wrong;
    day();
    now = right + 21 * 1440;
    for (var d = 0; d < 14; d++, now += 1440) {
      day();
    }
    final weeks = ((a.store.get('xc_wrap', null) as Map)['w'] as Map).keys.map((k) => int.parse('$k')).toList();
    expect(weeks.every((w) => w < a.lm.today()), isTrue);
    expect(weeks.length, inInclusiveRange(4, 5));
  });
}
