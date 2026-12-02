import sys, json, wave, numpy as np
sys.path.insert(0, '/workspace/opticos-speech/tools')
import evaluate as ev
P = {'hello': 'Hello Nathan, are you ready?', 'colour': 'The colour at the centre is rather lovely'}
out = {}; tot = {}
for tag in ['v11_48k', 'new_48k']:
    for k, text in P.items():
        w = wave.open(f'{tag}_{k}.wav'); x = np.frombuffer(w.readframes(w.getnframes()), np.int16).astype(float) / 32768
        y = ev.to_audio(x, 44100)
        for a in ('vosk', 'whisper'):
            t = ev.ASR[a](y); e, n = ev.wer(text, t); h = ev.hits(text, t)
            out[f'{tag}/{k}/{a}'] = t; print(tag, k, a, repr(t), f'hits {h}/{n}', flush=True)
            s = tot.setdefault((tag, a), [0, 0, 0]); s[0] += e; s[1] += n; s[2] += h
print()
for (tag, a), (e, n, h) in tot.items(): print(f'{tag:8s} {a:8s} words {h}/{n} correct ({100*h/n:.0f}%), WER {e/n:.2f}')
json.dump({'hyps': out, 'totals': {f'{t}/{a}': dict(words=n, correct=h, wer=round(e/n, 3)) for (t, a), (e, n, h) in tot.items()}}, open('asr_say48.json', 'w'), indent=1)
# waveform agreement
for k in P:
    a = [np.frombuffer(wave.open(f'{t}_{k}.wav').readframes(10**9), np.int16).astype(float) for t in ('v11_48k', 'new_48k')]
    n = min(map(len, a)); c = np.correlate(a[0][:n] - a[0][:n].mean(), a[1][:n] - a[1][:n].mean(), 'valid')[0] / (np.std(a[0][:n]) * np.std(a[1][:n]) * n)
    print(k, 'durations', [round(len(z) / 44100, 2) for z in a], 'zero-lag corr %.3f' % c)
