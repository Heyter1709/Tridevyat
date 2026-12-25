"""Режет записи «древнего руса» на реплики по паузам. Запуск: python rus_voice.py <папка mp3 b<N><a|b>.mp3> <assets/voice>
Границы ищет разбором: длина куска должна сойтись с длиной предложения, а у каждой строки своя пауза."""
import sys, os, re, glob, subprocess
from concurrent.futures import ThreadPoolExecutor
import numpy as np
from scipy.signal import butter, sosfilt
import imageio_ffmpeg
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from rus_lines import B
SR = 44100; FF = imageio_ffmpeg.get_ffmpeg_exe(); SRC, OUT = sys.argv[1:3]
def load(p): return np.frombuffer(subprocess.run([FF, '-v', 'error', '-i', p, '-ac', '1', '-ar', str(SR), '-f', 's16le', '-'], capture_output=True, check=True).stdout, np.int16).astype(np.float64) / 32768
def runs(x, gap=0.13, th=0.012):
    h = 441; n = len(x) // h; e = np.sqrt((x[:n * h].reshape(n, h) ** 2).mean(1)); out = []
    for i in np.where(e > th)[0]:
        if out and (i - out[-1][1]) * h / SR < gap: out[-1][1] = i
        else: out.append([i, i])
    return [(a * h / SR, (b + 1) * h / SR) for a, b in out if (b - a) * h / SR > 0.05]
def size(s): return len(re.sub(r'[^а-яёa-z]', '', s.lower()))
def align(rs, lines, a, b):
    """Кому из строк достались какие куски. Цена: насколько длина не сошлась, минус награда за длинную паузу на границе."""
    N = len(lines); M = len(rs); INF = 1e9; C = np.full((N + 1, M + 1), INF); P = np.zeros((N + 1, M + 1), int); C[0][0] = 0
    ex = [a * len(re.findall(r'[.!?]+', s)) + b * size(s) for s in lines]
    for i in range(1, N + 1):
        for j in range(i, M + 1):
            for k in range(i - 1, j):
                if C[i - 1][k] >= INF: continue
                d = rs[j - 1][1] - rs[k][0]; g = rs[j][0] - rs[j - 1][1] if j < M else 1.0; inner = max([rs[q + 1][0] - rs[q][1] for q in range(k, j - 1)] + [0])
                c = C[i - 1][k] + ((d - ex[i - 1]) / (0.25 * ex[i - 1] + 0.2)) ** 2 + 1.2 * max(0.42 - g, 0) / 0.42 + 0.8 * max(inner - 0.5, 0)
                if c < C[i][j]: C[i][j] = c; P[i][j] = k
    j = M; cut = []
    for i in range(N, 0, -1): k = P[i][j]; cut.append((rs[k][0], rs[j - 1][1])); j = k
    return cut[::-1], C[N][M], ex
def run():
    a, b = 0.25, 0.075; T = {}; R = {}
    ps = sorted(glob.glob(os.path.join(SRC, 'b*.mp3')))
    with ThreadPoolExecutor(6) as w: T = {os.path.basename(p)[1:-4]: x for p, x in zip(ps, w.map(load, ps))}
    for it in range(3):
        X = []; Y = []
        for n, x in T.items():
            L = [q[1] for q in B[int(n[:-1])]]; cut, c, ex = align(runs(x), L, a, b); R[n] = (cut, c, ex)
            for s, (u, v) in zip(L, cut): X.append([len(re.findall(r'[.!?]+', s)), size(s)]); Y.append(v - u)
        q = np.linalg.lstsq(np.array(X, float), np.array(Y), rcond=None)[0]; a, b = float(q[0]), float(q[1])
    print('темп', round(a, 3), round(b, 3)); return T, R
T, R = run(); best = {}; cnt = {}; rows = []
for n, (cut, c, ex) in R.items():
    bi = int(n[:-1])
    for i, ((u, v), e) in enumerate(zip(cut, ex)):
        w = abs((v - u) - e) / e
        if (bi, i) not in best or w < best[(bi, i)][0] - 0.12: best[(bi, i)] = (w, n, u, v, e)
# поправка на слух по огибающей: здесь две строки слились без паузы
for i, u, v in ((5, 14.50, 17.32), (6, 17.48, 20.65), (7, 20.95, 22.75), (8, 23.00, 24.33), (9, 24.62, 27.97)): best[(13, i)] = (0, '13b', u, v, v - u)
pool = ThreadPoolExecutor(8); eqs = butter(2, 80, 'high', fs=SR, output='sos')
for bi, L in enumerate(B):
    for i, (k, s) in enumerate(L):
        w, n, u, v, e = best[(bi, i)]; x = T[n]; y = x[max(int((u - 0.05) * SR), 0):int((v + 0.12) * SR)].copy(); y = sosfilt(eqs, y); m = 400; y[:m] *= np.linspace(0, 1, m); y[-m * 6:] *= np.linspace(1, 0, m * 6)
        act = np.abs(y) > np.abs(y).max() * 0.06; y *= 0.16 / np.sqrt((y[act] ** 2).mean()); y = np.where(np.abs(y) > .7, np.sign(y) * (.7 + .25 * np.tanh((np.abs(y) - .7) / .25)), y)
        q = cnt.get(k, 0); cnt[k] = q + 1; name = 'rus_%s_%d.ogg' % (k, q)
        pool.submit(subprocess.run, [FF, '-v', 'error', '-y', '-f', 's16le', '-ar', str(SR), '-ac', '1', '-i', '-', '-c:a', 'libvorbis', '-q:a', '4', os.path.join(OUT, name)], input=(y * 32767).astype(np.int16).tobytes(), check=True)
        rows.append((w, '%s b%s %.2f-%.2f ждали %.1f вышло %.1f  %s' % (name, n, u, v, e, v - u, s)))
pool.shutdown(); print(len(rows), 'реплик; хуже всего сошлись:'); print('\n'.join(r for _, r in sorted(rows, reverse=True)[:22])); print({n: round(r[1], 1) for n, r in R.items()})
