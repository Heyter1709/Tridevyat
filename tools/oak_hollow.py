"""Голос дуба звучит из дупла: близкие отражения от стенок, гул древесины и короткий хвост. Запуск: python tools/oak_hollow.py <папка записей> assets/voice"""
import sys, os, glob, subprocess, numpy as np, imageio_ffmpeg
from scipy.signal import butter, sosfilt, fftconvolve
SR = 44100; FF = imageio_ffmpeg.get_ffmpeg_exe(); src, out = sys.argv[1:3]; r = np.random.default_rng(3)
def wall():
    n = int(SR * .42); h = np.zeros(n); h[0] = 1.0
    for ms, a in ((5.3, .46), (8.9, -.32), (13.7, .34), (19.1, .26), (27.4, -.2), (38.2, .17), (52.0, .11)): h[int(SR * ms / 1000)] += a
    t = np.arange(n) / SR; tail = r.normal(size=n) * np.exp(-t / .075) * (t > .012); tail = sosfilt(butter(2, [140, 1900], 'band', fs=SR, output='sos'), tail); return h + tail / np.sqrt((tail ** 2).sum()) * .42
H = wall(); body = butter(2, [120, 340], 'band', fs=SR, output='sos'); lid = butter(1, 6200, 'low', fs=SR, output='sos')
for f in sorted(glob.glob(os.path.join(src, 'rus_oak_*.ogg'))):
    x = np.frombuffer(subprocess.run([FF, '-v', 'error', '-i', f, '-f', 's16le', '-ar', str(SR), '-ac', '1', '-'], capture_output=True, check=True).stdout, np.int16) / 32768.0
    y = fftconvolve(np.concatenate([x, np.zeros(int(SR * .3))]), H)[:len(x) + int(SR * .3)]; y = sosfilt(lid, y) + .55 * sosfilt(body, y); y[-4000:] *= np.linspace(1, 0, 4000)
    act = np.abs(y) > np.abs(y).max() * .06; y *= .17 / np.sqrt((y[act] ** 2).mean()); y = np.where(np.abs(y) > .7, np.sign(y) * (.7 + .25 * np.tanh((np.abs(y) - .7) / .25)), y)
    subprocess.run([FF, '-v', 'error', '-y', '-f', 's16le', '-ar', str(SR), '-ac', '1', '-i', '-', '-c:a', 'libvorbis', '-q:a', '4', os.path.join(out, os.path.basename(f))], input=(y * 32767).astype(np.int16).tobytes(), check=True)
    print(os.path.basename(f), '%.2f с' % (len(y) / SR), 'пик %.2f' % np.abs(y).max())
