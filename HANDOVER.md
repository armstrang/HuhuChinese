# Handover: Huhu Chinese

Entry point for an agent picking up this repo with no earlier context. Updated 25 Dec 2026 against `main` (`3f5d05f`,
after PR #30–#34). For full architecture and design invariants, read [`CLAUDE.md`](CLAUDE.md). Where `HANDOVER.md` and
`CLAUDE.md` disagree, check the code.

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
| Latest CI on `main` | Flutter run 194 (`3f5d05f`): `assets`, `pub`, `analyze` (0 issues), `test` (2,034 passed), `golden` (43 passed), `compile` + `:app:testDebugUnitTest` all **success**; `apk` skipped (`[no alpha]`) |
| Drive sync | Works in the GitHub APK and in the Play version (confirmed 22 Dec 2026) |

Recent milestones already merged on `main`:
- **PR #30–#31:** Resolved 14 deep audit findings in v2.1.0 (`analyze` clean).
- **PR #32:** Resolved 35 adversarial audit findings across Android, Drive sync, UI, and curriculum (including the
  `2026-01-01` vs `1970-01-01` epoch fix for both Android home-screen widgets).
- **PR #33–#34:** Accessibility/touch-target polish (48 dp `writeAction`/`mapBtn`, `Press` button role, `_ReachBox`
  ignoring hidden nodes, clamped `LessonPic` dots, dimmed disabled Save), stale `xc_legacy` cleanup, idempotent
  syllabus migrations, FSRS edge-case tests, and Kotlin JUnit 4 unit tests run automatically in CI.

## 2. Repo layout & CI workflows

- `mobile/`: Flutter app (`lib/engine`, `lib/data`, `lib/i18n`, `lib/app`, `lib/ui`, `test/`, `android/` Kotlin).
- `content/`: hand-edited sources (words, i18n, grammar, mock papers, dialogues, lessons, stories, art sources).
- `mobile/tool/`: generators and checks. Run `python3 mobile/tool/make_assets.py` after editing `content/`.
- `docs/`: GitHub Pages website (`https://armstrang.github.io/HuhuChinese/`), privacy policy, terms,
  `play-store.md`, `bab-hidup.md`, `story-pictures.md`, `history/look-and-motion.md`.
- `art/`: icon and badge drawings. `store/`: Play listing text and graphics.

| Workflow (`.github/workflows/`) | Trigger | Purpose |
|---|---|---|
| `flutter.yml` | push to `main`, manual | assets, analyze, `tool/test_android_logic.sh`, Flutter tests, goldens, Kotlin compile + `:app:testDebugUnitTest`; output → `ci-out/main`. Builds alpha APK (`v1.0-alpha-N`) only when commit lacks `[no alpha]` |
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
- Feature branch + PR + merge (direct push to `main` is blocked).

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
- Retired old key (`keystore/xueci.jks` in git history) must **never** be used again.
- Play bundles are signed with the upload key (`XC_UPLOAD_*`, only with `XC_PLAY=1`); Play re-signs with Play App
  Signing.
- **Never change** `signingConfigs` in `mobile/android/app/build.gradle.kts`, workflow signing steps,
  `make-sideload-key.yml`, or `.github/aab-public.pem`. Never commit keystores, passwords, tokens, or sideload SHA-1
  values.
- APKs built elsewhere use a debug key and fail Drive sync.

## 5. Voice pack & offline ASR

- Not committed in git. `mobile/tool/fetch_voice_pack.sh` downloads both zips from release `v2.0.7` and verifies
  SHA-256:
  - **`voice-pack-v7.zip`** (chapter dialogues, 1,142 clips, 23,151,590 bytes):
    `760ef6b5b8c1c7a74ced8598a9616e930efd0d2b9a25d4da230c66a6a971ce6e`
  - **`shadow-pack-v1.zip`** (Latihan bicara, 954 clips, 8,733,806 bytes):
    `f8ee2ea5c7d05aa429129c53d52e633e549b5e59aa6f1ec586435646333d1538`
- Alpha builds without the pack fall back to TTS; official releases (`VOICE_REQUIRED=1`) fail without it.
- Offline ASR (`sherpa-onnx` Zipformer2 int8, fetched by `mobile/tool/fetch_sherpa.py`) is delivered as `:asr_pack`
  on-demand in Play bundles (`XC_PLAY=1`) and bundled in sideload/alpha APKs.

## 6. Automated tests

- **Flutter tests:** 132 test files (2,034 tests passing in CI) + `golden_core_test.dart` (42 reference screens vs
  branch `goldens-ref`, 0.1% pixel tolerance). Re-run `Refresh goldens` after intentional visual changes.
- **Android pure-Kotlin logic script:** `mobile/tool/test_android_logic.sh` (`BackupInbox`, `DriveRotation`,
  `TalkHypotheses`).
- **Android Kotlin JUnit 4 tests (`:app:testDebugUnitTest`):** `XueciStreakWidgetTest.kt`, `XueciWordWidgetTest.kt`,
  `DriveSyncTest.kt`, `VoicePackTest.kt`.

## 7. Open steps (non-code)

- **Physical device testing for v2.1.0:** install an alpha build and verify home-screen widgets (rollover + stepping),
  Drive sync, `voice-pack-v7` / `shadow-pack-v1` audio + TTS fallback, recognizer ding mute, R8 release shrink, and
  performance on a real phone before building the official release.
- **Google Cloud Console / OAuth:** ensure verification is current and remove temporary `XC_KEY_MAKER_TOKEN` secret if
  still present.
- **Play Console:** confirm Privacy Policy URL is `https://armstrang.github.io/HuhuChinese/privacy/` and Data safety
  matches `store/listing.md` ("no data collected, no data shared").
- **Release notes & docs:** roll `CHANGELOG.md` *Unreleased* into `v2.1.0` and prepare 4-language listing notes when
  ready to release.

## 8. Known minors & intentional limits

None blocks releasing `v2.1.0`:
- Landscape tab bar can overlap content on Tests, HSKK, Statistics, Laoshi, Soul Sea, and List.
- `h3-04` scene art shows a street while the story takes place in an office.
- 10 hand-written lesson `pat:` lines point above the chapter's level (`check_content.py` lenient warnings).
- BCT Talk: on slow phones, an answer sent before the talk model finishes loading is scored by rules only.
- `Tone Pairs` intentionally excludes 33 neutral-tone (`nt`) words because TTS reads them inconsistently.
- `HomeTop14` keeps a 42 dp visual capsule to protect 10 active golden tests; `_Reach48` provides a 48×48 dp tap target.
- `背` sync limit: an older v2.0.7 phone syncing via Drive with an updated phone shows `4:背` with the old meaning and
  drops `5:背` — advise users to update every device.
- Thai and Vietnamese texts still benefit from a native-speaker review.
- `int8` ASR model and some `PENDING-JOSH` content items remain unreviewed on real hardware/by Josh.

Older session checkpoints are archived in `docs/archive/`.
