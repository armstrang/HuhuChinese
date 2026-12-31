# Dialogue and simulation voices: where they come from

| what | source | licence | note |
|---|---|---|---|
| until 30 Dec 2026, in no clip of today: model Kokoro-82M v1.1-zh (weights `model.onnx`, fp32, sha256 `99db0bc8fd0c5033…`; voices `voices.bin`, sha256 `e64a5a581d8c2a35…`) | sherpa-onnx GitHub release `tts-models/kokoro-multi-lang-v1_1.tar.bz2` (k2-fsa/sherpa-onnx); original model by hexgrad | Apache License 2.0, read from the package's `LICENSE` (sha256 `cfc7749b96f63bd3…`) | Model card of Kokoro-82M-v1.1-zh re-checked 12 Dec 2026: licence apache-2.0; the Mandarin data was "freely and permissively granted" by LongMaoData; no other restriction stated |
| model Qwen3-TTS-12Hz 1.7B (CustomVoice, Base, VoiceDesign), run with the package `qwen-tts` 0.1.1 | Hugging Face `Qwen/Qwen3-TTS-12Hz-1.7B-*`; https://github.com/QwenLM/Qwen3-TTS | Apache License 2.0 | since 31 Dec 2026 the voice of everything that is made (`mobile/tool/make_qwen_voice.py`); the cast's own voices were designed with it from a description, copying nobody (`content/story/cast/`) |
| runtime sherpa-onnx (Python, for making the clips only) | PyPI `sherpa-onnx` 2.0.4 | Apache License 2.0 | not shipped in the clips |
| read-back check: sherpa-onnx-streaming-zipformer-multi-zh-hans-2023-12-12 | sherpa-onnx GitHub release `asr-models/…` | Apache License 2.0 | only used to check the clips, not shipped by this pack |
| the clips (all in `huhu-voices-v5.zip`: dialogues, Latihan bicara and the simulations) | listed by `mobile/tool/make_voice.py` from `content/speak/daily_talk.json`, `mobile/tool/make_shadow_voice.py` from `content/shadow/shadow.json` and `mobile/tool/make_mock_voice.py` from `content/mock/*.txt` | ours | the dialogue texts are ours; the app's licence screen lists the model (`mobile/assets/legal/licenses.txt`) |
| the speaking pages, the grammar book, the readings, the lessons' messages, 你's answers, the dictation and the words nobody has recorded (`k:` in `content/speak/words.tsv`) | `mobile/tool/make_speak_voice.py`, `mobile/tool/make_say_voice.py` (lists), spoken by Qwen3-TTS | ours | |
| words and syllables read by people (`h:`, `s:` and, put together from syllables, `p:` in `content/speak/words.tsv`) | Audio-CMN, https://github.com/hugolpz/audio-cmn (words Yue Tan, syllables Chen Wang; Nicolas Vion, Hugo Pierre Lopez, 2015), read from its README 28 Dec 2026 | **CC BY-SA 4.0** | credited in About → Licences and in the zip's CREDITS.txt; our cut and encoded copies stay under CC BY-SA 4.0 |
| the first lessons' phrases (`mobile/assets/first/<name>.webm`, inside the app) | spoken by Qwen3-TTS (Serena), `mobile/tool/make_qwen_voice.py first` | ours | |
| the first lessons' single syllables (`mobile/assets/first/<syllable><tone>.webm`, inside the app) | Audio-CMN as above, read by Chen Wang (ma2 and `mama.webm`: Yue Tan), cut and levelled by the same tool | **CC BY-SA 4.0** | credited in About → Licences; our cut copies stay under CC BY-SA 4.0 |

Voices (Josh, 11 Dec 2026): Kokoro speaker id @ speed — 王丹 76 @0.95, 刘晓露 8 @0.95, 苏海蜜 85 @1.0, 郑西莫 68 @0.9,
艾娜 23 @1.0. Who speaks which dialogue: `voices.tsv`.

Credits shown in the app (About → Licences, `mobile/assets/legal/licenses.txt`) and in `NOTICE` at the repo root: Kokoro-82M v1.1-zh by hexgrad
(Apache 2.0, Mandarin training data provided by LongMaoData) and sherpa-onnx (Apache 2.0). Every voice used (cast, 室友 and
role voices in `make_voice.py`) is a Mandarin speaker of the package (ids 3–102); ids 0–2, the English speakers, are never used.
