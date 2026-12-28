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
}
