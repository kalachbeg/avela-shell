#!/usr/bin/env python3
"""Draws Avela's own wallpapers, 3840x2160: the sign as a pane of glass on a dark and on a light ground, ridges, dunes and waves.
draw.py [NAME ...]    all of them, or only the named ones. Needed only to change them; wants numpy, rsvg-convert and magick.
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
    raw = subprocess.run(['magick', 'png:-', '-alpha', 'extract', '-depth', '8', 'gray:-'], input=png, capture_output=True, check=True).stdout
    return np.frombuffer(raw, np.uint8).reshape(H, W).astype(np.float32) / 255
def save(name, img):
    grain = np.random.default_rng(len(name)).normal(0, 1.25 / 255, (H, W, 1)).astype(np.float32)
    raw = (np.clip(img + grain, 0, 1) * 255 + .5).astype(np.uint8).tobytes()
    subprocess.run(['magick', '-size', f'{W}x{H}', '-depth', '8', 'rgb:-', '-strip', '-sampling-factor', '4:4:4', '-quality', '93', f'{HERE}/avela-{name}.jpg'], input=raw, check=True)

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

def glass_dark():
    x, y = AT; img = flat('#11130b'); img = light(img, '#3a4420', glow(x - .04, y - .02, .52)); img = light(img, '#143328', glow(.1, .95, .44), .7); img = light(img, '#4a3a18', glow(.3, .04, .36), .4)
    img = light(img, '#56642c', glow(x, y, .2), .35) * (1 - .3 * step(((X - .5) * 1.5) ** 2 + (Y - .5) ** 2 * 2))[..., None]
    return glass(img, '#e6e49a', '#9fcf4f')
def glass_light():
    x, y = AT; img = flat('#e4dfd0'); img = mix(img, rgb('#f6f3e6'), glow(x - .04, y - .02, .5)); img = mix(img, rgb('#d3dcab'), .55 * glow(.1, .96, .45)); img = mix(img, rgb('#eed3b2'), .5 * glow(.3, .04, .36))
    img = img * (1 - .1 * step(((X - .5) * 1.5) ** 2 + (Y - .5) ** 2 * 2))[..., None]
    return glass(img, '#a3bd4c', '#4f7d2a', thin=(.78, .7), shade=.3, shine=.1)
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

ALL = {'glass-dark': glass_dark, 'glass-light': glass_light, 'ridges': ridges, 'dunes': dunes, 'waves': waves}
if __name__ == '__main__':
    for n in sys.argv[1:] or ALL: save(n, ALL[n]())
