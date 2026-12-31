"""The sounds of the first steps (stage 0): bundled with the app, so they speak from the first second, on
every phone, with or without a Mandarin voice (docs/first-steps.md).

  python3 mobile/tool/make_first_voice.py --cmn <audio-cmn clone>            the single syllables
  nice -n 19 python3 mobile/tool/make_first_voice.py --tts <kokoro dir> --asr <zipformer dir>     the phrases
      needs numpy, praat-parselmouth and ffmpeg (libopus); the phrases also sherpa-onnx and soundfile

Writes mobile/assets/first/<name>.webm (Opus mono 24 kbps). A phrase is spoken by the voice of 刘晓露, like the chapter
dialogues, and read back by a recogniser. A single syllable is read by a person, Chen Wang (ma2: Yue Tan; Audio-CMN, CC BY-SA 4.0): here
the tone is the lesson. Until 30 Dec 2026 a synthetic voice had the textbook curve laid on it; Josh heard it at once: tone 1
stood on one pitch like a machine and tone 4 fell already in its m ("emmaa"). Each one's pitch is measured after the cut.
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
# the syllable as another reader says it, where hers is less clear: her 麻 jumps in the middle of its rise (Yue Tan, same licence)
WORD = {'ma2': '麻', 'mama': '妈妈'}
LOUD = -16  # dB, over the sounding part

# name: (text, tone); tone 0 = a phrase, spoken as it is
CLIPS = {
    'nihao': ('你好！', 0), 'xiexie': ('谢谢！', 0), 'zaijian': ('再见！', 0),
    'ma1': ('妈', 1), 'ma2': ('麻', 2), 'ma3': ('马', 3), 'ma4': ('骂', 4),
    'mama': ('妈妈', 5),  # 31 Dec 2026: cut from the pack's own clip of the word (w-c21fb6b5)
    'ba1': ('八', 1), 'ba4': ('爸', 4),
    'cha2': ('茶', 2), 'ren2': ('人', 2), 'shui3': ('水', 3), 'kou3': ('口', 3),
    'mu4': ('木', 4), 'shan1': ('山', 1), 'xiu1': ('休', 1), 'lin2': ('林', 2),
    'qi1': ('七', 1), 'chi1': ('吃', 1), 'xi1': ('西', 1), 'shi1': ('师', 1), 'ji1': ('鸡', 1), 'zhi1': ('知', 1),
    'wohenhao': ('我很好。', 0), 'nihaoma': ('你好吗？', 0), 'woshi': ('我是虎虎。', 0),
    'bushi': ('不是。', 0), 'xuesheng': ('我是学生。', 0),
}
def base():
    spec = importlib.util.spec_from_file_location('make_voice', os.path.join(HERE, 'make_voice.py'))
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return m


def person(np, cmn, name, path):
    """a person's syllable at their own pace, never slowed: the silence at both ends cut, as loud as the phrases"""
    src = os.path.join(cmn, '96k', 'hsk', f'cmn-{WORD[name]}.mp3') if name in WORD else os.path.join(cmn, '64k', 'syllabs', f'cmn-{name}.mp3')
    x = pcm(np, src, '-af', 'highpass=f=70')
    w = SR // 100
    e = np.array([np.sqrt((x[i:i + w] ** 2).mean()) for i in range(0, len(x) - w, w)])
    on = np.where(e > e.max() * .02)[0]
    x = x[max(0, (on[0] - 3) * w):(on[-1] + 5) * w].copy()
    x *= min(10 ** (LOUD / 20) / np.sqrt((x[np.abs(x) > .02 * np.abs(x).max()] ** 2).mean()), .85 / np.abs(x).max())
    n = int(.04 * SR)
    x[-n:] *= np.linspace(1, 0, n)
    x[:n // 8] *= np.linspace(0, 1, n // 8)
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(SR), '-ac', '1', '-i', '-', '-c:a', 'libopus', '-b:a', '24k',
                    '-application', 'audio', '-f', 'webm', path], input=x.astype(np.float32).tobytes(), check=True)


def pcm(np, path, *af):
    raw = subprocess.run(['ffmpeg', '-v', 'error', '-i', path, *af, '-ar', str(SR), '-ac', '1', '-f', 'f32le', '-'], check=True, capture_output=True).stdout
    return np.frombuffer(raw, np.float32)


def heard_tone(np, x):
    """(the tone its pitch shows, that pitch in Hz at nine places)"""
    import parselmouth as pm
    p = pm.Sound(x.astype(float), SR).to_pitch(.005, 75, 600)
    f = p.selected_array['frequency']
    f = f[f > 0]
    line = [float(np.median(c)) for c in np.array_split(f, 9)]
    st = [12 * np.log2(v / line[0]) for v in line]
    top, low = max(st), min(st)
    k = st.index(low)
    if top - low < 3.5:
        tone = 1
    elif k >= 6 and top - low > 4:
        tone = 4
    else:
        # a low third tone starts well over its floor, a second one starts near it
        tone = 3 if st[0] - low > 3 else 2
    return tone, [round(v) for v in line]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--cmn', help='a clone of audio-cmn: makes the single syllables')
    ap.add_argument('--tts', help='with --asr: makes the phrases')
    ap.add_argument('--asr')
    ap.add_argument('--only', default='')
    args = ap.parse_args()
    import numpy as np
    os.makedirs(OUT, exist_ok=True)
    todo = [(n, t, k) for n, (t, k) in CLIPS.items() if not args.only or n in args.only.split(',')]
    bad = 0
    for name, text, tone in todo if args.cmn else []:
        if not tone:
            continue
        path = os.path.join(OUT, name + '.webm')
        person(np, args.cmn, name, path)
        x = pcm(np, path)
        got, line = heard_tone(np, x)
        if tone == 5:
            got = 5  # (two syllables: only for the ear)
        bad += got != tone
        print(f'{name:6} {text} {len(x) / SR:.2f} s {line}{"" if got == tone else f"  <-- CHECK: sounds like tone {got}"}')
    if args.tts and args.asr:
        mv = base()
        mk = mv.Maker(args.tts, args.asr, 2, None, [t for _, t, k in todo if not k])
        sid, _ = mv.CAST_VOICE['liuxiaolu']
        with tempfile.TemporaryDirectory() as workdir:
            for name, text, tone in todo:
                if tone:
                    continue
                best = None
                for i, sp in enumerate((SPEED, SPEED * .94, SPEED * 1.06)):
                    tmp = os.path.join(workdir, f'{name}-{i}.webm')
                    mk.encode(mk.say(text, sid, sp), tmp)
                    heard = mk.hear(tmp)[0]
                    e = mv.ser(text, heard)
                    if best is None or e < best[0]:
                        best = (e, tmp, heard)
                    if e == 0:
                        break
                subprocess.run(['mv', best[1], os.path.join(OUT, name + '.webm')], check=True)
                ok = best[0] <= .34
                print(f'{name:9} {text} heard {best[2]!r} ser {best[0]:.2f}{"" if ok else "  <-- CHECK"}')
                bad += not ok
    size = sum(os.path.getsize(os.path.join(OUT, f)) for f in os.listdir(OUT))
    print(f'{len(CLIPS)} clips, {size / 1024:.0f} KB')
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main())
