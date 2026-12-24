"""Режет реплики из записей чтецов по меткам слов. Запуск: python cut_voice.py <папка wav> <папка меток json> <assets/voice> <lines.gd>"""
import sys, os, json, wave, glob
import numpy as np
from scipy.signal import resample_poly, butter, sosfilt, fftconvolve, stft, istft
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from voice_lines import V, B
SR = 44100; PCM, ASR, OUT, GD = sys.argv[1:5]; RAW = sys.argv[5] if len(sys.argv) > 5 else ''
W = {}; X = {}; rng = np.random.default_rng(3)
def words(n):
    if n not in W: W[n] = json.load(open(os.path.join(ASR, n + '.json'), encoding='utf-8'))
    return W[n]
def pcm(n):
    if n not in X: f = wave.open(os.path.join(PCM, n + '.wav')); X.clear(); X[n] = np.frombuffer(f.readframes(f.getnframes()), np.int16).astype(np.float64) / 32768
    return X[n]
def find(n, a, b):
    g = []; c = []
    for i, q in enumerate(words(n)):
        if c and q[1] - words(n)[c[-1]][2] >= 0.2: g.append(c); c = []
        c.append(i)
    g.append(c); st = lambda k: int(words(n)[g[k][0]][1]); i = min(range(len(g)), key=lambda k: abs(st(k) - a)); j = min(range(len(g)), key=lambda k: abs(st(k) - b)); return [k for q in g[i:j + 1] for k in q]
def cut(n, a, b, pick=None):
    w = words(n); x = pcm(n); ids = find(n, a, b); ids = [ids[k] for k in pick] if pick else ids; runs = []
    for i in ids:
        if runs and i == runs[-1][-1] + 1 and w[i][1] - w[i - 1][2] < 0.28: runs[-1].append(i)
        else: runs.append([i])
    out = []
    for r in runs:
        lo = w[r[0] - 1][2] if r[0] > 0 else 0; hi = w[r[-1] + 1][1] if r[-1] + 1 < len(w) else 1e9; s = max(w[r[0]][1] - 0.09, (lo + w[r[0]][1]) / 2 if w[r[0]][1] - lo < 0.18 else 0); e = min(w[r[-1]][2] + 0.16, (hi + w[r[-1]][2]) / 2 if hi - w[r[-1]][2] < 0.32 else 1e9)
        y = x[int(s * SR):int(e * SR)].copy(); k = int(0.012 * SR); y[:k] *= np.linspace(0, 1, k); y[-k * 2:] *= np.linspace(1, 0, k * 2); out += [y, np.zeros(int(0.10 * SR))]
    return np.concatenate(out[:-1])
def noise(n):  # самая тихая секунда записи
    x = pcm(n)[SR * 20:SR * 200]; h = SR // 2; e = [(np.sqrt((x[i:i + h] ** 2).mean()), i) for i in range(0, len(x) - h, h // 2)]; e = [q for q in e if q[0] > 1e-5]; return x[min(e)[1]:min(e)[1] + h]
def clean(y, ns):
    f, t, S = stft(y, SR, nperseg=1024); N = np.abs(stft(ns, SR, nperseg=1024)[2]).mean(1, keepdims=True); A = np.abs(S); g = np.clip(1 - 1.6 * N / (A + 1e-9), 0.12, 1); return istft(S * g, SR, nperseg=1024)[1][:len(y)]
def pitch(x, k): m = int(len(x) / k); return np.interp(np.arange(m) * k, np.arange(len(x)), x)
def tempo(x, r):  # быстрее в r раз, высота прежняя
    if abs(r - 1) < 0.02: return x
    F = 1400; H = F // 2; win = np.hanning(F); m = int(len(x) / r); y = np.zeros(m + 2 * F); z = np.zeros(m + 2 * F); x = np.concatenate([np.zeros(700), x, np.zeros(2 * F + 1500)]); p = 700
    for o in range(0, m, H):
        c = 700 + int(o * r)
        if o:
            ref = x[p + H:p + H + H]; best = c; bv = -9
            a = max(c - 480, 0); seg = x[a:c + 480 + H]; cr = fftconvolve(seg, ref[::-1], 'valid'); en = np.sqrt(np.convolve(seg ** 2, np.ones(H), 'valid')) + 1e-6; best = a + int(np.argmax(cr / en)); c = best
        if c + F > len(x): break
        y[o:o + F] += x[c:c + F] * win; z[o:o + F] += win; p = c
    return (y / np.maximum(z, 1e-3))[:m]
def eq(x): b = lambda f, t: sosfilt(butter(2, f, t, fs=SR, output='sos'), x); return b(85, 'high') + 0.28 * b(2600, 'high')
def comp(x):
    e = np.sqrt(np.convolve(x ** 2, np.ones(700) / 700, 'same')) + 1e-6; m = np.percentile(e, 92); return x * (np.maximum(e / m, 0.18) ** -0.35)
def room(x, wet, big):
    n = int(SR * (0.35 + big * 1.3)); ir = rng.standard_normal(n) * np.exp(-np.linspace(0, 6.5, n)); ir = sosfilt(butter(1, [250, 4200], 'band', fs=SR, output='sos'), ir); ir /= np.sqrt((ir ** 2).sum()); y = np.concatenate([x, np.zeros(int(n * .7))]); return y + wet * fftconvolve(y, ir)[:len(y)]
def save(p, x, rms):
    a = np.abs(x) > np.abs(x).max() * 0.06; x = x * rms / np.sqrt((x[a] ** 2).mean()); pk = np.abs(x).max()
    if pk > 0.95: x = np.where(np.abs(x) > .7, np.sign(x) * (.7 + .25 * np.tanh((np.abs(x) - .7) / .25)), x)
    i = np.where(np.abs(x) > 0.004)[0]; x = x[max(i[0] - 300, 0):i[-1] + 600]; x[-400:] *= np.linspace(1, 0, 400); f = wave.open(p, 'wb'); f.setnchannels(1); f.setsampwidth(2); f.setframerate(SR); f.writeframes((x * 32767).astype(np.int16).tobytes()); f.close()
jobs = [(q[0], '%s_%s_%d' % (h, k, i), p, r, q, 0) for h, (p, r, d) in V.items() for k, l in d.items() for i, q in enumerate(l)] + [(q[0], 'boss_%s_%d' % (h, i), p, r, q, 1) for h, (p, r, l) in B.items() for i, q in enumerate(l)]
for f in glob.glob(os.path.join(OUT, '*.wav')) + glob.glob(os.path.join(OUT, '*.import')): os.remove(f)
ns = {}
for n, name, p, r, q, boss in sorted(jobs, key=lambda j: j[0]):
    if n not in ns: ns[n] = noise(n)
    y = clean(cut(n, q[1], q[2], q[4] if len(q) > 4 else None), ns[n]); y = y / np.abs(y).max()
    if RAW: save(os.path.join(RAW, name + '.wav'), y, .16)
    y = tempo(pitch(y, p), (1.06 if boss else 1.1) / p) if p < 1 else tempo(pitch(y, p), 1.1 / p)
    save(os.path.join(OUT, name + '.wav'), room(comp(eq(y)), r, r), .2 if boss else .17)
def gd(s): return json.dumps(s, ensure_ascii=False)
o = ['class_name Lines', 'extends RefCounted', '## Слова героев и вожаков. Собрано tools/cut_voice.py из tools/voice_lines.py: подписи следуют за живыми чтецами, править надо там.', 'const HERO := {']
o += ['\t%s: {%s},' % (gd(h), ', '.join('%s: %s' % (gd(k), gd([q[3] for q in l])) for k, l in d.items())) for h, (p, r, d) in V.items()] + ['}', 'const BOSS := {'] + ['\t%s: %s,' % (gd(h), gd([q[3] for q in l])) for h, (p, r, l) in B.items()] + ['}', '']
open(GD, 'w', encoding='utf-8', newline='\n').write('\n'.join(o)); print(len(jobs), 'реплик')
