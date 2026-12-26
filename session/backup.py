#!/usr/bin/env python3
"""Backups of the personal folder on another disk. The careful part is in backup_store.py. Answers in JSON; {error} is a word for the settings app.
backup.py follow                    what there is, again after every change: disks, chosen place, the last one, what is going on
backup.py place disk UUID           the disk with this number is used from now on
backup.py place folder PATH         or a folder of your own choice
backup.py place none                nothing is chosen any more; what is on the disk stays
backup.py option NAME VALUE         out (JSON list), remind never|week|month, auto on|off, old thin|keep, full on|off
backup.py sizes                     how much the personal folder and the parts that may stay out need
backup.py start [new]               makes a backup in the background; new: begins a new set because the old one is not there any more
backup.py stop
backup.py mount UUID | eject UUID
backup.py list                      the complete backups on the chosen place, of all sets
backup.py browse SET NAME FOLDER    what is in a folder of a backup
backup.py bring beside|replace SET NAME < paths as a JSON list      brings them back, in the background
backup.py check SET NAME            reads every file again, in the background
backup.py forget SET NAME           deletes one, in the background
backup.py versions PATH             the backups that hold this file, and whether it was different then
backup.py watch                     reminds, and starts by itself when that was chosen; runs along with the shell
"""
import json, os, re, resource, signal, stat, subprocess, sys, time, hashlib, unicodedata, uuid
sys.path.insert(0, os.path.dirname(os.path.realpath(__file__))); sys.dont_write_bytecode = True
import backup_store as B
from backup_store import Stop
HOME = os.path.expanduser('~'); CONF = HOME + '/.config/avela/backup.json'; STATE = HOME + '/.local/state/avela/backup.json'; LOCK = HOME + '/.local/state/avela/backup.lock'; OWN = HOME + '/.local/state/avela/backup-own.json'
RUN = (os.environ.get('XDG_RUNTIME_DIR') or f'/run/user/{os.getuid()}') + '/avela'; NOW = RUN + '/backup.json'; TODO = RUN + '/backup-todo.json'
# what may stay out: [name, rules]; all of them do at first
PARTS = {'cache': ['.cache', '.var/app/*/cache', '.local/share/baloo', '.config/*/Cache', '.config/*/Code Cache', '.config/*/GPUCache', '.config/*/*/Cache', '.config/*/*/Code Cache', '.config/*/*/GPUCache', '.npm', '.cargo/registry'],
         'trash': ['.local/share/Trash', '.Trash-*'],
         'steam': ['.local/share/Steam/steamapps', '.steam/steam/steamapps', '.var/app/com.valvesoftware.Steam/.local/share/Steam/steamapps', '.var/app/com.valvesoftware.Steam/data/Steam/steamapps'],
         'machines': ['VirtualBox VMs', '.local/share/libvirt/images', '.local/share/gnome-boxes', '.var/app/org.gnome.Boxes', '.local/share/containers', '.local/share/waydroid']}
ALWAYS = ['.local/state/avela/backup.lock', '.avela-restore-*']
FIRST = {'place': None, 'out': list(PARTS), 'remind': 'month', 'auto': False, 'old': 'thin', 'full': False}

def read(p, or_=None):
    try:
        with open(p, encoding='utf-8') as f: d = json.load(f)
        return d if isinstance(d, dict) else or_ or {}
    except (OSError, ValueError): return or_ or {}
def put(p, d):
    os.makedirs(os.path.dirname(p), mode=0o700, exist_ok=True); p = os.path.realpath(p)
    with open(p + '.new', 'w', encoding='utf-8') as f: json.dump(d, f); f.flush(); os.fsync(f.fileno())
    os.replace(p + '.new', p)
def conf():
    d = {**FIRST, **{k: v for k, v in read(CONF).items() if k in FIRST}}
    d['out'] = [x for x in d['out'] if isinstance(x, str)] if isinstance(d['out'], list) else FIRST['out']
    if not isinstance(d['place'], dict): d['place'] = None
    return d
def rules(c):
    r = list(ALWAYS)
    for x in c['out']: r += PARTS.get(x, [x[1:]] if x.startswith('/') else [])      # '/Downloads': a folder of your own choice, seen from the personal folder
    return r
def own():
    """a number of this installation alone, since copied systems may share the one of the computer, and the backups it has made"""
    d = read(OWN)
    if not re.fullmatch('[0-9a-f]{32}', str(d.get('install'))):
        d = {'install': uuid.uuid4().hex, 'made': []}; t = f'{OWN}.{os.getpid()}'; put(t, d)
        try: os.link(t, OWN)      # two of us may begin at the same moment: the first one counts
        except FileExistsError:
            e = read(OWN)
            if e.get('install'): d = e
            else: os.replace(t, OWN)      # it was broken
        if os.path.exists(t): os.unlink(t)
    if not isinstance(d.get('made'), list): d['made'] = []
    return d
def knows(s):
    """a set is ours when we began it and its newest backup is one we made. After a whole disk was copied, two computers have the same number, but not the same newest backup"""
    whole = s.all(); return B.read_mark(s.fd).get('owner') == owner() and (not whole or whole[-1].get('id') in own()['made'])
def owner():
    try:
        with open('/etc/machine-id') as f: m = f.read().strip()
    except OSError: m = ''
    return hashlib.sha256(f"avela {m} {os.getuid()} {own()['install']}".encode()).hexdigest()[:16]
def plain(t): return re.sub(r'[^\w.-]+', '-', t).strip('.-')[:40] or 'computer'

# ---- where things are
def standing(path):
    """the mount a path lies on: (mount point, device, file system, source)"""
    p = os.path.realpath(path); all_ = B.mounts(); q = os.fsencode(p)
    while q not in all_ and q != b'/': q = os.path.dirname(q)
    return (os.fsdecode(q), *all_.get(q, ('', '', '')))
def discs(source):
    """the real disks behind a device, through encryption and volume groups; empty when that cannot be told"""
    name = os.path.basename(os.path.realpath(source)) if source.startswith('/dev/') else ''; r, todo = set(), [name] if name else []
    while todo:
        n = todo.pop(); base = '/sys/class/block/' + n
        if not os.path.exists(base): continue
        try: low = os.listdir(base + '/slaves')
        except OSError: low = []
        if low: todo += low
        elif os.path.exists(base + '/partition'): r.add(os.path.basename(os.path.dirname(os.path.realpath(base))))
        else: r.add(n)
    return r
def same_disc(path):
    """yes, no, or unknown: does this folder lie on the disk of the personal folder?"""
    a, b = standing(HOME), standing(path)
    if a[1] == b[1]: return 'yes'
    x, y = discs(a[3]), discs(b[3])
    return ('yes' if x & y else 'no') if x and y else 'unknown'

class Udisks:
    """the disks, as UDisks2 tells"""
    NAME, B_, F_, D_ = 'org.freedesktop.UDisks2', 'org.freedesktop.UDisks2.Block', 'org.freedesktop.UDisks2.Filesystem', 'org.freedesktop.UDisks2.Drive'
    def __init__(s):
        s.bus = None
        try:
            from gi.repository import Gio, GLib
            s.Gio, s.GLib = Gio, GLib; s.bus = Gio.bus_get_sync(Gio.BusType.SESSION if os.environ.get('AVELA_TEST_UDISKS') else Gio.BusType.SYSTEM, None)
        except Exception: pass
    def call(s, path, face, what, args=None, wait=60000): return s.bus.call_sync(s.NAME, path, face, what, args, None, s.Gio.DBusCallFlags.NONE, wait, None).unpack()
    def all(s):
        """every disk that can be plugged in or is not part of the system"""
        if not s.bus: return []
        try: o = s.call('/org/freedesktop/UDisks2', 'org.freedesktop.DBus.ObjectManager', 'GetManagedObjects', wait=5000)[0]
        except s.GLib.Error: return []
        r = []; txt = lambda b: bytes(b).split(b'\0')[0].decode('utf-8', 'surrogateescape')
        for path, i in o.items():
            b = i.get(s.B_); d = i and o.get(b['Drive'], {}).get(s.D_, {}) if b else {}
            if not b or b.get('HintIgnore'): continue
            back = b.get('CryptoBackingDevice', '/'); 
            if back != '/' and back in o: d = o.get(o[back][s.B_]['Drive'], {}).get(s.D_, {})
            out = bool(d.get('Removable') or d.get('MediaRemovable') or d.get('ConnectionBus') in ('usb', 'sdio', 'ieee1394'))
            locked = b.get('IdUsage') == 'crypto' and not any(x.get(s.B_, {}).get('CryptoBackingDevice') == path for x in o.values())
            if not (s.F_ in i or locked) or not b.get('IdUUID'): continue
            at = [txt(m) for m in i.get(s.F_, {}).get('MountPoints', [])]
            if not out and (not at or any(m == '/' or HOME == m or HOME.startswith(m + '/') or m.startswith(('/boot', '/efi', '/usr', '/var', '/nix')) for m in at)): continue
            r.append({'uuid': b['IdUUID'], 'label': b.get('IdLabel') or ' '.join(filter(None, (d.get('Vendor'), d.get('Model')))).strip(), 'size': b.get('Size', 0), 'type': b.get('IdType', ''), 'at': at[0] if at else '',
                      'usb': out, 'locked': locked, 'secret': back != '/' or locked, 'readonly': bool(b.get('ReadOnly')), 'path': path, 'drive': b.get('Drive', '/')})
        return sorted(r, key=lambda d: (not d['usb'], d['label'].casefold()))
    def disk(s, uuid):
        l = [d for d in s.all() if d['uuid'] == uuid]
        return l[0] if len(l) == 1 else None      # two copies of the same disk: better none than the wrong one
    def mount(s, uuid):
        d = s.disk(uuid)
        if not d or d['locked']: return ''
        if d['at']: return d['at']
        try: return s.call(d['path'], s.F_, 'Mount', s.GLib.Variant('(a{sv})', ({},)))[0]
        except s.GLib.Error: return ''
    def eject(s, uuid):
        d = s.disk(uuid)
        if not d: return True
        try:
            if d['at']: s.call(d['path'], s.F_, 'Unmount', s.GLib.Variant('(a{sv})', ({},)))
            if d['usb'] and d['drive'] != '/':
                try: s.call(d['drive'], s.D_, 'PowerOff', s.GLib.Variant('(a{sv})', ({},)))
                except s.GLib.Error: pass      # some cannot; it is unmounted all the same
            return True
        except s.GLib.Error: return False

def base(c, u, mount=False):
    """the folder on the chosen place that holds Avela-Backup, or a Stop when it is not there"""
    p = c['place']
    if not p: raise Stop('none')
    if p.get('uuid'):
        d = u.disk(p['uuid']); at = d and (d['at'] or mount and u.mount(p['uuid']))
        if d and d['locked']: raise Stop('locked')
        if not at or not os.path.ismount(at): raise Stop('gone')
        return at
    # a folder: when it lay on another disk, that one must be there; else we would fill the folder it is mounted on
    if not os.path.isdir(p['path']) or os.path.realpath(p['path']) != p['path'] or standing(p['path'])[0] != p.get('mount'): raise Stop('gone')
    return p['path']
def set_name(b, c, new=False):
    """our own set there; one of another computer with the same name is left alone"""
    p = c['place']; want = f"{plain(os.uname().nodename)}-{plain(os.path.basename(HOME))}"; box = os.path.join(b, B.FOLDER)
    try: names = sorted(os.listdir(box))
    except OSError: names = []
    mine = []; other = False
    for n in names:
        try: s = B.Set(b, n)
        except (Stop, OSError): continue
        if knows(s): mine.append((s.mark.get('id') == p.get('set'), s.mark.get('made', 0), n))
        elif s.mark.get('id') == p.get('set'): other = True
        s.shut()
    if mine and not (p.get('set') and not max(mine)[0] and not new): return max(mine)[2], False
    if other and not new: raise Stop('other')      # another computer went on with them
    if p.get('set') and not new: raise Stop('new')      # there were backups here, and now there are none
    fold = lambda t: unicodedata.normalize('NFC', t).casefold(); taken = set(map(fold, names)); n, i = want, 1      # exFAT and NTFS take big and small letters for the same
    while fold(n) in taken: i += 1; n = f'{want}-{i}'
    return n, True

# ---- what is going on
class Job:
    """one at a time; what it does stands in NOW, and it ends well when it is told to"""
    def __init__(s, what):
        import fcntl
        os.makedirs(os.path.dirname(LOCK), mode=0o700, exist_ok=True); s.lock = open(LOCK, 'w')
        try: fcntl.flock(s.lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except OSError: raise Stop('busy')
        s.d = {'what': what, 'pid': os.getpid(), 'since': int(time.time()), 'phase': 'start'}; s.last = 0; s.ended = False; s.stay = None
        for n in (signal.SIGTERM, signal.SIGINT, signal.SIGHUP): signal.signal(n, lambda *_: setattr(s, 'ended', True))
        try:
            u = Udisks(); Gio, GLib = u.Gio, u.GLib; sysbus = Gio.bus_get_sync(Gio.BusType.SYSTEM, None)
            s.stay = sysbus.call_with_unix_fd_list_sync('org.freedesktop.login1', '/org/freedesktop/login1', 'org.freedesktop.login1.Manager', 'Inhibit', GLib.Variant('(ssss)', ('sleep:idle', 'Avela', 'A backup is being made', 'block')), None, Gio.DBusCallFlags.NONE, 3000, None, None)[1].steal_fds()
        except Exception: pass      # then the computer may fall asleep, and the backup goes on afterwards
        s.say()
    def tell(s, **k):
        fresh = 'phase' in k and k['phase'] != s.d.get('phase'); s.d.update(k)
        if fresh: s.d['begun'] = time.time()
        if fresh or time.monotonic() - s.last > .5: s.say()
    def say(s):
        s.last = time.monotonic()
        try: put_quick(NOW, s.d)
        except OSError: pass
    def stop(s):
        if s.ended: raise Stop('stopped')
    def end(s, **k): s.d = {'what': s.d['what'], 'ended': int(time.time()), **k}; s.say()
def put_quick(p, d):
    os.makedirs(os.path.dirname(p), mode=0o700, exist_ok=True)
    with open(p + '.new', 'w', encoding='utf-8') as f: json.dump(d, f)
    os.replace(p + '.new', p)
def running():
    """what the job says, or {} when it is not there any more"""
    d = read(NOW)
    if d.get('pid') and not d.get('ended'):
        try:
            with open(f"/proc/{int(d['pid'])}/cmdline", 'rb') as f: alive = b'backup.py' in f.read()
        except (OSError, ValueError): alive = False
        if not alive: return {'what': d.get('what'), 'ended': d.get('since', 0), 'error': 'broken'}
    return d
def background(*args):
    """on its own, so that it goes on when the window closes; it leaves the disk and the processor to others"""
    if running().get('pid'): raise Stop('busy')
    put_quick(NOW, {'what': args[0][1:], 'ended': 0})
    me = [sys.executable, '-I', os.path.realpath(__file__), *args]
    try:
        if not os.environ.get('AVELA_TEST_UDISKS') and subprocess.run(['systemd-run', '--user', '--collect', '--quiet', '--unit=avela-backup', '-p', 'Nice=15', '-p', 'IOSchedulingClass=idle', '-p', 'CPUWeight=20', '-p', 'TimeoutStopSec=30', '--', *me], stdin=subprocess.DEVNULL, capture_output=True, timeout=20).returncode == 0: return
    except (OSError, subprocess.TimeoutExpired): pass
    subprocess.Popen(['nice', '-n', '15', *me], stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)

def run_make(new):
    job = Job('make'); c = conf(); u = Udisks(); s = None; warn = ''
    try:
        b = base(c, u, True); name, fresh = set_name(b, c, new)
        s = B.Set(b, name, {'owner': owner(), 'computer': os.uname().nodename, 'user': os.path.basename(HOME)} if fresh else None)
        if fresh: B.write_small(s.fd, 'READ ME.txt', README)
        s.lock(); o = own(); id = uuid.uuid4().hex
        if not knows(s): raise Stop('other')      # somebody was faster
        put(OWN, {**o, 'made': [*o['made'], id][-100:]})
        r = B.make(s, HOME, rules(c), job.tell, job.stop, c['full'], ALWAYS, id)
        c = conf()
        if c['place']: c['place']['set'] = s.mark['id']; put(CONF, c)
        if c['old'] == 'thin' and knows(s) and s.all()[-1]['id'] == id:
            job.tell(phase='tidy')
            for n in B.thin(s.all(), time.time()):
                try: s.remove(n, job.stop)
                except Stop as e:
                    if e.args[0] == 'stopped': break
                    warn = e.args[0]; break
        last = {k: r.get(k, 0) for k in ('when', 'name', 'files', 'bytes', 'fresh', 'fresh_bytes', 'unread', 'changed', 'disks', 'big', 'checked')}
        put(STATE, {**read(STATE), 'last': last, 'missed': r.get('missed', [])[:100], 'error': '', 'tried': int(time.time())})
        job.end(done=True, warn=warn, **last)
    except (Stop, OSError) as e:
        w = (e if isinstance(e, Stop) else B.problem(e)).args; put(STATE, {**read(STATE), 'error': w[0], 'tried': int(time.time())}); job.end(error=w[0], more=str(w[1]) if len(w) > 1 else '')
    finally:
        if s: s.shut()
README = """This folder was made by the backup of Avela.
Every folder with a date is a whole backup. Your files are in "files" and open with any program, on any computer.
Copy what you need out of here. Change nothing inside: the backups share the files that did not change.
On a disk with exFAT or NTFS some names are written with %, and links are only in the list.
The files are not encrypted: whoever has this disk can read them.

Denne mappe er lavet af Avelas sikkerhedskopiering.
Hver mappe med en dato er en hel sikkerhedskopi. Dine filer ligger i "files" og kan åbnes med ethvert program på enhver computer.
Kopiér det ud, du skal bruge. Lav ikke om på noget herinde: Kopierne deler de filer, der ikke er ændret.
Filerne er ikke krypteret: Alle, der har disken, kan læse dem.

Bu klasörü Avela'nın yedeklemesi oluşturdu.
Tarihli her klasör eksiksiz bir yedektir. Dosyaların "files" içindedir; her bilgisayarda, her programla açılır.
Gerekeni buradan dışarı kopyala. İçeride hiçbir şeyi değiştirme: Yedekler, değişmeyen dosyaları ortak kullanır.
Dosyalar şifreli değildir: Bu disk kimdeyse onları okuyabilir.
"""
def with_backup(name, sett, f):
    """opens a backup of any set there and does something with it"""
    s = B.Set(base(conf(), Udisks(), True), sett)
    try:
        fd, m = s.open(name)
        try:
            if not B.DATED.fullmatch(name) or m.get('state') != 'complete': raise Stop('strange', name)
            return f(s, fd, m)
        finally: os.close(fd)
    except OSError as e: raise B.problem(e)
    finally: s.shut()
def run_other(what):
    job = Job(what); t = read(TODO)
    try:
        if what == 'bring':
            words = [f"{t['word'][0]} {t['name']}", f"{t['word'][1]} {time.strftime('%Y-%m-%d %H.%M')}"]
            r = with_backup(t['name'], t['set'], lambda s, fd, m: B.restore(fd, m, HOME, t['paths'], t['replace'], words, job.tell, job.stop))
            job.end(done=not r['bad'], places=r['done'][:50], count=len(r['done']), bad=r['bad'][:50], bad_count=len(r['bad']), left=r['left'][:50], left_count=r['left_count'], beside=t['replace'] and any(not p[2] and p[0] != p[1] for p in r['done']))
        elif what == 'check':
            def f(s, fd, m):
                job.tell(phase='check', all_files=m['files'], all_bytes=m['bytes']); bad = B.check(fd, m, job.tell, job.stop, True)
                
                if knows(s): s.lock(); B.write_hurt(fd, m, bad); m['checked'] = int(time.time()); B.write_mark(fd, m)
                job.end(done=not bad, bad=[[x, 'damaged'] for x in bad[:50]], bad_count=len(bad))
            with_backup(t['name'], t['set'], f)
        elif what == 'forget':
            s = B.Set(base(conf(), Udisks(), True), t['set'])
            try:
                if not knows(s): raise Stop('unsafe', 'another computer made it')
                s.lock(); job.tell(phase='tidy'); s.remove(t['name'], job.stop); job.end(done=True)
            finally: s.shut()
    except (Stop, OSError) as e:
        w = (e if isinstance(e, Stop) else B.problem(e)).args; job.end(error=w[0], more=str(w[1]) if len(w) > 1 else '')

# ---- what the page shows
def suits(kind): return 'whole' if kind in ('ext2', 'ext3', 'ext4', 'btrfs', 'xfs', 'f2fs', 'zfs', 'bcachefs', 'tmpfs') else 'readonly' if kind in ('iso9660', 'udf', 'squashfs', 'apfs', 'hfsplus') else 'simple'      # simple: no links, so every backup needs the whole room
def show(u, names=True):
    c = conf(); st = read(STATE); p = c['place']; disks = u.all(); r = {'disks': [], 'job': running(), 'last': st.get('last'), 'missed': st.get('missed', []), 'error': st.get('error', ''), 'tried': st.get('tried', 0), **{k: c[k] for k in ('out', 'remind', 'auto', 'old', 'full')}}
    for d in disks: r['disks'].append({**{k: d[k] for k in ('uuid', 'label', 'size', 'at', 'usb', 'locked', 'secret', 'readonly')}, 'fits': suits(d['type']), 'kind': d['type'], **room(d['at'])})
    r['place'] = None
    if p:
        try: b = base(c, u); word = ''
        except Stop as e: b, word = '', e.args[0]
        d = next((d for d in disks if d['uuid'] == p.get('uuid')), None); kind = d['type'] if d else standing(b)[2] if b else ''
        r['place'] = {'uuid': p.get('uuid', ''), 'name': (d or p).get('label') or p.get('label') or p.get('path', ''), 'path': p.get('path', ''), 'at': b, 'there': bool(b), 'near': bool(d), 'why': word, 'same': same_disc(b) if b else '', 'secret': bool(d and d['secret']), 'fits': suits(kind) if kind else '', 'usb': bool(d and d['usb']), **room(b)}
    return r
def room(at):
    try: v = os.statvfs(at) if at else None
    except OSError: v = None
    return {'free': v.f_bavail * v.f_frsize if v else -1, 'whole': v.f_blocks * v.f_frsize if v else -1}
def follow():
    u = Udisks(); old = ''
    signal.signal(signal.SIGPIPE, signal.SIG_DFL); parent = os.getppid(); full = 0; d = {}; was = 0
    def changed():
        r = 0
        for p in (CONF, STATE):
            try: r += os.stat(p).st_mtime_ns
            except OSError: pass
        return r
    while os.getppid() == parent:
        now = changed()
        if time.monotonic() - full > 2 or not d or now != was: d = show(u); full = time.monotonic(); was = now
        else: d['job'] = running()
        t = json.dumps(d)
        if t != old: print(t, flush=True); old = t
        time.sleep(.3)
def sizes():
    """how much there is, and how much each part takes; a file counts for the room it takes"""
    outs = {k: B.leaves_out(v) for k, v in PARTS.items()}; got = {k: 0 for k in PARTS}; own = {x: 0 for x in conf()['out'] if x.startswith('/')}; tops = {}; whole = 0; inside = {}; parent = os.getppid()
    for path, _, _, st, word in B.walk(HOME, B.leaves_out(ALWAYS)):
        if os.getppid() != parent: raise SystemExit      # nobody waits for it any more
        if not st: continue
        joined = b'/'.join(path); part = inside.get(path[:-1])
        if part is None: part = next((k for k, f in outs.items() if f(joined)), None) or next((x for x in own if x[1:] == B.text(joined)), None)
        if stat.S_ISDIR(st.st_mode):
            if part: inside[path] = part
            continue
        n = min(st.st_size, st.st_blocks * 512); whole += n
        if part in got: got[part] += n
        elif part: own[part] += n
        elif len(path) > 1: tops[B.text(path[0])] = tops.get(B.text(path[0]), 0) + n
    return {'whole': whole, 'parts': got, 'own': own, 'tops': sorted(([k, v] for k, v in tops.items() if not k.startswith('.') or v > 1 << 30), key=lambda x: -x[1])[:12]}
def backups():
    b = base(conf(), Udisks(), True); r = []
    try: names = sorted(os.listdir(os.path.join(b, B.FOLDER)))
    except OSError: names = []
    for n in names:
        try: s = B.Set(b, n)
        except (Stop, OSError): continue
        try: r.append({'set': n, 'mine': knows(s), 'computer': s.mark.get('computer', n), 'user': s.mark.get('user', ''), 'halves': len(s.parts()),
                       'backups': [{**{k: m.get(k, 0) for k in ('name', 'when', 'files', 'bytes', 'fresh_bytes', 'unread', 'changed', 'checked')}, 'bad': m.get('bad') or 0} for m in reversed(s.all())]})
        except OSError: pass
        finally: s.shut()
    return {'sets': sorted(r, key=lambda s: not s['mine'])}
def browse(sett, name, folder):
    """from the list, so that names and links are the real ones"""
    at = tuple(B.parts(folder)) if folder else ()
    def f(s, fd, m):
        r = []; more = 0
        for d in B.entries(fd):
            p = d['p'].split('/')
            if d['t'] == '!' or len(p) != len(at) + 1 or tuple(map(B.raw, p[:-1])) != at: continue
            if len(r) < 2000: r.append({'name': p[-1], 'path': d['p'], 'kind': d['t'], 'size': d.get('s', 0), 'when': d.get('n', 0) // 10**9})
            else: more += 1
        return {'files': sorted(r, key=lambda d: (d['kind'] != 'd', d['name'].casefold())), 'more': more}
    return with_backup(name, sett, f)
def versions(path):
    p = os.path.normpath(os.path.join(os.getcwd(), path)); p = os.path.join(os.path.realpath(os.path.dirname(p)), os.path.basename(p)); h = os.path.realpath(HOME) + '/'
    if not p.startswith(h): raise Stop('outside')
    want = p[len(h):]; r = []; before = None
    for s in backups()['sets']:
        if not s['mine']: continue
        for b in reversed(s['backups']):
            def f(_, fd, m): return next((d for d in B.entries(fd) if d['p'] == want), None)
            try: d = with_backup(b['name'], s['set'], f)
            except Stop: continue
            if d and d['t'] != '!' and (before is None or d.get('h') != before or d['t'] == 'd'): r.append({'set': s['set'], 'name': b['name'], 'when': b['when'], 'size': d.get('s', 0), 'changed': d['n'] // 10**9, 'kind': d['t']}); before = d.get('h')
    return {'path': want, 'versions': r[::-1]}
def watch():
    """a quiet companion of the shell: once the known disk is plugged in it starts, an old backup is mentioned once a day, and the end of one too"""
    u = Udisks(); parent = os.getppid(); seen = False; told = 0; begun = time.monotonic(); end = running().get('ended')
    while os.getppid() == parent:
        c = conf(); p = c['place']; j = running()
        if j.get('ended') and j['ended'] != end:
            end = j['ended']
            if j.get('what') == 'make': print(json.dumps({'end': j.get('error', '')}), flush=True)
        if c['auto'] and p and p.get('uuid') and p.get('set'):
            d = u.disk(p['uuid']); here = bool(d and not d['locked'])
            if here and not seen:
                last = (read(STATE).get('last') or {}).get('when', 0)
                if time.time() - last > 20 * 3600 or last > time.time():
                    try: background('-make')
                    except Stop: pass
            seen = here
        late = {'week': 7, 'month': 30}.get(c['remind'])
        if late and p and time.monotonic() - begun > (0 if os.environ.get('AVELA_TEST_UDISKS') else 300) and time.time() - told > 86400:
            st = read(STATE); last = (st.get('last') or {}).get('when', 0)
            if time.time() - last > late * 86400 and time.time() - st.get('told', 0) > 86400 and not running().get('pid'):
                told = time.time(); put(STATE, {**st, 'told': int(told)}); print(json.dumps({'late': int((told - last) // 86400) if last else -1, 'name': p.get('label') or p.get('path', '')}), flush=True)
        time.sleep(float(os.environ.get('AVELA_TEST_STEP', 5)))

def main():
    a = sys.argv[1:]; what = a[0] if a else ''
    soft, hard = resource.getrlimit(resource.RLIMIT_NOFILE)
    try: resource.setrlimit(resource.RLIMIT_NOFILE, (min(hard, 65536) if hard != resource.RLIM_INFINITY else 65536, hard))
    except (OSError, ValueError): pass
    os.umask(0o077)
    if what == '-make': return run_make('new' in a[1:])
    if what in ('-bring', '-check', '-forget'): return run_other(what[1:])
    if what == 'follow': return follow()
    if what == 'watch': return watch()
    r = {}
    try:
        if what == 'place':
            c = conf(); u = Udisks()
            if a[1] == 'none': c['place'] = None
            elif a[1] == 'disk':
                d = u.disk(a[2])
                if not d: raise Stop('gone')
                if d['locked']: raise Stop('locked')
                if d['readonly'] or suits(d['type']) == 'readonly': raise Stop('readonly')
                if not u.mount(a[2]): raise Stop('gone')
                c['place'] = {'uuid': a[2], 'label': d['label']}
            else:
                p = os.path.realpath(a[2])
                if not os.path.isdir(p): raise Stop('gone')
                if not os.access(p, os.W_OK | os.X_OK): raise Stop('readonly')
                if B.FOLDER in p.split('/'): raise Stop('strange', p)
                d = next((d for d in u.all() if d['usb'] and d['at'] and os.path.realpath(d['at']) == p), None)      # the top of a disk means the disk
                c['place'] = {'uuid': d['uuid'], 'label': d['label']} if d else {'path': p, 'mount': standing(p)[0]}
            if c['place']:      # it may hold backups of ours already
                try:
                    b = base(c, u); n, fresh = set_name(b, c)
                    if not fresh:
                        s = B.Set(b, n); c['place']['set'] = s.mark['id']; whole = s.all(); s.shut(); st = read(STATE)
                        put(STATE, {**st, 'last': {k: whole[-1].get(k, 0) for k in ('when', 'name', 'files', 'bytes', 'fresh', 'fresh_bytes', 'unread', 'changed', 'disks', 'big', 'checked')} if whole else None, 'missed': whole[-1].get('missed', []) if whole else [], 'error': ''})
                    else: put(STATE, {**read(STATE), 'last': None, 'missed': [], 'error': ''})
                except OSError as e: raise B.problem(e)
            put(CONF, c)
        elif what == 'option':
            c = conf(); k, v = a[1], a[2]
            if k == 'out':
                v = json.loads(v)
                if not isinstance(v, list) or not all(x in PARTS or isinstance(x, str) and x.startswith('/') and B.parts(x[1:]) for x in v): raise Stop('strange')
            elif k in ('auto', 'full') and v in ('on', 'off'): v = v == 'on'
            elif not (k == 'remind' and v in ('never', 'week', 'month') or k == 'old' and v in ('thin', 'keep')): raise Stop('strange')
            c[k] = v; put(CONF, c)
        elif what == 'sizes': r = sizes()
        elif what == 'start': background('-make', *a[1:2])
        elif what == 'stop':
            d = running()
            if d.get('pid'): os.kill(d['pid'], signal.SIGTERM)
        elif what == 'mount': r = {'at': Udisks().mount(a[1])}
        elif what == 'eject':
            if running().get('pid'): raise Stop('busy')
            if not Udisks().eject(a[1]): raise Stop('inuse')
        elif what == 'list': r = backups()
        elif what == 'browse': r = browse(a[1], a[2], a[3] if len(a) > 3 else '')
        elif what in ('bring', 'check', 'forget'):
            t = {'set': a[-2], 'name': a[-1]}
            if what == 'bring':
                d = json.load(sys.stdin); t.update(paths=d['paths'], word=[re.sub(r'[/\0]', '-', x)[:60] for x in d['word']], replace=a[1] == 'replace')
                for p in t['paths']: B.parts(p)
            if running().get('pid'): raise Stop('busy')
            put_quick(TODO, t); background('-' + what)
        elif what == 'versions': r = versions(a[1])
        else: print(__doc__, file=sys.stderr); return 1
    except (Stop, OSError) as e: r = {'error': (e if isinstance(e, Stop) else B.problem(e)).args[0]}
    except (IndexError, ValueError, KeyError): r = {'error': 'strange'}
    print(json.dumps(r))
if __name__ == '__main__': sys.exit(main())
