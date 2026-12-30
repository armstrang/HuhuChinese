// 27 Dec 2026, what a first-day learner meets: pinyin without hanzi in it, questions of words that were shown, answers
// from tiles instead of a Chinese keyboard, names one can read, capitals where a sentence starts.
import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/chapter_quiz.dart';
import 'package:xueci/app/daily_talk.dart';
import 'package:xueci/app/lesson.dart';
import 'package:xueci/app/syllabus.dart' show SyllabusEngine;
import 'package:xueci/ui/lesson.dart' show loadLesson;

import 'lesson_test.dart' show bootLesson;
import 'screens_test.dart' show bootApp;

final _han = RegExp(r'[\u4E00-\u9FFF]');

Future<void> _real(WidgetTester t) async {
  await t.runAsync(() async {
    await bootLesson();
    LessonBook.reset();
    await loadLesson(app, 'h1-01');
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the readings: names, countries, 一 and 不, words with two readings', (t) async {
    await t.runAsync(() => bootApp({}));
    final lex = LessonLex.of(app);
    const want = {
      '我是印尼人，你呢？': 'Wǒ shì Yìnní rén, nǐ ne?',
      '她是艾娜。': 'Tā shì Ài Nà.',
      '我没有书。': 'Wǒ méiyǒu shū.',
      '我不去。我不吃。': 'Wǒ bú qù. Wǒ bù chī.',
      '你有空吗？': 'Nǐ yǒu kòng ma?',
      '十分钟': 'Shí fēnzhōng',
      '你们几个人？': 'Nǐmen jǐ gè rén?',
      '小刘不在。': 'Xiǎo Liú bú zài.',
      '十五号以前还。': 'Shí wǔ hào yǐqián huán.',
      '我家有两只猫，只剩一只。': 'Wǒ jiā yǒu liǎng zhī māo, zhǐ shèng yì zhī.',
      '请五天假。': 'Qǐng wǔ tiān jià.',
      '去山里种菜。': 'Qù shān lǐ zhòng cài.',
      '我记得了。': 'Wǒ jìde le.',
      '人多得不得了。': 'Rén duō de bùdéliǎo.',
    };
    // (28 Dec 2026: read wrong here while the recording had them right)
    const parts = {
      '星期一下午开会。': 'yī xiàwǔ',
      '第一道菜要先放。': 'yī dào',
      '一是设备不够。': 'Yī shì',
      '这块地是水泥地，很硬。': 'dì, hěn',
      '最大的困难是找地。': 'zhǎo dì',
      '根据剩下的水量来判断。': 'liàng',
      '与周围的环境融为一体。': 'wéi yìtǐ',
      '产品都是为年轻人设计的。': 'wèi niánqīng',
      '片子播出以后很受欢迎。': 'Piān',
      '血糖升高了。': 'xuè táng',
      '他们没完没了地吵。': 'liǎo de',
      '列车经过济南。': 'Jǐ',
      '有一场大型展览。': 'chǎng dà',
      '昨天下了一场大雨。': 'cháng dà',
      '在国外待久了。': 'dāi',
      '项目没收尾呢。': 'méi shōu',
      '包放在桌上无人看管。': 'kān',
    };
    parts.forEach((zh, py) => expect(lex.pinyinOf(zh).toLowerCase(), contains(py.toLowerCase()), reason: zh));
    want.forEach((zh, py) => expect(lex.pinyinOf(zh), py, reason: zh));
    expect(lex.pinyinOfPieces(['不', '去']), ['bú', 'qù']);
    expect(lex.pieces('她是艾娜，我们是同学。').any((p) => p == '娜'), isFalse);
  });

  testWidgets('no pinyin line of any chapter holds a hanzi', (t) async {
    await _real(t);
    var n = 0;
    for (var lv = 1; lv <= 6; lv++) {
      for (final ch in SyllabusEngine.chaptersFor(app, lv)) {
        final l = LessonBuilder.build(app, ch)!;
        for (final d in [...l.dialogue, ...l.shadowLines]) {
          n++;
          expect(d.py, isNot(matches(_han)), reason: '${ch.id} ${d.zh}');
          expect(LessonLex.of(app).pinyinOf(d.zh), isNot(matches(_han)), reason: '${ch.id} ${d.zh}');
        }
        if (lv <= 2) {
          for (final d in l.dialogue) {
            for (final name in castPinyin.keys) {
              expect(d.tr, isNot(contains(name)), reason: '${ch.id} ${d.tr}');
            }
          }
        }
      }
    }
    expect(n, greaterThan(1000));
  });

  testWidgets('HSK 1–2: the surprise is built from tiles; 识 asks only words that were shown', (t) async {
    await _real(t);
    var surprises = 0;
    for (var lv = 1; lv <= 2; lv++) {
      for (final ch in SyllabusEngine.chaptersFor(app, lv)) {
        final l = LessonBuilder.build(app, ch)!;
        for (final q in ChapterQuiz.stage(app, l, LStage.paham).items) {
          if (q.kind != QKind.surprise) continue;
          surprises++;
          expect(q.pieces, isNotEmpty, reason: ch.id);
        }
        if (l.newWords.length < 3) continue;
        for (final q in ChapterQuiz.stage(app, l, LStage.kata).items) {
          for (final w in [...q.ws, ?q.w]) {
            expect(l.newWords, contains(w), reason: '${ch.id} ${q.kind} ${w.h}');
          }
        }
      }
    }
    expect(surprises, greaterThan(10));
  });

  test('tiles: every order that says the same is right, a jumble is not', () {
    expect(tileOrders('她是艾娜，我们是同学。'), containsAll(['她是艾娜我们是同学', '我们是同学她是艾娜']));
    expect(tileOrders('她是艾娜，我们是同学。'), isNot(contains('我们是艾娜她是同学')));
    expect(tileOrders('我会打，下午我们一起去吧。'), contains('我会打我们下午一起去吧'));
    expect(tileOrders('我明天上课'), {'我明天上课', '明天我上课'});
    expect(tileOrders('我家有四个人：爸爸、妈妈、哥哥和我。'), contains('我家有四个人妈妈爸爸哥哥和我'));
    // parts tied to one another keep their order (QA, 29 Dec 2026: the directions the other way round were right)
    expect(tileOrders('好，往前走，再往左走，对吗？'), {'好往前走再往左走对吗'});
    expect(tileOrders('如果下雨，我们就不去。'), {'如果下雨我们就不去'});
    expect(tileOrders('这位是我的朋友艾娜，她也学汉语。'), hasLength(1));
    expect(tileOrders('前提是先把地铁、公交这些配套做好'), {'前提是先把地铁公交这些配套做好'});
    expect(tileOrders('我想坐出租车去'), {'我想坐出租车去'});
  });

  testWidgets('a slot inside a sentence is small, at its start a capital; China stays China', (t) async {
    await _real(t);
    final bank = await t.runAsync(() => app.ensureDailyTalk()) as DailyBank;
    final mid = RegExp(r'[^.?!"“:\s]\s+(Míngtiān|Jīntiān|Shàngwǔ|Xiàwǔ|Xīngqī)');
    for (final s in bank.all) {
      for (var v = 0; v < s.variants.length; v++) {
        final ses = DailySession(s, seed: v);
        for (final u in s.turns) {
          expect(ses.fillPy(u.py), isNot(matches(mid)), reason: s.id);
          final tr = ses.fillTr(u.trIn('id'));
          expect(tr, isNot(matches(RegExp('^[a-z]'))), reason: '${s.id} $tr');
        }
      }
    }
  });
}
