// One right answer in the BCT quiz (content audit, 29 Dec 2026): the word files put a comma between the meanings of a word, and two words
// that share one of them (客户 and 顾客, both "pelanggan") are never offered against each other.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/bct_engine.dart';
import 'package:xueci/app/distinct.dart';
import 'package:xueci/data/bct.dart';

void main() {
  test('no two choices of a BCT question share a meaning', () {
    final rows = (json.decode(File('../content/bct/words.json').readAsStringSync()) as List).cast<Map<String, dynamic>>();
    Map<String, String> four(Object? m) => (m as Map).cast<String, String>();
    final bad = <String>[];
    for (final book in ['a', 'b']) {
      final pool = [
        for (final r in rows)
          if (r['b'] == book)
            BctW(r['h'] as String, r['p'] as String, r['s'] as String, four(r['t']), book, r['z'] as String?, r['zp'] as String?, four(r['x'])),
      ];
      final rnd = math.Random(29);
      for (final (i, w) in pool.indexed) {
        if (book == 'b' && i % 7 != 0) continue;
        for (final lang in ['id', 'en', 'th', 'vi']) {
          final q = BctEngine.buildQuestion(word: w, kind: BctQuizKind.sentence, pool: pool, lang: lang, rnd: rnd)!;
          final mine = Distinct.senses(BctEngine.meaningOf(w, lang));
          for (final o in q.words!) {
            if (o.h != w.h && Distinct.senses(BctEngine.meaningOf(o, lang)).any(mine.contains)) bad.add('$lang ${w.h} ${o.h}');
          }
        }
      }
    }
    expect(bad, isEmpty);
  });
}
