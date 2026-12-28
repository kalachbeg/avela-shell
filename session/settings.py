#!/usr/bin/env python3
"""What the settings app needs to know about the computer and KDE's settings, and the way to change them. The values live where KDE keeps them, so they are the same in Plasma.
settings.py state | info | layouts | pictures | engine      read, as JSON
settings.py set KEY VALUE                           KEY: animations, pace, buttons (left or right), speed, accel, natural, touchnatural, layout,
                                                    layouts (all of them, the main one first, as in dk,tr(f)), layoutkey (true: Alt+Shift switches)
settings.py screen NAME MODE SCALE                  MODE as in 1920x1080@60
"""
import gettext, hashlib, json, os, platform, re, subprocess, sys
from urllib.parse import quote
HOME = os.path.expanduser('~'); CONFIG = os.environ.get('XDG_CONFIG_HOME') or HOME + '/.config'
KWIN = os.environ.get('AVELA_KWIN', 'org.kde.KWin')      # another name only in tests

def out(*c):
    try: return subprocess.run(c, capture_output=True, text=True, timeout=6).stdout.strip()
    except (OSError, subprocess.TimeoutExpired): return ''
def read(p):
    try: return open(p, errors='replace').read()
    except OSError: return ''
def conf(file, group, key):
    m = re.search(rf'(?ms)^\[{re.escape(group)}\]\n(.*?)(?=^\[|\Z)', read(f'{CONFIG}/{file}')); m = m and re.search(rf'(?m)^{key}=(.*)$', m[1])
    return m[1].strip() if m else ''
def keep(file, group, key, value):      # --notify: the programs that run hear of it
    r = subprocess.run(['kwriteconfig6', '--file', file, '--group', group, '--notify', '--key', key, *(['--', value] if value is not None else ['--delete', ''])], capture_output=True, text=True)
    if r.returncode: sys.exit(r.stderr.strip() or 'not saved')

def layouts():
    """[id, name, what else it may be looked for by], a variant is written as in dk(mac)"""
    def tongue(*l):
        try: return gettext.translation('xkeyboard-config', languages=l or None).gettext
        except OSError: return str
    tr, more = tongue(), [str, tongue('da'), tongue('tr')]      # who writes Turkish on a Danish desktop looks for Türkçe
    t = read('/usr/share/X11/xkb/rules/evdev.lst'); r = []
    for part, rx in (('layout', r'^  (\w+) +(.+)$'), ('variant', r'^  ([\w-]+) +(\w+): (.+)$')):
        block = re.search(rf'(?ms)^! {part}\n(.*?)(?=^!|\Z)', t)
        for m in re.findall(rx, block[1] if block else '', re.M):
            r.append([m[0] if part == 'layout' else f'{m[1]}({m[0]})', tr(m[-1]), '|'.join(dict.fromkeys(f(m[-1]) for f in more))])
    return sorted((x for x in r if x[0] != 'custom'), key=lambda x: x[1].lower())

# ---- mice and touchpads: KWin changes them at once and remembers each one in kcminputrc
AT = '/org/kde/KWin/InputDevice'
def props(path, iface, *names):
    r = subprocess.run(['busctl', '--user', '--json=short', 'get-property', KWIN, path, iface, *names], capture_output=True, text=True, timeout=6).stdout.split('\n')
    try: return [json.loads(x)['data'] for x in r if x]
    except ValueError: return []
def devices():
    """[path, is it a touchpad], real mice before what only counts as one, such as the receiver of a keyboard"""
    r = []
    for n in (props(AT, 'org.kde.KWin.InputDeviceManager', 'devicesSysNames') or [[]])[0]:
        p = props(f'{AT}/{n}', 'org.kde.KWin.InputDevice', 'pointer', 'touchpad', 'supportsPointerAcceleration')
        if len(p) == 3 and any(p[:2]): r.append((not p[2], f'{AT}/{n}', p[1]))
    return [x[1:] for x in sorted(r, key=lambda x: x[0])]
def device(touchpad, **values):
    sig = {bool: 'b', float: 'd'}
    for path, pad in devices():
        if pad != touchpad: continue
        for k, v in values.items():
            r = subprocess.run(['busctl', '--user', 'set-property', '--', KWIN, path, 'org.kde.KWin.InputDevice', k, sig[type(v)], str(v).lower()], capture_output=True, text=True)
            if r.returncode and 'upport' not in r.stderr: print(r.stderr.strip(), file=sys.stderr)      # some cannot do it

def middle(v):
    """the held middle button: Avela's own scrolling when the running KWin has it (session/scroll), else what KWin can do, which stops with the mouse"""
    tell = os.path.join(os.path.dirname(os.path.realpath(__file__)), 'scroll', 'tell')
    own = KWIN == 'org.kde.KWin' and subprocess.run([sys.executable, '-I', tell, 'ready'], capture_output=True).returncode == 0
    device(False, scrollOnButtonDown=v == 'true' and not own)
    if own: subprocess.run([sys.executable, '-I', tell, 'on' if v == 'true' else 'off'])

# ---- the keyboard: kxkbrc, as KDE's own page writes it. Other languages in the list stay, the chosen one becomes the first
def keyboard():
    if conf('kxkbrc', 'Layout', 'Use') == 'true': lay, var = conf('kxkbrc', 'Layout', 'LayoutList'), conf('kxkbrc', 'Layout', 'VariantList')
    else: v = lambda k: (re.search(rf'(?m)^{k}="?([\w,-]*)', read('/etc/vconsole.conf')) or ['', ''])[1]; lay, var = v('XKBLAYOUT'), v('XKBVARIANT')
    lay = [x for x in lay.split(',') if x] or ['us']; var = (var.split(',') + [''] * len(lay))[:len(lay)]
    return list(zip(lay, var))
def layout(v):
    a, _, b = v.rstrip(')').partition('('); now = keyboard(); new = (a, b)
    if new in now: now.remove(new)
    elif len(now) == 1: now = []      # only one: it is replaced
    boards([new, *now][:4])
def boards(new):
    old = keyboard(); names = dict(zip(old, conf('kxkbrc', 'Layout', 'DisplayNames').split(',')))      # the letters somebody chose for one stay with it
    for k, x in ('LayoutList', ','.join(l for l, _ in new)), ('VariantList', ','.join(v for _, v in new)), ('DisplayNames', ','.join(names.get(n, '') for n in new)), ('Use', 'true'): keep('kxkbrc', 'Layout', k, x)
    if len(old) < 2 <= len(new) and not switch(): layoutkey('true')
    else: reload()
def reload(): subprocess.run(['busctl', '--user', 'emit', '/Layouts', 'org.kde.keyboard', 'reloadConfig'])
def options(): return [x for x in conf('kxkbrc', 'Layout', 'Options').split(',') if x]
def switch(): return next((x[4:] for x in options() if x.startswith('grp:')), '')      # what changes from one to the next
def layoutkey(v):
    if v == 'true' and switch(): return
    rest = [x for x in options() if not x.startswith('grp:')]; keep('kxkbrc', 'Layout', 'Options', ','.join(rest + ['grp:alt_shift_toggle'] * (v == 'true'))); keep('kxkbrc', 'Layout', 'ResetOldOptions', 'true'); reload()
def split(v):
    """dk,tr(f) as [(dk, ''), (tr, f)]; None when one is unknown, there twice, or they are too many: KWin takes four"""
    l = v.split(','); known = {x[0] for x in layouts()}
    return [(a, b) for a, _, b in (x.rstrip(')').partition('(') for x in l)] if 0 < len(l) < 5 and len(set(l)) == len(l) and known.issuperset(l) else None

# ---- movement: KDE's own speed of animations; 0 is off. The speed from before comes back
SPEED = (os.environ.get('XDG_STATE_HOME') or HOME + '/.local/state') + '/avela/animation-speed'
def factor():
    try: return float(conf('kdeglobals', 'KDE', 'AnimationDurationFactor') or 1)
    except ValueError: return 1.0
def animations(v):
    if v == 'false':
        if factor(): os.makedirs(os.path.dirname(SPEED), exist_ok=True); open(SPEED, 'w').write(conf('kdeglobals', 'KDE', 'AnimationDurationFactor'))
        keep('kdeglobals', 'KDE', 'AnimationDurationFactor', '0')
    elif not factor(): keep('kdeglobals', 'KDE', 'AnimationDurationFactor', read(SPEED).strip() or None)

def pace(v): keep('kdeglobals', 'KDE', 'AnimationDurationFactor', f'{float(v):g}')

# ---- the side of the window buttons: ours on the left is close, minimise, maximise; on the right it is KDE's own order, or the one from before
FRAME = ('kwinrc', 'org.kde.kdecoration2'); ORDER = os.path.dirname(SPEED) + '/window-buttons'
def side(): return 'left' if 'X' in conf(*FRAME, 'ButtonsOnLeft') else 'right'
def buttons(v):
    if v == side(): return
    if v == 'left':
        os.makedirs(os.path.dirname(ORDER), exist_ok=True); open(ORDER, 'w').write(json.dumps([conf(*FRAME, 'ButtonsOnLeft'), conf(*FRAME, 'ButtonsOnRight')])); new = 'XIA', 'SM'
    else:
        try: new = json.loads(read(ORDER))
        except ValueError: new = '', ''
        if 'X' in new[0]: new = '', ''
    for k, x in zip(('ButtonsOnLeft', 'ButtonsOnRight'), new): keep(*FRAME, k, x or None)
    subprocess.run(['busctl', '--user', 'call', KWIN, '/KWin', 'org.kde.KWin', 'reconfigure'], capture_output=True)

def flag(v): return v in ('true', 'false')
KEYS = {
    'animations': (flag, animations),
    'pace': (lambda v: re.fullmatch(r'[0-3](\.[0-9]{1,2})?', v) and float(v) >= .2, pace),
    'buttons': (lambda v: v in ('left', 'right'), buttons),
    'speed': (lambda v: re.fullmatch(r'-?[01](\.[0-9]{1,2})?', v) and abs(float(v)) <= 1, lambda v: device(False, pointerAcceleration=float(v))),
    'accel': (flag, lambda v: device(False, **{'pointerAccelerationProfileAdaptive' if v == 'true' else 'pointerAccelerationProfileFlat': True})),
    'natural': (flag, lambda v: device(False, naturalScroll=v == 'true')),
    'wheel': (lambda v: re.fullmatch(r'[0-3](\.[0-9]{1,2})?', v) and .25 <= float(v) <= 3, lambda v: device(False, scrollFactor=float(v))),
    'middle': (flag, middle),
    'touchnatural': (flag, lambda v: device(True, naturalScroll=v == 'true')),
    'layout': (lambda v: re.fullmatch(r'\w+(\([\w-]+\))?', v, re.A) and any(x[0] == v for x in layouts()), layout),
    'layouts': (split, lambda v: boards(split(v))),
    'layoutkey': (flag, layoutkey),
}
def change(key, v):
    if key not in KEYS or not KEYS[key][0](v): sys.exit('unknown key or invalid value')
    KEYS[key][1](v)

# ---- screens, through KDE's own tool; KWin remembers them for this set of screens
def screens():
    try: return [o for o in json.loads(out('kscreen-doctor', '-j')).get('outputs', []) if o.get('enabled') and o.get('connected')]
    except ValueError: return []
def mode_of(o): return next((m for m in o['modes'] if m['id'] == o['currentModeId']), {'size': {'width': 0, 'height': 0}, 'refreshRate': 0})
def spell(m): return f"{m['size']['width']}x{m['size']['height']}@{round(m['refreshRate'], 2):g}"
def screen(name, mode, scale):
    if not re.fullmatch(r'[1-4](\.[0-9]{1,6})?', scale): sys.exit('invalid scale')
    all = screens(); o = next((o for o in all if o['name'] == name), None); m = o and next((m for m in o['modes'] if spell(m) == mode), None)
    if not m: sys.exit('no such screen or mode')
    was = mode_of(o)['size']; turned = o.get('rotation') in (2, 8); w, h = ('height', 'width') if turned else ('width', 'height')
    dx, dy = (round(m['size'][k] / float(scale)) - round(was[k] / o['scale']) for k in (w, h))
    do = [f"output.{name}.mode.{m['id']}", f'output.{name}.scale.{scale}']
    for x in all:      # what stands beside it moves along
        p = x['pos']; right = p['x'] >= o['pos']['x'] + round(was[w] / o['scale']); below = p['y'] >= o['pos']['y'] + round(was[h] / o['scale'])
        if x is not o and (right and dx or below and dy): do.append(f"output.{x['name']}.position.{p['x'] + dx * right},{p['y'] + dy * (below and not right)}")
    r = subprocess.run(['kscreen-doctor', *do], capture_output=True, text=True, timeout=15)
    if r.returncode: sys.exit(r.stderr.strip() or 'the screen did not change')

def state():
    s = [{'name': o['name'], 'width': (m := mode_of(o))['size']['width'], 'height': m['size']['height'], 'rate': round(m['refreshRate'], 2), 'scale': o['scale'], 'modes': list(dict.fromkeys(map(spell, o['modes'])))} for o in screens()]
    d = devices(); one = lambda pad: next((p for p, q in d if q == pad), None); lay, var = keyboard()[0]
    get = lambda p, *n: (props(p, 'org.kde.KWin.InputDevice', *n) if p else []) or [0.0] * len(n)
    speed, flat, natural, wheel = get(one(False), 'pointerAcceleration', 'pointerAccelerationProfileFlat', 'naturalScroll', 'scrollFactor')
    return {'ready': True, 'screens': s, 'animations': factor() > 0, 'pace': factor(), 'buttons': side(), 'speed': speed, 'accel': not flat, 'natural': bool(natural), 'wheel': wheel or 1.0, 'touchnatural': bool(get(one(True), 'naturalScroll')[0]), 'touchpad': bool(one(True)),
            'layout': f'{lay}({var})' if var else lay, 'layouts': ','.join(f'{a}({b})' if b else a for a, b in keyboard()), 'layoutkey': switch()}
def info():
    cpu = re.search(r'model name\s*: (.*)', read('/proc/cpuinfo')); mem = re.search(r'MemTotal:\s+(\d+)', read('/proc/meminfo')); st = os.statvfs('/')
    name = re.search(r'(?m)^PRETTY_NAME="?(.*?)"?$', read('/etc/os-release')); up = int(float(read('/proc/uptime').split()[0]))
    gpu = out('nvidia-smi', '--query-gpu=name', '--format=csv,noheader').split('\n')[0]
    if not gpu or 'failed' in gpu: gpu = ', '.join(re.findall(r'(?:VGA|3D|Display)[^"]*" "[^"]*" "([^"]*)"', out('lspci', '-mm')))
    ver = re.search(r'\d+\.\d+\.\d+', out('kwin_wayland', '--version'))
    return [['Computer', platform.node()], ['System', name[1] if name else ''], ['Processor', re.sub(r'\((R|TM)\)', '', cpu[1]) if cpu else ''], ['Graphics', gpu], ['Memory', f'{int(mem[1]) / 1048576:.0f} GB' if mem else ''],
            ['Disk', f'{(st.f_blocks - st.f_bfree) * st.f_frsize / 2**30:.0f} / {(st.f_blocks - st.f_bfree + st.f_bavail) * st.f_frsize / 2**30:.0f} GB'], ['Kernel', platform.release()], ['KWin', ver[0] if ver else ''], ['Uptime', f'{up // 3600} h {up % 3600 // 60} min']]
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

def engine():
    """[video, small picture, name]: what was subscribed to in Wallpaper Engine. Only videos: its scenes and web pages need the program itself"""
    r = {}; roots = [HOME + x for x in ('/.local/share/Steam', '/.steam/steam', '/.var/app/com.valvesoftware.Steam/.local/share/Steam')]
    for s in list(roots): roots += re.findall(r'"path"\s+"([^"]+)"', read(s + '/steamapps/libraryfolders.vdf'))
    for s in dict.fromkeys(os.path.realpath(x) for x in roots):
        for d in (s + '/steamapps/workshop/content/431960', s + '/steamapps/common/wallpaper_engine/projects/myprojects'):
            try: e = [x.path for x in os.scandir(d) if x.is_dir()]
            except OSError: continue
            for p in e:
                def inside(n, good):      # the list comes from strangers: a file of this folder, nothing else
                    f = os.path.realpath(os.path.join(p, n)) if isinstance(n, str) and n else ''
                    return f if f.startswith(os.path.realpath(p) + '/') and f.lower().endswith(good) and os.path.isfile(f) else ''
                try:
                    with open(p + '/project.json', encoding='utf-8-sig') as f: j = json.load(f)
                    if str(j.get('type')).lower() != 'video': continue
                    if str(j.get('contentrating') or 'Everyone').lower() != 'everyone': continue      # nothing for adults only on the settings page
                    v = inside(j.get('file'), ('.mp4', '.m4v', '.mkv', '.webm', '.mov', '.avi', '.ogv'))
                    if v: r[v] = [v, inside(j.get('preview'), ('.jpg', '.jpeg', '.png', '.gif', '.webp')), str(j.get('title') or os.path.basename(v))[:120]]
                except (OSError, ValueError, AttributeError): continue
    return sorted(r.values(), key=lambda x: x[2].lower())[:400]

if __name__ == '__main__':
    a = sys.argv[1:]
    if a[:1] == ['set'] and len(a) == 3: change(*a[1:])
    elif a[:1] == ['screen'] and len(a) == 4: screen(*a[1:])
    elif len(a) == 1 and a[0] in ('state', 'info', 'layouts', 'pictures', 'engine'): print(json.dumps(globals()[a[0]]()))
    else: sys.exit(__doc__)
