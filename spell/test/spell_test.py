#!/usr/bin/env python3
"""Live Fuse test of Spelling Bee on the combined say128.tap: 48K (OpticOS ROM) or 128K
(OpticOS + extension ROM). Types LOAD "", RANDOMIZE seed, spell, a level, then the answers
given; takes screenshots and keeps the raw audio (Fuse disk audio, TV speaker, 44.1 kHz).
python3 spell_test.py 48|128 seed level answer1 [answer2 ...]   ('' = just ENTER)"""
import os, sys, time, wave, subprocess, importlib.util
from pathlib import Path
import numpy as np
spec = importlib.util.spec_from_file_location('rl', '/workspace/say128-remodel-audio/diag/record_live.py')
rl = importlib.util.module_from_spec(spec); spec.loader.exec_module(rl)
from fuse_phase1 import x, ENV, DATA, Fuse, ensure_x
from fuse_phase2 import type_line
OUT = Path(__file__).resolve().parent
TAPE = os.environ.get('TAPE', '/workspace/opticos-speech/say128.tap')
ROM0 = '/workspace/opticos-screen/build/opticos.rom'; ROM1 = '/workspace/opticos-screen/build/opticos128ext.rom'
mach, seed, level, answers = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4:]
RAW = '/tmp/fuse_spell%s.raw' % mach
def launch():
    ensure_x()
    env = dict(ENV, SDL_AUDIODRIVER='disk', SDL_DISKAUDIOFILE=RAW, SDL_DISKAUDIODELAY='20')
    f = Fuse.__new__(Fuse)
    m = ['--machine', '48', '--rom-48', ROM0] if mach == '48' else ['--machine', '128', '--rom-128-0', ROM0, '--rom-128-1', ROM1]
    args = ['fuse-sdl'] + m + ['--no-auto-load', '--traps', '--fastload', '--no-confirm-actions', '--no-statusbar',
            '--graphics-filter', 'normal', '--speed', '100', '--sound', '--sound-freq', '44100', '--speaker-type', 'TV speaker', '--tape', TAPE]
    f.p = subprocess.Popen(args, env=env, cwd=DATA, stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)
    for _ in range(50):
        time.sleep(0.2)
        w = x('xdotool', 'search', '--pid', str(f.p.pid)).split()
        if w: f.win = w[-1]; break
    else: raise SystemExit('no window')
    time.sleep(1)
    g = dict(l.split('=') for l in x('xdotool', 'getwindowgeometry', '--shell', f.win).split())
    f.geo = int(g['X']), int(g['Y']), int(g['WIDTH']), int(g['HEIGHT'])
    x('xdotool', 'windowfocus', '--sync', f.win); x('xdotool', 'mousemove', '0', '0')
    return f
size = lambda: os.path.getsize(RAW) if os.path.exists(RAW) else 0
if os.path.exists(RAW): os.remove(RAW)
rl.SHOTS = OUT
f = launch(); time.sleep(4.5)
type_line(f, 'LOAD ""'); time.sleep(16 if mach == '48' else 30)
rl.shot(f, f'm{mach}_loaded.png')
type_line(f, 'RANDOMIZE ' + seed); type_line(f, 'spell'); time.sleep(7)
rl.shot(f, f'm{mach}_menu.png')
marks = []; a = size()
f.key(level); time.sleep(16); marks.append(('word', a, size()))
rl.shot(f, f'm{mach}_word.png')
for i, ans in enumerate(answers):
    type_line(f, ans) if ans else f.key('Return')
    time.sleep(9); rl.shot(f, f'm{mach}_answer{i + 1}.png')
raw = open(RAW, 'rb').read(); f.close()
for name, a, b in marks:
    d = np.frombuffer(raw[a // 4 * 4:b // 4 * 4], np.int16).reshape(-1, 2)[:, 0]
    p = OUT / f'm{mach}_{name}.wav'
    with wave.open(str(p), 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(44100); w.writeframes(d.tobytes())
print('done')
