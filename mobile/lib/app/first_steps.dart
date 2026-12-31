/// A learner's first steps: the welcome's answer, the six small lessons of Stage 0 (on the Chapter Map, for who wants
/// them) as lists of one-thing pages, their bundled sounds, and the five tones a beginner hears once at the start (docs/first-steps.md).
library;

import 'app.dart';
import 'first_i18n.dart';
import 'lesson/marks.dart';
import 'native.dart';
import 'voice_pack.dart';

extension FirstApp on App {
  FirstCopy get first => FirstCopy(lang);
}

// ---------------------------------------------------------------- the welcome's answer
class FirstSteps {
  /// the welcome is due: a first start with nothing on this phone
  static bool get due => app.lm.goal == null && !_truthy(app.store.get('xc_onb', 0)) && !app.hasAnyProgress();
  static bool _truthy(Object? v) => v != null && v != 0 && v != '0' && v != false && v != '';

  static void _answered() => app.store.set('xc_onb', 1);

  /// the learner's own word for their level: it steers the map and the plan, no realm is given for it (only tests do)
  static void atLevel(int lv) {
    _answered();
    app.lm.setManual(lv);
    app.setLevel(lv);
    app.changed();
  }

  static void known() {
    _answered();
    app.changed();
  }

  /// nothing learned yet and no level told: Home and Laoshi show the way in and, beside it, the placement test
  static bool get fresh => app.isNewbie() && !app.bctMode && app.lm.baseLevel() == 1 && LessonMarks.passedStages(app, 'h1-01') == 0;
}

// ---------------------------------------------------------------- the sounds in the app itself
/// mobile/assets/first/*.webm (tool/make_first_voice.py): the first lesson speaks on every phone. False = nothing was heard.
Future<bool> firstSay(FWord w) async {
  app.stopSpeaking();
  return Native.I.voicePlay('first-${w.clip}');
}

void firstHush() {
  VoicePack.instance.stop();
  app.stopSpeaking();
}

// ---------------------------------------------------------------- the lessons
/// the welcome's first word
FWord firstHello() => FWord('nihao', '你好', 'nǐ hǎo', app.first.hello, say: 'ní hǎo');

/// a word or a line with its sound
class FWord {
  final String clip, zh, py, mean;

  /// how it is read when that differs from what is written (ní hǎo)
  final String? say;
  final int tone;
  const FWord(this.clip, this.zh, this.py, this.mean, {this.say, this.tone = 0});
}

/// what Huhu is doing on the page
enum FScene { wave, tea, leave, ask, tell, no, happy }

/// every page only shows and says something; none asks (Josh, 31 Dec 2026: "jangan ada quiz, cukup pengenalan")
sealed class FPage {
  const FPage();
}

/// Huhu says a line: hanzi, pinyin, meaning, and one line about it
class FShow extends FPage {
  final FWord w;
  final FScene scene;
  final String note;
  const FShow(this.w, this.scene, this.note);
}

/// a tone as a line the voice runs along (5 = the neutral one, after a tone 1)
class FTone extends FPage {
  final FWord w;
  final String note;
  const FTone(this.w, this.note);
}

/// two sounds side by side, with the mouth that makes them
class FMouth extends FPage {
  final FWord a, b;
  const FMouth(this.a, this.b);
}

/// a drawing that turns into its character
class FPict extends FPage {
  final FWord w;
  final String note;
  const FPict(this.w, this.note);
}

/// two characters that make a third
class FBuildHan extends FPage {
  final FWord w;
  final String a, b, note;
  const FBuildHan(this.w, this.a, this.b, this.note);
}

/// after the welcome, for who never studied (Josh, 31 Dec 2026: "cuma pengenalan ucapan aja, nada 1 2 3 4 netral, tanpa
/// quiz"): one syllable in every tone, then Home. What comes next is theirs to pick
List<FPage> firstTones() {
  final c = app.first;
  return [
    FTone(FWord('ma1', '妈', 'mā', c.mother, tone: 1), c.tone(1)),
    FTone(FWord('ma2', '麻', 'má', c.hemp, tone: 2), c.tone(2)),
    FTone(FWord('ma3', '马', 'mǎ', c.horse, tone: 3), c.tone(3)),
    FTone(FWord('ma4', '骂', 'mà', c.scold, tone: 4), c.tone(4)),
    _neutral(),
  ];
}

FPage _neutral() => FTone(FWord('mama', '妈妈', 'māma', app.first.mother, tone: 5), app.first.tone(5));

List<FPage> firstLesson(int i) {
  final c = app.first;
  FWord t(String clip, String zh, String py, String m) => FWord(clip, zh, py, m, tone: int.parse(clip[clip.length - 1]));
  return switch (i) {
    0 => [
      FShow(firstHello(), FScene.wave, c.n1),
      FShow(FWord('xiexie', '谢谢', 'xièxie', c.thanks), FScene.tea, c.n2),
      FShow(FWord('zaijian', '再见', 'zàijiàn', c.bye), FScene.leave, c.n3),
    ],
    1 => [
      FTone(t('ma1', '妈', 'mā', c.mother), c.tone(1)),
      FTone(t('ba1', '八', 'bā', c.eight), c.tone(1)),
      FTone(t('ma4', '骂', 'mà', c.scold), c.tone(4)),
      FTone(t('ba4', '爸', 'bà', c.dad), c.toneWhy),
    ],
    2 => [
      FTone(t('ma2', '麻', 'má', c.hemp), c.tone(2)),
      FTone(t('cha2', '茶', 'chá', c.teaW), c.tone(2)),
      FTone(t('ma3', '马', 'mǎ', c.horse), c.tone(3)),
      FTone(t('shui3', '水', 'shuǐ', c.water), c.tone(3)),
      _neutral(),
      FShow(firstHello(), FScene.wave, c.nSandhi),
    ],
    3 => [
      FMouth(t('qi1', '七', 'qī', c.seven), t('chi1', '吃', 'chī', c.eat)),
      FMouth(t('xi1', '西', 'xī', c.west), t('shi1', '师', 'shī', c.master)),
      FMouth(t('ji1', '鸡', 'jī', c.chicken), t('zhi1', '知', 'zhī', c.know)),
    ],
    4 => [
      FPict(t('ren2', '人', 'rén', c.person), c.pic('人')),
      FPict(t('shan1', '山', 'shān', c.mountain), c.pic('山')),
      FPict(t('mu4', '木', 'mù', c.tree), c.pic('木')),
      FPict(t('shui3', '水', 'shuǐ', c.water), c.pic('水')),
      FPict(t('kou3', '口', 'kǒu', c.mouth), c.pic('口')),
      FBuildHan(t('xiu1', '休', 'xiū', c.rest), '人', '木', c.nRest),
      FBuildHan(t('lin2', '林', 'lín', c.forest), '木', '木', c.nForest),
    ],
    _ => [
      FShow(FWord('nihaoma', '你好吗？', 'nǐ hǎo ma?', c.howAre), FScene.ask, c.nMa),
      FShow(FWord('wohenhao', '我很好', 'wǒ hěn hǎo', c.imFine), FScene.happy, c.nHen),
      FShow(FWord('woshi', '我是虎虎', 'wǒ shì Hǔhu', c.imHuhu), FScene.tell, c.nShi),
      FShow(FWord('xuesheng', '我是学生', 'wǒ shì xuésheng', c.imStudent), FScene.tell, c.nShiS),
      FShow(FWord('bushi', '不是', 'bú shì', c.no), FScene.no, c.nBu),
    ],
  };
}

/// every sound a lesson uses (tests: each has its file)
Set<String> firstClips() => {
  for (final p in firstTones()) (p as FTone).w.clip,
  for (var i = 0; i < FirstCopy.lessons; i++)
    for (final p in firstLesson(i))
      ...switch (p) {
        FShow(:final w) || FTone(:final w) || FPict(:final w) || FBuildHan(:final w) => [w.clip],
        FMouth(:final a, :final b) => [a.clip, b.clip],
      },
};
