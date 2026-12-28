#!/usr/bin/env python3
"""The programs that start by themselves. The session starts them, this only keeps the list, in the same folder as Plasma.
autostart.py list                JSON: [{id, name, icon, about, on, mine, system}]; system: came with a package, not chosen by anybody
autostart.py set ID true|false   switch one on or off, at the next login
autostart.py add NAME.desktop    start this program too
autostart.py drop ID             take out one that was added
"""
import json, os, re, shutil, sys
HOME = os.path.expanduser('~'); MINE = (os.environ.get('XDG_CONFIG_HOME') or HOME + '/.config') + '/autostart'
DIRS = [MINE] + [d + '/autostart' for d in (os.environ.get('XDG_CONFIG_DIRS') or '/etc/xdg').split(':') if d]
ALSO = {'org.kde.discover.notifier.desktop', 'org.kde.kdeconnect.daemon.desktop'}      # hidden by their makers, but worth a choice; the other hidden ones belong to the desktop itself

def read(p):
    """the main group of a .desktop file"""
    d, here = {}, False
    try:
        if not os.path.isfile(p): return d      # a pipe would never end
        with open(p, encoding='utf-8', errors='replace') as f: lines = f.read(1 << 20).split('\n')
    except OSError: return d
    for l in lines:
        if l.startswith('['): here = l.strip() == '[Desktop Entry]'
        elif here and '=' in l and l[0] != '#': k, v = l.split('=', 1); d.setdefault(k.strip(), v.strip())
    return d
def local(d, key):
    lang = next((os.environ[v] for v in ('LC_ALL', 'LC_MESSAGES', 'LANG') if os.environ.get(v)), '').split('.')[0]
    return next((d[f'{key}[{x}]'] for x in (lang, lang.split('_')[0]) if x and f'{key}[{x}]' in d), d.get(key, ''))
def entries():
    seen = {}
    for d in DIRS:
        try: found = sorted(os.listdir(d))
        except OSError: continue
        for n in found:
            if n.endswith('.desktop') and n not in seen: seen[n] = f'{d}/{n}'
    return seen
def meant(n, p, d):
    """for this desktop, there at all, and not a part of the desktop itself"""
    if not d.get('Exec') or d.get('Type', 'Application') != 'Application' or d.get('X-systemd-skip', '').lower() == 'true': return False
    if n not in ALSO and any(read(f'{x}/{n}').get('NoDisplay', '').lower() == 'true' for x in DIRS[1:]): return False
    words = lambda k: {w for w in d.get(k, '').split(';') if w}
    here = {w for w in (os.environ.get('XDG_CURRENT_DESKTOP') or 'KDE').split(':') if w}
    if 'OnlyShowIn' in d and not words('OnlyShowIn') & here or words('NotShowIn') & here: return False
    return not d.get('TryExec') or shutil.which(d['TryExec']) is not None
def known(n, p):
    """what is known of it, and the file with all of it: yours may say no more than that it is off"""
    d = read(p); below = [] if d.get('Exec') else [q for q in (f'{x}/{n}' for x in DIRS[1:]) if read(q).get('Exec')]
    return ({**read(below[0]), **d}, below[0]) if below else (d, p)
def on(d): return d.get('Hidden', '').lower() != 'true'
def application(n):
    for d in [os.environ.get('XDG_DATA_HOME') or HOME + '/.local/share'] + (os.environ.get('XDG_DATA_DIRS') or '/usr/local/share:/usr/share').split(':') + [HOME + '/.local/share/flatpak/exports/share', '/var/lib/flatpak/exports/share']:
        p = f'{d}/applications/{n}'
        if read(p).get('Exec'): return p
def picture(n, d):
    """a Flatpak that starts by itself names no icon: the one it has in the menu"""
    return next((i for x in (n, d.get('X-Flatpak', '') + '.desktop') if '/' not in x for i in [read(application(x) or '').get('Icon')] if i), '')
def write(n, text):
    os.makedirs(MINE, exist_ok=True); t = f'{MINE}/.{n}.new'
    with open(t, 'w', encoding='utf-8', errors='surrogateescape') as f: f.write(text)
    os.replace(t, f'{MINE}/{n}')
def change(path, value):
    """the same file with Hidden set, everything else as it was"""
    out, here, done = [], False, False
    for l in open(path, encoding='utf-8', errors='surrogateescape').read().rstrip('\n').split('\n'):
        if l.startswith('['): here = l.strip() == '[Desktop Entry]'
        if here and re.match(r'Hidden\s*=', l): continue
        out.append(l)
        if here and not done and l.startswith('['): out.append('Hidden=' + ('false' if value else 'true')); done = True
    return '\n'.join(out) + '\n'

def main(a):
    e = entries()
    if a == ['list']:
        r = [{'id': n, 'name': local(d, 'Name') or n[:-8], 'icon': d.get('Icon') or picture(n, d), 'about': local(d, 'Comment'), 'system': n not in ALSO and any(os.path.exists(f'{x}/{n}') for x in DIRS[1:]), 'on': on(d), 'mine': p.startswith(MINE + '/') and not any(os.path.exists(f'{x}/{n}') for x in DIRS[1:])} for n, p in e.items() for d, _ in [known(n, p)] if meant(n, p, d)]
        print(json.dumps(sorted(r, key=lambda x: x['name'].lower())))
    elif len(a) == 3 and a[0] == 'set' and a[1] in e and a[2] in ('true', 'false'):
        d, p = known(a[1], e[a[1]])
        if meant(a[1], p, d): write(a[1], change(p, a[2] == 'true'))
    elif len(a) == 2 and a[0] == 'add' and re.fullmatch(r'[^/]+\.desktop', a[1]):
        p = application(a[1])
        if not p: sys.exit('no such program')
        write(os.path.basename(p), change(p, True))
    elif len(a) == 2 and a[0] == 'drop' and e.get(a[1], '').startswith(MINE + '/'): os.unlink(e[a[1]])
    else: sys.exit(__doc__)
main(sys.argv[1:])
