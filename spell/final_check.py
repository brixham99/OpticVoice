"""ASR check of the final Spelling Bee words (offline engine render, beeper and AY; vosk and Whisper).
A word passes when Whisper hears it, alone or in its sentence, in both voices."""
import json
from asr_words import check
from words import LEVELS
out = {}; tot = {}
for lev, ws in LEVELS:
    for w, sp, s in ws:
        row = check(w, s.replace('*', w), sp)
        b = row['beeper/word/whisper'][1] or row['beeper/sentence/whisper'][1]; a = row['ay/word/whisper'][1] or row['ay/sentence/whisper'][1]
        out[w] = dict(level=lev, speech=sp, sentence=s, passed=bool(a and b), results=row)
        for k, (t, ok) in row.items(): tot[k] = tot.get(k, 0) + ok
        print('%-10s %-12s %s %s' % (w, sp, 'PASS' if a and b else 'fail', ' '.join('Y' if ok else '.' for t, ok in row.values())), flush=True)
out['_totals_of_24'] = tot; print(tot)
json.dump(out, open('asr_final.json', 'w'), indent=1)
