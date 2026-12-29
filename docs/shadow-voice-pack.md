# Shadowing voice pack: clip list (shadow-pack-v1 recorded 21 Dec 2026)

Josh (21 Dec, "Ya, itu juga"): the shadowing conversations get **their own voice pack**; the chapter dialogues and
their clips stay as they are (the chapter pack, voice-pack-v6 and its successors).

## What to make
- **960 clips**, one per line, both speakers (the learner shadows every line): HSK 1 240 · HSK 2 320 · HSK 3 400.
- Every clip is in **content/shadow/clips.tsv**: clip name, file, talk, line, speaker (a/b), gender, role, Kokoro speaker id, speed, the hanzi text (the reference text for the 1–100 score), hanzi count, estimated bytes.
- Names: `<talk>-<line>.webm`, e.g. `sh1-01-00.webm` (talk ids sh1-01…sh3-40, then the line as two digits from 00). The same name is `clip` in shadow.json, so the app finds a line's clip by its id.
- Format as the chapter pack: Opus mono 24 kbps WebM, read back by the zipformer like make_voice.py --gen (at most a fifth of syllables wrong).
- Size estimate: about 8.6 MB (HSK 1 1.6, HSK 2 2.7, HSK 3 4.2), from the v6 clip sizes.

## Voices
Unnamed people (friends, a mum, a shopkeeper), so no cast voice. Pools are make_voice.py ROLE_VOICES; the two speakers of a talk never share a voice (checked: 0 talks).

| Kokoro id | speed | gender | clips |
|---|---|---|---|
| 14 | 1.0 | f | 150 |
| 30 | 0.95 | f | 142 |
| 50 | 1.0 | f | 185 |
| 64 | 1.0 | m | 169 |
| 72 | 0.95 | m | 179 |
| 94 | 1.0 | m | 135 |

Note: children and teenagers (son, daughter, younger brother, student…) use these adult voices, as the chapter pack does; Kokoro has no child voice.

## Made (21 Dec 2026)
`python3 mobile/tool/make_shadow_voice.py --gen --tts <kokoro dir> --asr <zipformer dir> --out <dir>` then `--zip <dir>`
gives `shadow-pack-v1.zip` (index.json + clips/, 954 of 960 clips, 8.7 MB). Six clips that still failed the read-back
after five takes were left out (made in the 27 Dec pack below): sh1-34-01, sh2-20-02, sh3-03-07, sh3-04-05,
sh3-17-04, sh3-28-01. The zip and its SHA-256 are handed to Josh for the release; nobody has listened to the clips.

27 Dec 2026: made again at 16 kbps as `shadow-pack-v2.zip` (same voices, same names, all 960 clips), on the pre-release
`voice-packs`.

## Suggested delivery (engineer's call)
- A pack of its own: `shadow-pack-v1.zip`, release asset like voice-pack-v6; Play on-demand asset pack `:shadow_pack` (assets `shadow/`), the sideload APK carries it in assets, the same way as `voice_pack`.
  Done otherwise (Dec 2026, simpler): `mobile/tool/fetch_voice_pack.sh` unpacks shadow-pack-v1.zip next to the chapter clips in `voice/` (one index), so it rides in the same Play pack `:voice_pack` and the same APK assets; `VoicePack.playClip(line.clip)` plays it, the phone's voice says a line without a clip.
- A make step that reads shadow.json (talks → lines → `clip`, `zh`, speaker) and the voice/speed in clips.tsv, so generation needs no new mapping.
- Glossed phrases (没问题, 杯) carry a `gloss` field per line in shadow.json (4 languages); the clip text is the plain hanzi.

## Not part of this pack
- The 80 chapter dialogues (unchanged; their clips are fix-3.0's list).
- HSKK items (content/speak, from content/shadow/hskk-items.tsv): the app reads those with the phone voice, as today. (Since 28 Dec 2026 they have recordings: `make_speak_voice.py`.)
