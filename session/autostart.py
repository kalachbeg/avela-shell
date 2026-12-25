#!/usr/bin/env python3
"""The programs that start by themselves, from the usual autostart folders.
autostart.py run                 start them (once, when the session begins)
autostart.py list                JSON: [{id, name, icon, on, mine}]
autostart.py set ID true|false   switch one on or off, for every desktop of this user
autostart.py add NAME.desktop    start this program too
autostart.py drop ID             take out one that was added
"""
import json, os, re, shlex, shutil, subprocess, sys
HOME = os.path.expanduser('~'); MINE = (os.environ.get('XDG_CONFIG_HOME') or HOME + '/.config') + '/autostart'
DIRS = [MINE] + [d + '/autostart' for d in (os.environ.get('XDG_CONFIG_DIRS') or '/etc/xdg').split(':') if d]
OURS = {'pam_kwallet_init.desktop', 'polkit-kde-authentication-agent-1.desktop', 'at-spi-dbus-bus.desktop', 'xdg-user-dirs.desktop'}      # the session does these itself, or they show nothing
ALSO = {'org.kde.discover.notifier.desktop'}      # says KDE only, and is useful here too

def read(p):
    """the main group of a .desktop file"""
    d, here = {}, False
    try: lines = open(p, encoding='utf-8', errors='replace').read().split('\n')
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
def meant(n, d):
    """for this desktop, and there at all"""
    if n in OURS or d.get('Type', 'Application') != 'Application' or not d.get('Exec'): return False
    here = {'Hyprland', 'Avela'}; words = lambda k: {x for x in d.get(k, '').split(';') if x}
    if words('OnlyShowIn') and not words('OnlyShowIn') & here and n not in ALSO: return False
    if words('NotShowIn') & here: return False
    return not d.get('TryExec') or shutil.which(d['TryExec']) is not None
def on(d): return d.get('Hidden', '').lower() != 'true' and d.get('X-GNOME-Autostart-enabled', '').lower() != 'false'
def command(d):
    text = re.sub(r'\\(.)', lambda m: {'s': ' ', 'n': '\n', 't': '\t', 'r': '\r'}.get(m[1], '\\' + m[1] if m[1] != '\\' else '\\'), d['Exec'])
    try: parts = shlex.split(text)
    except ValueError: return []
    return [p.replace('%c', local(d, 'Name')).replace('%%', '%') for p in parts if not re.fullmatch(r'%[a-zA-Z]', p) or p == '%c']
def application(n):
    for d in [os.environ.get('XDG_DATA_HOME') or HOME + '/.local/share'] + (os.environ.get('XDG_DATA_DIRS') or '/usr/local/share:/usr/share').split(':') + [HOME + '/.local/share/flatpak/exports/share', '/var/lib/flatpak/exports/share']:
        p = f'{d}/applications/{n}'
        if read(p).get('Exec'): return p
def write(n, text):
    os.makedirs(MINE, exist_ok=True); t = f'{MINE}/.{n}.new'
    with open(t, 'w', encoding='utf-8') as f: f.write(text)
    os.replace(t, f'{MINE}/{n}')
def change(path, value):
    """the same file with Hidden set, everything else as it was"""
    out, here, done = [], False, False
    for l in open(path, encoding='utf-8', errors='replace').read().rstrip('\n').split('\n'):
        if l.startswith('['): here = l.strip() == '[Desktop Entry]'
        if here and re.match(r'(Hidden|X-GNOME-Autostart-enabled)\s*=', l): continue
        out.append(l)
        if here and not done and l.startswith('['): out.append('Hidden=' + ('false' if value else 'true')); done = True
    return '\n'.join(out) + '\n'

def main(a):
    e = entries()
    if a == ['run']:
        for n, p in e.items():
            d = read(p)
            if not meant(n, d) or not on(d): continue
            c = command(d)
            if c:
                try: subprocess.Popen(c, stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True, cwd=d.get('Path') if os.path.isdir(d.get('Path', '')) else HOME)
                except OSError as x: print(f'{n}: {x}', file=sys.stderr)
    elif a == ['list']:
        r = [{'id': n, 'name': local(d, 'Name') or n[:-8], 'icon': d.get('Icon', ''), 'on': on(d), 'mine': p.startswith(MINE + '/') and not any(os.path.exists(f'{x}/{n}') for x in DIRS[1:])} for n, p in e.items() for d in [read(p)] if meant(n, d)]
        print(json.dumps(sorted(r, key=lambda x: x['name'].lower())))
    elif len(a) == 3 and a[0] == 'set' and a[1] in e and a[2] in ('true', 'false'): write(a[1], change(e[a[1]], a[2] == 'true'))
    elif len(a) == 2 and a[0] == 'add' and re.fullmatch(r'[^/]+\.desktop', a[1]):
        p = application(a[1])
        if not p: sys.exit('no such program')
        write(os.path.basename(p), change(p, True))
    elif len(a) == 2 and a[0] == 'drop' and e.get(a[1], '').startswith(MINE + '/'): os.unlink(e[a[1]])
    else: sys.exit(__doc__)
main(sys.argv[1:])
