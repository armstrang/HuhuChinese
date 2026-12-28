/// The phone's Mandarin voices as people (Josh, 23 Dec 2026): women and men, numbered, instead of the engine's codes
/// ("ccc", "ssa"). Google's voices do not say whether they are a woman or a man, so the four of the mainland and the
/// three of Taiwan are known here (checked against the open list of readium/speech, json/cmn.json); other engines are
/// read from their names, and what cannot be told stays "other". A voice that is there both offline and online is one
/// person: the offline one is used.
library;

import 'native.dart' show TtsVoiceInfo;

enum VoiceSex { woman, man, other }

class TtsPerson {
  final TtsVoiceInfo voice;
  final VoiceSex sex;

  /// its number among its own kind (1, 2, …)
  final int no;
  const TtsPerson(this.voice, this.sex, this.no);
  String get key => voiceKey(voice.name);
  bool get taiwan => voice.locale.toUpperCase().contains('TW');
}

/// one person's voices share this: the name without how it is delivered
String voiceKey(String name) => name.toLowerCase().replaceAll(RegExp(r'[-_](local|network|language)$'), '');

/// Google's voices, in the order they are offered: cce, Man 1, is the app's own choice since 28 Dec 2026 (Josh: nicer to
/// listen to; SpeechEngine.kt ranks it first too)
const _known = <(String, VoiceSex)>[
  ('cce', VoiceSex.man),
  ('ccd', VoiceSex.man),
  ('ssa', VoiceSex.woman),
  ('ccc', VoiceSex.woman),
  ('ctc', VoiceSex.woman),
  ('ctd', VoiceSex.man),
  ('cte', VoiceSex.man),
];
final _codeRe = RegExp(r'^(?:cmn|zh)[-_][a-z]{2,4}[-_]x[-_]([a-z]+)$');
final _womanRe = RegExp(r'female|smtf|[-_]f\d');
final _manRe = RegExp(r'(?<!fe)male|smtm|[-_]m\d');

int _rank(String name) {
  final c = _codeRe.firstMatch(voiceKey(name))?.group(1);
  final i = _known.indexWhere((k) => k.$1 == c);
  return i < 0 ? _known.length : i;
}

VoiceSex voiceSex(String name) {
  final i = _rank(name);
  if (i < _known.length) return _known[i].$2;
  final n = name.toLowerCase();
  return _womanRe.hasMatch(n) ? VoiceSex.woman : (_manRe.hasMatch(n) ? VoiceSex.man : VoiceSex.other);
}

/// the voices as people: the known ones first, in the order above, then the rest as the phone gave them
List<TtsPerson> ttsPeople(List<TtsVoiceInfo> voices) {
  final best = <String, TtsVoiceInfo>{};
  for (final v in voices) {
    if (v.builtin) continue;
    final k = voiceKey(v.name), had = best[k];
    if (had == null || v.offline && !had.offline) best[k] = v;
  }
  final all = best.values.toList();
  final at = {for (final (i, v) in all.indexed) v.name: i};
  all.sort((a, b) {
    final r = _rank(a.name).compareTo(_rank(b.name));
    return r != 0 ? r : at[a.name]!.compareTo(at[b.name]!);
  });
  final n = <VoiceSex, int>{};
  return [
    for (final v in all)
      () {
        final s = voiceSex(v.name);
        return TtsPerson(v, s, n[s] = (n[s] ?? 0) + 1);
      }(),
  ];
}
