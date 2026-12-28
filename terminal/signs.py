#!/usr/bin/env python3
"""Draws the signs of the systems as figures for the terminal, from the same pictures as the start button. For whoever adds one:  python3 terminal/signs.py

A capital letter is a point of such a sign: six shades from light at the top to deep at the bottom, each in four strengths,
so that edges are soft (A to D: the lightest shade, a quarter to full; E to H the next one). figures.py gives them their colours."""
import os, subprocess
import numpy as np
HERE = os.path.dirname(os.path.realpath(__file__)); MARKS = HERE + '/../color/templates/marks'
# file: name, its own colour, what /etc/os-release calls the system
ALL = {'avela': ('Avela', '#93b1d6', ''), 'archlinux': ('Arch Linux', '#1793d1', 'arch'), 'manjaro': ('Manjaro', '#35bfa4', 'manjaro manjaro-arm'), 'endeavouros': ('EndeavourOS', '#7f3fbf', 'endeavouros'), 'cachyos': ('CachyOS', '#00aa88', 'cachyos'),
 'garudalinux': ('Garuda', '#8839ef', 'garuda'), 'artixlinux': ('Artix', '#10a0cc', 'artix'), 'debian': ('Debian', '#d70a53', 'debian'), 'ubuntu': ('Ubuntu', '#e95420', 'ubuntu'), 'linuxmint': ('Linux Mint', '#86be43', 'linuxmint'), 'popos': ('Pop!_OS', '#48b9c7', 'pop'),
 'zorin': ('Zorin OS', '#15a6f0', 'zorin'), 'elementary': ('elementary OS', '#64baff', 'elementary'), 'kdeneon': ('KDE neon', '#20a6a4', 'neon'), 'kalilinux': ('Kali Linux', '#557c94', 'kali'), 'mxlinux': ('MX Linux', '#a0b4c8', 'mx'), 'deepin': ('deepin', '#007cff', 'deepin'),
 'fedora': ('Fedora', '#51a2da', 'fedora nobara'), 'redhat': ('Red Hat', '#ee0000', 'rhel'), 'almalinux': ('AlmaLinux', '#ffb900', 'almalinux'), 'rockylinux': ('Rocky Linux', '#10b981', 'rocky'), 'opensuse': ('openSUSE', '#73ba25', 'opensuse opensuse-tumbleweed opensuse-leap opensuse-slowroll suse sles'),
 'nixos': ('NixOS', '#5277c3', 'nixos'), 'gentoo': ('Gentoo', '#8a80c0', 'gentoo'), 'voidlinux': ('Void Linux', '#478061', 'void'), 'alpinelinux': ('Alpine Linux', '#0d9bd1', 'alpine'), 'solus': ('Solus', '#5294e2', 'solus')}

# thin lines would vanish between the points: these get stronger ones, in parts of the whole width (small, large)
FAT = {'debian': (.02, .008), 'elementary': (.012, .006), 'kalilinux': (.022, .012), 'garudalinux': (.006, 0), 'solus': (.004, 0)}
# and gaps that would close are widened
GAP = {'endeavouros': (.03, .012), 'alpinelinux': (.012, .004), 'archlinux': (.006, 0), 'nixos': (.012, .004), 'gentoo': (.014, .004), 'deepin': (.008, .002), 'artixlinux': (.008, 0), 'almalinux': (.008, .003), 'avela': (.008, 0), 'opensuse': (.006, 0)}
NEON = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><circle cx="12" cy="12" r="4"/><circle cx="12" cy="12" r="%s" fill="none" stroke="#000" stroke-width="%s"/>%s%s</svg>'
def neon(small):
    from math import cos, sin, pi
    ball = lambda r, n, size, turn=0: ''.join(f'<circle cx="{12 + r * cos(2 * pi * i / n + turn):.2f}" cy="{12 + r * sin(2 * pi * i / n + turn):.2f}" r="{size}"/>' for i in range(n))
    if small: return NEON % (9.5, 1, '', ball(9.5, 8, 1.55))      # one ring is all there is room for
    return NEON % (10.7, .7, '<circle cx="12" cy="12" r="7.3" fill="none" stroke="#000" stroke-width=".65"/>', ball(10.7, 8, 1.15) + ball(7.3, 2, 1, pi / 2))
OWN = {'kdeneon': neon}
BIG = 768
def mask(n, small):
    """the sign as a large picture of light and dark, cut to its edges"""
    svg = OWN[n](small).encode() if n in OWN else open(f'{MARKS}/{n}.svg', 'rb').read(); k = 0 if small else 1
    png = subprocess.run(['rsvg-convert', '-w', str(BIG), '-h', str(BIG), '--keep-aspect-ratio'], input=svg, capture_output=True).stdout; fat, gap = FAT.get(n, (0, 0))[k], GAP.get(n, (0, 0))[k]
    change = (['-morphology', 'Dilate', f'Disk:{fat * BIG / 2:.1f}'] if fat else []) + (['-morphology', 'Erode', f'Disk:{gap * BIG / 2:.1f}'] if gap else [])
    raw = subprocess.run(['env', 'LC_ALL=C.UTF-8', 'magick', 'png:-', '-alpha', 'extract', '-bordercolor', 'black', '-border', '40', *change, '-trim', '+repage', '-depth', '8', 'pgm:-'], input=png, capture_output=True).stdout
    w, h = map(int, raw.split(maxsplit=3)[1:3]); return np.frombuffer(raw[-w * h:], np.uint8).reshape(h, w) / 255
def drawn(n, most, small):
    """the sign on points. It is tried a little larger and smaller and a little to every side; the place where most points are clearly full or empty is taken"""
    m = mask(n, small); h, w = m.shape; whole = np.zeros((h + 1, w + 1)); whole[1:, 1:] = m.cumsum(0).cumsum(1); best = None
    def upto(y, x):      # how much is filled above and left of a place between the points of the picture
        y, x = np.clip(y, 0, h), np.clip(x, 0, w); y0, x0 = np.minimum(y.astype(int), h - 1), np.minimum(x.astype(int), w - 1); fy, fx = (y - y0)[:, None], (x - x0)[None]
        q = lambda a, b: whole[np.ix_(a, b)]; return (q(y0, x0) * (1 - fx) + q(y0, x0 + 1) * fx) * (1 - fy) + (q(y0 + 1, x0) * (1 - fx) + q(y0 + 1, x0 + 1) * fx) * fy
    room = min(most / h, most * 1.25 / w)
    for size in np.linspace(.93, 1, 8):
        u = 1 / (room * size); H, W = most, round(most * 1.25 + 1)
        for dy in np.arange(0, 1, .125):
            if h / u + dy > H + .02: continue
            for dx in np.arange(0, 1, .125):
                s = upto((np.arange(H + 1) - dy) * u, (np.arange(W + 1) - dx) * u); c = (s[1:, 1:] - s[:-1, 1:] - s[1:, :-1] + s[:-1, :-1]) / u / u
                clear = -(c * (1 - c)).sum() / max(1, c.sum()) + size * .04
                if best is None or clear > best[0]: best = clear, c
    c = best[1]; ys, xs = np.nonzero(c > .12); c = c[ys.min():ys.max() + 1, xs.min():xs.max() + 1]; H, W = c.shape; rows = []
    for y in range(H):
        row = ''
        for x in range(W):
            level = int(round(min(1, c[y, x] * 1.06) * 4)); band = min(5, int(y / H * 6)); row += chr(65 + band * 4 + level - 1) if level else '.'
        rows.append(row.rstrip('.') or '.')
    return rows
if __name__ == '__main__':
    os.makedirs(HERE + '/signs', exist_ok=True)
    for n, (title, own, ids) in ALL.items():
        t = f'name {title}\nnatural a {own}\n' + (f'for {ids}\n' if ids else '')
        for size, most in (('', 24), ('large ', 38)): t += f'\n[{size}points still]\n' + '\n'.join(drawn(n, most, not size)) + '\n'
        open(f'{HERE}/signs/{n}.txt', 'w').write(t)
