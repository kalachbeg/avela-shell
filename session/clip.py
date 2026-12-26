#!/usr/bin/env python3
"""What was copied in this session, newest first. Kept in the runtime folder: only you can read it, and it is gone after logging out.
clip.py watch        follow the clipboard; does nothing where Plasma's own history runs
clip.py store        the clipboard changed (called by wl-paste --watch)
clip.py list         JSON: [{id, kind, text, file, more}]
clip.py pick ID      back on the clipboard
clip.py remove ID    forget one
clip.py clear        forget all
"""
import ctypes, fcntl, hashlib, json, os, re, socket, subprocess, sys, time
D = os.path.join(os.environ.get('XDG_RUNTIME_DIR') or sys.exit('no runtime folder'), 'avela-clip')
MOST, LARGEST, ROOM, SHOWN = 60, 24 << 20, 160 << 20, 1200      # entries, bytes of one, bytes of all, letters in the list
SECRET = ('x-kde-passwordManagerHint', 'application/x-nspasteboard-concealed-type')
PICTURES = {'image/png': 'png', 'image/jpeg': 'jpg', 'image/webp': 'webp', 'image/gif': 'gif', 'image/bmp': 'bmp'}
TEXTS = ('text/plain;charset=utf-8', 'UTF8_STRING', 'text/plain', 'STRING')

def names(): return sorted((n for n in os.listdir(D) if re.fullmatch(r'\d{16,}-[0-9a-f]{16}\.(txt|uris|' + '|'.join(PICTURES.values()) + ')', n)), reverse=True)
def paste(*a):
    """never more than a little over LARGEST, and never waits long for a program that does not answer"""
    try: p = subprocess.Popen(['timeout', '8', 'wl-paste', *a], stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
    except OSError: return None
    with p:
        data = p.stdout.read(LARGEST + 1)
        if len(data) > LARGEST: p.kill(); return data
    return data if p.returncode == 0 else None
def give(name):
    kind = {'txt': 'text/plain;charset=utf-8', 'uris': 'text/uri-list'}.get(name.rsplit('.', 1)[1]) or next(k for k, v in PICTURES.items() if v == name.rsplit('.', 1)[1])
    with open(f'{D}/{name}', 'rb') as f: subprocess.run(['wl-copy', '--type', kind], stdin=f, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=8)
def mark(value=None):
    """was the last thing on the clipboard one that we keep?"""
    p = D + '/last'
    if value is None:
        try: return open(p).read()
        except OSError: return ''
    with open(p, 'w') as f: f.write(value)

def kinds_now(): return (paste('--list-types') or b'').decode(errors='replace').split('\n')
def forget(names_):
    for n in names_:
        try: os.unlink(f'{D}/{n}')
        except OSError: pass

def store():
    if os.environ.get('CLIPBOARD_STATE') == 'sensitive': return mark('-')      # wl-paste saw the same sign as below
    kinds = kinds_now()
    if not any(kinds):      # the program that held it is gone: put its last text or picture back
        last = mark()
        if last in names(): give(last)
        return
    if any(s in kinds for s in SECRET): return mark('-')      # a password: never kept, and nothing comes back after it
    if 'application/x-kde-cutselection' in kinds and (paste('--no-newline', '--type', 'application/x-kde-cutselection') or b'').strip(b'\0 ') == b'1': return mark('-')      # cut files are for one paste
    if 'text/uri-list' in kinds: kind, end = 'text/uri-list', 'uris'
    else:
        kind = next((k for k in TEXTS if k in kinds), None); end = 'txt'
        if not kind:
            kind = next((k for k in PICTURES if k in kinds), None); end = PICTURES.get(kind)
    data = paste('--no-newline', '--type', kind) if kind else None
    if end == 'uris' and data and not re.search(rb'(?m)^file:', data):      # an address of a web page is text
        kind = next((k for k in TEXTS if k in kinds), kind); end = 'txt'; data = paste('--no-newline', '--type', kind)
    if not data or len(data) > LARGEST or end == 'txt' and not data.strip(): return mark('-')
    if kinds_now() != kinds: return mark('-')      # something else was copied meanwhile, maybe a password; it gets a call of its own
    h = hashlib.sha256(data).hexdigest()[:16]
    forget(n for n in names() if h in n)      # copied again: moves to the front
    n = f'{time.time_ns() // 1000:016d}-{h}.{end}'
    with open(f'{D}/{n}', 'wb') as f: f.write(data)
    mark(n)
    room = ROOM
    for i, old in enumerate(names()):
        room -= os.path.getsize(f'{D}/{old}')
        if i >= MOST or room < 0: forget([old])

def screen():
    """the socket of this session, and whether somebody still answers there"""
    p = os.path.join(os.environ['XDG_RUNTIME_DIR'], os.environ.get('WAYLAND_DISPLAY') or 'wayland-0')
    try:
        s = os.stat(p)
        with socket.socket(socket.AF_UNIX) as c: c.connect(p)
        return f'{s.st_ino} {s.st_ctime_ns}'
    except OSError: return ''
def begin():
    """what is left from an earlier login goes"""
    now = screen(); p = D + '/session'
    try: was = open(p).read()
    except OSError: was = ''
    if now != was:
        forget([*names(), 'last'])
        with open(p, 'w') as f: f.write(now)
def with_parent(): ctypes.CDLL(None).prctl(1, 15)      # ends together with the program that started it
def watch():
    with_parent()
    if subprocess.run(['busctl', '--user', 'status', 'org.kde.klipper'], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL).returncode == 0: sys.exit(3)
    locked(begin)
    subprocess.run(['wl-paste', '--watch', sys.executable, '-I', os.path.realpath(__file__), 'store'],
        preexec_fn=with_parent)
    if not screen(): locked(lambda: forget([*names(), 'last']))      # logged out
def locked(do):
    with open(D + '/lock', 'w') as lock: fcntl.flock(lock, fcntl.LOCK_EX); return do()
def clear(which):
    """also from the clipboard itself, when it is there now"""
    if mark() in which: mark('-'); subprocess.run(['wl-copy', '--clear'], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=8)
    forget(which)

def listed():
    from urllib.parse import unquote
    r = []
    for n in names():
        p = f'{D}/{n}'; end = n.rsplit('.', 1)[1]; e = {'id': n, 'kind': 'text', 'text': '', 'file': '', 'more': 0}
        try:
            if end in ('txt', 'uris'):
                with open(p, 'rb') as f: t = f.read(1 << 18).decode(errors='replace')
                if end == 'uris':
                    files = [unquote(x).removeprefix('file://') for x in t.replace('\r', '').split('\n') if x and x[0] != '#']
                    e.update(kind='files', text='\n'.join(x.rstrip('/').rsplit('/', 1)[-1] for x in files)[:SHOWN], more=len(files))
                else: e['text'] = t.strip()[:SHOWN]; e['more'] = t.strip().count('\n') + 1
            else: e.update(kind='picture', file=p)
        except OSError: continue
        r.append(e)
    return r

def main(a):
    os.makedirs(D, mode=0o700, exist_ok=True); os.umask(0o077)
    if a == ['watch']: watch()
    elif a == ['list']: print(json.dumps(listed()))
    elif a == ['store']:
        os.dup2(os.open(os.devnull, os.O_RDONLY), 0)      # wl-paste offers the content here too; left unread it blocks the program that was copied from
        locked(store)
    elif a == ['clear']: locked(lambda: clear(names()))
    elif len(a) == 2 and a[0] == 'pick' and a[1] in names(): locked(lambda: give(a[1]))
    elif len(a) == 2 and a[0] == 'remove' and a[1] in names(): locked(lambda: clear([a[1]]))
    else: sys.exit(__doc__)
main(sys.argv[1:])
