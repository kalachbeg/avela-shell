#!/usr/bin/env python3
"""Lays the pictures of model.py side by side: sheets.py IN writes <name>.png beside itself, small ones with 256 colours.
An animal has 15 of 34 by 24: walk 1-8, sit, eyes closed, sleep, sleep breathing in, what it does while it sits (two), play. toys: 29 of 14 by 14. widow: 4 of 24 by 20. mamba: 8 of 40 by 64.
Six points for each one of the cell, three times what an ordinary screen shows on the dock."""
import glob, os, sys
import numpy as np
from scipy.cluster.vq import kmeans2, vq
from PIL import Image
def few(s):
    """256 colours, chosen for this sheet, clear ones among them"""
    a = np.asarray(s.convert('RGBa'), np.float32).reshape(-1, 4); seen = np.unique(a[a[:, 3] > 0], axis=0); r = np.random.default_rng(1)
    c, _ = kmeans2(seen[r.permutation(len(seen))[:30000]], 255, 12, minit='++', seed=1); c = np.vstack([np.zeros(4), c]).round().clip(0, 255); i = np.where(a[:, 3] > 0, vq(a, c)[0], 0)
    p = Image.fromarray(c.astype(np.uint8)[None], 'RGBa').convert('RGBA'); o = Image.fromarray(i.astype(np.uint8).reshape(s.height, s.width), 'P'); o.putpalette(np.asarray(p).tobytes(), 'RGBA'); return o
HERE = os.path.dirname(os.path.abspath(__file__)); CELL = {'toys': (14, 14), 'widow': (24, 20), 'mamba': (40, 64)}
for d in sorted(glob.glob(sys.argv[1] + '/*/')):
    name = os.path.basename(d[:-1]); w, h = (6 * v for v in CELL.get(name, (34, 24))); f = sorted(glob.glob(d + '*.png')); s = Image.new('RGBA', (w * len(f), h))
    for i, p in enumerate(f): s.paste(Image.open(p).convert('RGBA').convert('RGBa').resize((w, h), Image.LANCZOS).convert('RGBA'), (i * w, 0))
    few(s).save(f'{HERE}/{name}.png', optimize=True); print(name, len(f), os.path.getsize(f'{HERE}/{name}.png') // 1024, 'kB')
