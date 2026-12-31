/// A learner's first steps: the welcome's answer, the six small lessons of Stage 0 (on the Chapter Map, for who wants
/// them) as lists of one-thing pages, their bundled sounds, and when Home shows only one button (docs/first-steps.md).
library;

import 'app.dart';
import 'first_i18n.dart';
import 'lesson/marks.dart';
import 'native.dart';
import 'syllabus.dart';
import 'voice_pack.dart';

extension FirstApp on App {
  FirstCopy get first => FirstCopy(lang);
}

// ---------------------------------------------------------------- the welcome's answer
/// `note['bg']` = 1: this learner said "never studied" and Home still shows one button. Only the welcome sets it, so
/// nobody who already uses the app ever sees Home change.
class FirstSteps {
  static bool get _on => app.note['bg'] == 1;

  /// Home with one button: until Chapter 1 is finished, or the learner proves or asks for more
  static bool get small {
    if (!_on || app.bctMode) return false;
    if (app.lm.realm() >= 1 || app.lm.mem.length >= 40) return false;
    final p1 = SyllabusEngine.progressFor(app, 1);
    return p1.isEmpty || !p1.first.mastered;
  }

  /// the small Home has ended by itself (Chapter 1 done…): say so once
  static bool takeOpened() {
    if (!_on || app.bctMode || small) return false;
    full();
    return true;
  }

  static void full() {
    app.note.remove('bg');
    app.saveNote();
    app.changed();
  }

  /// the welcome is due: a first start with nothing on this phone
  static bool get due => app.lm.goal == null && !_truthy(app.store.get('xc_onb', 0)) && !app.hasAnyProgress();
  static bool _truthy(Object? v) => v != null && v != 0 && v != '0' && v != false && v != '';

  static void _answered() => app.store.set('xc_onb', 1);

  static void never() {
    app.note['bg'] = 1;
    app.saveNote();
    _answered();
    app.changed();
  }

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

/// a tone as a line the voice runs along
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
  for (var i = 0; i < FirstCopy.lessons; i++)
    for (final p in firstLesson(i))
      ...switch (p) {
        FShow(:final w) || FTone(:final w) || FPict(:final w) || FBuildHan(:final w) => [w.clip],
        FMouth(:final a, :final b) => [a.clip, b.clip],
      },
};
