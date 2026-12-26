"""Режет записи вожаков (tools/rus_lines62.py) на реплики. Запуск из папки игры: python tools/rus_voice62.py <папка <вожак>.<a|b>.mp3> [assets/voice]
У каждого вожака свой голос и свой темп, поэтому темп подбирается по его двум дублям. Берётся дубль, где длина фразы ближе к ожидаемой, а паузы вокруг чище.
Голоса не перекраиваются: ни высота, ни скорость не меняются, только громкость и лёгкий отзвук поля."""
import sys, os, re, glob, subprocess
import numpy as np
from scipy.signal import butter, sosfilt
import imageio_ffmpeg
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from concurrent.futures import ThreadPoolExecutor
from rus_lines62 import P, lines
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
com = lambda s: s.count(',')
marks = lambda s: sent(s) - 1 + com(s) # столько пауз может быть внутри фразы
def align(rs, L, a, b, c0, cc): # делит куски речи на реплики по порядку, ошибаясь в длине как можно меньше
    N = len(L); M = len(rs); INF = 1e9; C = np.full((N + 1, M + 1), INF); Q = np.zeros((N + 1, M + 1), int); C[0][0] = 0; ex = [c0 + a * sent(s) + cc * com(s) + b * size(s) for s in L]
    for i in range(1, N + 1):
        for j in range(i, M + 1):
            for k in range(i - 1, j):
                if C[i - 1][k] >= INF: continue
                d = rs[j - 1][1] - rs[k][0]; g = rs[j][0] - rs[j - 1][1] if j < M else 1.0
                c = C[i - 1][k] + ((d - ex[i - 1]) / (0.25 * ex[i - 1] + 0.2)) ** 2 + 1.2 * max(0.6 - g, 0) / 0.6; ni = j - k - 1; m = marks(L[i - 1]); c += 1.2 * max(ni - m, 0) + 0.25 * max(m - ni, 0)
                if c < C[i][j]: C[i][j] = c; Q[i][j] = k
    j = M; cut = []
    for i in range(N, 0, -1): k = Q[i][j]; cut.append((rs[k][0], rs[j - 1][1])); j = k
    return cut[::-1], C[N][M], ex
jobs = []; pool = ThreadPoolExecutor(8)
bad = 0; hp = butter(2, 60, 'high', fs=SR, output='sos'); per = []
for boss in P:
    L = lines(boss); W = [q[1] for q in L]; T = {k: load(os.path.join(SRC, boss + '.' + k + '.mp3')) for k in 'ab' if os.path.exists(os.path.join(SRC, boss + '.' + k + '.mp3'))}
    if not T: print('НЕТ ЗАПИСИ', boss); bad += 1; continue
    a, b, c0, cc = 0.35, 0.075, 0.1, 0.15; R = {}; RS = {}
    for k in T: # куски речи; если фраз меньше, чем нужно, паузы ищутся мельче
        for gap in (0.2, 0.14, 0.1, 0.07):
            RS[k] = runs(T[k], gap)
            if len(RS[k]) >= len(W): break
    for it in range(8):
        X = []; Y = []
        for k in T:
            if len(RS[k]) < len(W): R.pop(k, None); continue
            R[k] = align(RS[k], W, a, b, c0, cc)
            for s, (u, w) in zip(W, R[k][0]): X.append([sent(s), size(s), 1, com(s)]); Y.append(w - u)
        if not X: break
        lam = np.diag([4.0, 200.0, 4.0, 4.0]); p0 = np.array([0.4, 0.075, 0.1, 0.15]); XA = np.array(X, float); q = np.linalg.solve(XA.T @ XA + lam, XA.T @ np.array(Y) + lam @ p0); a, b, c0, cc = max(q[0], 0.05), max(q[1], 0.03), q[2], max(q[3], 0.0)
    if not R: print('СЛИЛИСЬ', boss, {k: len(RS[k]) for k in T}); bad += 1; continue
    print('== %s: темп %.2f %.3f %.2f %.2f, дубли %s' % (boss, a, b, c0, cc, {k: round(r[1], 1) for k, r in R.items()})); cnt = {}
    for i, (key, s) in enumerate(L):
        best = None
        for k, (cut, c, ex) in R.items():
            u, w = cut[i]; pre = u - (cut[i - 1][1] if i else u - 1); post = (cut[i + 1][0] if i + 1 < len(cut) else w + 1) - w; g = min(pre, post)
            inn = max([z2[0] - z1[1] for z1, z2 in zip(RS[k], RS[k][1:]) if z1[0] >= u - 1e-6 and z2[1] <= w + 1e-6] + [0]); sc = abs((w - u) - ex[i]) / (0.25 * ex[i] + 0.2) + 0.6 * max(0.28 - g, 0) / 0.28 + 0.08 * c / len(cut) + (0.5 if inn > g + 0.05 else 0); ni = len([1 for z in RS[k] if z[0] >= u - 1e-6 and z[1] <= w + 1e-6]) - 1; sc += 0.6 * max(ni - marks(s), 0)
            if best is None or sc < best[0]: best = (sc, k, u, w, ex[i], g, inn, ni)
        sc, k, u, w, e, g, inn, ni = best; j = cnt.get(key, 0); cnt[key] = j + 1; name = 'rus_%s_%d.ogg' % (key, j)
        print('%-24s %s %5.2f-%5.2f ждали %.1f вышло %.1f пауза %.2f внутри %.2f кусков %d/%d оценка %.2f%s  %s' % (name, k, u, w, e, w - u, g, inn, ni + 1, marks(s) + 1, sc, ' !!' if sc > .6 or ni > marks(s) or inn > g + .05 else '', s))
        if not OUT: continue
        y = sosfilt(hp, T[k][max(int((u - min(0.05, g * .5)) * SR), 0):int((w + min(0.18, g * .6)) * SR)].copy()); m = 350; y[:m] *= np.linspace(0, 1, m); y[-m * 6:] *= np.linspace(1, 0, m * 6)
        act = np.abs(y) > np.abs(y).max() * 0.06; y *= 0.2 / np.sqrt((y[act] ** 2).mean()); y = np.where(np.abs(y) > .7, np.sign(y) * (.7 + .25 * np.tanh((np.abs(y) - .7) / .25)), y); y = np.concatenate([y, np.zeros(int(.35 * SR))])
        jobs.append(pool.submit(write, y, os.path.join(OUT, name)))
for q in jobs: q.result()
sys.exit(1 if bad else 0)
