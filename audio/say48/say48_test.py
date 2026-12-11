#!/usr/bin/env python3
"""Live Fuse 48K (OpticOS ROM, TV speaker, 44.1 kHz, real-time speech): the v1.1
opticvoice.tap baseline (type at Say?) and the combined say128.tap (say48 PROC).
Raw audio: Fuse's samples as they came, cut to the speech, no gain, no filter."""
import os, sys, time, wave, subprocess, importlib.util
from pathlib import Path
import numpy as np
spec = importlib.util.spec_from_file_location('rl', '/workspace/say128-remodel-audio/diag/record_live.py')
rl = importlib.util.module_from_spec(spec); spec.loader.exec_module(rl)
from fuse_phase1 import x, ENV, DATA, Fuse, ensure_x
from fuse_phase2 import type_line
OUT = Path(__file__).resolve().parent
RAW = '/tmp/fuse_say48.raw'
ROM = '/workspace/opticos-screen/build/opticos.rom'
OLD = '/workspace/opticos-speech/opticvoice.tap'      # v1.1 48K tape (unchanged since 24 Nov)
NEW = '/workspace/opticos-speech/say128.tap'
PHRASES = [('hello', 'Hello Nathan, are you ready?', 5.5), ('colour', 'The colour at the centre is rather lovely', 6.5)]

def launch(tape):
    ensure_x()
    env = dict(ENV, SDL_AUDIODRIVER='disk', SDL_DISKAUDIOFILE=RAW, SDL_DISKAUDIODELAY='20')
    f = Fuse.__new__(Fuse)
    args = ['fuse-sdl', '--machine', '48', '--rom-48', ROM, '--no-auto-load', '--traps', '--fastload',
            '--no-confirm-actions', '--no-statusbar', '--graphics-filter', 'normal', '--speed', '100',
            '--sound', '--sound-freq', '44100', '--speaker-type', 'TV speaker', '--tape', tape]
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

def size(): return os.path.getsize(RAW) if os.path.exists(RAW) else 0

def run(tag, tape, fmt, shotname=None):
    if os.path.exists(RAW): os.remove(RAW)
    f = launch(tape); time.sleep(4.5)
    type_line(f, 'LOAD ""'); time.sleep(14)
    marks = []
    for name, text, wait in PHRASES:
        x('xdotool', 'windowfocus', '--sync', f.win); time.sleep(0.3)
        a = size(); type_line(f, fmt % text); time.sleep(wait); marks.append((name, a, size()))
        print(tag, name, flush=True)
    if shotname:
        rl.SHOTS = OUT; rl.shot(f, shotname)
    raw = open(RAW, 'rb').read(); f.close()
    for name, a, b in marks:
        d = np.frombuffer(raw[a // 4 * 4:b // 4 * 4], np.int16).reshape(-1, 2)[:, 0]
        n = 2205; xf = d.astype(float)
        e = np.array([np.abs(np.diff(xf[i:i + n])).mean() for i in range(0, len(xf) - n, n)])
        act = np.flatnonzero(e > 50)
        d = d[max(0, (act[0] - 4) * n):min(len(d), (act[-1] + 6) * n)]
        p = OUT / f'{tag}_{name}.wav'
        with wave.open(str(p), 'wb') as w:
            w.setnchannels(1); w.setsampwidth(2); w.setframerate(44100); w.writeframes(d.tobytes())
        subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', str(p), '-codec:a', 'libmp3lame', '-q:a', '4', str(p.with_suffix('.mp3'))], check=True)
        print(tag, name, '%.2fs peak %d' % (len(d) / 44100, np.abs(d.astype(int)).max()))

if __name__ == '__main__':
    which = sys.argv[1]
    if which == 'old': run('v11_48k', OLD, '%s')
    else: run('new_48k', NEW, 'say48 "%s"', 'say48_fuse48k.png')
