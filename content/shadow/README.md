# Shadowing conversations, HSK 1–3 (the app reads them through `mobile/tool/make_shadow_app.py`)

120 short conversations for the shadowing step (Josh, 20–21 Dec 2026: speaking = hear a line, say it, a plain
1–100 score; lines appear one by one; nothing without context, no abrupt ending; HSK 1–2 light and fun).

| Level | Conversations | Lines | Hanzi a line |
|---|---|---|---|
| HSK 1 | 40 | 6 | ≤ 10 |
| HSK 2 | 40 | 8 | ≤ 14 |
| HSK 3 | 40 | 10 | ≤ 20 |

- `src/h1.py` … `src/h3.py`: the conversations by hand (speaker, hanzi, id, en, th, vi per line; a grammar point of
  the level per conversation). `python3 content/shadow/tools/make_shadow.py` (jieba + pypinyin) checks them and writes
  `shadow.json` (lines with pinyin, sound tips, glosses, clip ids), `clips.tsv`, `check.txt`, `stats.txt`.
- Checks: words within the level by the HSK 2025 list in content/vocab.json (fewest above-level pieces), glossed
  phrases only 没问题 and 杯 (Josh 21 Dec, gloss in four languages), fonts, secret words, titles not already used by
  the daily talks, Thai polite particles match the speaker, the grammar point is said, no long line twice, and the
  last line is no question. `endings.tsv` says how each one closes (plan, thanks, offer, solved, a joke or feeling).
- Voice: a separate pack (Josh 21 Dec), 960 clips, see docs/shadow-voice-pack.md. The chapter dialogues keep theirs.
- Thai and Vietnamese had no native read (Josh 21 Dec: skip it).

## HSKK items taken out of the guided lessons
The lesson steps that asked for speaking before any context (景 "try first", 用 new situation) became HSKK items,
192 in all: HSK 1–3 chapters → Dasar #A (72), HSK 4 → Menengah #Q (40), HSK 5–6 → Lanjutan #Q (80), in
content/speak/*.txt and questions.tsv. Sources `src/hskk_*.py` (with a model answer for each Dasar item);
`python3 content/shadow/tools/make_hskk.py` checks levels (a chapter's own lesson words may go up to the band's top),
fonts and secret words, that each item stands in content/speak with its keywords and translation, and writes
`hskk-items.tsv`.
