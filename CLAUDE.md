# Huhu Chinese — project notes for Claude

**Huhu Chinese** (package `com.armstrang.xueci`, repo `armstrang/HuhuChinese`, Pages `armstrang.github.io/HuhuChinese/`,
mascot Huhu the tiger cub, Chinese seal 学词). The `.huhulingo` backup extension, Drive file names, `XUECI1:` prefix and
Dart names like `XueCiApp` stay for compatibility. HSK 1–9 vocabulary app for Android (HSK 7–9 hidden until the gate
opens, see *Realms*), plus BCT business Chinese and HSKK speaking. Owner: **Armstrang** (Josh). He writes in
Indonesian: **reply in Indonesian**. Play release plan: `docs/play-store.md`.

The app is **Flutter** (Dart, `mobile/`). Latest release: **v2.0.9** (18 Dec 2026); `main` holds **`2.1.0+2000`**
(unreleased). Test builds use pre-release tags `v1.0-alpha-N` (`<pubspec version>-alpha.N`).


## Layout

| Path | What |
|---|---|
| `content/vocab.json` | the words (one per line), canonical: edit here |
| `content/speak/` | `daily_talk.json` (the daily conversations; HSK 3–6 second dialogues come from `talk2.py`, see *Syllabus Map*) and the HSKK bank, edited by hand: `1-dasar.txt`, `2-menengah.txt`, `3-lanjutan.txt` (sections `#R` repeat, `#S` retell, `#T` read aloud, `#Q` question \| keywords, `#R-latihan` extra repeats from word sentences) and `questions.tsv` (question → id/en/th/vi). Each level uses its own band's words (Dasar HSK 3, Menengah 4, Lanjutan 5–6) and nothing past `TOP`; every hanzi must be in the font subset (`hskk_test`) |
| `content/shadow/` | HSK 1–3 shadowing conversations (120; the app reads them through `mobile/tool/make_shadow_app.py` → `assets/data/shadow.json`, see *Latihan bicara*) and the HSKK items taken out of the lessons: `src/`, `tools/make_shadow.py`, `tools/make_hskk.py`, README.md; voice pack list in `docs/shadow-voice-pack.md` |
| `content/i18n/` | interface text: `base.js` (`I18N`, helper `r`), `id.js`, `en.js`, `th.js`, `vi.js` — **each key defined once per language**; strings, or arrow functions for text with numbers. Text past the gate sits between `/*<seal>*/ … /*</seal>*/` at the end of each file |
| `content/grammar/` | the grammar book, edited by hand: `1.txt`…`6.txt` (HSK 3.0 syllabus) and `7.txt` (the advanced band, **sealed**). Block `= cat \| 中文名 \| formula`, `k:` words that show the point (they find example sentences and are the practice gap; empty = read only), optional `m:` regex, optional `no:` strings split by `\|` where the word is something else (主要是 for 要是), `id:/en:/th:/vi:` one short human line each, optional `ex:` own examples `汉字 \| pinyin \| id \| en \| th \| vi`; since v1.7 also `i:` frozen id, `n:` pinyin \| id \| en \| th \| vi (the name), `fs:` formula parts split by `+`/`，` with optional `part{id|en|th|vi}`, `w:` warning in 4 languages, `e:` ≥3 examples with `[slot word]` tags (words glossed from `content/grammar/terms.txt`, then the word list; `word{id|en|th|vi}` overrides). Categories W V P N A R C U S F K E. `mobile/tool/make_grammar.py` (run by make_assets) → `assets/data/grammar.json` (ids `l-nnn`, `ex` ≤3 and `pool` ≤40 word ids from levels ≤ l+1); level 7 goes into `s0.bin` (`x.gram`). Every hanzi must be in the font subset. v1.8: `t:` learning stage 1–10 (the list's order, names `gramStage`), `v: h2 n, bct A/B` the point's level in the other books; `x.txt` = points of the other books only (`i: x-nnn`, `l:` base level, never in the HSK 3.0 book or the tests); a sentence shows a point only where its word stands alone (`inside()`: 及 in 涉及 does not count) |
| `content/tools/` | `sentence_pinyin.py` (field `zp`), `word_freq.py` (fields `f`, `g`) |
| `mobile/lib/engine/` | `learn.dart` = `LM` (FSRS, plan, questions, realms, tests, optimizer…), `fsrs.dart`, `model.dart` (Mem, LogE, Item…), `js.dart` (exact helpers: `jsRound`, `jsSort`, LCG random, `jsJson`) |
| `mobile/lib/data/` | `store.dart` (progress store, one file per key in `files/store`, schema + migrations), `words.dart`, `pinyin.dart`, `seal.dart` |
| `mobile/lib/i18n/` | `l10.dart` + generated `keys.g.dart`; text functions are expression trees (`tool/make_i18n.js`, acorn) evaluated by `Tpl`; only `<b>` markup (`Rich`) |
| `mobile/lib/app/` | `app.dart` (`App`: boot, language, theme, fx, realm helpers, reminder/rest sync, backup timing, widget, `memo`), `runner.dart` (Cards/Quiz/session/mock runs), `backup.dart` (XUECI1/XUECI0 codes), `native.dart` (method channel), `mastery.dart` |
| `mobile/lib/ui/` | `shell.dart` (MaterialApp, background, tab bar, toasts, back), `home.dart`, `focus.dart` (capsule header, list, menus), `run_view.dart` (cards, questions, summary, mock), `stats.dart`, `soul.dart`, `realm.dart`, `tests.dart` (placement, tribulation, gate ceremony), `splash.dart` (the opening, `Rise`), `settings.dart`, `goal.dart`, `backup_sheet.dart`, `info.dart`, `share.dart`, `fx.dart`, look: `glass.dart`/`theme.dart`/`lens.dart`/`widgets.dart`/`icons.dart`/`sheet.dart`/`word_ui.dart`, `screens.dart` (screen hosts, `wireSheets()`) |
| `mobile/tool/` | `make_assets.py` (needs `npm install --prefix mobile/tool acorn@8.15.0`): `assets/data` (core + per-language words, sealed `s0.bin`/`s-<lang>.bin`) and `assets/i18n`, plus `assets/data/speak.json` from `make_speak.py` (pinyin read from the word list: a fewest-words split, names, 一/不, erhua, apostrophes; keywords per band; it lists problems); refuses public text with a secret word. `make_fonts.py` (font subsets; re-run after new characters; sources in `fonts-src/`, not committed). `cloud_sdk.sh` (Flutter SDK for Claude's cloud sessions) |
| `mobile/android/` | Kotlin (`com.armstrang.xueci`): `MainActivity.kt` (`xueci/native`), `AudioWake.kt`, `NeuralAsr.kt`, `AsrPack.kt`, `VoicePack.kt`, `ArtPack.kt`, `PackDownloads.kt`, `Listen.kt`, `TalkRecording.kt`, `TalkHypotheses.kt`, `OwnVoice.kt`, `DriveSync.kt`, `DriveRotation.kt`, `BackupFile.kt`, `BackupInbox.kt`, `Donate.kt`, `Reminder.kt`, `UiSound.kt`, `Haptics.kt`, `XueciWidget.kt`, `XueciStreakWidget.kt`, `XueciWordWidget.kt`; `assets/legacy.html` (progress move). Pure-JVM JUnit tests in `app/src/test/kotlin/com/armstrang/xueci/` (`XueciStreakWidgetTest`, `XueciWordWidgetTest`, `DriveSyncTest`, `VoicePackTest`) |
| `mobile/test/` | 166 Dart test files (incl. `monkey_test`, `engine_trace_test`, `golden_core_test`, `srs_storage_audit_test`, `secret_test`, `contrast_test`, `screens_test`, `store_test`, `backup_test`, `i18n_test`, `talk_honesty_test`); Kotlin logic scripts in `mobile/test/drive/` and `mobile/test/talk/` (run by `tool/test_android_logic.sh`) |
| `art/` | the icon (Josh, Dec 2026, concept H3: Huhu the tiger cub, 王 on its forehead, in a cream moon with a thin gold ring on seal red `#C63A2F`→`#A62822`; no night variant): `art/icon.html` (drawn by hand in 108 units, composition at 0.8 with the moon centred so it stays in the 66 dp circle), `python3 art/make_icons.py` (Playwright) writes the adaptive, legacy and themed icons (head and ears, eyes and 王 cut out) into `mobile/android`, the Play icon, the badge and `art/icon-preview.png` (look at it); the notification icon `drawable/ic_stat_xueci.xml` is Huhu's head with the eyes and 王 cut out |
| `store/listing.md`, `docs/privacy/` | Play listing text; privacy policy (GitHub Pages) |
| `store/device/` (not committed) | device screenshots: Galaxy S26 1080×2160, Galaxy Tab 1600×2560, OPPO Pad Mini 1680×2520 (+ landscape), ID/EN: `STORE=1 flutter test --no-pub --update-goldens test/store_device_test.dart`, then `python3 art/make_device_bars.py` (status bar) |

In Claude's cloud sessions: `. /opt/flutter-env.sh`, then in `mobile/`: `FLUTTER_ROOT=/opt/flutter dart pub get --offline`,
`flutter analyze --no-pub`, `flutter test --no-pub [--update-goldens]`. No Android SDK here: Kotlin is compiled by CI only.
After a change: `python3 mobile/tool/make_assets.py` (if `content/` changed) → analyze → tests → look at the screenshots.

## Rules

- **Progress keys never change** (users' data): `mm_stats`, `mm_lang`, `hsk16_ui`, `hsk16_theme`, `hsk16_known`, `xc_mem`,
  `xc_log`, `xc_logA`, `xc_goal`, `xc_w`, `xc_fit`, `xc_onb`, `xc_lvl` (+ `th`, `pt`, `gate`, `gs`, `stab`, `hist`),
  `xc_rem`, `xc_tests`, `xc_rest`, `xc_game`, `xc_amb`, `xc_note`, `xc_schema`, `xc_days`, `xc_bk`, `xc_res`, `xc_fx`,
  `xc_fxd`, `xc_mock`, `xc_legacy`, `xc_dn`, `xc_spk` (v1.4: HSKK — `n` where each list's walk stands, `c` counts, `m` mocks), `xc_gram` (v1.6: grammar point id → [d, s, t, n, right], FSRS with the learner's parameters; in backup codes as `gram`); `xc_rw` (Dec 2026 rewards: `g` earned, `u` unit seals, `t` title worn, `p` waiting for the sheet, `c` charms, `f` failed breakthroughs; backup `rw`), `xc_ear` (Sharp Ear: `p` pair → days right, `w` own confusions; backup `ear`), `note['tp']` (Tone Pairs tally; backup `tp`), `xc_wrap` (weekly look-back rows by Monday's day, `seen`; backup `wrap`); `xc_sim`, `xc_simr` (simulations half-way and lately finished, this phone only); Android SharedPreferences `reminder`, `widget`. Schema `xc_schema` = 4; a data format
  change = a new migration + schema + a test in `store_test`; migrations never delete keys.
- **Saving progress without re-encoding** (v2.0.7): `xc_log`/`xc_logA`, `xc_mem` and `mm_stats` are written with
  `encodeLog`/`encodeMem`/`encodeNumRows` (`engine/model.dart`), which reuse each entry's JSON and must give exactly
  `jsJson` of the whole value (`model_enc_test`). A new field on `Mem` must also go into `_MemEnc` (its copy and
  `same`), or a change to only that field would not be saved. `Store.predecode` parses the big keys on an isolate at
  boot; `get` hands each out once.
- **Moving progress from the earlier version** (first start): `App.boot` asks `Native.legacy()` when the store has no
  `xc_schema`; `MainActivity` opens a hidden WebView on the old origin `https://appassets.androidplatform.net`
  (`assets/legacy.html`) and returns its IndexedDB `xueci/kv` (or localStorage). On failure (8 s) it answers `!`,
  `xc_legacy` = 1 and the next start tries again (adopting the old data while fewer than 30 words were practised).
  **Never delete that WebView data or change the origin.**
- **The secret** (Josh: HSK 7–9 must be a real surprise): before the gate nothing may hint at more — no realm after 飞升,
  no help/glossary rows about it, no 译 strike, nothing in CHANGELOG, README, listing or privacy policy. Secret words:
  真仙 玄仙 大罗 仙门 'HSK 7' 'HSK 8' 'HSK 9' '7–9' '7-9' xiānmén zhēnxiān xuánxiān dàluó. Text that names them goes in a
  seal block; `make_assets.py` seals it (deflate + xoshiro128** keystream seeded by SHA-256 of `'天外有天|'` + all HSK 6
  hanzi + `'|'` + file name; each file starts with a short readable header and a zero byte). `secret_test` enforces it.
- **App text sounds human** (Josh, Oct 2026: "masih sangat AI"): short sentences, "kamu", concrete words; no stacked
  colons, no "model memori/klaim/ulangan berjarak" jargon; say what to do, not how the algorithm works. Indonesian first.
- **Our own look, never another app's** (Josh, Dec 2026, so "Huhu Chinese" stays clearly distinct): never name
  another language-learning app in code, comments, notes, commit messages, the listing, keywords or ads (no
  "X-style", no "an X alternative"); never add their signatures: an owl, XP, hearts/lives, leagues, or bright green
  as the brand colour (the icon, store graphics, the main accent). The jade themes `giok`/`giokm` are fine: one theme
  among seven, not the brand.
- **Package & APK signing** (every agent follows this): package **`com.armstrang.xueci`** never changes. `versionCode`:
  release 2000 + run, alphas 1900 + run, Play test bundles 2120 + run (all above 2.0.9 = 2112). No key ever goes in the repo. APKs on GitHub (release and alpha) are
  signed **only in GitHub Actions** with the sideload key from secrets `XC_SIGN_*` (created once by
  `make-sideload-key.yml`; never reuse the retired public `keystore/xueci.jks` in git history, and never replace the
  sideload key unless Josh says so). Play bundles use the upload key (`XC_UPLOAD_*` when `XC_PLAY=1`); Google Play
  re-signs with Play App Signing. Never change `signingConfigs` in `mobile/android/app/build.gradle.kts`, the signing
  steps in `flutter.yml`/`build-apk.yml`/`play-test.yml`/`make-sideload-key.yml`, or `.github/aab-public.pem`, and never
  commit a keystore, password or token. Sideload certificate SHA-1 (public; Josh wants it noted and never changed):
  `35:44:E5:71:B0:B4:7F:82:F2:DD:C1:FF:B0:EF:56:B7:C6:D4:75:AD`. Local builds use a debug key and fail Drive sync; never share
  them.
- Privacy policy (`docs/privacy/index.html`, ID + EN in full, a summary in TH + VI): update it whenever data behaviour or permissions change, also when
  a Google library brings them (look at the merged manifest of a built APK: the Billing Library sends Google its own logs and is asked 8 s after every
  start; Asset Delivery adds foreground-service permissions). A new thing kept on the phone gets a line in its list. The help topic *Backup & privacy*
  (`content/i18n`), `store/listing.md` (Data safety) and `mobile/assets/legal/licenses.txt` + `NOTICE` must say the same. Terms of
  service: `docs/terms/index.html` (ID + EN; Josh declared **trader** status on Play, Nov 2026, so each app links its
  terms; Play shows his contact details, the app and the sites still only GitHub Issues). Contact
  is GitHub Issues only — never publish an email. About never says who wrote the meanings/examples (README does).
  "by Armstrang" only in About. About → Licences shows `mobile/assets/legal/licenses.txt` (hsk30 MIT + the fonts' OFL):
  keep it when fonts or data sources change.
- **Commit author** (Josh, Dec 2026): commits on `main` are authored *and* committed as
  `Sultan Jorgi <32195239+armstrang@users.noreply.github.com>` (`git -c user.name=… -c user.email=… commit`, or
  `GIT_AUTHOR_*`/`GIT_COMMITTER_*`); the AI that helped goes in a `Co-Authored-By:` line.
- `CHANGELOG.md` is in English; the `## vX.Y` section is the release text. Latest released: **v2.0.9** (18 Dec 2026);
  `main` holds **`2.1.0+2000`** (unreleased). Write the release section last after the final fix, check
  `git log <last tag>..` so every user-visible change is included, and bump `mobile/pubspec.yaml` `version` per release.

## Look and motion (Josh notices)

- **Flat design (27 Dec 2026, Josh: "terapkan semua yang sudah kita rancang") — the look of every screen; it wins over any older note
  below.** The reasons, mocks and exact colours are in the Project docs `claude/huhu-dna-desain.md`, `huhu-desain-ux-26des.md`,
  `huhu-peta-bab-bangunan.md`, `huhu-halaman-bab.md` and `huhu-audit-desain-27des.md` (that last one wins where they differ).
  - **Eight rules**: flat scenery (no shadow, gradient on a thing, 3D, mist, texture); one ground colour a world on every screen
    (HSK red `A8341F`, green in the jade themes; BCT blue `234F8C`); one main thing a screen on the ground: a big title, one
    cream button, the second beside it 75 : 25; a paper sheet (radius 24) with white cards (18) for the rest; two-tone icons
    in four pigments, no hanzi in them; few words; Huhu Laoshi speaks (that order of the name); motion only from things in the scenery.
  - **Seven screen shapes**: A whole scenery (Home, Chapter Map, Soul Sea, word city, welcome, opening); B ground on top
    (`ScenePage(ground:)`, `CalmPage` + a `GroundPart` first: Tests, Speaking, Laoshi, Statistics, openings, every result);
    C question (sky, low hills, answers on paper, feedback = a white sheet); D list (short sky, paper); E bottom sheet
    (`SheetBody(icon:, sub:)`, the same picture as the button that opened it); F speaking (`SpeakGround`: the ground at the
    bottom with the 88 dp cream mic, `sky.open`); G exam paper (ground head, plain paper, no scenery).
  - **Files**: `flat_pal.dart` `FlatPal` (each theme's sky, sun, hills, town, grounds; `cream`; `pale()` behind questions),
    `flat.dart` (`FlatIcon`, `FlatMark` = the icon for a row's `han`, `flatOf`, `ridge`, `groundWave`, `horizon`, `drawPlace`,
    `placeCols`), `flat_shapes.g.dart` (from `python3 tool/make_flat.py`, sources `tool/flat/{shapes,extra,places}.py`),
    `calm_kit.dart` (`ScenePage`, `CalmPage`, `Ground`, `GroundZone`, `SkySay(seal:)`, `TwoBtn`, `CutBar`, `RealmMark`,
    `CalmList`/`CalmRow`, `SpeakGround`, `LaoshiAdvice`), `home_scene.dart` (Home: sun = the word orb, hills, the road with the
    chapters' stones, the bubble "I'm Huhu Laoshi"), `syllabus_scroll.dart` (the Chapter Map: 13 buildings, one a chapter),
    texts `app/flat_i18n.dart` (`app.flat`, 4 languages). On the ground read `Th.pal(context)` inside a `GroundZone`: white words.
  - **Themes** = colour (red, jade) + time (by itself, light, dark) + "black when it is dark"; keys in `themes`/`themeOf`
    (app.dart). By itself: phone dark → night, else by the hour. The accent is `p.sky.primary`; chosen things `p.pick`/`p.onPick`.
  - **Right and wrong**: green + tick + "Benar", red + cross + "Pilihanmu" (`OptBtn` `_Mark`), never colour alone, no 对/错 seal. 好 =
    a flat seal, cream on the ground. Progress has the ground's colour, the skills the colour of their icon. Delete buttons are white with red words.
  - **Contrast** ≥ 4.5 : 1 in every theme (`contrast_test`, `practice_screens_test`), touch ≥ 48, words ≥ 14 except the tab bar and
    small captions, scenery is not read by TalkBack, 360×680 and 160 % text fit, a phone lying down = scenery left and ground right.
  - **One way for each thing** (audit fixes, 27 Dec 2026, shots `flat_fix_test` → `goldens/ff-*`): an answer is marked by `AnsMark` (`ui/ans_mark.dart`:
    word + disc) everywhere, also in lessons, Sharp Ear and BCT; mastery is one colour in three depths (`band`, `levelColor`); what is chosen is
    `p.pick`/`p.onPick`, never a fill of `th.acc`; a listening button is one solid disc; Speaking HSK and BCT share `StartGround` and
    `SampleCard` (hskk.dart; a plain start button there: a microphone stands only where it listens, Josh 28 Dec 2026, and no sentence of the
    next task under the kinds); a card's back is `CardFace`. `sky.under` keeps the hills under a question's words. `TwoBtn`: when the
    second label would squeeze the first, it goes under it as a link.
  - **A phone lying down**: a `ScenePage` with a ground splits (scenery and ground left, paper right), Home's tab bar stays at the left, and the
    tab bar never stands on content: a new tab page goes into `lowClipScreens` (shell.dart).
  - **One of each piece** (second audit and polish, 27 Dec 2026; before writing a new widget look here): steps = `Steps` / `Steps.of` (kit.dart); a
    button that waits = `wait:` on `GoBtn`/`LMain` or a null `onTap` (`BtnFace`: own colours, never opacity); pick one of a few = `PickRow` in a
    `CalmList`, two to four short ones = `SegPill`; words in a row = `WordPills`; a verdict after listening = `HearVerdict` over the button;
    a listening button = `PlayDisc` (104); words on the painting with the hills stepping down = `HillsUnder`; a question before leaving = `askStop`;
    a page split on a phone lying down = `LowHalves`. Cards have 16 at both sides, icons 30 wide at 14, words after them at 56
    (`CalmRow.words`); a row of its own kind says where its words start (`RowEdge` or `RowAt`), so the line under it starts there too. Group names
    stand outside the card (`CalmH`, `QuietLine`: 6 from its edge), also in Settings. Chinese pieces in a `Wrap` go through `gluePieces` (a
    closing mark never starts a line). A pane narrower than the screen gets its own `MediaQuery` width, or `TwoBtn` measures wrong.
    Corners: small boxes 14, cards 18, sheets and question cards 24, pills 999. All words of one `SegPill` have one size (the longest decides).
    Full or short of an exam = "Lengkap" / "Pendek" beside the main button. A learner with nothing yet gets a way to begin, not an empty chart
    (`LaoshiAction.path` opens Home's lesson, Koleksi shows `flat.firstOnes`, an empty look back has a button).
  - **Buttons**: `GoBtn` (the main one), `TwoBtn` (main + second), `Tonal` (a quiet one in a card), `QuietLink` (words only), `DangerBtn` (white, red
    words). `MainBtn`, `GhostBtn` and `LSecond` are gone; an icon in a button only for the microphone and the lock. `askStop(...)` returns whether to leave.
  - **More pieces**: `WordTip` (a word's bubble, meaning never cut; the orb's is `OrbTip`, drawn over the badges), `TalkHead` (Daily talk, Bicara
    BCT), `KindGrid` (quiz kinds, HSK and BCT), `_Closed` + `BreakParts` (a test that is not open: why, and the way on). A width is measured
    with `textWidth`/`textFits`/`wholeScale` (they add the page's letter spacing: `asDrawn`), never with a bare `TextPainter`.
  - **Talking a problem over** (`laoshi_counsel_sheet.dart`, texts `app/laoshi_counsel.dart`): three pages, back goes one page at a time. It says a
    number only when it was measured (`sinceLast().recall` is already a percentage). A plan of three days = `note['lh']['cp']`.
  - A paper stands in its own world (`startPaper` sets HSK or BCT). A phone lying down: the Soul Sea's element and the city's building are a ground
    card at the top of the right half.
  - `FloatTitle` is there or not there (56 scrolled), never half faded.
  - **Swiping between tabs** (`stage.dart`): `_unswipe()` is the one way back to rest; `pagerPos` (−1 = nobody holds the pages) also moves the
    tab bar's lens. **Notes** (`ToastHost`): on the sky on Home and the Chapter Map, over the head in a round, under the title on other pages with
    a tab bar's room; a page pushed over the shell has a host of its own (`at:`). Tests: `audit_27des_test`.
  - **Learning content stays as it is** (Josh: "jangan sampai merusak konten belajarnya"): the word list's layout, the story
    pictures and medals are not redrawn. To prove assets are the same, build both with
    `PYTHONHASHSEED=0 python3 tool/make_assets.py` (grammar pools come out in another order otherwise).
  - **Outside the app's pages**: `share.dart` (`drawCard` by day with Huhu on the sun, `drawRecap` by night) and the widgets
    (`widget_sky.dart` → `widget_sky_*` for the wide one, `widget_sun_*` for the square ones, both ≤ 640 px; colours in
    `values(-night)/colors.xml`). `XueciWidget.picture(c, kind)` loads them, also for the streak widget.
  - **Shots**: `flat_screens_test` → `goldens/fl-*`, `flat_sheets_test` → `sh-*`, `flat_speak_test` → `sp-*` (light, dark, 360×680 vi, jade at
    160 %, lying down, tablet).
- **The land carries the pages (Josh, 28 Dec 2026: the HSK ↔ BCT change is "top tier", he wants that everywhere, only quicker)**: `land.dart`
  (shapes), `MoveLook.edge/bands/groundDst/seed/fill` (motion.dart), `land_route.dart` (pages pushed over the shell). A wave in two flat colours
  (near hill, world's ground) runs along the edge of whatever arrives; the painting behind stands still while the pages pass over it.
  - Tab to tab = that wave from the side, ≈0.3 s; a swipe holds the same edge and it bends towards the finger; the Soul Sea (and the word city)
    opens as a round shore out of its seal and drains back into it; past the first or last screen the page stretches a little.
  - A page grows out of what was tapped: the button's own picture opens first (`seed`), then the page is seen in it; closing goes back into it.
    No button behind it = it comes up like the ground. Held by the left edge = the same wave, the page under it comes in from the left.
  - A move can turn round anywhere (`turned`, `_rev`): the edge goes back from where it is, nothing jumps.
  - Every button goes a shade deeper while held (`_Dip`), rows over their whole width (`Press(wash: true)`: rows without a paper of their own);
    a quick tap still dips once (a push on the spring). Light motion = fades only.
  - **Inside a page (`turn.dart`, Josh: "page yang di dalam banget juga")**: what changes in place (the next question, a tab's content, a level) goes
    in `PageTurn(id:, at:, row:, part:)`: sideways by its place, upwards when `part` changes, still when the place is the same. What leaves is a
    picture, so only one of the two is ever alive (one key, one field, one clock). `Trail(k:)` = answers a breath behind each other; `Glide(id:,
    when:)` = a piece whose place changes while its page stays (the two answers left after a miss); `ComeUp` = the sheet after an answer. A page
    inside a screen (Laoshi, statistics, a grammar point, paper sections, tests) = `ZoomSwap(name:, depth:)` round the state's `_shown`. Never
    switch a page's content with a bare `setState`, and don't add a new `AnimatedSwitcher` for a page: a small text may keep `fadeSwap`.
  - A row of a list that opens something = `Press(wash: true)`. What moves by itself on a page (`SegPill`, `Steps`) has its own `RepaintBoundary`.
  - `turn_test`; `FILM=1 flutter test --update-goldens test/deep_film_test.dart` → `goldens/dv-*`.
  - `land_motion_test`, `motion_steps_test` (no frame steps > 75 dp at 60 Hz); `FILM=1 flutter test --update-goldens test/motion_film_test.dart`
    writes every move as frames (`goldens/mv-*`): look at them after a change. The long HSK ↔ BCT wall stays only there.
- **Under the look (v14)**:
  - `sky.dart` `PaintedSky`/`SkyPainter`: the flat scenery behind every page; one global `sky` (`SkyCtl`): `m` (`modeOf(screen)`),
    `world` (HSK ↔ BCT), `rise` (opening), `open` (height of the ground on speaking pages), `bareOf` (pages whose words stand where
    the sun would be), `gate`, `gating`. `Pal.skyInk()` for words on it (`SkyZone`, `PaleSky`).
  - `motion.dart`: SwiftUI-style springs `Spr(response, damping)` (tokens pin pout snap glide bounce lens sheet zoom
    close soft world flip calm), `springTo`, `SpringValue` (a global spring with its own ticker), `rubber`, `ss`,
    `TapOrigin`; light motion (`calmOf`: remove animations or effects low) = short calm springs or fades. Springs
    started outside a frame need several short pumps in tests (`settle()` in `v14_test`).
  - `stage.dart` `ScreenStage` (in the shell): swipe between tab roots (rubber ends; `NoPager` marks areas that keep
    their own drags), slide on a tab tap (a jump of more than one starts half-way, only the two pages move), pages
    zoom out of the tapped control (`TapOrigin`) and back, edge swipe ≤30 dp goes back; one `GlobalKey` per screen.
  - `orb.dart` `WordOrb`: the trackball word orb (Home and Soul Sea; momentum, slow turn that comes back, sleeps when idle; the Soul
    Sea's shows a word tip that turns with it). `flight.dart`: Home's orb flies into the Soul Sea (`Flight.orbToSoul`), words that
    grew fly into the seal (`SealFlight`).
  - `world_shift.dart`: HSK ↔ BCT. BCT world: `bct_tower.dart` (the rank tower on BCT Home, five floors 实习→董事 lit by
    `BctRankInfo.prog`; the rank's name opens `openRankPath`; `BctGain` = the "+n" chip; the seal beside the tab bar runs
    `TowerMorph` into the city), `word_city.dart` (one building per topic, one window per word, always the same window; tap =
    nearest window ≤20 dp, hold 300 ms and slide = walk the windows; "practise this building" = `app.bctPendingTopic`; own
    ticker, ≤30 fps, asleep 12 s after the last touch), `niaga.dart` (abacus and ledger, sheets opened from the city; all from
    `xc_bct` and the rank, nothing new is stored), Bicara BCT (`talk.dart`: patience bar, bubbles, hint chips, good-step chips).
  - `sheet.dart`: spring sheets (drag down, rubber up, `SheetOpen`, `SheetStagger`). `focus.dart`: `Capsule` (back, title 24,
    pills), `FoldTitle` + `FloatTitle`. `splash.dart`: the opening: the sun comes up behind the hills, "Huhu Chinese",
    MANDARIN, the seal 学词 lands, its ink flies into the orb and Home opens from it; short after the first start of the day
    (`note['spd']`). Settings › Help › "Play the opening" (`splashReplay`).
  - Fonts (`tool/make_v14_fonts.py`): the interface is **Hanken Grotesk** 300–800 (`F.ui = 'Hanken'`; no ǖǘǚǜ → Noto Sans SC,
    the prime ′ → `Signs`), `F.brush` (Ma Shan Zheng subset, seals only: the script lists its characters), `F.news` (a marker
    for titles: Hanken two weights heavier). Sizes 12/14/16/17/20/25/35 (`F.snap`; `raw: true` to keep another).
  - `gate_rite.dart`: the sealed ceremony (texts in seal blocks, door characters from `app.sealedX`). `v14_test.dart` = springs,
    gestures, flights, every theme into `test/v14/` (not committed).
  - Older rounds and their reasons: `docs/history/look-and-motion.md` (motion, back targets, frame meter, `SealHop`, haptics still hold;
    its looks do not).
- **Less at once (Josh, 22 Dec 2026, mockups "sebelum/sesudah")**: one number in one place, one main button a card,
  the rest behind a tap. Don't add these back:
  - Home: `_MapHead` = the Chapter Map button as the Today card's head, card-wide (`MapInk` per `SkyPal`: three colours
    that drift with `qiT`, a light every 8 s, a three-stroke arrow in its own colour; words ≥ 4.5:1 on all three; still
    with light effects or remove animations). Gone: the 初中后圆 strip, the HSK chip, the 2′ button, the orb's label, the 初期 seal, the Peta Bab note. The goal is quiet text at the right.
  - Chapter page (`_HskChapterPage`): the six stages as one bar + the stage in words; tabs Dialog · Kosakata n · Tata
    Bahasa n, each with its own practice row (`_trainRow`; the bottom bar holds only the lesson); the dialogue as bubbles;
    Latihan bicara under the dialogue, one row with a lock until 仿.
  - Soul Sea: dial, `ElPanel` (no texts, no Laoshi button), `SoulProgress` (realm.dart: `RealmBar` + `SkillBars` + a test
    when one is open + statistics), Koleksi/Kilas balik. `Journey` and `PathCard` are gone.
  - Koleksi: the newest rewards, the three nearest (one per kind of effort), then a sheet per group.
  - Ujian: "56%" only in the ring; the paper's size beside it. Realm sheet: name, path (tap a realm for its story), one
    bar, one piece of advice. (The word list was redrawn on 28 Dec 2026, see *Word list and word colours*.)
- **Seven screens redrawn (Josh, 22 Dec 2026: "saya suka perbaikan ini, implementasikan semaksimal mungkin")**: texts in
  `app/calm_i18n.dart` (`app.calm`), shots `redesign_test` (`rd-*`: light, dark, 360×680, 160 % text; look at them).
  - Quiz/Cards/session while running (`_live()` in run_view): no tab bar, `_LiveHead` (✕, segments, count, tune), feedback in
    one sheet at the bottom. Kenali has a fast mode (Josh, 30 Dec 2026: `FastBtn` » in the head, `FastNext`, `app.quizFast`, ui key `qf`, also in
    BCT): on after 350 ms, after a miss 1.2 s, no sheet; the normal look stays as it is. A right answer goes on after 1.5 s (`_AutoNext`; a touch holds it; `app.quizAuto`, ui key `qa`,
    Settings switch; `quizAutoOn` is false in all tests through `test/flutter_test_config.dart`). Toasts go to the top there.
  - Chapter Map: level row, `HandScroll` filling the room, `_ChapterCard` with one button; 你 is `MePill`. No `MeRow`,
    phase strip or mascot. HSKK: `_LevelPill`, three modes, one `_MicCard`.
  - BCT Home: `BctLevelSwitch` (A | B) beside HSK | BCT; `app.setBctBook` keeps it (ui key `bb`).
  - Laoshi: `app/laoshi_coach.dart` (`LaoshiCoach`: `find` = a cause (tone, initial, final, shape) behind ≥5 wrong answers of
    7/14/30 days, ≥2 with a pair; `plan` 5/10/20 min; one round = `Run.coach`; `finish` measures before/after: solved =
    ≥80 % over two days, no gain after two days = the other way of asking). Notes in `note['lh']` (`tr` tracks, `no`
    dismissed 14 days, `ok` solved, `mn` minutes), this phone only. Too little data = it says so, never a guess. Pages in
    `ui/laoshi.dart` + `laoshi_pages.dart`; `laoshi_coach_test`.
  - Statistics (`StatsView` main/more/data in stats.dart): today's reviews and one button, three numbers, levels; history and
    word map on one page, deleting on another. Study goal: the result first and live; amount, reminder and rest days fold.
  - **Audit 23 Dec 2026 (Josh: "kerjakan semuanya 1-15")**: `ui/live.dart` is the one frame of a round (`LiveFrame`,
    `LiveHead`, `LiveFit`, `LiveSheet`, `AutoNext`, `PaperLight`): HSK quiz, BCT quiz and cards (on Home), grammar practice.
    Rounds inside another screen set `liveIn` through `syncLive` (no tab bar, painting low and bare). `askLeave` before a
    round with answers is left. `lowRoom` = a phone lying down: two panes (quiz, Chapter Map). `SkyCtl.bareOf` lists the
    screens whose words stand where the sun, moon and cranes would be: add a new text-heavy screen there.
  - **One brain for advice (Josh, 23 Dec 2026)**: `LaoshiCoach.plan` weighs `CoachPart`s (`weight`) and keeps ≤3 (≤2 at
    5 min): `cause`, `weak` (`simWeak`; rests by `note['wk']`, shared with the day's session; none for listening without
    a voice), `due` (always keeps a place), and one page at most, opened after the round: `step` (agreed on in Tanya
    Laoshi) > `revisit` > `missed` (`ReviewQueue`, incl. Tiru lines under 80) / `gram` (`gramOf`: ≥4 answers, half wrong) /
    `lesson` (light in the last 14 days before the exam). An exam ≤30/≤90 days away adds weight. The words are in
    `coachPartText`; `AdviceList` (realm sheet, look back) shows the same parts, `LM.advice` only when he has none. Not
    yet: learning from which advice helped (needs real use). `LaoshiSign` + the lit glass ball
    (`LaoshiOrbAura`) mark Home's orb as his: don't remove the sign again.
  - **Audit 23 Dec 2026, 1–8 and 10 (Josh)**: back from what opens at the end of Laoshi's round leads to him (`App.go`:
    `from`). A weak kind asks only words already met (`_weakItems`, `bctMet`). `dayOff` = the exam's day or a rest day: one
    light part and the head says why; "Aku kuat" (`fresh`) gives the usual amount. `ReviewQueue.nextChapter` puts HSK
    before BCT. BCT has `bctPlan` (cause, `bctWeak` from the 101/102 papers, missed module questions, the steps; the BCT
    exam's date), each part opens on its own (`openCoachPart`, `bctPendingWeak`, rests by `note['lh']['wkb']`). A phone
    lying down shows Home and BCT Home in two panes (`LowPanes`); the old phone Home (`PlanCard`, `RealmRow`,
    `StudyRow`…) is deleted, don't bring it back. Left open by Josh: the 20-minute round's length, the cut 回 line, the tour.
  - Laoshi: `dt` = today's practice done; `restsToday` keeps a pair for tomorrow; a solved or dismissed cause counts only
    mistakes made after that day. BCT has the same coach (`bct: true`, keys `trb okb nob dtb`) from `xc_bctl`
    (`BProg.log`/`note`, the last 400 quiz and card-check answers, this phone only, cleared with the answer history);
    its round runs on the BCT study screen (`app.bctPendingCoach`). `BctEngine.buildQuestion` puts one look-alike or
    other-tone word among the choices. BCT Home's card = the words of the module it names (`_startModule`).
  - Never write "FSRS" where users read it: "jadwal ulangan" / "reviews".
- **Polished screens (Josh, 23 Dec 2026: "saya suka dna nya", "kita kerjakan semua"; mocks and rules in the Project doc
  `claude/huhu-mock-poles-layar.md`)**: one big thing on the painting, one paper list under it, one button at rest on the
  bottom edge, a quiet link for the second way. Text sizes 14/16/17/20/25/35 (`F.snap`). New texts: `app/dna_i18n.dart`
  (`app.dna`, 4 languages). Shots: `test/dna_test.dart` → `test/goldens/dna-*` (light, dark, 360×680, giok at 160 %: look at them).
  - Pieces in `ui/calm_kit.dart`: `CalmPage`, `BottomRoom`, `BottomAct`, `SkyBlock` (words on the painting; a paper of
    their own where the sky is dark over a light page), `SkySay`, `HuhuSays`, `CalmList`/`CalmRow`/`CalmH`, `ScoreHero`,
    `CutBar`, `PartRow`, `LaoshiAdvice`. **Every result keeps Laoshi's advice** (Josh): simulations, BCT, HSKK, talk,
    Sharp Ear, grammar, placement. Wrong ones again: `paperRedo` / `Runner.mockRedo` (never saved as a result).
  - Lesson stages: `StageView`/`StageHead`, a reason per missed question. Quiz: `LiveFit.near`, the prompt at the left just
    above its answers. Speaking screens without a microphone or recognizer: `ui/speech_setup.dart` (`SpeechGate`).
  - Laoshi (`laoshi_stages.dart`): mirror (weakest skill largest, the mixed-up pair), words often missed, tools in three
    groups with one pick on top, `_ready` = days, the level to finish first, three steps (HSK and BCT).
  - Statistics: `StatsView` main / more (`StudyHistory` in stats_adv.dart) / words / data. Look back = one page. Grammar:
    `ui/gram_kit.dart` (`GramHan`, `GramExample`, `GramWarn`, `GramList`, `StrengthDots`); the levels stand
    in one row. Chapter and BCT module pages = `_StudyPage` on the painting. The scroll names only the chosen chapter and the next.
  - Home: a new learner sees one way in and the test as a row; large text (`homeBig`) = no greeting, a small orb, no goal
    line, four plain tiles. Breakthrough: `_BreakHero` (realm → next, one bar to 80 %), a failed one shows how little is
    missing. The tour and "what's new" are told by Huhu's badges. Themes = one sliding row.
  - 23 Dec 2026, mocks s1–s4: Settings = a page (route `settings`, no tab bar): `_SetGroup`/`_SetRow`, one row a choice; what needs room
    opens a sheet (voice, effects, haptics, guides, legal); group names stay inside the paper (the painting does not scroll).
    True-or-false in a paper's result = picture + words (`fits`/`fitsNot`). Home's review line = one line, no chapter name.
  - **Whole-app design audit, 23 Dec 2026 (mocks a1–a4, Josh: "kerjakan sekarang")**; shots `test/openings_test.dart` → `goldens/au-*`:
    - Lesson stages: `RestPage` (top scrolls, button rests at the bottom), `StageView(slim:)`; `StagePath` is gone (the step names open from
      the head's bar). `ui/lesson/say_line.dart` (`SayLine`, `SayScore`, `MicBar`, `sayAgain`) is the one way a line is said, in Tiru and
      Latihan bicara. The chapter end has only a back button; BCT modules never promise a seal.
    - **Every exam opens alike**: `CalmPage` + `SkySay("n soal / sekitar m menit")` + `CalmList` of its parts + `QuietLine`s + `BottomAct`
      (HSKK, `paper.dart` `_intro`/`_secIntro`, `mock_view`, placement, breakthrough `_opening`, Sharp Ear). Full/short is the link under the
      button. The rule "leaving after 10 questions still counts" stays written. No explaining paragraphs back.
    - Chapter and BCT module words: `WordRows` (one list, the first one open); the open tab's practice is always the link under the button.
      `StatsView.data` = back up and delete only (each asks in a sheet); `StatsView.notes` = the other numbers, from Study history.
    - Alike in HSK and BCT: `CardAnswers`, `OopsBtn`, `askStyle`; `BctLevelSwitch(book:, onPick:)` is the only A | B picker (not in the word
      list). Home's toasts stand under the world switch (`toastOnSky`). `StageBox` is gone: `RealmBar`.
  - **No empty question pages (Josh, 23 Dec 2026: "menyisakan ruang kosong banyak banget", "kerjakan semua")**; shots
    `test/room_test.dart` → `goldens/rm-*`. `ui/answer_room.dart` fills every page with one question: `AskPage` (answers rest at
    the bottom as tall as the page allows, the question in the middle of what is above), `AnsRoom` (the height of one answer;
    `OptBtn`, `Choices`, `MatchBox`, `HearTile` and the paper's choices read it), `roomy` (large pieces and a tall line in
    `OrderPad`, `PiecesBox`, dictation), `FillPage` (a card takes what its buttons leave; side by side on a phone lying down).
    A new question goes through `LiveFit(rows:, tile:, keep:)` or `_QPage` (tests.dart); a listening button is 104 dp. Read
    `AnsRoom` from a context inside the page (a `Builder`), not from the State. The head of a test is written in the sky's ink.
  - **Learning by seeing (Josh, 23 Dec 2026: "belajar dan memahami dengan cara melihat", "maksimalkan di silabus")**: every HSK 1–6
    chapter is told in pictures. **How to change or add one: `docs/story-pictures.md`** (drawings `mobile/tool/artlib/story/`, tool
    `mobile/tool/story_pics.py`: `sheet`, `marks`, `pieces`, `check`). Pictures belong to the chapters, not to single words (some words
    with a picture and some without looked bad, so card backs, the peek and the revisit's word list show none). **The characters take
    turns** (Josh: "benar-benar pas, gantian, atau berdua atau bertiga, adegannya sangat murni"): one to three in a picture, only who
    the scene needs, never a group lined up; over a level the whole fixed cast is seen.
    Data in `content/lesson`: ≥2 `see:` questions, 3 `patpic:` phrases, and `mark:` lines, which only `story_pics.py marks` writes (from
    `at()` in the drawings). `make_lesson.py` refuses a chapter with half a set and writes `pics` = the levels whose chapters are all done:
    only those show them (`StoryPics.on`, `ui/lesson/story_pics.dart`; `StoryPics.preview` in tests). All six levels since 24 Dec 2026.
    Screens: chapter page (`StoryDialogue`; the second dialogue under its title, `Lesson.second`, and over the revisit's role play), 识
    (`WordSeen`, the new words before their questions), 听 (one exchange a page, dialogue 1), 法 (`PatternPics`), `QKind.see` in 法 and 懂
    (one card: the picture, the question on the paper under it). **Sound only where it teaches** (Josh): lines and new words are tapped to be
    heard; picture questions and pattern phrases have no speaker.
  - **Chapter Map audit, 24 Dec 2026 (Josh: "Kerjakan semua", 11 findings)**; texts `app/map_i18n.dart` (`app.mapc`), shots `peta_bab_test` → `goldens/pb-*`:
    - The map opens where the learner stands (`lm.baseLevel()`, never `a.level` = the word list's level); `app.mapLv` keeps a level looked at only until
      a tab root is opened. A level above has one button, the change-level test (`app.realmJumpPending` → placement screen): it only raises the realm
      (`lm.placementJump`), waits 14 days (and the weekly test), and never closes for good.
    - 破 / "Tes lewati bab" (`app/chapter_test.dart` `SkipTest`, `ui/chapter_test.dart`): 10 questions from what the chapter or module teaches (7 words,
      3 pattern gaps), four choices, new questions every time, "Tidak tahu", pass 8, the missed ones listed, Laoshi's advice. No bank = no test, never a pass.
    - Seals: learned = filled, skipped or credited = outline (`SealLook`), 好 in gold, 回 = revisit due. The card never says six steps are done when they
      were skipped (`ChapterProgress.learned`).
    - The gate is a card like a chapter (`_pick == _gate`), not a popover. `ui/level_end.dart` `levelEnd()` is the one place that says what comes after the
      last chapter (breakthrough, strengthen, wait, placement); the map and Home's Today card (`ActivePathSnapshot.levelDone`) both use it.
    - BCT: a module's button opens its lesson; its gate is the BCT rank exam, never HSK's test; `computeFiveSkills` counts only its own book's marks.
    - Stage 0: optional, here and at the start; its last page leads to HSK 1 (or the learner's own level); see *First steps*.
  - **Deep audit, 24 Dec 2026 (Josh: "Kerjakan semuanya", 26 findings; list in the Project doc `claude/huhu-audit-peta-bab.md`)**; tests
    `fair_questions_test`, `audit_deep_test`:
    - One right answer: `app/distinct.dart` (`Distinct`) says which options may not stand together: a shared meaning, the same sound, grammar words
      that fit the same gap (`_alike`: add a group there). Lessons, skip tests and grammar gaps all use it; a new question type must too.
    - Content audit, 29 Dec 2026 (`content_audit_test`, over every HSK 1–6 chapter): a gap never shows its own answer (`_hidden`: not twice in the
      line, not in the question above it, a whole word and not a part of one, 算 in 打算); `Distinct._near` = meanings too close to stand together
      (实在 / 其实), `_fitToo` = words that fit the same gap of a lesson, `ChapterQuiz._dropToo` = other places where a dropped word is right.
      Tiles are cut by `LessonLex._cutCost` (`_pair` = what is never cut) and whole clauses stay whole. The grammar gap shows the sentence's meaning,
      and the point's name over it leaves the missing word out (`gramNameOver`). Every order that says the same is right (`app/orders.dart`).
    - 懂 has 7 questions where there is a notice or an email (`pahamMostOf`), else 5: a new question type must not push an old one out unseen.
    - 好 seal = one revisit: its quiz ≥ 80 %, its role ≥ 70 (spoken or typed), the pattern right on a day after the lesson (`LessonMarks.sealLacks`).
      The revisit asks all of it (`ChapterQuiz._revisit`: up to 8 words, the pattern, a line, the reply); a perfect revisit always seals.
    - Review queue: days 1 · 4 · 12, a round = the 8 longest waiting of any chapter (HSK and BCT apart), each question with its own `Lesson`
      (`ChapterQuiz.owner`). With a revisit due too, Home's line opens a sheet with both.
    - New words without a goal: `LM.freeNew` (10 up to 40 reviews a day, none from 90, at least 3 when few wait and the load is under 130).
      `LM.easeNew` is off only in `engine_trace_test`.
    - The change-level test spends its 14 days when finished or left after ten answers. A passed skip test marks only the words it asked.
    - `skyGround` keeps a picture per (mode, bare): two pages of one move must never share a slot.
    - The revisit (`_revisitBody` in `ui/lesson.dart`, Josh: "Setuju"): opening → role (`RoleStep(room:)`) → one quiz (`StageScreen(given:)`) →
      end, on the pages of the stages. The unmarked free-answer step and the five-step bar are gone. Shots `revisit_test` → `goldens/rv-*`.
    - Culture notes (`ui/culture_page.dart`): one page a note (`openNote`) and a list of all (`NotesPage`). No "save" button: they are always there.
  - **Whole-app audit, 24 Dec 2026 (Josh: "Kerjakan semua", 10 findings; Project doc `claude/huhu-audit-menyeluruh.md`)**; `home_words_test` → `goldens/hw-*`:
    - Home's Today card always holds both: the lesson (the big button) and the day's words (`_WordsRow` → `startSession`: due + new, mixed kinds).
      Never let the lesson, the day being done or a rest day hide the other: with the lesson alone 554 of 568 words were overdue after 60 days,
      and a user wrote about it (GitHub issue #16). No minutes beside the lesson's step (they were the words' minutes).
    - Quiz: `qMix` ('x', Campur: `LM.pickType` per word), rounds of 5/10/20/50/100; over 30 `LiveHead` draws one line. A new `qType` user must go
      through `Runner.typeOf`. Handlers that take an item check `_mine(it)` (a tap on a page sliding away).
    - Shadowing = `LiveFrame` + `SayLine`/`SayScore`/`MicBar` (level behind the sliders button); daily talk list = `SegPill` + `CalmList`; Bicara
      BCT = `PickRow`s + one button. `SoftSize` instead of `AnimatedSize`.
    - Play pictures: `store_listing_test` (2 = a chapter in pictures), captions in `art/make_listing.py`. The website still shows 2.0.9: change it
      with the release, since Pages goes live on every push.
  - **Deep audit, evening of 24 Dec 2026 (Josh: "Perbaiki semua sekarang", 9 findings; Project doc `claude/huhu-audit-mendalam-24des.md`)**;
    `deep_audit2_test` → `goldens/bh-*`:
    - A merge never calls `setLevel` (it resets the runner; Drive syncs in the middle of a round): `App.redraw`.
    - Deleting progress goes through `app/deletions.dart` (`note['del']` {level | 'log': [set at, deleted up to]}, backup section `del`,
      the entry set last wins), never `lm.forget` / `clearLog` alone: a sync would bring it back. A file opened by hand takes it back.
    - What leaves a screen from outside (a widget) goes through `app.askBusy` (`askBusyLeave` in screens.dart).
    - BCT Home's button = the module's lesson (`launchSyllabusNextStep` too), `WordsRow` under it = due words of the whole book + new ones of
      the module (`_startDay`, 12). `_long` makes the building smaller so the four tiles stay over the tab bar.
    - Widget PendingIntent codes: 11, 12 realm, 13 streak, 200000+ word (extras do not tell two intents apart).
    - `WrapBook._rows` adds the running week.
  - **Audit and fixes, 26 Dec 2026 (Josh: "Kerjakan semua", 8 findings; Project doc `claude/huhu-audit-26des.md`)**; `audit_26des_test`:
    - Grammar: HSK and BCT each have their own page (Josh: "hsk sendiri, bct sendiri"; YCT is gone, all its patterns are in HSK).
      The book = the world (`app.bctMode`), or `app.gramLink` for a link that names one; it is not saved. The levels stand in one row
      (`_lvRow`), never in a menu, and no page names the other book. 'hsk' = every 3.0 point at its level + the points only
      HSK 2.0 has at their 2.0 level (`GPoint.lvIn`); 'h3' (3.0 alone) stays for chapters and tests. Never show "HSK 2.0/3.0" there.
    - `make_assets.py` ends with two guards that stop the build: `check_pinyin.py` (each hanzi has its syllable, no "?" or double r, `RULES`
      for words with several readings: add a line for a new one) and `check_answers.py` (the right choice is the only longest in ≤ 40 %).
      Wrong pinyin is fixed in its source: `READINGS` in make_speak.py, the rules of sentence_pinyin.py, or the hand-written line.
    - A leave question over a test sets `testHidden` (`HiddenWhileAsked` in live.dart): a stopped clock never shows its question. HSKK in the
      listening phase plays the cut-off question again after "stay". `ReviewQueue.shows` (wireSheets) = which pictures are on the phone.
  - **Audit for beginners and stability, 27 Dec 2026 (Josh: "design, mudah untuk pemula, kestabilan")**; `beginner_reading_test`, `monkey_test`,
    `swipe_tap_test`, `sheet_touch_test`, `trouble_test`:
    - **Pinyin, two readers and one judge (28 Dec 2026)**: the texts in `content/` carry pinyin written by hand or by the generators; the app reads what
      has none (`HanReader`). `check_pinyin.py` has the last word on the first kind: a reading that hangs on the words around it (过 guo after a verb, 请假
      jià, A不A bu, 第一 yī, 大一号 yí, 还书 huán) is a line of `RULES`, checked in about 27,000 lines of the built data, and `repair()` applies it at the end of
      make_speak, make_dikte and sentence_pinyin. `reading_truth_test` holds `HanReader` against the 13,500 sentences whose pinyin is known; its
      ceilings (`most`) only go down (`SHOW=1` lists what differs). `HanReader.others` = the BCT words, `_rareText` = characters the word list lacks.
      A changed word reading (not a sentence's) renames its `w-` clip: silent until recorded (HANDOVER.md, section 5).
    - Pinyin of a line comes from `HanReader` (`app/lesson/reading.dart`, through `LessonLex.pinyinOf` / `pinyinOfPieces`): names first, 一 and 不
      as spoken, a character without a word of its own read from the words that hold it. A new name or rare character goes into `castPinyin`
      or `_more`; a hanzi left in a pinyin line fails the test.
    - Where `pyAid` is `Aid.always` (HSK 1–2, BCT) every sentence, option and tile of a question has its pinyin (`_py`, `_pyEach`, `WithPy`),
      in 识 too since 28 Dec 2026 (only a tone question's word stays bare). 识 asks only words shown in the lesson or met before. HSK 1–2 and BCT never type hanzi in the surprise;
      its meaning is given, and `tileOrders` accepts every order that says the same: time before or after the person, a list's people, and two parts
      swapped only when each is a plain statement about a person (`_tells`, not `_tied`: 先 再 因为 但 吗… keep their order; QA-B1, 29 Dec 2026; the sweep in `lesson_answers_test`).
      Translations at HSK 1–2 write cast names in letters (`lettersFor`, on load; the content files keep the hanzi).
    - `Press` counts one tap a frame. Placed tiles are taken back by value, not by index. A sheet (`sheet.dart`) closes only while its route is on top and
      springs back when a pop is refused. `ui/trouble.dart` = what shows when a page or the start fails (never a blank or red screen).
    - `monkey_test` = seeded random use of the whole app (`FROM`, `MANY`, `STEPS`, `TRAIL=1` prints the way there): run it after a change
      to navigation, sheets or layout.
  - A phone lying down: the tab bar no longer covers content on Tests, HSKK, Statistics, Laoshi, Soul Sea and List (PR #42,
    `landscape_tabs_test`).
- **Surfaces** (`glass.dart`): `Glass`/`Paper` draw flat now: a white (dark: night paper) fill with one hairline, no sheen, glow or shadow;
  the names `GK.*`, `OnSky`, `SkyZone` stay. Blur only behind menus and toasts. `contrast_test` must stay at 0 findings
  (`CDUMP=1` writes the measured images to `test/cdump/`). Locked/unreached things are drawn in ink (`p.soft`), never faded with
  `Opacity` (the test reads them as text).
- **Motion**: transform/opacity only; v14 springs (`Spr`) for anything a finger or a page moves, 200–300 ms
  fades elsewhere; a 1 s morph with staggered entrances was rejected. No light that
  follows the finger, no tilt. Round 2 (Dec 2026): durations are the `MD` tokens in `motion.dart` (`motion(context,
  MD.base)`: tap 120, fast 160, base 220, step 300, slow 420, ceremony 900; leaving ≤ 0.6 × arriving; only a ceremony
  over 600 ms keeps its own number). Content switches inside a page fade through (`fadeThrough` /
  `fadeThroughFlat` with `throughIn` / `throughOut` / `topStack`: the old view out in 90 ms, then the new one in, so
  one card is drawn at a time and nothing is cut in 0 ms); a lesson step moves on the forward axis (`stepAxis`, the
  page goes to the top only after the old step faded). Every `AnimatedSwitcher`
  has a `transitionBuilder` (`fadeSwap` for the plain fade): Flutter's own is keyed by the child, so a child that comes back mid-fade is a
  duplicate key and breaks the page. One-shot entrances use `Enter` (opacity + transform, ≤ 5
  pieces, 60 ms apart). `motion_tokens_test` refuses raw numbers and 0 ms exits. `Press` springs inside its own
  boundary.
- **Keyboard** (round 2, Dec 2026): the shell keeps `resizeToAvoidBottomInset: false` (the sky never jumps);
  `KeyboardRoom` (`ui/keyboard.dart`) shrinks only the screen stage above the keyboard and removes the bottom inset
  inside it, so no screen adds keyboard padding of its own (read `KeyboardRoom.inset` to know whether it is open).
  Fields with a button under them use `scrollPadding: fieldScrollPadding`. The lesson's `AnswerBox` quotes the line
  it answers (`AnswerAsk`) above the field while the keyboard is open (`lesson_keyboard_test`).
- **Smoothness**: blur only on floating layers (tab bar, header capsule, sheets, menus, toasts), grouped with
  `BackdropGroup` + `BackdropFilter.grouped` (σ 16); nothing has a shadow; `paintGlass(rr:)` takes the RRect fast paths. Engine views go through `app.memo(key, f)`
  (kept while `Store.ver` and the minute are unchanged). Clocks redraw themselves, not the app. No `dynamic` in hot loops.
- **Opening**: the system splash is only the background (`splash_none`, `mm_bg`; it fades out in 150 ms), then on a cold start that
  opens on Home the opening above (≈1.8 s, `splashT`, Home's pieces `Rise`); a tap skips; remove animations = a fade. Start tasks
  (welcome, goal sheet) wait for it. Tests set `splashOn = false`.
- Home (`home14.dart`) must fit 360×680 phones and up; tablets use a centred column (≤600 wide). Text follows the
  phone's size (clamped 0.85–1.6; compact chrome uses `Compact`, half-way). Don't add rows to Home without removing
  space elsewhere.
- Tab bar: three tabs **学 Belajar · 说 Bicara · 考 Ujian** (`TabBar2`, `tabOf()`: home, list, card, quiz count as the first)
  plus a separate **Soul Sea seal** (`SoulOrbButton`: the realm's hanzi top to bottom). **It stands on the four places it names and nowhere
  else** (Josh, 28 Dec 2026, `_showTabs`): Home, Speak, Tests, the Soul Sea (word city). A page opened from one of them (list, grammar, cards,
  Laoshi, statistics, Koleksi…) has its way back at the top; its scroll ends at the system bar + 28, not + 98.
- **Word list and word colours (Josh, 28 Dec 2026: "tampilannya masih jelek"; word kinds in colours)**:
  - `ui/word_list.dart`: head like the grammar book (`LevelRow`, ground with "n of m words" + Practise), search with two round switches (meanings,
    not mastered), unit chips, `WordLine` = one line a word (tone colours, meaning, speaker, `StrengthDots`); a tap opens its sentence, mic, writing.
  - `ui/word_kind.dart`: in the grammar book every word has the colour of its kind (`kindInk`: n v a d m f), the pattern's words stand on the
    marker `p.mark`, never in a colour of their own; `KindLegend` over the list and the examples; opened word by word each says its kind.
    Kinds come from `content/grammar/classes.tsv` (word → groups; the official HSK 3.0 list), read per sentence by `mobile/tool/word_class.py`,
    exceptions in `classes_fix.tsv`. A new word in an `e:` line without a class stops the build: add it there; `--show 在` lists how a word is read.
    The field `g` of vocab.json is a machine's guess: never colour anything by it.
  - `Pal.bars(top:)`: the phone's clock and battery take the ink of the sky behind them (`PaintedSky`), not of the paper.
- Gestures: sheets drag down, a card's front swipes (right = know, left = don't; `CardSwipe`), scrolled screens show `FloatTitle`.

## How the app works

- **Words**: fields `l` level · `n` number · `u` unit · `h` hanzi · `p` pinyin · `s` pinyin per character · `z` example
  sentence · `zp` its pinyin (word in `{}`) · `m`/`t` Indonesian meaning/translation · `em`/`et` English · `vm`/`vt`
  Vietnamese · `hm`/`ht` Thai · `f` Zipf frequency · `g` jieba part of speech. Re-run `sentence_pinyin.py` after editing
  any `z` or pinyin. Hand-fixed pinyin: 目的 mùdì, 充分 chōngfèn, 更换 gēnghuàn, 尽力 jìnlì, 牛仔裤 niúzǎikù, 适当 shìdàng,
  水分 shuǐfèn, 挑战 tiǎozhàn, 相册 xiàngcè, 行业 hángyè, 背包 bēibāo. Sentence pinyin reads HSK 1–6 sentences with HSK 1–6
  words only; `NOT_BEFORE` and `FIXED` cover the rest; 的 alone is de, 周一 is yī.
- **Engine `LM`**: FSRS-5 with one state per word (`w`, drives schedule and level) and per skill (`m` meaning, `f`
  form/recall + sentence, `s` sound/tones + listening). Level = round(20·ln(1+S)/ln 121), capped at 13 until `f` and
  `s` were passed. `LM.answer(...)` is the only way answers are recorded. `plan(goal)`, `session()`, `cardDeck()`,
  `quizRound()`, `mockExam()`, `question(d, q)` (look-alike distractors). `optimize()` fits the parameters to the
  learner's reviews (≥100, pulled towards the defaults), at most daily. `modelCheck()` shows predicted vs real recall.
  A fit never asks for more reviews than the defaults (`easeFit`, `loadOf` in fsrs.dart, 28 Dec 2026): slips are no forgetting, and a fit that
  took them for it asked 690 words a day instead of 85; even 1.5 × put the next realm off by months, and who really forgets fast does as well
  with the defaults. Older heavy numbers are held back at the next fit.
  Mastery bands: 0–6 red, 7–13 yellow, 14–20 green; **solid** = level ≥10 + passed `f` and `s`.
- **Runs** (`runner.dart`): Cards, Quiz and the session share one `Run` of items. Cards: "Don't know" / "I know it" →
  adaptive quick check → back side; "I was wrong" undoes an unchecked claim. Quiz types `m`, `f`, `s`, `l`, `c`, `p`
  (typed pinyin: tone numbers or marks, ü as v, same-meaning words accepted), `t` (sentence → translation, multiple
  choice), `mock`. Guided and the Quick exam were removed (Josh); a saved `auto`/`exam` falls back to `m`.
  Wrong items come back 4 items later (max twice). **Sentence-gap help by level** (Josh: beginners give up or cheat;
  change how questions are asked, never the word lists): HSK 1–2 meaning + pinyin, 3–4 meaning, ≥5 the sentence
  alone (`clozeAid` in `run_view.dart`); in practice the help fades as the word gets strong (pinyin off from level 7,
  meaning from 14); tests keep the level's help (placement counts helped gaps as easier, `itemB`); this help keeps
  full credit, *Show translation* = no skill credit; *My choice fits too* (3/day) undoes and marks the pair. After
  misses (<70 % of the last 8), a well-known word comes next (`_ease`, ≤4 per run, not in tests). **2′** on Home =
  six of today's reviews (`quickOf`).
- **Grammar book (v1.6, Josh)**: `app/grammar.dart` (`GBook` loaded at boot, band added by `openBand`; `GProg` =
  `xc_gram`, held = n ≥ 3 and S ≥ 10 d; `GPractice`: `gap` (the point's word blanked, 3 grammar words of the level as
  distractors) and `order` (`lm.pieces`), `run(p)` uses each sentence both ways when few, `review(l)` = mixed;
  `gramFirst` = sentences showing the level's points first, hooked as `lm.grammarFirst` (placement `wo`, mock
  `wo`/`c`/`lj`, tribulation 语)), `ui/grammar.dart` (`GrammarScreen`, route `grammar`, HSK tab; level menu, points by
  category, point page, practice with feedback at once, end). Home `StudyRow` has a 4th tile 语法 (icon = 语). Mock
  advice names the points behind missed sentences (`bk:'gram'`); realm guidance adds `gramAdvice` (third). Advanced
  points show as one level 7 only after the gate (label built at runtime, never written in sources).
- **Syllabus Map** (`app/syllabus.dart`, `ui/syllabus_screen.dart`; marks in `note['sy']`, in backups): chapters built
  from `syllabus_core.g.dart` (`mobile/tool/make_syllabus_core.py`, needs jieba: core words = level words the chapter's
  dialogues say + `HAND` + topic stems; grammar placed by the same sentences). **Second dialogues** (Josh, Dec 2026:
  "percakapan kedua per bab"): every HSK 3–6 chapter has two (`SyllabusChapter.talks`); 4 HSK 3 chapters reuse a bank
  dialogue (`REUSE` in `content/speak/talk2.py`), the other 72 are written in `talk2_h3.py`…`talk2_h6.py` (h3-21…h3-32,
  h4/h5/h6-21…40: 4 turns + close, 4 languages, 2 slot values, words within the level: HSK 5–6 have none above it).
  `python3 content/speak/talk2.py` checks fonts, secret words, model answer vs `re`, nonsense, keywords, unique last
  lines, lists words above the level, then writes `daily_talk.json` + `syllabus_talk2.g.dart`; then run
  `make_syllabus_core.py` and `make_assets.py`. The mission pillar wants both (`m` gets `t2:<chapter>` for the second:
  chapter and dialogue ids can collide, e.g. h3-12); chapters sealed under the one-dialogue rule stay sealed: a one-time
  step (`note['sy2']`) computes them with the frozen maps in `syllabus_core_v1.g.dart` (never regenerate) into the mark
  list `dn`. Backups say `syv: 2` (marks already follow these rules): `applyRestore` turns this phone's own marks
  first (`beforeRestore`), and a backup without `syv` (made by an older app, also another phone's Drive copy) has only
  its own missions converted (`adoptOldMarks`). `talk2.py` keeps the learner's voice the bank's: Thai ผม/ครับ (เรา
  among friends), one pronoun per speaker in Vietnamese and Indonesian. Core-word coverage per level: HSK 3 60 %,
  4 37 %, 5 28 %, 6 22 %.
  **Graded readings** (Bab Hidup, v2.0.6, plan 5.7): one reading per HSK 4–6 chapter in `content/story/h4.txt`…`h6.txt`
  (format in `docs/bab-hidup.md`: cast, zh 120–250 hanzi, py, id/en/th/vi, `new:` 15–25 level words no chapter
  dialogue says (HSK 5 up to 28, Josh ok 14 Dec 2026), 3 questions A/B/C). `python3 mobile/tool/make_story.py [--report]`
  checks fonts, secret words, every word within the level (cast names allowed), `new:` words said and untaught, answers
  not copied from the text, then writes `assets/data/story.json` + `syllabus_story.g.dart`; `make_assets.py` runs it
  (does nothing without story files). Chapters carry these as `SyllabusChapter.storyWords`, apart from `words`/`core`,
  so the word pillar asks finished chapters for nothing new and `syllabus_core_v1.g.dart` stays frozen. With the
  readings: HSK 4 70.6 %, 5 60.1 %, 6 46.0 % (6 stays under its 60 % goal at 25 a reading). Cast glyphs 刘 娜 are
  not yet in the font subset: `make_fonts.py` now reads `content/story` and `content/lesson`; re-run it with `fonts-src/`.
  Home's word-of-the-day chip stays removed (Josh, Dec 2026: "clean look"); the Today card is the chapter card.
- **Realms** (Josh's cultivator idea): 凡人 (0, untested), 炼气 筑基 金丹 元婴 化神 渡劫 (1–6 = HSK 1–6), 飞升 (7). Only
  tests change the realm. Stages 初期/中期/后期/圆满 = progress <25/25–50/50–80/≥80 %, progress = (solid words + ½ × the
  placement estimate for the rest) ÷ the level's words. One test a week (placement or breakthrough); leaving after 10
  answers counts. Placement (v1.6, Josh: an exam, difficulty 9): 60 timed blind questions, "Don't know"/time out = wrong; HSK 1–3 choice (+ order at 3), HSK 4 typed pinyin, listen → meaning (6 options), cloze, order; HSK 5–6 typed pinyin + meaning (`pm`, both right); strict pass (`ptNeed`, ≥.85/.92 + ratio); `placement_sim_test` keeps an HSK 4–5 learner out of 渡劫. Sets the realm once (at most 渡劫; one retake
  within 14 days). Breakthrough = 雷劫 tribulation: strikes 识 m ×5, 忆 p ×5, 听 l ×5 (skipped without the voices), 读 c ×5,
  语 wo ×5 (v1.6, sentences of the level's grammar first), 速 m ×8 timed; pass = every strike ≥70 % and total ≥ 75 % (80 % from HSK 5). Grade 道基: 完美 no mistake, 上品, 中品,
  下品; placement realms are 认定. Stability: a realm rests on the level below; fading (spaced answers <70 % or recall
  <0.6) makes it 境界不稳 until a 试炼稳固 (15 words, 80 %). Guidance (`advice()`), forecast, breakthrough chance.
- **The gate** (sealed): a breakthrough to 飞升 opens 仙门 (`xc_lvl.gate`), loads the sealed band (HSK 7–9, realms 8–10),
  shows the ceremony once (`gs`: ≈11 s on a 412×892 stage, the strike, the 飞升 orb in the five elements, the doors
  open, 天外有天 + 开 seal, the path 飞升→8→9→10, `gateNew`/`gateKeep`, a tap goes to the end; its screenshots only
  with `GATE=1` into `test/gate/`, never committed or made in CI); a 飞升 from placement gets a make-up tribulation on HSK 6 first. A restored backup
  keeps the gate only with a real breakthrough and ≥50 % of HSK 6 words stable.
- **Past the gate, checked (Josh, 28 Dec 2026: "jangan sampai crash")**: there are no chapters past HSK 6, so there Home and the map's end show the
  level's words (`levelEnd`, `at > lv`); nothing may point the Chapter Map at a level over 6. `past_gate_test` opens every screen and every part of
  the test at each of the last levels; `GATE=1 flutter test test/monkey_test.dart` = a restless thumb there. Pictures only with `GATE=1` into
  `test/gate/` (never committed). The Soul Sea's orb writes only a few words on itself, dark, never over its edge (`labelStep`).
- **Rewards, look back, Sharp Ear, exam date, weak kinds (Dec 2026, Josh: "kelima usulanmu", the Docs plan "XueCi: Kilas balik, hadiah, dan latihan pintar")**:
  - `app/rewards.dart` `RewardBook` (`xc_rw`) + `data/reward_data.dart` (`rwDefs`: 17 medals = Huhu in a costume each, 4 titles = hanging scrolls, 5 streak treasures 7/30/100/180/365; `rwQuotes` = the audited classical lines, 4 languages; unit seals share line 28). `check()` (on Home 520 ms after arriving, with `charmTick` and `wraps.keep`, so a page move never pays for it; after a paper, after Sharp Ear) gives what `facts()` meets; the first check ever gives what the learner already had in one welcome sheet, seals quietly. Charm 护身符: 1 per 30 days of a run (2 held), `charmTick()` mends a day just missed (yesterday or the day before) through `LM.keep` (days that hold `streak()` like practice) and `LM.streakGap()`. Pictures: `art/badges.html` → `node art/make_badges.js` → `mobile/assets/badges/<id>.webp` (288 px; drawn as PNG, turned into lossless WebP by `art/png_to_webp.py`, v2.0.7) + `art/badges-preview.png` (look at it). UI `ui/rewards.dart`: `CollectionRow` (Soul Sea), `RewardsScreen` (route `koleksi`), `openReward`, `openNewRewards` (stamp + `Hx.seal`, `app.onRewards` on Home), worn title as a red tag beside the Soul Sea title.
  - `app/wrap.dart` `WrapBook` (`xc_wrap`): each finished week summed once (`keep()`, a year back at most; the log is read once and split by week), month = weeks whose Thursday is in it, year = months. `due()`: the 1st–7th the month (January: the year), else last week, until opened. Home shows `WrapPill` in place of the date (no new row); `ui/recap.dart` `RecapScreen` (route `recap`, `app.recapOpen`; null = archive): swiped cards days/words/accuracy/simulations/rewards/advice (`AdviceList(max: 2)`). Not yet: sharing a month/year as an image.
  - `app/ear.dart` `EarBook` (`xc_ear`) + `mobile/tool/make_ear.py` (→ `assets/data/ear.json`, HSK 1–6 only: one syllable differs by tone, or initial zh/z ch/c sh/s l/n f/h r/l, or final an/ang en/eng in/ing ian/iang uan/uang; no neutral tone; single-character polyphones out; `--report` lists them). Own pairs = listening answers that picked the other word ≥2 times. Forms: which hanzi / same or different / which word in the sentence (HSK 3+). Passed = right on 3 days; form 1 and 3 answers go through `LM.answer(q 'l')`. `ui/ear_screen.dart` (route `ear`, from the quiz settings sheet and the guidance).
  - **Tone Pairs + Dictation (v2.0.6 practice)**: two more modes in Sharp Ear (`earMode` 0 ear / 1 tone pairs / 2 dictation, three `PickRow`s on its opening; the round's button comes through `PracticeHead.onStart`; no Home rows). `app/tone_pairs.dart` `TonePairs`: the 20 two-syllable pairs (1–4 × 1–4 + neutral) from HSK 1–4 words up to the learner's level (no 一/不), listen → pick the pair (`sameSound`: 23 and 33 never both among the choices) → say it (`SpeakArea` only when `app.canListen`); tally per pair in `note['tp']` (pair → [right, asked], halved past 24), weak = <70% after 3; backup `tp` (replace sets, merge keeps the larger count). `app/dikte.dart` `Dikte` + `mobile/tool/make_dikte.py` (→ `assets/data/dikte.json` via make_assets: chapter dialogue lines, slots filled from the first variant, one syllable per hanzi; `--report` lists lines left out): type pinyin (`markPinyin`: letters aligned, tone numbers or marks, v = ü, 一/不 sandhi, 3+3 typed 2+3 and neutral accepted) or order `LM.pieces`; long lines cut into sentences (`parts()`, phone voice, no translation). `VoicePack` plays whole unfilled lines, else `speak`. Grades: `app/practice_grade.dart` `gradeWord` (met words only, never Easy) — tone pairs `l`/`s`, dictation pinyin `l`, order `c`. UI `ui/tone_pairs_view.dart`, `ui/dikte_view.dart`, `ui/practice_kit.dart`; tests `test/practice_test.dart`, `test/practice_screens_test.dart` (shots `pr-*`, own contrast loop).
  - Exam date: the goal's `t: 'exam'` (already planned by the engine) now counts down in the Today card's pill (`ui/exam_date.dart` `examPill`); after the date one sheet asks the result (`goal.res` 1/0/-1; 1 gives 金榜). Official 2027 dates were not published when checked (Dec 2026), so no quick picks yet; BCT dates are not a goal yet.
  - `app/weak.dart`: `xc_mock` rows of written papers keep `{kind: [right, asked]}` at index 7 (index 6 then 0/1); a practice type (`weakQ`) is weak when <60 % in 2 of its last 3 papers with ≥8 questions, until the latest is ≥70 %; `Runner._withWeak` puts ≤6 such questions into the day's session once a day (`note['wk']`); the guidance shows it with its evidence (`'weak'`), and own sound-alike confusions (`'ear'`).
  - Soul Sea (Josh): the guidance, today's trial, cultivation days, rest and realm history cards are gone (guidance stays in the realm sheet, days in the header calendar); the three journey tiles are one short strip.
  - 护法 donor awards (Josh, Dec 2026: silhouettes with their names before, all open after any donation; policy text calls them "penghargaan"): `rwPatron` in reward_data.dart (badge `hufa` = the shield, titles `pHufa` 护法, `pZongmen` 宗门恩人, `pJishi` 济世, `pHudao` 护道者, quotes 101–105 outside the audited 36), given by `RewardBook.check()` when `app.patron`, kept in `xc_rw.g` but not in `rw.count` / the "n of 26"; the titles are wearable (`RwDef.wearable`). Their part of Koleksi sits before the unit seals; `openDonate` shows the new-reward sheet after a first donation. Pictures in art/badges.html (`guard()`, scrolls on a gold sunburst).
  - Look back as a picture: `drawRecap` in share.dart (1080×1350, dark ink like the cultivation card: period, four numbers, the week's seven days or the weeks/months as bars, up to five reward pictures, the realm); the share button sits in the recap's capsule; `openPngShare` is the shared preview sheet.
  - The real BCT exam (`App.bctExam`, hsk16_ui `bx` = {lv 101|102, date, res}, in the backup's ui): set in Ujian BCT's hero (`openBctExamSheet`, exam_date.dart), counts down there (`bctExamPill`), asked after the date (`askBctExamResult`, only when the HSK question did not ask that start); a pass counts for 金榜 (`examPassed`). It plans nothing.
  - The brush subset (`make_v14_fonts.py BRUSH`) now holds every reward name; the source font comes from google/fonts `ofl/mashanzheng` (a sparse git clone works in cloud sessions).
- **Soul Sea** (Stats tab): the orb (≤900 words, lines between words sharing a character, brightness = recall, colour =
  level; spins, slows to a stop), the five-element ring (土 root = realm progress, 木 cult = memory days, 水 sense =
  recall now, 金 dao = "I know it" that held up, 火 insight = days to solid; segments fill clockwise along 木→火→土→金→水;
  weakest = dashed, strongest = filled + title), today's trial, cultivation days (meditation days and one free day a
  week keep the streak), rest numbers, realm history, the cultivation card (1080×1350 PNG, shared via the phone). Drawn since the flat design as five
  icons on the sun's ring (mountain, gem, drop, pine, flame), no hanzi.
- **Rest**: one 调息 break offer per sitting (accuracy drop, slowing, or 25 min) with a breathing guide; meditation days
  (0–2 weekdays: no plan, reminder quiet, reviews pulled a day earlier); late-night note; welcome back after ≥2 days.
- **HSK mock exam** (Josh: like the real exam; the **HSK 3.0** paper): `LM.mockPaper` = questions and minutes per
  section (听力/阅读/书写; HSK 1 has no writing; HSK 5–6 essays are replaced by sentence building), full or short (⅓,
  `mks` in `hsk16_ui`). Each section has its own clock, starting at its intro; time up = the rest of it unanswered.
  Kinds: `l`, `ls` (word heard in a sentence), `lj` (same/different: a written sentence, maybe with one word swapped),
  `lt` (meaning heard), `m`, `c`, `t`, `wo` (pieces in order; cut by the sentence's pinyin, `LM.pieces`), `wh`
  (hanzi for the pinyin in brackets, sound-alike options). Sentences play twice at most; HSK 1–2 print pinyin. The
  log keeps them as `l`/`f`/`c` (`LM.logQ`). No feedback until the end; each section /100, pass 60 % (HSK 3.0 marks
  unpublished), every question reviewed, advice with practice buttons; history in `xc_mock` (+1 = short).
- **The written paper (Dec 2026, Josh: "like the real exam", his recording of an HSK 3.0 mock)**: HSK 1–6 no longer
  use `LM.mockExam` but a written bank: `content/mock/<L>.txt` (by hand; five papers A–E per level, "written for
  XueCi, not official questions") → `mobile/tool/make_mock.py` (run by make_assets) → `assets/data/mock.json` +
  `assets/scenes/*.webp` (lossless WebP since v2.0.7; pictures: small coloured scenes since 27 Dec 2026, Josh: "bewarna yang bagus banget"; places and compositions in
  `mobile/tool/exam_pics.py` (`--sheet F [names]` = contact sheet, look at it), things from Fluent Emoji Flat, MIT, in `content/mock/scenes.json`;
  drawn through node Playwright and committed: delete a file and run `make_assets.py` to redraw it (`make_mock.py` alone skips the HSKK ones); `SceneImg` never tints; the person fits 他/她, and
  when only the answer would show a person a wrong choice shows one too; unused ones are pruned). Format: `## kind id`
  blocks, `key: value` lines, items `- text = ANS | id | en | th | vi`, `tr: id | en | th | vi` (separator " | " with spaces; the tool stops at a missing language), options `A=…/B=…`,
  dialogue lines `男：…/女：…/问：…`, `allow:` words above the level (several lines add up; global `NAMES`), py
  items `{字|pīnyīn}`. Kinds: `pq`/`pq2` (hear, pick one of three pictures), `pic` (dialogues → pictures A–F),
  `picr` (sentences → pictures), `dq` (a dialogue + its question), `mq`/`ml` (a dialogue or talk, several
  questions), `pair`, `gap`, `gapw` (word banks), `rq` (a text + ★ questions), `cz` (a passage with gaps, options
  per gap), `ins` (a passage, five gaps, six sentences), `po` (five sentences in order), `py` (pinyin → hanzi), `mk`
  (a sentence with a word), `ord` (pieces · in · order; `；` between right orders), `es`/`el` (an essay: `word:`
  all to use, `min:` characters, `ex:` a model). The tool **refuses** words above the paper's level, hanzi outside
  the font subset, secret words, a missing picture, an answer not among the options, two items with one answer in a
  group; HSK 1–2 get pinyin on every line and option. **Item standard** (`quality()`, `QUALITY_STRICT`, Josh Dec
  2026: "follow the standard even if the content differs"; `python3 mobile/tool/make_mock.py --report` prints the
  numbers): from HSK 3 the choices of one question are alike (longest ≤ 2× shortest + 2 hanzi); per level and kind the
  right choice is the only longest no more than chance + 12 points; the right choice is the only one heard/read word
  for word in at most 35/30/25/22 % (HSK 3/4/5/6), 35 % (BCT A) and 25 % (BCT B), so answers are paraphrased and wrong choices come from
  the script; no sentence (≥8 hanzi) on two pages of a level. Not checked by the tool but kept by hand: one right word
  per gap, HSK 5–6 passages ~250–400 / ~350–550 characters, HSK 1 `pq2` pictures related to the question (a place
  for 哪儿, food for 吃) with only one that answers it. Options are written with the answer wherever it fell and the
  tool puts them in an order of their own per page (`shuffle_letters`, seeded by the page id), so the letters spread. `app/paper.dart`: `paperPlan[L]` (the official parts, counts,
  instructions), `paperMinutes` (HSK 5–6 writing 40/45 min; the engine's own `mockPaper` stays for the fixtures),
  `paperShape` (what the Tests screen shows), `buildPaper` (recently used pages last, `note['mku']`; pages kept whole,
  other orders tried until a part adds up; short = a third of each part, a page cut to what is left), `paperRight`
  (essays and sentences: a guide — words used and long enough), `paperScore` → `mockSaveRaw`. `ui/paper.dart`
  `PaperScreen` (intro → section intro → pages → result with every question, script and translation; replays
  `paperPlays(L, short:)`: full = the official rule (每题听两次 HSK 1–3, 每题听一次 HSK 4–6; BCT（A） 2, （B） 1),
  short = practice (Josh, Dec 2026: HSK 1–3 free while the section has time, HSK 4 3×, HSK 5 2×, HSK 6 1×)).
  **A page plays its clips one after another** (`VoicePack.playAll`: 600 ms between turns, 2.6 s between questions; every clip
  answers for itself, so a late end never cuts the next). Matching groups (`paperGroups`): a choice
  given to another number moves there (`_answer`), one choice per item as in the bank.
  **Computer-test layout** (Dec 2026, Josh's video of an HSK
  CBT mock, in XueCi style): a top bar with the answer sheet (`_TopBtn(I.grid)` → `_openSheet`: number cells ≥52 dp
  stretched to fill the row (5–12 columns), answered = tint + a small bar (not colour alone) / ★ flagged / current page,
  each read to TalkBack with its state (`ppCellDone/Flag/Here`), tap jumps via `_jump`), a ★ flag for the active question (`PaperRun.flags`,
  `_activeKey`) and the clock; each page heads with 第N部分 + the instruction + the question range; listening shows
  `_player` (audio bar) and, for groups, a two-column chip grid (number, star, speaker, moving `_Wave` (still with
  remove animations), answer slot); reading groups (`pair/gap/gapw/ins/po/picr`) and texts (`rq/cz`) use
  `_SplitPane` (`_splitOf`: the text or bank on top, questions below, a drag handle, top share .22–.78; a tap on the
  handle steps .3/.48/.7 and TalkBack can raise/lower it; ≥900 dp wide the panes sit side by side, text left, and the
  page column widens from 720 to 1180 dp for those pages); Prev/Next at the bottom (`GoBtn`: one line that
  shrinks, never broken inside a word). The intro lists each section's name over its counts (no squeeze at 160 % text). `make_mock.py` `SPLIT_OK` (学会 才能 得了 一道; 成 from HSK 5) lists word splits that are not
  above-level words. `paper_test` checks the bank, every level's structure and full marks, and films each kind of
  page into `test/goldens/paper*-…` (look at them).
- **Simulations put right (27 Dec 2026, Josh: "Perbaiki sekarang", 26 findings in `docs/history/audit-simulasi-27des.md`)**; `paper_fix_test` →
  `goldens/px-*`; texts and every picture's name for TalkBack in `app/paper_i18n.dart` (`app.pap`; a new picture needs a line in `sceneNames`,
  a new part instruction one in `how`, or the test fails):
  - A paper under way is kept (`PaperKeep`: `xc_sim` = one half-done paper a level, `xc_simr` = the last 6 finished ones for the history; this phone
    only, not in backups): written on every page, soon after an answer, and when the app goes out of sight. The clock stands still then, and a
    recording cut off gives its play back. Leaving asks `leaveT`; `_HalfPapers` on the Tests page and the paper's opening offer it again.
  - `run.plays[unit id]` counts plays for the whole paper; a recording starts by itself only the first time. `Native.keepAwake` during a paper and HSKK.
  - `buildPaper` never puts one sentence or word twice in a paper (`_marks`), leaves listening out without a voice (`listen:`), and the short one
    has one essay. Essays: `paperEssayMark` (words or `need:` groups, length, different sentences), never all or nothing; copied task text and
    repeated lines count for nothing. A paper without an answer is not saved; a section without one is no weak kind.
  - `app.simLv` = the level picked for a simulation; it never calls `setLevel`.
  - Pages: the meaning stands in the head up to HSK 3 and BCT A (`_help`); a star a question; the end of a section asks when something is open or starred;
    `_tight` = with the keyboard open and little room, the page is the field under one strip that quotes its question; lying down = two panes and the
    buttons in the head; `ins` is answered in the text (`_gapsOf`); a scroll bar always shows when there is more (`_Pane`).
- **The BCT papers (Dec 2026, Josh: "a standard BCT mock, not one that looks like HSK")**: research in
  `reports/Gaya soal mock BCT.md` (Claude's session, from the official samples BCTA0001 / BCTB0001). Written banks
  `content/mock/bct-a.txt` (level **101**) and `bct-b.txt` (**102**), three papers A–C each, checked against HSK 1–3 +
  `content/bct/words-a.txt` (Content 3.0, Dec 2026: 16 business words added to words-a, 11 of them moved from
  B), or HSK 1–5 + all BCT words (`make_mock.py` `BCT`). `paperPlan[101]` = 听力 `tf` 10 (picture +
  heard word → √/×) · `pq` 10 · `dq` 10 (3 options) | 阅读 `gap` 5 + `form` 5 (a form, bank A–F) · `rq` 20 (★, 3
  options) | 书写 `py` 10; 20/30/10 min, every recording twice. `paperPlan[102]` = 听力 `dq2` 20 · `dq4` 15 · `mq` 15
  (questions heard, four options printed) | 阅读 `rq` 20 · `ins` 10 (seven options A–G) · `mt` 10 (four texts A–D, a
  letter may come back) | 写作 `es` (a chart, ≥80 字) + `el` (a letter reply with (1)(2)(3), ≥150 字); 35/60/40 min,
  every recording once. Materials print as they look (`PaperDoc`: `look:` email/sms/web/notice/card/table/sign/
  chart/article, `head:` lines, "/" paragraphs, "|" table cells, `__underlined__`; `PaperChart` draws bar/line/pie
  from `chart:` with every value read to TalkBack). Essays mark by `need:` groups (hidden; the guide only). No pass
  mark: the result says so (`ppBctNoPass`). Ujian BCT's A/B open the written paper (`app.startPaper(101/102)`);
  `LM.bctExam` stays for section practice and the engine fixtures.
- **Backup** (Antigravity, PR #10, Dec 2026; tested on Josh's phone with alpha-72): a `.huhulingo` file = `HUHU2\n` +
  deflate-raw(JSON) with everything incl. the full answer log (`makeBackupBytes`/`readBackupBytes` in `app/backup.dart`;
  the old `XUECI1:`/`XUECI0:` codes still restore, `makeCode`/`readCode`/`applyCode` kept). Save/share/open-with
  through SAF (`BackupFile.kt`), restore as `RestoreMode.merge` (newest FSRS review per word, logs deduplicated, days
  and rewards united, realm/gate never lowered, Syllabus Map marks `sy` = `note['sy']` joined) or `replace` (a backup
  without `sy`, made before Dec 2026, leaves this phone's marks alone); one undo from `pre-restore.huhulingo`. **Google Drive
  sync** (opt-in, `drive_sync.dart` `DriveSyncController` + `DriveSync.kt`, `play-services-auth`, scope `drive.appdata`,
  no server): `huhulingo-sync.huhulingo` + one previous copy, synced on open/resume (>15 min), after study/background
  when dirty, and "Sync Now"; merges other phones. Drive sync always merges (never replace; an undo snapshot whenever
  the phone has any progress, `App.hasAnyProgress`: words, grammar, BCT, HSKK, Syllabus Map, rewards, Sharp Ear); a
  Drive backup this version cannot read or apply is never uploaded over (`cloud_unreadable`); dirty = `App.driveSig()`
  (`store.progressVer` + the `sy` marks), and progress made while an upload travels stays pending (`_gen`). The privacy policy, terms, listing (v2.0.5 text) and CHANGELOG `## v2.0.5`
  describe it. UI `ui/backup_sheet.dart` (texts in `app/speaking_i18n.dart`). **Within reach** (Josh, Dec 2026): a cloud in
  Home's capsule between 护 and Settings (`BkCloud`, `bkCloudLabel` in backup_sheet.dart; plain, + check = synced to
  Drive, + arrow = syncing; tap = `app.openBackupSheet`) and *Backup & Sync* as the first group of Settings
  (`bkCloudSub`: "5 min ago · email" while connected, else the last file backup). A quiet yellow dot on the cloud (no
  longer on the gear) when ≥30 words were practised and there's no backup in 30 days; `bkLastAt` counts the last Drive
  sync while connected. `bk_cloud_test` (screenshots `test/goldens/bk-*`).
- **Reminder** (Android): time and text from the goal sheet; quiet once practised that day or on a meditation day;
  re-armed after reboot/update/time change. **Widget**: realm and stage on the sky, today's practice, the days in a row and
  Start on the ground (2×2: how far the realm is, on the sun), fed by `App.syncWidget` only when something changed.
  **Word widget (v1.4, Josh: memorising only, no quiz)**: `XueciWordWidget.kt` + `layout/widget_word_tall.xml`
  (2×3; from ~255 dp tall the example sentence) / `widget_word_wide.xml` (3×2, 4×2) / `widget_word_preview.xml`,
  chosen by size (`RemoteViews(Map<SizeF, …>)` on Android 12+, the widget's options before). Words of the realm's
  level (`App.widgetLevel`: 凡人 → HSK 1) come from `App.syncWords` (`wordsPayload`: `[u, h, syllables, tones, meaning,
  z, translation]`, written to `files/widget_words.json` only when level/lang/realm change, 1.5 s after Home settles).
  ‹ › = word in its unit (round), the small top arrows = unit; place per widget in SharedPreferences `wword`
  (`i<id>`, `l<id>`: a new level starts again). Hanzi = a bitmap in `serif-sc-900.ttf` (from flutter_assets), white
  ALPHA_8 tinted by `@color/ww_han`; a plain card, white by day and night paper in dark mode (`values(-night)/colors.xml ww_*`);
  tone colours per syllable view (`setColorInt` day/night). A tap on the hanzi → `MainActivity` extra `xueci_word`
  → `Native.takeWord`/`openWord` → `App.openWidgetWord` (List at that level and unit, searching the hanzi).
- **No phone voice (Josh, 28 Dec 2026: "jadi tts kita eliminasi")**: the app says only what is recorded. `speak()` and `Spk` (word_ui.dart) ask
  `VoicePack.find(text, pinyin:, who:)`: a sentence (`k-` hash), a dialogue line by its words, a word with its pinyin (`w-`, 长 zhǎng ≠ 长
  cháng), one character's syllable (`s-zhang3`); nothing found = **no speaker button** (`app.canSay`). `ttsOK` / `canSpeak()` = the packs are
  there. Always pass a word's pinyin (`QItem.sayPy`; a tapped character: `LessonLex.readAt`, the word as it is read in its line, else the syllable). **A line that is heard says 你, never the learner's name** (Josh, 28 Dec 2026: a recording cannot know it): no `{ME}` in `msg:` and `new:`; a text that is only read (`nbody:`) and 你's own 我叫{ME} keep it. The examples of the word lists have no sound on purpose: the learner reads them, `Mic`/`PhraseMic`
  stands there instead (never put a `Spk(d.z)` back). Heard sentences come from the grammar book (`App.sayable(level)`: shadowing, HSKK's
  extra repeats). Lists: `content/speak/words.tsv` (words by people from Audio-CMN, CC BY-SA 4.0, the rest Qwen3-TTS) and `say.tsv` (the
  grammar sentences of `App.sayable`, lesson messages, 你's answers, parts of a dictation), both from `tool/make_say_voice.py`; `say_voice_test` holds them
  against the content, so a new sentence that is heard needs `--list` and a new pack. Tests: `Native.I.ttsTest = 'ready'` = a phone with
  every pack (`VoicePack.testHas`, flutter_test_config.dart). Settings keeps only the speed (`ttsRate`; ui keys `tv`, `tm` are read no more).
- **Read, not heard (Josh, 30 Dec 2026)**: the readings of HSK 4–6 (no speaker in `StoryDoc`) and the grammar examples shadowing does not use have no recording. BCT B: 300 of its 800
  sentences are said (`content/bct/say-b.txt`, `BctS.quiet`); the others stay for gap and order questions. Shadowing and HSKK's repeats offer only
  what has a recording (`App.sayable`, `App.bctSayable`).
- **The readings of HSK 4–6** stand over their questions (`StoryDoc`, `readingClaim`, 28 Dec 2026): before, 懂 asked about a text nobody had seen.
- **护法 donations** (Josh: no ads; honest, never guilt or urgency): the coin next to Settings on Home opens
  `donate.dart` (three tiers 一杯茶/一碗面/一桌宴 = Play one-time consumables `dukung_teh`/`dukung_makan`/`dukung_traktir`,
  prices from Play). Google Play Billing 8 in `Donate.kt` (method channel `donProducts`/`donBuy`; purchases are consumed at
  once, finished-earlier ones counted on the next open). Unlocks nothing; `xc_dn` = `n` donations + `r` realms already
  invited. After a passed breakthrough (not placement, not the make-up, not the gate) a quiet invitation once per realm
  (`DonateAsk`); donors get a 护法 seal in the Soul Sea. Off Google Play (GitHub APK) the sheet says donations need Play.
  Never an outside donation link in the app (Play payments policy).
- **Background sound removed** (Nov 2026). Keep pronunciation audio, HSKK prompts, and speaking-practice audio. Old ambience preferences are ignored.
- **No living layer any more** (27 Dec 2026: motes, mist and washes are gone with the flat design); still **no lightning anywhere**.
- **Visual effects** setting: full (the default, Josh)/auto/low; auto steps down once if frames are slow (toast). Low = no blur, no glow.
- **First steps (Josh, 26 and 31 Dec 2026)**: read `docs/first-steps.md` before touching any of it. **The start is**: the welcome (`ui/welcome.dart`: language, new or
  not) → Stage 0 (`FirstLessonPage.start`), "Lewati" on every page → "Mulai Bab 1" or Home (Josh, 31 Dec 2026, last word: Stage 0 is back at the start since
  its sounds are good and it can be skipped). Every way out of every page leads there, also when the voice hangs. Who studied before takes the
  placement test or starts at HSK 1: there is no list of levels to pick from; the test's result leads Home
  (`FirstSteps.toHome`), where Huhu's tour runs once, and nothing opens over it (`HuhuTour.whenQuiet`). **Stage 0 stands on the Chapter Map too**
  (`app/first_steps.dart` data, `ui/first_lesson.dart`, `ui/tone_line.dart`, `ui/first_art.dart`, `ui/huhu_cub.dart` = Huhu alive in canvas): six
  introductions, one after another, **no quiz** and "Continue" on every page at once; it is no `NextPillarKind`. Marks
  `n0`…`n5` in `sy.s0` with the old `0`…`3` written too. Sounds in the app itself: `assets/first` (`tool/make_first_voice.py`, `first-<name>`).
  A page never waits for the end of a sound to let the learner on. `first_steps_test` → `goldens/fs-*`.
- **One level after the other (Josh, 31 Dec 2026: "harus berurutan … yang lain terkunci, cuma bisa dilihat")**: `App.levelOpen(l)` is the one place that
  says so: the learner's own level and below, and a level they already studied (`LM.studied`: 30 of its words strong). **The word list and the grammar book are never locked** (Josh the same day), nor their practice (cards from the
  list = `App.listRun`). Above it the map can be looked at; quiz, cards from Home, simulation, shadowing and daily talk stay shut (`app.trainLevel`, never `app.level`,
  is what a round is about) and a tap opens `openLevelLock` (`ui/level_lock.dart`: the way to one's own level, or the test). A new page with levels
  uses `closedLevels`, `SegPill(locked:)`, `lockRow`. Chapters, BCT modules and Stage 0 open one by one; the skip test
  is only for the open one (`ChapterState.testOut` is gone). A level picked by hand in an old build (`src: 'manual'`) counts only when studied. BCT A | B
  stays a free choice. `level_lock_test` → `goldens/ll-*`.
- **What's new**: after an update, existing learners see a short tour once (`openNews`, `t.news`, `whatsNewId` in
  settings.dart, the id seen in `note['wn']`; a first start marks it seen). When an update brings something worth telling,
  replace `news` in all four languages and bump `whatsNewId`; an empty `news` shows nothing.
- **你 on the Chapter Map** (`ui/me_row.dart`): `MePill` (HSK 1–6, not BCT or stage 0) with 你's picture and name; a tap
  explains who 你 is and offers the change (`openMeHelp`). The profile no longer stands in front of the
  first lesson: until it is set, lines use `Me.filler` (male, 小明). The chapter sheet always offers the change.
- **HSK 1–2 meanings** (`App.zhAid` = realm ≤ 2): Chinese labels get words beside them: the exam hero's 听力/阅读/书写
  (paper level ≤ 2), the 对/错 seal's caption (`zhOk`/`zhNg`), the stage on Home's realm line and `app.stageName` in the
  realm sheet. The placement test's type-the-pinyin hanzi are plain ink (tone colours would give the answer away).
- **Easter egg**: seven taps on the Settings title → a seal stamps 天外有天 (封 before the gate, 开 after).
- **Speaking** (`app/speech.dart`): the app listens itself through `SpeechRecognizer` (`Listen.kt`, `Native.listenIn`,
  events `listenEv`: rms/partial; RECORD_AUDIO asked once, Josh Oct 2026: no Google pop-up); `RecognizerIntent`
  (`Native.listen`, its own window) only when the phone can't listen inside apps. Each target hanzi is aligned with what was heard: same hanzi or same syllable+tone
  (normal), any tone (easy), first guess only (hard); `spk` in `hsk16_ui`. A mic next to List sentences
  (`openSpeak`) and quiz type `u` (logged as `s`; the first try is the answer, later tries only show). Josh: one tap
  starts, a second stops, 15 s at most (`Listen.kt` restarts the recognizer at each pause and joins the pieces);
  `SpeakArea` (word_ui.dart) is shared: target, `ScoreRing` 0–100 (≤50 not yet, ≤75 getting there, ≤99 good, 100
  perfect), "you said", tap a hanzi to hear it. Quiz types show as line icons (`qtIcon`). v1.4: quiz type `u` is gone
  (HSKK replaces it); `listenIn(limitMs)` sets the limit per question (3 s–5 min) and tries `EXTRA_PREFER_OFFLINE`
  first, online again on an offline error before anything was heard.
- **HSKK (v1.4)**: `app/hskk.dart` (paper per level `hkPaper`, Dec 2026 after the new HSK speaking part: Dasar 8
  repeat × 10 s + 5 photos (`p`, one sentence each, 15 s; `#P` in 1-dasar.txt: `picture | model | keywords`) + 2
  questions; Menengah 2 retell + a story from three pictures (`g`, 2 min after 1 min to prepare; `#G`: `pic pic pic |
  model story | keywords`) + 2 questions; Lanjutan the same with 2.5 min stories; pictures = the paper's scenes;
  `hkOpen`: Dasar from HSK 1, Menengah HSK 4, Lanjutan HSK 5; `SpkBank`, `scoreTalk` = keywords (homophones count),
  length, characters per minute, band words; `SpkLog` walks every list in a fixed shuffle, practice from the start,
  mocks from the end), `ui/hskk.dart` (`HskkScreen`: level lens, practice path; `HkRunScreen`: intro → listen → prep →
  speak → result, live highlight while reading aloud), `ui/exam.dart` (Tests tab: **the only place for mock exams**: HSK
  simulation, HSKK simulation, realm tests, last results; alpha-64, Josh: under the title one `SegPill` Simulasi HSK · Simulasi HSKK · Terobosan (`_exTab`, kept while the app runs, not stored) switches one hero built on `_HeroFrame` (ring, paper parts as pastel tiles, minutes, one wide button): `_MockHero`, `_HskkHero` (last HSKK mock score, `hkPaper` parts), `_BreakHero` (way to 圆满, the strikes, `_StagePath`; Start when open, else "see what it needs" → realm sheet); then Kemajuanmu and the history. Ujian BCT: `_BctHero`, its progress and the rank card only; no Speak BCT or HSK simulation card there, no BCT practice card on the HSK side. `ujian_pill_test`). Scores are a guide, not an examiner's mark, and the screens
  say so. The tone check (pitch analysis of a repeat, `tone.dart` + `Rec.kt`) was removed in v1.5 (Josh: not useful, did
  not work on his phone); don't bring it back. `speech.dart` `hanDigits` turns digits the recognizer writes ("10") into
  hanzi (十) before marking. The HSK simulation is not a Quiz type: the Tests tab sets `app.mockMode` (not saved, off
  when leaving the Quiz screen).
- **BCT scoring honesty (v2.0.6)** (Dec 2026; the synthetic-voice check in `asr-compare/HASIL.md` found 13.4 % of hard
  utterances falsely accepted with perfect text): `talk/honesty.dart` (part of nlu.dart) takes back `+` frames the
  words do not support, each by a named `HonestyRule` (askedNotDone, reasonDenied, undecided, admissionUnsaid,
  denialUnsaid, reasonForRefusal, hearsay, onTime, supposedOnly, topicTurnedDown, wordsNotMeant, deniedNotDone,
  refusalNotReason, choiceAsked, explainedAway, otherShopsSale, reportedOffer; `TalkNlu.honestyLog`); it never adds a
  frame. The model reads quotes out of the speaker's own words for every act but deny_fault/refuse. Practice tasks
  (`practiceAccepted`, `_practiceCommitments` in dialog.dart): a question across a comma, 没办法/无法, a plan given up
  (本来想…), a clause taken back (…现在不行了), a hedge or complaint about the detail (太长, 有点难, 还在核实, 没空), and
  the detail split from the action when something else is offered (只能, 最多) commit to nothing. Method: false accept =
  a hard utterance (tags negation/hypothetical/question/quote/offtopic) given a `+` frame the gold lacks, with the app
  model (`dart run tool/talk_eval.dart CORPUS model=../content/talk/model/talk_model.json [before] [falses] [gate]`);
  practice = `test/talk/practice_cases.dart` (every task × both details: model, polite, creative, hand-written right
  replies; wrong detail, refusal, question, hedge, echo, other task, off-topic, action/detail only, given up, boss's
  yes). Numbers (before → after): blind_final FA 13.4 → 4.0 % (27 → 8 of 201), blind_val 14.9 → 3.6 %, blind2 6.3 →
  5.2 %, blind3 6.0 → 4.0 %, blind4 0.7 → 0.7 %, dev 9.8 → 7.8 %; true positives unchanged in every corpus (blind_final
  tp 515, fn 96); practice FA 17.6 → 0 % (117 → 0 of 664), FR 0.8 → 0 % (2 → 0 of 247), creative replies all pass.
  The rules were tuned on blind_final and blind_val (no longer blind); blind2/3/4 and dev were not. `talk_honesty_test`.
- **Recognizer "ding"** (v1.5): `Listen.kt` mutes only the media stream (`Quiet`) while it listens and gives it back
  ~0.7 s after the end (a crash is repaired at the next start); ring/notification streams are left alone on purpose
  (they share the ringer on many phones). Unverified on Josh's phone until he tests an alpha.
- **Guided lesson (v2.0.6)** (`app/lesson.dart` builder, `app/lesson/` data/marks/grade, `app/chapter_quiz.dart`,
  `ui/lesson.dart` route `lesson` + `ui/lesson/*.dart` one file per step; contract `docs/bab-hidup.md`): each HSK 1–6
  chapter is one lesson of nine steps 景 识 仿 法 演 写 用 验 结 (`LStep`), built from what the chapter has (dialogue 1 =
  `dailyId`, dialogue 2 = `talk2`, `pillarWords`, its grammar) plus an optional hand-written block
  (`content/lesson/<level>.txt` → `assets/data/lesson.json`, checked by `tool/make_lesson.py`, run from
  `make_assets.py`; no file = an empty one) and, at HSK 4–6, the reading in `assets/data/story.json` (read
  defensively). Open with `LessonNav.open(app, chapterId, revisit:)`. One main button per screen; steps without
  content (no new words, no pattern) are passed over. Every action is graded through `LM.answer` by `LessonGrader`
  (Good/Hard/Again set by the answer time, never Easy). Progress only in `note['sl']` {chapterId: {st, d, rv, sp, q,
  rq, try, ok}} and `note['sp']` {grammarId: [days]}, both in backups next to `sy` (merge: furthest step, best
  scores). A finished lesson opens the next chapter (`_pillars` rawDone) and plans the revisit 回 3 days later
  (Home's Today card swaps its meta line for "Kembali ke …"); the 好 seal only at the revisit (since 24 Dec 2026 the rule in *Deep audit* above; before, `LessonMarks.canSeal`:
  both quizzes ≥ 80 %, unaided speaking ≥ 70, ≥ 80 % core words level ≥ 7, words met new passed `f` and `s` on a later
  day, the pattern right on two days), else it comes back in 2 days. The chapter quiz (8 questions, revisit 5) uses
  only the chapter's words, lines and pattern plus due words; wrong options come from traps, `pair:` lines and
  `lm.similar`, never random level words; it is not the general Quiz tile. The old pillars stay below the lesson in
  the chapter sheet as *Latihan bebas*. The close shows the quiz per part (`ChapterQuiz.byPart`: sound, characters,
  words, pattern, story) and offers *Bab berikutnya* in the same screen; a lesson that cannot be built shows the
  empty state with a way to the free practice. `make_lesson.py`'s level check cuts a line so that the fewest pieces
  are above the level (四个人 = 四|个|人), skips the cast's names (also 晓露 alone) and `allow:` words;
  `make_fonts.py` reads `content/lesson` and `content/story` too, so re-run it (with fonts-src) once their cast names
  (刘, 娜) land. Tests: `lesson_test.dart`; screenshots `lesson_shots_test.dart` (`--update-goldens`). Defaults
  marked `PENDING-JOSH` in the code.
  Round 2 (Dec 2026, Josh "Ikut semua saran"): the 景 step shows up to 3 key words as chips (`lessonKeys`, from the
  first turn's `hint:`; a tap says the word and puts it in the answer box), open at HSK 1–3 (`Lesson.keysOpen`) and
  behind *Bantu* at HSK 4–6; the box is free (*Lewati dulu* while empty, *Simpan jawaban* with text). The scene
  shows the place of the painting the chapter uses (`LessonBlock.art` from `artlib.scenes`, names in
  `app/lesson/places.dart`, 4 languages + hanzi), or a `place:` line in the lesson file. The nine seals under the
  title are a `StepBar` (9 parts, the step's seal + name + n/9; a tap lists the steps). `lesson_scene_test.dart`.
  **Stages (plan v10, Dec 2026, Josh: mockup v10)**: a first lesson goes by six locked stages `LStage` 识 Kenal kata ·
  听 Dengar (not marked) · 法 Pola (card: use, examples from the dialogue, then practice) · 懂 Paham · 仿 Tiru (the only
  mic: every line at HSK 1–3, 你's lines from HSK 4) · 写 Rangkai (typed); `ChapterQuiz.stage`/`present`/`needOf`,
  UI `ui/lesson/stage_flow.dart` (`StageScreen`, `StageHead`), host `_stageBody` in `ui/lesson.dart`. Pass = 80 % of
  first answers (`needOf`; 仿 every line, see the audit note below); a stage not passed is done again from its start;
  answers appear at once, explanations at the stage's end; words are graded on the stage's first try of the session
  only. Marks: `s6` (bit per stage passed) and `a6` (tries) in `note['sl']`, while `st` stays on the old 0–9 scale
  (`stepForStages`) so older versions still read backups (their `validMarks` refuses `st` > 9); old half-done
  chapters come in through `stagesFromStep`. The revisit alone grants 好 (its page: *Deep audit*); the role-play is a
  bonus on the close. `lessonNineSteps` (tests only) opens the old nine-step flow.
  v10.1 (Josh 21 Dec): Tiru 80+ per line, pass = ceil(0.8 × marked items), aids per level (`app/lesson/aids.dart`:
  HSK 1 pinyin always + meaning once heard, HSK 2 the same since 28 Dec 2026, HSK 3 a tap = help so not passed, HSK 4–6 none,
  BCT as HSK 1–2). **BCT modules** are lessons too (`app/lesson/bct.dart`: `bctLessonChapter`, words as level
  101/102 `Word`s graded through `App.bprog`, never the HSK memory, no revisit and no seal); their marks live in
  `note['slb']` and the backup section `slb` (an older version refuses `sl` with a non-HSK id); the module page opens
  the lesson. **Review queue** (plan v8 D, `app/lesson/review_queue.dart`): every question missed on any try of a
  stage goes into `note['lq']` (backup section `lq`, merged per question by the day it last changed), whole
  (`QItem.toJson`/`fromJson`, words by id, the free answer by which task); due the next day, then (4 and 12 days since 24 Dec 2026, before 3, 7, 14, 30) days
  after each right answer (then it leaves), a miss starts again from the next day. A question that leaves is kept as a rested entry (`x`: `ok` learned, `gone`, `u` unscored; never due, `l` = the day it left), because backups and Drive sync merge the queue per question by `l` and a deleted one came back from the older Drive copy (QA N1, Dec 2026); rested entries have 300 places of their own beside the 300 waiting (`mostRested`), and lines rested unscored come back once any line gets a score (`micWorks`, 29 Dec 2026). A Tiru or Latihan bicara line followed without a score in a round (`ReviewQueue.followed`) is neither right nor wrong: it comes back in three days and rests after `unscoredMost` (2) such rounds, a line put off without a score counting one (also one stuck from before, `m` 0), so lines that cannot be scored never pile up; Home leaves Tiru lines out of its count when the phone cannot say lines back (`dueByChapter(talk:)`). A round is one chapter's due
  questions (≤ 8) opened with `LessonNav.open(app, id, review: true)`; Home's Today card shows "回 Ulang hari ini · n
  soal · bab · ±m menit" when no 回 revisit is due (the revisit still goes first and alone grants 好). Tiru marks a
  character heard in its syllable with another tone as "nada" (`SpeakResult.toneOff`), and the learner's line waits
  in a dashed bubble (`Bubble.dashed`) until it scores 80. **Feel** (plan v8 E, `ui/lesson/motion_fx.dart`): the right
  option pops and a wrong pick shakes (`Kick`), a right verdict's title bursts (`Burst`), 连 n shows from three right
  first answers in a row (`Hx.streak` at 3 and every 5th), a stage node stamps when it opens (`Unlock`), a passed
  stage (14 pieces) and a finished lesson or sealed revisit (26) rain paper (`Confetti`), `Hx.seal` on a pass; all
  still under `calmOf`. Background sound waits for Josh.
  **Audit 22 Dec 2026** (Josh: "Perbaiki"): a line of Tiru under 80 no longer locks the lesson. After `tiruTries` (3)
  scored tries, counted over redos (`triesOf`), it may be carried (`carried`, *Lanjut dulu*): it keeps its score, the
  stage passes and the line comes back in 回 the next day; a redo (`_redoLines`) asks only the lines still open. The
  mic listens 30 s at most (`TiruMic.limitMs`). 法 and 写 have at least five questions, so 80 % leaves room for one
  mistake (`_egMean`/`_egOrder` from the grammar point's examples). Never make a stage that a learner with a working
  microphone cannot leave. Home's Today card counts these stages (`lessonMeta`) while the lesson is under way, not
  the three pillars.
  v10.3 (Josh "Ikut semua saran", QA LR-B1/LR-M1, Dec 2026): Tiru never strands a learner without a microphone. A
  failed try (mic refused, no recognizer, the recognizer failing: `TiruMic.onTrouble`, `TiruMic.brokenErrs`; a try
  that heard nothing is only a try, QA R-M1) shows the card *Mikrofon belum bisa dipakai* with *Izinkan mikrofon dan
  coba lagi*; from the second failure on that line (`lineFails`; while the mic stays refused or the phone cannot
  listen, every later line at once; at once off Android) *Dengar dan ulangi tanpa nilai* passes the line without a
  score (ring "–", *Tanpa nilai*; not in the speaking average, `best` unset) and puts it in the review queue 3 days on
  (`ReviewQueue.later`; the close shows *+ Tiru bab ini* when `tiruLater`); the stage result counts them. In a review
  round such a line is not right and stays in the queue as it was. A score is always 1–100. At HSK 4–6 the other
  person's line stands above yours (dashed, hanzi only, *Lawan bicara · tidak dinilai*) and plays first after the
  typing dots (`_partnerOf`). 写 is word tiles at HSK 1–2 and BCT (`ChapterQuiz.writeTiles`), typed from HSK 3; a
  dictation never shows its pinyin and is left out with no voice (`canHear`). The review queue drops a Tiru line
  that is no longer in the dialogue. `LessonLex.pieces` keeps a character the word list does not know with the lone
  character before it (印尼, not 是印 | 尼). The painting leaves the cranes, stars and sun disc out on the lesson
  (`SkyCtl.bareOf`, `sky.bare`, `skyGround(bare:)`), so nothing crosses the step path or a long title
  (`screens_test` checks `SkyPainter.decorations` against the path). `GoBtn(fit: true)` (lesson `LMain`) shrinks a
  long label onto one line. `Native.androidTest` makes tests act as Android. Goldens of every stage screen:
  `test/goldens/lesson-v103/` (light/dark; `big-*` at 160 % text).
  v10.4 (Josh "Setuju keduanya", mockup v10.4, spec `echo-plan-14.10.md`, Dec 2026): **Latihan bicara** 练 (HSK 1–3):
  `make_shadow_app.py` (run by make_assets) gives each of the 120 talks of `content/shadow/shadow.json` a chapter of
  its level (`r`: `p` its pattern is the lesson's `pat:`, `g` one of the chapter's grammar points, `f` neither: the
  chapter with the fewest; at most ceil(talks ÷ chapters) a chapter, so 2–4 each) into `assets/data/shadow.json`.
  `app/shadow.dart` (`ShadowBook`, read on demand by `loadLesson`; `shadowOpen` = 仿 passed, the lesson done, or the Chapter Map counts the chapter finished (`ChapterProgress.mastered`: pillars, test-out, a seal kept in `sy.dn`, a level the realm credits; Josh, QA N4), read only;
  `ShadowMarks` `note['sh']` {talkId: [best, days, last day]}, backup section `sh`, merge keeps the larger),
  `ui/lesson/shadow_section.dart` (in the chapter sheet above the tabs: locked rows until 仿, Baru / Terbaik n),
  `ui/lesson/shadow_talk.dart` (both speakers' lines one by one, slow voice then the mic, 1–100 per line, 80+ goes on
  by itself; below 80, or helped at HSK 3, the line goes into the review queue (`ReviewQueue.missedLine`, the round
  finds it through `Lesson.lineOf`/`shadowLines`); no mic = no score, due 3 days on; an end card with the average).
  Three item types back (they had stood in for nearer ones in v10.3): **Cari di adegan** (`QKind.scene`, 识, first
  when the chapter's painting is on the phone (`ArtImg.hasScene`) and it has ≥3 `spot:` words: tap each word's thing
  in `LessonPic`, `SceneFindBox`, one miss allowed), **Pesan singkat** (`QKind.msg`, 懂: the lesson's `msg:` in a
  phone (`PhoneMsg`), three meanings (the others from other chapters' `msg:` of the level), `reply:` shown after),
  **Kejutan** (`QKind.surprise`, 懂: the `new:` line heard first, shown only after the speaker, answered with its
  `nkw:` words, its `nreply:` shown after as *Contoh jawaban* (`Verdict.label`); 写 then drops the same moment).
  `lesson_new_items_test` counts them over every chapter (since content 93e5b08 every chapter has ≥3 drawn spots); `shadow_talk_test`; shots `test/goldens/lesson-v104/`, `test/goldens/shadow/`.
  v10.5 (content v2, Dec 2026; content dbdedfd, mockup v8's items): three **picture items** from the lesson files'
  `pickpic:`, `notice:`/`nbody:`/`nq:` and `picbuild:` (format in `docs/bab-hidup.md`; `make_lesson.py` checks them and
  adds each heard line's translation and clip). **Dengar & pilih gambar** (`QKind.picHear`, 识, after the find in the
  picture: a dialogue line heard, its voice clip (`lessonSay(clip:)`); three word pictures with their
  hanzi (`PicChoices`, `ArtImg.han`, the hanzi alone when the pack is missing); HSK 1–3 up to 2, HSK 4–6 one; none
  without a voice; the line and its meaning show after the pick). **Baca email / pengumuman** (`QKind.notice`, 懂,
  HSK 4–6: `NoticeDoc` prints the block's notice with the paper pages' `PaperDoc`, email with 发件人/主题, a notice
  with its title and who put it up; one question per `nq:`). **Gambar + kata → kalimat** (`QKind.picBuild`, 写,
  HSK 4–6: a word picture and the word to use (`PicBuildCue`), typed; right when it is one of the accepted sentences
  or a sentence of its own that says both (`ChapterQuiz.picBuildFits`: Chinese only, two more characters than the two
  words), the model shows after as *Contoh jawaban*). Their `why:` lines (`QItem.why`) replace the part's default at
  the stage's end; the review queue keeps `why` and the clip. `lesson_stage_keyboard_test` (QA items 8, 9): the keyboard over every typed stage item (写 reply, 懂 surprise, 法 own sentence, dictation, picture + word; text 1.0/1.6) and landscape (stage, Tiru, Latihan bicara; a typed answer survives turning). `lesson_pic_items_test` (96 chapters: 117 heard, 60
  notices with 100 questions, 60 picture + word); shots `test/goldens/lesson-v105/` (`PICART=<dir>` with word
  pictures rendered from `content/art/words` shows the real ones).

## Content checks (v2.0.6, bab-hidup p0)

- `python3 mobile/tool/check_content.py` (needs `jieba`; CI: `.github/workflows/content-check.yml`, PRs and non-main pushes only) checks: chapter dialogues use no word above their level unless `content/review/known_above.tsv` lists it (baseline; `--update-known` rewrites it, only when Josh approves new words), every chapter's grammar points fit its dialogues and the generated map is current, no duplicate talk titles per language, core words have 4 meanings, art manifest has a licence, and no sealed words in public content. Lesson/story blocks (`content/lesson/*.txt`, `content/story/h*.txt`) and `content/story/cast.txt` are checked leniently (fatal only with `--strict`).
- Grammar placement since v2.0.6 (`make_syllabus_core.place_said`): a point goes only to a chapter whose dialogue sentences use it (a matching gives each chapter one first); points no dialogue uses stay in the grammar book only. A chapter must have at least one point, or the generator stops. Edit dialogues, never the placement rule.
- Finished chapters stay finished: `syllabus_core_v2.g.dart` freezes the v2.0 maps (never edit it); `note['sy3']` runs once and adds every chapter that was done under them to `sy.dn`. The HSK 2025 content patches (Dec 2026) did the same once more: `syllabus_core_v3.g.dart` freezes the maps, the grammar book's levels and the BCT modules' patterns before them, and the words they added (`syllabusWordsAfterV3`) (never edit it); `note['sy4']` adds every chapter done under them to `sy.dn` and gives every BCT module whose patterns were all practised its `sy.g` mark (modules keep no seal). And once more for the Content 3.0 package (Dec 2026, dialogues rewritten to the HSK 3.0 syllabus): `syllabus_core_v4.g.dart` freezes the maps of 01c22f9 (HSK and BCT core words and patterns; never edit it); `note['sy5']` adds every HSK chapter and every BCT module finished under them to `sy.dn` (a BCT module in `dn` stays done). And for the content audit of 29 Dec 2026 (patterns moved to the chapters that use them; only test builds had the maps before it): `syllabus_core_v5.g.dart` freezes ce9bc213, `note['sy6']`. **A map that changes again needs its own frozen copy, step and `syv`**: `map_frozen_test` holds a hash of the maps the last step leads to. Backups export `syv: 6`; restoring an older one re-runs the steps it lacks (`syv` < 3 all, `syv` 3 from sy4, 4 from sy5, 5 the last). The steps read the grammar book and the BCT bank, which a cold start loads after the first screen (`lazyExtras`), so they wait for both (`SyllabusEngine.extrasReady`; a restore with marks awaits `loadExtras`), QA R-M2.
- `TermHelp` (`term_help.dart`): the one-line explanation of Selesai, shown once; seen terms live in `note['tm']`.
- Cast: `content/story/cast.txt` (the learner is 你, cast `ni`, from the 你 profile in `app/me.dart` with tokens `{ME}` `{TA}` `{GUO}`; 王丹 is the close friend; roles approved by Josh). Every cast hanzi must be in the font subset.
- Review mode for Josh (plan 5.5; `lib/app/review.dart`, `lib/ui/review_sheet.dart`, `test/review_test.dart`): About › tap the heading 7× within 1.5 s per tap (5× toggles the frame meter; going on to 7× toggles it back, so the meter ends as it was, and opens the review). Per level and chapter it lists the core words (4 meanings + example), both dialogues line by line (title, each turn's other-person line and model answer, closing), the grammar points, and the lesson block / story fields when `assets/data/lesson.json` / `story.json` exist (looked up in the asset manifest; absent = hidden). Each row: ✓ ok, ✎ ubah (note), ✗ buang, stored in `note['rv']` as `{"kind:id": [verdict 1–3, yyyymmdd, note?]}` (kinds `w` word id, `d` `<talkId>:<turn>:a|b` / `:t` / `:c`, `g` point id, `l`/`s` `<chapter>:<field>`; a word or point shared by chapters has one mark). "Salin hasil" / "Bagikan" export one text (`# huhu-review 1`, then `verdict⇥kind⇥id⇥date⇥note⇥text`). Apply it with `python3 mobile/tool/apply_review.py export.txt`: upserts `content/review/status.tsv` (kind kata/dialog/pola/pelajaran/cerita, id, status ok/ubah/buang, date, note; newest date wins) and prints the edits with the file to change; it never edits content. `Review.levelReviewed` / `reviewedLabel` (every row of every chapter of a level has a verdict) gate the "Diperiksa penerjemah Mandarin" line, shown nowhere yet.

## Pictures (art)

- Huhu's own "ink and seal" pictures, drawn in code: `python3 mobile/tool/make_art.py` writes the SVG sources to
  `content/art/{cast,scenes,words}/` with `manifest.tsv` and `LICENSES.tsv` (every row "karya sendiri"); `--check`
  (no `<text>`, no images or links, a licence per row), `--render` (cairosvg + Pillow: WebP, words 256 px, scenes
  720 px, into the git-ignored `mobile/android/art_pack/src/main/assets/art/` with `index.txt`), `--samples DIR`.
  The drawing lives in `mobile/tool/artlib/` (palette in `ink.py`, the chapters' story pictures in `story/`, the fixed cast in `cast.py`, place templates in
  `places.py`, one scene per chapter in `scenes.py`, word pictures in `words_*.py`). A `spot:` line in a lesson
  file places a thing in its chapter's scene (`lesson_keyboard_test` checks that every one with a word picture is
  drawn). Never third-party art, photos or AI image models; no text inside.
  Batch I (UI audit round 2, QA UR2-1..4, Dec 2026): `scenes.py` `CHAPTERS` gives each chapter its own place and
  draws the lesson's `cast:` who are there (你 as `ni`, an ink figure from behind, in front; `OFF` lists cast left out
  with the story's reason; unnamed roles from the dialogue's other part). `make_art.py` also writes
  `scene_cast.tsv` (place, people drawn, left out) and `spots_no_art.tsv` (spot words with no picture: no dot, the
  lesson leaves them out); `scene_spots.tsv` person rows carry the box they cover. `--check` fails when the drawn
  cast differs from `cast:`, a thing sits on a person or a spot leaves the band (x .07–.93, y .17–.83) that a 2 : 1
  box still shows; `--fit-spots` moves the lesson `spot:` coordinates the least needed to pass. `LessonPic` keeps
  its box no wider than 2 : 1 and places dots with the cover crop (`scenePoint`). `test/scene_cast_test.dart`.
- **The pictures are part of the app itself, on Google Play too** (Josh, 28 Dec 2026: no download of their own, so Chapter 1 is whole from
  the first start; ≈16 MB). `app/build.gradle.kts` adds `art_pack/src/main/assets` (a plain folder now, no Play pack) to the app's assets in
  every build; the Play workflows stop when the bundle has no `base/assets/art`. `ArtPack.kt` reads a picture (`artRead`, the list is
  `index.txt`); `lib/ui/art_img.dart` (`ArtStore`, `ArtImg`) loads, caches (20 MB) and fades in, and falls back to the
  hanzi (words) or nothing (scenes, people). Word pictures go on the card's back only (the front would give the
  meaning away) and in the peek. CI renders them next to the speech-model step.

## Pinyin at HSK 1–2 (Josh, 28 Dec 2026: "seharusnya ada pinyinnya semua, bukan hanzi aja atau double hanzi")

- On the chapter and module pages, in every stage, question, result, revisit, Latihan bicara and skip test of HSK 1–2 and BCT each hanzi has its
  pinyin, and nothing writes the same hanzi twice. `ui/py_scope.dart`: a page sets `PyScope.forLevel(level, bct:)` once; pieces ask it through
  `PyLine(zh, py:)` (a line under a Chinese text), `hanWithPy` / `castNamed` (a word or name inside a sentence), `pyInText` (the Chinese inside an
  explanation), `pyOf`. A new widget on such a page uses these. Bare on purpose: the word of a tone question, and the seals.
- There a speaker is a letter, not a hanzi (路 before 你好 read as its first word); no question gives a word by its pinyin alone (`_easy` in
  chapter_quiz.dart). Words of a formula (动词, 主语…) and 点儿 have their readings in `_more` (reading.dart).
- `beginner_pinyin_test` opens every stage and question of every HSK 1–2 chapter and BCT module and reads the page: run it after a change to the
  lesson or its content. `--update-goldens` writes `goldens/py/*`: look at them.

## Audit fixes and store pictures

- **Audit fixes, 28 Dec 2026 (nine findings)**: `tr:` in `content/mock` translates the whole text, never a summary (`whole()` in make_mock.py
  refuses short ones); what is heard at a level comes from sentences of that level (`too_hard` in make_grammar.py → `GOwn.hard`, `App.sayable`);
  `NeuralAsr.kt` keeps a 3 s microphone buffer and drains it at the end; `BackupFile.kt` keeps the bytes in `cacheDir/pending-save.huhulingo` until
  the folder is picked; a client of Speak BCT is named through `clientFor(client, lang)`; "Yang baru" has six pages (one about the voices).
- **Audit in rounds, 28 Dec 2026 (Josh: until a whole round finds nothing major)**: `lesson_answers_test` = every question of every lesson has one right
  answer the learner can give (`SEEDS=` for more draws). Malformed notes never break a page (`PaperKeep`, `ReviewQueue.live`, `newsDue`). The steps of a round:
  progress of 2.0.9 opened and backed up both ways, a restless thumb on new seeds (`monkey_test`), every lesson played to its end, a year of study, all tests.
  Also play made-up learners for months and look at what they get (realms, answers a day, words waiting): the two worst bugs showed only there.
- **Audit, 29 Dec 2026 (`qa_round1_test`)**: every practice that is no HSK word answer calls `LM.addDay()` (business words, grammar, Sharp Ear, tone pairs,
  dictation, lesson stages, papers, speaking), else its day breaks the streak and brings the reminder; `LM.onPractice` tells the reminder. A clock drawn with an
  `AnimationController` (the way on after a right answer, a question's time) needs `AnimationBehavior.preserve`: with the phone's animations off Flutter runs it 20
  times faster. A line said to a microphone that hears nothing may be carried without a score after three silent tries (`silentMost`). `_bctMovedV4` / `_bctNewV4`
  (syllabus.dart) = the business words whose module changed after 2.0.9: move another one and it goes there too, or finished modules open again. Pieces in order
  are judged by `sameOrder` (reading.dart). **What is asked by ear has its recording** (QA E1, `heard_only_test`): `LM.said(zh, pinyin)`
  (`VoicePack.says`), `BctEngine.said`, `paperHeard`, `ReviewQueue.mute`; a new listening question asks one of them. A word asked in a reading that has no clip
  is never said in another one. Two BCT choices share no meaning in any of the four languages. A page with margins of its own (HSKK intro and results) takes the
  whole width of a tablet lying down, never a narrow box (designer D3).
- **Audit round 2, 29 Dec 2026 (`qa_round2_test`, `role_keyboard_test`)**: `app.listenBroke` = the last try ended because no recognizer worked (offline, without
  the speech model, or the learner stopped waiting for the model; `timesLeft` = the app going out of sight does not count): a page that needs the microphone treats it like a refused one and has a way on (`TiruMic.onTrouble`, HSKK's *next* = `HkTask.mute`, no score and no history when nothing was heard; the BCT quiz's *skip*, which leaves the round). The test runs every speaking page under seven troubles. A stage's next
  question starts at the page's top (`_top`). Time words that may stand before or after the person: `_when` in reading.dart, whole words only. A progress
  file the phone refused to read at two starts is moved aside as `.refused.damaged` and comes back by itself once it can be read, unless the key was
  written or deleted since (`FileBackend._bringBack`).
  What rests at the bottom of a `RestPage` takes at most 72 % of it and scrolls when it is taller, and the revisit's role page scrolls as one when its
  task is long (K-M1, `role_room_test`; `ALL=1` = every chapter): look at 360×640 with 160 % text after a change there.
- **A date that stood far ahead** (`app/clock_mend.dart`, 28 Dec 2026): `mendClock` (start, resume, after a restore or sync) turns days more than 30 ahead
  into today: words, grammar, BCT words, the weekly test, revisits, the review queue. A new kept day further ahead than that must be left out there.
- **Play Store pictures (Josh, 28 Dec 2026)**: Huhu stands on every one, from head to toe, and the first is a poster ("Ayo belajar bersamaku!", no
  price word such as "Free": Google advises against it). `art/huhu_full.py` = eight poses: the app's own head unchanged, a chubby body, short arms from under the
  chin, a sticker's white rim. Never 3D, never bigger eyes, no pipe-like arms (he refused all three). In every pose both arms are whole: a full
  ink line, a paw in sight, nothing covering them. `art/flat_scene.py` (scenery, `shoot`),
  `art/make_listing.py` (texts in `CAP`: Huhu talks like a friend, and only about what the screen under it does), `art/make_banner.py`. Eight pictures a
  device at most. The old painted sky (`banner-sky.png`) is gone.

## Android release build

- **R8 minification & resource shrinking** (`mobile/android/app/build.gradle.kts`, `mobile/android/gradle.properties`):
  release builds enable `isMinifyEnabled = true`, `isShrinkResources = true`, and `android.enableR8.fullMode=true`.
  All keep / suppress rules live in `mobile/android/app/proguard-rules.pro`:
  - No broad library keeps (25 Dec 2026, after Play Console's "R8 optimization" advice): Flutter, Play Billing, Play
    services and the manifest's components bring their own rules, so `-keep class some.library.** { *; }` is never
    added back. Dex 2.45 → 1.81 MB. Checked by running `:app:minifyReleaseWithR8` with old and new rules: every class
    and member `libflutter.so` and sherpa name, and every manifest component, is still there. Not yet run on a phone.
  - `-dontwarn com.google.android.play.core.{splitcompat,splitinstall,tasks}.**`: silences missing-class errors from
    Flutter's optional deferred-components embedding without adding a Play Core dependency.
  - `-keepattributes *Annotation*,Signature,InnerClasses,EnclosingMethod` + `-keepclasseswithmembers` for
    `@android.webkit.JavascriptInterface`: keeps the anonymous `XcLegacy` bridge class and `done(String)` used by
    `assets/legacy.html` under R8 `fullMode`.
  - `com.k2fsa.sherpa.onnx.**` + `native <methods>`: JNI classes, constructors, fields, and native methods read by name
    from `libsherpa-onnx-jni.so` (`NeuralAsr.kt`).
  - Play Asset Delivery (`com.google.android.play:asset-delivery`, `AsrPack.kt`) ships its own consumer rules; no
    extra keep rule was added.
  - Play In-App Review (`com.google.android.play:review`, method `askReview` in `MainActivity`) ships its own consumer
    rules. Asked at most twice, ~1.8 s after a 好 seal at a chapter revisit: after the first sealed chapter and after
    the fifth (`_askReview` in `ui/lesson.dart`, `reviewDue` in `app/lesson/marks.dart`); `note['ar']` counts the
    asks whose Play flow completed, so a failed request (no Play) is tried again at the next seal. Settings › Help has
    "Rate on Google Play" (`openPlayPage`: market://, else the https page). No reward, no question first, nothing
    filtered: Play decides whether the sheet shows, and the app never learns what the person did (Josh, Dec 2026,
    marketing audit: ethical review asks only).
- **Reading R8 failures:** locally inspect `mobile/build/app/outputs/mapping/release/missing_rules.txt` after a failed
  release build; in CI check the `"Build signed APK"` step of `.github/workflows/build-apk.yml` or `build.txt` on branch
  `ci-out/main` (pushed by `.github/workflows/flutter.yml`).
- **Offline speech recognition (`mobile/tool/fetch_sherpa.py`, `AsrPack.kt`, `NeuralAsr.kt`, since v2.0.6):** downloads
  `sherpa-onnx-2.0.3.aar` (~50 MB) and `sherpa-onnx-streaming-zipformer-small-ctc-zh-int8-2025-04-01` (26 MB,
  Apache-2.0; notices in `mobile/assets/legal/licenses.txt`; Josh, 30 Dec 2026: the smaller one instead of the 73 MB
  transducer. On people's recordings: syllables with tones wrong 5.8 % of a sentence instead of 3.2 %, words the same).
  **It takes no hotwords: `createStream` with any text ends the whole app** (`EXIT(-1)`), so nothing hands it words any more.
  `fetch_sherpa.py` writes its two files (`model.int8.onnx`, `tokens.txt`) as plain files into
  `mobile/android/asr_pack/src/main/assets/sherpa/asr/` (gitignored, never committed; cached in CI with
  `actions/cache` keyed on `hashFiles('mobile/tool/fetch_sherpa.py')`). No `.tar.xz`, no unpacking on the phone, no
  `org.tukaani:xz`. That one folder is used two ways:
  - **Play bundle (`XC_PLAY=1`):** `settings.gradle.kts` includes `:asr_pack` (`com.android.asset-pack`, pack
    `asr_pack`, delivery **on-demand**) and `app/build.gradle.kts` adds it to `assetPacks`. Play downloads it the first
    time a speaking screen opens (`AsrPack.fetch`, `com.google.android.play:asset-delivery:2.3.0`); progress goes to
    Dart as `asrEv` `{t: dl, v: %}` / `{t: wifi}` (Play's cellular / update question, `showConfirmationDialog`), and
    the model is read straight from `getPackLocation("asr_pack").assetsPath()/sherpa/asr/` (file paths, no copy).
    `build-apk.yml` / `play-test.yml` fail when the AAB lacks `asr_pack/assets/sherpa/asr/` or has it in `base/`.
  - **APK shared outside Play (no `XC_PLAY`, also debug):** the same folder is added as an extra `assets` source dir,
    so the APK stays one file that works offline; `NeuralAsr` loads it through the AssetManager (`assets/sherpa/asr/`,
    no copy on disk). `build-apk.yml` fails when the APK lacks it.
  - **Old copy:** builds before v2.0.6 unpacked `asr.tar.xz` into `noBackupFilesDir/sherpa/asr/` (~73 MB, plus a
    `.ready` stamp and the retired `sherpa/tts`). `AsrPack.cleanOldCopy` deletes the whole `noBackupFilesDir/sherpa/`
    on startup ("ready", off the main thread).
  - **When it loads:** never at app start. Speaking screens (`SpeakArea` in `word_ui.dart`, HSKK run, Bicara BCT,
    daily talk) call `app.prepareSpeech()` in `initState` (Dart `asrPrepare` → `NeuralAsr.prepare`: download if
    needed, then load on the file thread). `listenRaw` and the BCT `talkAudioSend` calls wait for it; the learner's
    stop (`Native.listenStop`) ends the wait. Notices: `spkPrepDl` (download %), `spkPrep` (only when loading takes
    over 0.7 s), `spkPrepWifi`, `spkPrepFail`. When there is no model (`none`) or it fails, Android `Listen` is used.
    `canListen` answers true for a Play install whose pack is still a download away; `talkAudioSupported` only when the model is here
    (28 Dec 2026: on mobile data it is not fetched, and a recording nobody can read was always "not heard"; such a phone listens live).
  - **One lock (v2.0.6 force-close fix):** `recognizerLock` guards getting, using and freeing the native recognizer.
    Every session/job takes a use (`acquire`, which loads if needed) and gives it back (`putBack`); `createStream`
    runs under the lock. `unloadRecognizer` (`onTrimMemory`) and `release` (`onDestroy`) never free it while a use is
    held (they mark `freeWhenIdle`; the last user frees it) and never take the lock on the main thread. A load
    failure sets `initFailed` for the run (then Android `Listen`).
  The pre-v2.0.6 arm64-v8a APK was **114 MiB (119.2 MB)** with the xz pack;
  sizes since v2.0.6 have not been measured (the v2.0.7 notes estimate the sideload APK about 30 MB smaller; record real sizes from the CI summary `apk_size` and Play Console when known). `flutter.yml` keeps the APK out of `ci-out/<branch>` (GitHub 100 MB
  git file limit) and publishes it as a GitHub Release asset (`XueCiMandarin-alpha.apk`) on `main`.
- **Chapter dialogue voices (v2.0.6 "Bab Hidup", `mobile/tool/make_voice.py`, `VoicePack.kt`, `lib/app/voice_pack.dart`):**
  Recorded clips (Qwen3-TTS; no Kokoro clip is left anywhere, Josh, 31 Dec 2026) for every line of the HSK 1–6 chapter dialogues (`h1-01`…`h6-40`
  in `content/speak/daily_talk.json`) and, since voice-pack-v8, the BCT modules' (`ba-`/`bb-`; who speaks = `bctTalkWho`, held against voices.tsv by `voice_pack_test`): `<talkId>-<turn>-zh[-<variant>].webm` for the other
  person's lines and `<talkId>-<turn>-re<k>.webm` for their answer to the learner's k-th role-play pick (`pick` lines);
  你's own lines (`ex`) have theirs in say-pack (or the learner's own recording); turn 4 = the
  closing line; a `{slot}` line has one clip per variant, `DailySession.variantIx`), Opus mono 16 kbps WebM (24 up to v7). Who speaks:
  `content/story/voices.tsv` (`make_voice.py --map` rules, `--check` and `test/voice_pack_test.dart`
  check it): a friend, classmate, flatmate or the manager is that cast member; a stranger (doctor, clerk, landlord…)
  is an unnamed role `role:<hanzi>:<m|f>` with a voice outside the cast (`make_voice.py ROLE_VOICES`), shown by its
  hanzi and no picture (`castLabel`/`roleName`, lesson.json `talks`, `Lesson.talkWhoFor`). Clips are **not in git**: made with `make_voice.py --gen` (sherpa-onnx, read back by the zipformer, see
  its docstring). **All voices are one file, `huhu-voices-v5.zip`** (Josh, 28 Dec 2026: few files; six packs before), which he uploads to the
  pre-release `voice-packs` (a cloud session cannot upload a zip). To record what changed: `tool/make_fix_voice.py` `--list`, `--gen`, `--zip`
  (steps: `HANDOVER.md` section 5; a reading put right in `voice_reading.py` counts as a change). The Latihan bicara lines
  (`make_shadow_voice.py`, named by the line's `clip` in `content/shadow/shadow.json`, `<talk>-<nn>`), and the
  simulations' listening part (HSK 1–6, BCT A and B) (`make_mock_voice.py`, list in
  `content/mock/clips.tsv`): a clip's name is a hash of its words (`VoicePack.paperClip`), so after editing a heard
  line in `content/mock` run `make_mock_voice.py --list` (`paper_voice_test` fails until then) and the page is silent
  until the pack is made again. A page plays its clips only when it has all of them (`PaperScreen._play`); with
  the recordings a phone without a Mandarin voice gets the listening part too. The words are read by
  `tool/voice_reading.py`, not by Kokoro's own lexicon (it says 多长 zhǎng, 教汉语 jiào, 一下 yī xià): a character with
  several readings that comes out wrong gets a line in `FIX` (a group in the pattern = the character meant; the text's own pinyin: `READINGS`/`AROUND` in make_speak.py). A lesson line plays through
  `sayLine(DLine)` / `DLine.voice` (never pass turn and part by hand: the closing line is turn 4 `zh`, a slot line needs
  its variant), a whole dialogue through `sayLines`. CI (`tool/fetch_voice_pack.sh`, SHA-256 of
  each zip checked, a later zip in `PACKS` lies over the earlier; a missing one stops alphas, Play tests and releases, not a `[no alpha]` push) unpacks them into one folder
  `mobile/android/voice_pack/src/main/assets/voice/` (gitignored; one `index.json` with all lists). **The voices come with the app,
  on Google Play too** (Josh, 28 Dec 2026: no download of their own): inside the APK, and in the Play bundle in the **install-time** asset pack
  `voice_pack` (Play installs it with the app in one download; the AssetManager reads it like the app's own assets), so the base module stays
  small, since Play limits that one more than the whole. Not yet tried from Play: check it in an internal test,
  build-apk.yml stops when the bundle has no `voice_pack` (`noCompress` webm, MediaPlayer by fd, a copy when that fails; 25,599 clips,
  116 MB in all: 96 made with Qwen3-TTS, 21 by people). Only the speech model is still a Play download. There is no
  size to stay under (Josh, 28 Dec 2026: no 200 MB rule; Google's own limit for an app from a bundle is 4 GB compressed): add what helps learning,
  and say what it weighs. Clips are named by place, not words: when dialogues change before a new
  pack, `tool/make_voice_stale.py --base <commit> --pack <zip>` lists the clips to skip (used for v6, retired with v7:
  see its docstring). Dart: `VoicePack.instance.has/play/stop` (+ `variant`, `slow` = time-stretch, never pitch),
  `playClip(name)` for a Latihan bicara line (`shadow_talk.dart` `_say`; a review-queue line `sh…` + line number
  finds the same clip through `clipFor`); `play` → false = no such clip. A line of the daily
  talk with an adaptive answer in front plays that answer's clip first (`VoiceLine.lead`). Licence: `content/story/VOICE-LICENSE.md`, `assets/legal/licenses.txt`.
- **Made voices are Qwen3-TTS since 31 Dec 2026** (`mobile/tool/make_qwen_voice.py`; steps and state: `HANDOVER.md` section 5): only made clips are replaced, never a
  person's (`h:`, `s:`, `p:` in words.tsv). Words = Serena; the cast = `content/story/cast/*.flac`, approved by Josh and never made again; never Dylan or Eric (dialect).
- **Speaking pages' voices (28 Dec 2026, `tool/make_speak_voice.py`, list `content/speak/clips.tsv`):** HSKK (all but
  the texts read aloud), the BCT sentences, the clients of Bicara
  BCT (`talk/voice_lines.dart`, a man or a woman by `clientVoice`) and its model sentences. A clip is named after its words
  (`VoicePack.lineClip(zh, who:)`), and `speak()` in word_ui.dart plays it by itself when it is there. After editing such a line run
  `make_speak_voice.py --list` (`speak_voice_test` fails until then); it is silent until the pack is made again.
- **The sound path wakes first (`AudioWake.kt`, 28 Dec 2026):** a speaker or Bluetooth that slept loses the first second of what is played,
  so every clip starts only when an unhearable track really runs. What plays by itself calls `Native.audioWake()` and waits 700 ms.
- **The start must not look like progress (28 Dec 2026):** the reward check writes `{v: 1}` on a new phone, which once counted as progress and
  let the tour replace the welcome. `startHooks` asks `FirstSteps.due` before anything else, and `hasAnyProgress` counts only given rewards.
  `App.liveInTests` runs a test with those start checks on.
- **Downloads sheet (27 Dec 2026, Josh's idea; `PackDownloads.kt`, `app/downloads.dart` `Downloads`, `ui/downloads.dart`, texts
  `app/downloads_i18n.dart`):** a small button under Settings on Home (`DownloadBtn`, in `HomeSceneBox`; not on the beginners' Home), there
  only while the speech model is missing; Settings › Data keeps a row. States per pack
  (`asr` alone since 28 Dec 2026): here / none (this install cannot have it: not listed) / idle / wait / dl / fail, from `packStatus` and `packEv`.
  **Play asks about mobile data only above 200 MB, and our pack is smaller**: so the app asks (`askD`), "wait for Wi-Fi" is kept in
  SharedPreferences `packs` and starts on an unmetered network while the app is open, and
  `asrPrepare` answers `none` there when the phone has a recognizer of its own (`PackLogic.holdModel`). Never fetch a pack over a metered
  network without that yes. A pack that arrives calls `Downloads.onHere` (wireSheets). The APK outside Play has every pack inside, so real
  downloads can only be tried from a Play internal test. `downloads_test` → `goldens/dl-*`.
- **ABI splits & native libs (`XC_ABIS`, `packaging.jniLibs.excludes` in `build.gradle.kts`):** sideload/alpha APKs build
  `arm64-v8a` only (`XC_ABIS=arm64-v8a`); Play AABs build `arm64-v8a,armeabi-v7a` (before v2.0.6: estimated ~105 MB 2-ABI
  AAB, ~89 MB per-device Play download; since v2.0.6 the speech model is an on-demand pack outside that download, new
  sizes not measured). Because Flutter's Gradle plugin injects its default ABIs (`armeabi-v7a`, `arm64-v8a`,
  `x86_64`) into `ndk.abiFilters`, `build.gradle.kts` also enforces `packaging.jniLibs.excludes` for every ABI outside
  `targetAbis` and excludes unused `libsherpa-onnx-c-api.so` and `libsherpa-onnx-cxx-api.so` (`libsherpa-onnx-jni.so`
  only needs `libonnxruntime.so` + Android system libs, verified by `readelf -d` in `flutter.yml`).
- **Speech recognition order (`MainActivity.kt`):** the bundled offline `NeuralAsr` first (with DC-blocking, soft gain normalization and silence
  padding), Android `Listen` (`SpeechRecognizer`) only if needed.

## CI

- **Branches:** `main` is the release line. Work goes on a feature branch, merged into `main` via PR when Josh approves,
  then deleted. Keep `backup/before-author-rewrite`, `aab-out` and `ci-out/*`.
- `.github/workflows/flutter.yml` (every push to `main`, manual): assets → pub get → analyze →
  `tool/test_android_logic.sh` (`BackupInbox`, `DriveRotation`, `TalkHypotheses`) → Flutter tests → goldens (vs
  `goldens-ref`) → Kotlin/Gradle compile check + `:app:testDebugUnitTest` (JUnit 4: `XueciStreakWidgetTest`,
  `XueciWordWidgetTest`, `DriveSyncTest`, `VoicePackTest`, `PackDownloadsTest`) → optional alpha APK. Logs/summary go to `ci-out/main`.
  `[no alpha]` = checks only (no APK/alpha); a run started by hand always publishes an alpha, so only when Josh says "build"; `[skip ci]` = skip CI (docs/store text only). All workflows pin Flutter
  **3.47.7**.
- `.github/workflows/build-apk.yml`: official release (`vX.Y`, manual or `[release final X.Y]` on `main`): publishes
  the signed APK on the release, encrypts the Play bundle to `.github/aab-public.pem` (AES-256 + RSA-OAEP, 90 MB parts
  `XueCiMandarin.aab.enc.*`) and force-pushes it to `aab-out`. Refuses an existing tag unless `replace` is requested.
- `.github/workflows/play-test.yml` (manual): Play test bundle `<pubspec version>-beta.N` (upload key only, artifact only).
- `.github/workflows/flutter-sdk.yml` (manual): packs `dev-flutter-sdk` for cloud sessions.
- Cloud agents cannot delete releases/tags/branches via proxy (403) or download CI artifact zips; read CI logs from
  `ci-out/main` instead.
