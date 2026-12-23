// UI audit round 2, batch I (QA retest of UI round 2, Dec 2026; Josh: "Kerjakan sekarang"):
// UR2-1: each 景 picture shows the chapter's own place and the lesson's cast (你 from behind), not a fixed cast.
// UR2-2: dots follow the BoxFit.cover crop, and every thing to find sits in the band a 2 : 1 box still shows.
// UR2-3: a spot word with no picture shows no dot (make_lesson drops it; content/art/spots_no_art.tsv lists them).
// UR2-4: no thing to find sits on a person.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/lesson/places.dart';
import 'package:xueci/ui/lesson/common.dart' show LessonPic;

/// the unnamed roles a scene may draw (artlib/scenes.py UNNAMED); every other person drawn is a lesson cast id
const _unnamed = {'teacher', 'waiter', 'doctor', 'clerk', 'kid', 'elder', 'man', 'woman'};

/// half a thing's size as 0..1 of the 360 × 240 scene (artlib/scenes.py THING_R = 19)
const _rx = 19 / 360, _ry = 19 / 240;

List<List<String>> _tsv(String path) => [
      for (final l in File(path).readAsLinesSync())
        if (!l.startsWith('#') && l.trim().isNotEmpty) l.split('\t'),
    ];

/// {chapter: lines} of every lesson file, by its `## h1-01 …` heading
Map<String, List<String>> _chapters() {
  final out = <String, List<String>>{};
  String? ch;
  for (final f in Directory('../content/lesson').listSync().whereType<File>().where((f) => f.path.endsWith('.txt'))) {
    for (final raw in f.readAsLinesSync()) {
      if (raw.startsWith('## ')) {
        ch = raw.substring(3).trim().split(RegExp(r'\s')).first;
        out[ch] = [];
      } else if (ch != null) {
        out[ch]!.add(raw);
      }
    }
  }
  return out;
}

double _overlap(List<double> a, List<double> b) {
  final w = (a[2] < b[2] ? a[2] : b[2]) - (a[0] > b[0] ? a[0] : b[0]);
  final h = (a[3] < b[3] ? a[3] : b[3]) - (a[1] > b[1] ? a[1] : b[1]);
  return w > 0 && h > 0 ? w * h * 360 * 240 : 0;
}

void main() {
  final chapters = _chapters();
  final cast = _tsv('../content/art/scene_cast.tsv');
  final spots = _tsv('../content/art/scene_spots.tsv');

  test('every chapter has a scene, a place with a name in all languages, and 你 in it', () {
    expect(chapters.length, 96);
    expect(cast.map((r) => r[0]).toSet(), chapters.keys.toSet());
    for (final r in cast) {
      final names = artPlaceNames[r[1]];
      expect(names, isNotNull, reason: '${r[0]}: place "${r[1]}" has no name');
      for (final lang in ['id', 'en', 'th', 'vi', 'zh']) {
        expect(names![lang], isNotEmpty, reason: '${r[0]} ${r[1]} $lang');
      }
      expect(r[2].split(' '), contains('ni'), reason: '${r[0]}: 你 stands in the picture');
    }
    // Josh's screenshot: the return at the shoe shop is drawn in a shoe shop, with the clerk, not 刘晓露 in an office
    final h401 = cast.firstWhere((r) => r[0] == 'h4-01');
    expect(h401[1], 'shoe_shop');
  });

  test('the people drawn are the ones the 景 story puts there (UR2-1)', () {
    final wrong = <String>[];
    for (final r in cast) {
      final line = chapters[r[0]]!.firstWhere((l) => l.startsWith('cast:'), orElse: () => 'cast:');
      final want = line.substring(5).trim().split(RegExp(r'\s+')).where((k) => k.isNotEmpty && k != 'ni').toSet();
      // "aina: calls you; wangdan: not with you…" (a reason may hold a ";" itself)
      final off = {
        if (r.length > 3) for (final m in RegExp(r'(?:^|; )([a-z]+):').allMatches(r[3])) m.group(1)!,
      };
      // the 景 story's own people the cast: line leaves out (content-curriculum adds them to cast:)
      final extra = {
        if (r.length > 4) for (final m in RegExp(r'(?:^|; )([a-z]+):').allMatches(r[4])) m.group(1)!,
      };
      final drawn = r[2].split(' ').where((k) => k != 'ni' && !_unnamed.contains(k)).toSet();
      if (!want.containsAll(off)) wrong.add('${r[0]}: left out ${off.difference(want)} who is not in cast:');
      if (extra.any(want.contains)) wrong.add('${r[0]}: $extra are in cast: already');
      final there = want.difference(off).union(extra);
      if (drawn.length != there.length || !drawn.containsAll(there)) {
        wrong.add('${r[0]}: drawn $drawn, cast: there $there');
      }
    }
    expect(wrong, isEmpty);
  });

  test('every thing to find sits in the band a 2 : 1 box shows and on nobody (UR2-2, UR2-4)', () {
    final byCh = <String, List<List<String>>>{};
    for (final r in spots) {
      (byCh[r[0]] ??= []).add(r);
    }
    final out = <String>[], on = <String>[];
    byCh.forEach((ch, rows) {
      final people = [
        for (final r in rows)
          if (r[4] == 'person') (r[1], r[5].split(' ').map(double.parse).toList()),
      ];
      expect(people.length, greaterThanOrEqualTo(1), reason: '$ch draws its people with their boxes');
      for (final r in rows.where((r) => r[4] == 'thing')) {
        final x = double.parse(r[2]), y = double.parse(r[3]);
        if (x < .07 || x > .93 || y < .17 || y > .83) out.add('$ch ${r[1]} ($x, $y)');
        final tb = [x - _rx, y - _ry, x + _rx, y + _ry];
        for (final (k, pb) in people) {
          final inside = pb[0] <= x && x <= pb[2] && pb[1] <= y && y <= pb[3];
          if (inside || _overlap(tb, pb) > 38 * 38 / 6) on.add('$ch ${r[1]} on $k');
        }
      }
    });
    expect(out, isEmpty, reason: 'outside the band a 2 : 1 box shows');
    expect(on, isEmpty, reason: 'on a person');
  });

  test('a spot with no picture is listed, and every other spot is drawn where the lesson points (UR2-3)', () {
    String hex(String h) => h.runes.map((r) => r.toRadixString(16)).join('_');
    final drawn = {for (final r in spots.where((r) => r[4] == 'thing')) '${r[0]} ${r[1]}': (r[2], r[3])};
    final noArt = {for (final r in _tsv('../content/art/spots_no_art.tsv')) '${r[0]} ${r[1]}'};
    final moved = <String>[], unlisted = <String>[];
    chapters.forEach((ch, lines) {
      for (final l in lines) {
        final m = RegExp(r'^spot:\s*(\S+)\s*\|\s*([\d.]+)\s+([\d.]+)').firstMatch(l);
        if (m == null) continue;
        final key = '$ch ${m.group(1)}';
        // (a thing the place itself holds, such as a building, is drawn without a word picture: scenes.py STANDS)
        if (!drawn.containsKey(key) && !File('../content/art/words/${hex(m.group(1)!)}.svg').existsSync()) {
          if (!noArt.contains(key)) unlisted.add(key);
          continue;
        }
        final at = drawn[key];
        if (at == null || double.parse(at.$1) != double.parse(m.group(2)!) || double.parse(at.$2) != double.parse(m.group(3)!)) {
          moved.add('$key lesson (${m.group(2)}, ${m.group(3)}) scene $at');
        }
      }
    });
    expect(unlisted, isEmpty, reason: 'a spot word with no picture is in spots_no_art.tsv');
    expect(moved, isEmpty, reason: 'the scene draws each thing where the lesson spot points');
    expect(noArt, isNot(contains('h4-01 鞋')));
  });

  test('LessonPic keeps the box no wider than 2 : 1 and puts dots where the cover crop shows the thing (UR2-2)', () {
    expect(LessonPic.heightFor(320, 180), 180);
    expect(LessonPic.heightFor(680, 180), 340);
    expect(LessonPic.heightFor(320, 120), 160);
    // a 3 : 2 box shows the whole scene
    expect(LessonPic.scenePoint(.5, .5, 300, 200), const Offset(150, 100));
    expect(LessonPic.scenePoint(0, 0, 300, 200), Offset.zero);
    for (var w = 280.0; w <= 680; w += 20) {
      for (final given in [96.0, 110.0, 120.0, 130.0, 160.0, 180.0]) {
        final h = LessonPic.heightFor(w, given);
        // the band's corners stay in the box, 8 dp from its edges, wherever it is cropped
        for (final (x, y) in [(.07, .17), (.93, .17), (.07, .83), (.93, .83)]) {
          final p = LessonPic.scenePoint(x, y, w, h);
          expect(p.dx, inInclusiveRange(8, w - 8), reason: 'x $x in a $w × $h box');
          expect(p.dy, inInclusiveRange(8, h - 8), reason: 'y $y in a $w × $h box');
        }
      }
    }
  });
}
