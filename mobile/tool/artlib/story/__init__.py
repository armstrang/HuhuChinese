"""Story pictures (Josh, 23 Dec 2026: "maksimalkan di silabus"). How to add or change one: docs/story-pictures.md.

    h<level><a-d>.py  the chapters: a function h3_05_2 draws h3-05-2. A new file or function is found by itself
    kit.py            all a chapter file imports: ink, cast, base (signs, street), stagekit (rooms, bubbles, at()), props
    plain_words.txt   words one can't point at: their picture is shown without a ring
    glyphs.json, boxes.json   measured once and kept (hanzi outlines, ink boxes of the word pictures)"""

import importlib
import pkgutil
import re

from .. import cast
from . import stagekit
from .base import PW, PH  # noqa: F401
from .stagekit import PLAIN  # noqa: F401


def _find():
    """{picture id: its function} from every chapter file"""
    out = {}
    for m in pkgutil.iter_modules(__path__):
        if not re.fullmatch(r"h\d[a-z]", m.name):
            continue
        mod = importlib.import_module("." + m.name, __name__)
        for k, f in vars(mod).items():
            if re.fullmatch(r"h\d_\d\d_p?\d", k) and f.__module__ == mod.__name__:
                pid = k.replace("_", "-")
                if pid in out:
                    raise SystemExit(f"story pictures: {pid} is drawn twice ({out[pid].__module__}, {mod.__name__})")
                out[pid] = f
    return dict(sorted(out.items()))


PANELS = _find()


def who(pid):
    """the characters in a picture (make_art.py: one to three, and everybody of the chapter's cast has a turn)"""
    cast.SEEN.clear()
    PANELS[pid]()
    return list(cast.SEEN)


def marks(pid):
    """where the picture's words are seen: [(word, x, y, rx, ry, own)] in units"""
    stagekit.MARKS.clear()
    PANELS[pid]()
    return list(stagekit.MARKS)
