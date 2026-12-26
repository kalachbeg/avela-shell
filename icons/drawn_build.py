"""Build the hand-drawn theme: masters in the accent family's base colours, and the theme itself in the default green.
usage: drawn_build.py <output folder>"""
import os, re, sys, shutil, subprocess, tempfile
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from drawn import svg, retint, GREEN_ACCENT
import importlib, brand_set
if len(sys.argv) < 2: sys.exit(__doc__)
OUT = os.path.abspath(sys.argv[1])
SETS = (('places', 'Places', 'drawn_places', 'PL', 'PLA'), ('mimes', 'MimeTypes', 'drawn_mimes', 'M', 'MA'), ('devices', 'Devices', 'drawn_devices', 'DV', 'DVA'),
        ('apps', 'Applications', 'drawn_apps', 'AP', 'APA'), ('preferences', 'Categories', 'brand_set', 'DRAWN', 'DRAWN_AS'))
T, MS = OUT + '/Avela-Drawn', OUT + '/masters'
for p in (T, MS): shutil.rmtree(p, ignore_errors=True)
n = 0; dirs = []
SIGNS = {x for k, v in brand_set.ALSO.items() for x in [k] + v}      # the signs of the settings: only they have these names
PAIRS = {'user-trash': 'user-trash-full'}      # one size for both, or the icon jumps when it changes
def fitted(icons):
    """Frames cut close around the drawings, so that all of them look as large as other programs' icons."""
    names = list(icons)
    with tempfile.TemporaryDirectory() as tmp:
        for i, k in enumerate(names): open(f'{tmp}/{i:04}.svg', 'w').write(svg(icons[k]))
        out = subprocess.run(['magick', '-background', 'none', *(f'{tmp}/{i:04}.svg' for i in range(len(names))), '-channel', 'A', '-threshold', '40%', '+channel', '-format', '%@\n', 'info:'], capture_output=True, text=True).stdout.split()
    if len(out) != len(names): return {k: svg(v) for k, v in icons.items()}
    box = {k: [int(x) for x in re.findall(r'\d+', o)] for k, o in zip(names, out)}
    edge = {k: (x, y, x + w, y + h) for k, (w, h, x, y) in box.items()}
    for a, b in PAIRS.items():
        if a in edge and b in edge: edge[a] = edge[b] = tuple(f(p, q) for f, p, q in zip((min, min, max, max), edge[a], edge[b]))
    r = {}
    for k, v in icons.items():
        x0, y0, x1, y1 = edge[k]; side = max(200, max(x1 - x0, y1 - y0) / .96)
        r[k] = svg(v).replace('viewBox="0 0 256 256"', f'viewBox="{(x0 + x1 - side) / 2:.1f} {(y0 + y1 - side) / 2:.1f} {side:.1f} {side:.1f}"', 1)
    return r
for d, ctx, mod, name, alias in SETS:
    try: m = importlib.import_module(mod)
    except ModuleNotFoundError: continue
    icons, al = getattr(m, name), getattr(m, alias, {})
    for k in [k for k in icons if k in SIGNS and d != 'preferences']:       # a drawing that had such a name keeps its other ones
        rest = [x for x in al.get(k, '').split() if x not in SIGNS]; v = icons.pop(k)
        if rest: icons[rest[0]] = v; al[rest[0]] = ' '.join(rest[1:])
    os.makedirs(f'{T}/{d}/scalable'); os.makedirs(f'{MS}/{d}/scalable'); dirs.append((d, ctx))
    for k, t in fitted(icons).items():
        open(f'{MS}/{d}/scalable/{k}.svg', 'w').write(t); open(f'{T}/{d}/scalable/{k}.svg', 'w').write(retint(t, GREEN_ACCENT)); n += 1
        for x in al.get(k, '').split():
            if x.endswith('-x') or x in icons or x in SIGNS and d != 'preferences': continue
            for root in (T, MS):
                q = f'{root}/{d}/scalable/{x}.svg'
                if not os.path.lexists(q): os.symlink(k + '.svg', q); n += root == T
o = '[Icon Theme]\nName=Avela Drawn\nComment=Hand-drawn icons\nInherits=Avela,breeze-dark,hicolor\nExample=folder\nDirectories=' + ','.join(f'{d}/scalable' for d, _ in dirs) + '\n'
for d, c in dirs: o += f'\n[{d}/scalable]\nContext={c}\nSize=64\nMinSize=16\nMaxSize=1024\nType=Scalable\n'
open(T + '/index.theme', 'w').write(o)
print(n, 'names in', T)
