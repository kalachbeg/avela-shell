#!/usr/bin/env python3
"""What the settings app needs to know about Hyprland and the computer, and the way to change it.
settings.py state | info | layouts | pictures      read, as JSON
settings.py set KEY VALUE                           change at once, and keep it in ~/.config/avela/settings.lua
settings.py set screen NAME MODE SCALE              the same for a screen
settings.py try screen NAME MODE SCALE              change a screen without keeping it
"""
import fcntl, gettext, hashlib, json, os, platform, re, subprocess, sys
from urllib.parse import quote
HOME = os.path.expanduser('~'); FILE = HOME + '/.config/avela/settings.lua'

def out(*c):
    try: return subprocess.run(c, capture_output=True, text=True, timeout=6).stdout.strip()
    except (OSError, subprocess.TimeoutExpired): return ''
def read(p):
    try: return open(p, errors='replace').read()
    except OSError: return ''
def ask(*c):
    try: return json.loads(out('hyprctl', '-j', *c))
    except ValueError: return None

def layouts():
    """[id, name], a variant is written as in dk(mac)"""
    try: tr = gettext.translation('xkeyboard-config').gettext
    except OSError: tr = str
    t = read('/usr/share/X11/xkb/rules/evdev.lst'); r = []
    for part, rx in (('layout', r'^  (\w+) +(.+)$'), ('variant', r'^  ([\w-]+) +(\w+): (.+)$')):
        block = re.search(rf'(?ms)^! {part}\n(.*?)(?=^!|\Z)', t)
        for m in re.findall(rx, block[1] if block else '', re.M):
            r.append([m[0], tr(m[1])] if part == 'layout' else [f'{m[1]}({m[0]})', tr(m[2])])
    return sorted((x for x in r if x[0] != 'custom'), key=lambda x: x[1].lower())

# ---- what may be changed: a check of the value, and the Lua for it
def flag(v): return v in ('true', 'false')
def speed(v): return re.fullmatch(r'-?[01](\.[0-9]{1,2})?', v) and abs(float(v)) <= 1
def layout(v): return re.fullmatch(r'\w+(\([\w-]+\))?', v, re.A) and any(x[0] == v for x in layouts())
def keyboard(v): a, _, b = v.rstrip(')').partition('('); return f'hl.config({{ input = {{ kb_layout = "{a}", kb_variant = "{b}" }} }})'
KEYS = {
    'animations': (flag, lambda v: f'hl.config({{ animations = {{ enabled = {v} }} }})'),
    'speed': (speed, lambda v: f'hl.config({{ input = {{ sensitivity = {float(v):.2f} }} }})'),
    'accel': (flag, lambda v: 'hl.config({ input = { accel_profile = "%s" } })' % ('adaptive' if v == 'true' else 'flat')),
    'natural': (flag, lambda v: f'hl.config({{ input = {{ natural_scroll = {v} }} }})'),
    'touchnatural': (flag, lambda v: f'hl.config({{ input = {{ touchpad = {{ natural_scroll = {v} }} }} }})'),
    'layout': (layout, keyboard),
}
def screen_ok(n, m, s): return bool(re.fullmatch(r'[A-Za-z0-9._-]{1,64}', n) and re.fullmatch(r'[0-9]{3,5}x[0-9]{3,5}@[0-9]{1,3}(\.[0-9]{1,3})?', m) and re.fullmatch(r'[1-4](\.[0-9]{1,6})?', s))
def screen_lua(n, m, s): return f'hl.monitor({{ output = "{n}", mode = "{m}", position = "auto", scale = {s} }})'

def load():
    """the kept choices; they stand as JSON in the second line of the file"""
    try: d = json.loads(read(FILE).split('\n')[1][3:])
    except (ValueError, IndexError): d = {}
    if not isinstance(d, dict): d = {}
    r = {k: v for k, v in d.items() if k in KEYS and isinstance(v, str) and KEYS[k][0](v)}
    s = d.get('screens'); s = s if isinstance(s, dict) else {}
    r['screens'] = {n: v for n, v in s.items() if isinstance(v, list) and len(v) == 2 and all(isinstance(x, str) for x in v) and screen_ok(n, *v)}
    return r
def save(d):
    lua = [screen_lua(n, *v) for n, v in d['screens'].items()] + [KEYS[k][1](v) for k, v in d.items() if k in KEYS]
    with open(FILE + '.new', 'w') as f: f.write('-- Written by the settings app. Your own changes go in windows.lua.\n-- ' + json.dumps(d) + '\n' + '\n'.join(lua) + '\n')
    os.replace(FILE + '.new', FILE)
def change(keep, key, *v):
    if key == 'screen' and len(v) == 3 and screen_ok(*v): lua = screen_lua(*v)
    elif key in KEYS and len(v) == 1 and KEYS[key][0](v[0]): lua = KEYS[key][1](v[0])
    else: sys.exit('unknown key or invalid value')
    os.makedirs(os.path.dirname(FILE), exist_ok=True)
    with open(FILE + '.lock', 'w') as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        said = out('hyprctl', 'eval', lua)
        if said != 'ok': sys.exit(f'Hyprland did not accept it: {said}')
        if keep:
            d = load()
            if key == 'screen': d['screens'][v[0]] = list(v[1:])
            else: d[key] = v[0]
            save(d)

# ---- reading
def option(name):
    d = ask('getoption', name) or {}
    return next((v for k, v in d.items() if k not in ('option', 'set')), None)
def state():
    dev = ask('devices') or {}; lay = option('input:kb_layout') or 'us'; var = option('input:kb_variant') or ''
    screens = [{'name': m['name'], 'title': ' '.join(x for x in (m.get('make'), m.get('model')) if x) or m['name'], 'width': m['width'], 'height': m['height'],
                'rate': round(m['refreshRate'], 2), 'scale': m['scale'], 'modes': [x.removesuffix('Hz') for x in m.get('availableModes', [])]} for m in ask('monitors') or []]
    return {'ready': bool(screens), 'screens': screens, 'animations': bool(option('animations:enabled')), 'speed': float(option('input:sensitivity') or 0), 'accel': option('input:accel_profile') != 'flat',
            'natural': bool(option('input:natural_scroll')), 'touchnatural': bool(option('input:touchpad:natural_scroll')), 'touchpad': any('touchpad' in m['name'].lower() for m in dev.get('mice', [])),
            'layout': f'{lay}({var})' if var and ',' not in lay else lay}
def info():
    cpu = re.search(r'model name\s*: (.*)', read('/proc/cpuinfo')); mem = re.search(r'MemTotal:\s+(\d+)', read('/proc/meminfo')); st = os.statvfs('/')
    name = re.search(r'(?m)^PRETTY_NAME="?(.*?)"?$', read('/etc/os-release')); up = int(float(read('/proc/uptime').split()[0]))
    gpu = out('nvidia-smi', '--query-gpu=name', '--format=csv,noheader').split('\n')[0]
    if not gpu or 'failed' in gpu: gpu = ', '.join(re.findall(r'(?:VGA|3D|Display)[^"]*" "[^"]*" "([^"]*)"', out('lspci', '-mm')))
    ver = re.search(r'\d+\.\d+\.\d+', out('hyprctl', 'version'))
    return [['Computer', platform.node()], ['System', name[1] if name else ''], ['Processor', re.sub(r'\((R|TM)\)', '', cpu[1]) if cpu else ''], ['Graphics', gpu], ['Memory', f'{int(mem[1]) / 1048576:.0f} GB' if mem else ''],
            ['Disk', f'{(st.f_blocks - st.f_bfree) * st.f_frsize / 1e9:.0f} / {st.f_blocks * st.f_frsize / 1e9:.0f} GB'], ['Kernel', platform.release()], ['Hyprland', ver[0] if ver else ''], ['Uptime', f'{up // 3600} h {up % 3600 // 60} min']]
def pictures():
    """[file, small picture]: Avela's own, your pictures, then those of the system"""
    good = ('.png', '.jpg', '.jpeg', '.webp', '.jxl', '.avif'); r = []
    def here(d, deep=False):
        try: e = sorted(os.scandir(d), key=lambda x: x.name.lower())
        except OSError: return
        r.extend(x.path for x in e if x.is_file() and x.name.lower().endswith(good) and x.name[0] != '.')
        for x in e:
            if not x.is_dir() or x.name[0] == '.': continue
            if os.path.isdir(x.path + '/contents/images'):      # a KDE package: the same picture in many sizes
                for s in ('images', 'images_dark'):
                    p = f'{x.path}/contents/{s}'
                    f = [y.path for y in os.scandir(p) if y.name.lower().endswith(good)] if os.path.isdir(p) else []
                    if f: r.append(max(f, key=os.path.getsize))
            elif deep or re.search('wallpaper|background|baggrund|duvar', x.name.lower()): here(x.path)
    own = re.search(r'(?m)^XDG_PICTURES_DIR="(.*)"', read(HOME + '/.config/user-dirs.dirs')); own = own[1].replace('$HOME', HOME) if own else ''
    here(HOME + '/.local/share/wallpapers', True)
    for d in dict.fromkeys(os.path.realpath(x) for x in (own, HOME + '/Pictures') if x and os.path.realpath(x) != os.path.realpath(HOME)): here(d)
    here('/usr/share/wallpapers', True)
    def small(f):      # the small picture a file manager has made, when it is not older than the file
        n = hashlib.md5(('file://' + quote(f)).encode()).hexdigest() + '.png'
        for s in ('x-large', 'large'):
            t = f'{os.environ.get("XDG_CACHE_HOME") or HOME + "/.cache"}/thumbnails/{s}/{n}'
            if os.path.exists(t) and os.path.getmtime(t) >= os.path.getmtime(f): return t
        return f
    return [[f, small(f)] for f in list(dict.fromkeys(r))[:400]]

if __name__ == '__main__':
    a = sys.argv[1:]
    if a[:1] in (['set'], ['try']) and len(a) > 2: change(a[0] == 'set', *a[1:])
    elif len(a) == 1 and a[0] in ('state', 'info', 'layouts', 'pictures'): print(json.dumps(globals()[a[0]]()))
    else: sys.exit(__doc__)
