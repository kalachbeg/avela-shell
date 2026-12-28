#!/usr/bin/env python3
"""One of Avela's own wallpapers in another colour, made once and kept in ~/.local/share/avela/tinted/COLOUR.
tint.py PICTURE COLOUR     prints where it is; COLOUR is one of those below, or "own" for the picture as it was drawn

What is painted green, blue or violet moves; skin, lamplight, black and white stay as they are. Works through a table of colours, so a large picture costs no more than a small one.
"""
import glob, math, os, subprocess, sys
sys.dont_write_bytecode = True; sys.path.insert(0, os.path.dirname(os.path.realpath(__file__)))
import tones
COLOURS = {'rose': 5, 'orange': 52, 'gold': 88, 'green': 142, 'teal': 190, 'blue': 252, 'violet': 295, 'grey': None}
WHOLE = {'dunes': 45, 'ridges': 255, 'waves': 300, 'glass-dark': 259, 'glass-light': 259, 'stripes': 250, 'folds': 269, 'letters': 25, 'outline': 214, 'plain': 29}      # drawn in one colour, which moves as a whole: where it is now
HERE = os.path.dirname(os.path.realpath(__file__)); TO = (os.environ.get('XDG_DATA_HOME') or os.path.expanduser('~/.local/share')) + '/avela/tinted'
def ease(t): t = max(0, min(1, t)); return t * t * (3 - 2 * t)
def turned(L, C, h, to, whole):
    if to is None:
        return tones.tone(L, C * (.06 if whole or 92 < h < 340 else .06 + .94 * ease((h - 100) / -14) if h <= 100 else .5), h)
    if whole is not None: return tones.tone(L, C, to + .75 * tones.off(h, whole))
    much = ease((h - 84) / 22) * ease((345 - h) / 25)      # skin and lamplight end where leaves begin
    if much <= 0: return tones.tone(L, C, h)
    near = to + max(-26, min(26, .3 * tones.off(h, 135 if h < 175 else 205)))      # hair and forest stay a little apart
    return tones.tone(L, C, h + much * tones.off(near, h))
def table(to, whole, n=6):
    """every colour there is, in steps, and what becomes of it"""
    k = n * n; out = bytearray(); v = [i / (k - 1) for i in range(k)]
    for b in v:
        for g in v:
            for r in v:
                L, a, q = tones.lab(r, g, b); C = math.hypot(a, q)
                out += bytes.fromhex((turned(L, C, math.degrees(math.atan2(q, a)) % 360, to, whole))[1:]) if C > .004 else bytes(round(255 * x) for x in (r, g, b))
    return b'P6 %d %d 255\n' % (n ** 3, n ** 3) + bytes(out)
def main(f, colour):
    name = os.path.basename(f); key = name[6:-4]; own = next((p for p in (os.path.expanduser('~/.local/share/wallpapers/') + name, HERE + '/../assets/wallpapers/' + name) if os.path.exists(p)), None)
    if not own or not name.startswith('avela-') or not name.endswith('.jpg'): sys.exit('not one of ours')
    if colour == 'own': return print(own)
    to = COLOURS[colour]; out = f'{TO}/{colour}/{name}'
    if not (os.path.exists(out) and os.path.getmtime(out) >= os.path.getmtime(own)):
        os.makedirs(os.path.dirname(out), exist_ok=True); t = f'{out}.{os.getpid()}.jpg'
        try:
            subprocess.run(['nice', 'env', 'LC_ALL=C.UTF-8', 'magick', own, 'ppm:-', '-hald-clut', '-quality', '90', '-strip', t], input=table(to, WHOLE.get(key)), check=True, timeout=60); os.replace(t, out)
        finally:
            if os.path.exists(t): os.remove(t)
    os.utime(out); print(out)
    for old in sorted(glob.glob(TO + '/*/avela-*.jpg'), key=os.path.getmtime)[:-8]: os.remove(old)      # the last eight are kept
if __name__ == '__main__':
    if len(sys.argv) != 3 or sys.argv[2] not in (*COLOURS, 'own'): sys.exit(__doc__)
    main(*sys.argv[1:])
