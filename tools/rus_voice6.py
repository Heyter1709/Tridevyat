"""Режет записи версии 6.0 (tools/rus_lines6.py) на реплики. Запуск из папки игры: python tools/rus_voice6.py <папка p<N><a|b>.mp3> [assets/voice]
Каждая запись есть в двух дублях: берётся тот, где длина фразы ближе к ожидаемой, а паузы вокруг неё чище."""
import sys, os, re, glob, subprocess
from concurrent.futures import ThreadPoolExecutor
import numpy as np
from scipy.signal import butter, sosfilt
import imageio_ffmpeg
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from rus_lines import B
from rus_lines6 import P
SR = 44100; FF = imageio_ffmpeg.get_ffmpeg_exe(); SRC = sys.argv[1]; OUT = sys.argv[2] if len(sys.argv) > 2 else None
def load(p): return np.frombuffer(subprocess.run([FF, '-v', 'error', '-i', p, '-ac', '1', '-ar', str(SR), '-f', 's16le', '-'], capture_output=True, check=True).stdout, np.int16).astype(np.float64) / 32768
def runs(x, gap=0.12, th=0.010):
    h = 441; n = len(x) // h; e = np.sqrt((x[:n * h].reshape(n, h) ** 2).mean(1)); out = []
    for i in np.where(e > th)[0]:
        if out and (i - out[-1][1]) * h / SR < gap: out[-1][1] = i
        else: out.append([i, i])
    return [(a * h / SR, (b + 1) * h / SR) for a, b in out if (b - a) * h / SR > 0.05]
size = lambda s: len(re.sub(r'[^а-яёa-z]', '', s.lower()))
sent = lambda s: len(re.findall(r'[.!?]+', s))
def align(rs, L, a, b, c0):
    N = len(L); M = len(rs); INF = 1e9; C = np.full((N + 1, M + 1), INF); Q = np.zeros((N + 1, M + 1), int); C[0][0] = 0; ex = [c0 + a * sent(s) + b * size(s) for s in L]
    for i in range(1, N + 1):
        for j in range(i, M + 1):
            for k in range(i - 1, j):
                if C[i - 1][k] >= INF: continue
                d = rs[j - 1][1] - rs[k][0]; g = rs[j][0] - rs[j - 1][1] if j < M else 1.0; inner = max([rs[q + 1][0] - rs[q][1] for q in range(k, j - 1)] + [0])
                c = C[i - 1][k] + ((d - ex[i - 1]) / (0.25 * ex[i - 1] + 0.2)) ** 2 + 1.0 * max(0.3 - g, 0) / 0.3 + 1.0 * max(inner - 0.45, 0)
                if c < C[i][j]: C[i][j] = c; Q[i][j] = k
    j = M; cut = []
    for i in range(N, 0, -1): k = Q[i][j]; cut.append((rs[k][0], rs[j - 1][1])); j = k
    return cut[::-1], C[N][M], ex
ps = sorted(glob.glob(os.path.join(SRC, 'p*.mp3')))
with ThreadPoolExecutor(6) as w: T = {os.path.basename(p)[1:-4]: x for p, x in zip(ps, w.map(load, ps))}
R = {}; tempo = {}
for v in 'mfytz':
    a, b, c0 = 0.25, 0.07, 0.1; ns = [n for n in T if P[int(n[:-1])][0] == v]
    for it in range(5):
        X = []; Y = []
        for n in ns:
            L = [q[1] for q in P[int(n[:-1])][1]]; R[n] = align(runs(T[n]), L, a, b, c0)
            for s, (u, w_) in zip(L, R[n][0]): X.append([sent(s), size(s), 1]); Y.append(w_ - u)
        q = np.linalg.lstsq(np.array(X, float), np.array(Y), rcond=None)[0]; a, b, c0 = max(float(q[0]), 0.05), float(q[1]), float(q[2])
    tempo[v] = (round(a, 2), round(b, 3), round(c0, 2))
print('темп', tempo)
best = {}; rows = []
for n, (cut, c, ex) in R.items():
    bi = int(n[:-1]); rs = runs(T[n])
    for i, ((u, w_), e) in enumerate(zip(cut, ex)):
        pre = u - max([z[1] for z in rs if z[1] <= u + 1e-6] + [u - 1]); post = min([z[0] for z in rs if z[0] >= w_ - 1e-6] + [w_ + 1]) - w_; g = min(pre, post)
        k = abs((w_ - u) - e) / (0.25 * e + 0.2) + 0.6 * max(0.28 - g, 0) / 0.28 + 0.08 * c / len(cut)
        if (bi, i) not in best or k < best[(bi, i)][0]: best[(bi, i)] = (k, n, u, w_, e, g)
cnt = {}
for b in B:
    for k, t in b: cnt['rus_' + k] = cnt.get('rus_' + k, 0) + 1
cnt['rus_b_zhar'] = 0 # её теперь говорит женский голос
NAME = {'m': 'rus_', 'f': 'rusf_', 'y': 'rus_b_', 't': 'rus_oak_', 'z': 'rus_b_'}
eqs = butter(2, 70, 'high', fs=SR, output='sos'); pool = ThreadPoolExecutor(8); fs = []
for bi, (v, L) in enumerate(P):
    for i, (k, s) in enumerate(L):
        q = NAME[v] + k; j = cnt.get(q, 0); cnt[q] = j + 1; name = '%s_%d.ogg' % (q, j)
        if (bi, i) not in best: rows.append((9, name + ' НЕТ ЗАПИСИ ' + s)); continue
        c, n, u, w_, e, g = best[(bi, i)]; rows.append((c, '%-24s p%-4s %6.2f-%6.2f ждали %.1f вышло %.1f пауза %.2f  %s' % (name, n, u, w_, e, w_ - u, g, s)))
        if not OUT: continue
        x = T[n]; y = x[max(int((u - min(0.05, g * .5)) * SR), 0):int((w_ + min(0.14, g * .6)) * SR)].copy(); y = sosfilt(eqs, y); m = 350; y[:m] *= np.linspace(0, 1, m); y[-m * 6:] *= np.linspace(1, 0, m * 6)
        act = np.abs(y) > np.abs(y).max() * 0.06; y *= 0.16 / np.sqrt((y[act] ** 2).mean()); y = np.where(np.abs(y) > .7, np.sign(y) * (.7 + .25 * np.tanh((np.abs(y) - .7) / .25)), y)
        fs.append(pool.submit(subprocess.run, [FF, '-v', 'error', '-y', '-f', 's16le', '-ar', str(SR), '-ac', '1', '-i', '-', '-c:a', 'libvorbis', '-q:a', '4', os.path.join(OUT, name)], input=(y * 32767).astype(np.int16).tobytes(), check=True))
for f in fs: f.result()
rows.sort(reverse=True); print(len(rows), 'реплик; хуже всего сошлись:'); print('\n'.join(r for _, r in rows[:36])); print({n: round(r[1], 1) for n, r in R.items()})
