import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/chapter_quiz.dart';
import 'package:xueci/app/distinct.dart';
import 'package:xueci/app/grammar.dart';
import 'package:xueci/app/lesson.dart';
import 'package:xueci/app/orders.dart';
import 'package:xueci/app/syllabus.dart';
import 'package:xueci/ui/gram_kit.dart' show gramNameOver;
import 'package:xueci/ui/lesson.dart' show loadLesson;

import 'lesson_test.dart' show bootLesson;

/// The content audit of 29 Dec 2026: what a question may never do, over every HSK 1–6 chapter.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late App a;
  setUpAll(() async {
    a = app = await bootLesson();
    await a.setLang('id');
  });

  test('a sentence with a gap never shows its own answer, nor a second word that fits', () async {
    final bad = <String>[];
    for (var lv = 1; lv <= 6; lv++) {
      for (final c in SyllabusEngine.chaptersFor(a, lv)) {
        final l = (await loadLesson(a, c.id))!;
        for (var seed = 1; seed <= 4; seed++) {
          for (final s in LStage.values) {
            for (final q in ChapterQuiz.stage(a, l, s, seed: seed, canHear: true, canSee: true, pics: true).items) {
              if (q.kind != QKind.gap && q.kind != QKind.fill) continue;
              final w = q.w!.h;
              final left = q.kind == QKind.gap ? q.ask : q.claim.replaceFirst(w, '');
              if (left.contains(w)) bad.add('${c.id} $w stands in $left');
              // nor may the question above the line say it (QA M11: 票, 街, 最近)
              if (q.kind == QKind.fill && q.ask.contains(w)) bad.add('${c.id} $w stands in the question ${q.ask}');
              // 算 in 打算, 满 in 满意: half a word is no question about the word
              final line = q.kind == QKind.gap ? q.say : q.claim;
              final cut = LessonLex.of(a).cut(line);
              if (!cut.any((t) => t.$1 == w)) bad.add('${c.id} $w is a part of a longer word in $line');
              for (final o in q.opts) {
                if (o != w && Distinct.fitsToo(w, o)) bad.add('${c.id} $o fits as well as $w: ${q.ask} ${q.claim}');
              }
            }
          }
        }
      }
    }
    expect(bad, isEmpty);
  });

  test('a grammar point is practised only where its word is that word', () {
    GPoint p(String id) => a.gram!.byId[id]!;
    bool fits(String id, String z) => p(id).fits(z);
    expect(fits('3-011', '今天天气真好啊！'), isFalse);
    expect(fits('3-011', '法律面前人人平等。'), isTrue);
    expect(fits('2-075', '这附近有银行吗？'), isFalse);
    expect(fits('2-066', '我来这里主要是为了学习。'), isFalse);
    expect(fits('5-035', '他获得了男子跳高冠军。'), isFalse);
    expect(fits('6-002', '你的性格很好。'), isFalse);
    expect(fits('6-003', '这本书二十元。'), isFalse);
    expect(p('5-037').keySpanIn('你觉得我讲得怎么样？'), ('得', 5));
    // no blanked word is a slice of another one
    for (final x in a.gram!.pts) {
      for (final d in x.pool) {
        final sp = x.keySpanIn(d.z);
        if (sp == null) continue;
        expect(sp.$1 == '天天' && d.z.contains('今天天'), isFalse, reason: '${x.id} ${d.z}');
      }
    }
  });

  test('the choices of a grammar gap never hold a second word that says the same', () {
    final g = GPractice(a.lm, a.gram!);
    final bad = <String>[];
    for (final p in a.gram!.pts) {
      for (final d in g.sentences(p).take(6)) {
        final q = g.gap(p, d);
        if (q == null) continue;
        final right = q.opts[q.ans];
        bad.addAll([for (final o in q.opts) if (o != right && Distinct.alike(o, right)) '${p.id} ${q.gapText} $right / $o']);
      }
    }
    expect(bad, isEmpty);
  });

  test('the rest of a grammar gap shows its word only where the pattern says it twice', () {
    final g = GPractice(a.lm, a.gram!);
    final bad = <String>[], twice = <String>{};
    for (final p in a.gram!.pts.where((p) => p.l < 7)) {
      final n = p.own.where((e) => p.keyIn(e.zh) != null && p.keyIn(e.zh)!.allMatches(e.zh).length > 1).length;
      for (final d in g.sentences(p)) {
        final q = g.gap(p, d);
        if (q == null || !q.gapText.contains(q.opts[q.ans])) continue;
        n * 2 > p.own.length ? twice.add(p.id) : bad.add('${p.id} ${q.gapText}');
      }
    }
    expect(bad, isEmpty);
    expect(twice, containsAll(['3-063', '3-042', '5-016'])); // 又 A 又 B, 越 A 越 B, A 也好 B 也好
  });

  test('the name over a grammar gap never says the missing word', () {
    final g = GPractice(a.lm, a.gram!);
    final bad = <String>[];
    var hid = 0;
    for (final p in a.gram!.pts) {
      for (final d in g.sentences(p).take(6)) {
        final q = g.gap(p, d);
        if (q == null) continue;
        final right = q.opts[q.ans];
        for (final lang in ['id', 'en', 'th', 'vi']) {
          final n = gramNameOver(p, lang, right);
          if (n != p.title(lang)) hid++;
          if (n.contains(right) || n.trim().isEmpty) bad.add('${p.id} $lang «$n» $right');
        }
      }
    }
    expect(bad, isEmpty);
    expect(hid, greaterThan(100)); // most names end in their words
  });

  test('a sentence is cut where it can be cut', () {
    final lex = LessonLex.of(a);
    expect(lex.pieces('我是美国人，你呢？'), contains(contains('美国')));
    expect(lex.pieces('或者把焦虑的事一条一条写下来').any((p) => p.endsWith('一')), isFalse);
    for (final (z, p) in [('我住不了这里，也去不了那里', '不了'), ('下次来的时候我给你打电话', '次'), ('我想和你一起看书学习', '书')]) {
      expect(lex.pieces(z).any((x) => x.startsWith(p)), isFalse, reason: '$z ${lex.pieces(z)}');
    }
    // whole clauses together when there are more of them than pieces
    expect(lex.pieces('报告不是非今天写完不可。先区分一下哪些事真的急。你先睡觉，明天早上头脑清楚，一个小时就能写好。', most: 4),
        contains('报告不是非今天写完不可'));
    expect(lex.pieces('我们可以给你三千二，三个月以后再提高。').join(), '我们可以给你三千二三个月以后再提高');
  });

  test('a word that says the same in two places is right in both', () async {
    final l = (await loadLesson(a, 'h3-16'))!;
    QItem? q;
    ChapterQuiz? z;
    for (var seed = 1; seed <= 8 && q == null; seed++) {
      z = ChapterQuiz.stage(a, l, LStage.pola, seed: seed, canHear: true);
      q = z.items.where((x) => x.kind == QKind.drop).firstOrNull;
    }
    expect(q, isNotNull);
    expect(z!.isRight(q!, pick: q.ans), isTrue);
    expect(z.isRight(q, pick: 0), isTrue, reason: '看起来你最近身体特别好');
    expect(z.isRight(q, pick: q.pieces.length), isFalse);
  });

  test('sentence building takes every order that says the same, and no other', () {
    for (final (right, also) in [
      (['今天', '我', '不太舒服'], ['我', '今天', '不太舒服']),
      (['经理', '大概', '三点', '到'], ['大概', '经理', '三点', '到']),
      (['虽然', '我很忙，', '但是一定', '参加会议'], ['虽然', '我很忙，', '但是一定', '参加会议']),
      (['我', '几乎', '每天', '都喝', '咖啡'], ['我', '每天', '几乎', '都喝', '咖啡']),
      (['我', '去过', '北京', '两次'], ['我', '去过', '两次', '北京']),
      (['您的', '邮件', '我', '收到了'], ['我', '收到了', '您的', '邮件']),
      (['我马上', '给', '您', '发邮件'], ['我马上', '发邮件', '给', '您']),
      (['别', '着急，', '时间', '有的是'], ['别', '着急，', '有的是', '时间']),
      (['这件', '事', '谁', '都知道'], ['谁', '都知道', '这件', '事']),
    ]) {
      expect(Orders.ok(right, also), isTrue, reason: also.join());
    }
    for (final (right, not) in [
      (['我', '七点', '起床'], ['我', '起床', '七点']),
      (['我', '见过', '他', '一次'], ['我', '见过', '一次', '他']),
      (['他', '每天', '跑', '五公里'], ['他', '跑', '每天', '五公里']),
      (['我', '在家', '休息'], ['我', '休息', '在家']),
      (['因为', '下雨，', '我', '没出去'], ['我', '没出去', '因为', '下雨，']),
    ]) {
      expect(Orders.ok(right, not), isFalse, reason: not.join());
    }
    expect(Orders.inOrder(['到', '我', '家', '了'], '我到家了'), ['我', '到', '家', '了']);
  });

  test('two words that say the same never stand as choices of one gap', () {
    for (final (x, y) in const [
      ('算了', '得了'), ('都', '全'), ('又', '再次'), ('只', '才'), ('大概', '差不多'), ('好像', '大概'), ('马上', '就'),
      ('更', '还'), ('已经', '都'), ('不得不', '必须'), ('一再', '时刻'), ('既', '不仅'), ('对于', '作为'), ('向', '为'),
      ('来', '过来'), ('眼', '下'), ('顿', '次'), ('朵', '枝'), ('便', '立刻'),
    ]) {
      expect(Distinct.alike(x, y) && Distinct.alike(y, x), isTrue, reason: '$x $y');
    }
  });
}
