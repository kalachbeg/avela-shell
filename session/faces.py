#!/usr/bin/env python3
"""The pictures to choose from for your account: ours in assets/faces, your own in ~/.config/avela/faces.
faces.py list               JSON: ours, own, and which one is in use
faces.py use NAME on|off    takes one; on: in the colours of the desktop, it then changes with them
faces.py again              the colours have changed: says "new" when the picture did too
"""
import hashlib, json, os, re, subprocess, sys
sys.path.insert(0, os.path.dirname(os.path.realpath(__file__)))
HOME = os.path.expanduser('~'); OURS = os.path.dirname(os.path.realpath(__file__)) + '/../assets/faces'; THEIRS = HOME + '/.config/avela/faces'; KEPT = HOME + '/.local/state/avela/face.json'
def read(p, mode='r'):
    try:
        with open(p, mode) as f: return f.read()
    except OSError: return b'' if 'b' in mode else ''
def files():
    r = {}
    for at, own, kinds in ((OURS, False, r'svg'), (THEIRS, True, r'webp|png|jpe?g')):
        try: names = sorted(os.listdir(at))
        except OSError: continue
        for f in names:
            m = re.fullmatch(r'([\w .-]{1,60})\.(%s)' % kinds, f, re.I)
            if m and os.path.isfile(f'{at}/{f}'): r[('own/' if own else '') + m[1]] = os.path.realpath(f'{at}/{f}')
    return r
def print_of(): return hashlib.sha1(read(HOME + '/.face', 'rb')).hexdigest()
def kept():
    """what was taken here, unless the picture was changed another way since"""
    try: d = json.loads(read(KEPT))
    except ValueError: return {}
    return d if isinstance(d, dict) and d.get('is') == print_of() else {}
def accent():
    m = re.search(r'"accent": "(#[0-9a-f]{6})"', read(HOME + '/.config/avela-color.json')); return m[1] if m else '#9a9a9a'
def take(name, tint):
    import account
    f = files().get(name)
    if not f: sys.exit('no such picture')
    out = (os.environ.get('XDG_RUNTIME_DIR') or HOME + '/.cache') + '/avela-face.jpg'; c = accent()
    if f.endswith('.svg'): png = subprocess.run(['rsvg-convert', '-w', '512', '-h', '512', f], capture_output=True).stdout
    else: png = subprocess.run(['env', 'LC_ALL=C.UTF-8', 'magick', f + '[0]', '-auto-orient', '-resize', '512x512^', '-gravity', 'center', '-extent', '512x512', 'png:-'], capture_output=True).stdout
    # from the darkest shade of the colour over the colour itself to a light one, by how bright the picture is
    how = ['-colorspace', 'Gray', '-auto-level', '-colorspace', 'sRGB', '-type', 'TrueColor', '(', '-size', '1x128', f'gradient:{shade(c, 0, .1)}-{c}', f'gradient:{c}-{shade(c, 255, .88)}', '-append', ')', '-clut'] if tint else []
    r = subprocess.run(['env', 'LC_ALL=C.UTF-8', 'magick', 'png:-', *how, '-strip', '-quality', '93', 'jpeg:' + out], input=png, capture_output=True, text=False)
    if r.returncode: sys.exit('This picture cannot be read.')
    old = read(HOME + '/.face', 'rb')
    if old and not kept():      # the picture from before stays among your own
        kind = 'png' if old.startswith(b'\x89PNG') else 'jpg'; at = f'{THEIRS}/before-{hashlib.sha1(old).hexdigest()[:6]}.{kind}'; os.makedirs(THEIRS, exist_ok=True)
        if not os.path.exists(at): open(at, 'wb').write(old)
    account.face(out); os.makedirs(os.path.dirname(KEPT), exist_ok=True)
    with open(KEPT, 'w') as o: json.dump({'name': name, 'tint': tint, 'accent': c, 'is': print_of()}, o)
def shade(c, to, n): return '#%02x%02x%02x' % tuple(round(int(c[i:i + 2], 16) * (1 - n) + to * n) if to else round(int(c[i:i + 2], 16) * n) for i in (1, 3, 5))
def main(a):
    if a == ['list']:
        k = kept(); all = files(); print(json.dumps({'ours': [[n, f] for n, f in all.items() if not n.startswith('own/')], 'own': [[n, f] for n, f in all.items() if n.startswith('own/')], 'name': k.get('name', ''), 'tint': k.get('tint', False)}))
    elif len(a) == 3 and a[0] == 'use' and a[2] in ('on', 'off'): take(a[1], a[2] == 'on'); print('new')
    elif a == ['again']:
        k = kept()
        if k.get('tint') and k.get('accent') != accent(): take(k['name'], True); print('new')
    else: sys.exit(__doc__)
if __name__ == '__main__': main(sys.argv[1:])
