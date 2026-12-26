#!/usr/bin/env python3
"""Which program opens what, and the way to change it.
programs.py list               read, as JSON: [{kind, now, apps: [{id, name, icon}]}]
programs.py set KIND ID        keep it in ~/.config/mimeapps.list (the terminal in kdeglobals), then the same as list
"""
import fcntl, json, os, re, shutil, sys
HOME = os.path.expanduser('~'); ENV = os.environ.get
def places(var, usual): return [x for x in (ENV(var) or usual).split(':') if x.startswith('/')]
CONFIG = ENV('XDG_CONFIG_HOME') or HOME + '/.config'
DATA = list(dict.fromkeys([ENV('XDG_DATA_HOME') or HOME + '/.local/share', *(x.rstrip('/') for x in places('XDG_DATA_DIRS', '/usr/local/share:/usr/share'))]))
DESKTOPS = [x for x in (ENV('XDG_CURRENT_DESKTOP') or '').split(':') if re.fullmatch(r'[\w-]+', x)]
NAMES = [x.lower() + '-mimeapps.list' for x in DESKTOPS] + ['mimeapps.list']
MINE = [CONFIG + '/' + n for n in NAMES]
# the first type decides which one is shown; the others go along when the program knows them
KINDS = {
    'browser': ['x-scheme-handler/https', 'x-scheme-handler/http', 'text/html', 'application/xhtml+xml'],
    'mail': ['x-scheme-handler/mailto'],
    'files': ['inode/directory'],
    'terminal': [],
    'text': ['text/plain', 'text/markdown'],
    'pictures': ['image/jpeg', 'image/png', 'image/gif', 'image/webp', 'image/bmp', 'image/tiff', 'image/svg+xml', 'image/avif', 'image/jxl', 'image/heif'],
    'music': ['audio/mpeg', 'audio/flac', 'audio/x-flac', 'audio/ogg', 'audio/x-vorbis+ogg', 'audio/x-opus+ogg', 'audio/mp4', 'audio/aac', 'audio/x-wav', 'audio/vnd.wave'],
    'video': ['video/mp4', 'video/x-matroska', 'video/webm', 'video/quicktime', 'video/x-msvideo', 'video/vnd.avi', 'video/mpeg', 'video/ogg'],
    'pdf': ['application/pdf'],
}
NEEDS = {'files': 'FileManager', 'text': 'TextEditor', 'terminal': 'TerminalEmulator'}      # many others also claim these types
DEFAULT, ADDED, REMOVED = 'Default Applications', 'Added Associations', 'Removed Associations'

def read(p):
    try: return open(p, encoding='utf-8', errors='surrogateescape').read()
    except OSError: return ''
def ids(v): return [x.strip() for x in v.split(';') if x.strip()]
def groups(text):
    r = {}; g = None
    for l in text.split('\n'):
        l = l.strip()
        if l.startswith('[') and l.endswith(']'): g = r.setdefault(l[1:-1], {})
        elif g is not None and '=' in l and l[0] != '#': k, v = l.split('=', 1); g[k.strip()] = v.strip()
    return r

def programs():
    """{id: its entry}; the first folder that has an id wins"""
    lang = re.split('[.@]', ENV('LC_ALL') or ENV('LC_MESSAGES') or ENV('LANG') or '')[0]; r = {}
    for d in DATA:
        top = d + '/applications'
        for at, _, files in os.walk(top, followlinks=True):
            for f in files:
                n = os.path.relpath(at + '/' + f, top).replace('/', '-')
                if not f.endswith('.desktop') or n in r: continue
                e = groups(read(at + '/' + f)).get('Desktop Entry', {}); r[n] = e; e['at'] = d
                e['name'] = e.get(f'Name[{lang}]') or e.get(f'Name[{lang.split("_")[0]}]') or e.get('Name') or n
                only, no, t = ids(e.get('OnlyShowIn', '')), ids(e.get('NotShowIn', '')), e.get('TryExec')
                e['ok'] = e.get('Type', 'Application') == 'Application' and e.get('Hidden') != 'true' and bool(e.get('Exec')) and (not t or bool(shutil.which(t)))
                e['shown'] = e.get('NoDisplay') != 'true' and not (only and not set(only) & set(DESKTOPS)) and not set(no) & set(DESKTOPS)
                e['types'] = ids(e.get('MimeType', '')); e['cats'] = ids(e.get('Categories', ''))
    return r

def lists():
    """[(folder of programs beside it, groups)], what counts most first"""
    r = [(None, p) for p in MINE] + [(None, f'{d}/{n}') for d in places('XDG_CONFIG_DIRS', '/etc/xdg') for n in NAMES] + [(d, f'{d}/applications/{n}') for d in DATA for n in NAMES]
    return [(d, groups(read(p))) for d, p in r]
def able(mime, apps, files):
    """the programs for a type: added ones, then those that name it themselves, without the removed ones"""
    r, gone = [], set()
    def take(n):
        if n not in r and n not in gone and n in apps and apps[n]['ok']: r.append(n)
    for i, (d, g) in enumerate(files):
        for n in ids(g.get(ADDED, {}).get(mime, '')): take(n)
        gone.update(n for n in ids(g.get(REMOVED, {}).get(mime, '')) if n not in r)
        if d and (i + 1 == len(files) or files[i + 1][0] != d):
            for n, e in sorted(apps.items()):
                if e['at'] == d and mime in e['types']: take(n)
    return r
def first(mime, can, apps, files):
    """without a choice: one that was added by hand, else the one that puts itself forward most, as KDE does it"""
    added = [n for _, g in files for n in ids(g.get(ADDED, {}).get(mime, '')) if n in can]
    return added[0] if added else max(can, key=lambda n: int(x) if (x := apps[n].get('InitialPreference', '')).isdigit() else 1, default='')
def terminal(apps):
    """the one KDE programs open, else konsole as they do"""
    g = groups(read(CONFIG + '/kdeglobals')).get('General', {}); n = g.get('TerminalService', ''); c = os.path.basename((g.get('TerminalApplication', '').split() or ['konsole'])[0])
    if n in apps and apps[n]['ok']: return n
    return next((n for n, e in apps.items() if e['ok'] and 'TerminalEmulator' in e['cats'] and os.path.basename(e['Exec'].split()[0]) == c), '')

def show():
    apps, files, r = programs(), lists(), []
    for kind, types in KINDS.items():
        if kind == 'terminal': can = [n for n, e in apps.items() if e['ok']]; now = terminal(apps)
        else:
            can = able(types[0], apps, files); now = next((n for _, g in files for n in ids(g.get(DEFAULT, {}).get(types[0], '')) if n in apps and apps[n]['ok']), first(types[0], can, apps, files))
            if now and now not in can: can.append(now)      # chosen by hand, the program itself does not name the type
        need = NEEDS.get(kind); fit = [n for n in can if (not need or need in apps[n]['cats']) and (apps[n]['shown'] or 'Viewer' in apps[n]['cats'])]      # Okular has a hidden entry for each kind of file
        fit.sort(key=lambda n: (n != now, not apps[n]['shown'])); seen = set(); row = []
        for n in fit:
            if apps[n]['name'] not in seen: seen.add(apps[n]['name']); row.append(n)
        if now and now not in row: row = [n for n in row if apps[n]['name'] != apps[now]['name']] + [now]
        r.append({'kind': kind, 'now': now, 'apps': [{'id': n, 'name': apps[n]['name'], 'icon': apps[n].get('Icon', '')} for n in sorted(row, key=lambda n: apps[n]['name'].lower())]})
    return r

# ---- writing: only the lines of the types that change, all others stay as they are
def put(text, group, key, change):
    """gives the value of a key to change(old); None takes the line out"""
    lines = text.split('\n'); g = None; hits = []; end = None
    for i, l in enumerate(lines):
        s = l.strip()
        if s.startswith('[') and s.endswith(']'): g = s[1:-1]; end = i if g == group and end is None else end
        elif g == group and s:
            if s[0] != '#': end = i
            if '=' in s and s[0] != '#' and s.split('=', 1)[0].strip() == key: hits.append(i)
    new = change(lines[hits[-1]].split('=', 1)[1].strip() if hits else '')      # of two lines the last one counts
    if hits and new is not None: lines[hits[-1]] = f'{key}={new}'; hits.pop()
    elif new is not None and end is not None: lines.insert(end + 1, f'{key}={new}')
    elif new is not None:
        while lines and not lines[-1].strip(): lines.pop()
        lines += ([''] if lines else []) + [f'[{group}]', f'{key}={new}', '']
    for i in reversed(hits): del lines[i]
    return '\n'.join(lines)
def keep(path, change):
    path = os.path.realpath(path); os.makedirs(os.path.dirname(path), exist_ok=True); old = read(path); new = change(old)
    if new == old: return
    tmp = f'{path}.{os.getpid()}.new'
    try:
        with open(tmp, 'w', encoding='utf-8', errors='surrogateescape') as f: f.write(new); f.flush(); os.fsync(f.fileno())
        if os.path.exists(path): shutil.copymode(path, tmp)
        os.replace(tmp, path)
    finally:
        if os.path.exists(tmp): os.remove(tmp)
def without(n): return lambda v: ';'.join(x for x in ids(v) if x != n) + ';' if [x for x in ids(v) if x != n] else None
def choose(kind, n):
    apps = programs(); row = next((r for r in show() if r['kind'] == kind), None)
    if not row or n not in [a['id'] for a in row['apps']]: sys.exit('unknown kind or program')
    e = apps[n]
    if kind == 'terminal':
        run = [x for x in e['Exec'].split() if not x.startswith('%')]
        def text(t):
            for k, v in (('TerminalApplication[$e]', None), ('TerminalApplication', ' '.join(run)), ('TerminalService', n)): t = put(t, 'General', k, lambda _: v)
            return t
        return keep(CONFIG + '/kdeglobals', text)
    files = lists(); types = [m for i, m in enumerate(KINDS[kind]) if i == 0 or n in able(m, apps, files)]
    def text(t):
        for m in types:
            t = put(t, DEFAULT, m, lambda v: ';'.join([n] + [x for x in ids(v) if x != n]) + ';')
            if n in ids(groups(t).get(REMOVED, {}).get(m, '')): t = put(t, REMOVED, m, without(n))
        return t
    # a list of this desktop alone counts more than the common one: where it names a type it has to follow
    for p in MINE:
        own = groups(read(p)).get(DEFAULT, {})
        if p == MINE[-1] or any(m in own for m in types): keep(p, text)

if __name__ == '__main__':
    a = sys.argv[1:]
    if a[:1] == ['set'] and len(a) == 3:
        os.makedirs(CONFIG + '/avela', exist_ok=True)
        with open(CONFIG + '/avela/programs.lock', 'w') as lock: fcntl.flock(lock, fcntl.LOCK_EX); choose(*a[1:])
    elif a != ['list']: sys.exit(__doc__)
    print(json.dumps(show()))
