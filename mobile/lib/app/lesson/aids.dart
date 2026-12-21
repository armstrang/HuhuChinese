/// What a learner may see beside a line or a question in the chapter lesson's stages (plan v10.1, Josh 21 Dec 2026,
/// main chat 09:03 WITA): HSK 1 pinyin always, the meaning once the line was heard; HSK 2 pinyin on a free tap, the
/// meaning once heard; HSK 3 pinyin and meaning on a tap, and in a marked question or line that tap counts as help
/// (it is not passed); HSK 4–6 neither. BCT goes as HSK 1–2 for now.
library;

enum Aid {
  /// always shown
  always,

  /// shown once the line was played (or when there is no voice to play it)
  afterHeard,

  /// behind a tap, free
  tapFree,

  /// behind a tap; in a marked question or line the tap counts as help, so it is not passed
  tapHelp,

  /// not shown
  none,
}

Aid pinyinAid(int level, {bool bct = false}) => switch (level) {
  _ when bct => Aid.always,
  <= 1 => Aid.always,
  2 => Aid.tapFree,
  3 => Aid.tapHelp,
  _ => Aid.none,
};

Aid meaningAid(int level, {bool bct = false}) => switch (level) {
  _ when bct => Aid.afterHeard,
  <= 2 => Aid.afterHeard,
  3 => Aid.tapHelp,
  _ => Aid.none,
};

/// which line of the aids text tells the learner how their level goes: 0 HSK 1/BCT, 1 HSK 2, 2 HSK 3, 3 HSK 4–6
int aidBand(int level, {bool bct = false}) => bct || level <= 1 ? 0 : (level >= 4 ? 3 : level - 1);

/// the tap on [a] counts as help in a marked question
bool aidCosts(Aid a, {required bool marked}) => marked && a == Aid.tapHelp;
