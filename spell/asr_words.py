"""Offline check of the spelling words: render each word on its own ("colour.") and its example
sentence with the engine's own rules and allophones, for the 48K beeper and the 128K AY voice,
and see whether vosk and Whisper hear the word.  python3 asr_words.py [tuned.json]"""
import sys, json
sys.path.insert(0, '/workspace/opticos-speech/tools')
import front, synth, evaluate as ev
from words import LEVELS, SAME
G = front.load_rules(); FB = synth.build_frames(); FA = synth.build_frames_ay()
def audio(text, voice):
    c = front.to_allophones(text, G)
    return ev.to_audio(synth.play_bits(c, F=FB), synth.FS) if voice == 'beeper' else ev.to_audio(synth.play_ay(c, F=FA), synth.FS_AY)
def heard(word, hyp):
    return any(w in {word, SAME.get(word, word)} for w in ev.norm(hyp))
def check(w, s, sp, asrs=('whisper', 'vosk')):
    row = {}
    for v in ('beeper', 'ay'):
        for form, text in (('word', sp + '.'), ('sentence', s.replace(w, sp))):
            y = audio(text, v)
            for a in asrs:
                t = ev.ASR[a](y).strip(); row[f'{v}/{form}/{a}'] = [t, heard(w, t)]
    return row
if __name__ == '__main__':
    tuned = json.load(open(sys.argv[1])) if len(sys.argv) > 1 else {}
    res = {}
    for lev, words in LEVELS:
        for w, p, s in words:
            s = s.replace('*', w)
            if tuned and w not in tuned: continue
            sp = tuned.get(w) or p or w
            row = check(w, s, sp); res[w] = dict(speech=sp, results=row)
            print('%-10s %-12s %s' % (w, sp, ' '.join('Y' if ok else '.' for t, ok in row.values())),
                  '|', row['beeper/word/whisper'][0][:20], '|', row['ay/word/whisper'][0][:20], flush=True)
    json.dump(res, open(sys.argv[2] if len(sys.argv) > 2 else 'asr_words.json', 'w'), indent=1)
