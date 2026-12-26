"""Голоса нечисти из живых записей (opengameart.org, CC0). Запуск: python real_sfx.py <папка с моно wav> <папка прежних звуков> <assets/audio>"""
import sys, os, wave
import numpy as np
from scipy.signal import resample_poly, butter, sosfilt, fftconvolve
SR = 44100
SRC, OLD, OUT = sys.argv[1:4]
def rd(p):
    f = wave.open(p); x = np.frombuffer(f.readframes(f.getnframes()), np.int16).astype(np.float64) / 32768; r = f.getframerate(); x = x.reshape(-1, f.getnchannels()).mean(1)
    return x if r == SR else resample_poly(x, SR // np.gcd(SR, r), r // np.gcd(SR, r))
def trim(x, t=0.02):
    m = np.abs(x) > np.abs(x).max() * t; i = np.where(m)[0]; return x[max(i[0] - 200, 0):i[-1] + 400]
def pitch(x, k):  # как плёнка: ниже и длиннее
    n = int(len(x) / k); return np.interp(np.arange(n) * k, np.arange(len(x)), x)
def lp(x, f): return sosfilt(butter(2, f, 'low', fs=SR, output='sos'), x)
def hp(x, f): return sosfilt(butter(2, f, 'high', fs=SR, output='sos'), x)
rng = np.random.default_rng(5)
def room(x, wet, t=0.5, f=3200):
    n = int(SR * t); ir = rng.standard_normal(n) * np.exp(-np.linspace(0, 6.5, n)); ir[:300] *= np.linspace(0, 1, 300); ir = lp(ir, f); ir /= np.sqrt((ir ** 2).sum()); y = np.concatenate([x, np.zeros(n)]); return y + wet * fftconvolve(y, ir)[:len(y)]
def drive(x, k): return np.tanh(x * k) / np.tanh(k)
def mix(parts):
    n = max(int(d * SR) + len(x) for x, g, d in parts); y = np.zeros(n)
    for x, g, d in parts: i = int(d * SR); y[i:i + len(x)] += x * g
    return y
def norm(x): return x / (np.abs(x).max() + 1e-9)
def save(n, x, rms):
    x = trim(x, 0.012); k = 300; x[-k:] *= np.linspace(1, 0, k); a = np.abs(x) > np.abs(x).max() * 0.05; r = np.sqrt((x[a] ** 2).mean()); x = x * rms / r; pk = np.abs(x).max()
    if pk > 0.96: x = np.tanh(x / pk * 1.4) / np.tanh(1.4) * 0.96
    f = wave.open(os.path.join(OUT, n + '.wav'), 'wb'); f.setnchannels(1); f.setsampwidth(2); f.setframerate(SR); f.writeframes((x * 32767).astype(np.int16).tobytes()); f.close()
def one(n, layers, keep=0.0, wet=0.12, d=1.0, rms=0.22, low=None):
    p = []
    for q in layers: s, k, g = q[:3]; p.append((norm(pitch(trim(rd(os.path.join(SRC, s + '.wav'))), k)), g, q[3] if len(q) > 3 else 0.0))
    o = os.path.join(OLD, n + '.wav')
    if keep > 0 and os.path.exists(o): p.append((norm(rd(o)), keep, 0.0))
    y = mix(p)
    if low: y = lp(y, low)
    save(n, room(drive(norm(y), d), wet), rms)
def tri(n, srcs, **kw):  # три разных голоса на зов врага
    for i, l in enumerate(srcs): one(n if i == 0 else '%s_%d' % (n, i), l, **kw)
tri('a_upyr', [[('msp__1', .92, 1), ('80__grunt_03', .8, .4)], [('msp__3', .8, 1), ('msp__7', .9, .5, .12)], [('msp__10', .82, 1)]], keep=.25, d=1.6)
one('die_upyr', [('msp__10', .7, 1), ('80__burble_01', .7, .5, .25)], keep=.2, d=1.5, rms=.18)
tri('a_zlyden', [[('goblins__goblin-1', 1.25, 1)], [('goblins__goblin-5', 1.3, 1)], [('goblins__goblin-11', 1.2, 1)]], wet=.08, rms=.24)
one('die_zlyden', [('goblins__goblin-12', 1.3, 1)], rms=.24)
tri('a_anchutka', [[('goblins__goblin-6', 1.0, 1)], [('goblins__goblin-7', .95, 1)], [('goblins__goblin-13', 1.0, 1)]], wet=.08, rms=.23)
one('die_anchutka', [('goblins__goblin-15', 1.05, 1)], rms=.24)
tri('a_kikimora', [[('mv2__13', .8, 1), ('80__scream_01', .9, .35)], [('mv2__15', .75, 1)], [('mv2__14', .8, 1), ('mv2__16', .7, .5, .15)]], keep=.2, wet=.25)
one('die_kikimora', [('80__scream_01', .8, 1)], keep=.2, wet=.25)
tri('a_volkolak', [[('80__barking_01', .55, 1), ('msp__7', 1.0, .5)], [('80__barking_02', .55, 1), ('msp__3', .9, .5)], [('80__roar_02', .9, 1), ('80__barking_01', .6, .6, .2)]], keep=.3, d=1.7)
one('die_volkolak', [('80__howl', .75, 1), ('80__hurt_04', .7, .7)], keep=.2, wet=.2)
tri('a_penek', [[('80__troll_01', .55, 1)], [('80__troll_02', .5, 1)], [('80__troll_03', .5, 1), ('msp__8', .8, .4)]], keep=.5, wet=.2)
one('die_penek', [('msp__8', .75, 1), ('80__troll_01', .5, .6)], keep=.6, rms=.15)
tri('a_rudokop', [[('80__grunt_01', .75, 1)], [('80__grunt_02', .7, 1)], [('80__hurt_05', .7, 1), ('80__grunt_03', .7, .6, .12)]], keep=.4, d=1.5)
one('die_rudokop', [('80__grunt_01', .6, 1), ('80__hurt_04', .6, .6, .1)], keep=.7, rms=.16)
tri('a_vodyanoy', [[('80__burble_01', .75, 1), ('80__burp_01', .7, .6)], [('80__burble_02', .7, 1)], [('80__burp_02', .7, 1), ('80__burble_01', .9, .5, .2)]], keep=.2)
one('die_vodyanoy', [('80__burp_02', .55, 1), ('80__burble_02', .6, .8, .2)], keep=.2, rms=.19)
tri('a_vorozheya', [[('yelling__3grunt2', .8, 1), ('mv2__9', .8, .5)], [('yelling__3grunt6', .75, 1)], [('mv2__1', .65, 1)]], keep=.35, wet=.4)
one('die_vorozheya', [('yelling__2yell10', .8, 1)], keep=.3, wet=.4)
tri('a_mara', [[('80__scream_02', .6, 1), ('80__breath', .5, .5)], [('80__scream_01', .55, 1)], [('mv2__2', .5, 1)]], keep=.45, wet=.6, low=5200)
one('die_mara', [('80__scream_01', .5, 1), ('80__breath', .5, .7, .3)], keep=.4, wet=.6)
tri('a_zharnik', [[('80__alien_02', .8, 1), ('80__spit_01', .8, .6)], [('80__spit_02', .8, 1)], [('80__monster_01', .8, 1)]], keep=.4)
one('die_zharnik', [('80__spit_02', .7, 1), ('80__monster_05', .7, .7, .1)], keep=.4)
tri('a_zmeenysh', [[('80__alien_01', .85, 1)], [('80__alien_04', .8, 1)], [('80__bug_02', .7, 1), ('80__spit_01', .9, .5)]], keep=.35, rms=.2)
one('die_zmeenysh', [('80__alien_03', .8, 1)], keep=.3, rms=.18)
tri('a_kamenets', [[('80__monster_07', .75, 1)], [('80__roar_01', .6, 1)], [('80__weird_05', .6, 1), ('80__monster_07', .6, .6)]], keep=.6, wet=.25)
one('die_kamenets', [('80__roar_02', .55, 1)], keep=.8, wet=.25, rms=.18)
# ящеры
tri('a_yashka', [[('80__alien_01', 1.5, 1), ('goblins__goblin-7', 1.5, .35)], [('80__alien_04', 1.45, 1)], [('80__spit_01', 1.3, 1), ('80__alien_02', 1.6, .6)]], rms=.2)
one('die_yashka', [('80__alien_04', 1.2, 1), ('80__spit_02', 1.2, .5, .1)], rms=.2)
tri('a_yakop', [[('80__roar_02', 1.15, 1), ('80__alien_01', .8, .6)], [('80__monster_05', 1.0, 1), ('80__spit_01', .9, .5)], [('80__roar_01', 1.1, 1), ('80__alien_04', .75, .5, .08)]], d=1.5, wet=.15)
one('die_yakop', [('80__roar_01', .85, 1), ('80__alien_01', .6, .6, .15)], wet=.2)
tri('a_yaplev', [[('80__spit_01', .8, 1), ('80__burble_01', 1.1, .5)], [('80__alien_02', .95, 1), ('80__spit_02', .9, .7)], [('80__burble_02', 1.2, .8), ('80__alien_01', .9, .8)]], wet=.15)
one('die_yaplev', [('80__burble_02', .9, 1), ('80__alien_04', .7, .8, .1)], wet=.2)
tri('a_yapan', [[('80__roar_01', .62, 1), ('80__alien_01', .5, .6)], [('80__roar_02', .58, 1), ('80__troll_02', .6, .6)], [('80__monster_07', .6, 1), ('80__roar_01', .7, .6)]], d=1.7, wet=.25)
one('die_yapan', [('80__roar_01', .5, 1), ('80__monster_05', .5, .7, .2)], wet=.3, rms=.19)
tri('a_voevoda', [[('yelling__yell2', .78, 1)], [('yelling__yell5', .8, 1)], [('yelling__yell3', .7, 1)]], keep=.2, wet=.4, d=1.6)
one('die_voevoda', [('yelling__3yell10', .75, 1)], keep=.2, wet=.45)
one('a_strelec', [('80__alien_05', .8, .7)], keep=1.0, rms=.24)
# общие рыки: ими говорят вожаки, их высоту меняет сама игра
one('growl', [('msp__8', .8, 1), ('msp__1', .7, .8, .08)], keep=.5, d=1.8, wet=.2, rms=.2)
one('roar', [('msp__8', .62, 1), ('msp__10', .55, .9, .05), ('yelling__yell5', .55, .6, .1), ('80__roar_02', .5, .8, .15)], keep=.55, d=2.0, wet=.45, rms=.24)
one('howl', [('80__howl', .42, 1), ('80__howl', .36, .5, .5)], keep=.45, wet=.6, rms=.21)
one('wail', [('80__scream_01', .42, 1), ('yelling__2yell8', .6, .4, .3)], keep=.55, wet=.7, rms=.2)
# Соловьиный свист: два тона, дыхание, гул леса
n = int(SR * 1.7); t = np.arange(n) / SR; f = 1750 + 1500 * np.clip(t / .35, 0, 1) - 900 * np.clip((t - .55) / .5, 0, 1) + 1300 * np.clip((t - 1.0) / .25, 0, 1) + 60 * np.sin(2 * np.pi * 9 * t); ph = 2 * np.pi * np.cumsum(f) / SR
env = np.clip(t / .05, 0, 1) * np.clip((1.62 - t) / .3, 0, 1) * (1 - .55 * np.exp(-((t - .95) / .05) ** 2)); br = hp(rng.standard_normal(n), 1800) * .16
w = (np.sin(ph) + .18 * np.sin(2 * ph) + .06 * np.sin(3 * ph) + br * (1 + .7 * np.sin(ph))) * env * (1 + .12 * lp(rng.standard_normal(n), 30) * 8)
save('whistle', room(w, .7, 1.2, 6000), .2)
# Живые стоны героев: мужские и женские
def cut(x, a, b): return x[int(a * SR):int(b * SR)]
for i, (s, k) in enumerate([('yelling__3grunt1', .72), ('yelling__3grunt4', .72), ('yelling__yell6', .95), ('yelling__3grunt3', .75)]): one('ow_m%d' % i, [(s, k, 1)], wet=.06, rms=.2)
for i, s in enumerate(['rpg__t1_damaged1', 'rpg__t1_damaged3', 'rpg__t2_damaged2', 'rpg__t3_damaged1']): one('ow_f%d' % i, [(s, .97, 1)], wet=.06, rms=.2)
for i, (s, k) in enumerate([('yelling__yell3', .95), ('yelling__yell8', .85), ('yelling__3yell4', .8)]): one('die_m%d' % i, [(s, k, 1)], wet=.15, rms=.22)
for i, s in enumerate(['yelling__1yell1', 'yelling__2yell10', 'yelling__1yell5']): one('die_f%d' % i, [(s, .95, 1)], wet=.15, rms=.21)
print('готово')
