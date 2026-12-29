/// Every question of every lesson (HSK 1–6 chapters, BCT modules, revisits), in four languages, with and without the
/// voices: the right answer is accepted, no choice stands twice or empty, and a question missed comes back whole from
/// the review queue. SEEDS=3 looks at more of the questions a lesson can ask.
library;

import 'dart:io';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/chapter_quiz.dart';
import 'package:xueci/app/lesson.dart';
import 'package:xueci/app/lesson/reading.dart' show tileOrders;
import 'package:xueci/app/syllabus.dart';
import 'package:xueci/ui/lesson.dart' show loadLesson;
import 'lesson_test.dart' show bootLesson;

void main() {
  final seeds = int.tryParse(Platform.environment['SEEDS'] ?? '') ?? 1;
  TestWidgetsFlutterBinding.ensureInitialized();
  test('a perfect answer passes every question of every lesson', () async {
    final a = app = await bootLesson();
    final bad = <String>{};
    final n = <String, int>{};
    void check(ChapterQuiz z, Lesson l, String at) {
      for (final (i, q) in z.items.indexed) {
        for (final x in [q, ...q.parts]) {
          n[x.kind.name] = (n[x.kind.name] ?? 0) + 1;
          if (x.opts.isNotEmpty) {
            if (x.ans < 0 || x.ans >= x.opts.length) bad.add('$at ${x.kind.name} ans ${x.ans}/${x.opts}');
            if (x.opts.toSet().length != x.opts.length) bad.add('$at ${x.kind.name} twice ${x.opts}');
            if (x.opts.any((o) => o.trim().isEmpty)) bad.add('$at ${x.kind.name} empty ${x.opts}');
          }
          if (x.pieces.isNotEmpty && x.pieces.length == 1 && x.kind != QKind.scene) bad.add('$at ${x.kind.name} one piece ${x.pieces}');
        }
        if (q.kind == QKind.shadow) continue;
        final texts = <String>[];
        switch (q.kind) {
          case QKind.match || QKind.speed:
            texts.add('1' * (q.kind == QKind.match ? q.ws.length : q.parts.length));
          case QKind.scene:
            texts.add('1' * q.pieces.length);
          case QKind.dict:
            texts.add([for (final s in q.dk!.syl) s].join(' '));
          case QKind.make:
            texts.addAll(q.pieces.isNotEmpty ? [q.whole] : q.ok);
          case QKind.reply || QKind.surprise:
            texts.add(q.pieces.isNotEmpty ? q.whole : q.task!.model.zh);
          case QKind.picBuild:
            texts.addAll(q.ok);
          default:
            if (q.pieces.isNotEmpty) texts.add(q.whole);
        }
        if (texts.isEmpty) texts.add('');
        for (final s in texts) {
          if (!z.isRight(q, pick: q.ans, text: s)) bad.add('$at #$i ${q.kind.name} refuses «$s» (${q.ask})');
        }
        // and saved whole for the review queue
        final back = QItem.fromJson(a, l, json.decode(json.encode(q.toJson(l))));
        if (back == null) {
          bad.add('$at ${q.kind.name} not kept for review');
        } else if (!z.isRight(back, pick: back.ans, text: texts.first)) {
          bad.add('$at ${q.kind.name} comes back broken');
        }
      }
    }

    for (final lang in ['id', 'en', 'th', 'vi']) {
      await a.setLang(lang);
      final ids = [
        for (var lv = 1; lv <= 6; lv++) for (final c in SyllabusEngine.chaptersFor(a, lv)) c.id,
        for (final b in ['a', 'b']) for (final m in SyllabusEngine.bctModulesFor(a, b)) m.id,
      ];
      for (final id in ids) {
        final l = await loadLesson(a, id);
        if (l == null) { bad.add('$id null'); continue; }
        for (var seed = 1; seed <= seeds; seed++) {
          for (final hear in [true, false]) {
            for (final s in LStage.values) {
              final z = ChapterQuiz.stage(a, l, s, seed: seed, canHear: hear, canSee: hear, pics: hear);
              check(z, l, '$lang $id ${s.name}');
            }
          }
        }
        if (!id.startsWith('b')) {
          final r = await loadLesson(a, id, revisit: true);
          for (var seed = 1; seed <= seeds; seed++) {
            final z = ChapterQuiz.build(a, r!, seed: seed);
            check(z, r, '$lang $id revisit');
          }
        }
      }
    }
    expect(n.length, greaterThan(12), reason: '$n');
    expect(bad, isEmpty, reason: '${bad.length}\n${bad.take(40).join('\n')}');
  }, timeout: const Timeout(Duration(minutes: 12)));

  // QA, 29 Dec 2026: 好，再往左走，往前走 was right for 好，往前走，再往左走
  test('the pieces of a sentence with parts tied to one another are right in one order only', () async {
    final a = app = await bootLesson();
    final tied = RegExp('先|再|然后|因为|所以|虽然|但|如果|就|也|还|才|吗|？|好，');
    final marks = RegExp(r'[，。？！：；\s]+');
    final bad = <String>{};
    final swaps = <String>{};
    var seen = 0;
    final ids = [
      for (var lv = 1; lv <= 6; lv++) for (final c in SyllabusEngine.chaptersFor(a, lv)) c.id,
      for (final b in ['a', 'b']) for (final m in SyllabusEngine.bctModulesFor(a, b)) m.id,
    ];
    for (final id in ids) {
      for (final rv in [false, if (!id.startsWith('b')) true]) {
        final l = (await loadLesson(a, id, revisit: rv))!;
        for (var seed = 1; seed <= seeds + 1; seed++) {
          for (final z in rv ? [ChapterQuiz.build(a, l, seed: seed)] : [for (final s in LStage.values) ChapterQuiz.stage(a, l, s, seed: seed)]) {
            for (final q in z.items) {
              if (q.pieces.isEmpty || !const {QKind.order, QKind.pattern, QKind.make, QKind.reply, QKind.surprise}.contains(q.kind)) continue;
              final zh = q.task != null ? q.task!.model.zh : (q.claim.isNotEmpty ? q.claim : (q.ok.isNotEmpty ? q.ok.first : q.whole));
              final ps = zh.split(marks).where((p) => p.isNotEmpty).toList();
              if (ps.length < 2) continue;
              seen++;
              for (var i = 0; i + 1 < ps.length; i++) {
                final other = [...ps.take(i), ps[i + 1], ps[i], ...ps.skip(i + 2)].join();
                if (other == ps.join() || !z.isRight(q, text: other)) continue;
                swaps.add(zh);
                if (tied.hasMatch(zh)) bad.add('$id ${q.kind.name} $zh takes $other');
              }
            }
          }
        }
      }
    }
    expect(seen, greaterThan(200));
    expect(bad, isEmpty, reason: '${bad.length}\n${bad.take(20).join('\n')}');
    // two statements that stand alone may still change places
    expect(tileOrders('她是艾娜，我们是同学。'), contains('我们是同学她是艾娜'));
    expect(swaps.length, lessThan(12), reason: swaps.join('\n'));
  }, timeout: const Timeout(Duration(minutes: 6)));
}
