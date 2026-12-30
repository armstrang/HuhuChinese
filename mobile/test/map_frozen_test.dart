// The Chapter Map's word and grammar lists decide which chapters are finished. When they change, what was finished under the old
// ones must stay finished (QA DL1, 29 Dec 2026): so every change needs a frozen copy, a one-time step and a new `syv`.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/backup.dart';
import 'package:xueci/app/grammar.dart' show GPoint;
import 'package:xueci/app/syllabus.dart';
import 'package:xueci/app/syllabus_core.g.dart';
import 'package:xueci/app/syllabus_core_v5.g.dart';
import 'package:xueci/engine/learn.dart' show Ans;

import 'screens_test.dart' show bootApp;

const _show = bool.fromEnvironment('SHOW');

String _hash(List<Map<String, List<String>>> maps) {
  var h = 0x811c9dc5;
  for (final b in utf8.encode(json.encode(maps))) {
    h = ((h ^ b) * 0x01000193) & 0xffffffff;
  }
  return h.toRadixString(16);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the maps are the ones the last one-time step leads to', () {
    expect(_hash([syllabusDialogCoreV5, syllabusGrammarV5, syllabusBctCoreV5, syllabusBctGrammarV5]), '5c582ff4', reason: 'a frozen copy is never edited');
    expect(
      _hash([syllabusDialogCore, syllabusGrammar, syllabusBctCore, syllabusBctGrammar]),
      '3b9b38c0',
      reason: 'syllabus_core.g.dart changed: chapters finished before may open again. If the maps before the change were on any phone, '
          'freeze them (syllabus_core_vN.g.dart), add the step in SyllabusEngine._keepOldSeals with a new note key and `syv`, then set the new hash here',
    );
  });

  test('a chapter or module finished under the maps before the content audit stays finished, also from a backup', () async {
    Future<App> learner() async {
      SyllabusEngine.clearCache();
      await bootApp({});
      app.note['nav14'] = 1;
      await app.ensureBct();
      SyllabusEngine.progressFor(app, 1);
      return app;
    }

    final a = await learner();
    expect(a.note['sy6'], 1);
    // each chapter whose words or patterns changed, finished alone with just enough: 70 % of its old core words and its old patterns
    void begin(List<String> marks, List<GPoint> g) {
      a.lm.mem.clear();
      a.gprog.j.clear();
      a.bprog.j.clear();
      a.note['sy'] = {'m': marks};
      for (final p in g) {
        a.gprog.j[p.id] = [1, 1, a.lm.now(), 1, 1];
      }
    }

    Set<String> kept() => {...?((a.note['sy'] as Map)['dn'] as List?)?.cast<String>()};
    // whether [id] would open again without the step, and that the step keeps it
    final reopened = <String>[];
    void check(String id, bool Function() doneNow) {
      a.note['sy6'] = 1;
      SyllabusEngine.clearCache();
      if (!doneNow()) reopened.add(id);
      a.note.remove('sy6');
      SyllabusEngine.clearCache();
      SyllabusEngine.progressFor(a, 1);
      expect(a.note['sy6'], 1);
      expect(kept(), contains(id));
    }

    Restore? early;
    for (var lv = 1; lv <= 6; lv++) {
      a.lm.lvInfo = {'lv': lv, 'm': lv, 'src': 'test', 'at': a.lm.now()};
      final now = {for (final ch in SyllabusEngine.chaptersFor(a, lv)) ch.id: ch};
      for (final ch in SyllabusEngine.chaptersBefore(a, lv, 5)) {
        final to = now[ch.id]!;
        expect({for (final g in ch.grammar) g.id}, syllabusGrammarV5[ch.dailyId]!.toSet(), reason: '${ch.id}: the frozen patterns are read from the whole book');
        String sig(SyllabusChapter c) => '${[for (final w in c.words.take(c.core)) w.id]..sort()} ${[for (final g in c.grammar) g.id]..sort()}';
        if (sig(ch) == sig(to)) continue;
        begin([ch.id, if (ch.talk2 != null) SyllabusEngine.talk2Mark(ch.id)], ch.grammar);
        final stay = {for (final w in to.pillarWords) w.id};
        final pw = [...ch.pillarWords]..sort((x, y) => (stay.contains(x.id) ? 1 : 0) - (stay.contains(y.id) ? 1 : 0));
        for (final w in pw.take((pw.length * .7).ceil())) {
          a.lm.answer(w, Ans('m', true, ms: 1500));
          a.lm.mem[w.id]!.w[1] = 12;
        }
        if (early == null) {
          a.note.remove('sy6');
          a.saveNote();
          early = await readBackupBytes(a, makeBackupBytes(a, includeLogs: true));
        }
        check(ch.id, () => SyllabusEngine.progressFor(a, lv).firstWhere((p) => p.ch.id == ch.id).state == ChapterState.done);
      }
    }
    for (final b in ['a', 'b']) {
      final now = {for (final m in SyllabusEngine.bctModulesFor(a, b)) m.id: m};
      for (final m in SyllabusEngine.bctModulesBefore(a, b, 5)) {
        String sig(BctModule c) => '${[for (final w in c.core) w.h]..sort()} ${[for (final g in c.grammar) g.id]..sort()}';
        if (sig(m) == sig(now[m.id]!)) continue;
        begin([m.id], m.grammar);
        final stay = {for (final w in now[m.id]!.core) w.h};
        final core = [...m.core]..sort((x, y) => (stay.contains(x.h) ? 1 : 0) - (stay.contains(y.h) ? 1 : 0));
        for (final w in core.take((core.length * .7).ceil())) {
          a.bprog.j[w.h] = [5, 30, a.lm.now(), 3, 3];
        }
        check(m.id, () => SyllabusEngine.bctProgressFor(a, b).firstWhere((p) => p.mod.id == m.id).state == ChapterState.done);
      }
    }
    // ignore: avoid_print
    if (_show) print('would open again without the step: $reopened');
    expect(reopened, isNotEmpty, reason: 'nothing changed: then this step is not needed');

    // a backup made before the step says so (syv 5), and the phone that reads it runs the step on its marks
    expect(early!.syV4, isTrue);
    expect(early.syV5, isFalse);
    final id = (early.sy!['m'] as List).firstWhere((x) => !'$x'.startsWith('t2:')) as String;
    final b = await learner();
    expect(await applyRestore(b, early, mode: RestoreMode.replace, saveUndo: false), isTrue);
    expect((b.note['sy'] as Map)['dn'], contains(id));
    final late = (await readBackupBytes(b, makeBackupBytes(b, includeLogs: true)))!;
    expect(late.syV5, isTrue);
  });
}
