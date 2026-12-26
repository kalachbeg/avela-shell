#!/usr/bin/env python3
"""The files on the desktop, for the shell. Files are given as file:// addresses, so a name may hold anything.
files.py list                                  the folder and what lies in it, as JSON
files.py open ADDRESS...                       opens them; prints the programs that need your word first
files.py start ADDRESS...                      starts programs you gave your word for
files.py apps ADDRESS                          the programs that open this kind of file, the usual one first
files.py with PROGRAM ADDRESS...               opens them with that program
files.py folder NAME | text NAME               a new one on the desktop
files.py rename ADDRESS NAME
files.py move|copy|link FOLDER ADDRESS...
files.py trash ADDRESS...
files.py undo WHAT NOW WAS...                   takes back what one of the others did, with what it gave as "back"
files.py clip ADDRESS... | clipped             puts files on the clipboard, or says which are there; cut.py cuts them
files.py pasted ADDRESS...                     these were cut and are moved now: the clipboard lets go of them
What was made is printed as JSON, and the way back. Nothing is overwritten or deleted: a name that is taken gets a number.
"""
import ctypes, errno, json, locale, os, re, shutil, stat, subprocess, sys, tempfile
from urllib.parse import quote_from_bytes, unquote_to_bytes, urlsplit
HOME = os.path.expanduser('~'); PLAIN = dict(os.environ, LC_ALL='C.UTF-8')
libc = ctypes.CDLL(None, use_errno=True)

def path(uri):
    u = urlsplit(uri)
    if u.scheme != 'file' or u.netloc not in ('', 'localhost'): raise ValueError('not a file on this computer')
    return unquote_to_bytes(uri.split('//', 1)[1][len(u.netloc):])      # a # or ? that was not escaped belongs to the name
def address(p): return 'file://' + quote_from_bytes(os.fsencode(p), safe="/-._~!$&'()*+,;=:@")
def ask(*c, data=None, timeout=8):
    try: return subprocess.run(c, input=data, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, env=PLAIN, timeout=timeout).stdout
    except (OSError, subprocess.TimeoutExpired): return b''
def run(*c, **k):
    """starts something that may stay open; its words are not waited for"""
    return subprocess.run(c, stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True, **k).returncode == 0

def desktop():
    d = ''
    try:
        for l in open(HOME + '/.config/user-dirs.dirs', encoding='utf-8', errors='surrogateescape'):
            m = re.match(r'\s*XDG_DESKTOP_DIR="((?:[^"\\]|\\.)*)"', l)
            if m: d = re.sub(r'\\(.)', r'\1', re.sub(r'^\$HOME(?=/|$)', lambda _: HOME, m[1]))
    except OSError: pass
    d = os.path.normpath(d) if d.startswith('/') else ''
    if d in ('', HOME, '/'): d = HOME + '/Desktop'      # the home folder itself means: none chosen
    os.makedirs(d, exist_ok=True)
    return os.fsencode(d)

# ---- programs and links on the desktop
def tongues():
    t = next((os.environ[k] for k in ('LC_ALL', 'LC_MESSAGES', 'LANG') if os.environ.get(k)), '')
    m = re.match(r'([a-z]+)(_[A-Z]+)?(?:\.[^@]*)?(@\w+)?', t)
    if not m: return []
    l, c, v = m[1], m[2] or '', m[3] or ''
    return list(dict.fromkeys((l + c + v, l + c, l + v, l)))
def entry(p):
    """what a .desktop file says, or None"""
    if not p.endswith(b'.desktop'): return None
    try:
        if not stat.S_ISREG(os.stat(p).st_mode): return None
        with open(p, 'rb') as f: text = f.read(262144).decode('utf-8', 'replace')
    except OSError: return None
    d, inside = {}, False
    for l in text.splitlines():
        if l.startswith('['): inside = l.strip() == '[Desktop Entry]'; continue
        k, eq, v = l.partition('=')
        if inside and eq and not l.startswith('#'): d.setdefault(k.strip(), re.sub(r'\\([sntr\\])', lambda m: {'s': ' ', 'n': '\n', 't': '\t', 'r': '\r', '\\': '\\'}[m[1]], v.strip()))
    if not (d.get('Type') == 'Application' and d.get('Exec') or d.get('Type') == 'Link' and d.get('URL')): return None
    d['label'] = next((d[f'Name[{t}]'] for t in tongues() if d.get(f'Name[{t}]')), d.get('Name', ''))
    return d
def folders(): return [HOME + '/.local/share', *(os.environ.get('XDG_DATA_DIRS') or '/usr/local/share:/usr/share').split(':')]
def trusted(p):
    """as in KDE: it is executable, belongs to the system, or is one of the installed programs"""
    real = os.path.realpath(p)
    return os.access(p, os.X_OK) or os.stat(p).st_uid == 0 or any(d and real.startswith(os.fsencode(os.path.realpath(d)) + b'/applications/') for d in folders())
def endings():
    r = {}
    for d in reversed(folders()):
        try:
            for l in open(d + '/mime/globs2', encoding='utf-8'):
                w, t, g = (l.rstrip('\n').split(':') + ['', ''])[:3]
                if g.startswith('*.') and w.isdigit(): r[g[2:]] = max(r.get(g[2:], (0, False, '')), (int(w), t.startswith('text/'), t))
        except OSError: pass
    return r
ENDS = None
def named(name):
    """the kind by the name alone, for files that are still empty"""
    global ENDS
    ENDS = ENDS or endings(); parts = name.decode('utf-8', 'replace').lower().split('.')[1:]
    return next((ENDS[e][2] for e in ('.'.join(parts[i:]) for i in range(len(parts))) if e in ENDS), 'text/plain')
def kind(p):
    m = re.search(rb'standard::content-type: (\S+)', ask('gio', 'info', '-a', 'standard::content-type', address(p))); t = m[1].decode() if m else ''
    return named(os.path.basename(p)) if t == 'application/x-zerosize' else t
PROGRAM = ('application/x-executable', 'application/x-pie-executable', 'application/vnd.appimage', 'application/x-iso9660-appimage', 'application/x-appimage')

def show():
    d = desktop(); r = []
    for l in ask('gio', 'list', '-u', '-a', 'standard::content-type,time::modified', address(d)).decode('ascii', 'replace').splitlines():
        try: uri, size, what, more = l.split('\t', 3)
        except ValueError: continue
        a = dict(x.split('=', 1) for x in more.split(' ') if '=' in x); p = path(uri); name = os.path.basename(p)
        type_ = a.get('standard::content-type', '')
        if type_ == 'application/x-zerosize': type_ = named(name)
        i = {'id': quote_from_bytes(name, safe=''), 'uri': address(p), 'name': name.decode('utf-8', 'replace'), 'type': type_, 'stamp': a.get('time::modified', ''), 'size': int(size) if size.isdigit() else 0, 'what': {'(directory)': 'folder', '(regular)': 'file'}.get(what, 'other')}
        e = entry(p) if what == '(regular)' else None
        if e: i.update(what='program' if e['Type'] == 'Application' else 'link', label=e['label'], icon=e.get('Icon', ''))
        r.append(i)
    return {'folder': address(d), 'items': r, 'clip': bool(shutil.which('wl-copy') and shutil.which('wl-paste')), 'about': bool(shutil.which('kioclient')), 'terminal': bool(shutil.which('konsole'))}

def start(uris, sure):
    wait, failed = [], []
    for u in uris:
        try:
            p = path(u); e = entry(p); ok = True
            if e and e['Type'] == 'Link': ok = run('gio', 'open', address(e['URL']) if e['URL'].startswith('/') else e['URL']) if re.match(r'/|[a-zA-Z][\w+.-]*:', e['URL']) else False
            elif os.path.isdir(p): ok = run('gio', 'open', u) if not shutil.which('dolphin') else bool(subprocess.Popen(['dolphin', '--new-window', address(p)], stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True))
            elif e or kind(p) in PROGRAM:
                if not trusted(p):
                    if not sure: wait.append({'uri': u, 'name': (e or {}).get('label') or os.path.basename(p).decode('utf-8', 'replace'), 'command': e['Exec'] if e else p.decode('utf-8', 'replace')}); continue
                    os.chmod(p, stat.S_IMODE(os.stat(p).st_mode) | stat.S_IXUSR)      # remembered, the way KDE does it
                if e: ok = run('gio', 'launch', p)
                else: subprocess.Popen([p], cwd=os.path.dirname(p), stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
            else:
                a = [] if os.stat(p).st_size else apps(u)
                ok = run('gio', 'launch', program(a[0]), address(p)) if a else run('gio', 'open', address(p))
        except (OSError, ValueError): ok = False
        if not ok: failed.append(u)
    return {'ask': wait, 'failed': failed}

def apps(uri):
    return list(dict.fromkeys(m.decode() for m in re.findall(rb'([\w.+-]+)\.desktop\b', ask('gio', 'mime', kind(path(uri)) or 'text/plain'))))
def program(name):
    for d in folders():
        base = os.path.join(d, 'applications')
        if '/' not in name and os.path.isfile(f'{base}/{name}.desktop'): return f'{base}/{name}.desktop'
        for at, _, fs in os.walk(base):
            for f in fs:
                if os.path.relpath(os.path.join(at, f), base).replace('/', '-') == name + '.desktop': return os.path.join(at, f)
    sys.exit('no such program')

# ---- new names
def names(name, folder=False):
    """name, name (2), name (3)... short enough for the disk"""
    m = None if folder else re.search(rb'(?<=.)(\.tar)?\.[^. /]{1,12}$', name, re.S)
    stem, end = (name[:m.start()], m[0]) if m else (name, b'')
    for i in range(1, 10000):
        n = b' (%d)' % i if i > 1 else b''; s = stem
        while len(s + n + end) > 255: s = s.decode('utf-8', 'surrogateescape')[:-1].encode('utf-8', 'surrogateescape')
        yield s + n + end
    raise OSError(errno.EEXIST, os.strerror(errno.EEXIST))
def rename(a, b):
    """never replaces what is there"""
    if libc.renameat2(-100, a, -100, b, 1) == 0: return
    e = ctypes.get_errno()
    if e in (errno.EINVAL, errno.ENOSYS):      # a disk that does not know this
        if os.path.lexists(b): raise FileExistsError(errno.EEXIST, os.strerror(errno.EEXIST))
        os.rename(a, b); return
    raise OSError(e, os.strerror(e))
def fresh(make, d, name, folder=False):
    for n in names(name, folder):
        try: make(os.path.join(d, n)); return address(os.path.join(d, n))
        except FileExistsError: pass
def good(name):
    n = os.fsencode(name)
    if not n or n in (b'.', b'..') or b'/' in n or b'\0' in n: sys.exit('not a name')
    return n
def retitle(p, name):
    """a program on the desktop shows the name inside the file"""
    line = 'Name=' + name.replace('\\', '\\\\').replace('\n', ' '); ok = trusted(p); mine = [f'Name[{t}]' for t in tongues()]
    with open(p, encoding='utf-8', errors='surrogateescape', newline='') as f: old = f.read().split('\n')
    new, inside, done = [], False, False
    for l in old:
        if l.startswith('['):
            if inside and not done: new.append(line); done = True
            inside = l.strip() == '[Desktop Entry]'
        k = l.partition('=')[0].strip()
        if inside and k == 'Name': l = line; done = True
        elif inside and k in mine: continue
        new.append(l)
    if inside and not done: new.append(line)
    fd, t = tempfile.mkstemp(prefix=b'.avela-', dir=os.path.dirname(p))
    with os.fdopen(fd, 'w', encoding='utf-8', errors='surrogateescape', newline='') as f: f.write('\n'.join(new))
    os.chmod(t, stat.S_IMODE(os.stat(p).st_mode) | (stat.S_IXUSR if ok else 0) | stat.S_IWUSR); os.replace(t, p)

def copy(p, d, name):
    """first under a hidden name, so that half a file is never shown"""
    t = tempfile.mkdtemp(prefix=b'.avela-', dir=d)
    try:
        c = subprocess.run(['cp', '-a', '--reflink=auto', '-T', '--', p, t + b'/new'], stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.PIPE, text=True, errors='replace')
        if c.returncode: raise OSError(errno.EIO, c.stderr.strip().rsplit(': ', 1)[-1] or os.strerror(errno.EIO))
        return fresh(lambda to: rename(t + b'/new', to), d, name, os.path.isdir(p))
    finally: shutil.rmtree(t, ignore_errors=True)      # only the folder made above
def move(p, d, name):
    """where it is now, the way back, and what did not work"""
    try: new = fresh(lambda to: rename(p, to), d, name, os.path.isdir(p) and not os.path.islink(p)); return new, [['move', new, address(p)]], ''
    except OSError as e:
        if e.errno != errno.EXDEV: raise
    new = copy(p, d, name); gone, back = trash([address(p)])      # another disk: a copy, and the old one goes to the trash
    return new, [['trash', new, ''], *back], os.strerror(errno.EXDEV) if gone else ''

# ---- the trash: gio puts things there, and we look up where they went
def bins(p):
    top = os.path.realpath(os.path.dirname(p))
    while not os.path.ismount(top): top = os.path.dirname(top)
    u = b'%d' % os.getuid(); return [(os.fsencode(os.environ.get('XDG_DATA_HOME') or HOME + '/.local/share') + b'/Trash', b'/'), (top + b'/.Trash/' + u, top), (top + b'/.Trash-' + u, top)]
def cards(b):
    try: return {b + b'/info/' + n for n in os.listdir(b + b'/info') if n.endswith(b'.trashinfo')}
    except OSError: return set()
def origin(card, top):
    try:
        with open(card, 'rb') as f: m = re.search(rb'(?m)^Path=(.+)$', f.read(65536))
    except OSError: return None
    return m and os.path.normpath(os.path.join(top, unquote_to_bytes(m[1])))
def trash(uris):
    """what could not be put there, and the way back for the others"""
    failed, back = [], []
    for u in uris:
        p = path(u).rstrip(b'/'); at = bins(p); had = [cards(b) for b, _ in at]
        if not run('gio', 'trash', '--', address(p)): failed.append(u); continue
        card = next((c for (b, top), old in zip(at, had) for c in cards(b) - old if (origin(c, top) or b'').rpartition(b'/')[2] == os.path.basename(p)), None)
        if card: back.append(['restore', address(os.path.dirname(os.path.dirname(card)) + b'/files/' + os.path.basename(card)[:-10]), address(p)])
    return failed, back
def undo(steps):
    made, why = [], ''
    try:
        for what, now, was in reversed(steps):      # stops at the first one that does not work
            p = path(now)
            if what == 'trash':
                if trash([now])[0]: raise OSError(errno.EIO, os.strerror(errno.EIO))
            elif what == 'name': retitle(p, was); made.append(now)
            elif what in ('move', 'restore'):
                card = os.path.dirname(os.path.dirname(p)) + b'/info/' + os.path.basename(p) + b'.trashinfo'
                if what == 'restore' and not os.path.isfile(card): raise OSError(errno.ENOENT, os.strerror(errno.ENOENT))
                made.append(move(p, os.path.dirname(path(was)), os.path.basename(path(was)))[0])
                if what == 'restore': os.unlink(card)      # the note in the trash that says where it came from
    except (OSError, ValueError) as e: why = getattr(e, 'strerror', None) or str(e)
    return {'made': made, 'why': why}

def bring(how, d, uris):
    made, back, why = [], [], ''
    for u in uris:
        try:
            p = path(u).rstrip(b'/'); os.lstat(p); folder = os.path.isdir(p) and not os.path.islink(p)
            if folder and how != 'link' and (os.path.realpath(d) + b'/').startswith(os.path.realpath(p) + b'/'): raise OSError(errno.EINVAL, os.strerror(errno.EINVAL))
            if how == 'move' and os.path.realpath(os.path.dirname(p)) == os.path.realpath(d): made.append(u)      # is there already
            elif how == 'move': new, way, no = move(p, d, os.path.basename(p)); made.append(new); back += way; why = no or why
            else: made.append(fresh(lambda to: os.symlink(p, to), d, os.path.basename(p), folder) if how == 'link' else copy(p, d, os.path.basename(p))); back.append(['trash', made[-1], ''])
        except (OSError, ValueError) as e: why = getattr(e, 'strerror', None) or str(e)
    return {'made': made, 'back': back, 'why': why}
def new(uri): return {'made': [uri], 'back': [['trash', uri, '']]}
def clipped():
    types = ask('wl-paste', '-l', timeout=2).decode('utf-8', 'replace').split()
    if 'text/uri-list' not in types: return {'files': [], 'cut': False}
    cut = 'application/x-kde-cutselection' in types and ask('wl-paste', '-n', '-t', 'application/x-kde-cutselection', timeout=2).strip(b'\0 \n') == b'1'
    return {'files': [l for l in ask('wl-paste', '-n', '-t', 'text/uri-list', timeout=3).decode('utf-8', 'replace').splitlines() if l.startswith('file://')], 'cut': cut}

def main(what, *a):
    if what == 'list': return show()
    if what in ('open', 'start'): return start(a, what == 'start')
    if what == 'apps': return apps(a[0])
    if what == 'with': return {'failed': [] if run('gio', 'launch', program(a[0]), *a[1:]) else list(a[1:])}
    if what == 'folder': return new(fresh(os.mkdir, desktop(), good(a[0]), True))
    if what == 'text': return new(fresh(lambda p: os.close(os.open(p, os.O_CREAT | os.O_EXCL | os.O_WRONLY, 0o666)), desktop(), good(a[0])))
    if what == 'rename':
        p, n = path(a[0]), good(a[1])
        e = entry(p)
        if e: retitle(p, a[1]); return {'made': [a[0]], 'back': [['name', a[0], e['label']]]}
        if n == os.path.basename(p): return {'made': [a[0]]}
        os.lstat(p); to, back, _ = move(p, os.path.dirname(p), n); return {'made': [to], 'back': back}
    if what in ('move', 'copy', 'link'): return bring(what, path(a[0]) if a[0] else desktop(), a[1:])
    if what == 'trash': return dict(zip(('failed', 'back'), trash(a)))
    if what == 'undo': return undo(list(zip(a[::3], a[1::3], a[2::3])))
    if what == 'clip':
        subprocess.run(['wl-copy', '-t', 'text/uri-list'], input=''.join(u + '\r\n' for u in a).encode(), stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL); return {}
    if what == 'clipped': return clipped()
    if what == 'pasted':      # unless something else was copied meanwhile
        if clipped() == {'files': list(a), 'cut': True}: run('wl-copy', '--clear')
        return {}
    sys.exit(__doc__)

if __name__ == '__main__':
    try: locale.setlocale(locale.LC_ALL, '')
    except locale.Error: pass
    try: print(json.dumps(main(*sys.argv[1:] or ['help'])))
    except (OSError, ValueError) as e: print(json.dumps({'why': getattr(e, 'strerror', None) or str(e)})); sys.exit(1)
