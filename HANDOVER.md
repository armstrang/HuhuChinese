# Handover: Huhu Chinese

Entry point for an agent picking up this repo with no earlier context. Updated 27 Dec 2026 against `main` at `443e889` (PR #30–#47, then direct pushes).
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
| Version | `mobile/pubspec.yaml` **`2.1.0+2000`** (unreleased; contains six-stage lessons, Content 3.0, the flat design, recorded simulations: `voice-pack-v8`, `shadow-pack-v2`, `mock-pack-v1`) |
| Latest release | **v2.0.9** (18 Dec 2026; v2.0.8 on 17 Dec) |
| Progress schema | `xc_schema` = **4** (`mobile/lib/data/store.dart`, migration step `word_moves.dart`) |
| Latest CI on `main` | Parallel 7-shard `Flutter` CI (~14–15 min): `assets`, `pub`, `analyze` (0 issues), `test` (2,498 passed, 230 skipped across 7 shards), `golden` (43 passed), `compile` + `ktunit` (8 Kotlin JUnit 4 suites) all **success**. Last run: 216 (27 Dec, `443e889`, checks only). The newest alpha on GitHub is `v1.0-alpha-76` (22 Dec), older than everything of 27 Dec below |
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
- **27 Dec 2026 (no PR, `c642fde`…`443e889`):** the flat design on every screen and its audit; coloured exam pictures; 26 findings of the
  simulation audit fixed (`docs/history/audit-simulasi-27des.md`: a paper under way is kept, plays counted for the whole paper, fairer
  essay marks); recorded voices for the simulations and the BCT modules, all packs at 16 kbps, a button that plays a whole dialogue, and
  the pinyin of 88 lines corrected (`HanReader`). See section 5 for the voices and `CHANGELOG.md` `## v2.1.0` for what users see.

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
| `play-test.yml` | manual | Play test bundle `1.0.0-beta.N` artifact |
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

- **Not in git.** The clips are three zips on the GitHub pre-release **`voice-packs`** (uploaded by Josh 27 Dec 2026, checked:
  the SHA-256 of all three match and `VOICE_REQUIRED=1 fetch_voice_pack.sh` gives 4,819 clips). `mobile/tool/fetch_voice_pack.sh`
  finds a zip **by its file name on any release** and checks its SHA-256 (`PACKS=` in that file). Made at commit `443e889`,
  Opus 16 kbps, 50.1 MB together (31.9 MB before):
  - **`voice-pack-v8.zip`**: chapter dialogues HSK 1–6 and BCT modules, 1,242 clips, 17,539,830 bytes
    `e3599b5903e389e925c3c10ca88e2f106df8fd5bece1f59483b16b30c5eae79c`
  - **`shadow-pack-v2.zip`**: Latihan bicara, 960 clips, 6,371,295 bytes
    `b994586c146d0eec29d068581db42188f181587047058b7668cf3ff90fe26159`
  - **`mock-pack-v1.zip`**: listening part of the HSK 1–6 and BCT A/B simulations, 2,617 clips, 26,158,628 bytes
    `7defcc6468287db2f89958cd6d40c47189d32ecdd09276a5ecb2c64b63dbe1c4`
- Release `v2.0.7` keeps the older zips (`voice-pack-v6`, `voice-pack-v7`, `shadow-pack-v1`): builds of older commits need them. Keep
  `voice-packs` a **pre-release**, or it shows as the latest version in place of the APK.
- **Three more packs (28 Dec 2026), Ogg Opus** (`content/speak/{clips,words,say}.tsv` list them): `speak-pack-v1.zip` (HSKK and BCT speaking, 2,231
  clips), `word-pack-v1.zip` (every word and syllable; people from Audio-CMN, CC BY-SA 4.0, else Kokoro) and `say-pack-v1.zip` (grammar
  examples, readings, lesson messages, 你's answers, dictation parts, 12 kbps; 5,156 clips). Their hashes are in `fetch_voice_pack.sh`; all three are on `voice-packs`.
  A second recognizer (SenseVoice) heard every Kokoro word: 252 unclear ones were taken again at other speeds or with voice 64, and 39 are put
  together from people's syllables (`SPLICE` in `make_say_voice.py`, `p:` in words.tsv).
- **The phone's own voice is gone** (Josh, 28 Dec 2026): a line without a clip is silent and has no speaker. Alphas built before Josh uploads the
  packs have no sound for words.
- **When a spoken line changes:**
  1. `content/mock`: run `make_assets.py`, then `make_mock_voice.py --list` (`paper_voice_test` fails until then). A clip's name is a hash of its
     words, so an old recording can never be heard under a new line; that line is silent until the pack is made again.
  2. `content/speak`, `content/lesson` (`pick:` lines), `content/shadow`: clips are named by **place**, so the old recording **would play under
     the new words**. Make the pack again in the same change, or skip the old clips with `make_voice_stale.py` (read its docstring;
     it covers the chapter dialogues only).
  3. Record only what changed: download the six zips, `python3 mobile/tool/voice_seed.py --base <the commit of this note> --zips <dir> --work <new dir>`
     rebuilds the working folders (a zip holds clip names only, not their words), then `--gen --out <work>/ch|sh|mk|sp|sy|wd` of `make_voice.py`,
     `make_shadow_voice.py`, `make_mock_voice.py`, `make_speak_voice.py`, `make_say_voice.py say|word` (models: docstring of `make_voice.py`). It makes just the changed clips.
  4. Raise the pack's number (`PACK` in its tool), `--zip`, put name and SHA-256 into `PACKS`, and give Josh the zip.
     Write the new commit here in place of `443e889`: all three packs must be true at the commit given as `--base`.
- **Uploading is Josh's step**: the GitHub proxy of a cloud session takes JSON only and refuses a zip (HTTP 415). Give him the file and the link
  `https://github.com/armstrang/HuhuChinese/releases/edit/voice-packs`; then compare the digests with
  `gh api repos/armstrang/HuhuChinese/releases/tags/voice-packs`.
- **`fix-pack-v1.zip` (28 Dec 2026): 227 lines recorded again**, so that Josh uploads one small zip and not five big ones. Every recorded sentence was
  held against the app's pinyin; `content/speak/fixes.tsv` lists the ones that said a word wrong (得 *de* for *děi*, 项目的 *dì*, 队长 *cháng*, 还你 *hái*…)
  and the BCT words 佣金, 月供, 模板, which had no clip. (Being made: its name and SHA-256 are not in `PACKS` yet.)
  `fetch_voice_pack.sh` unpacks it last, over the clips of the same name; `voice_seed.py` does the same when the zip lies beside the others.
  Another round: `make_fix_voice.py` (docstring), raise its `PACK`, keep the older lines in the list. When the big packs are made again, empty the
  list and take the pack out of `PACKS`.
- Wrong readings are fixed in `mobile/tool/voice_reading.py` (`FIX`: 多长 cháng, 教汉语 jiāo, 一下 yí xià…), an unclear line in the tool that makes it
  (`SAY_AS` in `make_voice.py`, `SAID_BY` / `PAIR_OF` in `make_mock_voice.py`). Checked by a recogniser, **not yet by ear or on a phone**; five
  clips keep a faint extra sound at the end (h2-10-4-zh, sh1-06-03, sh1-12-05, sh3-17-04, x-faa69b7a).
- **Downloads sheet (27 Dec 2026):** Home's small button and Settings › Downloads list the speech model, the only Play pack left; the app
  itself asks before mobile data (Play does that only above 200 MB). Not yet tried from a Play install: see `CLAUDE.md`, *Downloads sheet*.
- **Delivery (Josh, 28 Dec 2026):** pictures and recorded voices come with the app. In the Play bundle the voices ride in the install-time pack `:voice_pack` (same single download, small base module; **not yet tried from Play**, do it in an internal test before the release); only `:asr_pack` is a Play download.
  It shows a progress toast, and on metered data waits when the phone has its own recognizer.
- Alpha builds without a pack are silent there; official releases (`VOICE_REQUIRED=1`) fail without it.
- Offline ASR (`sherpa-onnx` Zipformer2 int8, fetched by `mobile/tool/fetch_sherpa.py`) is delivered as `:asr_pack`
  on-demand in Play bundles (`XC_PLAY=1`) and bundled in sideload/alpha APKs.

## 6. Automated tests

- **Flutter tests:** 151 test files (2,498 tests passing across 7 parallel CI shards, including `landscape_tabs_test.dart`,
  `e2e_simulation_test.dart`, and `cast_guide_test.dart`) + `golden_core_test.dart` (43 reference screens vs branch
  `goldens-ref`, 0.1% pixel tolerance). Re-run `Refresh goldens` after intentional visual changes.
- **Android pure-Kotlin logic script:** `mobile/tool/test_android_logic.sh` (`BackupInbox`, `DriveRotation`,
  `TalkHypotheses`).
- **Android Kotlin JUnit 4 tests (`:app:testDebugUnitTest`):** 8 suites — `BackupFileTest.kt`, `DriveSyncTest.kt`,
  `ReminderTest.kt`, `SpeechEngineTest.kt`, `VoicePackTest.kt`, `XueciStreakWidgetTest.kt`, `XueciWidgetTest.kt`,
  `XueciWordWidgetTest.kt`.

## 7. Open steps (non-code)

- **5-minute physical device smoke test for v2.1.0 (after building Alpha APK):**
  1. **Drive sync:** sign in, upload backup, verify Smart Merge without error.
  2. **Home-screen widgets:** place streak + word widgets, verify stepping and next-day rollover.
  3. **Audio & offline ASR:** play a chapter dialogue line by line and whole, a BCT module, a Latihan bicara line and the listening part
     of an HSK and a BCT simulation (all recorded, none of it tried on a phone yet; the screen must stay on during a paper) + TTS fallback, test one
     HSKK/Tiru mic turn with `int8` ASR & verify recognizer ding stays muted.
  4. **Landscape & feel:** rotate phone on Tests/HSKK/Soul Sea to confirm clean tab bar clearance, check smooth scroll
     and R8 release stability.
- **Google Cloud Console / OAuth:** ensure verification is current and remove temporary `XC_KEY_MAKER_TOKEN` secret if
  still present.
- **Play Console:** confirm Privacy Policy URL is `https://armstrang.github.io/HuhuChinese/privacy/` and Data safety
  matches `store/listing.md` ("no data collected, no data shared").
- **Donations** can only be tested in an install from Google Play: use **Internal testing** (with License testing for a
  purchase that is not charged) before 2.1.0 opens to everyone. A GitHub APK cannot buy.
- **Release notes & docs:** `CHANGELOG.md` `## v2.1.0` is written; add any later user-visible change to it. The website
  (`docs/`) still shows 2.0.9: update it together with the release, since Pages goes live on every push.
- **GitHub issue #16** (daily practice hard to find) is fixed in 2.1.0: answer it after the release, with Josh's yes.

## 8. Known minors & intentional limits

None blocks releasing `v2.1.0`:
- BCT Talk: on slow phones, an answer sent before `talk_model.json` finishes loading is scored by rules only (covered by
  cold-start fallback test).
- `Tone Pairs` intentionally excludes 33 neutral-tone (`nt`) words because TTS reads them inconsistently.
- `HomeTop14` keeps a 42 dp visual capsule to protect active golden tests; `_Reach48` provides a 48×48 dp tap target.
- `背` sync limit: an older v2.0.7 phone syncing via Drive with an updated phone shows `4:背` with the old meaning and
  drops `5:背` — advise users to update every device.
- Thai and Vietnamese texts: Josh decided (28 Dec 2026) to treat them as read by native speakers for now, so they do not hold up a
  release. No review is on record: don't write anywhere public that natives checked them.
- Editorial review of HSK 1–6 lessons (`content/lesson/1..6.txt`) and HSK 4–6 stories (`content/story/h4..h6.txt`)
  completed (0 `PENDING-JOSH` markers remain); only physical-device smoke test of `int8` ASR remains.

Older session checkpoints are archived in `docs/archive/`.
