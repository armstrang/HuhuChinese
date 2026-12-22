# Handover: Huhu Chinese

> **22 Dec 2026:** released since this was written: v2.0.8 (17 Dec) and v2.0.9 (18 Dec), both signed with the sideload
> key. `main` holds v2.1.0 (six-stage lessons, content 3.0, voice-pack-v7), not released. Drive sync works in the GitHub
> APK and, Josh says (22 Dec), in the Play version. Section 1 below describes 16 Dec.

Entry point for an agent picking up this repo with no earlier context. Written 16 Dec 2026 against `main` at
`8c3a213`. Read this first, then [`CLAUDE.md`](CLAUDE.md) (the full project notes: layout, rules, how every part of
the app works). Where this file and `CLAUDE.md` disagree, check the code; this file is newer.

- App: **Huhu Chinese**, Flutter (Dart) Android app for HSK 1–6 Mandarin (plus BCT business Chinese, HSKK speaking).
  Package `com.armstrang.xueci` (never changes). Free, no ads, no account, no server.
- Owner: Josh (GitHub `armstrang`). He writes in **Indonesian**: reply to him in Indonesian. Code, commits,
  `CHANGELOG.md` and this file are in English.
- Josh has **no computer**. He works from a phone. Every step you hand him must be doable on a phone (GitHub web or
  app, Play Console web, Google Cloud Console web).

## 1. Current state

| | |
|---|---|
| `main` head | `8c3a213` "CI summary: goldens say skipped when nothing was compared [no alpha]" |
| Version | `mobile/pubspec.yaml` `2.0.7+2000`; latest release **v2.0.7** (12 Dec 2026, tag `v2.0.7`) |
| Last alpha | `v1.0-alpha-74` (10 Dec 2026). Every push since then was `[no alpha]` or `[skip ci]`, so no newer APK exists |
| Last CI | Flutter run 154 on `8c3a213`: assets, pub, analyze, test, compile all success; golden skipped; apk skipped |
| Progress schema | `xc_schema` = **4** (`mobile/lib/data/store.dart`, step `word_moves.dart`). `CLAUDE.md` still says 3 |

88 commits landed on `main` after `v2.0.7`, none released yet. The user-facing part is already written up in
`CHANGELOG.md` under **Unreleased** (carry it into the next version's section). In short:

- **Audit rounds 1–10** (code audit, 14–16 Dec): safer restore and Drive sync (damaged files, rotation, offline vs
  unreadable, undo asks first), progress saving on a full phone, clock moved back, low-memory caches, BCT speaking
  scoring edge cases (还是, 一块, amounts), TalkBack/Switch Access fixes and 48 dp targets, v1 → v2 data move hardened,
  CI compiles Kotlin on every push and pins actions.
- **UI audit batches** 1, B, C, D (large text, small phones, motion, fonts) and round 2 batches E, F, G, I (keyboard
  room, lesson 景 key words, step bar, motion tokens, scenes follow each chapter's story and cast).
- **HSK 2025 content patches** (`54ca96f` and before): word list, pinyin, grammar levels, scenes. Finished chapters
  and BCT modules stay finished (`syllabus_core_v3.g.dart`, `note['sy4']`, backups `syv: 4`).
- **Round 10** (`5b8c9ae`): 18 word ids changed meaning in the 2025 list; progress is moved or reset once
  (`mobile/lib/data/word_moves.dart`, flag `xc_note.w25`); 嗯 ǹg typed pinyin; BCT seals kept when BCT opens first.
- **Website** "final2" on GitHub Pages from `docs/` (`41ef59c`): https://armstrang.github.io/HuhuChinese/
  (one page per language, privacy and terms pages).
- **Drive connect errors** (`05db01e`): a plain message in 4 languages, Google's code under it, "Coba lagi".
- **Golden tests** (`021bc52`, round 9): see section 6.
- **Voice pack v6** wired in (`d0dbe51`), see section 5.

Patch notes per round (Indonesian) were kept outside the repo; everything that matters is in the commits and
`CHANGELOG.md`.

## 2. Repo layout and how to run

Full table in `CLAUDE.md` › *Layout*. The short version:

- `mobile/` the Flutter app (`lib/engine`, `lib/data`, `lib/app`, `lib/ui`, `test/`, `android/` Kotlin).
- `content/` hand-edited sources (words, i18n, grammar, mock papers, dialogues, lessons, stories, art sources).
- `mobile/tool/` generators and checks. After editing `content/`: `python3 mobile/tool/make_assets.py`.
- `docs/` website, privacy policy, terms, `play-store.md` (Play release checklist, Indonesian), `bab-hidup.md`
  (lesson format), `history/look-and-motion.md`.
- `art/` icon and badge drawings. `store/` Play listing text and graphics.

Run (Flutter **3.47.7**, the version every workflow pins):

```
cd mobile
flutter pub get
flutter analyze
flutter test --update-goldens --exclude-tags golden   # screenshots go to test/goldens/ (not committed): look at them
flutter test --tags golden test/golden_core_test.dart # compares with references, see section 6
```

`--update-goldens` on the normal suite only rewrites local screenshots; it does not hide failures. Useful content
tools: `check_content.py` (needs jieba), `make_mock.py --report`, `make_story.py --report`, `make_lesson.py`,
`make_art.py --check`, `make_voice.py --check`. There is no Android SDK in cloud agents: Kotlin is compiled by CI.

### CI workflows (`.github/workflows/`)

| Workflow | Trigger | What it does |
|---|---|---|
| `flutter.yml` | every push to `main`, manual | assets, analyze, tests, goldens, Kotlin compile; output to branch `ci-out/main`; if all pass and the commit has no `[no alpha]`, a signed APK as pre-release `v1.0-alpha-N` |
| `build-apk.yml` | manual, or a `[release final X.Y]` commit on `main` | official release `vX.Y`: signed APK on GitHub, Play bundle encrypted to branch `aab-out`. **Only when Josh says so** |
| `play-test.yml` | manual | Play test bundle `1.0.0-beta.N` as a run artifact |
| `refresh-goldens.yml` | manual | draws golden references on CI, force-pushes them to branch `goldens-ref` |
| `content-check.yml` | PRs and non-main pushes touching content | `check_content.py` only |
| `make-sideload-key.yml` | manual, ran once 15 Dec 2026 | made the sideload signing key. Do not run again |
| `flutter-sdk.yml` | manual | packs the Flutter SDK for cloud agents (`mobile/tool/cloud_sdk.sh`) |

Commit tags: **`[no alpha]`** = checks run, no APK, no alpha (use it for code changes). **`[skip ci]`** = nothing runs
(docs, store text, this file). Read CI results from branch `ci-out/main` (`summary.txt`, `test.txt`, `golden.txt`).

Commit identity on `main`: author and committer `Sultan Jorgi <32195239+armstrang@users.noreply.github.com>`, the
helping AI in a `Co-Authored-By:` line (`CLAUDE.md` › *Rules*). Bigger work on a feature branch, merged when Josh says.

## 3. Josh's working rules

- Messages are **discussion by default**. No code change, push or build until Josh says **"kerjakan sekarang"** or
  **"build sekarang"**. Even then: list exactly what will change (files, what gets built) and wait for his yes.
- A push, a merge to `main`, an alpha or release build, anything in **Play Console**, and product decisions each need
  his explicit yes. Never publish a release on your own.
- Finish a task completely, small fixes included, before handing it to testing. Minor bugs don't block a version:
  stop, wrap up, and move minors to the next version (pushing still needs his yes).
- **Never name another language-learning app** anywhere (code, comments, commits, listing, notes), and never copy
  their signatures (owl, XP, hearts, leagues, bright green brand). See `CLAUDE.md` › *Our own look*.
- **The secret**: HSK 7–9 must stay hidden until the in-app gate opens. Secret words and the seal mechanism are in
  `CLAUDE.md` › *The secret*; `secret_test` enforces it.
- Progress keys and the package name never change; a data format change = a new migration + test, never deleting
  keys (`CLAUDE.md` › *Rules*).
- Users have low-end phones and weak connections; everything is free. Keep it light and offline-first.
- App text sounds human: short sentences, "kamu", no algorithm jargon. Indonesian first, then EN, TH, VI.
- Give Josh steps he can do on a phone.

## 4. APK signing

- APKs are signed **only in GitHub Actions** with the **sideload key** from secrets `XC_SIGN_KEYSTORE_B64`,
  `XC_SIGN_STORE_PASSWORD`, `XC_SIGN_KEY_ALIAS`, `XC_SIGN_KEY_PASSWORD`. Certificate SHA-1
  `35:44:E5:71:B0:B4:7F:82:F2:DD:C1:FF:B0:EF:56:B7:C6:D4:75:AD`.
- Old Alpha key (the public `keystore/xueci.jks`, still in git history, never use it again): SHA-1
  `AA:FE:57:86:78:E9:07:01:DC:EA:FA:5B:4A:A0:38:BA:FE:2D:83:9C`. v2.0.7 and all earlier GitHub APKs carry it.
- The **next non-`[no alpha]` build** is the first with the new key. GitHub-APK users must back up, uninstall and
  reinstall once (the note is already in `CHANGELOG.md` › Unreleased). Play users are not affected.
- The Play bundle is signed with the upload key (`XC_UPLOAD_KEYSTORE_B64`, `XC_UPLOAD_STORE_PASSWORD`,
  `XC_UPLOAD_KEY_ALIAS`, `XC_UPLOAD_KEY_PASSWORD`, only with `XC_PLAY=1`); Play re-signs with Play App Signing.
- Never change `signingConfigs` in `mobile/android/app/build.gradle.kts` or the signing steps in the workflows, never
  commit a keystore, password or token. An APK built elsewhere has a debug key, and Google Drive sync fails in it.
  Details: `CLAUDE.md` › *APK signing*, `docs/play-store.md` › 2.

## 5. Voice pack

- Voice clips are not in git. CI fetches two assets on release **v2.0.7**, the same hashes
  `mobile/tool/fetch_voice_pack.sh` checks, and unpacks both into one folder (verified 21 Dec 2026):
  **`voice-pack-v7.zip`** (chapter dialogues, 1,142 clips) 23,151,590 bytes, SHA-256
  `760ef6b5b8c1c7a74ced8598a9616e930efd0d2b9a25d4da230c66a6a971ce6e`; **`shadow-pack-v1.zip`** (Latihan bicara,
  954 clips) 8,733,806 bytes, SHA-256 `f8ee2ea5c7d05aa429129c53d52e633e549b5e59aa6f1ec586435646333d1538`.
  `voice-pack-v6.zip` stays on the release; nothing reads it now.
- Alpha builds without the pack fall back to the phone's voice; official releases (`VOICE_REQUIRED=1`) fail without
  it. A new pack = a new asset name and a new hash in `fetch_voice_pack.sh`, same commit. How clips are made:
  `mobile/tool/make_voice.py` docstring and `CLAUDE.md` › *Chapter dialogue voices*.
- A draft release `voice-pack-v5` also exists (unpublished); nothing reads it now.

## 6. Golden tests

- `mobile/test/golden_core_test.dart` (tag `golden`): 42 core screens compared with reference images, 0.1 % pixel
  tolerance, clock and fonts frozen.
- References live on branch **`goldens-ref`**, made by the manual workflow **Refresh goldens**. It was first run on
  16 Dec 2026 05:28 UTC from `8c3a213` (43 files: 42 images + README). CI run 154 was before that, so it reported
  "golden: skipped". **From the next push on, goldens are compared**: a difference turns the run red and stops the
  alpha. Failing images go to `ci-out/main` `golden-failures/`.
- After any intended change to how the app looks, Josh runs Actions › Refresh goldens › Run workflow again. Never
  merge `goldens-ref` into `main`.

## 7. Josh's open steps (only he can do these)

- **Google Cloud Console**: add a 3rd Android OAuth client for `com.armstrang.xueci` with the new sideload SHA-1
  (steps in `docs/play-store.md` › 2). Then delete the repo secret `XC_KEY_MAKER_TOKEN` and revoke that token.
- **Google OAuth verification**: resubmit (Search Console ownership of the site was verified 15 Dec 2026).
- **Play Console**: privacy policy URL → https://armstrang.github.io/HuhuChinese/privacy/
- **Play Console › Data safety**: set "no data collected, no data shared" to match `store/listing.md` (the live page
  said "may collect app activity" on 12 Dec 2026).
- **Refresh goldens**: done once on 16 Dec 2026; repeat after intended look changes.
- Optional: a stray voice-pack link in the v2.0.7 release notes was reported earlier; on 16 Dec 2026 the notes
  contain no such link, so this may already be done.
- **Unresolved**: Drive sync shows "OAuth Android belum terdaftar" on Josh's phone. v2.0.7 APKs are signed with the
  old Alpha key (which has an OAuth client), so the cause is open. Unknown: whether his install came from Play or
  GitHub. Play installs use the Play App Signing SHA-1 client. Also check the OAuth consent screen status.

## 8. Deferred to the next version

Known and accepted; none blocks a build.

QA minors (final retest of `4574b1c` and earlier retests):
- h3-04 scene shows a street, the story is in an office.
- 10 hand-written lesson `pat:` lines point at grammar points above the chapter's level (h1-09 h2-03 h2-06 h3-10
  h3-14 h3-15 h4-11 h4-13 h4-16 h5-20); `check_content.py` lists 30 lenient `pat:` warnings in all.
- BCT speaking 还是 edge cases: "still" answers like 保修一年，交货还是三十天 can be rejected; 二十箱还是三十多箱？ is still
  accepted as an answer.
- BCT Talk: on slow phones a first answer sent before the talk model loads is scored by rules only; the test waits a
  fixed 300 ms instead of awaiting the load.
- A v1 → v2 move killed mid-rename never retries the rest; a v1 resume calls `Native.legacy` on every open.
- Lesson dock: disabled Save looks/reads unclear to TalkBack; `LMain`/`LSecond` with empty callbacks; disabled
  `Press` loses its button role; `_ReachBox` counts offstage `Press`.
- Lesson tap dots cut up to 7 dp on small screens; some scene content is small; UR2-7 an `Opacity` left.
- A phone on v2.0.7 runs `adoptV3` on every Drive sync; `markGrammarDone` skips `_keepOldSeals`.
- Tone Pairs loses some neutral-tone examples (words with `nt` are left out).
- A `PENDING-JOSH` line in `content/lesson/1.txt` (and other `PENDING-JOSH` content: lessons, stories, `cast.txt`,
  `voices.tsv`, all shipped but not yet reviewed by Josh).

Look and layout (waiting on a design decision): Home capsule's 4 icons are 42 dp and Peta Bab "Pindah level" 44 dp
(below 48); Home is about 50 dp taller than before (needs a check on Josh's phone).

Other:
- int8 ASR model: on hold until tested on a phone.
- Thai and Vietnamese texts (app, listing) still need a native-speaker check.
- 3 duplicate grammar points to merge (reported by the content role; not located in the repo here).
- h5-18 second dialogue rewrite + voice-pack v7: drafts exist outside the repo; not started here.
- **背 known limit**: a phone still on v2.0.7 that syncs through Drive with an updated phone shows 4:背 with the old
  meaning and drops 5:背. Advise users to update every phone.
- Batch-H scene decisions (21 items): status not found in the repo.

## 9. Background: who worked on this

Until 16 Dec 2026 Josh ran the project through several Claude channels, one per role: product manager, UI/UX
designer, software engineer (all code), QA tester, content/curriculum, and a market analyst. They handed work to each
other, the engineer made every code change, and Josh gave the final yes. Antigravity also worked on this repo earlier
(PR #10 backup and Drive sync, branches `antigravity/*`). Older checkpoints are in `docs/archive/`.
