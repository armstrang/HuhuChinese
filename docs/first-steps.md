# A learner's first steps

What someone sees who has just installed the app (Josh, 26 Dec 2026: "pengalaman yang sangat mudah"). Nobody who already
uses the app sees the welcome or Stage 0 at the start.

1. **The start: language, new or not, Stage 0, Chapter 1** (Josh, 31 Dec 2026, his last word on it). The welcome
   (`lib/ui/welcome.dart`): Huhu says 你好, his four languages stand in the open under him (the phone's own is chosen), and he
   asks one question, "Pernah belajar Mandarin?".
   *Never* opens Stage 0 from its first lesson (`FirstLessonPage.start`, the same six as on the map). **No quiz, nothing to
   memorise**; "Lanjut" and "Lewati" work on every page from the first moment. The end of the last lesson, and a skip from
   anywhere, stand before one button, "Mulai Bab 1", with "Ke Beranda" under it; the cross at the top leads Home.
   *I have* offers the placement test (the only thing that opens a level), the old progress (Drive or a file), or starting at
   HSK 1. **Nobody picks a level by themselves** (Josh, 31 Dec 2026: a list of six levels let people jump to the high ones). Levels
   above one's own stay shut on the Chapter Map until a test opens them. Left before or in the middle, the test leads Home,
   and so does its result; there Huhu's tour runs once (also for who starts at HSK 1 from here).
   It comes when `FirstSteps.due`: no goal, no `xc_onb`, no progress on the phone. The answer is kept at once, so an app closed in
   the middle of Stage 0 opens on Home. For who starts from zero the tour stays in
   Settings, with the minutes a day.
2. **Home is the whole Home.** Don't bring back a small Home with one button.
3. **Stage 0 also stands on the Chapter Map** (the 0 in the row of levels): six small introductions, one after another
   (`lib/app/first_steps.dart` = the pages as data, `lib/ui/first_lesson.dart` = the screen): 1 greetings, 2 tones 1 and 4,
   3 tones 2 and 3, the neutral one and ní hǎo, 4 q/ch x/sh j/zh, 5 characters from pictures, 6 first sentences.
   Why it had left the start for a day: it could not be skipped, and its sounds were bad. Both must stay fixed.

## Rules for a page of Stage 0

- **No quiz** (Josh, 31 Dec 2026: "jangan ada quiz, cukup pengenalan aja"): one page, one thing to see and hear, one short line.
- "Continue" stands on every page from the first moment. Nothing waits for the voice: until 31 Dec the talk with Huhu went on
  only when a sound had ended, and a tap on a bubble took that end away, so the page stood still for good.
- No microphone, no permission, no score. Leaving asks nothing. Every way out of every page of the start leads Home, also with a
  voice that hangs or breaks and with two quick taps: `first_steps_test` walks all of them (`_gone` closes the page once).
- The pinyin is the written one (nǐ hǎo); as it is said (ní hǎo) only on the page that tells why.
- Text in `lib/app/first_i18n.dart`, four languages, one thought a line.

## The sounds

`mobile/assets/first/*.webm` come with the app itself (≈100 KB), so Huhu's 你好 and these pages speak from the first second, on Play
too. Made by
`mobile/tool/make_first_voice.py`: a phrase is spoken by Qwen3-TTS's Serena, asked to speak slowly (31 Dec 2026, `make_qwen_voice.py first`), and read back by two
recognisers; a single syllable is read by a person (`--cmn <audio-cmn clone>`: Chen Wang, ma2 Yue Tan,
CC BY-SA 4.0), at their own pace. Never a synthetic voice, a drawn pitch or a slowed clip there: the tone is the lesson, and
Josh heard it at once (30 Dec 2026: tone 4 sounded like "emmaa"). Played by `firstSay` → `VoicePack.kt`
(`first-<name>`).

## Marks

`note['sy']['s0']`: `n0`…`n5` = the six lessons (seen to the end). `s0s` = skipped, written by versions before 31 Dec 2026. The four lessons before 2.1 wrote `0`…`3`; they count for what they
taught, and are written too when the new lessons cover them, so an older version on another phone (Drive) reads the same
progress.

Pictures: `test/first_steps_test.dart` → `test/goldens/fs-*` (light, dark, 360×640, 160 % text, lying down, tablet).
