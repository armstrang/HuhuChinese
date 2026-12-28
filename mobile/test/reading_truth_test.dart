// The reader of pinyin (HanReader) held against every sentence whose pinyin was written by hand: the grammar book's
// examples, the shadowing talks and the word list's examples (28 Dec 2026). What it writes stands under the learner's own
// lines, the choices and the tiles. `SHOW=1` lists what differs, by character.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/lesson/reading.dart';
import 'package:xueci/ui/py_scope.dart';

import 'screens_test.dart' show bootApp;

/// the syllables of a line, small, one a character ('huàr' stays one for two)
List<String> syl(String py) => HanReader.syllables(py.replaceAll(RegExp("['’]"), ' ')).map((x) => x.toLowerCase()).toList();

const _bare = {'ā': 'a', 'á': 'a', 'ǎ': 'a', 'à': 'a', 'ē': 'e', 'é': 'e', 'ě': 'e', 'è': 'e', 'ī': 'i', 'í': 'i', 'ǐ': 'i', 'ì': 'i',
  'ō': 'o', 'ó': 'o', 'ǒ': 'o', 'ò': 'o', 'ū': 'u', 'ú': 'u', 'ǔ': 'u', 'ù': 'u', 'ǖ': 'ü', 'ǘ': 'ü', 'ǚ': 'ü', 'ǜ': 'ü'};
String bare(String s) => s.split('').map((c) => _bare[c] ?? c).join();

/// (one of the two is said lightly: a matter of taste, but not in the words where it is another word)
bool same(String h, String a, String b) => a == b || '谁喂'.contains(h) || h == '一' && (a == 'yi' || b == 'yi') || bare(a) == bare(b) && !'过地得着了不一'.contains(h) && (a == bare(a) || b == bare(b));

void main() {
  testWidgets('what the reader writes is what was written by hand', (t) async {
    await t.runAsync(() => bootApp({'xc_onb': '1'}, lang: 'id'));
    await t.runAsync(() => app.ensureGram());
    final truth = <(int, String, String)>[];
    for (var l = 1; l <= 6; l++) {
      for (final e in app.sayable(l)) {
        truth.add((l, e.zh, e.py));
      }
    }
    final n1 = truth.length;
    for (final ln in File('../content/vocab.json').readAsLinesSync()) {
      if (!ln.startsWith('{')) continue;
      final w = jsonDecode(ln.endsWith(',') ? ln.substring(0, ln.length - 1) : ln) as Map;
      final l = w['l'] as int;
      if (l > 6 || w['zp'] == null) continue;
      truth.add((l, w['z'] as String, (w['zp'] as String).replaceAll(RegExp('[{}]'), '')));
    }
    // (BCT: 7 = A, 8 = B)
    final bank = await t.runAsync(() => app.ensureBct());
    for (final (i, b) in ['a', 'b'].indexed) {
      for (final x in bank?.by[b] ?? const []) {
        if (x.z.trim().isNotEmpty && (x.zp ?? '').isNotEmpty) truth.add((7 + i, x.z.trim() as String, (x.zp as String).replaceAll(RegExp('[{}]'), '')));
      }
    }
    for (final x in bank?.words ?? const []) {
      if ((x.z ?? '').isNotEmpty && (x.zp ?? '').isNotEmpty) truth.add((9, x.z!, x.zp!.replaceAll(RegExp('[{}]'), '')));
    }
    debugPrint('grammar $n1, words ${truth.length - n1}');
    final off = <String, List<String>>{};
    final all = <int, int>{}, bad = <int, int>{};
    for (final (l, zh, py) in truth) {
      all[l] = (all[l] ?? 0) + 1;
      final a = syl(py), b = syl(pyOf(zh));
      final han = zh.replaceAll(RegExp(r'[^\u4E00-\u9FFF]'), '');
      String at(int i) => a.length == han.length ? han[i] : '?';
      if (a.length == b.length && [for (var i = 0; i < a.length; i++) same(at(i), a[i], b[i])].every((x) => x)) continue;
      bad[l] = (bad[l] ?? 0) + 1;
      if (a.length != b.length) {
        if (l < 4 || l > 6) (off['LEN $l'] ??= []).add('$zh | $py | ${pyOf(zh)}');
        (off['LEN'] ??= []).add('$l $zh | $py | ${pyOf(zh)}');
        continue;
      }
      for (var i = 0; i < a.length; i++) {
        if (!same(at(i), a[i], b[i])) (off['${at(i)} ${a[i]} not ${b[i]}'] ??= []).add('$l $zh');
      }
    }
    debugPrint('all $all\nbad $bad');
    // names keep their capital, and no hanzi is left in a line
    final small = <String>[];
    for (final (l, zh, py) in truth) {
      final got = pyOf(zh);
      if ((l <= 3 || l > 6) && RegExp(r'[\u4E00-\u9FFF]').hasMatch(got)) small.add('$zh: $got');
      for (final n in const ['Zhōngguó', 'Běijīng', 'Shànghǎi', 'Hànyǔ', 'Zhōngwén', 'Hànzì', 'Wáng', 'Lǐ', 'Zhāng', 'Yīngyǔ']) {
        if (RegExp('(?<![a-zA-Z])$n(?![a-zA-Zāáǎàēéěèīíǐìōóǒòūúǔù])').hasMatch(py) && !got.contains(n)) small.add('$n: $zh | $got');
      }
    }
    debugPrint('names ${small.length}\n${small.take(40).join('\n')}');
    if (Platform.environment['SHOW'] != null) {
      for (final e in off.entries.toList()..sort((a, b) => b.value.length - a.value.length)) {
        debugPrint('${e.value.length} ${e.key} : ${e.value.take(30).join('  ')}');
      }
    }
    // what is left is a matter of taste (好好 hǎohāo, 听不见 with 不 light or not) or a word this list cannot know; a new
    // sentence or rule that reads worse than this has a mistake in it (SHOW=1 lists them all)
    const most = {1: 1, 2: 0, 3: 2, 4: 4, 5: 31, 6: 23, 7: 0, 8: 2, 9: 6};
    expect({for (final l in most.keys) if ((bad[l] ?? 0) > most[l]!) l: bad[l]}, isEmpty, reason: '$off');
    expect(small, isEmpty);
  });
}
