#!/usr/bin/env python3
"""The made voices again, with Qwen3-TTS (Apache 2.0) instead of Kokoro (Josh, 30 Dec 2026: the old ones sound like a robot). What people have read
(`h:`, `s:`, `p:` in words.tsv) is never touched. The order he gave: 1 `word` = the made words of HSK 1–6, 2 `talk` = the chapters' dialogues,
3 `mock` = the simulations; then `shadow` (Latihan bicara), `speak` (HSKK, BCT
sentences, clients), `say` (grammar, 你's answers, dictation, lessons) and `rest-word`.

  nice -n 19 <venv>/bin/python mobile/tool/make_qwen_voice.py word --model <Qwen3-TTS-12Hz-1.7B-CustomVoice dir> --asr <zipformer dir> --out <dir>
      [--takes 6] [--batch 32] [--threads 4] [--limit 32]       resumable: what is heard right is not made again

A line is spoken in a batch with others of its length (one by one is ten times slower on a processor), read back by the recogniser and kept when every
syllable and its tone are heard as written; else another take with another seed, up to --takes, and the best one stays. <out>/masters/<clip>.flac = the
take as it was made, <out>/<clip>.<ext> = as the app plays it (the same name, container and bitrate as before), <out>/index.json = what was heard.

Every kind but the words is run twice into the same folder: with the Base model for the cast and three strangers, who speak like their recording in
content/story/cast/<who>.flac (made with the VoiceDesign model; Josh chose the cast's seven on 30 Dec 2026: never make them again, or every line
changes its voice), and with the CustomVoice model for the strangers who have one of Qwen's own voices.
Needs qwen-tts, torch, sherpa-onnx, soundfile, pypinyin and ffmpeg.
"""
import argparse
import ctypes
import json
import os
import re
import subprocess
import sys
import tempfile
import time
from concurrent.futures import ThreadPoolExecutor
import zipfile
import zlib

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_fix_voice as fix  # noqa: E402
import make_voice as mv  # noqa: E402

WORD_SPEAKER = 'Serena'
# the strangers' voices, one a role (as in make_voice): never Dylan or Eric, who speak the Beijing and the Sichuan dialect
ROLE_SPEAKER = {'m': ['Uncle_Fu', 'orang-m1', 'orang-m2'], 'f': ['Serena', 'Vivian', 'orang-f1']}
# who takes the place of a Kokoro speaker (14, 30, 50 are women) on the other pages
SID_SPEAKER = {'14': 'Serena', '30': 'Vivian', '50': 'orang-f1', '64': 'Uncle_Fu', '76': 'Uncle_Fu', '72': 'orang-m1', '94': 'orang-m2'}
# questions of the simulations Vivian does not say clearly (女的 is heard as 你的)
SAID_BY = dict.fromkeys(['女的心情怎么样？', '女的妹妹在哪儿工作？', '女的觉得合同哪里有问题？', '女的去上海做什么？', '女的为什么搬到郊区？',
                         '专家建议每天至少笑多长时间？', '根据这段话，拖延常常和什么有关？'], 'orang-m2')
# short lines our own voices hurry through: with --calm the model reads them with a breath where a teacher takes one
BREATH = {b.replace('，', ''): b for b in [
    '我明天上午，去学校学习汉语，你也去吗？',
    '你现在，是学生吗？',
    '你喜欢，现在的学校吗？',
    '你星期天，和家人做什么？',
    '下午，会不会下雨？',
    '明天上午，你要去哪儿？天气，有点儿冷。',
    '你周末一般，什么时候方便联系？',
    '那我们明天上午，一起喝咖啡，好吗？',
    '我们的汉语课，是几点开始？',
    '我们的口语课，是几点开始？',
    '你妈妈，是做什么工作的？',
    '你的家人，都住在这个城市吗？',
    '你平时，多长时间，给家里打一次电话？',
    '你今年，多大了？',
    '你的生日，是几月几号？',
    '周末快到了！你平时，有什么爱好？',
    '这周六，你有什么打算？',
    '周日下午，要不要一起去打羽毛球？',
    '我的球拍坏了，你能，多带一个吗？',
    '那我星期六，几点到比较合适？',
    '那东西，放在哪儿比较好？',
    '你怎么，去学校？',
    '这个椅子，很漂亮。',
    '你明天，去哪儿？',
    '我们下午三点，在学校见。',
    '明天，天气怎么样？',
    '你看见，我的手机了吗？',
    '妈妈，正在做饭。',
    '我在看，明天的天气。',
    '我们去超市，买点儿东西吧。',
    '你会说，汉语吗？',
    '我们坐火车，去上海。',
    '你喜欢，下雪吗？',
    '你哥哥的病，好了吗？',
    '你周末，一般做什么？',
    '你暑假，有什么打算？',
    '你打算，一个人去吗？',
    '要不要，我们也去买一点儿？',
    '这台洗衣机，用起来怎么样？',
    '你觉得，这次面试的结果怎么样？',
    '你的车，怎么了？',
    '你今天，怎么这么早就来公司了？',
    '你今天，怎么没开车？',
    '最近，怎么没看见你跑步？',
    '这份工作，最大的挑战是什么？',
    '二手书店的经营情况，怎么样？',
    '这是，我们新的工厂。',
    '我们的样品，已经寄出去了。',
    '今年公司的销售情况，怎么样？',
    '你看了，这次员工满意度调查的结果吗？',
    '最不满意的，是什么？',
    '你的电脑，怎么了？',
]}
CAST_DIR = os.path.join(fix.ROOT, 'content', 'story', 'cast')
FRAMES = 12.5  # audio frames a second
ROOM = 480      # characters spoken at once, the longest line times the lines: what 16 GB hold


def jobs(kind):
    """[{clip, zh, who, read, code}]"""
    if kind == 'word':
        rows = fix.tsv(os.path.join(fix.ROOT, 'content/speak/words.tsv'))
        return [{'clip': r['clip'], 'zh': r['zh'], 'who': WORD_SPEAKER, 'read': r['read'], 'code': fix.CODE['wd']}
                for r in rows if r['src'][0] == 'k' and r['from'] in '123456']
    if kind == 'rest-word':  # the business words and the last band, where nobody has read them
        rows = fix.tsv(os.path.join(fix.ROOT, 'content/speak/words.tsv'))
        return [{'clip': r['clip'], 'zh': r['zh'], 'who': WORD_SPEAKER, 'read': r['read'], 'code': fix.CODE['wd']}
                for r in rows if r['src'][0] == 'k' and r['from'] not in '123456']
    if kind == 'first':  # the phrases of the first lessons, copied into mobile/assets/first; the single syllables there are people's; run with --calm
        import make_first_voice as mf
        return [{'clip': n, 'zh': t, 'who': 'Serena', 'read': '', 'code': ('webm', 20, 24), 'level': '1'} for n, (t, tone) in mf.CLIPS.items() if not tone]
    if kind == 'shadow':
        return [{'clip': c, 'zh': t, 'who': SID_SPEAKER[w.split(':')[1]], 'read': '', 'code': fix.CODE['sh'], 'level': c[2]}
                for c, t, w in fix.sv.load()[0]]
    if kind == 'speak':
        level = {'hskk1': '3', 'hskk2': '4', 'hskk3': '5', 'bcta': 'a', 'talk101': 'a', 'bctb': 'b', 'talk102': 'b'}
        return [{'clip': r['clip'], 'zh': r['zh'], 'who': SID_SPEAKER[r['voice']], 'read': '', 'code': fix.CODE['sp'], 'level': level[r['from']]}
                for r in fix.tsv(os.path.join(fix.ROOT, 'content/speak/clips.tsv'))]
    if kind == 'say':
        level = {'0.840': '1', '0.880': '2', '0.930': '3'}
        return [{'clip': r['clip'], 'zh': r['zh'], 'who': SID_SPEAKER[r['src'][2:]], 'read': '', 'code': fix.CODE['sy'], 'level': level.get(r['speed'], '4')}
                for r in fix.tsv(os.path.join(fix.ROOT, 'content/speak/say.tsv'))]
    if kind == 'talk':
        return [{'clip': n, 'zh': t, 'who': speaker(w), 'read': '', 'code': ('webm', 20, mv.OPUS_KBPS)}
                for n, t, w in mv.clips(mv.load_talks(), mv.read_map())]
    import make_mock_voice as mm
    out = []
    for r in mm.rows()[0]:  # a man and a woman a page, never the narrator's voice; the questions after a dialogue have one voice everywhere
        seed = zlib.crc32(r['page'].encode())
        who = {'男': ['Uncle_Fu', 'orang-m1'], '女': ['Serena', 'orang-f1'], '问': ['Vivian'] * 2}.get(r['who'], ['Vivian', 'orang-m2'])[
            seed % 2 if r['who'] else seed // 2 % 2]
        if who == 'orang-m1' and r['level'] in ('1', '2', '3', '101'):  # he speaks too fast for a beginner
            who = 'Uncle_Fu'
        if r['zh'] in SAID_BY:
            who = SAID_BY[r['zh']]
        out.append({'clip': r['clip'], 'zh': r['zh'], 'who': who, 'read': '', 'code': ('webm', 20, mv.OPUS_KBPS),
                    'level': {'101': 'a', '102': 'b'}.get(r['level'], r['level'])})
    return out


def speaker(who):
    m = mv.ROLE.match(who)
    if not m:
        return who
    pool = ROLE_SPEAKER[m.group(2)]
    return pool[sum(map(ord, m.group(1))) % len(pool)]


def references():
    """{who: (recording, what it says)} of the voices that are ours"""
    return {r['who']: (os.path.join(CAST_DIR, r['who'] + '.flac'), r['zh']) for r in fix.tsv(os.path.join(CAST_DIR, 'cast.tsv'))}


def tones(zh):
    from pypinyin import Style, lazy_pinyin
    return lazy_pinyin(''.join(mv.hanzi(zh)), style=Style.TONE3, neutral_tone_with_five=True, tone_sandhi=False)


def written(zh):
    """the text the model reads: long numbers digit by digit, letters as capitals (it says 16g as sixteen grams)"""
    return re.sub(r'(?<![A-Za-z])[a-z](?: [a-z])* ', lambda m: m[0].replace(' ', '').upper(), mv.spoken(zh)).replace('WIFI', 'Wi-Fi')


def pieces(zh):
    """a long text in parts of whole sentences: in one breath it wants more memory than there is, and one slip costs a minute of sound"""
    out = ['']
    for t in re.findall(r'[^。！？]+[。！？”]*', zh):
        if out[-1] and len(out[-1]) + len(t) > 60 and len(zh) > 90:
            out.append('')
        out[-1] += t
    return out


def plain(s):
    """what sounds alike and is written in two ways: 点儿 is one syllable, 说得 and 说的"""
    return re.sub(r'(?<![女幼婴少孤])儿(?![子童女科歌])', '', s).replace('得', '的')


def faults(job, heard):
    """how far what was heard is from what is written: whole syllables first, then tones"""
    said = mv.spoken(job['zh'])
    if not job['read']:
        said, heard = plain(said), plain(heard)
    if mv.hanzi(heard) == mv.hanzi(said):
        return 0.0
    want = job['read'].split() if job['read'] else tones(said)
    got = tones(heard)
    # 哪儿 is one syllable: the recogniser writes it with or without 儿
    if len(want) > 1 and job['zh'].endswith('儿'):
        want, got = want[:-1], got[:-1] if mv.hanzi(heard)[-1:] == ['儿'] else got
    # a neutral tone is heard as any tone
    if len(want) == len(got):
        got = [g if w[-1] != '5' else g[:-1] + '5' for w, g in zip(want, got)]
    return mv.ser(said, heard) + .5 * mv.cer_list(want, got)


def length(x, sr):
    """ms from the first sound to the last"""
    import numpy as np
    on = np.where(np.abs(x) > .015 * np.abs(x).max())[0]
    return (on[-1] - on[0]) / sr * 1000 if len(on) else 0


def slowest(job):
    """ms a syllable of a dialogue line takes at least, its pauses counted: a beginner hears slower lines (Kokoro's were about 300)"""
    m = re.match(r'h([1-6])-|b([ab])-', job['clip'])
    lv = job.get('level') or (m and (m.group(1) or m.group(2)))
    return 0 if not lv else 225 if lv in '12' else 200 if lv in '3a' else 170


def tempo(x, sr, job):
    """how much a line is drawn out so that it is not too fast for its level: 1 = as spoken, .85 = the most that is not heard"""
    n, floor = len(mv.hanzi(mv.spoken(job['zh']))), slowest(job)
    return max(.85, min(1.0, length(x, sr) / (floor * n))) if floor and n > 3 else 1.0


def pace(x, sr, job):
    """0 when the line is said in a natural time, else .1: swallowed, or drawn out, although every syllable was heard"""
    n, ms = len(mv.hanzi(mv.spoken(job['zh']))), length(x, sr)
    if (floor := slowest(job)) and n > 3:
        return 0.0 if ms >= .84 * floor * n and ms <= 900 + 420 * n else .1
    return 0.0 if 130 + 135 * n <= ms <= 450 + 380 * n else .1


class Ear(mv.Maker):
    """only the recogniser of a Maker"""
    def __init__(self, asr):
        import numpy as np
        import sherpa_onnx
        self.np, tag = np, 'epoch-20-avg-1-chunk-16-left-128'
        self.asr = sherpa_onnx.OnlineRecognizer.from_transducer(
            tokens=f'{asr}/tokens.txt', encoder=f'{asr}/encoder-{tag}.int8.onnx', decoder=f'{asr}/decoder-{tag}.onnx',
            joiner=f'{asr}/joiner-{tag}.int8.onnx', num_threads=2, sample_rate=mv.ASR_SR, feature_dim=80,
            decoding_method='modified_beam_search', max_active_paths=6, enable_endpoint_detection=False)


class PhoneEar(mv.Maker):
    """the recogniser the app has: a line that only one of the two hears wrong is said right (the first writes 合作愉快 as 合作扉快)"""
    def __init__(self, folder):
        import numpy as np
        import sherpa_onnx
        self.np = np
        self.asr = sherpa_onnx.OnlineRecognizer.from_zipformer2_ctc(tokens=f'{folder}/tokens.txt', model=f'{folder}/model.int8.onnx', num_threads=2,
                                                                    sample_rate=mv.ASR_SR, feature_dim=80, enable_endpoint_detection=False)


PHONE = os.path.join(fix.ROOT, 'mobile/android/asr_pack/src/main/assets/sherpa/asr')


def judged(ears, job, path):
    """(faults, what was heard) by the ear that understood it best"""
    best = None
    for e in ears:
        heard, _ = e.hear(path)
        f = faults(job, heard)
        if best is None or f < best[0]:
            best = (f, heard)
        if f == 0:
            break
    return best


def joined(parts, sr):
    """parts of one text after each other, with the pause of a full stop"""
    import numpy as np
    out = []
    for x in parts:
        on = np.where(np.abs(x) > .01 * np.abs(x).max())[0]
        out += [x[max(0, on[0] - sr // 50):on[-1] + sr // 10], np.zeros(int(sr * .4), x.dtype)]
    return np.concatenate(out[:-1])


def encode(x, sr, path, code, slow=1.0):
    import soundfile as sf
    ext, frame, kbps = code
    with tempfile.TemporaryDirectory() as tmp:
        wav = os.path.join(tmp, 'x.wav')
        sf.write(wav, x, sr)
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-threads', '1', '-i', wav, '-af',
                        'silenceremove=start_periods=1:start_threshold=-48dB:start_silence=0.03,areverse,'
                        'silenceremove=start_periods=1:start_threshold=-48dB:start_silence=0.10,areverse,' +
                        (f'atempo={slow:.3f},' if slow < .99 else '') +
                        f'highpass=f={mv.HIGHPASS_HZ},loudnorm=I={mv.LUFS}:TP=-1.5:LRA=11', '-ar', str(mv.SR), '-ac', '1', '-c:a', 'libopus', '-b:a',
                        f'{kbps}k', '-frame_duration', str(frame), '-application', 'audio', '-f', ext, path], check=True)


def packed(args, path=None):
    path = path or args.zip
    index = json.load(open(os.path.join(args.out, 'index.json'), encoding='utf-8'))
    todo = {j['clip']: j for j in jobs(args.kind)}
    done = [c for c, j in todo.items() if c in index and index[c]['text'] == j['zh']]
    with zipfile.ZipFile(path + '.new', 'w', zipfile.ZIP_STORED) as z:
        z.writestr('index.json', json.dumps({c: index[c] for c in done}, ensure_ascii=False))
        for c in done:
            n = f"{c}.{todo[c]['code'][0]}"
            z.write(os.path.join(args.out, n), f'clips/{n}')
    os.replace(path + '.new', path)  # the pack before stays whole until this one is
    print(f"{path}: {len(done)} of {len(todo)} clips, {sum(index[c]['faults'] == 0 for c in done)} right, {os.path.getsize(path) / 1e6:.1f} MB", flush=True)


def unpacked(path, out):
    """a pack of `packed` back into its folder, to go on from there on another machine"""
    os.makedirs(out, exist_ok=True)
    with zipfile.ZipFile(path) as z:
        for n in sorted(z.namelist()):  # clips/… first, the index last
            with open(os.path.join(out, os.path.basename(n)), 'wb') as f:
                f.write(z.read(n))
    print('going on from', path, flush=True)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('kind', choices=['word', 'talk', 'mock', 'shadow', 'speak', 'say', 'rest-word', 'first'])
    ap.add_argument('--out', required=True)
    ap.add_argument('--model', default='')
    ap.add_argument('--asr', default='')
    ap.add_argument('--device', default='cpu', help='cuda:0 = a graphics card with 8 GB or more')
    ap.add_argument('--zip', default='', help='only pack what is made: the clips, index.json and list.tsv, without the masters')
    ap.add_argument('--save', default='', help='a pack written every --every recordings and at the end; an empty --out goes on from it')
    ap.add_argument('--every', type=int, default=1000)
    ap.add_argument('--room', type=int, default=ROOM, help='characters spoken at once (1200 on a card with 16 GB)')
    ap.add_argument('--takes', type=int, default=6)
    ap.add_argument('--batch', type=int, default=32)
    ap.add_argument('--threads', type=int, default=4)
    ap.add_argument('--limit', type=int, default=0)
    ap.add_argument('--pace', action='store_true')
    ap.add_argument('--again', default='', help='make the lines anew whose text has this pattern in it')
    ap.add_argument('--calm', action='store_true', help='only what is clear but too fast: the model is asked to speak slowly, or to take a breath')
    ap.add_argument('--listen', action='store_true', help='only judge again what was not right')
    args = ap.parse_args()
    if args.zip:
        return packed(args)
    import soundfile as sf
    if args.listen:
        idx = os.path.join(args.out, 'index.json')
        index, ears = json.load(open(idx, encoding='utf-8')), [Ear(args.asr), PhoneEar(PHONE)]
        for j in jobs(args.kind):
            r = index.get(j['clip'])
            if r and r['faults'] > 0:
                x, sr = sf.read(os.path.join(args.out, 'masters', j['clip'] + '.flac'))
                f, heard = 0, r['heard']
                if faults(j, heard) > 0:
                    f, heard = judged(ears, j, os.path.join(args.out, f"{j['clip']}.{j['code'][0]}"))
                r.update(faults=round(f + pace(x, sr, j), 3), heard=heard)
                if r['faults']:
                    print(j['clip'], r['voice'], r['faults'], r['ms'], r['text'], '|', heard)
        mv.save_index(args.out, index)
        print(sum(r['faults'] == 0 for r in index.values()), 'of', len(index), 'right')
        return
    import torch
    from qwen_tts import Qwen3TTSModel
    torch.set_num_threads(args.threads)
    os.makedirs(os.path.join(args.out, 'masters'), exist_ok=True)
    idx = os.path.join(args.out, 'index.json')
    if args.save and os.path.exists(args.save) and not os.path.exists(idx):
        unpacked(args.save, args.out)
    index = json.load(open(idx, encoding='utf-8')) if os.path.exists(idx) else {}
    todo = jobs(args.kind)
    if args.limit:
        todo = todo[:: max(1, len(todo) // args.limit)][:args.limit]
    if args.again:
        for j in todo:
            if j['clip'] in index and re.search(args.again, j['zh']):
                index[j['clip']].update(faults=9, tries=0)
    if args.pace:  # an index from before `pace`: what is out of time is made again
        for j in todo:
            r, p = index.get(j['clip']), os.path.join(args.out, 'masters', j['clip'] + '.flac')
            if r and r['faults'] == 0 and (bad := pace(*sf.read(p), j)):
                r.update(faults=bad, tries=0)
        print('out of time:', ' '.join(r['text'] for r in index.values() if r['faults'] == .1), flush=True)
        if args.takes == 0:
            return
    ears = [Ear(args.asr), PhoneEar(PHONE)]
    # read as it is stored, then made full precision: bfloat16 is four times slower on this processor, int8 is noise
    cpu = args.device == 'cpu'
    # an older card (T4) only imitates bfloat16, and float16 overflows
    dtype = torch.bfloat16 if cpu or torch.cuda.is_bf16_supported(including_emulation=False) else torch.float32
    model = Qwen3TTSModel.from_pretrained(args.model, device_map=args.device, dtype=dtype, attn_implementation='sdpa')

    def tidy():
        """what is freed goes back to the system, or the model stands in memory twice"""
        if not cpu:
            torch.cuda.empty_cache()
        elif sys.platform == 'linux':
            ctypes.CDLL('libc.so.6').malloc_trim(0)
    for part in [] if not cpu else [model.model.talker, model.model.speech_tokenizer.model] + ([model.model.speaker_encoder] if model.model.tts_model_type == 'base' else []):
        for m in part.modules():
            for p in [*m.parameters(recurse=False), *m.buffers(recurse=False)]:
                if p.is_floating_point():
                    p.data = p.data.float()
            tidy()

    whole = model.model.speech_tokenizer.decode

    def few(codes, *a, **k):  # the sound is made of four lines at a time, a long one alone: 32 at once want 6 GB more
        out, i = [], 0
        while i < len(codes):
            n = 4
            while n > 1 and sum(len(c['audio_codes']) for c in codes[i:i + n]) > 4 * 12 * FRAMES:
                n -= 1
            x, rate = whole(codes[i:i + n], *a, **k)
            out += x
            i += n
            tidy()
        return out, rate
    model.model.speech_tokenizer.decode = few

    refs = references()
    if args.kind not in ('word', 'rest-word'):  # the lines this model has the voice for
        clone = model.model.tts_model_type == 'base'
        todo = [j for j in todo if (j['who'] in refs) == clone]
        # the voice alone, not the recording before every line: that wants more memory than 16 GB and five times as long
        prompts = {w: model.create_voice_clone_prompt(ref_audio=p, ref_text=t, x_vector_only_mode=True)[0] for w, (p, t) in refs.items()} if clone else {}

    def voiced(lines):
        part = [dict(j, zh=t) for j in lines for t in pieces(j['zh'])]
        wavs, sr = spoken_at_once(part, max(len(j['zh']) for j in part))
        out, wavs = [], list(wavs)
        for j in lines:
            got = [wavs.pop(0) for _ in pieces(j['zh'])]
            out.append(got[0] if len(got) == 1 else joined(got, sr))
        return out, sr

    def spoken_at_once(part, longest):
        text = [written(BREATH.get(j['zh'].replace('，', ''), j['zh']) if args.calm else j['zh']) for j in part]
        text = [t if t[-1] in '。！？' else t + '。' for t in text]
        kw = dict(text=text, language=['Chinese'] * len(part), max_new_tokens=int(FRAMES * (2 + (.45 if 'word' in args.kind else .29) * longest)))
        if part[0]['who'] in refs:
            return model.generate_voice_clone(voice_clone_prompt=[prompts[j['who']] for j in part], **kw)
        if args.calm:
            kw['instruct'] = ['用平静的语气，慢慢地、清楚地说。'] * len(part)
        return model.generate_custom_voice(speaker=[j['who'] for j in part], **kw)

    def used():
        if sys.platform != 'linux':
            return 0
        return int(open('/proc/self/status').read().split('VmRSS:')[1].split()[0]) / 1e6
    print(f'model ready, {used():.1f} GB', flush=True)

    def of(j):
        r = index.get(j['clip'])
        return r if r and r['text'] == j['zh'] and r['voice'] == j['who'] else None

    room, fresh = args.room, 0
    for take in range(args.takes):
        left = [j for j in todo if (r := of(j)) is None or (r['faults'] > 0 and r['tries'] <= take)]
        if args.calm:
            left = [j for j in todo if args.kind == 'first' or (r := of(j)) and r['faults'] == .1]
        left.sort(key=lambda j: len(j['zh']))
        print(f'take {take + 1}: {len(left)} of {len(todo)}', flush=True)
        k = 0
        while k < len(left):
            n = args.batch
            while n > 1 and (cut := [len(t) for j in left[k:k + n] for t in pieces(j['zh'])]) and len(cut) * max(cut) > room:
                n -= 1
            part, t = left[k:k + n], time.time()
            torch.manual_seed(1000 * take + k + (500 if args.pace else 250 if args.calm else 0))
            try:
                wavs, sr = voiced(part)
            except torch.cuda.OutOfMemoryError:
                if n == 1:
                    raise
                room = room // 2
                print(f'  the card is full: {room} characters at once from here', flush=True)
                tidy()
                continue
            paths = [os.path.join(args.out, f"{j['clip']}.{j['code'][0]}") for j in part]
            slows = [tempo(x, sr, j) for j, x in zip(part, wavs)]
            with ThreadPoolExecutor(args.threads) as pool:
                list(pool.map(lambda j, x, p, slow: encode(x, sr, p + '.new', j['code'], slow), part, wavs, paths, slows))
            for j, x, path, slow in zip(part, wavs, paths, slows):
                f, heard = judged(ears, j, path + '.new')
                f, old = round(f + pace(x, sr, j), 3), of(j)
                tries = (old['tries'] if old else 0) + 1
                if old and (old['faults'], -old['ms'] if f == .1 else 0) <= (f, -round(length(x, sr) / slow) if f == .1 else 0):
                    old['tries'] = tries
                    os.remove(path + '.new')
                    continue
                os.replace(path + '.new', path)
                sf.write(os.path.join(args.out, 'masters', j['clip'] + '.flac'), x, sr)
                index[j['clip']] = {'text': j['zh'], 'voice': j['who'], 'heard': heard, 'faults': f, 'tries': tries,
                                    'ms': round(length(x, sr) / slow), 'slow': round(slow, 3), 'bytes': os.path.getsize(path)}
            mv.save_index(args.out, index)
            tidy()
            ok = sum(1 for j in todo if (r := of(j)) and r['faults'] == 0)
            print(f'  {k + len(part)}/{len(left)}: {sum(map(len, wavs)) / sr:.0f} s of sound in {time.time() - t:.0f} s; right {ok}, {used():.1f} GB', flush=True)
            k += n
            fresh += n
            if args.save and fresh >= args.every:
                packed(args, args.save)
                fresh = 0
    if args.save:
        packed(args, args.save)
    bad = [index[j['clip']] for j in todo if index[j['clip']]['faults'] > 0]
    print(f'{len(todo) - len(bad)} right, {len(bad)} not:', ' '.join(f"{r['text']}→{r['heard']}" for r in bad))


if __name__ == '__main__':
    main()
