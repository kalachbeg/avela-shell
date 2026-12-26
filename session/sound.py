#!/usr/bin/env python3
"""Equaliser and quiet microphone, made only with what PipeWire ships.

  sound.py look                      what is on, and which package is missing for what
  sound.py noise on|off              takes noise and echo out of the microphone
  sound.py eq DEVICE on|off          the equaliser of one device
  sound.py eq DEVICE PRESET          flat, bass, voices, headphones
  sound.py eq DEVICE own G G G G G   five bands of your own, in dB
  sound.py who PID...                the names of programs that do not say theirs (Wine, Electron)

Each of the two runs as a PipeWire program of its own beside the sound server (avela-sound@.service), as a
"smart filter": WirePlumber puts it between the programs and the device. When it is off or breaks, WirePlumber
connects both directly again, so there is always sound, and the chosen device and its volume stay the same.
"""
import cmath, fcntl, glob, json, math, os, re, subprocess, sys

HOME = os.path.expanduser('~')
KEPT = HOME + '/.config/avela-sound.json'
RUN = HOME + '/.local/state/avela/sound'
UNIT = 'avela-sound@.service'
BANDS = (('bq_lowshelf', 80, .7), ('bq_peaking', 250, .8), ('bq_peaking', 1000, .8), ('bq_peaking', 3500, .8), ('bq_highshelf', 9000, .7))
PRESETS = {'flat': (0, 0, 0, 0, 0), 'bass': (6, 3, 0, 0, 0), 'voices': (-5, -1, 3, 4, 0), 'headphones': (4, 1, -1, 1, 3)}
MOST = 9      # dB up or down
HEAD = '''# written by Avela (session/sound.py), changes are lost
context.properties = { log.level = 0 }
context.spa-libs = { audio.convert.* = audioconvert/libspa-audioconvert support.* = support/libspa-support }
context.modules = [
  { name = libpipewire-module-rt args = {} flags = [ ifexists nofail ] }
  { name = libpipewire-module-protocol-native }
  { name = libpipewire-module-client-node }
  { name = libpipewire-module-adapter }
'''
NOISE = '''  { name = libpipewire-module-echo-cancel args = {
    monitor.mode = true audio.rate = 48000 audio.channels = 1 audio.position = [ MONO ]
    aec.args = { webrtc.noise_suppression = true webrtc.high_pass_filter = true webrtc.transient_suppression = true webrtc.gain_control = false }
    capture.props = { node.name = avela.mic.in node.passive = true state.restore-props = false state.restore-target = false }
    source.props = { node.name = avela.mic node.description = "Avela: quiet microphone" node.virtual = true state.restore-props = false filter.smart = true filter.smart.name = avela.mic }
    sink.props = { node.name = avela.mic.ear node.passive = true state.restore-props = false state.restore-target = false }
  } }
'''


def run(*cmd):
    try:
        return subprocess.run(cmd, capture_output=True, text=True, timeout=15)
    except (OSError, subprocess.TimeoutExpired):
        return subprocess.CompletedProcess(cmd, 1, '', '')


def nodes():
    try:
        return [(o['id'], o['info']['props']) for o in json.loads(run('pw-dump').stdout) if o.get('type', '').endswith(':Node') and (o.get('info') or {}).get('props')]
    except (ValueError, KeyError):
        return []


# ---- what was chosen
def bands(given):
    out = []
    for g in list(given)[:5]:
        try:
            g = float(g)
        except (TypeError, ValueError):
            g = 0
        out.append(round(max(-MOST, min(MOST, g if math.isfinite(g) else 0)), 1))
    return out + [0] * (5 - len(out))


def places(given):
    return [c for c in given if re.fullmatch(r'[A-Z0-9]{1,8}', str(c))][:16] or ['FL', 'FR']


def read():
    try:
        d = json.load(open(KEPT))
    except (OSError, ValueError):
        d = {}
    d = d if isinstance(d, dict) else {}
    eq, many = d.get('eq') if isinstance(d.get('eq'), dict) else {}, lambda v: v if isinstance(v, list) else []
    return {'noise': d.get('noise') is True, 'eq': {k: {'on': v.get('on') is True, 'preset': str(v.get('preset', 'flat')), 'bands': bands(many(v.get('bands'))), 'channels': places(many(v.get('channels')))}
                                                    for k, v in eq.items() if isinstance(v, dict)}}


def write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path + '.new', 'w') as f:
        f.write(text)
    os.replace(path + '.new', path)


# ---- the equaliser
def loudest(gains):
    """How much the bands together lift the loudest tone, in dB: that much everything is turned down, so nothing distorts."""
    def answer(kind, f0, q, gain, f):
        a, w = 10 ** (gain / 40), 2 * math.pi * f0 / 48000
        c, al, r = math.cos(w), math.sin(w) / (2 * q), 2 * math.sqrt(a) * math.sin(w) / (2 * q)
        if kind == 'bq_peaking':
            b, d = (1 + al * a, -2 * c, 1 - al * a), (1 + al / a, -2 * c, 1 - al / a)
        else:
            s = 1 if kind == 'bq_lowshelf' else -1
            b = (a * (a + 1 - s * (a - 1) * c + r), s * 2 * a * (a - 1 - s * (a + 1) * c), a * (a + 1 - s * (a - 1) * c - r))
            d = (a + 1 + s * (a - 1) * c + r, -s * 2 * (a - 1 + s * (a + 1) * c), a + 1 + s * (a - 1) * c - r)
        z = cmath.exp(-2j * math.pi * f / 48000)
        return 20 * math.log10(abs((b[0] + b[1] * z + b[2] * z * z) / (d[0] + d[1] * z + d[2] * z * z)))
    return max(0, *(sum(answer(*b, g, 20 * 1000 ** (i / 60)) for b, g in zip(BANDS, gains)) for i in range(61)))


def controls(gains):
    return {'pre:Mult': round(10 ** (-loudest(gains) / 20), 4), **{f'b{i}:Gain': float(g) for i, g in enumerate(gains)}}


def equaliser(device, e):
    c = controls(e['bands'])
    parts = ['{ type = builtin name = pre label = linear control = { Mult = %s Add = 0.0 } }' % c['pre:Mult']]
    parts += ['{ type = builtin name = b%d label = %s control = { Freq = %s Q = %s Gain = %s } }' % (i, kind, f, q, c[f'b{i}:Gain']) for i, (kind, f, q) in enumerate(BANDS)]
    links = ['{ output = "%s:Out" input = "b%d:In" }' % (f'b{i - 1}' if i else 'pre', i) for i in range(5)]
    name = lambda t: json.dumps(t, ensure_ascii=False)
    return f'''  {{ name = libpipewire-module-filter-chain args = {{
    node.description = "Avela: equaliser" audio.channels = {len(e['channels'])} audio.position = [ {' '.join(e['channels'])} ]
    filter.graph = {{ nodes = [ {' '.join(parts)} ] links = [ {' '.join(links)} ] }}
    capture.props = {{ node.name = {name('avela.eq.' + device)} media.class = Audio/Sink node.virtual = true state.restore-props = false filter.smart = true filter.smart.name = {name('avela.eq.' + device)} filter.smart.target = {{ node.name = {name(device)} }} }}
    playback.props = {{ node.name = {name('avela.eqout.' + device)} node.passive = true state.restore-props = false state.restore-target = false }}
  }} }}
'''


# ---- on and off
def service(name, text):
    """Runs the part with this configuration, or stops it when there is none. Says whether that worked."""
    unit, conf = f'avela-sound@{name}.service', f'{RUN}/{name}.conf'
    if not text:
        run('systemctl', '--user', 'disable', '--now', unit)
        if os.path.exists(conf):
            os.remove(conf)
        return True
    write(conf, HEAD + text + ']\n')
    own, ours = HOME + '/.config/systemd/user/' + UNIT, open(os.path.dirname(os.path.dirname(os.path.realpath(__file__))) + '/systemd/' + UNIT).read()
    if not os.path.exists(own) or open(own).read() != ours:
        write(own, ours)
        run('systemctl', '--user', 'daemon-reload')
    run('systemctl', '--user', 'reset-failed', unit)
    run('systemctl', '--user', 'enable', unit)
    return run('systemctl', '--user', 'restart', unit).returncode == 0


def missing():
    def there(var, kind, file):
        dirs = [os.environ[var]] if os.environ.get(var) else glob.glob(f'/usr/lib*/{kind}') + glob.glob(f'/usr/lib/*/{kind}')
        return any(os.path.exists(f'{d}/{file}') for d in dirs)
    module = lambda n: there('PIPEWIRE_MODULE_DIR', 'pipewire-0.3', f'libpipewire-module-{n}.so')
    plugin = lambda f: there('SPA_PLUGIN_DIR', 'spa-0.2', f)
    if not os.path.exists('/usr/share/wireplumber/scripts/linking/get-filter-from-target.lua'):      # smart filters came with 0.5
        return {'noise': 'wireplumber', 'eq': 'wireplumber'}
    return {'noise': '' if module('echo-cancel') and plugin('aec/libspa-aec-webrtc.so') else 'pipewire-audio',
            'eq': '' if module('filter-chain') and plugin('filter-graph/libspa-filter-graph-plugin-builtin.so') else 'pipewire'}


def change(what, *args):
    os.makedirs(RUN, exist_ok=True)
    lock = open(RUN + '/lock', 'w')
    fcntl.flock(lock, fcntl.LOCK_EX)
    d = read()
    if what == 'noise':
        d['noise'] = args[0] == 'on'
        ok = service('mic', NOISE if d['noise'] else '')
    else:
        device, how, own = args[0], args[1], args[2:]
        before = [k for k, v in d['eq'].items() if v['on']]
        e = d['eq'].setdefault(device, {'on': False, 'preset': 'flat', 'bands': [0] * 5, 'channels': ['FL', 'FR']})
        if how in ('on', 'off'):
            e['on'] = how == 'on'
        elif how == 'own':
            e.update(on=True, preset='own', bands=bands(own))
        else:
            e.update(on=True, preset=how, bands=list(map(float, PRESETS[how])))
        now, there = [k for k, v in d['eq'].items() if v['on']], nodes()
        for _, p in there:      # surround stays surround
            if p.get('node.name') == device:
                e['channels'] = places(re.findall(r'[A-Z0-9]+', str(p.get('audio.position', ''))))
        text, live = ''.join(equaliser(k, d['eq'][k]) for k in now), next((i for i, p in there if p.get('node.name') == 'avela.eq.' + device), None)
        if now == before and live is not None:      # only another curve: no need to interrupt the music
            write(RUN + '/eq.conf', HEAD + text + ']\n')
            values = ' '.join(f'"{k}" {v}' for k, v in controls(e['bands']).items())
            ok = run('pw-cli', 'set-param', str(live), 'Props', '{ params = [ ' + values + ' ] }').returncode == 0
        else:
            ok = service('eq', text) if now or before else True
    write(KEPT, json.dumps(d, indent=1, ensure_ascii=False) + '\n')
    return ok


# ---- names of programs
def part(pid, name):
    try:
        return open(f'/proc/{pid}/{name}', errors='replace').read(1 << 17)
    except OSError:
        return ''


def game(number):
    """The name of a Steam game, from its own files."""
    for base in (HOME + '/.local/share/Steam', HOME + '/.steam/steam', HOME + '/.var/app/com.valvesoftware.Steam/data/Steam'):
        try:
            folders = [base] + re.findall(r'"path"\s+"([^"]+)"', open(base + '/steamapps/libraryfolders.vdf', errors='replace').read())
        except OSError:
            continue
        for f in folders:
            try:
                return re.search(r'"name"\s+"([^"]+)"', open(f'{f}/steamapps/appmanifest_{number}.acf', errors='replace').read(1 << 16))[1]
            except (OSError, TypeError):
                pass
    return ''


def who(pid):
    env = dict(e.split('=', 1) for e in part(pid, 'environ').split('\0') if '=' in e)
    number = next((env[k] for k in ('SteamAppId', 'SteamGameId', 'STEAM_COMPAT_APP_ID') if re.fullmatch(r'[1-9]\d{0,9}', env.get(k, ''))), '')
    if number and (name := game(number)):
        return {'name': name, 'icon': 'steam_icon_' + number}
    words = []
    for p in (pid, (re.findall(r'^PPid:\s*(\d+)', part(pid, 'status'), re.M) or ['0'])[0]):      # sound comes from a child of the program
        words += part(p, 'cmdline').split('\0')
    for w in words:      # /usr/lib/NAME/app.asar, or its folder of settings
        m = re.search(r'/([^/]+)/(?:resources/)?app(?:\.asar)?$', w) or re.match(r'--user-data-dir=.*/([^/]+)/?$', w)
        if m and not re.match(r'electron\d*$', m[1]):
            return {'name': m[1], 'icon': ''}
    for w in words:
        if (m := re.search(r'([^/\\]+)\.exe$', w, re.I)) and m[1].lower() not in ('explorer', 'services', 'wine', 'start', 'steam', 'winedevice'):
            return {'name': m[1], 'icon': ''}
    return {'name': '', 'icon': ''}


def main(a):
    if a[:1] == ['who']:
        print(json.dumps({p: who(p) for p in a[1:40] if p.isdigit()}))
        return 0
    ok = True
    if a[:1] == ['noise'] and a[1:] in (['on'], ['off']):
        ok = change(*a)
    elif a[:1] == ['eq'] and len(a) >= 3 and a[1] and not a[1].startswith('avela.') and (a[2] in ('on', 'off', 'own') or a[2] in PRESETS):
        ok = change(*a)
    elif a != ['look']:
        print(__doc__, file=sys.stderr)
        return 2
    d = read()
    print(json.dumps({'noise': d['noise'], 'eq': d['eq'], 'missing': missing(), 'ok': ok}))
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
