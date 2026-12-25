"""Build the hand-drawn theme: masters in the accent family's base colours, and the theme itself in the default green.
usage: drawn_build.py <output folder>"""
import os, sys, shutil, subprocess
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from drawn import svg, retint, GREEN_ACCENT
import importlib
if len(sys.argv) < 2: sys.exit(__doc__)
OUT = os.path.abspath(sys.argv[1])
SETS = (('places', 'Places', 'drawn_places', 'PL', 'PLA'), ('mimes', 'MimeTypes', 'drawn_mimes', 'M', 'MA'), ('devices', 'Devices', 'drawn_devices', 'DV', 'DVA'),
        ('apps', 'Applications', 'drawn_apps', 'AP', 'APA'))
T, MS = OUT + '/Avela-Drawn', OUT + '/masters'
for p in (T, MS): shutil.rmtree(p, ignore_errors=True)
n = 0; dirs = []
for d, ctx, mod, name, alias in SETS:
    try: m = importlib.import_module(mod)
    except ModuleNotFoundError: continue
    icons, al = getattr(m, name), getattr(m, alias, {})
    os.makedirs(f'{T}/{d}/scalable'); os.makedirs(f'{MS}/{d}/scalable'); dirs.append((d, ctx))
    for k, v in icons.items():
        t = svg(v)
        open(f'{MS}/{d}/scalable/{k}.svg', 'w').write(t); open(f'{T}/{d}/scalable/{k}.svg', 'w').write(retint(t, GREEN_ACCENT)); n += 1
        for x in al.get(k, '').split():
            if x.endswith('-x') or x in icons: continue
            for root in (T, MS):
                q = f'{root}/{d}/scalable/{x}.svg'
                if not os.path.lexists(q): os.symlink(k + '.svg', q); n += root == T
o = '[Icon Theme]\nName=Avela Drawn\nComment=Hand-drawn icons\nInherits=Avela,breeze-dark,hicolor\nExample=folder\nDirectories=' + ','.join(f'{d}/scalable' for d, _ in dirs) + '\n'
for d, c in dirs: o += f'\n[{d}/scalable]\nContext={c}\nSize=64\nMinSize=16\nMaxSize=1024\nType=Scalable\n'
open(T + '/index.theme', 'w').write(o)
print(n, 'names in', T)
