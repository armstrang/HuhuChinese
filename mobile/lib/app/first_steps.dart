/// A learner's first steps: the welcome's answer, the six small lessons of Stage 0 as lists of one-thing pages, their
/// bundled sounds, and when Home shows only one button (docs/first-steps.md).
library;

import 'app.dart';
import 'first_i18n.dart';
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
    return !SyllabusEngine.progressFor(app, 1).first.mastered;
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
    SyllabusEngine.skipStage0(app);
    app.setLevel(lv);
    app.changed();
  }

  static void known() {
    _answered();
    app.changed();
  }

  /// the goal is asked once, after the first lesson
  static bool get goalDue => app.lm.goal == null && app.note['gq'] != 1;
  static void goalAsked() {
    app.note['gq'] = 1;
    app.saveNote();
  }
}

// ---------------------------------------------------------------- the sounds in the app itself
/// mobile/assets/first/*.webm (tool/make_first_voice.py): the first lesson speaks on every phone, also without a
/// Mandarin voice. False = nothing was heard.
Future<bool> firstSay(FWord w, {bool slow = false}) async {
  app.stopSpeaking();
  final ok = await Native.I.voicePlay('first-${w.clip}', speed: slow ? .7 : 1);
  if (ok) return true;
  return app.speakText(w.zh, pinyin: w.say ?? w.py, slow: slow, id: 'first_${w.clip}');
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

sealed class FPage {
  const FPage();
}

/// hear a line, guess its meaning from what Huhu does
class FGuess extends FPage {
  final FWord w;
  final FScene scene;
  final String q, note;

  /// the right one first (the page turns them round)
  final List<String> opts;
  const FGuess(this.w, this.scene, this.q, this.opts, this.note);
}

/// say it aloud, for nobody's marks
class FSay extends FPage {
  final FWord w;
  const FSay(this.w);
}

/// a tone as a line the finger follows
class FTrace extends FPage {
  final FWord w;
  final String note;
  const FTrace(this.w, this.note);
}

/// hear a syllable, pick its line
class FTone extends FPage {
  final FWord w;
  final List<int> tones;
  const FTone(this.w, this.tones);
}

/// two sounds side by side, with the mouth that makes them
class FMouth extends FPage {
  final FWord a, b;
  const FMouth(this.a, this.b);
}

/// hear one of two sounds
class FSound extends FPage {
  final FWord w, other;
  const FSound(this.w, this.other);
}

/// a drawing that turns into its character
class FPict extends FPage {
  final FWord w;
  final String note;
  const FPict(this.w, this.note);
}

/// a character, three drawings
class FRead extends FPage {
  final FWord w;
  final List<String> pics;
  const FRead(this.w, this.pics);
}

/// two characters that make a third
class FBuildHan extends FPage {
  final FWord w;
  final String a, b, q, note;
  final List<String> opts;
  const FBuildHan(this.w, this.a, this.b, this.q, this.opts, this.note);
}

/// word tiles to a sentence
class FOrder extends FPage {
  final FWord w;
  final List<(String zh, String mean)> tiles;
  final String note;
  const FOrder(this.w, this.tiles, this.note);
}

/// a talk with Huhu: his line, two answers (the right one first)
class FChat extends FPage {
  final List<(FWord huhu, FScene scene, FWord right, FWord wrong)> turns;
  const FChat(this.turns);
}

List<FPage> firstLesson(int i) {
  final c = app.first;
  final hao = FWord('nihao', '你好', 'nǐ hǎo', c.hello, say: 'ní hǎo');
  final xie = FWord('xiexie', '谢谢', 'xièxie', c.thanks);
  final bye = FWord('zaijian', '再见', 'zàijiàn', c.bye);
  final hehe = FWord('hecha', '请喝茶。', 'qǐng hē chá', c.tea);
  FWord t(String clip, String zh, String py, String m) => FWord(clip, zh, py, m, tone: int.parse(clip[clip.length - 1]));
  final ren = t('ren2', '人', 'rén', c.person), shan = t('shan1', '山', 'shān', c.mountain), mu = t('mu4', '木', 'mù', c.tree);
  final shui = t('shui3', '水', 'shuǐ', c.water), kou = t('kou3', '口', 'kǒu', c.mouth);
  final fine = FWord('wohenhao', '我很好', 'wǒ hěn hǎo', c.imFine, say: 'wǒ hén hǎo');
  final how = FWord('nihaoma', '你好吗？', 'nǐ hǎo ma?', c.howAre, say: 'ní hǎo ma');
  final stud = FWord('xuesheng', '我是学生', 'wǒ shì xuésheng', c.imStudent);
  final bu = FWord('bushi', '不是', 'bú shì', c.no);
  final qi = t('qi1', '七', 'qī', c.seven), chi = t('chi1', '吃', 'chī', c.eat);
  final xi = t('xi1', '西', 'xī', c.west), shi = t('shi1', '师', 'shī', c.master);
  final ji = t('ji1', '鸡', 'jī', c.chicken), zhi = t('zhi1', '知', 'zhī', c.know);
  final ma1 = t('ma1', '妈', 'mā', c.mother), ma2 = t('ma2', '麻', 'má', c.hemp);
  final ma3 = t('ma3', '马', 'mǎ', c.horse), ma4 = t('ma4', '骂', 'mà', c.scold);
  String up(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
  return switch (i) {
    0 => [
      FGuess(hao, FScene.wave, c.q1, [c.hello, c.thanks, c.bye], c.n1),
      FSay(hao),
      FGuess(xie, FScene.tea, c.q2, [c.thanks, c.hello, c.bye], c.n2),
      FSay(xie),
      FGuess(bye, FScene.leave, c.q3, [c.bye, c.hello, c.thanks], c.n3),
      FChat([(hao, FScene.wave, hao, bye), (hehe, FScene.tea, xie, bye), (bye, FScene.leave, bye, xie)]),
    ],
    1 => [
      FTrace(ma1, c.tone(1)),
      FTrace(ma4, c.tone(4)),
      FTone(ma4, const [1, 4]),
      FTone(t('ba1', '八', 'bā', c.eight), const [1, 4]),
      FTone(t('ba4', '爸', 'bà', c.dad), const [1, 4]),
      FTone(t('he1', '喝', 'hē', c.drink), const [1, 4]),
      FTone(t('si4', '四', 'sì', c.four), const [1, 4]),
    ],
    2 => [
      FTrace(ma2, c.tone(2)),
      FTrace(ma3, c.tone(3)),
      FTone(t('cha2', '茶', 'chá', c.teaW), const [2, 3]),
      FTone(shui, const [2, 3]),
      FTone(ma1, const [1, 2, 3, 4]),
      FTone(ma3, const [1, 2, 3, 4]),
      FTone(ma2, const [1, 2, 3, 4]),
      FGuess(hao, FScene.wave, c.qSandhi, [c.goesUp, c.staysLow, c.goesDown], c.nSandhi),
    ],
    3 => [
      FMouth(qi, chi),
      FSound(chi, qi),
      FSound(qi, chi),
      FMouth(xi, shi),
      FSound(shi, xi),
      FMouth(ji, zhi),
      FSound(ji, zhi),
    ],
    4 => [
      FPict(ren, c.pic('人')),
      FPict(shan, c.pic('山')),
      FPict(mu, c.pic('木')),
      FRead(shan, const ['山', '人', '木']),
      FPict(shui, c.pic('水')),
      FPict(kou, c.pic('口')),
      FRead(shui, const ['水', '木', '口']),
      FBuildHan(t('xiu1', '休', 'xiū', c.rest), '人', '木', c.qRest, [up(c.rest), up(c.drink), up(c.mother)], c.nRest),
      FBuildHan(t('lin2', '林', 'lín', c.forest), '木', '木', c.qForest, [up(c.forest), up(c.mouth), up(c.person)], c.nForest),
    ],
    _ => [
      FGuess(how, FScene.ask, c.qMa, [c.howAre, c.thanks, c.bye], c.nMa),
      FOrder(fine, [('我', c.wI), ('很', c.wVery), ('好', c.wGood)], c.nHen),
      FGuess(FWord('woshi', '我是虎虎', 'wǒ shì Hǔhu', c.imHuhu), FScene.tell, c.qShi, [c.imHuhu, c.howAre, c.imFine], c.nShi),
      FOrder(stud, [('我', c.wI), ('是', c.wAm), ('学生', c.wStudent)], c.nShi),
      FGuess(bu, FScene.no, c.qBu, [c.no, c.yes, c.hello], c.nBu),
      FChat([
        (hao, FScene.wave, hao, bye),
        (how, FScene.ask, fine, bu),
        (FWord('laoshi', '你是老师吗？', 'nǐ shì lǎoshī ma?', c.areTeacher), FScene.ask, bu, hao),
        (bye, FScene.leave, bye, how),
      ]),
    ],
  };
}

/// every sound a lesson uses (tests: each has its file)
Set<String> firstClips() {
  final out = <String>{};
  for (var i = 0; i < FirstCopy.lessons; i++) {
    for (final p in firstLesson(i)) {
      switch (p) {
        case FGuess(:final w) || FSay(:final w) || FTrace(:final w) || FTone(:final w) || FPict(:final w) || FRead(:final w):
          out.add(w.clip);
        case FBuildHan(:final w) || FOrder(:final w):
          out.add(w.clip);
        case FMouth(:final a, :final b):
          out.addAll([a.clip, b.clip]);
        case FSound(:final w, :final other):
          out.addAll([w.clip, other.clip]);
        case FChat(:final turns):
          for (final (h, _, r, x) in turns) {
            out.addAll([h.clip, r.clip, x.clip]);
          }
      }
    }
  }
  return out;
}
