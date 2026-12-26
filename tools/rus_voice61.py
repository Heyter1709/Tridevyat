"""Режет записи ящеров (tools/rus_lines61.py) на реплики. Запуск из папки игры: python tools/rus_voice61.py <папка p<N><a|b>.mp3> [assets/voice]
Каждая пачка записана в двух дублях: берётся тот, где длина фразы ближе к ожидаемой, а паузы вокруг неё чище."""
import sys, os, re, glob, subprocess
import numpy as np
from scipy.signal import butter, sosfilt
import imageio_ffmpeg
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from rus_lines61 import P
from boss_sound import write
SR = 44100; FF = imageio_ffmpeg.get_ffmpeg_exe(); SRC = sys.argv[1]; OUT = sys.argv[2] if len(sys.argv) > 2 else None
def load(p): return np.frombuffer(subprocess.run([FF, '-v', 'error', '-i', p, '-ac', '1', '-ar', str(SR), '-f', 's16le', '-'], capture_output=True, check=True).stdout, np.int16).astype(np.float64) / 32768
def runs(x, gap=0.12):
    h = 441; n = len(x) // h; e = np.sqrt((x[:n * h].reshape(n, h) ** 2).mean(1)); th = max(0.010, 0.09 * np.percentile(e, 95)); out = []
    for i in np.where(e > th)[0]:
        if out and (i - out[-1][1]) * h / SR < gap: out[-1][1] = i
        else: out.append([i, i])
    return [(a * h / SR, (b + 1) * h / SR) for a, b in out if (b - a) * h / SR > 0.05]
size = lambda s: len(re.sub(r'[^а-яё]', '', s.lower()))
sent = lambda s: len(re.findall(r'[.!?]+', s))
def align(rs, L, a, b, c0): # делит куски речи на реплики по порядку, ошибаясь в длине как можно меньше
    N = len(L); M = len(rs); INF = 1e9; C = np.full((N + 1, M + 1), INF); Q = np.zeros((N + 1, M + 1), int); C[0][0] = 0; ex = [c0 + a * sent(s) + b * size(s) for s in L]
    for i in range(1, N + 1):
        for j in range(i, M + 1):
            for k in range(i - 1, j):
                if C[i - 1][k] >= INF: continue
                d = rs[j - 1][1] - rs[k][0]; g = rs[j][0] - rs[j - 1][1] if j < M else 1.0
                c = C[i - 1][k] + ((d - ex[i - 1]) / (0.25 * ex[i - 1] + 0.2)) ** 2 + max(0.3 - g, 0) / 0.3
                if c < C[i][j]: C[i][j] = c; Q[i][j] = k
    j = M; cut = []
    for i in range(N, 0, -1): k = Q[i][j]; cut.append((rs[k][0], rs[j - 1][1])); j = k
    return cut[::-1], C[N][M], ex
T = {os.path.basename(p)[1:-4]: load(p) for p in sorted(glob.glob(os.path.join(SRC, 'p*.mp3')))}; R = {}; a, b, c0 = 0.25, 0.08, 0.2
for it in range(6): # темп голоса подбирается по самим записям
    X = []; Y = []
    for n in T:
        L = [q[1] for q in P[int(n[:-1])]]; rs = runs(T[n])
        if len(rs) < len(L): R.pop(n, None); continue
        R[n] = align(rs, L, a, b, c0); cut = R[n][0]
        for s, (u, w) in zip(L, cut): X.append([sent(s), size(s), 1]); Y.append(w - u)
    q = np.linalg.lstsq(np.array(X, float), np.array(Y), rcond=None)[0]; a, b, c0 = max(float(q[0]), 0.05), max(float(q[1]), 0.03), float(q[2])
print('темп', round(a, 2), round(b, 3), round(c0, 2), 'дубли', {n: round(r[1], 1) for n, r in R.items()}, 'слились', [n for n in T if n not in R])
best = {}; cnt = {}; bad = 0; hp = butter(2, 70, 'high', fs=SR, output='sos')
for n, (cut, c, ex) in R.items():
    rs = runs(T[n])
    for i, ((u, w), e) in enumerate(zip(cut, ex)):
        pre = u - max([z[1] for z in rs if z[1] <= u + 1e-6] + [u - 1]); post = min([z[0] for z in rs if z[0] >= w - 1e-6] + [w + 1]) - w; g = min(pre, post)
        k = abs((w - u) - e) / (0.25 * e + 0.2) + 0.6 * max(0.28 - g, 0) / 0.28 + 0.08 * c / len(cut); key = (int(n[:-1]), i)
        if key not in best or k < best[key][0]: best[key] = (k, n, u, w, e, g)
for bi, L in enumerate(P):
    for i, (k, s) in enumerate(L):
        j = cnt.get(k, 0); cnt[k] = j + 1; name = 'rus_%s_%d.ogg' % (k, j)
        if (bi, i) not in best: print('НЕТ ЗАПИСИ', name, s); bad += 1; continue
        c, n, u, w, e, g = best[(bi, i)]; print('%-22s p%s %5.2f-%5.2f ждали %.1f вышло %.1f пауза %.2f оценка %.2f  %s' % (name, n, u, w, e, w - u, g, c, s))
        if not OUT: continue
        y = sosfilt(hp, T[n][max(int((u - min(0.05, g * .5)) * SR), 0):int((w + min(0.14, g * .6)) * SR)].copy()); m = 350; y[:m] *= np.linspace(0, 1, m); y[-m * 6:] *= np.linspace(1, 0, m * 6)
        act = np.abs(y) > np.abs(y).max() * 0.06; y *= 0.18 / np.sqrt((y[act] ** 2).mean()); y = np.where(np.abs(y) > .7, np.sign(y) * (.7 + .25 * np.tanh((np.abs(y) - .7) / .25)), y)
        if k.startswith('b_'): write(y, os.path.join(OUT, name), 'asetrate=%d,aresample=%d,atempo=1.16,bass=g=5:f=130,aecho=0.9:0.9:60|110:0.22|0.12' % (int(SR * .84), SR)); continue # вожак ниже и гулче, темп речи прежний
        subprocess.run([FF, '-v', 'error', '-y', '-f', 's16le', '-ar', str(SR), '-ac', '1', '-i', '-', '-c:a', 'libvorbis', '-q:a', '4', os.path.join(OUT, name)], input=(y * 32767).astype(np.int16).tobytes(), check=True)
sys.exit(1 if bad else 0)
