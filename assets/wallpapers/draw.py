#!/usr/bin/env python3
"""Draws Avela's own wallpapers, 3840x2160: the sign as a pane of glass on a dark and on a light ground, ridges, dunes and waves,
and the sign in stripes under stars, on folds of blue, in letters, in a few strokes and plain with a line of text.
draw.py [NAME ...]    all of them, or only the named ones. Needed only to change them; wants numpy, rsvg-convert and magick, and JetBrains Mono for the letters.
Everything is worked out in fractions and gets a fine grain before it becomes 8 bits: that is why no soft light shows steps."""
import os, re, subprocess, sys
import numpy as np
HERE = os.path.dirname(os.path.realpath(__file__)); W, H = 3840, 2160
X, Y = np.meshgrid(np.linspace(0, 1, W, dtype=np.float32), np.linspace(0, 1, H, dtype=np.float32))
AT = .73, .5      # where the sign stands
SIGN = re.search(r' d="([^"]+)"', open(HERE + '/../logo.svg').read())[1]

def rgb(c): return np.array([int(c[i:i + 2], 16) / 255 for i in (1, 3, 5)], dtype=np.float32)
def mix(a, b, t): return a + (b - a) * (t[..., None] if np.ndim(t) == 2 and max(np.ndim(a), np.ndim(b)) in (1, 3) else t)      # colours have three parts
def step(t): t = np.clip(t, 0, 1); return t * t * (3 - 2 * t)
def flat(c): return np.broadcast_to(rgb(c), (H, W, 3)).copy()
def glow(x, y, r, tall=1): return np.exp(-(((X - x) * 16 / 9) ** 2 + ((Y - y) / tall) ** 2) / (r * r))
def light(img, c, g, much=1): return img + rgb(c) * (g * much)[..., None]
def falls(top, low, a=0, b=1): return mix(rgb(top), rgb(low), step((Y - a) / (b - a)))
def line(seed, parts, rough=.5):
    """a soft line from left to right between -1 and 1: some waves on top of each other, each finer and weaker than the one before"""
    r = np.random.default_rng(seed); x = np.linspace(0, 1, W, dtype=np.float32); out = np.zeros(W, np.float32); much = 1; all_ = 0
    for n in range(parts):
        k = 2 ** n * 2 + 1; v = r.uniform(-1, 1, k + 1).astype(np.float32); t = x * k; i = np.minimum(t.astype(int), k - 1); f = step(t - i)
        out += much * (v[i] + (v[i + 1] - v[i]) * f); all_ += much; much *= rough
    return out / all_
def calm(l, n): return np.convolve(np.pad(l, n, mode='edge'), np.ones(2 * n + 1, np.float32) / (2 * n + 1), 'valid')      # the same line without its small turns
def under(edge, soft=1): return np.clip((Y * H - edge[None, :] * H) / soft + .5, 0, 1)      # 1 below a line, with a smooth rim
def shape(body):
    """what an SVG covers, as fractions"""
    svg = f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}">{body}</svg>'
    png = subprocess.run(['rsvg-convert'], input=svg.encode(), capture_output=True, check=True).stdout
    raw = subprocess.run(['env', 'LC_ALL=C.UTF-8', 'magick', 'png:-', '-alpha', 'extract', '-depth', '8', 'gray:-'], input=png, capture_output=True, check=True).stdout
    return np.frombuffer(raw, np.uint8).reshape(H, W).astype(np.float32) / 255
def save(name, img):
    grain = np.random.default_rng(len(name)).normal(0, 1.25 / 255, (H, W, 1)).astype(np.float32)
    raw = (np.clip(img + grain, 0, 1) * 255 + .5).astype(np.uint8).tobytes()
    subprocess.run(['env', 'LC_ALL=C.UTF-8', 'magick', '-size', f'{W}x{H}', '-depth', '8', 'rgb:-', '-strip', '-sampling-factor', '4:4:4', '-quality', '93', f'{HERE}/avela-{name}.jpg'], input=raw, check=True)

def glass(img, one, two, tall=.3, thin=(.36, .2), shade=.42, shine=.1):
    """the sign as a pane, to the right of the middle where no window and no clock lies: a shadow under it, the ground lighter through it, a bright rim from the upper left"""
    k = tall * H / 190; at = f'translate({W * AT[0] - 120 * k:.1f} {H * AT[1] - 116 * k:.1f}) scale({k:.3f})'
    full = shape(f'<path transform="{at}" d="{SIGN}"/>'); rim = shape(f'<path transform="{at}" d="{SIGN}" fill="none" stroke="#000" stroke-width="{5 / k:.2f}"/>') * full
    dark = shape(f'<filter id="s" x="-1" y="-1" width="3" height="3"><feGaussianBlur stdDeviation="{.05 * H / k:.1f}"/></filter><path transform="translate(0 {.03 * H:.0f}) {at}" d="{SIGN}" filter="url(#s)"/>')
    way = np.clip(((X - AT[0]) * 16 / 9 + (Y - AT[1])) / tall / 1.3 + .5, 0, 1)      # 0 at the upper left of the sign, 1 at the lower right
    pane = mix(rgb(one), rgb(two), way)
    img = img * (1 - shade * dark * (1 - full))[..., None]
    img = mix(img, pane, full * mix(thin[0], thin[1], way)) + (full * shine * glow(AT[0] - tall * .1, AT[1] - tall * .35, tall * .55))[..., None]
    return mix(img, mix(np.float32(1), pane, way * .75), rim * (1 - .5 * way))

MONO = 'JetBrains Mono,DejaVu Sans Mono,Liberation Mono,monospace'
def sign(tall, at=(.5, .5)):
    """the turn that puts the sign somewhere, that tall and with its weight in the middle, and how many pixels one of its units is"""
    k = tall * H / 200; return f'translate({W * at[0] - 121 * k:.1f} {H * at[1] - 126 * k:.1f}) scale({k:.3f})', k
def soft(body, r): return shape(f'<filter id="s" x="-1" y="-1" width="3" height="3"><feGaussianBlur stdDeviation="{r:.2f}"/></filter><g filter="url(#s)">{body}</g>')
def typed(rows, size, at=(.5, .5), wide=.6, high=1.18, weight=500):
    """lines of letters, each letter set in its own cell, so that no font can move them: what they cover"""
    w, h = size * wide, size * high; x0 = W * at[0] - w * (max(map(len, rows)) - 1) / 2; y0 = H * at[1] - h * (len(rows) - 1) / 2 + size * .36
    esc = lambda c: {'&': '&amp;', '<': '&lt;', '>': '&gt;'}.get(c, c)
    body = ''.join(f'<text x="{x0 + i * w:.1f}" y="{y0 + j * h:.1f}">{esc(c)}</text>' for j, row in enumerate(rows) for i, c in enumerate(row) if c != ' ')
    return shape(f'<g font-family="{MONO}" font-size="{size:.1f}" font-weight="{weight}" text-anchor="middle">{body}</g>')
def cells(tall, rows, at=(.5, .5), wide=.6, high=1.18):
    """how much of each cell of such a grid the sign covers"""
    size = tall * H / rows / high; w, h = size * wide, size * high; cols = int(tall * H / w) + 2; n = 8
    svg = f'<path transform="translate({(cols * w - 194 * tall * H / 200) / 2 / w * n:.2f} 0) scale({n / w:.4f} {n / h:.4f}) scale({tall * H / 200:.4f}) translate(-23 -24)" d="{SIGN}"/>'
    full = shape(svg)[:rows * n, :cols * n].reshape(rows, n, cols, n); return full.mean((1, 3)), full, size
def stars(img, seed, n, tone='#dfe8ff'):
    """small lights of every strength, most of them faint; a few have a soft ring"""
    r = np.random.default_rng(seed); c = rgb(tone)
    for x, y, b, s, t in zip(r.uniform(0, W, n), r.uniform(0, H, n), r.power(.35, n) , r.uniform(.9, 2.1, n), r.uniform(-.12, .12, (n, 3))):
        b = .1 + .9 * b ** 3; s *= .7 + b; k = int(s * 5) + 2; i, j = int(x), int(y); a, e, f, g = max(i - k, 0), min(i + k + 1, W), max(j - k, 0), min(j + k + 1, H)
        d = (np.arange(a, e)[None, :] - x) ** 2 + (np.arange(f, g)[:, None] - y) ** 2
        img[f:g, a:e] += ((np.exp(-d / (s * s * .5)) + .1 * b * np.exp(-d / (s * s * 5))) * b)[..., None] * (c + t)
    return img

LINES = r"""
          /\
         |  \
       , |   \
      /| |    \
     / | |     \
    /  |  \     \
   /    |  \     \
  /    /  . \     \
 /   ,'   |  '.    \
/__.-   --+--  '-.__\
          |""".split('\n')[1:]      # the sign in few strokes; a letter is as wide as its slopes need
def stripes():
    img = mix(mix(rgb('#0b0a1f'), rgb('#0a1230'), step(X * 2)), rgb('#06202c'), step(X * 1.6 - .55)); img = light(img, '#2a1a5c', glow(.12, .2, .5), .55); img = light(img, '#0d3a4a', glow(.9, .8, .5), .5)
    img = light(img, '#1b2c6e', glow(.5, .47, .3), .3) * (1 - .45 * step(((X - .5) * 1.5) ** 2 + (Y - .5) ** 2 * 2))[..., None]
    img = stars(img, 7, 2600); at, k = sign(.44, (.5, .48)); full = shape(f'<path transform="{at}" d="{SIGN}"/>'); haze = soft(f'<path transform="{at}" d="{SIGN}"/>', .028 * H)
    way = np.clip(((X - .5) * 16 / 9 * .55 + (Y - .48)) / .44 + .5, 0, 1); tone = mix(mix(rgb('#3fe8c8'), rgb('#3f8cf0'), step(way * 2)), rgb('#7a3fe0'), step(way * 2 - 1))
    across = (X * W * .5 + Y * H * .866) / 30; thick = .66 - .4 * way ** 1.5      # the stripes climb to the right and get thinner down there
    band = np.clip((thick / 2 - np.abs(across - np.floor(across) - .5)) * 30 * .866 + .5, 0, 1)
    img = img * (1 - .55 * full)[..., None] + tone * (haze * .16)[..., None]
    return mix(img, tone, full * band)
def folds():
    img = mix(mix(rgb('#d5dffc'), rgb('#f1f4ff'), glow(.5, .3, .5)), rgb('#c0cefa'), step(Y * 1.4 - .5)); r = np.random.default_rng(12); x = np.linspace(0, 1, W, dtype=np.float32)
    sheets = [(1, -.42, 1.02, '#dde5fd', '#c3d0fa', .14), (-1, -.9, .92, '#d0dbfc', '#aebff7', .18), (1, .24, .86, '#a3b8f8', '#7391f0', .3), (-1, .28, .7, '#829cf5', '#4f6ee6', .34),
              (1, .5, .7, '#5f7eee', '#2f4bcc', .38), (-1, .52, .5, '#4260e0', '#20339f', .4), (1, .74, .5, '#2c45c2', '#151f74', .4), (-1, .8, .3, '#1d2e94', '#0d144e', .4)]
    for side, y, reach, c, deep, shade in sheets:      # each sheet hangs in a corner: its rim starts at the side, that high, and reaches the lower edge that far in
        t = x if side < 0 else 1 - x; p = r.uniform(0, 6.3, 2); lean = (1.06 - y) / reach
        top = y + lean * t ** 1.25 * reach ** -.25 + .028 * np.sin(t * 5.2 + p[0]) + .014 * np.sin(t * 10.1 + p[1]); d = (Y - top[None, :]) / np.hypot(1, lean * 9 / 16)      # how deep inside the sheet
        img = mix(img, rgb(deep), shade * np.exp(np.minimum(d, 0) / .06) * (d < 0)); tone = mix(mix(rgb(c), rgb('#b4c5ff'), .4), rgb(c), step(d / .05)); tone = mix(tone, rgb(deep), step(d / .5) * .9)
        img = mix(img, tone, np.clip(d * H / 1.5 + .5, 0, 1))
    at, k = sign(.36, (.5, .44)); full = shape(f'<path transform="{at}" d="{SIGN}"/>'); dark = soft(f'<path transform="translate(0 {.02 * H / k:.1f}) {at}" d="{SIGN}"/>', .022 * H / k)
    img = mix(img, rgb('#3346a8'), .5 * dark * (1 - full)); way = np.clip(((X - .5) * 16 / 9 + (Y - .44)) / .36 / 1.3 + .5, 0, 1)
    return mix(img, mix(rgb('#4a6af0'), rgb('#2639bd'), way), full)
def letters():
    img = flat('#1d1c1f'); img = light(img, '#2c2a2e', glow(.5, .47, .42), .5) * (1 - .2 * step(((X - .5) * 1.5) ** 2 + (Y - .5) ** 2 * 2))[..., None]
    c, full, size = cells(.52, 30); rows = []; p = np.pad(c, 1); gy, gx = np.gradient(p)[0][1:-1, 1:-1] * .5, np.gradient(p)[1][1:-1, 1:-1]; inside = np.pad(c, 2) > .93
    deep = sum(np.roll(np.roll(inside, i, 0), j, 1) for i in (-1, 0, 1) for j in (-2, -1, 0, 1, 2))[2:-2, 2:-2] == 15      # nothing but sign all around
    for j in range(c.shape[0]):      # a letter for each cell: by how much of it the sign fills, and at the rim by the way the rim runs
        row = ''
        for i in range(c.shape[1]):
            v, x, y = c[j, i], gx[j, i], gy[j, i]; up = full[j, :4, i].mean() > full[j, 4:, i].mean(); slant = abs(x) > .1 and abs(y) > .1
            row += ' ' if v < .07 else ('s' if deep[j, i] else 'o') if v > .93 else '+' if v > .66 else ('/' if x * y > 0 else '\\') if slant and v > .25 else (':' if abs(x) > abs(y) else '-') if v > .3 else '`' if up else '.'
        rows.append(row)
    ink = typed(rows, size, (.5, .475), weight=700); way = np.clip((Y - .215) / .52 + (X - .5) * .25, 0, 1)
    tone = mix(mix(rgb('#ff8a3c'), rgb('#ff5f5a'), step(way * 2)), rgb('#f0408c'), step(way * 2 - 1))
    return mix(img, tone, ink)
def outline():
    img = flat('#0c0d10'); img = light(img, '#14171d', glow(.5, .48, .4), .6)
    return mix(img, rgb('#7fd6ea'), typed(LINES, 34, (.5, .49), wide=.7, weight=400))
def plain():
    img = flat('#0f0a0b'); img = light(img, '#1c1012', glow(.5, .45, .45), .6) * (1 - .25 * step(((X - .5) * 1.5) ** 2 + (Y - .5) ** 2 * 2))[..., None]
    at, k = sign(.3, (.5, .43)); img = mix(img, rgb('#ff4a3d'), shape(f'<path transform="{at}" d="{SIGN}"/>'))
    return mix(img, rgb('#efe6e2'), typed(['no manual needed.'], 62, (.5, .68), wide=.62) * .92)

def glass_dark():
    x, y = AT; img = flat('#0c0f15'); img = light(img, '#263650', glow(x - .04, y - .02, .52)); img = light(img, '#1b2748', glow(.1, .95, .44), .7); img = light(img, '#3a3140', glow(.3, .04, .36), .4)
    img = light(img, '#3d5478', glow(x, y, .2), .35) * (1 - .3 * step(((X - .5) * 1.5) ** 2 + (Y - .5) ** 2 * 2))[..., None]
    return glass(img, '#dce6f6', '#7fa2d8')
def glass_light():
    x, y = AT; img = flat('#dcdfe6'); img = mix(img, rgb('#f3f5f9'), glow(x - .04, y - .02, .5)); img = mix(img, rgb('#bccbe4'), .55 * glow(.1, .96, .45)); img = mix(img, rgb('#e9d9d2'), .5 * glow(.3, .04, .36))
    img = img * (1 - .1 * step(((X - .5) * 1.5) ** 2 + (Y - .5) ** 2 * 2))[..., None]
    return glass(img, '#7f9fd0', '#34558c', thin=(.78, .7), shade=.3, shine=.1)
def ridges():
    img = mix(mix(rgb('#16233c'), rgb('#3f5a80'), step(Y / .42)), rgb('#e3b999'), step((Y - .2) / .42)); img = light(img, '#ffd9a8', glow(.66, .6, .2), .5); img = light(img, '#ffe9c8', glow(.66, .6, .05), .5)
    far, near, mist = rgb('#8ea1bb'), rgb('#0d1522'), rgb('#c9b6ae'); n = 8
    for k in range(n):
        t = k / (n - 1); l = line(11 + k, 5 + (k > 2), .5 if k < 5 else .44); top = .52 + .43 * t ** 1.25 - (.045 + .1 * t) * (1 - np.abs(l)) ** 1.5      # peaks: sharp where the line turns
        c = mix(far, near, t ** .8); c = mix(mix(c, rgb('#e8b89a'), .35 * (1 - t) ** 2), mist if k < n - 1 else near, .55 * step((Y - calm(top, 220)[None, :]) / (.1 + .12 * t)) * (1 - t * .6))
        img = mix(img, c, under(top))
    return img
def dunes():
    img = falls('#eec4a0', '#f8e6cd', 0, .5); img = light(img, '#fff0d4', glow(.24, .34, .17), .3); img = light(img, '#fff6e2', glow(.24, .34, .05), .45); n = 6
    for k in range(n):
        t = k / (n - 1); l = line(40 + k * 3, 2, .35); top = .44 + .47 * t ** 1.15 - (.05 + .07 * t) * l; deep = Y - top[None, :]
        lean = calm(np.gradient(top) * W, 120)[np.clip(X * W + deep * H * 1.6, 0, W - 1).astype(int)]      # which way the crest falls; further down the faces run to the right
        c = mix(rgb('#ecc09a'), rgb('#8f4a31'), t ** .9); low = step(deep / (.1 + .22 * t))
        c = mix(mix(c, rgb('#fbe3c0'), step(-lean * 2.2) * .42 * (1 - low)), c * .74, step(lean * 2.2) * .5 * (1 - low) + .45 * low * (1 - t * .5))
        img = mix(img, c, under(top, 1.5))
    return img
def waves():
    img = flat('#151226'); img = light(img, '#3d2f78', glow(.24, .2, .5), .8); img = light(img, '#6a2f5c', glow(.86, .86, .46), .7); img = light(img, '#1e3a66', glow(.82, .1, .36), .6)
    tones = [rgb(c) for c in ('#b5a3d6', '#d99aa5', '#93b1d6', '#c9a3d0', '#e0b0a8')]
    for k in range(5):
        top = .3 + .1 * k + .13 * line(70 + k, 2, .4) + .05 * np.sin(np.linspace(0, 6.3, W) * (1 + k * .35) + k); wide = .2 + .08 * line(90 + k, 2, .4); d = (Y - top[None, :]) / wide[None, :]
        c = mix(tones[k], tones[(k + 2) % 5], step(X * 1.2 - .1 + .2 * k - .2)); thin = np.where(d < 0, 0, (1 - step(d)) ** 1.6) * under(top, 1.5)      # each sheet is thick at its upper rim and thins out below
        img = mix(img, c, thin * (.2 + .05 * k)); img = mix(img, mix(np.float32(1), c, .35), np.exp(-(d * wide[None, :] * H / 2.2) ** 2) * (.25 + .3 * step(.5 + .5 * line(120 + k, 3)))[None, :])
    return img * (1 - .25 * step(((X - .5) * 1.4) ** 2 + (Y - .5) ** 2 * 2))[..., None]

ALL = {'glass-dark': glass_dark, 'glass-light': glass_light, 'ridges': ridges, 'dunes': dunes, 'waves': waves, 'stripes': stripes, 'folds': folds, 'letters': letters, 'outline': outline, 'plain': plain}
if __name__ == '__main__':
    for n in sys.argv[1:] or ALL: save(n, ALL[n]())
