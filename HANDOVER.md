# Handover: Huhu Chinese

Entry point for an agent picking up this repo with no earlier context. Updated 28 Dec 2026 against `main` at `2fb5da6f` (PR #30–#47, then direct pushes).
**Where it stands:** the code of 2.1.0 is done and audited, nothing is half finished. What is missing is a try on a real phone (section 7): an alpha from `main` needs Josh's yes, he has been asked.
For full architecture and design invariants, read [`CLAUDE.md`](CLAUDE.md). Where `HANDOVER.md` and `CLAUDE.md`
disagree, check the code.

- App: **Huhu Chinese**, Flutter (Dart) Android app for HSK 1–6 Mandarin (plus BCT business Chinese and HSKK speaking).
  Package `com.armstrang.xueci` (never changes). Free, no ads, no account, no server.
- Owner: Josh (GitHub `armstrang`). He writes in **Indonesian**: reply to him in Indonesian. Code, commits,
  `CHANGELOG.md` and this file are in English.
- Josh works **from a phone** (no computer). Every step handed to him must be doable on a phone (GitHub web/app, Play
  Console web, Google Cloud Console web).

## 1. Current state

| | |
|---|---|
| Version | `mobile/pubspec.yaml` **`2.1.0+2000`** (unreleased; contains six-stage lessons, Content 3.0, the flat design, recorded voices for everything that is heard: `huhu-voices-v5.zip`) |
| Latest release | **v2.0.9** (18 Dec 2026; v2.0.8 on 17 Dec) |
| Progress schema | `xc_schema` = **4** (`mobile/lib/data/store.dart`, migration step `word_moves.dart`) |
| Latest CI on `main` | `Flutter` run **226** (28 Dec, `2fb5da6f`, checks only): assets, analyze (0 issues), all test shards, goldens, Android compile and the Kotlin tests **success**, ~15 min |
| Newest build | `v1.0-alpha-77` (27 Dec, `85b70c84`). Everything of 28 Dec below has **never been on a phone** |
| Fast PR CI | `PR check` (`.github/workflows/pr-check.yml`, ~55s): `flutter analyze --no-fatal-infos` + `tool/test_android_logic.sh` |
| Drive sync | Works in the GitHub APK and in the Play version (confirmed 22 Dec 2026) |

Recent milestones already merged on `main`:
- **PR #30–#34:** Resolved 49+ audit findings across v2.1.0, Android epoch fix (`2026-01-01` vs `1970-01-01`),
  accessibility/48 dp polish, idempotent migrations, FSRS edge tests, and Kotlin JUnit 4 CI integration.
- **PR #35–#36:** Added `pr-check.yml` (~55s fast PR check), expanded Kotlin JUnit 4 suites to 8, split `run_view.dart`,
  `paper.dart`, and `stage_flow.dart` via lossless `part`/`part of`, and archived stale handover notes.
- **PR #38–#40:** Resolved 19 + 61 deep per-file Dart & Android audit findings (including dedicated `ktunit` CI step and
  `--paginate` alpha tag lookup).
- **PR #41:** Parallelized `flutter.yml` Flutter tests into 7 shards (`story-a/b/c`, `core-0..3`), cutting CI from ~40 min
  to ~14–15 min with zero coverage loss and untouched signing/release steps.
- **PR #42:** Fixed landscape `TabBar2` overlap across all 6 scrollable tab screens (`exam`, `hskk`, `stats`, `laoshi`,
  `soul`, `list`) with compact 52 dp landscape bar + clipped viewport (`landscape_tabs_test.dart`), polished `Semantics`
  a11y, aligned `h3-04` 4-language narrative with its courier-at-door art, eliminated cast-name/`pat:` false warnings in
  `check_content.py`, and cleaned approved `PENDING-JOSH` markers (categories 1–4).
- **PR #43:** Losslessly split the 3 largest Dart files: `learn.dart` (+ `learn_realms.dart`, `learn_plan.dart`),
  `app.dart` (+ `app_speech.dart`, `app_platform.dart`), and `hskk.dart` (+ `hskk_run.dart`, `hskk_widgets.dart`).
- **PR #44:** Added `e2e_simulation_test.dart` (multi-screen E2E journey, 4-language 360×640 1.6× sweep, `HUHU2`
  backup/Smart Merge idempotency, `VoicePack` & cold-start `TalkNlu` edge cases) and fixed `forecast()['week']` key.
- **PR #45–#46:** Completed full editorial review of HSK 1–6 lessons (`content/lesson/1..6.txt`) and HSK 4–6 graded
  stories (`content/story/h4..h6.txt`), fixed 4-language POV/gender/pinyin issues, aligned `cast:` lines with
  `content/art/scene_cast.tsv`, and closed all remaining `PENDING-JOSH` markers (0 remain).
- **PR #47:** Added `?` recurring-character guide button (`CastGuideBtn`, 48×48 dp) in `syllabus_screen.dart` (HSK
  Stage 0 & HSK 1–6; hidden in BCT) opening a clean scrollable bottom sheet (`cast_sheet.dart`) for all 8 recurring
  characters without filter tabs, 4-language i18n keys, `cast_guide_test.dart`, and refreshed `goldens-ref`.
- **28 Dec 2026 (no PR, up to `2fb5da6f`):** voices and pictures come with the app and the phone's own voice is gone (section 5); motion
  between and inside pages; the word list and word-kind colours; pinyin everywhere at HSK 1–2; Play Store pictures with Huhu; six rounds of audit
  (below). The reasons are in `CLAUDE.md`, what users see in `CHANGELOG.md` `## v2.1.0`.
- **27 Dec 2026 (no PR, `c642fde`…`443e889`):** the flat design on every screen and its audit; coloured exam pictures; 26 findings of the
  simulation audit fixed (`docs/history/audit-simulasi-27des.md`: a paper under way is kept, plays counted for the whole paper, fairer
  essay marks); recorded voices for the simulations and the BCT modules, all packs at 16 kbps, a button that plays a whole dialogue, and
  the pinyin of 88 lines corrected (`HanReader`). See section 5 for the voices and `CHANGELOG.md` `## v2.1.0` for what users see.

### The audit rounds of 28 Dec 2026

Josh asked for rounds until a whole one finds nothing major. Round 5 found the last two, round 6 on the final code was clean:
- **The personal review schedule** could ask for far more reviews than the defaults and put the next realm off by months. A fit now never asks for more
  than the defaults (`easeFit` in `fsrs.dart`).
- **A phone date once set far ahead** hid words for over a year, locked the weekly test and could make Drive sync delete new progress.
  `app/clock_mend.dart` turns such days into today; a newly kept day must be left out or mended there too.

What a round is (about 2,640 tests and simulations, three at a time; split the suite by whole **files**, never with `--total-shards`: some
picture tests need the order inside their file):
1. Every test file; `monkey_test` on new seeds (`FROM`, `MANY`, `STEPS`), also with `GATE=1`; `lesson_answers_test` with more `SEEDS`.
2. Progress and backups written by 2.0.9 opened by this version, and backups of this version taken to a new phone; wrong data under every key.
3. Two phones that study apart and sync, several seeds.
4. All 112 lessons (HSK chapters and BCT modules) played to their end by tapping.
5. Made-up learners (careful, slip-prone, forgetful) who study 120–150 days in HSK and in BCT; look at realms, answers a day and words waiting.
   **The two worst bugs showed only here.**

1 is in the repo. 2–5 were scratch tests and are not: write them again from this list, on top of `clockMin`, `loadFonts` and `bootApp` in `screens_test.dart`.

## 2. Repo layout & CI workflows

- `mobile/`: Flutter app (`lib/engine`, `lib/data`, `lib/i18n`, `lib/app`, `lib/ui`, `test/`, `android/` Kotlin).
- `content/`: hand-edited sources (words, i18n, grammar, mock papers, dialogues, lessons, stories, art sources).
- `mobile/tool/`: generators and checks. Run `python3 mobile/tool/make_assets.py` after editing `content/`.
- `docs/`: GitHub Pages website (`https://armstrang.github.io/HuhuChinese/`), privacy policy, terms,
  `play-store.md`, `bab-hidup.md`, `story-pictures.md`, `history/look-and-motion.md`.
- `art/`: icon and badge drawings. `store/`: Play listing text and graphics.

| Workflow (`.github/workflows/`) | Trigger | Purpose |
|---|---|---|
| `pr-check.yml` | PRs touching `mobile/**` | Fast ~55s PR gate: `flutter analyze --no-fatal-infos` + `tool/test_android_logic.sh` |
| `flutter.yml` | push to `main`, manual | 7-shard parallel Flutter tests + assets, analyze, `tool/test_android_logic.sh`, goldens, Kotlin compile + `ktunit` (`:app:testDebugUnitTest`); output → `ci-out/main` (~14–15 min). Builds alpha APK (`v1.0-alpha-N`) when the commit lacks `[no alpha]`, **and always when started by hand**: don't start it by hand unless Josh says "build" |
| `build-apk.yml` | manual, or `[release final X.Y]` on `main` | official release `vX.Y`: signed APK on GitHub, encrypted Play bundle on `aab-out`. **Only when Josh says so** |
| `play-test.yml` | manual | Play test bundle `<pubspec version>-beta.N` artifact (versionCode 2120 + run) |
| `refresh-goldens.yml` | manual | updates golden reference images on branch `goldens-ref` (never merge `goldens-ref` into `main`) |
| `content-check.yml` | PRs / non-main pushes touching content | `check_content.py` |
| `make-sideload-key.yml` | manual (already run) | created the sideload signing key — **do not run again** |
| `flutter-sdk.yml` | manual | packs Flutter SDK (3.47.7) for cloud sessions |

Commit conventions:
- **`[no alpha]`** = run checks without building/publishing an APK (default for code changes).
- **`[skip ci]`** = skip CI completely (docs/store text only).
- Author & committer on `main`: `Sultan Jorgi <32195239+armstrang@users.noreply.github.com>` with `Co-Authored-By:` for
  the assisting AI.
- Feature branch + PR + merge is the habit; GitHub does not enforce it (`main` has no protection), so ask Josh before any
  push or merge.

## 3. Working rules

- Messages are **discussion by default**. No code edit, push, merge, or build until Josh explicitly agrees.
- Push, merge to `main`, alpha/release builds, Play Console actions, and product decisions each require Josh's yes.
- **Never name another language-learning app** anywhere (code, comments, commits, listing, notes), and never copy their
  signatures (owl, XP, hearts, leagues, bright green brand).
- **The secret:** HSK 7–9 must stay hidden until the in-app gate opens (`secret_test` enforces it; see `CLAUDE.md`).
- Progress keys and `com.armstrang.xueci` never change; data-format changes require a migration + test, never deleting
  keys.
- Target low-end phones and weak connections: free, light, offline-first.
- App text sounds human: short sentences, "kamu", no algorithm jargon. Indonesian first, then EN, TH, VI.
- Give Josh steps he can do from a phone.

## 4. APK & Play signing

- APKs are signed **only in GitHub Actions** using the sideload key from secrets `XC_SIGN_KEYSTORE_B64`,
  `XC_SIGN_STORE_PASSWORD`, `XC_SIGN_KEY_ALIAS`, `XC_SIGN_KEY_PASSWORD`.
- Sideload certificate SHA-1 (public, not a secret; Josh asked for it to stay written here):
  `35:44:E5:71:B0:B4:7F:82:F2:DD:C1:FF:B0:EF:56:B7:C6:D4:75:AD`. **Never replace this key**: users would have to
  reinstall and Drive sync would stop matching its OAuth client.
- Retired old key (`keystore/xueci.jks` in git history) must **never** be used again.
- Play bundles are signed with the upload key (`XC_UPLOAD_*`, only with `XC_PLAY=1`); Play re-signs with Play App
  Signing.
- **Never change** `signingConfigs` in `mobile/android/app/build.gradle.kts`, workflow signing steps,
  `make-sideload-key.yml`, or `.github/aab-public.pem`. Never commit keystores, passwords or tokens.
- APKs built elsewhere use a debug key and fail Drive sync.

## 5. Voice pack & offline ASR

- **Not in git, one file: `huhu-voices-v5.zip`** on the GitHub pre-release **`voice-packs`** (Josh, 28 Dec 2026: one zip, not many). Every recording
  of the app: 25,599 clips, 116,479,261 bytes, SHA-256 `18797cafc97e8229a0e7cb3c17940c1eaaad451b3c20ddb6c36d5e56327a2f56`,
  true at the commit that put it into `PACKS` (31 Dec 2026). `mobile/tool/fetch_voice_pack.sh` finds it **by its file name on any release** and checks its SHA-256.
  Inside: chapter and BCT dialogues, Latihan bicara and the simulations (WebM, 16 kbps); HSKK, BCT speaking and words (Ogg, 16 kbps); grammar
  examples for shadowing, lesson messages, 你's answers, dictation parts (Ogg, 12 kbps).
- Its first version (`huhu-voices-v1.zip`, 28 Dec 2026) took the place of six packs (`voice-pack-v8`, `shadow-pack-v2`, `mock-pack-v1`, `speak-pack-v1`, `say-pack-v1`, `word-pack-v1`); in the same step 227 lines
  were recorded again: every recorded sentence was held against the app's pinyin, about 220 said a word wrong (得 *de* for *děi*, 项目的 *dì*, 队长
  *cháng*, 还你 *hái*…), and 佣金, 月供, 模板 had no clip. Commits before this one need the six: Josh may delete them once `main` uses the one file and no
  older commit is to be built. Release `v2.0.7` keeps the zips of older builds. Keep `voice-packs` a **pre-release**, or it shows as the latest version in place of the APK.
- Words: people from Audio-CMN (CC BY-SA 4.0, `CREDITS.txt` in the zip), else a made voice. A second recognizer (SenseVoice) heard every Kokoro word: 252 unclear
  ones were taken again at other speeds or with voice 64, and 39 are put together from people's syllables (`SPLICE` in `make_say_voice.py`, `p:` in words.tsv).
- **The phone's own voice is gone** (Josh, 28 Dec 2026): a line without a clip is silent and has no speaker. The one voice file is
  uploaded and checked, so a build from `main` has every sound.
- **Made voices are Qwen3-TTS (Josh, 30–31 Dec 2026)**: `mobile/tool/make_qwen_voice.py` (read its docstring) made 16,687 clips anew, never a person's; `shadow`,
  `speak`, `say` and `rest-word` were recorded on Josh's Colab. **No Kokoro clip is left** (Josh: rather a wrong Qwen clip, put right later): 25,599 = 16,687 made + 8,912
  by people. Words Serena slips on were said by another Qwen voice or from a spelling that sounds the same (麦头 for 唛头). **To put right one day** (one recogniser of two
  was not sure): 地 了 啦 音节 呼救 围标 赚头 轻型 堆砌 边远 俯首 三宝垄 销项税, and the line with 16G and 32G. The ten phrases of the first lessons (`mobile/assets/first`) are Serena's,
  asked to speak slowly. About 170
  lines are a little quick: Josh is fine with that. The cast's voices are `content/story/cast/<who>.flac`: Josh approved them, **never make them again** (each new
  design is another person). Checked by two recognisers, not all by ear. `--calm` = lines that were clear but too fast (`BREATH`, Josh: sounds natural).
  A line that changes from now on is recorded with this tool, not Kokoro. The parts (`qwen-*.zip`) and every older zip on `voice-packs` may go once `main` uses v5 and no older commit is to be built.
- **When a spoken line changes:**
  1. Bring the lists up to date: `make_assets.py`, then `make_mock_voice.py --list`, `make_speak_voice.py --list`, `make_say_voice.py say|word --list` (the
     `*_voice_test` files fail until then). There a clip's name is a hash of its words, so the new line is silent until recorded. The dialogues and
     Latihan bicara (`ch`, `sh`) are named by **place**: the old recording **would play under the new words**, so record in the same change.
  2. Download the zip, then `make_fix_voice.py --list --base <the commit above>`, `--gen`, `--zip huhu-voices-v6.zip --onto huhu-voices-v5.zip` (its docstring;
     models: docstring of `make_voice.py`). It records only what changed and leaves out what no page plays any more.
  3. Name and SHA-256 into `PACKS` of `fetch_voice_pack.sh`, the new commit and numbers here, and give Josh the zip.
- **Uploading is Josh's step**: the GitHub proxy of a cloud session takes JSON only and refuses a zip (HTTP 415). Give him the file and the link
  `https://github.com/armstrang/HuhuChinese/releases/edit/voice-packs`; then compare the digests with
  `gh api repos/armstrang/HuhuChinese/releases/tags/voice-packs`.
- Wrong readings are fixed in `mobile/tool/voice_reading.py` (`FIX`: 多长 cháng, 教汉语 jiāo, 一下 yí xià…), an unclear line in the tool that makes it
  (`SAY_AS` in `make_voice.py`, `SAID_BY` / `PAIR_OF` in `make_mock_voice.py`). Checked by a recogniser, **not yet by ear or on a phone**; five
  clips keep a faint extra sound at the end (h2-10-4-zh, sh1-06-03, sh1-12-05, sh3-17-04, x-faa69b7a).
- **Downloads sheet (27 Dec 2026):** Home's small button and Settings › Downloads list the speech model, the only Play pack left; the app
  itself asks before mobile data (Play does that only above 200 MB). Not yet tried from a Play install: see `CLAUDE.md`, *Downloads sheet*.
- **Delivery (Josh, 28 Dec 2026):** pictures and recorded voices come with the app. In the Play bundle the voices ride in the install-time pack `:voice_pack` (same single download, small base module; **not yet tried from Play**, do it in an internal test before the release); only `:asr_pack` is a Play download.
  It shows a progress toast, and on metered data waits when the phone has its own recognizer.
- **Every zip in `PACKS` must stand on the pre-release `voice-packs`**, or `VOICE_REQUIRED=1` stops an alpha, a Play test or a release with the zip's
  name. Check its digest after Josh uploads it.
  A `[no alpha]` push needs no zip.
- Offline ASR (`sherpa-onnx` Zipformer2 int8, fetched by `mobile/tool/fetch_sherpa.py`) is delivered as `:asr_pack`
  on-demand in Play bundles (`XC_PLAY=1`) and bundled in sideload/alpha APKs.

## 6. Automated tests

- **Flutter tests:** 164 test files (2,637 tests, 28 Dec 2026, across 7 parallel CI shards, including `landscape_tabs_test.dart`,
  `e2e_simulation_test.dart`, and `cast_guide_test.dart`) + `golden_core_test.dart` (43 reference screens vs branch
  `goldens-ref`, 0.1% pixel tolerance). Re-run `Refresh goldens` after intentional visual changes.
- **Android pure-Kotlin logic script:** `mobile/tool/test_android_logic.sh` (`BackupInbox`, `DriveRotation`,
  `TalkHypotheses`).
- **Android Kotlin JUnit 4 tests (`:app:testDebugUnitTest`):** 9 suites: `AudioWakeTest`, `BackupFileTest`, `DriveSyncTest`,
  `PackDownloadsTest`, `ReminderTest`, `VoicePackTest`, `XueciStreakWidgetTest`, `XueciWidgetTest`, `XueciWordWidgetTest`.

## 7. Open steps (non-code)

- **Try 2.1.0 on a real phone (alpha APK, about ten minutes).** None of this can be checked in a cloud session:
  1. **Update over 2.0.9** (don't uninstall): words, days in a row, realm and chapters are still there.
  2. **Sound:** a dialogue line and a whole dialogue, a word, a simulation's listening part. Clear from the first syllable, also over Bluetooth;
     the screen stays on during a paper.
  3. **Microphone:** one line of Tiru and one HSKK task are scored; no "ding" from the recognizer.
  4. **Feel:** swiping between tabs, opening and closing pages, HSK ↔ BCT, the phone lying down; smooth on a slow phone (the release build is
     shrunk by R8).
  5. **Drive sync** with a second phone or after a reinstall, and the home-screen widgets the next day.
- **Internal test on Google Play before the release:** the voices arrive with the install (`:voice_pack`), the speech model downloads, and the app asks
  before it uses mobile data. The APK has everything inside, so only an install from Play shows this.
- **Google Cloud Console / OAuth:** ensure verification is current and remove temporary `XC_KEY_MAKER_TOKEN` secret if
  still present.
- **Play Console:** confirm Privacy Policy URL is `https://armstrang.github.io/HuhuChinese/privacy/` and Data safety
  matches `store/listing.md` (**data collected: yes**, through optional Drive sync and the Billing Library's logs to Google; nothing shared). If
  Play asks for a foreground service declaration, the answer is there too.
- **Donations** can only be tested in an install from Google Play: use **Internal testing** (with License testing for a
  purchase that is not charged) before 2.1.0 opens to everyone. A GitHub APK cannot buy.
- **Release notes & docs:** `CHANGELOG.md` `## v2.1.0` is written; add any later user-visible change to it. The website
  (`docs/`) still shows 2.0.9: update it together with the release, since Pages goes live on every push.
- **GitHub issue #16** (daily practice hard to find) is fixed in 2.1.0: answer it after the release, with Josh's yes.

## 8. Known minors & intentional limits

None blocks releasing `v2.1.0`:
- After a restore on a new phone BCT opens at book A (the progress is all there); daily talk says "not heard" also when listening was cancelled; in the
  pieces box one placed piece in the middle cannot be taken back alone. Found in the audit, left as they are.
- BCT Talk: on slow phones, an answer sent before `talk_model.json` finishes loading is scored by rules only (covered by
  cold-start fallback test).
- `Tone Pairs` intentionally excludes 33 neutral-tone (`nt`) words because synthetic voices read them inconsistently.
- `HomeTop14` keeps a 42 dp visual capsule to protect active golden tests; `_Reach48` provides a 48×48 dp tap target.
- `背` sync limit: an older v2.0.7 phone syncing via Drive with an updated phone shows `4:背` with the old meaning and
  drops `5:背` — advise users to update every device.
- Thai and Vietnamese texts: Josh decided (28 Dec 2026) to treat them as read by native speakers for now, so they do not hold up a
  release. No review is on record: don't write anywhere public that natives checked them.
- Editorial review of HSK 1–6 lessons (`content/lesson/1..6.txt`) and HSK 4–6 stories (`content/story/h4..h6.txt`)
  completed (0 `PENDING-JOSH` markers remain).

Older session checkpoints are archived in `docs/archive/`.
