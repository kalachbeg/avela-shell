"""The careful part of the backups: copying, checking, bringing back and clearing away. Used by backup.py.

On the disk:   Avela-Backup/COMPUTER-USER/                 one set, with our marker
                   2026-12-25 17.45/files/...              a complete backup, plain files
                   2026-12-25 17.45/avela-list.jsonl       every file with size, time, rights and check sum
                   2026-12-25 17.45/avela-damaged.jsonl    what a full check found broken in it, if anything
                   2026-12-25 17.45/avela-backup.json      its marker: complete, how much, the check sum of the list
                   unfinished-1a2b3c4d/                    one that was interrupted; it never has a date
A backup gets its date as the very last step, after everything was written out and looked at again.
An unchanged file is a hard link to the one in the backup before, so every folder is whole and only changes take space.
Everything is reached step by step through open folders and never through a link, so nothing outside the set can be touched.
"""
import base64, ctypes, errno, fcntl, hashlib, json, os, re, stat, time, unicodedata, uuid

FOLDER, MARK, LIST, FILES, HURT = 'Avela-Backup', 'avela-backup.json', 'avela-list.jsonl', 'files', 'avela-damaged.jsonl'
DATED = re.compile(r'\d{4}-\d\d-\d\d \d\d\.\d\d(?: \(\d+\))?'); PART = re.compile(r'unfinished-[0-9a-f]{8}'); GOING = re.compile(r'deleting-[0-9a-f]{8}'); PROBE = re.compile(r'probe-[0-9a-f]{8}')
DIR = os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW | os.O_CLOEXEC
BLOCK = 1 << 20
MOST = 1 << 20      # a marker is never larger, or it would not be read any more
libc = ctypes.CDLL(None, use_errno=True)

class Stop(Exception):
    """the whole job ends; the word says why: full, gone, readonly, stopped, strange, unsafe, verify, busy, new, trouble"""
class Odd(Exception):
    """one file cannot be taken; the job goes on and says so"""

def problem(e):
    """an error of the backup disk as a word"""
    return Stop({errno.ENOSPC: 'full', errno.EDQUOT: 'full', errno.EROFS: 'readonly', errno.EACCES: 'readonly', errno.EPERM: 'readonly'}.get(e.errno, 'gone' if e.errno in (errno.EIO, errno.ENODEV, errno.ENXIO, errno.ESTALE, errno.ENOENT, errno.ESHUTDOWN, errno.ENOTCONN, errno.ENOMEDIUM) else 'trouble'), str(e))
def flush(fd):
    """everything written to the disk of fd is really on it when this returns"""
    if libc.syncfs(fd) != 0:
        n = ctypes.get_errno(); raise problem(OSError(n, os.strerror(n)))
def text(b): return os.fsdecode(b)
def raw(t): return os.fsencode(t)
def parts(p):
    """a path inside a backup, checked: no way up, no way out"""
    c = raw(p).split(b'/')
    if not c or any(x in (b'', b'.', b'..') or b'\0' in x for x in c): raise Stop('strange', 'a path in the list')
    return c
def write_small(at, name, data):
    """a small file that is there whole or not at all"""
    tmp = name + '.new'
    fd = os.open(tmp, os.O_WRONLY | os.O_CREAT | os.O_TRUNC | os.O_NOFOLLOW | os.O_CLOEXEC, 0o600, dir_fd=at)
    with os.fdopen(fd, 'w', encoding='utf-8') as f: f.write(data); f.flush(); os.fsync(f.fileno())
    os.rename(tmp, name, src_dir_fd=at, dst_dir_fd=at); os.fsync(at)
def read_mark(at):
    """the marker in this folder, or {}"""
    try: fd = os.open(MARK, os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK | os.O_CLOEXEC, dir_fd=at)
    except OSError: return {}
    with os.fdopen(fd, 'rb') as f:
        if not stat.S_ISREG(os.fstat(f.fileno()).st_mode): return {}
        try: d = json.loads(f.read(MOST))
        except ValueError: return {}
    return d if isinstance(d, dict) and isinstance(d.get('avela'), str) else {}

def write_mark(at, d):
    """writes the marker; what does not fit is left out of the examples of missing files, their number stays"""
    d = dict(d)
    while len(t := json.dumps(d)) > MOST // 4 and d.get('missed'): d['missed'] = d['missed'][:len(d['missed']) // 2]
    if len(t) >= MOST: raise Stop('trouble', 'the marker is too large')
    write_small(at, MARK, t)
def write_hurt(at, d, bad):
    """the damaged files have a file of their own, because there may be very many; the marker has only their number"""
    if bad or d.get('bad'): write_small(at, HURT, ''.join(json.dumps(p) + '\n' for p in bad))
    d['bad'] = len(bad)
def read_hurt(at):
    try: fd = os.open(HURT, os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK | os.O_CLOEXEC, dir_fd=at)
    except OSError: return set()
    with os.fdopen(fd, encoding='utf-8') as f:
        if not stat.S_ISREG(os.fstat(f.fileno()).st_mode): return set()
        try: return {json.loads(l) for l in f}
        except ValueError: return set()

class Tree:
    """files below one open folder, by path; the last folder stays open, because the next file mostly lies there too"""
    def __init__(s, fd): s.top, s.at, s.fd = fd, (), None
    def dir(s, comps):
        comps = tuple(comps)
        if s.fd is not None and comps == s.at: return s.fd
        fd = os.dup(s.top)
        try:
            for c in comps: n = os.open(c, DIR, dir_fd=fd); os.close(fd); fd = n
        except OSError: os.close(fd); raise
        s.shut(); s.at, s.fd = comps, fd; return fd
    def shut(s):
        if s.fd is not None: os.close(s.fd)
        s.fd = None; s.at = ()

# ---- names the disk cannot hold (exFAT, NTFS)
BAD = re.compile(rb'[<>:"|?*\\%\x00-\x1f\x7f]'); TAKEN = re.compile(rb'(?i)(con|prn|aux|nul|com\d|lpt\d)(\..*)?')
def plain_name(name, used):
    """a name that every disk takes; used: the names already in this folder, as such a disk compares them"""
    n = b''.join(c.encode('utf-8') if not 0xdc80 <= ord(c) <= 0xdcff else b'%%%02X' % (ord(c) - 0xdc00) for c in name.decode('utf-8', 'surrogateescape'))
    n = BAD.sub(lambda m: b'%%%02X' % m[0][0], n)
    if n[-1:] in b'. ' and n: n = n[:-1] + b'%%%02X' % n[-1]
    if TAKEN.fullmatch(n): n = b'%' + n
    short = lambda b, k: b.decode()[:k].encode()
    if len(n) > 240: n = short(n, 60) + b'%~' + hashlib.sha256(name).hexdigest()[:16].encode()
    fold = lambda b: unicodedata.normalize('NFC', b.decode()).casefold(); out, i = n, 1
    while fold(out) in used: i += 1; out = n + b'%%~%d' % i
    used.add(fold(out)); return out

def probe(setfd):
    """what this disk can do, tried out in a folder of our own"""
    name = 'probe-' + uuid.uuid4().hex[:8]; able = {}; made = []
    try:
        os.mkdir(name, 0o700, dir_fd=setfd); at = os.open(name, DIR, dir_fd=setfd)
        try:
            def new(n): os.close(os.open(n, os.O_WRONLY | os.O_CREAT | os.O_EXCL | os.O_CLOEXEC, 0o600, dir_fd=at)); made.append(n)
            def ok(f):
                try: return bool(f())
                except (OSError, ValueError): return False
            new(b'a')
            def link(): os.link(b'a', b'l', src_dir_fd=at, dst_dir_fd=at, follow_symlinks=False); made.append(b'l'); return os.stat(b'l', dir_fd=at).st_ino == os.stat(b'a', dir_fd=at).st_ino and os.stat(b'a', dir_fd=at).st_nlink == 2
            def names():
                for n in (b'q:?"<>|*\\', b'dot.', b'\xff\xfe', b'line\nbreak', b'n' * 255): new(n)
                return set(os.listdir(at)) >= {text(b'q:?"<>|*\\'), text(b'dot.'), text(b'\xff\xfe'), 'line\nbreak', 'n' * 255}
            def case(): new(b'A'); return True
            able = {'links': ok(link), 'names': ok(names), 'case': ok(case)}
        finally:
            for n in made: os.unlink(n, dir_fd=at)
            os.close(at); os.rmdir(name, dir_fd=setfd)
    except OSError as e: raise problem(e)
    return able

# ---- the only place where anything is deleted
class Set:
    """an open set on the disk. dev and mark are looked at again before every deletion"""
    def __init__(s, base, name, new=None):
        """base: the mounted disk or folder; name: of the set. new: the marker to write when it is not there yet"""
        s.base, s.name = base, name; top = os.open(base, os.O_RDONLY | os.O_DIRECTORY | os.O_CLOEXEC); fd = None
        try:
            for c in (FOLDER, name):
                if '/' in c or c in ('', '.', '..'): raise Stop('strange', 'the name of the set')
                if new is not None:
                    try: os.mkdir(c, 0o700, dir_fd=top)
                    except FileExistsError: pass
                try: fd = os.open(c, DIR, dir_fd=top)
                except OSError as e: raise Stop('strange' if e.errno in (errno.ENOTDIR, errno.ELOOP) else 'new' if e.errno == errno.ENOENT else problem(e).args[0], c)
                os.close(top); top = fd
            s.fd = fd; s.dev = os.fstat(fd).st_dev; s.mark = read_mark(fd)
            if not s.mark and new is not None:
                if os.listdir(fd): raise Stop('strange', 'there are other files in ' + name)
                s.mark = {'avela': 'set', 'v': 1, 'id': uuid.uuid4().hex, **new, 'made': int(time.time())}; write_mark(fd, s.mark)
            if s.mark.get('avela') != 'set' or not re.fullmatch(r'[0-9a-f]{32}', str(s.mark.get('id'))): raise Stop('strange', 'no marker in ' + name)
            if new is not None and s.mark.get('owner') != new.get('owner'): raise Stop('strange', name + ' belongs to another computer')
        except BaseException:
            os.close(top); raise
    def lock(s):
        try: fcntl.flock(s.fd, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except OSError as e:
            if e.errno in (errno.EAGAIN, errno.EACCES): raise Stop('busy')
    def shut(s): os.close(s.fd)
    def open(s, name):
        """a backup of this set: (folder, marker)"""
        fd = os.open(name, DIR, dir_fd=s.fd); m = read_mark(fd)
        if os.fstat(fd).st_dev != s.dev or m.get('avela') != 'backup' or m.get('set') != s.mark['id']: os.close(fd); raise Stop('strange', name)
        return fd, m
    def all(s):
        """the complete ones, oldest first"""
        r = []
        for n in os.listdir(s.fd):
            if not DATED.fullmatch(n): continue
            try: fd, m = s.open(n)
            except (OSError, Stop): continue
            os.close(fd)
            if m.get('state') == 'complete' and isinstance(m.get('no'), int) and isinstance(m.get('when'), int): r.append({**m, 'name': n})
        return sorted(r, key=lambda m: m['no'])
    def parts(s):
        r = []
        for n in os.listdir(s.fd):
            if PART.fullmatch(n):
                try: fd, m = s.open(n)
                except (OSError, Stop): continue
                os.close(fd); r.append((m.get('made', 0), n))
        return [n for _, n in sorted(r, reverse=True)]
    def remove(s, name, stop=lambda: None):
        """deletes one of our own backups. First all of it is looked through, then it loses its name, and its marker goes last."""
        if not (DATED.fullmatch(name) or PART.fullmatch(name) or GOING.fullmatch(name)): raise Stop('unsafe', name)
        here = os.stat(FOLDER + '/' + s.name, dir_fd=(top := os.open(s.base, os.O_RDONLY | os.O_DIRECTORY | os.O_CLOEXEC)), follow_symlinks=False); os.close(top); mine = os.fstat(s.fd)
        if (here.st_dev, here.st_ino) != (mine.st_dev, mine.st_ino) or not stat.S_ISDIR(here.st_mode): raise Stop('unsafe', 'the set has moved')
        if read_mark(s.fd).get('id') != s.mark['id']: raise Stop('unsafe', 'the marker of the set')
        try: fd, m = s.open(name)
        except OSError: raise Stop('unsafe', name)
        except Stop: raise Stop('unsafe', name)
        try:
            if DATED.fullmatch(name):
                whole = s.all()
                if m.get('state') == 'complete' and (not whole or whole[-1]['name'] == name): raise Stop('unsafe', 'the newest backup stays')
            known = {MARK, MARK + '.new', LIST, FILES, HURT, HURT + '.new'}
            if set(os.listdir(fd)) - known: raise Stop('unsafe', 'other files in ' + name)
            n = s.look(fd)
            if DATED.fullmatch(name):      # what somebody else put in there is not ours to delete
                try: mine = s.known(fd, m)
                except (OSError, Stop): raise Stop('unsafe', 'the list of ' + name)
                if n - len(os.listdir(fd)) != mine: raise Stop('unsafe', 'other files in ' + name)
            ino = os.fstat(fd).st_ino
            if not GOING.fullmatch(name):
                gone = 'deleting-' + uuid.uuid4().hex[:8]; os.rename(name, gone, src_dir_fd=s.fd, dst_dir_fd=s.fd); os.fsync(s.fd); name = gone
                if os.stat(name, dir_fd=s.fd, follow_symlinks=False).st_ino != ino: raise Stop('unsafe', 'it was exchanged')
            if FILES in os.listdir(fd): wipe(fd, raw(FILES), s.dev, stop)
            for n in (LIST, HURT, HURT + '.new', MARK + '.new'):
                try: os.unlink(n, dir_fd=fd)
                except FileNotFoundError: pass
            os.fsync(fd); os.unlink(MARK, dir_fd=fd)
        finally: os.close(fd)
        os.rmdir(name, dir_fd=s.fd); os.fsync(s.fd)
    def known(s, fd, m):
        """how many of the things in the list are there, as they were put there. Every path is in the list once: when there are as many things as this, all of them are ours"""
        n = 0; t = Tree(os.open(FILES, DIR, dir_fd=fd))
        try:
            for d in entries(fd, m if m.get('state') == 'complete' else None):
                if d['t'] == '!' or d.get('v'): continue
                p = stored(d)
                try: o = os.stat(p[-1], dir_fd=t.dir(p[:-1]), follow_symlinks=False)
                except (FileNotFoundError, NotADirectoryError): continue
                n += stat.S_ISDIR(o.st_mode) if d['t'] == 'd' else stat.S_ISLNK(o.st_mode) if d['t'] == 'l' else stat.S_ISREG(o.st_mode) and o.st_size == d['s']
        finally: t.shut(); os.close(t.top)
        return n
    def look(s, fd):
        """nothing in there may be another disk; returns how many things there are"""
        n = 0; stack = [(os.dup(fd), None)]
        try:
            while stack:
                at, todo = stack[-1]
                if todo is None:
                    if os.fstat(at).st_dev != s.dev: raise Stop('unsafe', 'another disk inside')
                    todo = []
                    with os.scandir(at) as l:
                        for e in l:
                            n += 1
                            if e.is_dir(follow_symlinks=False): todo.append(e.name)
                    stack[-1] = (at, todo)
                if todo: stack.append((os.open(todo.pop(), DIR, dir_fd=at), None)); continue
                stack.pop(); os.close(at)
        finally:
            for x, _ in stack: os.close(x)
        return n
def wipe(up, name, dev, stop=lambda: None):
    """deletes a folder of ours from below: never through a link, never onto another disk. Set.remove and restore make sure before that it is ours"""
    stack = [(os.open(name, DIR, dir_fd=up), name, None)]
    try:
        while stack:
            fd, n, todo = stack[-1]
            if todo is None:
                if os.fstat(fd).st_dev != dev: raise Stop('unsafe', 'another disk inside')
                todo = []
                for x in map(raw, os.listdir(fd)):
                    if stat.S_ISDIR(os.stat(x, dir_fd=fd, follow_symlinks=False).st_mode): todo.append(x)
                    else: os.unlink(x, dir_fd=fd)
                stack[-1] = (fd, n, todo); stop()
            if todo: x = todo.pop(); stack.append((os.open(x, DIR, dir_fd=fd), x, None)); continue
            stack.pop(); os.close(fd); os.rmdir(n, dir_fd=stack[-1][0] if stack else up)
    finally:
        for fd, _, _ in stack: os.close(fd)

# ---- reading the personal folder
def rule(p):
    """'.cache', '*/node_modules' or '**/name' as a test for a path"""
    c = [('(?:[^/]+/)*' if x == '**' else re.escape(x).replace(r'\*', '[^/]*') + '/') for x in p.strip('/').split('/') if x]
    return ''.join(c)[:-1] if c and not c[-1].startswith('(?:') else ''
def leaves_out(rules):
    r = [x for x in map(rule, rules) if x]; m = re.compile('|'.join(f'(?:{x})' for x in r).encode('utf-8', 'surrogateescape'), re.S) if r else None
    return lambda path: bool(m and m.fullmatch(path))
def mounts():
    """mount point -> (device, file system, source)"""
    r = {}
    with open('/proc/self/mountinfo', 'rb') as f:
        for l in f:
            a, _, b = l.rstrip(b'\n').partition(b' - '); a, b = a.split(b' '), b.split(b' ')
            r[re.sub(rb'\\(\d{3})', lambda m: bytes([int(m[1], 8)]), a[4])] = (a[2].decode(), b[0].decode(), text(re.sub(rb'\\(\d{3})', lambda m: bytes([int(m[1], 8)]), b[1])))
    return r

def walk(home, out, skip_dev=()):
    """(components, folder, name, lstat, word) of everything in there, folders before what is in them, always in the same order.
    word: '' or why it is left out. skip_dev: (device, inode) of the folder with the backups themselves."""
    top = os.open(home, os.O_RDONLY | os.O_DIRECTORY | os.O_CLOEXEC); base = os.path.realpath(raw(home)); other = set(mounts())
    stack = [(top, (), None)]
    try:
        while stack:
            fd, at, names = stack[-1]
            if names is None:
                try: names = sorted(map(raw, os.listdir(fd)), reverse=True)
                except OSError as e:
                    if not at: raise Stop('trouble', 'the personal folder')
                    yield at, None, None, None, 'unread'; names = []
                stack[-1] = (fd, at, names)
            if not names: stack.pop(); os.close(fd); continue
            n = names.pop(); path = at + (n,); joined = b'/'.join(path)
            if out(joined): yield path, fd, n, None, 'out'; continue
            try: st = os.stat(n, dir_fd=fd, follow_symlinks=False)
            except FileNotFoundError: continue
            except OSError: yield path, fd, n, None, 'unread'; continue
            if not stat.S_ISDIR(st.st_mode):
                yield path, fd, n, st, '' if stat.S_ISREG(st.st_mode) or stat.S_ISLNK(st.st_mode) else 'special'; continue
            if (st.st_dev, st.st_ino) in skip_dev: yield path, fd, n, st, 'out'; continue
            if base + b'/' + joined in other: yield path, fd, n, st, 'disk'; continue
            if n == b'.snapshots' and st.st_ino == 256: yield path, fd, n, st, 'disk'; continue
            try: sub = os.open(n, DIR, dir_fd=fd)
            except FileNotFoundError: continue
            except OSError: yield path, fd, n, st, 'unread'; continue
            yield path, fd, n, st, ''
            stack.append((sub, path, None))
    finally:
        for fd, _, _ in stack: os.close(fd)

# ---- the list
class Listed:
    """reads a list in step with the walk: both are in the same order. trusted: the entry was on the disk for sure when the computer stopped"""
    def __init__(s, bfd, mark=None):
        s.fd, s.files, s.bad = bfd, None, set(); s.f = None; s.now = None; s.done = False; s.safe = 0; s.no = 0; s.whole = bool(mark and mark.get('state') == 'complete'); h = hashlib.sha256()
        try: s.files = Tree(os.open(FILES, DIR, dir_fd=bfd)); s.f = open(os.open(LIST, os.O_RDONLY | os.O_NOFOLLOW | os.O_CLOEXEC, dir_fd=bfd), 'rb')
        except OSError: s.done = True; return
        for i, l in enumerate(s.f):
            h.update(l)
            if l == b'{"ok":1}\n': s.safe = i
        s.f.seek(0); s.done = s.whole and h.hexdigest() != mark.get('list')      # a damaged list is no help: everything is copied anew
    def next(s):
        while not s.done:
            l = s.f.readline(); s.no += 1
            try: d = json.loads(l) if l.endswith(b'\n') else None
            except ValueError: d = None
            if not isinstance(d, dict): s.done = True; break      # the line that was being written
            if 'p' in d and d.get('t') in ('d', 'f', 'l'): s.now = (tuple(parts(d['p'])), d, s.whole or s.no <= s.safe); return
        s.now = None
    def find(s, path):
        if s.now is None: s.next()
        while s.now and s.now[0] < path: s.next()
        return (s.now[1], s.now[2]) if s.now and s.now[0] == path else (None, False)
    def shut(s):
        if s.f: s.f.close()
        if s.files: s.files.shut(); os.close(s.files.top)
def entries(bfd, mark=None):
    """every entry of a list; mark: the marker of a complete backup, whose check sum must fit"""
    h = hashlib.sha256(); n = 0
    with os.fdopen(os.open(LIST, os.O_RDONLY | os.O_NOFOLLOW | os.O_CLOEXEC, dir_fd=bfd), 'rb') as f:
        if mark:
            for b in iter(lambda: f.read(BLOCK), b''): h.update(b)
            if h.hexdigest() != mark.get('list'): raise Stop('verify', 'the list is damaged')
            f.seek(0)
        for l in f:
            try: d = json.loads(l)
            except ValueError: raise Stop('verify', 'the list is damaged')
            if 'p' in d: parts(d['p']); yield d
def stored(d): return parts(d.get('k') or d['p'])

def along(tell, n):
    """a large file moves the bar too"""
    def f(k): nonlocal n; n += k; tell(bytes=n)
    return f
def pump(src, dst, stop, moved=None):
    """copies an open file, keeps its holes, returns (bytes, check sum). dst None: only the sum"""
    h = hashlib.sha256(); pos = 0; end = os.fstat(src).st_size; zero = bytes(BLOCK)
    while True:
        stop()
        if pos >= end: break      # what is added meanwhile is for the next turn
        try: hole = os.lseek(src, pos, os.SEEK_DATA)
        except OSError as e: hole = end if e.errno == errno.ENXIO else pos
        hole = min(hole, end)
        while pos < hole: n = min(BLOCK, hole - pos); h.update(zero[:n]); pos += n; stop(); moved and moved(n)
        if pos >= end: break
        try: b = os.pread(src, min(BLOCK, end - pos), pos)
        except OSError as e: raise Odd('unread' if e.errno != errno.EIO else 'broken')
        if not b: break
        h.update(b)
        if dst is not None:
            v = memoryview(b); at = pos
            while v:
                try: w = os.pwrite(dst, v, at)
                except OSError as e:
                    if e.errno == errno.EFBIG: raise Odd('big')
                    raise problem(e)
                v = v[w:]; at += w
        pos += len(b); moved and moved(len(b))
    if dst is not None:
        try: os.ftruncate(dst, pos)
        except OSError as e:
            if e.errno == errno.EFBIG: raise Odd('big')
            raise problem(e)
    return pos, h.hexdigest()

def extras(fd):
    """the user's own notes on a file (tags, comments)"""
    r = {}; room = 65536
    try:
        for k in os.listxattr(fd):
            if k.startswith('user.'):
                v = os.getxattr(fd, k); room -= len(v)
                if room >= 0: r[k] = base64.b64encode(v).decode()
    except OSError: pass
    return r

def make(sett, home, rules, tell, stop, full=False, ours=(), id=None):
    """one backup from the first look to its date. tell(**progress), stop() raises Stop('stopped').
    rules: what stays out; ours: files of our own that nobody misses; id: the number of the new one"""
    sett.lock(); able = probe(sett.fd); out = leaves_out(rules); ours = leaves_out(ours); mark = sett.mark
    for n in os.listdir(sett.fd):      # what an earlier clearing left half done
        if GOING.fullmatch(n):
            try: sett.remove(n, stop)
            except Stop as e:
                if e.args[0] != 'unsafe': raise
        elif PROBE.fullmatch(n): clear_probe(sett, n)
    for n in os.listdir(sett.fd):      # stopped while it was only just begun or just gone: nothing in it
        if GOING.fullmatch(n) or PART.fullmatch(n):
            try:
                fd = os.open(n, DIR, dir_fd=sett.fd)
                try:
                    if os.listdir(fd) == [MARK + '.new']: os.unlink(MARK + '.new', dir_fd=fd)
                finally: os.close(fd)
                os.rmdir(n, dir_fd=sett.fd)
            except OSError: pass
    whole = sett.all(); last = whole[-1] if whole else None; olds = sett.parts(); st = os.fstat(sett.fd); box = os.stat(os.path.join(sett.base, FOLDER)); mine = {(st.st_dev, st.st_ino), (box.st_dev, box.st_ino)}
    # how much is there, and does it fit
    tell(phase='count'); files = size = need = 0; seen = None
    if last: fd, m = sett.open(last['name']); seen = Listed(fd, m)
    for path, _, _, s, word in walk(home, out, mine):
        stop()
        if word or not stat.S_ISREG(s.st_mode): continue
        files += 1; size += s.st_size; d = seen.find(path)[0] if seen and able['links'] else None
        if not d or d.get('t') != 'f' or d['s'] != s.st_size or d['n'] != s.st_mtime_ns: need += (min(s.st_size, s.st_blocks * 512 or s.st_size) if able['names'] else s.st_size) + 4096      # simple disks keep no holes
        if files % 500 == 0: tell(files=files, bytes=size)
    if seen: seen.shut(); os.close(fd)
    v = os.fstatvfs(sett.fd); had = 0
    for n in olds:
        fd, _ = sett.open(n)
        try:
            for d in entries(fd): had += d['s'] if d['t'] == 'f' else 0
        except (OSError, Stop): pass      # up to where it was interrupted
        os.close(fd)
    if max(0, need - had) + (64 << 20) > v.f_bavail * v.f_frsize: raise Stop('full', str(max(0, need - had) + (64 << 20)))
    tell(phase='copy', files=0, bytes=0, all_files=files, all_bytes=size)
    # a new unfinished one; the older ones are read along, newest first, then the last complete one
    name = 'unfinished-' + uuid.uuid4().hex[:8]; now = int(time.time()); me = {'avela': 'backup', 'v': 1, 'set': mark['id'], 'id': id or uuid.uuid4().hex, 'made': now, 'state': 'unfinished'}
    sources = []; bfd = None
    try:
        for n in [*olds, *([last['name']] if last else [])]:
            fd, m = sett.open(n); l = Listed(fd, m); l.part = n in olds; sources.append(l)
            l.bad = read_hurt(fd)
        try:
            os.mkdir(name, 0o700, dir_fd=sett.fd); bfd = os.open(name, DIR, dir_fd=sett.fd); write_mark(bfd, me); os.mkdir(FILES, 0o700, dir_fd=bfd); ffd = os.open(FILES, DIR, dir_fd=bfd)
        except OSError as e: raise problem(e)
        count = copy(home, out, ours, mine, ffd, bfd, able, sources, tell, stop)
        tell(phase='check', files=0, bytes=0); flush(bfd)
        bad = check(bfd, None, tell, stop, full, count); os.close(ffd)
        if bad: write_hurt(bfd, me, bad); write_mark(bfd, me); raise Stop('verify', bad[0])      # the next one must not take these again
        h = hashlib.sha256()
        with os.fdopen(os.open(LIST, os.O_RDONLY | os.O_NOFOLLOW | os.O_CLOEXEC, dir_fd=bfd), 'rb') as f:
            for b in iter(lambda: f.read(BLOCK), b''): h.update(b)
        stop(); when = int(time.time())
        me.update(state='complete', when=when, no=(last['no'] if last else 0) + 1, list=h.hexdigest(), able=able, checked=when if full else 0, home=text(raw(home)), **count)
        write_mark(bfd, me); flush(bfd)
        stamp = time.strftime('%Y-%m-%d %H.%M', time.localtime(when)); date, i = stamp, 1; there = set(os.listdir(sett.fd))
        while date in there: i += 1; date = f'{stamp} ({i})'
        os.rename(name, date, src_dir_fd=sett.fd, dst_dir_fd=sett.fd); os.fsync(sett.fd)
    except OSError as e: raise problem(e)
    finally:
        for l in sources: l.shut(); os.close(l.fd)
        if bfd is not None: os.close(bfd)
    for n in olds:
        try: sett.remove(n)
        except (OSError, Stop): pass      # the new one is complete all the same; the next backup tries again
    return {**me, 'name': date}

def clear_probe(sett, name):
    """left behind when the computer stopped during the trial; only empty files of ours are in it"""
    try:
        at = os.open(name, DIR, dir_fd=sett.fd)
        try:
            if os.fstat(at).st_dev == sett.dev:
                for n in os.listdir(at):
                    s = os.stat(raw(n), dir_fd=at, follow_symlinks=False)
                    if stat.S_ISREG(s.st_mode) and s.st_size == 0: os.unlink(raw(n), dir_fd=at)
        finally: os.close(at)
        os.rmdir(name, dir_fd=sett.fd)
    except OSError: pass

YOUNG = 90 * 10**9      # a program that writes through memory changes a file again without a new stamp until the system has written it out, about half a minute
def copy(home, out, ours, mine, ffd, bfd, able, sources, tell, stop):
    c = dict(files=0, bytes=0, dirs=0, links=0, fresh=0, fresh_bytes=0, unread=0, special=0, disks=0, changed=0, big=0, out=0); missed = []
    dst = Tree(ffd); hard = {}; easy = able['names'] and able['case']; at_names = {(): set()}; at_dirs = {(): ()}; wait = [0, time.monotonic()]
    log = os.fdopen(os.open(LIST, os.O_WRONLY | os.O_CREAT | os.O_EXCL | os.O_CLOEXEC, 0o600, dir_fd=bfd), 'w', encoding='utf-8')
    def note(d): log.write(json.dumps(d, separators=(',', ':')) + '\n')
    def rest(force=False):
        """from time to time everything is written out, so that an interrupted backup can go on from there"""
        if not force and wait[0] < 512 << 20 and time.monotonic() - wait[1] < 20: return
        log.flush(); flush(bfd); log.write('{"ok":1}\n'); log.flush(); os.fsync(log.fileno()); wait[:] = [0, time.monotonic()]
    def miss(path, word):
        if word == 'out':      # by the rules: in the list, so that it is known when files are brought back
            if not ours(b'/'.join(path)): note({'p': text(b'/'.join(path)), 't': '!', 'e': word}); c['out'] += 1
            return
        c[{'special': 'special', 'disk': 'disks', 'big': 'big'}.get(word, 'unread')] += 1; note({'p': text(b'/'.join(path)), 't': '!', 'e': word})
        if word != 'special' and len(missed) < 100: missed.append([text(b'/'.join(path)), word])
    try:
        for path, fd, n, st, word in walk(home, out, mine):
            stop()
            if word:
                miss(path or (b'.',), word); continue
            if not easy:      # forget the folders that are done
                for k in [k for k in at_dirs if k and path[:len(k)] != k]: del at_dirs[k]; at_names.pop(k, None)
            up = at_dirs[path[:-1]] if not easy else path[:-1]
            sn = n if easy else plain_name(n, at_names[path[:-1]]); sp = up + (sn,)
            e = {'p': text(b'/'.join(path)), 'm': stat.S_IMODE(st.st_mode) & 0o777, 'n': st.st_mtime_ns}
            if sp != path: e['k'] = text(b'/'.join(sp))
            to = dst.dir(up)
            if stat.S_ISDIR(st.st_mode):
                os.mkdir(sn, 0o700, dir_fd=to); c['dirs'] += 1
                if not easy: at_dirs[path] = sp; at_names[path] = set()
                note({**e, 't': 'd'}); continue
            if stat.S_ISLNK(st.st_mode):
                try: e['l'] = text(os.readlink(n, dir_fd=fd))
                except OSError: miss(path, 'unread'); continue
                try: os.symlink(raw(e['l']), sn, dir_fd=to)
                except OSError as x:
                    if problem(x).args[0] in ('full', 'gone'): raise
                    e['v'] = 1      # this disk has no links: it is only in the list
                c['links'] += 1; note({**e, 't': 'l'}); continue
            e.update(t='f', s=st.st_size, c=st.st_ctime_ns); tell(now=e['p'])
            twin = hard.get((st.st_dev, st.st_ino)) if st.st_nlink > 1 else None
            try:
                if twin and able['links'] and same_link(dst, twin, to, sn): e.update({k: twin[k] for k in ('s', 'h', 'x', 'n') if k in twin}); e['='] = twin['p']
                elif not reuse(path, fd, n, st, e, sources, to, sn, able, stop):
                    new_file(fd, n, e, to, sn, stop, c, tell); c['fresh'] += 1; c['fresh_bytes'] += e['s']; wait[0] += e['s']
            except Odd as x:
                try: os.unlink(sn, dir_fd=to)
                except FileNotFoundError: pass
                if x.args[0] != 'away': miss(path, x.args[0])
                continue
            if st.st_nlink > 1 and not twin: hard[(st.st_dev, st.st_ino)] = e
            if max(e['n'], e['c']) > time.time_ns() - YOUNG: e['y'] = 1
            c['files'] += 1; c['bytes'] += e['s']; note(e); tell(files=c['files'], bytes=c['bytes'], fresh=c['fresh_bytes']); rest()
        rest(True)
    except OSError as x: raise problem(x)
    finally:
        try: log.close()
        except OSError: pass
        dst.shut()
    return {**c, 'missed': missed}

def same_link(dst, twin, to, sn):
    try: p = stored(twin); x = Tree(dst.top); os.link(p[-1], sn, src_dir_fd=x.dir(p[:-1]), dst_dir_fd=to, follow_symlinks=False); x.shut(); return True
    except OSError as e:
        x.shut()
        if e.errno in (errno.EMLINK, errno.EPERM, errno.ENOENT): return False
        raise
def digest(name, at, stop, fresh=False, moved=None):
    try: f = os.open(name, os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK | os.O_CLOEXEC, dir_fd=at)
    except OSError as e: raise Odd('unread' if e.errno != errno.ENOENT else 'away')
    try:
        if not stat.S_ISREG(os.fstat(f).st_mode): raise Odd('special')
        if fresh: os.posix_fadvise(f, 0, 0, os.POSIX_FADV_DONTNEED)      # from the disk, not from memory
        a = os.fstat(f); size, h = pump(f, None, stop, moved); b = os.fstat(f)
        return size, h, (a.st_mtime_ns, a.st_ctime_ns, a.st_size) == (b.st_mtime_ns, b.st_ctime_ns, b.st_size), extras(f)
    finally: os.close(f)
def reuse(path, fd, n, st, e, sources, to, sn, able, stop):
    """the same file in an earlier backup? Then a link to it is enough"""
    for l in sources:
        d, sure = l.find(path)
        if not d or d['t'] != 'f' or d.get('s') != st.st_size or d.get('n') != st.st_mtime_ns or d.get('w') or d['p'] in l.bad: continue
        if not able['links'] and not l.part: continue
        try: p = stored(d); at = l.files.dir(p[:-1]); o = os.stat(p[-1], dir_fd=at, follow_symlinks=False)
        except OSError: continue
        if not stat.S_ISREG(o.st_mode) or o.st_size != d['s']: continue
        if not sure:
            try:
                if digest(p[-1], at, stop, True)[1] != d['h']: continue
            except Odd: continue
        if d.get('c') != st.st_ctime_ns or d.get('y'):      # moved, restored, touched or still warm when it was copied: only the content tells
            size, h, still, x = digest(n, fd, stop)
            if not still or h != d['h']: continue
            d = {**d, 'x': x}
        try:
            if able['links']: os.link(p[-1], sn, src_dir_fd=at, dst_dir_fd=to, follow_symlinks=False)
            else: os.rename(p[-1], sn, src_dir_fd=at, dst_dir_fd=to)
        except OSError as x:
            if problem(x).args[0] in ('full',) or x.errno in (errno.EIO, errno.ENODEV): raise
            continue
        e['h'] = d['h']
        if d.get('x'): e['x'] = d['x']
        return True
    return False
def new_file(fd, n, e, to, sn, stop, c, tell):
    try: src = os.open(n, os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK | os.O_CLOEXEC, dir_fd=fd)
    except OSError as x: raise Odd('away' if x.errno in (errno.ENOENT, errno.ELOOP) else 'unread')
    try:
        if not stat.S_ISREG(os.fstat(src).st_mode): raise Odd('special')
        try: dst = os.open(sn, os.O_RDWR | os.O_CREAT | os.O_EXCL | os.O_NOFOLLOW | os.O_CLOEXEC, 0o600, dir_fd=to)
        except OSError as x: raise problem(x)
        try:
            for turn in range(3):
                a = os.fstat(src); os.ftruncate(dst, 0); size, h = pump(src, dst, stop, along(tell, c['bytes'])); b = os.fstat(src)
                if (a.st_mtime_ns, a.st_ctime_ns, a.st_size) == (b.st_mtime_ns, b.st_ctime_ns, b.st_size) and size == a.st_size: break
            else: e['w'] = 1; c['changed'] += 1      # it is being written all the time
            e.update(s=size, h=h, n=b.st_mtime_ns, c=b.st_ctime_ns); x = extras(src)
            if x: e['x'] = x
            try: os.fchmod(dst, e['m'] & 0o555 | 0o400)      # nobody changes a backup by mistake
            except OSError: pass
            try: os.utime(dst, ns=(b.st_mtime_ns, b.st_mtime_ns))
            except (OSError, OverflowError): pass
        finally: os.close(dst)
    finally: os.close(src)

def check(bfd, mark, tell, stop, full, count=None):
    """looks at every file that should be there; full: also reads it. Returns the damaged ones"""
    bad = []; n = size = 0; t = Tree(os.open(FILES, DIR, dir_fd=bfd))
    try:
        for d in entries(bfd, mark):
            stop()
            if d['t'] == '!' or d.get('v'): continue
            p = stored(d); ok = False
            try:
                at = t.dir(p[:-1]); o = os.stat(p[-1], dir_fd=at, follow_symlinks=False)
                if d['t'] == 'd': ok = stat.S_ISDIR(o.st_mode)
                elif d['t'] == 'l': ok = stat.S_ISLNK(o.st_mode) and os.readlink(p[-1], dir_fd=at) == raw(d['l'])
                else: ok = stat.S_ISREG(o.st_mode) and o.st_size == d['s'] and (not full or digest(p[-1], at, stop, True, along(tell, size))[1] == d['h'])
            except (OSError, Odd) as e:
                if isinstance(e, OSError) and problem(e).args[0] == 'gone' and e.errno != errno.ENOENT and e.errno != errno.EIO: raise problem(e)
            if d['t'] == 'f': n += 1; size += d['s']; tell(files=n, bytes=size)
            if not ok: bad.append(d['p'])
    finally: t.shut(); os.close(t.top)
    want = count or mark
    if (n, size) != (want['files'], want['bytes']): raise Stop('verify', 'the numbers differ')
    return bad

def thin(whole, now):
    """which ones go: all of the last week stay, then one a week for two months, then one a month. The last three always stay.
    A date far after the one before is not believed until another backup, most of a day later, agrees"""
    if len(whole) < 4 or whole[-1]['when'] > now + 86400 or any(a['when'] > b['when'] for a, b in zip(whole, whole[1:])): return []      # a clock that was wrong decides nothing
    t = [m['when'] for m in whole]; gaps = [b - a for a, b in zip(t, t[1:])]
    for i in range(len(gaps) - 1, -1, -1):
        if t[-1] - t[i + 1] >= 20 * 3600: break
        usual = sorted(gaps[max(0, i - 10):i]) or [0]
        if gaps[i] > max(8 * 86400, 3 * usual[len(usual) // 2]): return []
    stay = {m['name'] for m in whole[-3:]}; slot = {}
    for m in whole:
        age = now - m['when']; t = time.localtime(m['when'])
        if age <= 7 * 86400: stay.add(m['name'])
        else: slot.setdefault(('w', (m['when'] + 3 * 86400) // (7 * 86400)) if age <= 61 * 86400 else ('m', t.tm_year, t.tm_mon), m['name'])      # the first of each week or month
    return [m['name'] for m in whole if m['name'] not in stay and m['name'] not in slot.values()]

# ---- bringing back
def noreplace(at, a, b):
    """renames, but never over something"""
    if libc.renameat2(at, a, at, b, 1) == 0: return
    n = ctypes.get_errno()
    if n not in (errno.EINVAL, errno.ENOSYS): raise OSError(n, os.strerror(n))
    try: os.stat(b, dir_fd=at, follow_symlinks=False)
    except FileNotFoundError: os.rename(a, b, src_dir_fd=at, dst_dir_fd=at); return
    raise FileExistsError(errno.EEXIST, 'there already')
def free_name(at, name, words):
    """'letter (backup 2026-12-25 17.45).txt', with a number when that is taken"""
    stem, ext = os.path.splitext(name) if not name.startswith(b'.') else (name, b''); i = 1
    while True:
        tail = b' (' + words.encode() + (b' %d' % i if i > 1 else b'') + b')' + ext[:40]; s = stem
        while len(s) + len(tail) > 250: s = s[:-1]
        n = s.decode('utf-8', 'ignore').encode() + tail if len(s) != len(stem) else s + tail
        try: os.stat(n, dir_fd=at, follow_symlinks=False)
        except FileNotFoundError: return n
        i += 1

def restore(bfd, mark, home, wanted, replace, words, tell, stop):
    """brings the wanted paths back into home. Beside what is there now, or in its place; then the present one gets another name and stays.
    Each one is built under a temporary name and checked before it takes its place. What the backup does not hold is named, and what lacks something only goes beside.
    Returns {'done': [[path, new place, name of the present one]], 'bad': [[path, why]], 'left': [[path, why]], 'left_count': n}"""
    wanted = sorted({tuple(parts(p)) for p in wanted}); wanted = [w for i, w in enumerate(wanted) if not any(w[:len(o)] == o for o in wanted[:i])]
    total = [0, 0]; have = {}; left = []; lacks = {}
    for d in entries(bfd, mark):
        p = tuple(parts(d['p'])); w = next((w for w in wanted if p[:len(w)] == w), None)
        if w and d['t'] == '!':
            lacks[w] = lacks.get(w, 0) + 1
            if len(left) < 100: left.append([d['p'], d.get('e', '')])
        elif w:
            have.setdefault(w, []).append(p == w)
            if d['t'] == 'f': total[0] += 1; total[1] += d['s']
    done, bad = [], [[text(b'/'.join(w)), 'missing'] for w in wanted if True not in have.get(w, [])]
    tell(phase='restore', files=0, bytes=0, all_files=total[0], all_bytes=total[1])
    v = os.statvfs(home)
    if total[1] + (64 << 20) > v.f_bavail * v.f_frsize: raise Stop('full', 'home')
    top = os.open(home, os.O_RDONLY | os.O_DIRECTORY | os.O_CLOEXEC); src = Tree(os.open(FILES, DIR, dir_fd=bfd)); jobs = {}; seen = [0, 0]
    try:
        for w in wanted:
            if True not in have.get(w, []): continue
            fd = os.dup(top)
            try:
                for c in w[:-1]:      # the folders above it, never through a link
                    try: n = os.open(c, DIR, dir_fd=fd)
                    except FileNotFoundError: os.mkdir(c, 0o700, dir_fd=fd); n = os.open(c, DIR, dir_fd=fd)
                    os.close(fd); fd = n
            except OSError: os.close(fd); bad.append([text(b'/'.join(w)), 'place']); continue
            jobs[w] = (fd, b'.avela-restore-' + uuid.uuid4().hex[:8].encode())
        wrong = set(); mended = {}; firsts = {}
        for d in entries(bfd, mark):
            stop(); p = tuple(parts(d['p'])); w = next((w for w in jobs if p[:len(w)] == w), None)
            if not w or d['t'] == '!': continue
            fd, tmp = jobs[w]; rel = p[len(w):]; box = mended.get(w)
            try:
                if not rel: at, name = fd, tmp
                else:
                    if box is None: continue
                    at, name = box.dir(rel[:-1]), rel[-1]
                if d['t'] == 'd':
                    os.mkdir(name, 0o700, dir_fd=at)
                    if not rel: mended[w] = Tree(os.open(tmp, DIR, dir_fd=fd))
                    firsts.setdefault(w, []).append((rel, d))
                elif d['t'] == 'l': os.symlink(raw(d['l']), name, dir_fd=at)
                else:
                    tell(now=d['p']); q = stored(d); s = os.open(q[-1], os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK | os.O_CLOEXEC, dir_fd=src.dir(q[:-1]))
                    try:
                        t = os.open(name, os.O_RDWR | os.O_CREAT | os.O_EXCL | os.O_NOFOLLOW | os.O_CLOEXEC, 0o600, dir_fd=at)
                        try:
                            size, h = pump(s, t, stop, along(tell, seen[1]))
                            if h != d['h']: raise Odd('damaged')
                            for k, x in (d.get('x') or {}).items():
                                try: os.setxattr(t, k, base64.b64decode(x))
                                except (OSError, ValueError): pass
                            os.fchmod(t, d['m'] & 0o777); os.utime(t, ns=(d['n'], d['n'])); os.fsync(t) if size > BLOCK else None
                        finally: os.close(t)
                    except Odd:
                        os.unlink(name, dir_fd=at); raise
                    finally: os.close(s)
                    seen[0] += 1; seen[1] += d['s']; tell(files=seen[0], bytes=seen[1])
            except (OSError, Odd) as e:
                if isinstance(e, OSError) and e.errno == errno.ENOSPC: raise Stop('full', 'home')
                bad.append([d['p'], e.args[0] if isinstance(e, Odd) else 'unread'])
                if not rel: wrong.add(w)
        for w, l in firsts.items():      # rights and times of folders last, from below
            for rel, d in reversed(l):
                try: x = mended[w].dir(rel); os.fchmod(x, d['m'] & 0o777); os.utime(x, ns=(d['n'], d['n']))
                except OSError: pass
        for x in mended.values(): x.shut(); os.close(x.top)
        flush(top)
        lost = {tuple(parts(b[0])) for b in bad}
        for w, (fd, tmp) in jobs.items():
            if w in wrong: continue
            path = text(b'/'.join(w)); hurt = any(l[:len(w)] == w for l in lost)
            try:
                if replace and not hurt and w not in lacks:      # something is missing in it: then it only goes beside
                    kept = None
                    try: os.stat(w[-1], dir_fd=fd, follow_symlinks=False); kept = free_name(fd, w[-1], words[1]); noreplace(fd, w[-1], kept)
                    except FileNotFoundError: pass
                    try: noreplace(fd, tmp, w[-1])
                    except OSError:
                        if kept: noreplace(fd, kept, w[-1])
                        raise
                    done.append([path, path, text(kept) if kept else ''])
                else:
                    n = free_name(fd, w[-1], words[0]); noreplace(fd, tmp, n); done.append([path, text(b'/'.join(w[:-1] + (n,))), ''])
            except OSError: bad.append([path, 'place'])
        flush(top); return {'done': done, 'bad': bad, 'left': left, 'left_count': sum(lacks.values())}
    finally:
        for x, tmp in jobs.values():      # broken off: what was begun goes again
            try:
                if stat.S_ISDIR(os.stat(tmp, dir_fd=x, follow_symlinks=False).st_mode): wipe(x, tmp, os.fstat(x).st_dev)
                else: os.unlink(tmp, dir_fd=x)
            except (OSError, Stop): pass
            os.close(x)
        src.shut(); os.close(src.top); os.close(top)
