#!/usr/bin/env python3
"""Looks for what is wrong with this computer. Nothing is changed by looking, and only "internet" goes online.
doctor.py check TOPIC...    one line of JSON for each: {"topic", "results": [{"state", "text", "hint", "args", "fix", "page", "command", "admin", "private"}]}
                            sound internet bluetooth screen printing disk slow programs
                            state is ok, info, warn, bad or unknown; %1 in the text stands for the first of args; private: args may hold personal names
doctor.py fix WHAT [ARG]    one small change that can be taken back; {} or {"error"}
doctor.py space             what takes room: [{"kind", "name", "path", "size"}]
What cannot be looked at is "unknown", never "ok".
"""
import email.utils, http.client, json, os, re, shutil, socket, subprocess, sys, threading, time
from concurrent.futures import ThreadPoolExecutor
from urllib.parse import urlsplit

HOME, SYS, PROC, MODULES, PACMAN, RELEASE = os.path.expanduser('~'), '/sys', '/proc', '/usr/lib/modules', '/var/lib/pacman', '/etc/os-release'
HERE = os.path.dirname(os.path.abspath(__file__))

def run(*c, wait=3):
    """(end, words); the end is None when the program is missing or takes too long"""
    try: r = subprocess.run(c, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True, errors='replace', timeout=wait, env={**os.environ, 'LC_ALL': 'C.UTF-8'})
    except (OSError, subprocess.TimeoutExpired): return None, ''
    return r.returncode, r.stdout.strip() if r.returncode == 0 else (r.stderr or r.stdout).strip()
def out(*c, wait=3): e, t = run(*c, wait=wait); return t if e == 0 else ''
def table(*c, wait=3):
    try: return json.loads(out(*c, wait=wait))
    except ValueError: return None
def read(p):
    try:
        with open(p, errors='replace') as f: return f.read()
    except OSError: return ''
def names(p):
    try: return sorted(os.listdir(p))
    except OSError: return []
def say(state, text, hint='', *args, fix=None, page='', command='', admin=(), private=False):
    """fix is (words on the button, WHAT, ARG...); admin is what session/admin.py does in place of the command"""
    return dict(state=state, text=text, hint=hint, args=[str(a) for a in args], fix=fix and {'text': fix[0], 'do': list(fix[1:])}, page=page, command=command, admin=list(admin), private=private)
def unit(name, *user):
    """active, inactive, failed, or missing; empty when systemd does not answer"""
    t = out('systemctl', *user, 'show', '-p', 'LoadState', '-p', 'ActiveState', name); v = dict(l.split('=', 1) for l in t.splitlines() if '=' in l)
    return '' if not v else 'missing' if v.get('LoadState') == 'not-found' else v.get('ActiveState', '')
def bus(path, iface, prop, to, *where): m = re.match(r'\w+ (.*)', out('busctl', '--timeout=2', *(where or ['--system']), 'get-property', to, path, iface, prop)); return m[1].strip('"') if m else ''
def blocked(kind):
    """what keeps a radio off: hard (a switch on the computer), soft, or nothing"""
    r = [read(f'{SYS}/class/rfkill/{d}/{x}').strip() == '1' and x for d in names(SYS + '/class/rfkill') if read(f'{SYS}/class/rfkill/{d}/type').strip() == kind for x in ('hard', 'soft')]
    return 'hard' if 'hard' in r else 'soft' if 'soft' in r else ''

# --- sound

def sound():
    if not shutil.which('pactl'): return [say('unknown', 'Sound could not be checked', 'The program %1 is missing.', 'pactl')]
    info = table('pactl', '-f', 'json', 'info')
    if not info: return [say('bad', 'The sound service does not answer', 'Starting it again usually helps. What plays now stops for a moment.', fix=('Start sound again', 'restart-sound'))]
    sinks, cards = table('pactl', '-f', 'json', 'list', 'sinks'), table('pactl', '-f', 'json', 'list', 'cards') or []
    if sinks is None: return [say('unknown', 'The loudspeakers could not be read')]
    real = [s for s in sinks if s['name'] != 'auto_null']
    if not real:
        for c in cards:
            best = max((p for p in c.get('profiles', {}).items() if p[1].get('sinks') and p[1].get('available', True)), key=lambda p: p[1].get('priority', 0), default=None)
            if c.get('active_profile') == 'off' and best: return [say('bad', '%1 is switched off', 'It is there, but set not to play anything.', title(c), fix=('Switch it on', 'profile', c['name'], best[0]), private=True)]
        return [say('bad', 'No loudspeakers or headphones were found', 'Check the plug. A Bluetooth headset has to be connected first.', page='sound')]
    r, s = [], next((s for s in real if s['name'] == info.get('default_sink_name')), None)
    if not s: return [say('warn', 'No loudspeakers are chosen', 'Choose what should play.', page='sound')]
    port = next((p for p in s.get('ports') or [] if p['name'] == s.get('active_port')), {})
    other = next((o for o in real if o is not s and any(p.get('availability') == 'available' for p in o.get('ports') or [])), None)
    if port.get('availability') == 'not available':
        r.append(say('bad', 'Sound goes to %1, where nothing is plugged in', 'Another output is ready.' if other else 'Check the plug, or choose something else.', s.get('description', ''), title(other) if other else '', fix=('Play on %2', 'output', other['name']) if other else None, page='' if other else 'sound', private=True))
    loud = max([int(re.sub(r'\D', '', v.get('value_percent', '')) or 0) for v in (s.get('volume') or {}).values()] or [100])
    if s.get('mute'): r.append(say('bad', 'The sound is muted', fix=('Turn the sound on', 'unmute')))
    if loud == 0: r.append(say('bad', 'The volume is all the way down', fix=('Set it to 40%', 'volume')))
    elif loud < 10: r.append(say('warn', 'The volume is very low: %1%', '', loud, fix=('Set it to 40%', 'volume')))
    for c in cards:
        p, now = c.get('profiles') or {}, c.get('active_profile') or ''
        good = max((k for k in p if k.startswith('a2dp') and p[k].get('available', True)), key=lambda k: p[k].get('priority', 0), default=None)
        if c['name'].startswith('bluez') and re.match('headset|handsfree|hfp|hsp', now) and good:
            r.append(say('warn', '%1 sounds like a telephone', 'It is set for calls. For music its microphone has to rest.', title(c), fix=('Set it for music', 'profile', c['name'], good), private=True))
    if not r: r.append(say('ok', 'Sound plays on %1, volume %2%', 'Still quiet? Look at the volume of the program and at the knob on the loudspeakers.', title(s), loud, page='sound', private=True))
    mics = table('pactl', '-f', 'json', 'list', 'sources')
    if mics is not None:
        mics = [m for m in mics if not m['name'].endswith('.monitor') and m['name'] != 'auto_null.monitor']; m = next((m for m in mics if m['name'] == info.get('default_source_name')), None)
        if m and m.get('mute'): r.append(say('info', 'The microphone is muted', 'Others cannot hear you in a call.', fix=('Turn the microphone on', 'unmute-mic')))
    return r
def title(x): return x.get('description') or (x.get('properties') or {}).get('device.description') or x.get('name', '')

# --- internet

def site():
    """the home of this system; the only place, besides the one NetworkManager asks, that is contacted"""
    m = re.search(r'(?m)^HOME_URL="?([^"\n]+)', read(RELEASE)); return (urlsplit(m[1]).hostname if m else None) or 'kernel.org'
def timed(f, wait):
    """a name lookup cannot be stopped, so it is left behind"""
    r = []; t = threading.Thread(target=lambda: r.append(f()), daemon=True); t.start(); t.join(wait); return r[0] if r else None
def known(host):
    try: return bool(socket.getaddrinfo(host, 80, type=socket.SOCK_STREAM))
    except OSError: return False
def reached(host, port):
    try: socket.create_connection((host, port), 2).close(); return True
    except OSError: return False
def far_clock(host):
    """how many seconds this clock is ahead of the one of the site; None when it does not say"""
    try:
        c = http.client.HTTPConnection(host, 80, timeout=2.5); c.request('HEAD', '/', headers={'User-Agent': 'avela'}); d = c.getresponse().getheader('Date'); c.close()
        return time.time() - email.utils.parsedate_to_datetime(d).timestamp()
    except (OSError, http.client.HTTPException, TypeError, ValueError): return None

def internet():
    if not shutil.which('nmcli'): return [say('unknown', 'The network could not be checked', 'The program %1 is missing.', 'nmcli')]
    end, t = run('nmcli', '-t', '-f', 'TYPE,STATE,DEVICE', 'device')
    if end is None: return [say('unknown', 'The network could not be checked', 'It did not answer in time.')]
    if end: return [say('bad', 'The network service is not running', 'Without it there is no connection at all.', command='sudo systemctl enable --now NetworkManager', admin=['start', 'network'])]
    devs = [l.split(':', 2) for l in t.splitlines() if l.count(':') >= 2]
    cable, wifi = [d for d in devs if d[0] == 'ethernet'], [d for d in devs if d[0] == 'wifi']; on = [d for d in devs if d[0] in ('ethernet', 'wifi', 'gsm', 'cdma', 'bt') and d[1].split(' ')[0] == 'connected']
    if not cable and not wifi and not on: return [say('bad', 'No network card was found', 'If it is a USB one, plug it in again. After an update of the system a restart may be needed.')]
    r = []
    if not on:
        if out('nmcli', '-t', 'networking') == 'disabled': return [say('bad', 'All networks are switched off', '', fix=('Switch the network on', 'network-on'))]
        if any(d[1].startswith('connecting') for d in cable + wifi): return [say('warn', 'The network is still being connected', 'Wait a moment and check again. If it stays like this, the password may be wrong.', page='network')]
        if wifi:
            b = blocked('wlan')
            if b == 'hard': r.append(say('bad', 'Wi-Fi is switched off on the computer itself', 'Look for a switch at the side, or a key with an aerial or an aeroplane on it.'))
            elif b == 'soft' or out('nmcli', '-t', 'radio', 'wifi') == 'disabled': r.append(say('bad', 'Wi-Fi is switched off', '', fix=('Turn Wi-Fi on', 'wifi-on')))
            elif all(d[1] in ('unavailable', 'unmanaged') for d in wifi): r.append(say('bad', 'The Wi-Fi card is not ready', 'Restart the computer. If that does not help, its driver may be missing.'))
            else: r.append(say('bad', 'Not connected to any Wi-Fi', 'Choose your network and type its password.', page='network'))
        if cable:
            if all(d[1] == 'unavailable' for d in cable): r.append(say('info' if wifi else 'bad', 'No network cable is plugged in', '' if wifi else 'Check both ends of the cable, and that the router is on.'))
            else: r.append(say('bad', 'The cable is in, but not connected', 'Turn the connection on.', page='network'))
        return r
    way = 'cable' if any(d[0] == 'ethernet' for d in on) else 'Wi-Fi' if any(d[0] == 'wifi' for d in on) else 'phone'
    r.append(say('ok', {'cable': 'Connected by cable', 'Wi-Fi': 'Connected by Wi-Fi', 'phone': 'Connected through a phone'}[way]))
    routes = (table('ip', '-j', 'route', 'show', 'default') or []) + (table('ip', '-6', '-j', 'route', 'show', 'default') or [])
    host = site(); far = ('1.1.1.1', '9.9.9.9')
    with ThreadPoolExecutor(5) as pool:
        asked = pool.submit(out, 'nmcli', '-t', 'networking', 'connectivity', 'check', wait=5); name = pool.submit(timed, lambda: known(host), 3); away = [pool.submit(reached, h, 443) for h in far]
        gate = next((x['gateway'] for x in routes if x.get('gateway')), None); near = pool.submit(run, 'ping', '-c', '1', '-W', '1', gate) if gate else None
        state, named, beyond = asked.result(), name.result(), any(a.result() for a in away); close = near.result()[0] == 0 if near else None
    vpn = any(l.split(':')[0] in ('vpn', 'wireguard') for l in out('nmcli', '-t', '-f', 'TYPE', 'connection', 'show', '--active').splitlines())
    if state == 'portal': r.append(say('bad', 'This network wants you to log in first', 'Open the browser and go to any page. The login page of the hotel, train or café should appear.', fix=('Open the browser', 'browser')))
    elif named and (beyond or state == 'full'):
        r.append(say('ok', 'The internet answers')); d = far_clock(host)
        if d is not None and abs(d) > 300: r.append(say('bad', 'The clock of this computer is wrong', 'Many pages refuse to open then. The clock can set itself.', command='sudo timedatectl set-ntp true', admin=['clock']))
    elif vpn: r.append(say('bad', 'The internet does not answer, and a VPN is on', 'Turn the VPN off and check again.', page='network'))
    elif beyond or state == 'full': r.append(say('bad', 'The internet is there, but names of pages are not found', 'Turn the connection off and on again. If that does not help, restart the router.', page='network'))
    elif not routes: r.append(say('bad', 'The router gave this computer no way out', 'Turn the connection off and on again. If that does not help, restart the router.', page='network'))
    elif close is False: r.append(say('bad', 'The router does not answer', 'Restart the router and wait two minutes.' if way == 'cable' else 'Go closer to it, or restart it and wait two minutes.'))
    else: r.append(say('bad', 'The router answers, but the internet behind it does not', 'Restart the router and wait two minutes. If that does not help, your provider may have a fault.'))
    return r

# --- bluetooth

def bluetooth():
    cards = [n for n in names(SYS + '/class/bluetooth') if re.fullmatch(r'hci\d+', n)]; b = blocked('bluetooth'); service = unit('bluetooth.service')
    if b == 'hard': return [say('bad', 'Bluetooth is switched off on the computer itself', 'Look for a switch at the side, or a key with an aerial or an aeroplane on it.')]
    if not cards and not b: return [say('info', 'No Bluetooth was found in this computer', 'A small USB adapter adds it. If it was there before, turn the computer all the way off and on again.')]
    if service == 'missing': return [say('bad', 'The Bluetooth service is not installed', '', command=('sudo pacman -Syu --needed' if shutil.which('pacman') else 'sudo apt install') + ' bluez && sudo systemctl enable --now bluetooth' if shutil.which('pacman') or shutil.which('apt-get') else '', admin=['install', 'bluez'])]
    if service and service != 'active': return [say('bad', 'The Bluetooth service is not running', '', command='sudo systemctl enable --now bluetooth', admin=['start', 'bluetooth'])]
    if b == 'soft': return [say('bad', 'Bluetooth is switched off', '', fix=('Turn Bluetooth on', 'bluetooth-on'))]
    on = [bus('/org/bluez/' + c, 'org.bluez.Adapter1', 'Powered', 'org.bluez') for c in cards]
    if 'true' not in on: return [say('bad', 'Bluetooth is switched off', '', fix=('Turn Bluetooth on', 'bluetooth-on'))] if 'false' in on else [say('unknown', 'Bluetooth did not answer')]
    r = [say('ok', 'Bluetooth is on')]
    if shutil.which('bluetoothctl'):
        known, now = (len(out('bluetoothctl', 'devices', x).splitlines()) for x in ('Paired', 'Connected'))
        if now: r.append(say('ok', 'Devices connected: %1', '', now, page='bluetooth'))
        elif known: r.append(say('info', 'Your devices are known, but none is connected', 'Turn the device on, bring it close and choose Connect.', page='bluetooth'))
        else: r.append(say('info', 'No device was added yet', 'Hold the Bluetooth button of the device until its light blinks, then choose Add device.', page='bluetooth'))
    return r

# --- screen and graphics

def screen():
    r = []; cards = {}
    for c in names(SYS + '/class/drm'):
        d = f'{SYS}/class/drm/{c}/device'
        if re.fullmatch(r'card\d+', c) and read(d + '/vendor'): cards[os.path.realpath(d)] = (read(d + '/vendor').strip(), os.path.basename(os.path.realpath(d + '/driver')))
    pci = SYS + '/bus/pci/devices'      # a card without a driver is only seen here
    for d in names(pci):
        if read(f'{pci}/{d}/class').startswith('0x03'): cards.setdefault(os.path.realpath(f'{pci}/{d}'), (read(f'{pci}/{d}/vendor').strip(), os.path.basename(os.path.realpath(f'{pci}/{d}/driver')) if os.path.exists(f'{pci}/{d}/driver') else ''))
    mine = os.uname().release; here = names(f'{MODULES}/{mine}')
    stale = bool(names(MODULES)) and 'kernel' not in here and 'modules.dep' not in here
    if stale: r.append(say('bad', 'The system was updated and needs a restart', 'The running kernel was replaced. Until the restart, new devices and sticks may not work.'))
    nv = [d for v, d in cards.values() if v == '0x10de']
    if nv:
        loaded = read(SYS + '/module/nvidia/version').strip(); there = (re.search(r'\d+(\.\d+)+', out('pacman', '-Q', 'nvidia-utils')) or [''])[0]
        if loaded and there and loaded != there: r.append(say('bad', 'The NVIDIA driver was updated and needs a restart', 'Version %1 is running, version %2 is installed.', loaded, there))
        elif there and not loaded and not stale and not any(nv): r.append(say('bad', 'The NVIDIA driver is installed but not running', 'Restart the computer. If that does not help, the driver does not fit this kernel: update the system.'))
        elif 'nouveau' in nv: r.append(say('info', 'The NVIDIA card runs with the free driver', 'That is fine for daily work. Games may be faster with the driver from NVIDIA.'))
    if any(not d for v, d in cards.values()) and not nv and not stale: r.append(say('warn', 'A graphics card has no driver', 'Update the system and restart the computer.'))
    said = out('busctl', '--user', '--timeout=2', 'call', os.environ.get('AVELA_KWIN') or 'org.kde.KWin', '/KWin', 'org.kde.KWin', 'supportInformation'); m = re.search(r'OpenGL renderer string: (.*?)\\n', said)
    if m and re.search(r'llvmpipe|softpipe|swrast', m[1]): r.append(say('warn', 'The processor draws the picture, not the graphics card', 'Everything works, but slowly. The graphics driver is missing or does not fit. Update the system and restart.'))
    elif re.search(r'Compositing Type: QPainter', said): r.append(say('warn', 'The processor draws the picture, not the graphics card', 'Everything works, but slowly. The graphics driver is missing or does not fit. Update the system and restart.'))
    elif m: r.append(say('ok', 'The graphics card draws the picture'))
    else: r.append(say('unknown', 'KWin did not say how the picture is drawn'))
    n = sum(read(f'{SYS}/class/drm/{c}/status').strip() == 'connected' for c in names(SYS + '/class/drm') if '-' in c)
    if n: r.append(say('ok', 'Screens connected: %1', 'One is missing? Check its cable and that it is on, then look at the page Display.', n, page='screen'))
    return r

# --- printing

def printing():
    d = table('python3', '-I', HERE + '/printers.py', 'list', wait=8)
    if not isinstance(d, dict) or 'service' not in d: return [say('unknown', 'Printing could not be checked')]
    if d['service'] == 'missing': return [say('info', 'Printing is not set up on this computer', 'The page Printers shows how.', page='printers')]
    if d['service'] == 'off': return [say('bad', 'The print service is not running', 'The page Printers shows how to start it.', page='printers')]
    if not d['printers']: return [say('warn', 'No printers yet', 'Turn the printer on and add it.', page='printers')]
    r = []; bad = {'paused': ('%1 is paused', 'Let it go on, on the page Printers.'), 'trouble': ('%1 needs your attention', 'Look at its display: paper, ink or an open door.')}
    for p in d['printers']:
        if p['state'] in bad: r.append(say('bad', *bad[p['state']], p['name'], page='printers', private=True))
    if d['jobs'] and not any(p['state'] == 'printing' for p in d['printers']): r.append(say('warn', 'Pages waiting to be printed: %1', 'Is the printer on and connected?', len(d['jobs']), page='printers'))
    if not r: r.append(say('ok', 'Printers ready: %1', '', len(d['printers']), page='printers'))
    return r

# --- disk

def size(n):
    for u in ('B', 'KB', 'MB', 'GB'):
        if n < 1000: return f'{n:.0f} {u}' if u != 'GB' or n >= 10 else f'{n:.1f} GB'
        n /= 1000
    return f'{n:.1f} TB'
# name: [full, nearly full, room, too many files]
DISKS = {k: [k + ' ' + x for x in ('is full', 'is nearly full', 'has room', 'holds too many small files')] for k in ('The disk of the system', 'The disk with your files', 'The small disk for starting')}
def disk():
    r, seen = [], set(); start = DISKS['The small disk for starting']
    for p, name in (('/', DISKS['The disk of the system']), (HOME, DISKS['The disk with your files']), ('/boot', start), ('/boot/efi', start), ('/efi', start)):
        try: s, dev = os.statvfs(p), os.stat(p).st_dev
        except OSError: continue
        whole = s.f_blocks * s.f_frsize; free = s.f_bavail * s.f_frsize; key = (whole, s.f_bfree)      # btrfs gives each part a number of its own
        if dev in seen or key in seen or not whole: continue
        seen |= {dev, key}; small = name is start; low, none = (min(whole * .1, 60e6), min(whole * .03, 20e6)) if small else (min(whole * .1, 20e9), min(whole * .03, 3e9))
        if free < none: r.append(say('bad', name[0], 'Free: %1 of %2. Updates may fail. Old kernels take the room.' if small else 'Free: %1 of %2. Programs may stop and files may not be saved.', size(free), size(whole)))
        elif free < low: r.append(say('warn', name[1], 'Free: %1 of %2', size(free), size(whole)))
        elif not small: r.append(say('ok', name[2], 'Free: %1 of %2', size(free), size(whole)))
        if s.f_files and s.f_favail < s.f_files * .02: r.append(say('bad', name[3], 'There is room, but no new files fit. Old caches are often the reason.'))
    for l in read(PROC + '/mounts').splitlines():
        d = l.split()
        if len(d) > 3 and d[1] in ('/', HOME) and 'ro' in d[3].split(','): r.append(say('bad', 'The disk can only be read, not written', 'The system protects it after an error. Save what you can somewhere else and restart the computer.'))
    return r or [say('unknown', 'The disk could not be checked')]
def heavy(p, wait):
    """[(folder, bytes)] of what is in a folder, as far as it could be counted in time"""
    try: r = subprocess.run(['du', '-x', '-B1', '-d1', '--', p], stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True, errors='surrogateescape', timeout=wait).stdout
    except subprocess.TimeoutExpired as e: r = (e.stdout or b'').decode(errors='surrogateescape')
    except OSError: r = ''
    return [(b, int(a)) for a, b in (l.split('\t', 1) for l in r.splitlines() if '\t' in l) if a.isdigit() and b != p]
def space():
    data = os.environ.get('XDG_DATA_HOME') or HOME + '/.local/share'; cache = '/var/cache/pacman/pkg'
    with ThreadPoolExecutor(3) as pool:
        mine, bin_, pkgs = pool.submit(heavy, HOME, 12), pool.submit(heavy, data + '/Trash', 5), pool.submit(lambda: sum(e.stat().st_size for e in os.scandir(cache)) if os.path.isdir(cache) else 0)
    r = [dict(kind='folder', name=os.path.basename(p).encode(errors='replace').decode(), path=p.encode(errors='replace').decode(), size=n) for p, n in sorted(mine.result(), key=lambda x: -x[1])[:5] if n > 5e7]
    t = sum(n for p, n in bin_.result())
    if t > 1e5: r.append(dict(kind='trash', name='', path='trash:/', size=t))
    try: n = pkgs.result()
    except OSError: n = 0
    if n > 1e8: r.append(dict(kind='packages', name='', path=cache, size=n))
    if names('/etc/snapper/configs') or os.path.isdir('/timeshift'): r.append(dict(kind='snapshots', name='', path='', size=0))
    return r

# --- slow

def ticks():
    r = {}
    for p in names(PROC):
        if p.isdigit():
            t = read(f'{PROC}/{p}/stat'); a = t.rfind(')')
            if a > 0: f = t[a + 2:].split(); r[p] = (t[t.find('(') + 1:a], int(f[11]) + int(f[12]), int(f[21]) * os.sysconf('SC_PAGE_SIZE'))
    return r
def program(p, short):
    """its name as in the menu of the task manager; the kernel cuts it after 15 letters"""
    try: n = os.path.basename(os.readlink(f'{PROC}/{p}/exe')).replace(' (deleted)', '')
    except OSError: return short
    return short if re.match(r'(python|perl|node|electron|bash|sh|java|wine)[\d.]*', n) else n
def written():
    """[name, bytes, hours] of your programs that keep writing to the disk: a hundred gigabytes and more, twenty an hour. It wears an SSD out and nobody sees it"""
    r = []; up = float((read(PROC + '/uptime').split() or ['0'])[0])
    for p in names(PROC):
        v = dict(re.findall(r'^(\w+): (\d+)$', read(f'{PROC}/{p}/io'), re.M)) if p.isdigit() else {}      # only your own can be read
        n = int(v.get('write_bytes', 0)) - int(v.get('cancelled_write_bytes', 0))
        if n < 100e9: continue
        t = read(f'{PROC}/{p}/stat'); a = t.rfind(')'); f = t[a + 2:].split()
        if a < 0 or len(f) < 20: continue
        h = max(.1, (up - int(f[19]) / os.sysconf('SC_CLK_TCK')) / 3600)
        if n / h >= 20e9: r.append((program(p, t[t.find('(') + 1:a]), n, h))
    return sorted(r, key=lambda x: -x[1])[:3]
def crowded():
    """folders in yours with so many files that searching them all the time costs more than it helps"""
    r, end = [], time.monotonic() + 4
    for d in names(HOME):
        p = f'{HOME}/{d}'; n = 0
        if d[0] == '.' or os.path.islink(p) or not os.path.isdir(p): continue
        for _, _, f in os.walk(p):
            n += len(f)
            if n > 50000: r.append(d); break
            if time.monotonic() > end: return r
    return r
def slow():
    r = []; a, start = ticks(), time.monotonic(); time.sleep(.8); b, dt = ticks(), time.monotonic() - start; cores = os.cpu_count() or 1
    load, room = {}, {}
    for p, (n, t, m) in b.items():
        n = program(p, n); room[n] = room.get(n, 0) + m
        if p in a: load[n] = load.get(n, 0) + (t - a[p][1]) / os.sysconf('SC_CLK_TCK') / dt
    if not b: return [say('unknown', 'The programs could not be read')]
    busy, most = sum(load.values()) / cores, max(load, key=load.get, default='')
    if busy > .85: r.append(say('bad', 'The processor is fully busy, most of all with %1', 'Wait until it is done, or close it. The system panel at the top left shows more.', most))
    elif most and load[most] > max(.9, cores * .4): r.append(say('warn', '%1 works hard right now', 'It uses %2% of the processor.', most, min(100, round(load[most] / cores * 100))))
    v = {k: int(n) * 1024 for k, n in re.findall(r'^(\w+):\s+(\d+) kB', read(PROC + '/meminfo'), re.M)}; big = max(room, key=room.get, default='')
    if v.get('MemTotal') and 'MemAvailable' in v:
        free = v['MemAvailable'] / v['MemTotal']; swap = v.get('SwapTotal', 0) - v.get('SwapFree', 0)
        if free < .07: r.append(say('bad', 'The memory is full, most of all with %1', 'Close programs or browser tabs you do not need.', big))
        elif free < .15: r.append(say('warn', 'The memory is nearly full, most of all with %1', 'Close programs or browser tabs you do not need.', big))
        elif swap > v['MemTotal'] * .5: r.append(say('info', 'Much was moved out of the memory', 'What was not used for a while needs a moment to come back.'))
    else: r.append(say('unknown', 'The memory could not be read'))
    m = re.search(r'some avg10=([\d.]+)', read(PROC + '/pressure/io'))
    if m and float(m[1]) > 40: r.append(say('warn', 'Programs are waiting for the disk', 'Something copies or reads a lot. It gets better when that is done.'))
    for n, size, h in written():
        a = (n, round(size / 1e9), max(1, round(h))); text = '%1 has written %2 GB to the disk in %3 h'
        if n != 'baloo_file': r.append(say('warn', text, 'That is unusually much and wears the disk out. If you do not know why, close it and start it again.', *a)); continue
        big = crowded() if shutil.which('balooctl6') else []
        r.append(say('warn', text, 'It is the file search of KDE. These folders have very many files: %4. Without them it comes to rest; your files stay as they are.' if big else 'It is the file search of KDE. Files that change all the time keep it busy.', *a, ', '.join(big), fix=('Leave them out of the search', 'search-less', *big) if big else None, private=True))
    hot = []
    for h in names(SYS + '/class/hwmon'):
        d = f'{SYS}/class/hwmon/{h}'
        if read(d + '/name').strip() in ('coretemp', 'k10temp', 'zenpower', 'cpu_thermal'): hot += [int(t) / 1000 for f in names(d) if re.fullmatch(r'temp\d+_input', f) for t in [read(f'{d}/{f}').strip()] if t.lstrip('-').isdigit()]
    if hot and max(hot) >= 92: r.append(say('bad', 'The processor is too hot: %1 °C', 'It slows down to protect itself. Clean the fans and keep the air free.', round(max(hot))))
    if bus('/net/hadess/PowerProfiles', 'net.hadess.PowerProfiles', 'ActiveProfile', 'net.hadess.PowerProfiles') == 'power-saver': r.append(say('info', 'The computer is set to save power', 'It works slower to use less.', page='power'))
    if not any(x['state'] in ('bad', 'warn', 'unknown') for x in r): r.insert(0, say('ok', 'The computer has power to spare', 'If one program is slow, close it and open it again.'))
    return r

# --- programs

def failed(*user):
    d = table('systemctl', *user, 'list-units', '--failed', '-o', 'json', '--no-pager')
    return None if d is None else sorted({re.sub(r'@.*', '', u['unit'].rsplit('.', 1)[0]) for u in d if not u['unit'].startswith(('app-', 'drkonqi', 'avela-weather.'))})
def programs():
    r = []; d = table('python3', '-I', HERE + '/crash.py', 'list', wait=6)
    if not isinstance(d, dict) or not d.get('sees'): r.append(say('unknown', 'Programs that closed by themselves could not be looked up', 'Your account may not read the journal of the system.'))
    else:
        apps = [c for c in d['list'] if c['app']]; rest = [c for c in d['list'] if not c['app']]
        if apps: r.append(say('warn' if any(c['times'] > 2 for c in apps) else 'info', 'Programs that closed by themselves this week: %1', 'Below you see which, and what happened.', len(apps)))
        else: r.append(say('ok', 'No program closed by itself this week'))
        if rest: r.append(say('info', 'Parts in the background that ended by themselves: %1', 'They usually start again on their own.', ', '.join(c['name'] for c in rest[:4]) + (' …' if len(rest) > 4 else '')))
    both = failed('--user'), failed('--system')
    if both == (None, None): r.append(say('unknown', 'The background services could not be read'))
    else:
        l = sorted({*(both[0] or []), *(both[1] or [])})
        if l: r.append(say('warn', 'Background services that did not start: %1', 'A restart of the computer often helps. For the others, copy the report and ask someone.', ', '.join(l[:4]) + (' …' if len(l) > 4 else '')))
        else: r.append(say('ok', 'All background services are well'))
    if os.path.exists(PACMAN + '/db.lck') and run('pgrep', '-x', 'pacman|pamac.*|packagekitd|yay|paru|octopi')[0] == 1: r.append(say('info', 'An installation was interrupted', 'New programs cannot be installed until the lock is taken away. If nothing is being installed now, in a terminal:', command=f'sudo rm {PACMAN}/db.lck'))
    key = next((n for n in names(PACMAN + '/local') if n.startswith('archlinux-keyring-')), None); m = re.search(r'%BUILDDATE%\n(\d+)', read(f'{PACMAN}/local/{key}/desc')) if key else None
    if m and time.time() - int(m[1]) > 200 * 86400: r.append(say('info', 'The system was not updated for a long time', 'If an update speaks of unknown signatures, this comes first, in a terminal:', command='sudo pacman -Sy archlinux-keyring && sudo pacman -Su'))
    return r

TOPICS = dict(sound=sound, internet=internet, bluetooth=bluetooth, screen=screen, printing=printing, disk=disk, slow=slow, programs=programs)
def look(t):
    try: return TOPICS[t]()
    except Exception as e: print(f'{t}: {type(e).__name__}: {e}', file=sys.stderr); return [say('unknown', 'This could not be checked')]

# --- small changes that can be taken back

def fix(what, *a):
    pa = lambda *c: run('pactl', *c)[0] == 0
    if what == 'unmute': return pa('set-sink-mute', '@DEFAULT_SINK@', '0')
    if what == 'volume': return pa('set-sink-volume', '@DEFAULT_SINK@', '40%')
    if what == 'unmute-mic': return pa('set-source-mute', '@DEFAULT_SOURCE@', '0')
    if what == 'output' and len(a) == 1: return pa('set-default-sink', a[0])
    if what == 'profile' and len(a) == 2: return pa('set-card-profile', *a)
    if what == 'restart-sound':
        u = [x for x in ('pipewire.service', 'pipewire-pulse.service', 'wireplumber.service', 'pulseaudio.service') if unit(x, '--user') == 'active' or x != 'pulseaudio.service' and unit(x, '--user') in ('failed', 'inactive')]
        ok = bool(u) and run('systemctl', '--user', 'restart', *u, wait=15)[0] == 0; time.sleep(1); return ok
    if what == 'network-on': return run('nmcli', 'networking', 'on', wait=8)[0] == 0
    if what == 'wifi-on':
        if blocked('wlan') == 'soft': run('rfkill', 'unblock', 'wlan')
        ok = run('nmcli', 'radio', 'wifi', 'on', wait=8)[0] == 0; time.sleep(3); return ok
    if what == 'bluetooth-on':
        if blocked('bluetooth') == 'soft': run('rfkill', 'unblock', 'bluetooth'); time.sleep(1)
        ok = [run('busctl', '--timeout=5', '--system', 'set-property', 'org.bluez', '/org/bluez/' + c, 'org.bluez.Adapter1', 'Powered', 'b', 'true', wait=8)[0] == 0 for c in names(SYS + '/class/bluetooth') if re.fullmatch(r'hci\d+', c)]; return any(ok)
    if what == 'browser': return run('xdg-open', 'http://' + site(), wait=8)[0] in (0, None)
    if what == 'search-less' and a:
        if not all(x and '/' not in x and x[0] != '.' and os.path.isdir(f'{HOME}/{x}') for x in a): return False
        ok = [run('balooctl6', 'config', 'add', 'excludeFolders', f'{HOME}/{x}', wait=30)[0] == 0 for x in a]
        return all(ok) and run('balooctl6', 'purge', wait=60)[0] == 0      # only the index, it is made anew
    if what == 'trash': return run('ktrash6', '--empty', wait=120)[0] == 0 if shutil.which('ktrash6') else run('gio', 'trash', '--empty', wait=120)[0] == 0
    sys.exit(__doc__)

if __name__ == '__main__':
    a = sys.argv[1:]
    if a[:1] == ['check'] and a[1:] and all(t in TOPICS for t in a[1:]):
        lock = threading.Lock()
        def one(t):
            d = json.dumps({'topic': t, 'results': look(t)})
            with lock: print(d, flush=True)
        with ThreadPoolExecutor(8) as pool: list(pool.map(one, dict.fromkeys(a[1:])))
        sys.stdout.flush(); os._exit(0)      # a name lookup may still be waiting
    elif a[:1] == ['fix'] and a[1:]: print(json.dumps({} if fix(*a[1:]) else {'error': 'That did not work.'}))
    elif a == ['space']: print(json.dumps(space()))
    else: sys.exit(__doc__)
