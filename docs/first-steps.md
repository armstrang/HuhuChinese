# A learner's first steps

What someone sees who has just installed the app (Josh, 26 Dec 2026: "pengalaman yang sangat mudah"). Nobody who already
uses the app sees the welcome or the small Home.

1. **Welcome** (`lib/ui/welcome.dart`): Huhu says 你好 and asks one question, "Pernah belajar Mandarin?".
   Its four languages stand in the open under him (the phone's own is chosen).
   *Never* goes straight into lesson 1. *I have* offers a level in plain words (HSK 1–6: it steers the map and the plan,
   `LM.setManual`, and gives no realm: only tests do), the placement test, or the old progress (Drive or a file).
   It comes when `FirstSteps.due`: no goal, no `xc_onb`, no progress on the phone. The tour stays in Settings › Help.
2. **Six small lessons** (Stage 0, `lib/app/first_steps.dart` = the pages as data, `lib/ui/first_lesson.dart` = the
   screen): 1 greetings, 2 tones 1 and 4, 3 tones 2 and 3 and ní hǎo, 4 q/ch x/sh j/zh, 5 characters from pictures,
   6 first sentences.
   **Nobody is kept in them** (Josh, 30 Dec 2026): "Lewati" stands in every lesson's head and under the button of the
   small Home until Stage 0 is done (`skipFirstLessons`: one question, the goal if it is due, then Chapter 1). The
   lessons stay on the Chapter Map.
3. **The goal** (`lib/ui/first_goal.dart`): minutes a day and a reminder, asked once after the first finished lesson
   (`note['gq']`), can be skipped.
4. **The small Home** (`lib/ui/home_first.dart`, `FirstSteps.small`): Huhu, the step, one button, "Lainnya" with
   everything else. `note['bg']` = 1 is set only by *Never*. It ends after Chapter 1, with a realm, with 40 words met, or
   from "Lainnya".

## Rules for a lesson page

- One page, one thing. The sound first, then a guess from what is seen, then one short line that tells why.
- A wrong guess costs nothing: it shakes, the sound plays again, another try. No score, no count of mistakes.
- No microphone and no permission in these lessons. "Say it out loud" is only between the learner and Huhu.
- No rule without something to hear or see. The tone rules of 一 and stroke order come later, in HSK 1 and the writing sheet.
- Text in `lib/app/first_i18n.dart`, four languages, one thought a line.

## The sounds

`mobile/assets/first/*.webm` come with the app itself (≈110 KB), so the first lesson speaks from the first second, on Play
too. Made by
`mobile/tool/make_first_voice.py`: a phrase is spoken by Qwen3-TTS's Serena, asked to speak slowly (31 Dec 2026, `make_qwen_voice.py first`), and read back by two
recognisers; a single syllable is read by a person (`--cmn <audio-cmn clone>`: Chen Wang, ma2 Yue Tan,
CC BY-SA 4.0), at their own pace. Never a synthetic voice, a drawn pitch or a slowed clip there: the tone is the lesson, and
Josh heard it at once (30 Dec 2026: tone 4 sounded like "emmaa"). Played by `firstSay` → `VoicePack.kt`
(`first-<name>`).

## Marks

`note['sy']['s0']`: `n0`…`n5` = the six lessons. The four lessons before 2.1 wrote `0`…`3`; they count for what they
taught, and are written too when the new lessons cover them, so an older version on another phone (Drive) reads the same
progress.

Pictures: `test/first_steps_test.dart` → `test/goldens/fs-*` (light, dark, 360×640, 160 % text, lying down, tablet).
