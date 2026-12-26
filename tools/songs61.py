"""Песни вожаков из Suno превращает в музыку игры: срезает вступление, находит бесшовный повтор, поднимает бас и громкость.
Запуск из папки игры: python tools/songs61.py <папка с mp3 вида «01 Yasher.mp3»> [assets/audio]
Метки исходника (имя автора, ссылки) в игру не попадают: берётся только звук."""
import sys, os, glob, re, subprocess
import numpy as np
from concurrent.futures import ProcessPoolExecutor
from scipy.signal import butter, sosfilt, sosfiltfilt, stft
import imageio_ffmpeg
FF = imageio_ffmpeg.get_ffmpeg_exe(); SR = 44100; HOP = 512
LUFS = -7.6           # цель громкости: чуть тише взрывов, но громче тем земли
def load(p): return np.frombuffer(subprocess.run([FF, '-v', 'error', '-i', p, '-ac', '2', '-ar', str(SR), '-f', 'f32le', '-'], capture_output=True, check=True).stdout, np.float32).reshape(-1, 2).astype(np.float64)
def lufs(x):
    k = sosfilt(butter(2, 38, 'hp', fs=SR, output='sos'), x, axis=0); k = k + .58 * sosfilt(butter(1, 1500, 'hp', fs=SR, output='sos'), k, axis=0)
    n = int(.4 * SR); h = n // 4; c = np.cumsum(np.r_[0, (k ** 2).sum(1)]); i = np.arange(0, len(k) - n, h); l = -.691 + 10 * np.log10(np.maximum((c[i + n] - c[i]) / n, 1e-12)); g = l[l > -70]
    for _ in range(2): g = g[g > -.691 + 10 * np.log10(np.mean(10 ** ((g + .691) / 10))) - 10]
    return -.691 + 10 * np.log10(np.mean(10 ** ((g + .691) / 10)))
def box(v, n): c = np.cumsum(np.r_[0, v]); return (c[n:] - c[:-n]) / n # скользящее среднее, короче входа на n-1
def feats(m):
    _, _, Z = stft(m, SR, nperseg=2048, noverlap=2048 - HOP); A = np.abs(Z); f = np.linspace(0, SR / 2, A.shape[0]); ed = np.geomspace(35, 14000, 41); B = np.array([A[(f >= a) & (f < max(b, a + 22))].mean(0) for a, b in zip(ed[:-1], ed[1:])]); L = np.log(B + 1e-4); on = np.maximum(np.diff(L, axis=1, prepend=L[:, :1]), 0)
    return L, on.mean(0) + 1.5 * on[:6].mean(0)
def tempo(on):
    o = on - on.mean(); n = len(o); F = np.fft.rfft(o, 2 * n); ac = np.fft.irfft(np.abs(F) ** 2)[:n]; best = (0, 0)
    for b in np.arange(120, 180, .05):
        p = 60 / b * SR / HOP; s = sum(np.interp(p * k, np.arange(n), ac) / k ** .3 for k in (1, 2, 4, 8, 16, 32)); best = max(best, (s, b))
    return best[1]
FH = 128 # шаг тонкой сетки: 3 мс
def hits(m):
    lo = sosfiltfilt(butter(3, 140, 'lp', fs=SR, output='sos'), m); hi = sosfiltfilt(butter(3, 3500, 'hp', fs=SR, output='sos'), m); o = 0
    for v in (lo, hi): q = np.log(np.sqrt((v[:len(v) // FH * FH].reshape(-1, FH) ** 2).mean(1)) + 2e-3); q = np.convolve(q, np.ones(3) / 3, 'same'); d = np.maximum(np.r_[0, 0, 0, q[3:] - q[:-3]], 0); o = o + d / (d.std() + 1e-9)
    return o
def profile(o, i, bar, n): # усреднённый рисунок такта: n тактов от места i (отрицательное n: до него)
    k = int(round(bar * SR / FH)); G = [o[int(round(i / FH + j * bar * SR / FH)):][:k] for j in (range(n) if n > 0 else range(n, 0))]; G = np.mean([g for g in G if len(g) == k], 0); return (G - G.mean()) / (G.std() + 1e-9)
def slip(o, A, Z, bar): # на сколько мс сбивается удар на стыке: рисунок четырёх тактов до него против четырёх после
    a = profile(o, A, bar, 4); z = profile(o, Z, bar, -4); L = int(.07 * SR / FH); c = [float(np.mean(a * np.roll(z, -d))) for d in range(-L, L + 1)]; i = int(np.argmax(c)); return (i - L) * FH / SR, c[i]
def cut(x):
    m = x.mean(1); L, on = feats(m); fps = SR / HOP; bpm = tempo(on); bar = 240 / bpm * fps; e = np.pad(m, (0, HOP))[:len(m) // HOP * HOP].reshape(-1, HOP); e = (e ** 2).mean(1)[:L.shape[1]]; w = int(bar * 2); db = 10 * np.log10(box(e, w) + 1e-9) # громкость двух тактов ВПЕРЁД
    ref = np.percentile(db, 60); st = next(i for i in range(len(db)) if db[i] > ref - 1.6 and db[i:i + int(4 * bar)].min() > ref - 4.5) # первый настоящий удар
    c = range(max(0, st - int(bar * .3)), st + int(bar * 1.2)); s = max(c, key=lambda i: on[i] * (1 + .6 * (db[i] > ref - 2.5)))
    Ln = L - L.mean(1, keepdims=True); a, b = int(1.5 * fps), int(5 * fps); s = max(s, a); T = Ln[:, s - a:s + b]; T = T / np.linalg.norm(T); C = []; tail = len(on) - 1
    while db[min(tail, len(db) - 1)] < ref - 7 or e[max(0, tail - 40):tail].mean() < 10 ** ((ref - 12) / 10): tail -= 10
    for k in range(24, 200): # целое число тактов
        for d in range(-6, 7):
            q = int(round(s + k * bar)) + d
            if q + b >= min(tail + int(2 * fps), L.shape[1]) or (q - s) / fps < 62: continue
            U = Ln[:, q - a:q + b]; c2 = float((T * U).sum() / np.linalg.norm(U)); sc = c2 + .0011 * (q - s) / fps + (.03 if k % 4 == 0 else 0) + (.02 if k % 8 == 0 else 0)
            C.append((sc, q, k, c2))
    if not C: raise SystemExit('повтор не нашёлся')
    o = hits(m); B = 240 / bpm; seen = {}
    for z in sorted(C, reverse=True)[:260]: seen.setdefault(z[2], z) # по одному лучшему на каждое число тактов
    best = max(list(seen.values())[:30], key=lambda z: z[0] + .45 * slip(o, s * HOP, z[1] * HOP, B)[1])
    q = best[1]; A = s * HOP; Z = q * HOP; d, c3 = slip(o, A, Z, B); Z += int(d * SR); left, c3 = slip(o, A, Z, B); A -= int(.012 * SR); Z -= int(.012 * SR) # чуть раньше удара, чтобы не срезать атаку
    f = int(.018 * SR); y = x[A:Z].copy(); r = np.linspace(0, 1, f)[:, None]; y[-f:] = y[-f:] * np.cos(r * np.pi / 2) + x[A - f:A] * np.sin(r * np.pi / 2)
    return y, bpm, A / SR, Z / SR, best[2], best[3], (d * 1000, left * 1000, c3)
def ring(f, y, pad=SR): z = f(np.concatenate([y[-pad:], y, y[:pad]])); return z[pad:-pad] # обработка по кругу: на стыке нет щелчка
def master(y):
    def eq(z): z = sosfilt(butter(2, 30, 'hp', fs=SR, output='sos'), z, axis=0); b = sosfiltfilt(butter(1, 95, 'lp', fs=SR, output='sos'), z, axis=0); h = z - sosfiltfilt(butter(1, 5000, 'lp', fs=SR, output='sos'), z, axis=0); return z + .42 * b + .22 * h
    y = ring(eq, y); H = 3 * SR // 2; p = box(np.r_[y[-H:], y, y[:H]].mean(1) ** 2, 2 * H + 1)[:len(y)]; p = np.pad(p, (0, len(y) - len(p)), 'edge'); g = np.sqrt(np.median(p) / np.maximum(p, 1e-9)); y = y * np.clip(g, .84, 1.55)[:, None] # провалы подтянуть, пики придержать
    gain = 10 ** ((LUFS - lufs(y)) / 20)
    for _ in range(7): z = clip(y * gain); gain *= 10 ** ((LUFS - lufs(z)) / 20 * .8)
    return clip(y * gain)
def clip(z): t = .62; a = np.abs(z); o = np.where(a > t, t + (.965 - t) * np.tanh((a - t) / (.965 - t)), a); return np.sign(z) * o
def one(a):
    p, out = a; n = re.sub(r'^\d+\s*', '', os.path.basename(p))[:-4].lower(); x = load(p); y, bpm, s, e, k, c, cc = cut(x); y = master(y); o = os.path.join(out, 'mus_ph_%s.ogg' % n)
    subprocess.run([FF, '-v', 'error', '-y', '-f', 'f32le', '-ar', str(SR), '-ac', '2', '-i', '-', '-map_metadata', '-1', '-fflags', '+bitexact', '-flags:a', '+bitexact', '-c:a', 'libvorbis', '-q:a', '4.5', o], input=y.astype(np.float32).tobytes(), check=True)
    return '%-9s темп %.1f  взято %.1f–%.1f с, %d тактов = %.1f с  сходство %.2f  сдвиг удара был %.0f мс, стал %.0f (рисунок %.2f)  громкость %.1f  %.1f МБ' % (n, bpm, s, e, k, len(y) / SR, c, *cc, lufs(y), os.path.getsize(o) / 1e6)
if __name__ == '__main__':
    out = sys.argv[2] if len(sys.argv) > 2 else 'assets/audio'; L = sorted(glob.glob(os.path.join(sys.argv[1], '*.mp3')))
    with ProcessPoolExecutor(6) as ex:
        for r in ex.map(one, [(p, out) for p in L]): print(r, flush=True)
