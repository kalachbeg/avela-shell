#!/usr/bin/env python3
"""What the system panel shows, one line of JSON at a time, for as long as its input stays open.
system-info.py [SECONDS]      the time between two lines, 2 when left out
Input: "end PID START" asks one of your own programs to stop.
What this computer cannot measure is null or left out, never guessed.
"""
import atexit, json, os, pwd, re, select, signal, subprocess, sys, time

PROC, SYS, IDS = '/proc', '/sys', '/usr/share/hwdata/pci.ids'
TICK, PAGE = os.sysconf('SC_CLK_TCK'), os.sysconf('SC_PAGE_SIZE')
ME = os.getuid()
# ending one of these would end the session or its sound, so they are never offered
KEEP = {'systemd', '(sd-pam)', 'quickshell', 'dbus-broker', 'dbus-broker-launch', 'dbus-daemon', 'Xwayland',
        'pipewire', 'pipewire-pulse', 'wireplumber', 'greetd', 'kwin_wayland', 'kwin_wayland_wrapper', 'startplasma-wayland', 'ksmserver', 'kded6', 'plasmashell'}
KEEP |= {'kglobalacceld', 'kactivitymanagerd', 'org_kde_powerdevil', 'polkit-kde-authentication-agent-1', 'kwalletd6', 'ksecretd', 'xembedsniproxy', 'kscreen_backend_launcher', 'kaccess'}
KEEP |= {n[:15] for n in KEEP}      # as the kernel shortens them
PORTALS = ('xdg-desktop-portal', 'xdg-document-portal', 'xdg-permission-store', 'xdg-desktop-por', 'xdg-document-po', 'xdg-permission-')
OURS = set(os.listdir(os.path.dirname(os.path.realpath(__file__))))      # the shell's own helpers count as the shell
RUNNERS = re.compile(r'^(python|perl|ruby|node|java|bash|dash|zsh|fish|sh|gjs|electron|bwrap|env)[\d.]*$')

def read(p):
    try:
        with open(p, errors='replace') as f: return f.read()
    except OSError: return ''
def number(p, by=1):
    try: return int(read(p)) / by
    except ValueError: return None
def names(p):
    try: return sorted(os.listdir(p), key=lambda n: [int(x) if x.isdigit() else x for x in re.split(r'(\d+)', n)])
    except OSError: return []
def rate(new, old, dt): return round(max(0, new - old) / dt, 1) if dt > 0 else 0

# --- processor and memory

def cpu_times(text):
    """{'cpu': (busy, all), 'cpu0': ...}"""
    r = {}
    for l in text.splitlines():
        if not l.startswith('cpu'): break
        n = [int(x) for x in l.split()[1:9]]; idle = n[3] + n[4]
        r[l.split()[0]] = (sum(n) - idle, sum(n))
    return r
def load(new, old):
    d = new[1] - old[1]
    return round(100 * min(1, max(0, (new[0] - old[0]) / d)), 1) if d > 0 else 0
def cpu_name(text):
    m = re.search(r'^(?:model name|Model|Hardware)\s*:\s*(.+)$', text, re.M)
    if not m: return ''
    n = re.sub(r'\((?:R|TM|tm|r)\)|\bCPU\b|\bProcessor\b|@.*$|\b\d+(st|nd|rd|th) Gen\b|\b\S+-Core\b|with Radeon.*$', '', m[1])
    return ' '.join(n.split())
def cpu_sensor():
    best = {}
    for h in names(SYS + '/class/hwmon'):
        d = f'{SYS}/class/hwmon/{h}'; n = read(d + '/name').strip()
        if n not in ('coretemp', 'k10temp', 'zenpower', 'cpu_thermal', 'soc_thermal'): continue
        for f in names(d):
            if re.fullmatch(r'temp\d+_input', f): best.setdefault(read(f'{d}/{f[:-6]}_label').strip() or 'first', f'{d}/{f}')
    for want in ('Package id 0', 'Tdie', 'Tctl', 'first'):
        if want in best: return best[want]
    for z in names(SYS + '/class/thermal'):
        if read(f'{SYS}/class/thermal/{z}/type').strip() in ('x86_pkg_temp', 'cpu-thermal', 'cpu_thermal'): return f'{SYS}/class/thermal/{z}/temp'
def memory(text):
    v = {k: int(n) * 1024 for k, n in re.findall(r'^(\w+):\s+(\d+) kB', text, re.M)}
    if not v.get('MemTotal'): return None
    free = v.get('MemAvailable', v.get('MemFree', 0) + v.get('Cached', 0))
    return dict(total=v['MemTotal'], used=v['MemTotal'] - free, swap=v.get('SwapTotal', 0), swapped=v.get('SwapTotal', 0) - v.get('SwapFree', 0))

# --- graphics

NV = 'pci.bus_id,name,utilization.gpu,memory.used,memory.total,temperature.gpu,power.draw,power.limit'
def nvidia(line):
    """one line of nvidia-smi; what the card does not know comes back as [N/A]"""
    p = [x.strip() for x in line.split(',')]
    if len(p) != 8: return None
    def f(x, by=1):
        try: return float(x) * by
        except ValueError: return None
    return p[0].lower()[-12:], dict(name=re.sub(r'^NVIDIA ', '', p[1]), load=f(p[2]), used=f(p[3], 1 << 20), total=f(p[4], 1 << 20), temp=f(p[5]), watt=f(p[6]), limit=f(p[7]), asleep=False)
def pci_name(vendor, device):
    here = False
    try:
        with open(IDS, errors='replace') as f:
            for l in f:
                if l[0] in '#\n': continue
                if l[0] != '\t': here = l.startswith(vendor)
                elif here and l[1] != '\t' and l.startswith(device, 1):
                    n = l[1 + len(device):].strip(); m = re.search(r'\[(.+)\]', n); return m[1] if m else n
    except OSError: pass
    return ''
class Card:
    """a graphics card that the kernel reports on by itself"""
    def __init__(s, card):
        s.root = f'{SYS}/class/drm/{card}'; s.dev = s.root + '/device'
        s.vendor = read(s.dev + '/vendor').strip()[2:]; s.id = os.path.basename(os.path.realpath(s.dev))
        s.kind = {'10de': 'NVIDIA', '1002': 'AMD', '8086': 'Intel'}.get(s.vendor, '')
        s.hw = next((f'{s.dev}/hwmon/{h}' for h in names(s.dev + '/hwmon')), None); s.last = None
        s.name = pci_name(s.vendor, read(s.dev + '/device').strip()[2:]) or s.kind
        s.idle = [f for t in names(s.dev) if t.startswith('tile') for g in names(f'{s.dev}/{t}') if g.startswith('gt') for f in [f'{s.dev}/{t}/{g}/gtidle/idle_residency_ms'] if os.path.exists(f)] \
            or [f for g in names(s.root + '/gt') for f in [f'{s.root}/gt/{g}/rc6_residency_ms'] if os.path.exists(f)]
    def asleep(s): return read(s.dev + '/power/runtime_status').strip() == 'suspended'
    def look(s):
        r = dict(name=s.name, load=None, used=None, total=None, temp=None, watt=None, limit=None, asleep=s.asleep())
        if r['asleep']: s.last = None; return r      # reading more would wake it
        r['load'] = number(s.dev + '/gpu_busy_percent'); r['used'] = number(s.dev + '/mem_info_vram_used'); r['total'] = number(s.dev + '/mem_info_vram_total')
        now, joule = time.monotonic(), None
        if s.hw:
            r['temp'] = number(s.hw + '/temp1_input', 1000); r['limit'] = number(s.hw + '/power1_cap', 1e6)
            r['watt'] = number(s.hw + '/power1_average', 1e6); joule = number(s.hw + '/energy1_input', 1e6)
            if r['watt'] is None: r['watt'] = number(s.hw + '/power1_input', 1e6)
        rest = [number(f) for f in s.idle]
        if s.last and now > s.last[0]:
            dt = now - s.last[0]
            # Intel counts the time each part of the card rested; the busiest part counts
            if r['load'] is None and rest and len(rest) == len(s.last[1]) and None not in rest + s.last[1]:
                r['load'] = round(max(min(100, max(0, 100 - (a - b) / dt / 10)) for a, b in zip(rest, s.last[1])), 1)
            if r['watt'] is None and joule is not None and s.last[2] is not None: r['watt'] = round(rate(joule, s.last[2], dt), 1)
        s.last = (now, rest, joule)
        return r
class Graphics:
    def __init__(s, every):
        s.cards = [Card(c) for c in names(SYS + '/class/drm') if re.fullmatch(r'card\d+', c) and os.path.exists(f'{SYS}/class/drm/{c}/device/vendor')]
        s.cards = [c for c in s.cards if c.kind]; s.every = every; s.smi = None; s.seen = {}; s.rest = b''; s.failed = 0
    def fd(s): return s.smi.stdout.fileno() if s.smi else None
    def start(s):
        """nvidia-smi keeps the card awake, so it only runs when the card already is"""
        if s.smi or s.failed > 2 or not any(c.kind == 'NVIDIA' and not c.asleep() for c in s.cards): return
        try: s.smi = subprocess.Popen(['nvidia-smi', '--query-gpu=' + NV, '--format=csv,noheader,nounits', '-l', str(max(1, round(s.every)))], stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
        except OSError: s.failed = 9
    def take(s):
        b = os.read(s.fd(), 65536)
        if not b: s.stop(); s.failed += 1; s.seen = {}; return
        *full, s.rest = (s.rest + b).split(b'\n')
        for l in full:
            if g := nvidia(l.decode(errors='replace')): s.seen[g[0]] = g[1]
    def look(s): return [g for c in s.cards for g in [s.seen.get(c.id) or c.look()] if g['asleep'] or any(g[k] is not None for k in ('load', 'used', 'temp', 'watt'))]
    def stop(s):
        if s.smi: s.smi.terminate(); s.smi.stdout.close(); s.smi.wait(); s.smi = None

# --- network and disks

def network(text, real):
    """bytes received and sent by the cards; bridges and tunnels would count the same bytes twice"""
    rows = {n.strip(): v.split() for l in text.splitlines() if ':' in l for n, v in [l.split(':', 1)]}
    use = [n for n in rows if n in real] or [n for n in rows if n != 'lo']
    return (sum(int(rows[n][0]) for n in use), sum(int(rows[n][8]) for n in use)) if use else None
def mounts(text):
    """[(source, place)], each disk once, at its shortest place"""
    best = {}
    for l in text.splitlines():
        a, _, b = l.partition(' - '); a, b = a.split(), b.split()
        if len(a) < 5 or len(b) < 2: continue
        place, src = (re.sub(r'\\(\d{3})', lambda m: chr(int(m[1], 8)), x).encode('latin-1', 'replace').decode(errors='replace') for x in (a[4], b[1]))
        if not (src.startswith('/dev/') or b[0] in ('zfs', 'bcachefs')) or re.match(r'/dev/(loop|zram|sr|fuse)', src) or b[0] in ('squashfs', 'iso9660', 'erofs'): continue
        if re.match(r'/(boot|efi)(/|$)|/(var/lib|snap|sysroot)/', place): continue
        if b[0] == 'zfs': src = src.split('/')[0]
        if src not in best or (len(place), place) < (len(best[src]), best[src]): best[src] = place
    return sorted(best.items(), key=lambda x: (x[1] != '/', x[1]))
def disk_io(text): return {f'{p[0]}:{p[1]}': (int(p[5]) * 512, int(p[9]) * 512) for p in map(str.split, text.splitlines()) if len(p) > 9}
def disks(io, old, dt):
    r = []
    for src, place in mounts(read(PROC + '/self/mountinfo')):
        try: v = os.statvfs(place)
        except OSError: continue
        if not v.f_blocks: continue
        try: d = os.stat(src).st_rdev; key = f'{os.major(d)}:{os.minor(d)}'
        except OSError: key = None
        used = (v.f_blocks - v.f_bfree) * v.f_frsize; known = key in io and key in old
        r.append(dict(place=place, used=used, total=used + v.f_bavail * v.f_frsize,
                      read=rate(io[key][0], old[key][0], dt) if known else None, write=rate(io[key][1], old[key][1], dt) if known else None))
    return r

# --- programs

def stat(pid):
    """name, parent, processor time, start, memory; the name may hold spaces and brackets"""
    t = read(f'{PROC}/{pid}/stat'); a, b = t.find('('), t.rfind(')')
    if a < 0 or b < 0: return None
    f = t[b + 2:].split()
    return (t[a + 1:b], int(f[1]), int(f[11]) + int(f[12]), int(f[19])) if len(f) > 21 else None
class Programs:
    def __init__(s): s.old = {}; s.known = {}; s.smooth = {}; s.at = 0; s.mine = os.getpid(); s.shell = os.getppid()
    def describe(s, pid, comm):
        """(owner, program file, name to show)"""
        try: uid = os.stat(f'{PROC}/{pid}').st_uid
        except OSError: return None
        try: exe = os.readlink(f'{PROC}/{pid}/exe').removesuffix(' (deleted)')
        except OSError: exe = ''
        name = os.path.basename(exe); args = read(f'{PROC}/{pid}/cmdline').split('\0')
        if not name: first = os.path.basename(args[0].split(' ')[0]); name = first if len(comm) == 15 and first.startswith(comm) else comm
        elif RUNNERS.match(name):
            own = next((a for a in args[1:4] if a and not a.startswith('-')), '')
            m = re.search(r'/([^/]+)(?:/resources)?/(?:app\.asar|resources/app)', ' '.join(args[1:4]))
            if m: name = m[1]
            elif own and '/' in own and os.path.basename(own): name = os.path.basename(own)
            elif not name.startswith(comm[:4]): name = comm
            exe = ''      # two scripts are two programs, also when one runs the other
        if not re.search(r'[^\W\d]{2}', name): name = os.path.basename(args[0]) or comm      # programs whose file is named after their version
        return uid, exe, name
    def look(s, cpus):
        now = time.monotonic(); dt = now - s.at; raw = {}; new = {}
        for p in names_of_processes():
            if not (st := stat(p)): continue
            key = (p, st[3], st[0]); k = s.known.get(key) or s.describe(p, st[0])
            if not k or st[1] == 2 or p == 2: continue      # the kernel's own threads
            m = read(f'{PROC}/{p}/statm').split()
            raw[p] = (st, k, (int(m[1]) - int(m[2])) * PAGE if len(m) > 2 else 0); new[key] = k
        s.known = new
        # the parts of one program (a browser has dozens) count together, under the first of them
        def top(p):
            if raw[p][0][1] == s.shell in raw and raw[p][1][2] in OURS: return s.shell
            for _ in range(64):
                up = raw[p][0][1]
                if up not in raw or not raw[p][1][1] or raw[up][1][:2] != raw[p][1][:2]: break
                p = up
            return p
        keep = set(); p = s.mine
        while p in raw: keep.add(p); p = raw[p][0][1]
        rows = {}
        for p, (st, k, mem) in raw.items():
            if p == s.mine or st[1] == s.mine: continue
            t = top(p); r = rows.setdefault(t, dict(pid=t, start=raw[t][0][3], name='Avela' if t == s.shell and raw[t][1][2] == 'quickshell' else raw[t][1][2], parts=0, cpu=0, mem=0, mine=raw[t][1][0] == ME, keep=t in keep or raw[t][0][0] in KEEP or raw[t][1][2] in KEEP or raw[t][1][2].startswith(PORTALS)))
            r['parts'] += 1; r['mem'] += mem; before = s.old.get((p, st[3]))
            if before is not None and dt > 0: r['cpu'] += 100 * (st[2] - before) / TICK / dt / cpus
        ready = bool(s.old); s.old = {(p, x[0][3]): x[0][2] for p, x in raw.items()}; s.at = now
        for t, r in rows.items():      # the middle of now and before, so that the list stays calm
            key = (t, r['start']); r['cpu'] = min(100, r['cpu'])
            if key in s.smooth: r['cpu'] = (r['cpu'] + s.smooth[key]) / 2
        s.smooth = {(t, r['start']): r['cpu'] for t, r in rows.items()} if ready else {}
        out = {}
        for by in ('cpu', 'mem'):
            for r in sorted(rows.values(), key=lambda r: (-round(r[by], 1), -r['mem']))[:9]: out[r['pid']] = r
        for r in out.values(): r['cpu'] = round(r['cpu'], 1); r['id'] = f"{r['pid']} {r['start']}"; keep = r.pop('keep'); r['can'] = r['mine'] and not keep
        return dict(ready=ready, list=list(out.values()))
def names_of_processes():
    try: return [int(n) for n in os.listdir(PROC) if n.isdigit()]
    except OSError: return []
def end(pid, start, kept):
    """asks once, politely. The handle keeps the number from passing to another process between the check and the signal."""
    if pid <= 1 or pid in kept: return 'kept'
    try: fd = os.pidfd_open(pid)
    except ProcessLookupError: return 'gone'
    except OSError: return 'failed'
    try:
        st = stat(pid)
        if not st or st[3] != start: return 'gone'
        if os.stat(f'{PROC}/{pid}').st_uid != ME or ME == 0: return 'foreign'
        if st[0] in KEEP: return 'kept'
        signal.pidfd_send_signal(fd, signal.SIGTERM); return 'asked'
    except ProcessLookupError: return 'gone'
    except OSError: return 'failed'
    finally: os.close(fd)
def ancestors():
    r, p = set(), os.getpid()
    while p > 1 and p not in r: r.add(p); st = stat(p); p = st[1] if st else 0
    return r

# ---

def main(every):
    def say(**k): sys.stdout.write(json.dumps(k, ensure_ascii=False, separators=(',', ':')) + '\n'); sys.stdout.flush()
    me = pwd.getpwuid(ME); info = read(PROC + '/cpuinfo')
    gpu, progs, sensor = Graphics(every), Programs(), cpu_sensor(); gpu.start(); atexit.register(gpu.stop)
    say(user=me.pw_gecos.split(',')[0].strip() or me.pw_name[:1].upper() + me.pw_name[1:], processor=cpu_name(info), cards=len(gpu.cards))
    clocks = [f for c in names(SYS + '/devices/system/cpu') if re.fullmatch(r'cpu\d+', c) for f in [f'{SYS}/devices/system/cpu/{c}/cpufreq/scaling_cur_freq'] if os.path.exists(f)]
    real = {n for n in names(SYS + '/class/net') if os.path.exists(f'{SYS}/class/net/{n}/device')}
    def counters(): return time.monotonic(), cpu_times(read(PROC + '/stat')), network(read(PROC + '/net/dev'), real), disk_io(read(PROC + '/diskstats'))
    old = counters(); gpu.look(); progs.look(max(1, len(old[1]) - 1)); lines, turn = b'', 0; due = time.monotonic() + .3
    while True:
        wait = due - time.monotonic()
        if wait > 0:
            fds = [0] + ([gpu.fd()] if gpu.smi else [])
            got, _, _ = select.select(fds, [], [], wait)
            if gpu.smi and gpu.fd() in got: gpu.take()
            if 0 in got:
                b = os.read(0, 4096)
                if not b: return gpu.stop()
                *full, lines = (lines + b).split(b'\n')
                for l in full:
                    if m := re.fullmatch(rb'end (\d{1,9}) (\d{1,20})', l): say(ended=f'{int(m[1])} {int(m[2])}', how=end(int(m[1]), int(m[2]), ancestors()))
            continue
        new = counters(); dt = new[0] - old[0]; cpus = [c for c in new[1] if c != 'cpu']
        speeds = [v for v in (number(f, 1e6) for f in clocks) if v]
        gpu.start()
        d = dict(cpu=load(new[1]['cpu'], old[1]['cpu']) if 'cpu' in old[1] and 'cpu' in new[1] else None, cores=[load(new[1][c], old[1][c]) for c in cpus if c in old[1]],
                 ghz=max(speeds, default=None), temp=number(sensor, 1000) if sensor else None, memory=memory(read(PROC + '/meminfo')), graphics=gpu.look(),
                 net=dict(down=rate(new[2][0], old[2][0], dt), up=rate(new[2][1], old[2][1], dt)) if new[2] and old[2] else None,
                 disks=disks(new[3], old[3], dt), up=float((read(PROC + '/uptime').split() or [0])[0]))
        if turn % 2 == 0: d['programs'] = progs.look(max(1, len(cpus)))      # the dearest part, so every other time
        say(**d); old = new; turn += 1; due = time.monotonic() + every

if __name__ == '__main__':
    signal.signal(signal.SIGTERM, lambda *_: sys.exit(0))
    try: main(min(60, max(.5, float(sys.argv[1]))) if len(sys.argv) > 1 else 2)
    except (BrokenPipeError, KeyboardInterrupt): os._exit(0)
