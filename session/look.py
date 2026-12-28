#!/usr/bin/env python3
"""A look in one file, name.avela-look: colours, icon style, start sign, surfaces, bar, dock, weather, widgets and wallpaper.
look.py save FILE [replace]    writes the look you have now
look.py info FILE              what is in a file, checked, with its picture made small
look.py open FILE ID           puts it on; ID as info gave it, so that it is the file you have seen
look.py list                   whether there is a look to go back to
look.py back                   puts the look from before back on
Answers in JSON, {"error": why} when it did not work.

The file is JSON, the picture a JPEG inside it. It may come from anyone: nothing in it is run or used as a path, only the keys below
are read, and the picture is written anew by this computer before anything shows it.
"""
import base64, binascii, fcntl, hashlib, json, os, re, resource, stat, subprocess, sys, tempfile, unicodedata
HOME = os.path.expanduser('~'); HERE = os.path.dirname(os.path.dirname(os.path.realpath(__file__))); ENGINE = HERE + '/color/avela-color'
PREFS = HOME + '/.config/avela-shell.json'; WIDGETS = HOME + '/.config/avela/widgets.json'; COLOUR = HOME + '/.config/avela-color.json'; WALLS = HOME + '/.local/share/wallpapers'; STATE = HOME + '/.local/state/avela'; BEFORE = STATE + '/look-before.json'
OWN = HERE + '/assets/wallpapers/avela-ridges.jpg'
FILE = 24 << 20; PICTURE = 12 << 20; SIDE = 10000; PIXELS = 50_000_000      # the most a file, its picture, a side and all points may be
SHELL = {'bar': ('full', 'away', 'hidden'), 'dock': ('always', 'away', 'hidden'), 'weather': ('off', 'snow', 'rain'), 'fall': ('light', 'normal', 'heavy'), 'surface': ('glass', 'clear', 'noisy', 'plain')}
SHARES = {'clear': 1, 'grain': .5}      # numbers from 0 to 1, with what they are when nothing was chosen
OWNED = ('notes', 'photo', 'countdown', 'todo', 'world', 'text', 'apps', 'commits', 'code', 'games')      # widgets with something of one's own in them: they never go into a file, and stay whatever look is put on
PARTS = ('folders', 'icons', 'text', 'terminal', 'surface'); HEX = r'#[0-9a-f]{6}'
class Bad(Exception): pass
BROKEN = 'This is not a look of Avela, or it is broken.'

# ---- small things
def put(path, data, mode=0o644):
    os.makedirs(os.path.dirname(path), exist_ok=True); path = os.path.realpath(path)      # keeps links into a dotfiles folder
    fd, tmp = tempfile.mkstemp(prefix='.avela-', dir=os.path.dirname(path))
    try:
        with os.fdopen(fd, 'wb') as f: f.write(data)
        os.chmod(tmp, mode); os.replace(tmp, path)
    except BaseException: os.unlink(tmp); raise
def mine(path):
    """a file of our own; empty when there is none"""
    try:
        with open(path, encoding='utf-8') as f: d = json.load(f)
        return d if isinstance(d, dict) else {}
    except (OSError, ValueError): return {}
def clean(t, most=60):
    t = ''.join(' ' if c.isspace() else c for c in t if c.isspace() or unicodedata.category(c)[0] != 'C'); return ' '.join(t.split())[:most].strip()
def engine(*a): return subprocess.run([sys.executable, ENGINE, *a], stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True)
def status():
    try: return json.loads(engine('status').stdout)
    except ValueError: raise Bad('The colours could not be read.')
def limits(): resource.setrlimit(resource.RLIMIT_AS, (3 << 30,) * 2); resource.setrlimit(resource.RLIMIT_CPU, (40, 40)); resource.setrlimit(resource.RLIMIT_CORE, (0, 0))
def draw(kind, data, size, quality=90):
    """a picture drawn anew as a plain JPEG: what else was in it, such as a place or a name, is gone"""
    try: r = subprocess.run(['env', 'LC_ALL=C.UTF-8', 'magick', '-limit', 'thread', '2', '-limit', 'width', '32KP', '-limit', 'height', '32KP', '-limit', 'area', '256MP', '-limit', 'disk', '1GiB', kind + '-[0]', '-auto-orient', '-resize', size + '>', '-background', 'black', '-alpha', 'remove', '-alpha', 'off', '-colorspace', 'sRGB', '-strip', '-sampling-factor', '4:4:4', '-quality', str(quality), 'jpeg:-'],
        input=data, capture_output=True, timeout=45, preexec_fn=limits, env={'PATH': os.environ.get('PATH', '/usr/bin'), 'LC_ALL': 'C.UTF-8'}, cwd='/')
    except (OSError, subprocess.TimeoutExpired): return b''
    return r.stdout if r.returncode == 0 and measure(r.stdout) and not (kind and r.stderr) else b''      # a file of ours gives no warnings
def measure(d):
    """width and height of a JPEG, from its own marks; None for everything else"""
    if d[:3] != b'\xff\xd8\xff': return None
    i = 2
    while i + 9 <= len(d):
        if d[i] != 0xff: return None
        k = d[i + 1]
        if k == 0xff: i += 1; continue
        n = int.from_bytes(d[i + 2:i + 4], 'big')
        if k in (0xc0, 0xc1, 0xc2): h, w = int.from_bytes(d[i + 5:i + 7], 'big'), int.from_bytes(d[i + 7:i + 9], 'big'); return (w, h) if w and h else None
        if n < 2 or not (0xc4 == k or 0xdb <= k <= 0xef or k == 0xfe): return None
        i += 2 + n
    return None

# ---- the widgets of the desktop: which, how and where. Which kinds there are is known to desktop/Widgets.qml alone
def widget(e):
    """one of them without what is written in it; None for what cannot be one"""
    if not isinstance(e, dict): return None
    place = lambda p: [p[0], p[1]] if isinstance(p, list) and len(p) == 2 and p[0] in ('a', 'm', 'z') and type(p[1]) is int and abs(p[1]) < 10000 else ['m', 0]
    if not all(isinstance(e.get(k), str) and re.fullmatch('[a-z]{1,20}', e[k]) for k in ('kind', 'look', 'size')) or e['kind'] in OWNED: return None
    r = {'kind': e['kind'], 'look': e['look'], 'size': e['size'], 'screen': clean(e['screen']) if isinstance(e.get('screen'), str) else '', 'x': place(e.get('x')), 'y': place(e.get('y'))}
    r.update({k: e[k] for k in ('face', 'tone', 'ground') if isinstance(e.get(k), str) and re.fullmatch('[a-z]{1,20}', e[k])})
    return dict(r, **{k: e[k] for k in ('plate', 'seconds') if type(e.get(k)) is bool})
def widgets(l): return [w for w in map(widget, l[:60] if isinstance(l, list) else []) if w]
def lay(new):
    """puts these on the desktop, beside the notes and pictures that are there"""
    d = mine(WIDGETS)
    if not d and os.path.exists(WIDGETS): return      # damaged: the desktop takes care of it
    own = [e for e in d.get('list', []) if isinstance(e, dict) and e.get('kind') in OWNED] if isinstance(d.get('list'), list) else []; used = {e.get('id') for e in own}; free = (f'w{n}' for n in range(1, 999) if f'w{n}' not in used)
    if d or new['list']: put(WIDGETS, json.dumps({'on': new['on'], 'list': [dict(e, id=next(free)) for e in new['list']] + own}, indent=1, ensure_ascii=False).encode())

# ---- a file from someone
def load(path):
    try:
        fd = os.open(path, os.O_RDONLY | os.O_NONBLOCK | os.O_CLOEXEC)
        with os.fdopen(fd, 'rb') as f:
            if not stat.S_ISREG(os.fstat(fd).st_mode): raise Bad(BROKEN)
            raw = f.read(FILE + 1)
    except (OSError, ValueError): raise Bad('The file could not be read.')
    if len(raw) > FILE: raise Bad('The file is too large for a look.')
    try: d = json.loads(raw.decode('utf-8'))
    except (ValueError, RecursionError): raise Bad(BROKEN)
    if not isinstance(d, dict) or type(d.get('avela-look')) is not int: raise Bad(BROKEN)
    if d['avela-look'] != 1: raise Bad('This look was made by a newer Avela.')
    return check(d), hashlib.sha256(raw).hexdigest()[:32]
def share(v): return type(v) in (int, float) and 0 <= v <= 1
def check(d):
    """only what is known, and only values that can be"""
    def colour(v):
        if not isinstance(v, str) or not re.fullmatch(HEX, v): raise Bad(BROKEN)
        return v
    def word(v):
        if not isinstance(v, str) or not re.fullmatch('[a-z]{1,20}', v): raise Bad(BROKEN)
        return v
    parts = d.get('parts', {})
    if not isinstance(parts, dict): raise Bad(BROKEN)
    r = {'accent': colour(d.get('accent')), 'parts': {k: colour(parts[k]) for k in PARTS if k in parts}, 'name': clean(d['name'][:400]) if isinstance(d.get('name'), str) else ''}
    for k in ('style', 'mark', 'coat', 'tones'):
        if k in d: r[k] = word(d[k])
    if 'colour' in d: r['colour'] = colour(d['colour'])
    if d.get('ground') in ('dark', 'light'): r['ground'] = d['ground']
    if type(d.get('match')) is int and 0 <= d['match'] <= 4: r['match'] = d['match']
    for k, known in SHELL.items():
        if k in d and word(d[k]) in known: r[k] = d[k]      # a word of a later version is left out
    for k in SHARES:
        if k in d:
            if not share(d[k]): raise Bad(BROKEN)
            r[k] = round(d[k], 3)
    if widgets(d.get('widgets')): r['widgets'] = [dict(w, screen='') for w in widgets(d['widgets'])]
    if 'picture' in d:
        p = d['picture']
        if not isinstance(p, str) or len(p) > PICTURE * 4 // 3 + 4: raise Bad(BROKEN)
        try: p = base64.b64decode(p.encode('ascii'), validate=True)
        except (ValueError, binascii.Error): raise Bad(BROKEN)
        s = measure(p)
        if not s: raise Bad(BROKEN)
        if max(s) > SIDE or min(s) < 16 or s[0] * s[1] > PIXELS: raise Bad('The picture in it is too large.' if min(s) >= 16 else BROKEN)
        r['picture'] = p
    return r
def info(path):
    d, i = load(path); st = status(); p = d.pop('picture', None); r = dict(d, id=i, picture='')
    for k, known in (('style', st['styles']), ('mark', st['marks']), ('coat', ['icons', 'colour', 'light', 'dark', 'plain', 'glass', 'ice', 'clear'])):
        if r.get(k) not in known or r.get(k) == 'own': r.pop(k, None)
    if p:
        small = draw('jpeg:', p, '1280x1280')
        if not small: raise Bad(BROKEN)
        folder = (os.environ.get('XDG_RUNTIME_DIR') or HOME + '/.cache') + '/avela-look'; os.makedirs(folder, mode=0o700, exist_ok=True)
        for f in os.listdir(folder):
            if re.fullmatch(r'[0-9a-f]{32}\.jpg', f): os.unlink(folder + '/' + f)      # the picture of the last one
        r['picture'] = f'{folder}/{i}.jpg'; put(r['picture'], small, 0o600)
    return {'look': r}

# ---- the look of this computer
def shell(changes):
    d = mine(PREFS)
    if os.path.exists(PREFS) and not d: raise Bad('Your own settings could not be read.')
    d.update(changes); put(PREFS, json.dumps(d, indent=4, ensure_ascii=False).encode(), stat.S_IMODE(os.stat(PREFS).st_mode) if os.path.exists(PREFS) else 0o644)
def now():
    st = status(); p = mine(PREFS); w = mine(WIDGETS)
    return {'colour': {k: st[k] for k in ('mode', 'pick', 'lastPalette', 'custom', 'parts', 'style', 'mark', 'coat', 'tones', 'ground', 'power') if k in st}, 'shell': dict({k: p[k] if p.get(k) in v else {'bar': 'full', 'dock': 'away', 'weather': 'off', 'fall': 'normal', 'surface': 'glass'}[k] for k, v in SHELL.items()}, **{k: p[k] if share(p.get(k)) else v for k, v in SHARES.items()}, wallpaper=p['wallpaper'] if isinstance(p.get('wallpaper'), str) else ''), 'widgets': {'on': w.get('on') is not False, 'list': widgets(w.get('list'))}}, st
def wear(look):
    shell(look['shell'])
    if look.get('widgets'): lay(look['widgets'])
    if engine('look', json.dumps(look['colour'])).returncode: raise Bad('The colours could not be applied.')
def picture():
    f = mine(PREFS).get('wallpaper')
    if not isinstance(f, str) or not os.path.isfile(f): f = engine('wallpaper').stdout.rstrip('\n')
    return f if os.path.isfile(f) else OWN
def save(path, replace=False):
    if not path.endswith('.avela-look'): path += '.avela-look'
    path = os.path.abspath(path)
    if not replace and os.path.lexists(path): raise Bad('There is already a file with this name.')
    look, st = now(); d = {'avela-look': 1, 'name': clean(os.path.basename(path)[:-11]), 'accent': st['accent'], 'parts': st['parts'], 'style': st['style'], **{k: look['shell'][k] for k in (*SHELL, *SHARES)}}
    if st['tones']: d.update({'tones': st['tones']}, **({'match': st['pick']} if st['mode'] == 'auto' else {'colour': st['custom'] if st['mode'] == 'custom' else st['lastPalette']}))      # what the accent was mixed from
    if st['ground'] == 'light': d['ground'] = 'light'
    if look['widgets']['on'] and look['widgets']['list']: d['widgets'] = [{k: v for k, v in e.items() if k != 'screen'} for e in look['widgets']['list']]
    if st['mark'] != 'own': d['mark'] = st['mark']      # an own sign is a drawing that could hold anything: it stays here
    if st['coat'] != 'plain': d['coat'] = st['coat']
    try:
        with open(picture(), 'rb') as f: raw = f.read(200 << 20)
    except OSError: raise Bad('The wallpaper could not be read.')
    for size, quality in (('3840x3840', 90), ('2560x2560', 85), ('1920x1920', 75)):
        p = draw('', raw, size, quality)
        if not p: raise Bad('The wallpaper could not be read.')
        if len(p) <= PICTURE: break
    d['picture'] = base64.b64encode(p).decode()
    try: put(path, json.dumps(d, ensure_ascii=False, separators=(',', ':')).encode() + b'\n')
    except OSError: raise Bad('The file could not be written.')
    return {'saved': path, 'own': st['mark'] == 'own'}
def wearing(path, seen):
    d, i = load(path)
    if i != seen: raise Bad('The file has changed. Open it again.')
    old, st = now(); new = {'colour': dict(old['colour'], parts=d['parts']), 'shell': dict(old['shell'], **{k: d[k] for k in (*SHELL, *SHARES) if k in d}), 'widgets': {'on': True, 'list': d['widgets']} if 'widgets' in d else old['widgets']}; c = new['colour']; c['ground'] = d.get('ground', 'dark')
    c['tones'] = d['tones'] if d.get('tones') in st['looks'][st['mode']] else ''; main = c['tones'] and d.get('colour') or d['accent']      # a look without them is one colour for everything
    known = main in [x[0] for x in st['palette']]; c['mode'] = 'palette' if known else 'custom'; c['lastPalette' if known else 'custom'] = main
    if c['tones'] and 'match' in d and 'picture' in d: c['mode'] = 'auto'; c['pick'] = d['match']
    if d.get('style') in st['styles']: c['style'] = d['style']
    if d.get('mark') in st['marks'] and d['mark'] != 'own': c['mark'] = d['mark']
    c['coat'] = d.get('coat', 'plain')
    if 'picture' in d:
        p = draw('jpeg:', d['picture'], f'{SIDE}x{SIDE}', 93)
        if not p: raise Bad(BROKEN)
        name = re.sub('-+', '-', re.sub('[^a-z0-9]', '-', unicodedata.normalize('NFKD', d['name'].lower()).encode('ascii', 'ignore').decode())).strip('-')[:40] or 'shared'
        f = f'{WALLS}/{name}-{i[:8]}.jpg'; put(f, p); new['shell']['wallpaper'] = f
    b = mine(BEFORE)
    if b.get('after') != old or not b.get('look'): b = {'look': old}      # one opened after another: the way back still leads to your own
    put(BEFORE, json.dumps(dict(b, after=new), ensure_ascii=False).encode(), 0o600); wear(new); return {'opened': d['name'], 'back': True}
def back():
    b = mine(BEFORE).get('look')
    if not b: raise Bad('There is no look to go back to.')
    if b['shell']['wallpaper'] and not os.path.isfile(b['shell']['wallpaper']): b['shell']['wallpaper'] = ''
    wear(b); os.unlink(BEFORE); return {'back': False, 'done': True}

def main(a):
    os.makedirs(STATE, exist_ok=True)
    with open(STATE + '/look.lock', 'w') as lock:
        if a[0] in ('open', 'back', 'info'): fcntl.flock(lock, fcntl.LOCK_EX)
        if a[0] == 'save' and (len(a) == 2 or a[2:] == ['replace']): return save(a[1], len(a) == 3)
        if a[0] == 'info' and len(a) == 2: return info(a[1])
        if a[0] == 'open' and len(a) == 3: return wearing(a[1], a[2])
        if a == ['back']: return back()
        if a == ['list']: return {'back': bool(mine(BEFORE).get('look'))}
    sys.exit(__doc__)
if __name__ == '__main__':
    if len(sys.argv) < 2: sys.exit(__doc__)
    try: r = main(sys.argv[1:])
    except Bad as e: r = {'error': str(e)}
    except (OSError, KeyError, TypeError, ValueError): r = {'error': 'That did not work.'}
    if sys.stdout.isatty(): print(r.get('error') or r.get('saved') or r.get('opened') or 'done')
    else: print(json.dumps(r))
    sys.exit('error' in r)
