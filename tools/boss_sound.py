"""Голос вожака: отзвук поля, ровная плотность и громкость. Песня боя под речь не затихает (6.2), поэтому реплика сама должна быть громче неё."""
import re, subprocess
import numpy as np, imageio_ffmpeg
FF = imageio_ffmpeg.get_ffmpeg_exe(); SR = 44100; LUFS = -13.0
FIELD = 'aecho=0.95:0.9:70|130:0.12|0.06'
def write(y, path, pre=FIELD):
    raw = ['-f', 's16le', '-ar', str(SR), '-ac', '1', '-i', '-']
    x = subprocess.run([FF, '-v', 'error', *raw, '-af', pre + ',acompressor=threshold=0.12:ratio=3:attack=6:release=140:makeup=1', '-f', 's16le', '-ar', str(SR), '-ac', '1', '-'], input=(np.clip(y, -1, 1) * 32767).astype(np.int16).tobytes(), capture_output=True, check=True).stdout
    g = 0.0
    for _ in range(2): # второй проход добирает то, что съел предел
        o = subprocess.run([FF, '-hide_banner', '-nostats', *raw, '-af', 'volume=%.2fdB,alimiter=limit=0.9:level=disabled:attack=3:release=60,ebur128' % g, '-f', 'null', '-'], input=x, capture_output=True).stderr.decode('utf-8', 'ignore')
        g += min(LUFS - float(re.findall(r'I:\s*(-?[\d.]+) LUFS', o)[-1]), 16.0)
    subprocess.run([FF, '-v', 'error', '-y', *raw, '-af', 'volume=%.2fdB,alimiter=limit=0.9:level=disabled:attack=3:release=60' % g, '-c:a', 'libvorbis', '-q:a', '4', path], input=x, check=True)
