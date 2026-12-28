#!/usr/bin/env python3
"""Programs that ended by themselves, from the journal of the system: crashes (systemd-coredump) and those stopped because the memory was full.
crash.py list           {"sees", "list": [CRASH + "times"]} of the last week, the newest first; sees: this account may read the journal
crash.py one CURSOR     the CRASH of one line of the journal
CRASH: {"id", "name", "icon", "app", "gone", "why", "time", "details"}
  id: its desktop file; app: it is in the menu, not a part of the background; gone: nothing of it runs any more; why: an English sentence; details: for people who help, without names and folders of yours
"""
import json, os, platform, pwd, re, socket, subprocess, sys, time

HOME, PROC, CGROUPS = os.path.expanduser('~'), '/proc', '/sys/fs/cgroup'
DUMP, FULL, OOMD = 'fc2e22bc6ee647b6b90729ab34a250b1', 'fe6faa94e7774663a0da52717891d8ef', 'd989611b15e44c9dbf31e3c81256e4ed'      # the kinds of lines systemd writes
KINDS = [f'MESSAGE_ID={DUMP}', '+', f'MESSAGE_ID={FULL}', '+', f'MESSAGE_ID={OOMD}']
FIELDS = 'MESSAGE,MESSAGE_ID,COREDUMP_EXE,COREDUMP_COMM,COREDUMP_PID,COREDUMP_UID,COREDUMP_SIGNAL,COREDUMP_SIGNAL_NAME,COREDUMP_USER_UNIT,COREDUMP_CGROUP,COREDUMP_ENVIRON,COREDUMP_TIMESTAMP,USER_UNIT,_UID,_BOOT_ID'
RUNNERS = re.compile(r'^(python|perl|ruby|node|java|bash|dash|zsh|fish|sh|gjs|electron|wine|bwrap|env|qml|quickshell)[\d.]*$')
WHY = {4: 'It hit an error inside itself and could not go on.', 5: 'It hit an error inside itself and could not go on.', 6: 'It noticed that something was wrong inside and stopped itself.', 7: 'It could not read something it needed, maybe a file that changed or a disk that was taken out.',
       8: 'It hit an error inside itself and could not go on.', 9: 'Something else on the computer stopped it.', 11: 'It hit an error inside itself and could not go on.', 24: 'It used the processor longer than allowed.', 25: 'A file it wrote became larger than allowed.', 31: 'It tried something the system does not allow, and was stopped.'}
MEMORY = 'The memory of the computer was full, so the system stopped it. Close other programs before you open it again.'

def out(*c, wait=5):
    try: return subprocess.run(c, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True, errors='replace', timeout=wait, env={**os.environ, 'LC_ALL': 'C.UTF-8'}).stdout
    except (OSError, subprocess.TimeoutExpired): return ''
def read(p):
    try:
        with open(p, errors='replace') as f: return f.read()
    except OSError: return ''
def text(v): return v if isinstance(v, str) else bytes(x for x in v if isinstance(x, int)).decode(errors='replace') if isinstance(v, list) else ''
def journal(*a):
    r = []
    for l in out('journalctl', '-q', '--no-pager', '-o', 'json', '--output-fields=' + FIELDS, *a).splitlines():
        try: r.append({k: text(v) for k, v in json.loads(l).items()})
        except (ValueError, AttributeError): pass
    return r

# --- which program it was

def folders():
    data = [os.environ.get('XDG_DATA_HOME') or HOME + '/.local/share', *(os.environ.get('XDG_DATA_DIRS') or '/usr/local/share:/usr/share').split(':'), '/var/lib/flatpak/exports/share', HOME + '/.local/share/flatpak/exports/share']
    return list(dict.fromkeys(d + '/applications' for d in data if d))
def entries():
    """{id: what its desktop file says}; what comes first counts, as everywhere"""
    r = {}
    for d in folders():
        for at, _, files in os.walk(d):
            for f in files:
                if not f.endswith('.desktop'): continue
                n = os.path.relpath(f'{at}/{f}', d)[:-8].replace('/', '-')
                if n in r: continue
                head = re.split(r'(?m)^\[(?!Desktop Entry\])', read(f'{at}/{f}'))[0]; v = dict(l.split('=', 1) for l in head.splitlines() if re.match(r'(Name|Exec|Icon|NoDisplay|Hidden|Terminal|Categories)=', l))
                x = re.sub(r'^\s*(env\s+)?(\w+=\S*\s+)*', '', v.get('Exec', '')); m = re.match(r'"([^"]+)"|(\S+)', x); prog = (m[1] or m[2]) if m else ''
                r[n] = dict(id=n, name=v.get('Name', n), icon=v.get('Icon', ''), exe=os.path.basename(prog), path=prog, app=v.get('NoDisplay') != 'true' and v.get('Hidden') != 'true', shell='TerminalEmulator' in v.get('Categories', ''))
    return r
def by_unit(u, all):
    """app-org.kde.kate@1a2b.service, app-org.kde.kate-1234.scope, app-gnome-org.kde.kate-1234.scope"""
    m = re.match(r'app-(.+?)(?:@[^@]*)?\.(?:service|scope)$', u)
    if not m: return None
    n = re.sub(r'\\x([0-9a-f]{2})', lambda x: chr(int(x[1], 16)), re.sub(r'-\d+$', '', m[1]))
    for t in (n, n.split('-', 1)[-1]):
        if t in all: return all[t]
def by_file(exe, all):
    n = os.path.basename(exe)
    if not n or RUNNERS.match(n): return None
    fits = [e for e in all.values() if e['exe'] and (e['exe'] == n or e['path'] == exe)]
    return max(fits, key=lambda e: (e['app'], e['id'].split('.')[-1].lower() == n.lower()), default=None)
def runs_on(group, files, dead):
    """something of the same program is still there: only a part of it ended, or it was started again"""
    if not re.fullmatch(r'/[^\0]+', group) or '/../' in group + '/': return False
    for p in read(CGROUPS + group + '/cgroup.procs').split():
        try: f = os.path.basename(os.readlink(f'{PROC}/{p}/exe')).replace(' (deleted)', '')
        except OSError: continue
        if p != dead and f in files: return True
    return False

# --- words

def clean(t):
    """without your name, the name of the computer and your folder"""
    user, name = pwd.getpwuid(os.getuid()).pw_name, pwd.getpwuid(os.getuid()).pw_gecos.split(',')[0]; host = socket.gethostname()
    t = t.replace(HOME, '~'); t = re.sub(r'/(run/media|home|media)/[^/\s:]+', r'/\1/…', t)
    for w, to in ((name, 'user'), (user, 'user'), (host, 'computer')):
        if len(w) > 1 and w not in ('linux', 'localhost', 'root'): t = re.sub(r'(?<![\w.-])' + re.escape(w) + r'(?![\w-])', to, t)
    return re.sub(r'\b[0-9a-fA-F]{2}(:[0-9a-fA-F]{2}){5}\b', '…', re.sub(r'[\w.+-]+@[\w-]+\.[\w.-]+', '…', t))
def package(exe):
    n = out('pacman', '-Qqo', '--', exe).strip().split('\n')[0] if exe.startswith('/') else ''
    return out('pacman', '-Q', '--', n).strip() if n else ''
def details(d, exe, when):
    system = re.search(r'(?m)^PRETTY_NAME="?(.*?)"?$', read('/etc/os-release')); m = d.get('MESSAGE', '')
    l = ['Program: ' + (exe or '?'), 'Package: ' + package(exe) if exe else '', 'End: ' + (d.get('COREDUMP_SIGNAL_NAME') or 'out of memory'), 'Time: ' + time.strftime('%Y-%m-%d %H:%M', time.localtime(when)),
         'System: ' + (system[1] if system else '?'), 'Kernel: ' + platform.release(), '', m[:6000]]
    return clean('\n'.join(x for i, x in enumerate(l) if x or i == 6)).strip()
def tell(d, all, full=True):
    dump = d.get('MESSAGE_ID') == DUMP; exe = d.get('COREDUMP_EXE', ''); u = d.get('COREDUMP_USER_UNIT' if dump else 'USER_UNIT', '')
    if dump and d.get('COREDUMP_UID') != str(os.getuid()) or not dump and not u: return None
    a, b = by_unit(u, all), by_file(exe, all)
    # a terminal or a file manager lends its unit to what is started in it
    e = b if a and a['shell'] or not a else a
    if a and b and a is not b and b['app'] and not a['shell'] and os.path.basename(exe) != a['exe']: e = b
    try: when = int(d.get('COREDUMP_TIMESTAMP') or d['__REALTIME_TIMESTAMP']) / 1e6
    except (KeyError, ValueError): when = 0
    if not e and not exe: return None
    n = e['name'] if e else os.path.basename(exe); sig = d.get('COREDUMP_SIGNAL', '')
    r = dict(id=e['id'] if e else '', name=n, icon=e['icon'] if e else '', app=bool(e and e['app']), why=WHY.get(int(sig) if sig.isdigit() else 0, WHY[11]) if dump else MEMORY, time=round(when))
    # started without a screen, by a script or for its version only: nobody saw a window close
    if dump and d.get('COREDUMP_ENVIRON') and not re.search(r'(?m)^(WAYLAND_)?DISPLAY=.', d['COREDUMP_ENVIRON']): r['app'] = False
    if full:
        group = d.get('COREDUMP_CGROUP') if dump else out('systemctl', '--user', 'show', '--value', '-p', 'ControlGroup', '--', u).strip()
        r['gone'] = not runs_on(group or '', {os.path.basename(exe), e['exe'] if e else ''} - {''}, d.get('COREDUMP_PID')); r['details'] = details(d, exe, when)
    return r
def week():
    sees = bool(out('journalctl', '-q', '--no-pager', '--system', '-n', '1', '-o', 'cat').strip()); all, r = entries(), {}
    for d in reversed(journal('--since', '-7d', '-n', '400', *KINDS)):
        c = tell(d, all, False)
        if not c: continue
        k = c['id'] or c['name']
        if k in r: r[k]['times'] += 1
        else: r[k] = {**c, 'times': 1, 'd': d}
    r = sorted(r.values(), key=lambda c: (not c['app'], -c['time']))[:12]
    for c in r: d = c.pop('d'); c['details'] = details(d, d.get('COREDUMP_EXE', ''), c['time'])
    return {'sees': sees, 'list': r}

if __name__ == '__main__':
    a = sys.argv[1:]
    if a == ['list']: print(json.dumps(week()))
    elif len(a) == 2 and a[0] == 'one':
        d = journal('--cursor=' + a[1], '-n', '+1'); print(json.dumps((tell(d[0], entries()) if d else None) or {}))
    else: sys.exit(__doc__)
