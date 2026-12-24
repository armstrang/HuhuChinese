# Story pictures: how to change or add one

Every HSK 1–6 chapter is told in pictures drawn in code (no photos, no AI images). HSK 1–2 have seven a chapter, HSK 3–6
eleven:

| Picture | Shows |
|---|---|
| `h3-05-1` … `-4` | the four exchanges of the first dialogue |
| `h3-05-5` … `-8` | the four exchanges of the second dialogue (HSK 3 up) |
| `h3-05-p1` … `-p3` | what the chapter's pattern means |

## Where things are

| Path | What |
|---|---|
| `mobile/tool/artlib/story/h3b.py` … | the drawings by chapter: the function `h3_05_1()` draws `h3-05-1`. New files and functions are found by themselves |
| `mobile/tool/artlib/story/props.py` | people, rooms and things more than one chapter uses |
| `mobile/tool/artlib/story/stagekit.py` | rooms, windows, clocks, bubbles, and `at()` |
| `mobile/tool/artlib/story/base.py` | signs in hanzi, the street |
| `mobile/tool/artlib/story/plain_words.txt` | words one can't point at (因为, 决定…): shown without a ring |
| `content/lesson/<level>.txt` | the lines that go with them: `see:` (questions), `patpic:` (the pattern's phrases), `mark:` (made by the tool) |
| `mobile/tool/story_pics.py` | the tool: look, write the marks, check |

## Change a picture

1. Edit its function. A chapter file's only import is `from .kit import *`; `story_pics.py pieces` lists every shared
   piece (`story_pics.py pieces phone` searches). The picture is 360 × 200; people stand with their feet near y = 197.
2. Look at it with its rings: `python3 mobile/tool/story_pics.py sheet h3-05 -o /tmp/sheet.png`
3. If a thing moved, change its `at("词", x, y, rx, ry)` in the same function.
4. Write everything and check it, from the repository root:

```
python3 mobile/tool/story_pics.py marks       # mark: lines in content/lesson
python3 mobile/tool/make_art.py               # the SVGs in content/art, then the check
python3 mobile/tool/make_assets.py            # the app's data
python3 mobile/tool/make_art.py --render      # the WebPs for the app (needs cairosvg)
cd mobile && flutter test --no-pub --update-goldens test/story_pics_test.dart   # then look at test/goldens/story/
```

`mark:` lines are never edited by hand. CI runs `make_art.py --check`: it fails when a drawing changed and the SVGs or
the marks were not written again.

## Rules

- One to three characters in a picture, only who the scene needs, and they take turns; everybody in the chapter's `cast:`
  is seen at least once. The check counts them.
- What the line says can be seen in the picture. Hanzi on signs are the chapter's own or easier; no other language.
- `at("词", …)` sits on the thing that shows the word. `own=True` when the line uses the hanzi in another sense or
  reading (长 in 多长时间): the word is then read with its own example. The check finds other readings, not other senses.
- People inside a bubble, a photo or a screen: `unseen(lambda: person(…))`, or they count as characters.
- A piece a second chapter needs moves from the chapter file to `props.py`, once, with a one-line docstring.
- A chapter has its whole set or none, and a level shows its pictures only when all its chapters have them
  (`make_lesson.py`).
