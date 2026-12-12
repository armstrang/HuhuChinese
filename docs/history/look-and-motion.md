# Look and motion: v14 rounds (moved from CLAUDE.md)

Moved out of `CLAUDE.md` on 12 Dec 2026 to keep the rules short. These notes still describe how the app works today;
the rules for motion and look stay in `CLAUDE.md` under *Look and motion*.

  - **v14 · 100 %** (Dec 2026, Josh: "terapkan semua … sampai 100%", the prototype "XueCi Kabut Hidup" on every
    screen): the accent follows the painting (`Th.acc` = `SkyPal.primary`: pagi terracotta, sore blue, malam/black
    peach, giok green, giok malam mint; the realm widget's Start is `wr_go`), the greeting follows the chosen
    painting (`App.dayPart`, auto = the clock). Shared pieces in `kit.dart`: `ScreenTitle` (Newsreader on the sky,
    `brush` for 商海), `SecTitle`, `GoBtn` (accent pill + light round mark, ink ripple from `Press(ripple:)`),
    `Tonal`, `SoftPill`, `HanTile`/`TileGrid` (four pastel tiles with live lines, `App.tileLive`), `SegPill` (sliding
    accent thumb), `KindCard`, `SealTile`, `WordChip` (tap/hold → `peek.dart` card grown from the chip), `RoundBtn`,
    `Paper`, `FillBar`, `WriteIn`, `Ruby` (pinyin over hanzi). Sheets: grab handle, Newsreader titles. Quiz: `_Seg`
    progress, `OptBtn` with a 对/错 stamp and shake, feedback on paper. Soul Sea: `soul_dial.dart` (`SoulDial` ring
    that turns to the chosen element, `WordOrb` with `core`/`labels`/`feeds`, `ElPanel`, `Journey` 14-day bars).
    商海 (`bct_stats.dart` = "Lautan Niaga"): city card with crowned buildings (pagoda, mast lamp, set-back, tank),
    a pin over the chosen one, round arrows, panel with the topic's two-character seal and name from
    `data/bct_topics.dart` (all 98 topics, 4 languages), the wooden 算盘 with diamond beads + a swipeable rod panel
    (`bctPendingAct` new/review/quiz, 通 → the building nearest 60 %), the ledger. Brush subset now also holds the
    topic seals and 本时利信通海 (`make_v14_fonts.py BRUSH`). Light ink on the painting (giok, night) gets a soft
    dark shade, dark ink a sky halo (Home realm, BCT rank). `contrast_test` treats text scrolled under the tab bar
    and the Soul Sea seal as covered.
  - **v14 · hidup** (Dec 2026, Josh: "instant and measured", "HSKK messy", "Ujian lacks a progress picture", "not
    alive yet"): Quiz and Cards start at once on every unit of the level (`App.runPool`, `qUnit` 0 = all, `qN`
    5/10/20, `cN` 10/15/25 in `hsk16_ui` as `qsc`/`qn`/`cn`); the header shows one `ScopeChip` (tune.dart) that
    opens the Atur sheet (type, level, unit, length); the result card (`_Summary`): `ResultRing`, a 好 `Stamp`
    from 80 %, the change against the last round of that kind (`xc_note.rq`), time, grown/streak/again tiles,
    "Redo the misses" (`Runner.redoMissed`) and "n more"; the grown words fly into the seal (`SealFlight`, the seal
    swells on `SealFlight.pulse`). Segments fill the moment an item is answered, "+1" rises over a right one, three
    right in a row glow gold. List: one level pill, a rail of unit chips, a divider per unit when every unit shows
    (`unitBy` defaults to 0); the floating title names the unit under it ("Daftar · Unit 03", divider positions
    noted while on screen in `_at`). HSKK is a hub of three modes (`hskkHubMode`: HSKK, Shadowing, Conversation)
    with one big microphone each and a 7-day speaking strip (`_SpeakStrip`: `SpkLog.spoke/days`, kept in `xc_spk`
    as `d` = {day: [answers, score sum]}, 30 days, in backups; fed by HSKK marks, the first try of each shadowing
    sentence and each conversation reply); Shadowing/Conversation preview today's sentence/situation and open their
    screens at that level/situation (`shadowStart`, `dailyStart`); Bicara BCT the same (`talkHubMode`,
    `shadowStartBook`). Ujian: `_ProgressCard` (tabs solid words by week = `LM.solidTrend` from `Mem.k` with two
    dashed weeks at the forecast's pace, simulations vs 60, accuracy by day = `LM.dailyAcc`), readiness per section
    in the hero (`LM.skillReady`), `_StagePath` 初中后圆 with the 圆满 date; in the BCT world `_BctProgressCard`
    (rank pillars `_RankPillars`, practice papers vs the next rank's pass line, the ledger's 14 days `ledgerDays()`;
    nothing new stored). `TrendChart` (draws itself, finger reads a point, pass label on the far side of the last
    point), `Count`/`RollNum` count numbers up. Tests: `progress_test`, `v14_test` hub/round/bct progress/list
    unit shots.
  - **v14 · cepat** (Dec 2026, Josh on alpha-56: "back to Home lags", "BCT tiles have no motion", "back from inside
    BCT A/B lands on Home", "a native's creative right answer scores low"): back returns to the screen a page was
    opened from (`App.cameFrom`, `backTarget()`, cleared on tab roots; used by the back button, the arrow and the edge
    swipe); BCT study modes (words/cards/quiz) grow out of the tapped tile (`ZoomSwap` in motion.dart); while the
    stage moves pages `blurLive` turns backdrop blur off (frosted fill stays) and the qi clock, sky and ink wash hold
    still, so only the moving page is drawn (`perf_nav_probe_test`, PERF=1). Bicara BCT practice: each task's action
    words gain their other business ways of saying it (`widenAction`, `_sameAction` in practice.dart); the task's
    detail said firmly in other words scores 6 (`practiceDetailFirm`); refusals (不了/做不到) never pass; off the task
    the client asks the same question again (B keeps no hints). `talk_creative_test`, `nav_back_test`.
    Round 2 (Josh's screen recording of alpha-57): the real "lag" was Home drawn as nothing while a page closed (the
    stage's moving stacks gave pages loose constraints, Home14 shrank to 0×0): every stage page is now
    `SizedBox.expand`; a closing page is drawn from a picture of its last look (`_takeShot`, `toImageSync`), since
    leaving a run clears it at once; `backHook` is taken in `build` only by the open screen (`app.screen` check), so
    a page built during a move no longer steals the back button (Bicara BCT A/B → Home). `page_motion_test`
    (FILM=1 → `test/film/`, not committed).
  - **v14 · mulus** (Dec 2026, Josh's grill answers on alpha-58: "still laggy" on a Snapdragon 8s Gen 4, BCT B needs
    guiding words, HSKK like the real exam): a hidden frame meter (`frame_meter.dart`; Help › About: tap the heading 5× (7× opens the review mode below and puts the meter back);
    `note['fm']`; each page change records Flutter's own frame timings on the phone, ui/gpu worst/median, in a pill at
    the top); page springs quicker (`Spr.zoom` .36/.92, `Spr.close` .3/1, stage `eps` .004), a closing page and its
    own painting fade before they are small (no dark block over the tile), Home dims less. HSKK follows the real
    paper (`hkPaper`): Dasar 听后重复 15 · 听后回答 10 (new kind `a`, `#A` in 1-dasar.txt, 101 questions with
    keywords and 4-language translations, scored by `scoreTalk` with a short-answer weighting) · 回答问题 2; Menengah
    听后重复 10 (`x`) · 朗读 2 (for 看图说话) · 回答问题 2; Lanjutan 听后复述 3 · 朗读 1 · 回答问题 2; heard parts
    (`hkHeard`) show no text before the answer, also on the hub; question pinyin for Dasar and Menengah; Dasar's read
    aloud stays as free practice. BCT B tasks show two harder hanzi-only words (the recipe's hint slot).
  - **v14 · tinta** (Dec 2026, Josh: the alpha-59 motion "uglier", "make it one with the app"): one motion language
    replaces the zoom out of the tile. A page **rises like paper** on the painting (24 dp + fade, `Spr.rise` .3/1; it
    brings its own still low painting `_PageGround`), the screen under it steps back to .97 and dims 8 %; it **sinks**
    (18 dp, `Spr.sink` .22/1) from a picture of its last look; the tile's hanzi seal flies on an arc to the page's back
    button and back into the tile (`SealHop` armed by `HanTile`, landing on `HopTarget` measured at rest, `_Hop` in
    stage.dart); tab screens cross-fade with a 16 dp shift (`Spr.tab`); the edge swipe slides the page right; content
    inside a page swaps with `inkSwap` (8 dp, 180 ms: quiz/cards runs, BCT study, grammar); BCT study modes rise and
    sink the same way (`ZoomSwap`). Quiet background: the sky stirs only on Home (`PaintedSky(live:)`, still
    elsewhere), qi only on Home and in a tribulation (its slot stays in the shell's Stack: a missing child shifted the
    stage and rebuilt it), the orb holds while pages move. `preview_film_test` (PREVIEW=1 → `test/preview/`, joined
    into a video with ffmpeg) films it for Josh before a build. Polish (8/10 → 10): rise 32 dp with the fade along
    70 % of the move (`Spr.rise` .36/1, `sink` .26/1, `tab` .3/1), the seal 34→30 dp with a lifting shadow on a 36 dp
    arc, tabs fade old-first (no double image, no bare painting), a closing page's screen has its painting in place
    at once (`sky.m.jump` when leaving a page; the ink wash only between tabs). The frame meter is off by default
    (v1.15, Josh: off for Play; `FrameMeter.defaultOn` = false; 5 taps on About's heading turn it on).
  - **v14 · sutra** (Dec 2026, Josh on alpha-60/61: "too fast, a placebo; smooth like an Apple device", "blinking",
    "appear where the button is, out of it and back into it, extraordinarily smooth, at 60 Hz too"):
    - **Pages grow out of the button** (`stage.dart`, a container transform): the press's rect (`TapOrigin`, noted at
      touch-down) opens as a rounded rect to the screen (`Spr.rise` .5/1, `v: 1.6`, ≈450 ms), the page scaled to its
      width inside, fading in over its first fifth while still small; the screen under it leans 3 % towards the
      button and dims 14 %; going back the picture shrinks into the same rect (`Spr.sink`, landing on the tile) and
      fades out as it lands (`_origins`: rect + the screen it was opened on). No button (the app opened it): the page
      **rises the full height** as paper and **falls** away (`Spr.fall` .56/1). Every move aims a little past its end
      and rests the moment it arrives (`_fallen`); a move can be turned round half-way from its value and speed.
    - **Pictures, not screens, move**: while anything moves, every screen on the stage and the painting are drawn from
      a picture made once (`SnapshotWidget` + `stageSnap`; the shell's `_SkyHost` too); `MoveLook` (motion.dart) draws
      a picture scaled/clipped/faded/dimmed straight onto the canvas (no offscreen layer); a closing page is its
      picture taken before it was left (`ShotPainter`). A page's picture stands on a picture of the painting
      (`skyGround`, per mode, `SkyPainter(asShell: true)` = exactly the live painting); between tab screens each
      picture carries its own painting, so they cross-fade together (the stage jumps `sky.m` once pictured; the shell
      leaves tab moves and opening pages to the stage). `_prepare`: frame 1 builds the new screen unseen, frame 2
      pictures it (anything measured after a first frame is in place), frame 3 starts the spring. While moving,
      screens get `TickerMode(false)` + `Arriving` → `motion(context, ms)` = zero, so counters, rings and bars arrive
      finished and the live screen after the move looks like its picture. The arriving page takes touches from 85 %.
    - `motion_steps_test` measures every frame at 60 and 120 Hz (largest edge step ≤ 75 / 40 dp, never backwards);
      `preview_film_test` (`PREVIEW=1 PREVIEW_FPS=60 PREVIEW_THEME=dark`) films it; check films for dips/pops (a
      frame-diff jump after calm frames = the picture and the live screen differ). Tests pump in big steps:
      `bootApp` sets `stagePrepare = false` (moves start at once); the motion tests set it back to true.
    - `BctStudy`'s `ZoomSwap` (now in stage.dart) does the same inside the BCT world (grow from the tile, shrink back).
    - Sheets: `sheetHold` (counted in `openSheet`) pictures the stage and rests blur while a sheet moves; `blurOn`
      (glass.dart) = nothing moves (blur, the orb's turn, the mist); `blurHold` for in-place views. The shell's tab
      bar and notices keep their blur (`Glass(steady: true)`): blur switching at each move read as a blink.
    - Frame meter: reads the display's refresh rate and counts frames late for it (`late`: the UI or the GPU took
      longer than one refresh).
    - Round 4 (Josh on alpha-62: "the orb is hard to spin, a swipe scrolls", "yellow lines", "scroll not smooth at 60
      and 120 Hz"): the orb takes touches only on the ball (`_BallHit`) and claims a drag after 4 px, before a scroll,
      the Home pull or the tab pager; overlays (word peek, flights, the tower morph) carry their own `DefaultTextStyle`
      (an overlay without one gets Flutter's yellow double underline; `orb_peek_test`). While a page scrolls
      (`scrolling`, from a `NotificationListener` around the stage, rests 120 ms after the last scroll ends) blur rests
      everywhere, the shell's steady bar included, and comes back over 220 ms (`_Frost`); the mist and the orb hold too
      (`blurOn`). The painting is drawn from a picture wherever it is still (every screen but Home; `_SkyHost` makes it
      anew when `sky.all` changes). `scroll_rest_test`.
    - Presses .965 with `pin` .12/1 and `pout` .34/.72. **Haptics** = one vocabulary `Hx` (`lib/app/haptics.dart`:
      tap tick snap sheet unsheet close open grab ok no streak seal win lose; never call `HapticFeedback` directly):
      `Press` runs its action through `Hx.touch`, which says "tap" only if the action said nothing by the end of the
      next frame (a tile that opens a page buzzes "open" once); within 120 ms a second word is dropped unless it is an
      answer or result that outranks the first. `Haptics.kt` plays each word with the motor's primitives
      (`VibrationEffect` compositions, Android 11+; predefined effects before; `USAGE_TOUCH` follows the phone's
      touch-vibration setting); method `haptic` on `xueci/native`. Settings › Getar: Penuh/Halus/Mati (`hsk16_ui`
      `hx`, soft = 60 %). `haptics_test` checks one action = one word.
