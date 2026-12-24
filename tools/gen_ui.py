# Картинки интерфейса: рамки, кнопки, вышивка. Запуск: python tools/gen_ui.py
import numpy as np, os, math
from PIL import Image, ImageDraw, ImageFilter, ImageChops
O = os.path.join(os.path.dirname(__file__), '..', 'assets', 'ui'); os.makedirs(O, exist_ok=True)
S = 4; rng = np.random.default_rng(4)
def hexc(h, a=255): return tuple(int(h[i:i+2], 16) for i in (0, 2, 4)) + (a,)
GOLD, RED, CREAM, INK = 'e0a850', 'b8372a', 'f2e2c0', '10141f'
def noise(w, h, k):
    a = rng.random((h // k + 2, w // k + 2)); im = Image.fromarray((a * 255).astype('uint8')).resize((w + 2 * k, h + 2 * k), Image.BICUBIC).crop((0, 0, w, h)); return np.asarray(im) / 255.0
def body(w, h, top, bot, r, grain=10):
    W, H = w * S, h * S; g = np.linspace(0, 1, H)[:, None, None]; a = np.array(hexc(top)[:3]) * (1 - g) + np.array(hexc(bot)[:3]) * g; a = np.repeat(a, W, 1)
    n = (noise(W, H, 6 * S) - .5) * grain + (noise(W, H, S) - .5) * grain * .7; a = np.clip(a + n[..., None], 0, 255).astype('uint8')
    m = Image.new('L', (W, H), 0); ImageDraw.Draw(m).rounded_rectangle((0, 0, W - 1, H - 1), r * S, fill=255); im = Image.fromarray(a, 'RGB').convert('RGBA'); im.putalpha(m); return im
def rhomb(d, x, y, r, c, w=0):
    p = [(x, y - r), (x + r, y), (x, y + r), (x - r, y)]
    if w: d.line(p + [p[0], p[1]], fill=c, width=w, joint='curve')
    else: d.polygon(p, fill=c)
def corner(d, x, y, sx, sy, c, c2, k=1.0):
    # угловой узор: ромбы и завитки
    q = lambda a, b: (x + sx * a * S * k, y + sy * b * S * k)
    rhomb(d, *q(11, 11), 5.2 * S * k, c, int(1.6 * S)); rhomb(d, *q(11, 11), 2.4 * S * k, c2)
    for a, b in ((22, 6.5), (6.5, 22)): rhomb(d, *q(a, b), 2.6 * S * k, c)
    for a, b in ((29, 6.5), (6.5, 29)): rhomb(d, *q(a, b), 1.4 * S * k, c2)
def fin(im, name, blur=0):
    im = im.resize((im.width // S, im.height // S), Image.LANCZOS); im.save(os.path.join(O, name + '.png')); return im
def panel(name, w, h, top, bot, r, line, line2, orn=True, alpha=1.0, inset=5):
    im = body(w, h, top, bot, r); 
    if alpha < 1: im.putalpha(im.getchannel('A').point(lambda v: int(v * alpha)))
    d = ImageDraw.Draw(im); W, H = im.size; d.rounded_rectangle((S, S, W - 1 - S, H - 1 - S), r * S, outline=hexc(line), width=2 * S); i = inset * S
    d.rounded_rectangle((i, i, W - 1 - i, H - 1 - i), max(r - inset + 1, 1) * S, outline=hexc(line, 90), width=S)
    if orn:
        for x, y, sx, sy in ((0, 0, 1, 1), (W, 0, -1, 1), (0, H, 1, -1), (W, H, -1, -1)): corner(d, x, y, sx, sy, hexc(line), hexc(line2))
    fin(im, name)
panel('panel', 192, 192, '1b2233', '0f1320', 10, GOLD, RED, alpha=.965)
panel('card', 128, 128, '222a3d', '131828', 9, 'cfc6b2', 'cfc6b2', orn=False, alpha=.98)
panel('slot', 72, 72, '1a2030', '0d111c', 9, '8a7a5a', '8a7a5a', orn=False, alpha=.92, inset=4)
panel('btn', 96, 60, '2a3147', '1a2032', 8, 'a8834a', RED, orn=False, inset=4)
panel('btn_h', 96, 60, '6e2a24', '451a1a', 8, 'ffcf7a', RED, orn=False, inset=4)
panel('btn_p', 96, 60, '3a1616', '521f1c', 8, 'e0a850', RED, orn=False, inset=4)
panel('btn_d', 96, 60, '1c2029', '14171f', 8, '4a4a50', '4a4a50', orn=False, inset=4, alpha=.8)
panel('field', 96, 60, '0c101a', '121726', 8, '6a5c44', RED, orn=False, inset=4)
# вышивка: полоса крестиком, повторяется по ширине
pat = ["....r....r......", "...rrr..rrr.....", "..rr.rrrr.rr....", ".rr...rr...rr..r", "rr..w.rr.w..rr.r", ".rr...rr...rr..r", "..rr.rrrr.rr....", "...rrr..rrr.....", "....r....r......"]
pat = ["................", "...r........r...", "..rrr......rrr..", ".rr.rr....rr.rr.", "rr.w.rr..rr.w.rr", "r.www.rrrr.www.r", "rr.w.rr..rr.w.rr", ".rr.rr....rr.rr.", "..rrr......rrr..", "...r........r...", "................"]
def stitch(p, cols, k, name):
    W, H = len(p[0]) * k, len(p) * k; im = Image.new('RGBA', (W * 2, H * 2), (0, 0, 0, 0)); d = ImageDraw.Draw(im); q = k * 2
    for y, row in enumerate(p):
        for x, ch in enumerate(row):
            if ch in cols:
                c = hexc(cols[ch]); a = (x * q + 1, y * q + 1, x * q + q - 2, y * q + q - 2); d.line((a[0], a[1], a[2], a[3]), fill=c, width=max(q // 3, 2)); d.line((a[0], a[3], a[2], a[1]), fill=c, width=max(q // 3, 2))
    im.resize((W, H), Image.LANCZOS).save(os.path.join(O, name + '.png'))
stitch(pat, {'r': 'd2442f', 'w': 'f2e2c0'}, 5, 'stitch'); stitch(pat, {'r': 'e0a850', 'w': 'fff0c8'}, 4, 'stitch_g')
# виньетка раны и общая
g = np.linspace(-1, 1, 256); X, Y = np.meshgrid(g, g); R = np.sqrt((X * .92) ** 2 + (Y * .92) ** 2)
def vig(name, a, b, c):
    al = np.clip((R - a) / (b - a), 0, 1) ** 1.6; n = noise(256, 256, 22) * .35 + .82; im = np.zeros((256, 256, 4), 'uint8'); im[..., :3] = hexc(c)[:3]; im[..., 3] = np.clip(al * n, 0, 1) * 255; Image.fromarray(im).save(os.path.join(O, name + '.png'))
vig('vig_hurt', .55, 1.2, 'a01410'); vig('vig_dark', .62, 1.5, '04060c'); vig('vig_frost', .6, 1.15, 'a8e4ff')
# мягкая тень-подложка под текст
al = np.clip(1 - np.sqrt((X) ** 2 + (Y) ** 2), 0, 1) ** 1.3; im = np.zeros((256, 256, 4), 'uint8'); im[..., 3] = al * 215; Image.fromarray(im).save(os.path.join(O, 'shade.png'))
im = np.zeros((8, 256, 4), 'uint8'); im[..., 3] = (np.linspace(1, 0, 256) ** 1.5 * 235)[None]; im[..., :3] = (8, 11, 20); Image.fromarray(im).save(os.path.join(O, 'side.png'))
print(os.listdir(O))
