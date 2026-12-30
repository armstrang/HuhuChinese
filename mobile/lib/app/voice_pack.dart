/// The recorded voices: everything the app says (Josh, 28 Dec 2026: the phone's own voice is not used any more). They
/// are part of the app itself (docs/bab-hidup.md, VoicePack.kt, mobile/tool/make_voice.py, mobile/tool/fetch_voice_pack.sh).
/// One clip per line of every HSK 1–6 chapter dialogue and of the BCT modules' dialogues:
/// `<talkId>-<turn>-<part>` (turn 0..3, 4 = the closing line; part 'zh' = the counterpart's line, 'ex' = the model
/// answer), and `…-<variant>` for a line with a {slot} (one clip per variant of the dialogue). A line spoken by
/// someone of 你's own gender (the unnamed flatmate 室友) has two clips, `…-m` and `…-f`; the one for [gender] plays.
/// A Latihan bicara line (content/shadow/shadow.json) has the clip named in its `clip` field: `<talkId>-<line>`, the
/// line as two digits (sh1-01-00), so a talk id and a line number find it too (the review queue's lines).
/// A line of a simulation's listening part (HSK 1–6, BCT A and B) has a clip named after its words, [paperClip].
/// A sentence outside the dialogues likewise, [lineClip] (HSKK, BCT, the grammar book, the readings, the lessons'
/// messages); a word after its pinyin and hanzi, [wordClip]; one syllable, [syllableClip]. [find] looks for the best one.
/// The example sentences of the word lists have none on purpose: the learner reads them, the microphone listens.
/// A sound that is not there has no speaker button ([find] is null). Clips are never pitch-shifted; slow = time-stretched.
library;

import 'dart:async';
import 'dart:convert';

import '../data/pinyin.dart' show numbered, tone;
import 'native.dart';

class VoicePack {
  VoicePack._();
  static final instance = VoicePack._();

  /// the clip names on the phone (null until the phone answered with an index)
  Set<String>? _clips;
  Future<void>? _asking;

  /// in tests: the clip names, as if the pack were on the phone (null = ask the phone)
  static Set<String>? debugClips;

  /// in tests, with neither of them: which clips a phone with every pack has, while the test's voice is on
  static bool Function(String name)? testHas;

  static bool get testReady => testHas != null && Native.I.ttsState == 'ready';

  bool _has(String name) => (debugClips ?? _clips)?.contains(name) ?? (testReady && testHas!(name));

  /// the words' recordings are on the phone: what is heard can be asked
  bool get ready => testHas != null ? testReady : (_clips ?? const {}).contains(syllableClip('hao3'));

  /// 你's gender, 'm' or 'f' (set at boot from the profile; '' = none chosen yet, the male clip then)
  static String Function() gender = () => '';

  /// the learner's speed for Mandarin (Settings › Mandarin voice), 1 = Normal (set at boot)
  static double Function() rate = () => 1;

  /// how fast a clip plays: the learner's speed, slower still when [slow]; never the pitch
  static double speed({bool slow = false}) => (rate() * (slow ? .75 : 1)).clamp(.6, 1.25).toDouble();

  /// Asks the phone which clips it has (cheap; once it answered with an index it is not asked again).
  Future<void> prepare() {
    if (_clips != null || debugClips != null) return Future.value();
    return _asking ??= _ask().whenComplete(() => _asking = null);
  }

  Future<void> _ask() async {
    final raw = await Native.I.voiceIndex();
    if (raw == null || raw.isEmpty) return;
    try {
      final j = json.decode(raw) as Map;
      _clips = {for (final c in (j['clips'] as List? ?? const [])) '$c'};
    } catch (_) {}
  }

  static final _shadowTalk = RegExp(r'^sh\d-\d\d$');

  /// the clip's name for this line, or null when there is none
  String? clipFor(String talkId, int turn, {String part = 'zh', int? variant}) {
    if (_shadowTalk.hasMatch(talkId)) {
      final n = shadowClip(talkId, turn);
      return part == 'zh' && _has(n) ? n : null;
    }
    final base = '$talkId-$turn-$part';
    final g = gender() == 'f' ? 'f' : 'm';
    for (final n in [if (variant != null) ...['$base-$variant-$g', '$base-$variant'], '$base-$g', base]) {
      if (_has(n)) return n;
    }
    return null;
  }

  /// the clip name of line [line] of the Latihan bicara talk [talkId] (as `clip` in content/shadow/shadow.json)
  static String shadowClip(String talkId, int line) => '$talkId-${line.toString().padLeft(2, '0')}';

  /// whether the clip [name] (as in the index) is on the phone
  bool hasClip(String name) => name.isNotEmpty && _has(name);

  /// plays the clip [name] (as in the index), at the learner's speed or [at]; false = not available
  Future<bool> playClip(String name, {bool slow = false, double? at}) async {
    if (name.isEmpty) return false;
    await prepare();
    if (!_has(name)) return false;
    // (a player that never answers holds no page, QA O8: the longest line takes under a minute)
    return Native.I.voicePlay(name, speed: at ?? speed(slow: slow)).timeout(const Duration(minutes: 2), onTimeout: () => false);
  }

  /// the clip of a simulation's line: `x-` and FNV-1a (32 bits) of who says it, the page's id and the words, as
  /// mobile/tool/make_mock_voice.py `clip_name`. 问, the question after a dialogue, leaves the page out: the same
  /// question is one clip everywhere. New words have a new name, so an old recording is never heard under them.
  static String paperClip(String page, String who, String zh) => 'x-${_fnv(who == '问' ? '问||$zh' : '$who|$page|$zh')}';

  /// the clip of a sentence of the speaking pages, as mobile/tool/make_speak_voice.py `clip_name`; [who] 'm' or 'f' = a
  /// client of Bicara BCT, empty = the narrator
  static String lineClip(String zh, {String who = ''}) => 'k-${_fnv('$who|$zh')}';

  /// a word read as [pinyin] (长 zhǎng and 长 cháng are two), as mobile/tool/make_say_voice.py `word_clip`
  static String wordClip(String h, String pinyin) => 'w-${_fnv('${pinyin.toLowerCase().replaceAll(_pySep, '')}|$h')}';
  static final _pySep = RegExp(r"[\s'’\-·]");

  /// one syllable: zhang3
  static String syllableClip(String numbered) => 's-$numbered';

  /// the pinyin of a word of the lists, for a caller that has only its hanzi (set at boot)
  static String? Function(String h) pinyinOf = (_) => null;

  /// where a line stands in the dialogues (dialogue, turn, variant), for a caller that has only its words (set at boot)
  static (String, int, int?)? Function(String zh) dialogueOf = (_) => null;

  /// the clip that says [text]: a sentence's own, else a word's, else one character's syllable; null when there is none
  String? find(String text, {String? pinyin, String who = ''}) {
    final t = text.trim();
    if (t.isEmpty) return null;
    final line = lineClip(t, who: who);
    if (hasClip(line)) return line;
    final d = dialogueOf(t);
    if (d != null) {
      final c = clipFor(d.$1, d.$2, variant: d.$3);
      if (c != null) return c;
    }
    // (a reading that was asked for and has no clip is not said in another one; 一 and 不 change with what follows them,
    // and a character read lightly, the 看 of 试试看, is said in full)
    final loose = pinyin == null || pinyin.isEmpty || _sandhi.hasMatch(t) || t.runes.length == 1 && tone(pinyin) == 5;
    for (final p in [pinyin, if (loose) pinyinOf(t)]) {
      if (p == null || p.isEmpty) continue;
      final w = wordClip(t, p);
      if (hasClip(w)) return w;
      if (t.runes.length == 1) {
        final s = syllableClip(numbered(p));
        if (hasClip(s)) return s;
      }
    }
    return null;
  }

  static final _sandhi = RegExp('[一不]');

  /// whether [text] can be heard; before the packs are known (or in a test without a voice) nothing is ruled out
  bool says(String text, String pinyin) => !ready || find(text, pinyin: pinyin) != null;

  static String _fnv(String s) {
    var h = 0x811c9dc5;
    for (final b in utf8.encode(s)) {
      h = ((h ^ b) * 0x01000193) & 0xffffffff;
    }
    return h.toRadixString(16).padLeft(8, '0');
  }

  /// the simulations' recordings are on the phone
  bool get hasPapers => (debugClips ?? _clips)?.any((c) => c.startsWith('x-')) ?? testReady;

  /// plays [clips] one after another, each followed by its silence; how many were played: fewer than all when one
  /// could not be played, or when [stopped] said so. Every clip answers for itself, so a late end never cuts the next
  Future<int> playAll(
    List<({String name, int gapMs})> clips, {
    required double speed,
    required bool Function() stopped,
    void Function(int i)? onClip,
  }) async {
    for (var i = 0; i < clips.length; i++) {
      if (stopped()) return i;
      onClip?.call(i);
      // (the limit is only for a player that never answers; the longest talk is under two minutes)
      if (!await Native.I.voicePlay(clips[i].name, speed: speed).timeout(const Duration(minutes: 4), onTimeout: () => false)) return i;
      if (stopped()) return i + 1;
      if (clips[i].gapMs > 0) await Future<void>.delayed(Duration(milliseconds: clips[i].gapMs));
    }
    return clips.length;
  }

  /// whether a clip exists for this dialogue line ([part] 'zh' = the line, 'ex' = the model answer; [variant] = the
  /// dialogue's variant for a line with a {slot})
  bool has(String talkId, int turn, {String part = 'zh', int? variant}) =>
      clipFor(talkId, turn, part: part, variant: variant) != null;

  /// plays the clip and completes once it has been heard (or stopped); false = not available
  Future<bool> play(String talkId, int turn, {String part = 'zh', int? variant, bool slow = false}) async {
    await prepare();
    final name = clipFor(talkId, turn, part: part, variant: variant);
    if (name == null) return false;
    return Native.I.voicePlay(name, speed: speed(slow: slow));
  }

  /// stops a clip that is playing
  Future<void> stop() => Native.I.voiceStop();
}

/// One spoken line of a chapter dialogue, for a speaker button ([Spk.voice]): plays its clip when the pack has it.
class VoiceLine {
  final String talkId;
  final int turn;
  final String part;
  final int? variant;

  /// a short answer said in front of the line (Percakapan harian): its own clip first
  final String lead;
  const VoiceLine(this.talkId, this.turn, {this.part = 'zh', this.variant, this.lead = ''});

  bool get available => VoicePack.instance.has(talkId, turn, part: part, variant: variant);

  Future<bool> play({bool slow = false}) async {
    if (lead.isNotEmpty) {
      final n = ++_n;
      await VoicePack.instance.playClip(VoicePack.lineClip(lead), slow: slow);
      if (n != _n) return true;
    }
    return VoicePack.instance.play(talkId, turn, part: part, variant: variant, slow: slow);
  }

  static int _n = 0;

  /// something else is said, or nothing more: a line does not follow its lead
  static void hush() => _n++;
}
