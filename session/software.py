#!/usr/bin/env python3
"""The programs on this computer and the way to remove them. Answers in JSON.
software.py list                  {programs: [{id, name, icon, from, size, at, keep}], left: [{path, name, size, more}]}
software.py plan ID               what goes along, what is in the way, and what stays behind
software.py remove ID [NAMES]     does it, NAMES are the packages of the plan; the password is asked for by polkit
software.py trash PATH            moves one thing that was left behind to the trash
software.py leave PATH            leaves it where it is and does not show it again
"""
import fcntl, importlib.machinery, importlib.util, json, os, re, shlex, shutil, subprocess, sys, time
sys.dont_write_bytecode = True; HERE = os.path.dirname(os.path.realpath(__file__)); sys.path.insert(0, HERE)
import programs as P, admin as A
def load(path):
    l = importlib.machinery.SourceFileLoader('remove_work', path); m = importlib.util.module_from_spec(importlib.util.spec_from_loader('remove_work', l)); l.exec_module(m); return m
R = load(HERE + '/remove/remove-work')      # its rules, the same as root goes by
HOME = P.HOME; STATE = (os.environ.get('XDG_STATE_HOME') or HOME + '/.local/state') + '/avela'; LEFT = STATE + '/left.json'
PLACES = [P.CONFIG, P.DATA[0], os.environ.get('XDG_CACHE_HOME') or HOME + '/.cache', os.environ.get('XDG_STATE_HOME') or HOME + '/.local/state']
FLAT = HOME + '/.var/app'; APP = re.compile(r'[A-Za-z_][\w-]*(\.[\w-]+)+')
ENV = {**os.environ, 'LC_ALL': 'C.UTF-8'}
# names that say nothing about one program: a folder with such a name is never taken for its settings
COMMON = set('''app apps application bash bin browser cache calculator chat client code-oss common config data default desktop dev dialog documents editor electron env exec files flatpak fontconfig fonts game games
gio gnome gtk gtk-2.0 gtk-3.0 gtk-4.0 gui help home icons info java kde kitty launcher local mail main manager menu mime mono music net node notes npm open org perl photos plasma player plugins program python python3 qml qt
run screen server service session settings sh shell sound spell start state steam studio system systemd systemsettings terminal test tools trash user utils video view viewer wallpapers web wine wrapper x11 xdg zsh avela applications'''.split())

Bad, run = A.Bad, A.run

def packages():
    """{package: (size, when)}, straight from pacman's own files"""
    r = {}; base = R.database() if shutil.which('pacman') else ''
    try: names = os.listdir(base + '/local') if base else []
    except OSError: names = []
    for d in names:
        t = P.read(f'{base}/local/{d}/desc'); g = lambda k: int(m[1]) if (m := re.search(rf'^%{k}%\n(\d+)$', t, re.M)) else 0
        if t: r[d.rsplit('-', 2)[0]] = (g('SIZE'), g('INSTALLDATE'))
    return r, base
def bytes_(t):
    m = re.fullmatch(r'([\d.]+)\s*(bytes?|[kMGT]?B)', t.replace('\xa0', ' ').strip()); return int(float(m[1]) * {'k': 1e3, 'M': 1e6, 'G': 1e9, 'T': 1e12}.get(m[2][0], 1)) if m else 0
def flatpaks():
    """{id: (size, when, where it is installed)}"""
    r = {}
    if not shutil.which('flatpak'): return r
    for l in run(['flatpak', 'list', '--app', '--columns=application,size,installation']).stdout.splitlines():
        a = l.split('\t')
        if len(a) != 3 or not APP.fullmatch(a[0]): continue
        top = P.DATA[0] + '/flatpak' if a[2] == 'user' else '/var/lib/flatpak'
        try: at = int(os.lstat(f'{top}/app/{a[0]}/current').st_mtime)
        except OSError: at = 0
        if a[0] not in r or a[2] == 'user': r[a[0]] = (bytes_(a[1]), at, a[2])
    return r
def words(e):
    try: return [w for w in shlex.split(e.get('Exec', '')) if not w.startswith('%')]
    except ValueError: return []
def image(e):
    """the AppImage a menu entry starts, if it is a file of yours"""
    return next((w for w in words(e)[:4] if w.lower().endswith('.appimage') and w.startswith(HOME + '/') and '/../' not in w and os.path.isfile(w)), '')

def everything():
    """{id: what is known about it} for all programs with an entry in the menu"""
    apps = P.programs(); pk, base = packages(); own = R.windows(base) if base else {}; flat = flatpaks(); r = {}
    own = {f.replace('/', '-'): p for f, p in own.items()}; foreign = set(run(['pacman', '-Qmq']).stdout.split()) if base else set()
    for n, e in apps.items():
        if not e['ok'] or not e['shown'] or e.get('Terminal') == 'true' and 'ConsoleOnly' in e['cats']: continue
        x = {'id': n, 'name': e['name'][:200], 'icon': e.get('Icon', ''), 'size': 0, 'at': 0, 'keep': '', 'e': e, 'ref': ''}; f = e.get('X-Flatpak', '') or (n[:-8] if '/flatpak/' in e['at'] else '')
        path = f'{e["at"]}/applications/{n}'
        if n in own:
            p = own[n]; x.update(ref=p, size=pk[p][0], at=pk[p][1]); x['from'] = 'aur' if p in foreign else 'pacman'
            if R.KEEP.fullmatch(p): x['keep'] = 'system'
        elif f in flat: x.update(ref=f, size=flat[f][0], at=flat[f][1], where=flat[f][2]); x['from'] = 'flatpak'
        elif e['at'] == P.DATA[0] and os.path.isfile(path):
            i = image(e); s = os.stat(i or path); x.update(ref=path, image=i, size=s.st_size if i else 0, at=int(os.lstat(path).st_mtime)); x['from'] = 'appimage' if i else 'steam' if any(w.startswith('steam://') for w in words(e)) else 'entry'
            if n.startswith(('avela-', 'local.avela.')): x['keep'] = 'system'
        else: x['from'] = 'other'; x['keep'] = 'other'
        r[n] = x
    return r, set(pk)

# ---- what a program leaves behind: only folders and files that carry exactly its name
def called(x):
    e, n = x['e'], x['id'][:-8]; r = {n, e.get('StartupWMClass', '')}; w = [w for w in words(e) if '=' not in w and w not in ('env', '/usr/bin/env')]
    if '.' in n: r.add(n.rsplit('.', 1)[-1])
    if w and x['from'] in ('pacman', 'aur', 'appimage'): r.add(re.sub(r'(?i)([-_.]?(x86_64|v?\d[\w.]*))*\.appimage$', '', os.path.basename(w[0])))
    if x['from'] in ('pacman', 'aur'): r |= {x['ref'], re.sub(r'-(bin|git|appimage)$', '', x['ref'])}
    # and not what another command is called: a window and a terminal program can share a name
    return {v for v in r if len(v) > 2 and v.lower() not in COMMON and re.fullmatch(r'[\w][\w .+-]*', v) and (w and v == os.path.basename(w[0]) or not shutil.which(v))}
def weigh(path):
    """(bytes, was it too much to count)"""
    if not os.path.isdir(path): return os.lstat(path).st_size, False
    n = 0; end = time.monotonic() + 1.5
    for at, dirs, files in os.walk(path):
        for f in files:
            try: n += os.lstat(at + '/' + f).st_size
            except OSError: pass
        if time.monotonic() > end: return n, True
    return n, False
def mine(path):
    """a thing of yours, right in one of the places where programs keep their settings; never a link"""
    top, name = os.path.split(path)
    return top in PLACES + [FLAT, P.DATA[0] + '/applications'] and name not in ('', '.', '..') and os.path.lexists(path) and not os.path.islink(path) and os.lstat(path).st_uid == os.getuid()
def leavings(x, all_, installed, gone):
    if x['from'] in ('entry', 'steam', 'other'): return []
    if x['from'] == 'flatpak': r = [FLAT + '/' + x['ref']]
    else:
        names = called(x)      # not what another program that stays is called too
        for y in all_.values():
            if y['id'] != x['id'] and y['id'] not in gone: names -= called(y)
        names -= {p for p in installed if p != x['ref']}; r = []
        for top in PLACES:
            try: inside = os.listdir(top)
            except OSError: continue
            r += [f'{top}/{f}' for f in sorted(inside) if f in names or f.endswith('rc') and f[:-2] in names and os.path.isfile(f'{top}/{f}')]
        if x['from'] != 'appimage': r.append(f'{P.DATA[0]}/applications/{x["id"]}')      # a changed copy of its menu entry
    out = []
    for p in r:
        if mine(p):
            n, more = weigh(p)
            if n or more: out.append({'path': p, 'name': x['name'], 'size': n, 'more': more})      # an empty folder is not worth a question
    return out

def left(change=None):
    """what was left behind and is still there, kept over a restart"""
    def there():
        try: l = json.loads(P.read(LEFT) or '[]')
        except ValueError: l = []
        return [y for y in l if isinstance(y, dict) and all(isinstance(y.get(k), str) for k in ('path', 'name', 'id')) and mine(y['path'])] if isinstance(l, list) else []
    if not change: return there()
    os.makedirs(STATE, exist_ok=True)
    with open(STATE + '/left.lock', 'w') as lock: fcntl.flock(lock, fcntl.LOCK_EX); l = change(there()); P.keep(LEFT, lambda _: json.dumps(l))
    return l
def used(all_, n): return n in all_ and all_[n]['from'] in ('pacman', 'aur', 'flatpak', 'appimage')      # a menu entry alone can stay behind too
def show(all_=None):
    all_ = all_ or everything()[0]; l = [y for y in left() if not used(all_, y['id'])]; out = []      # installed again: it is in use
    for y in l: n, more = weigh(y['path']); out.append({'path': y['path'], 'name': y['name'], 'size': n, 'more': more})
    return {'programs': sorted(({k: x[k] for k in ('id', 'name', 'icon', 'from', 'size', 'at', 'keep')} for x in all_.values()), key=lambda x: x['name'].lower()), 'left': out, 'packages': bool(shutil.which('pacman'))}

WHY = {'system': 'The computer needs this program.', 'needed': 'Another program needs this one.', 'lock': 'Another program is installing or removing something right now.', 'changed': 'Something has changed in the meantime. Look at the list again.',
       'missing': 'This program is no longer there.', 'pacman': 'The package manager could not remove it.', 'window': 'This program cannot be removed here.', 'other': 'This program did not come from a package. Remove it the way you installed it.'}
# what the command for the terminal says, word by word
ABOUT = {'-Rs': 'sudo means: with the rights of the administrator. pacman looks after the programs of the system. -Rs removes one, with the parts nothing else needs.', '-R': 'sudo means: with the rights of the administrator. pacman looks after the programs of the system. -R removes exactly what is named.',
         'flatpak': 'flatpak looks after the programs that come from Flathub. uninstall removes the one that is named.', 'gio': 'gio trash moves what is named to the trash. You can bring it back from there.'}
def ours(): return os.access(R.SELF, os.X_OK)
def flat(x, *more): return ['flatpak', 'uninstall', {'user': '--user', 'system': '--system'}.get(x['where'], '--installation=' + x['where']), *more, '--app', x['ref']]
def plan(n):
    all_, installed = everything(); x = all_.get(n)
    if not x: raise Bad(WHY['missing'])
    r = {'id': n, 'names': [], 'programs': [], 'files': [], 'needed': [], 'why': '', 'command': '', 'about': '', 'ready': True, 'root': False}
    if x['keep']: r['why'] = WHY[x['keep']]
    elif x['from'] in ('pacman', 'aur'):
        try:
            names, flag, named = R.plan(x['ref']); r['names'] = names; r['command'] = 'sudo pacman ' + ' '.join([flag, *named]); r['about'] = ABOUT[flag]; r['root'] = True
            r['programs'] = sorted({y['name'] for y in all_.values() if y['from'] in ('pacman', 'aur') and y['ref'] in names and y['name'] != x['name']}, key=str.lower)
            r['ready'] = bool(shutil.which('pkexec'))
        except R.Stop as s: r['why'] = WHY.get(s.kind, 'The package manager does not allow it.'); r['needed'] = s.detail if s.kind == 'needed' else []
    elif x['from'] == 'flatpak': r['command'] = shlex.join(flat(x)); r['about'] = ABOUT['flatpak']
    else:
        if x['from'] == 'appimage': r['files'] = [x['image']]
        r['command'] = shlex.join(['gio', 'trash', x['ref'], *r['files']]); r['about'] = ABOUT['gio']
    gone = {y['id'] for y in all_.values() if y['from'] in ('pacman', 'aur') and y['ref'] in r['names']}
    r['left'] = [] if r['why'] else leavings(x, all_, installed, gone); return r, x, all_

def trash(path):
    if run(['gio', 'trash', '--', path]).returncode or os.path.lexists(path): raise Bad('It could not be moved to the trash.')
def pacman(names):
    """without Avela's own part: pacman is given every package that was shown. -R takes nothing else along, and stops when something needs one of them"""
    code, text = A.root(R.PACMAN, '-R', '--noconfirm', '--noprogressbar', '--color', 'never', '--', *names)
    if code: raise Bad(WHY['lock' if 'unable to lock database' in text else 'changed' if 'breaks dependency' in text or 'target not found' in text else 'pacman'])
def remove(n, names):
    p, x, all_ = plan(n)
    if p['why']: raise Bad(p['why'])
    if x['from'] in ('pacman', 'aur'):
        if names != p['names']: raise Bad(WHY['changed'])
        if not ours(): pacman(names)
        else:
            o = A.root(R.SELF, *names)[1]
            try: d = json.loads(o.strip().split('\n')[-1])
            except ValueError: d = {'error': ''}
            if 'error' in d: raise Bad(WHY.get(d['error'], WHY['pacman']))
    elif x['from'] == 'flatpak':
        if x['ref'] not in flatpaks(): raise Bad(WHY['missing'])
        A.follow(flat(x, '--noninteractive'))
        if flatpaks().get(x['ref'], ('', '', None))[2] == x['where']: raise Bad('Flatpak could not remove it.')
    else:
        for f in [x['ref'], *p['files']]: trash(f)
    now = everything()[0]
    if not used(now, n): left(lambda l: [y for y in l if y['path'] not in [z['path'] for z in p['left']]] + [{'path': z['path'], 'name': z['name'], 'id': n} for z in p['left']])
    return show(now)
def away(path, do):
    if path not in [y['path'] for y in show()['left']]: raise Bad(WHY['changed'])
    if do: trash(path)
    left(lambda l: [y for y in l if y['path'] != path]); return show()

def main(a):
    if a == ['list']: return show()
    if a[:1] == ['plan'] and len(a) == 2: return plan(a[1])[0]
    if a[:1] == ['remove'] and len(a) > 1: return remove(a[1], a[2:])
    if a[:1] in (['trash'], ['leave']) and len(a) == 2: return away(a[1], a[0] == 'trash')
    sys.exit(__doc__)
if __name__ == '__main__':
    try: r = main(sys.argv[1:])
    except Bad as b: r = {'error': str(b), 'page': b.page}
    print(json.dumps(r))
