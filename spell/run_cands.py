import sys, json
from asr_words import check
from words import LEVELS
from cands import C
S = {w: s for l, ws in LEVELS for w, s, p in ws}
out = {}
for w, cs in C.items():
    for c in cs:
        row = check(w, S[w], c); n = sum(ok for t, ok in row.values())
        out.setdefault(w, {})[c] = row
        print('%-10s %-13s %d/8 %s' % (w, c, n, ' '.join('Y' if ok else '.' for t, ok in row.values())), flush=True)
json.dump(out, open('asr_cands.json', 'w'), indent=1)
