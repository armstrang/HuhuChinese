# Handover: Huhu Chinese

Entry point for an agent picking up this repo with no earlier context. Updated 26 Dec 2026 against `main` (after PR #30–#47).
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
| Version | `mobile/pubspec.yaml` **`2.1.0+2000`** (unreleased; contains six-stage lessons, Content 3.0, `voice-pack-v7`, `shadow-pack-v1`) |
| Latest release | **v2.0.9** (18 Dec 2026; v2.0.8 on 17 Dec) |
| Progress schema | `xc_schema` = **4** (`mobile/lib/data/store.dart`, migration step `word_moves.dart`) |
| Latest CI on `main` | Parallel 7-shard `Flutter` CI (~14–15 min): `assets`, `pub`, `analyze` (0 issues), `test` (2,053+ passed across 7 shards), `golden` (43 passed), `compile` + `ktunit` (8 Kotlin JUnit 4 suites) all **success**. The last run (207, 26 Dec, started by hand) also built and published `v1.0-alpha-77`; that release and its tag are gone from GitHub, so the newest alpha there is `v1.0-alpha-76` (22 Dec) |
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

- Not committed in git. `mobile/tool/fetch_voice_pack.sh` downloads both zips from release `v2.0.7` and verifies
  SHA-256:
  - **`voice-pack-v7.zip`** (chapter dialogues, 1,142 clips, 23,151,590 bytes):
    `760ef6b5b8c1c7a74ced8598a9616e930efd0d2b9a25d4da230c66a6a971ce6e`
  - **`shadow-pack-v1.zip`** (Latihan bicara, 954 clips, 8,733,806 bytes):
    `f8ee2ea5c7d05aa429129c53d52e633e549b5e59aa6f1ec586435646333d1538`
- Approved Play download policy: `:voice_pack` and `:art_pack` fetch quietly on Wi-Fi only with seamless TTS/hanzi
  fallback; `:asr_pack` shows progress toast + Play confirmation dialog when on metered data.
- Alpha builds without the pack fall back to TTS; official releases (`VOICE_REQUIRED=1`) fail without it.
- Offline ASR (`sherpa-onnx` Zipformer2 int8, fetched by `mobile/tool/fetch_sherpa.py`) is delivered as `:asr_pack`
  on-demand in Play bundles (`XC_PLAY=1`) and bundled in sideload/alpha APKs.

## 6. Automated tests

- **Flutter tests:** 135 test files (2,053+ tests passing across 7 parallel CI shards, including `landscape_tabs_test.dart`,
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
  3. **Audio & offline ASR:** play a chapter dialogue (`voice-pack-v7` / `shadow-pack-v1`) + TTS fallback, test one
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
- Thai and Vietnamese texts still benefit from a native-speaker review.
- Editorial review of HSK 1–6 lessons (`content/lesson/1..6.txt`) and HSK 4–6 stories (`content/story/h4..h6.txt`)
  completed (0 `PENDING-JOSH` markers remain); only physical-device smoke test of `int8` ASR remains.

Older session checkpoints are archived in `docs/archive/`.
