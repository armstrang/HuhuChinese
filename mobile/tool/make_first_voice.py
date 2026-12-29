"""The sounds of the first steps (stage 0): bundled with the app, so the first lesson speaks from the first second, on
every phone, with or without a Mandarin voice (docs/first-steps.md).

  nice -n 19 python3 mobile/tool/make_first_voice.py --tts <kokoro dir> --asr <zipformer dir>
      needs sherpa-onnx, numpy, soundfile, praat-parselmouth, pypinyin and ffmpeg (libopus)

Writes mobile/assets/first/<name>.webm (Opus mono 24 kbps, the voice of 刘晓露 like the chapter dialogues). A phrase is
spoken as it is and read back by a recogniser. A single syllable is spoken too, but a synthetic voice says a lone syllable
with a blurred tone, and here the tone is the lesson: its pitch is laid on the tone's textbook curve (55, 35, 214, 51;
Praat's overlap-add, the voice itself is kept), then measured again.
"""
import argparse
import importlib.util
import os
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(os.path.dirname(HERE), 'assets', 'first')
SR = 24000
SPEED = .9

# name: (text, tone); tone 0 = a phrase, spoken as it is
CLIPS = {
    'nihao': ('你好！', 0), 'xiexie': ('谢谢！', 0), 'zaijian': ('再见！', 0), 'hecha': ('请喝茶。', 0),
    'ma1': ('妈', 1), 'ma2': ('麻', 2), 'ma3': ('马', 3), 'ma4': ('骂', 4),
    'ba1': ('八', 1), 'ba4': ('爸', 4), 'he1': ('喝', 1), 'si4': ('四', 4),
    'cha2': ('茶', 2), 'ren2': ('人', 2), 'shui3': ('水', 3), 'kou3': ('口', 3),
    'mu4': ('木', 4), 'shan1': ('山', 1), 'xiu1': ('休', 1), 'lin2': ('林', 2),
    'qi1': ('七', 1), 'chi1': ('吃', 1), 'xi1': ('西', 1), 'shi1': ('师', 1), 'ji1': ('鸡', 1), 'zhi1': ('知', 1),
    'wohenhao': ('我很好。', 0), 'nihaoma': ('你好吗？', 0), 'woshi': ('我是虎虎。', 0),
    'laoshi': ('你是老师吗？', 0), 'bushi': ('不是。', 0), 'xuesheng': ('我是学生。', 0),
}
# semitones around the voice's middle, evenly spread over the vowel, and how long the vowel lasts (s)
CURVE = {
    1: ([4.5, 4.7, 4.7, 4.6, 4.4], .50),
    2: ([-1.0, -1.4, -.2, 2.4, 5.4], .50),
    3: ([-2.0, -4.6, -6.0, -4.6, -.6], .62),
    4: ([6.0, 4.8, 1.2, -3.2, -6.6], .40),
}


# the same syllable written with other tones: more takes to carry the curve, the first one the recogniser reads back wins
SAME = {
    'ma': '妈麻马骂', 'ba': '八爸罢霸拔', 'he': '喝河贺', 'si': '思死四', 'cha': '插茶岔', 'ren': '人忍认', 'shui': '水睡谁',
    'kou': '抠口扣', 'mu': '木暮牧幕目', 'shan': '山闪善', 'xiu': '休修羞秀', 'lin': '林临淋邻', 'qi': '七骑气',
    'chi': '吃迟尺', 'xi': '西习洗', 'shi': '师十是', 'ji': '鸡急几', 'zhi': '知直只',
}


def base():
    spec = importlib.util.spec_from_file_location('make_voice', os.path.join(HERE, 'make_voice.py'))
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return m


def voiced(pm, x):
    """(times, Hz) of the longest voiced run"""
    p = pm.Sound(x.astype(float), SR).to_pitch(0.005, 100, 550)
    f, t = p.selected_array['frequency'], p.xs()
    best, i = (0, 0), 0
    while i < len(f):
        if f[i] > 0:
            j = i
            while j < len(f) and f[j] > 0:
                j += 1
            if j - i > best[1] - best[0]:
                best = (i, j)
            i = j
        else:
            i += 1
    return t[best[0]:best[1]], f[best[0]:best[1]]


def lay_tone(pm, np, x, tone, mid):
    from parselmouth.praat import call
    t, _ = voiced(pm, x)
    if len(t) < 12:
        return None
    a, b = float(t[0]), float(t[-1])
    pts, dur = CURVE[tone]
    s = pm.Sound(x.astype(float), SR)
    man = call(s, 'To Manipulation', .005, 100, 550)
    tier = call('Create PitchTier', 'p', 0, s.duration)
    for k, u in enumerate(np.linspace(0, 1, 25)):
        st = np.interp(u, np.linspace(0, 1, len(pts)), pts)
        call(tier, 'Add point', a + (b - a) * u, mid * 2 ** (st / 12))
    call([tier, man], 'Replace pitch tier')
    d = call('Create DurationTier', 'd', 0, s.duration)
    r = min(2.0, max(.6, dur / (b - a)))
    for at, v in ((a - .002, 1), (a, r), (b, r), (b + .002, 1)):
        call(d, 'Add point', at, v)
    call([d, man], 'Replace duration tier')
    y = call(man, 'Get resynthesis (overlap-add)').values[0].astype(np.float32)
    n = int(.06 * SR)
    y[-n:] *= np.linspace(1, 0, n)
    return y


def measure(pm, np, x, mid):
    _, f = voiced(pm, x)
    st = 12 * np.log2(f / mid)
    st = st[len(st) // 12: len(st) - len(st) // 12]
    return [round(float(v), 1) for v in np.interp(np.linspace(0, 1, 5), np.linspace(0, 1, len(st)), st)]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--tts', required=True)
    ap.add_argument('--asr', required=True)
    ap.add_argument('--only', default='')
    args = ap.parse_args()
    import numpy as np
    import parselmouth as pm
    mv = base()
    mk = mv.Maker(args.tts, args.asr, 2, None, [text for text, _ in CLIPS.values()])
    sid, _ = mv.CAST_VOICE['liuxiaolu']
    os.makedirs(OUT, exist_ok=True)
    ref = mk.say('你好，我是你的朋友。', sid, 1.0)
    pf = pm.Sound(ref.astype(float), SR).to_pitch(.01, 100, 550).selected_array['frequency']
    mid = float(np.median(pf[pf > 0]))
    print('voice middle', round(mid), 'Hz')
    bad = 0
    with tempfile.TemporaryDirectory() as workdir:
        seq = 0
        for name, (text, tone) in CLIPS.items():
            if args.only and name not in args.only.split(','):
                continue
            path = os.path.join(OUT, name + '.webm')
            if tone:
                from pypinyin import lazy_pinyin
                syl = name[:-1]
                best = None
                for ch in [text] + [c for c in SAME[syl] if c != text]:
                    takes = [mk.say(ch + p, sid, sp, True) for p in ('。', '') for sp in (.75, .9)]
                    for k in sorted(takes, key=lambda k: -len(voiced(pm, k)[0])):
                        y = lay_tone(pm, np, k, tone, mid) if len(voiced(pm, k)[0]) >= 12 else None
                        if y is None:
                            continue
                        got = measure(pm, np, y, mid)
                        off = max(abs(g - w) for g, w in zip(got, CURVE[tone][0]))
                        seq += 1
                        tmp = os.path.join(workdir, f'take-{seq}.webm')
                        mk.encode(y / float(np.abs(y).max()) * mv.PEAK, tmp)
                        heard = mk.hear(tmp)[0]
                        han = mv.hanzi(heard)
                        miss = 0 if han and lazy_pinyin(''.join(han))[-1] == syl else 1
                        key = (off >= 2.2, miss, off)
                        if best is None or key < best[0]:
                            best = (key, tmp, got, off, heard, ch)
                    if best and not best[0][0] and not best[0][1]:
                        break
                key, tmp, got, off, heard, ch = best
                subprocess.run(['mv', tmp, path], check=True)
                ok = not key[0] and not key[1]
                print(f'{name:9} {text} tone {tone} {got} off {off:.1f} from {ch} heard {heard!r}{"" if ok else "  <-- CHECK"}')
            else:
                best = None
                for sp in (SPEED, SPEED * .94, SPEED * 1.06):
                    seq += 1
                    tmp = os.path.join(workdir, f'take-{seq}.webm')
                    mk.encode(mk.say(text, sid, sp), tmp)
                    heard = mk.hear(tmp)[0]
                    e = mv.ser(text, heard)
                    if best is None or e < best[0]:
                        best = (e, tmp, heard)
                    if e == 0:
                        break
                subprocess.run(['mv', best[1], path], check=True)
                ok = best[0] <= .34
                print(f'{name:9} {text} heard {best[2]!r} ser {best[0]:.2f}{"" if ok else "  <-- CHECK"}')
            bad += not ok
    size = sum(os.path.getsize(os.path.join(OUT, f)) for f in os.listdir(OUT))
    print(f'{len(CLIPS)} clips, {size / 1024:.0f} KB')
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main())
