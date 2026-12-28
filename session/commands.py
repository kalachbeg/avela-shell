#!/usr/bin/env python3
"""The commands of Avela for the page "Command line" of the settings, and the parts of bin/avela that answer in words.
commands.py list            what may run there, as JSON. It is read from bin/avela, never kept here a second time
commands.py run TEXT        runs TEXT when it is one of them; it ends with 3 when it is not, with 4 when it belongs in a terminal
commands.py doctor [TOPIC]  what session/doctor.py finds, in words
commands.py facts           what helps others with a fault: versions and the graphics driver, no names, no paths, no numbers of devices
commands.py picture [NAME]  the file of a wallpaper; without a name the one in use
There is no shell in this: a line is cut into words, the words are compared with the list, and the program gets them one by one.
"""
import glob, importlib.machinery, importlib.util, json, os, re, shlex, shutil, signal, subprocess, sys, tempfile
sys.dont_write_bytecode = True; HOME = os.path.expanduser('~'); HERE = os.path.dirname(os.path.dirname(os.path.realpath(__file__))); AVELA = HERE + '/bin/avela'; ENGINE = HERE + '/color/avela-color'
# questions about the computer that change nothing, exactly as they stand here
ASK = (('df -h /', 'How much room is left on the disk'), ('free -h', 'How much memory is in use'), ('uptime', 'How long the computer has been on, and how busy it is'), ('uname -sr', 'Which kernel runs, the heart of the system'),
       ('lscpu', 'What the processor can do'), ('lsblk', 'The disks and their parts'), ('ip -brief address', 'The network connections and their addresses'), ('systemctl --failed', 'Services of the system that did not start'), ('date', 'Date and time'))
FORBIDDEN = re.compile(r'[;&|<>$`\\(){}\[\]*~^\x00-\x1f\x7f]')      # what would mean something to a shell is turned down before anything else
FREE = {'COLOUR': r'#[0-9a-fA-F]{6}', 'TEXT': r'[^-].{0,199}', 'FILE': r'.+'}      # a pattern; the other names in capitals stand for a list

def read(p):
    try:
        with open(p, encoding='utf-8', errors='replace') as f: return f.read()
    except OSError: return ''
def out(*c, wait=5):
    try: r = subprocess.run(c, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True, errors='replace', timeout=wait, env={**os.environ, 'LC_ALL': 'C.UTF-8'})
    except (OSError, subprocess.TimeoutExpired): return ''
    return r.stdout.strip() if r.returncode == 0 else ''

# ---- the words that stand for a name
_status = None
def status():
    global _status
    if _status is None:
        try: _status = json.loads(out(ENGINE, 'status'))
        except ValueError: _status = {}
    return _status
def pointers():
    l = importlib.machinery.SourceFileLoader('avela_pointer', HERE + '/color/avela-pointer'); m = importlib.util.module_from_spec(importlib.util.spec_from_loader('avela_pointer', l)); l.exec_module(m); return list(m.own().values())
def pets():
    sys.path.insert(0, HERE + '/terminal'); import figures; return list(figures.files())
def pictures(): return {re.sub(r'^avela-|\.jpg$', '', os.path.basename(f)): f for f in sorted(glob.glob(HERE + '/assets/wallpapers/avela-*.jpg'))}
LISTS = {'COLOUR': lambda: [c[0] for c in status().get('palette', [])], 'SET': lambda: [s['name'] for s in status().get('sets', [])], 'STYLE': lambda: status().get('styles', []), 'SIGN': lambda: status().get('marks', []), 'POINTER': pointers, 'PET': pets,
         'PICTURE': lambda: list(pictures()), 'PAGE': lambda: re.findall(r'^ +(?:readonly property var pages: \[ *)?\["(\w+)", "[\w-]+", (?:T|")', read(HERE + '/desktop/settings.qml'), re.M),
         'TOPIC': lambda: re.findall(r'(\w+)=\1\b', (re.search(r'^TOPICS = dict\((.*)\)', read(HERE + '/session/doctor.py'), re.M) or ['', ''])[1])}
def names(kind):
    try: return [str(n) for n in LISTS[kind]()] if kind in LISTS else []
    except Exception as e: print(f'{kind}: {type(e).__name__}: {e}', file=sys.stderr); return []      # one list less, the rest still works

# ---- what there is
def shapes():
    """(group, words, sentence, here) for each line of bin/avela that tells of a command"""
    group = ''; r = []
    for l in read(AVELA).split('\n'):
        if m := re.match(r'#= (.*)', l): group = m[1]
        elif m := re.match(r'#([:!]) (.*?) -- (.*)', l): r.append((group, ['avela', *m[2].split()], m[3], m[1] == ':'))
    return r
def part(w):
    """one word of a command: whether it may be left out, what it can be, and the pattern for what cannot be listed"""
    opt = w[0] == '['; w = w.strip('[]'); any_ = []; free = ''
    if re.fullmatch(r'\d+-\d+', w): a, b = map(int, w.split('-')); return {'name': w, 'opt': opt, 'any': [str(n) for n in range(a, b + 1)] if b < 10 else [], 'free': r'\d{1,3}', 'most': b}
    for x in w.split('|'):
        if x in FREE: free = FREE[x]
        any_ += names(x) if x.isupper() else [x]
    return {'name': w, 'opt': opt, 'any': any_, 'free': free, 'text': w == 'TEXT'}
def fits(p, w):
    """the word as the program knows it, or None"""
    if hit := next((a for a in p['any'] if a.lower() == w.lower()), None): return hit
    return w if p['free'] and re.fullmatch(p['free'], w) and ('most' not in p or int(w) <= p['most']) else None
def allowed(text):
    """(the words for the program, whether it may run here), or None"""
    if FORBIDDEN.search(text): return None
    try: words = shlex.split(text)
    except ValueError: return None
    if any(words == c.split() for c, _ in ASK): return words, True
    if words[:1] != ['avela']: return None
    for _, shape, _, here in shapes():
        got = []; left = list(words)
        for w in shape:
            if w.isalpha() and w.islower() or w == '--watch':      # a fixed word: cheap, so the lists are only made for the line that fits
                if not left or left.pop(0) != w: break
                got.append(w); continue
            p = part(w)
            if not left:
                if p['opt']: continue
                break
            v = fits(p, ' '.join(left) if p.get('text') else left[0]); left = [] if p.get('text') else left[1:]
            if v is None: break
            got.append(v)
        else:
            if not left: return got, here
    return None
def catalogue():
    r = [{'group': g, 'say': s, 'here': here, 'parts': [part(w) for w in shape]} for g, shape, s, here in shapes()]
    return r + [{'group': 'About this computer', 'say': s, 'here': True, 'parts': [part(w) for w in c.split()]} for c, s in ASK if shutil.which(c.split()[0])]

# ---- running one
def readable(text):
    """an answer made for programs, a line for each thing"""
    try: d = json.loads(text)
    except ValueError: return text
    if not isinstance(d, dict): return text
    rows = [(k, v if isinstance(v, str) else json.dumps(v) if isinstance(v, (int, float)) else ', '.join(v) if v and isinstance(v, list) and len(v) < 9 and all(isinstance(x, str) for x in v) else '') for k, v in d.items()]; rows = [x for x in rows if x[1]]
    w = max([len(k) for k, _ in rows] or [0]); return '\n'.join(f'\x1b[36m{k.ljust(w)}\x1b[0m  {v}' for k, v in rows)
def run(text):
    got = allowed(text)
    if not got: return 3
    words, here = got
    if not here: return 4
    if words[0] == 'avela': words = [AVELA, *words[1:]]
    # it writes to a file and has a session of its own: when the page is left in the middle of a change, the change is still finished
    with tempfile.TemporaryFile() as log:
        try: p = subprocess.Popen(words, stdin=subprocess.DEVNULL, stdout=log, stderr=log, start_new_session=True, env={**os.environ, 'SYSTEMD_COLORS': '0', 'PAGER': 'cat', 'SYSTEMD_PAGER': 'cat'})
        except OSError as e: print(e.strerror); return 1
        try: code = p.wait(90)
        except (KeyboardInterrupt, subprocess.TimeoutExpired):
            try: os.killpg(p.pid, signal.SIGTERM)
            except ProcessLookupError: pass
            code = 130
        log.seek(0); said = log.read(200000).decode('utf-8', 'replace').strip('\n')
    print(readable(said)); return code if code in (0, 130) else 1

# ---- words for people
def tongue():
    lang = next((os.environ[k] for k in ('LC_ALL', 'LC_MESSAGES', 'LANG') if os.environ.get(k)), 'en')[:2]; src = read(HERE + '/shell/I18n.js') if lang != 'en' else ''
    at = dict(re.findall(r'(\w+): (\d)', (re.search(r'const columns = \{(.*?)\}', src) or ['', ''])[1])).get(lang)
    return {json.loads(k): json.loads(v)[int(at)] for k, v in re.findall(r'^    ("(?:[^"\\]|\\.)*"): (\[.*?\]),?(?: *//.*)?$', src, re.M)} if at else {}
def doctor(topics):
    known = names('TOPIC')
    if not set(topics) <= set(known): print('avela doctor ' + '|'.join(known), file=sys.stderr); return 1
    t = tongue(); tr = lambda s: t.get(s, s); colour = lambda c, s: f'\x1b[{c}m{s}\x1b[0m' if sys.stdout.isatty() or os.environ.get('AVELA_COLOURS') else s
    title = dict(re.findall(r'\["(\w+)", "[^"]+", "([^"]+)", "', read(HERE + '/desktop/SetDoctor.qml'))); bad = 0
    p = subprocess.Popen(['python3', '-I', HERE + '/session/doctor.py', 'check', *(topics or known)], stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True)
    for l in p.stdout:
        d = json.loads(l); print(colour(1, tr(title.get(d['topic'], d['topic']))))
        for r in d['results']:
            say = lambda s: re.sub(r'%(\d)', lambda m: r['args'][int(m[1]) - 1] if int(m[1]) <= len(r['args']) else m[0], tr(s)); sign, c = {'ok': ('+', 32), 'info': ('i', 36), 'warn': ('!', 33), 'bad': ('X', 31)}.get(r['state'], ('?', 2)); bad += r['state'] == 'bad'
            print(f'  {colour(c, "[" + sign + "]")} {say(r["text"])}' + (f'\n      {colour(2, say(r["hint"]))}' if r['hint'] else ''), flush=True)
    p.wait(); return 0
def version():
    news = read(HERE + '/version') or '\n'.join(re.findall(r'^## (.*)', read(HERE + '/CHANGELOG.md'), re.M)[:1]); git = out('git', '-C', HERE, 'rev-parse', '--short', 'HEAD') if os.path.exists(HERE + '/.git') else ''
    return ', '.join(x for x in (*news.strip().split('\n'), git) if x)
def package(*names_):
    for n in names_:
        v = out('pacman', '-Q', n).split(' ')[-1] or out('dpkg-query', '-W', '-f', '${Version}', n) or out('rpm', '-q', '--qf', '%{VERSION}', n)
        if v and ' ' not in v: return v
    return ''
def facts():
    """in English for everyone, because that is where it goes"""
    release = dict(re.findall(r'^(\w+)="?(.*?)"?$', read('/etc/os-release'), re.M)); name = release.get('PRETTY_NAME', ''); v = release.get('VERSION_ID', ''); number = lambda t: (re.search(r'\d+(\.\d+)+', t) or [''])[0]
    cards = []
    for d in sorted(glob.glob('/sys/class/drm/card?')):
        driver = os.path.basename(os.path.realpath(d + '/device/driver')); own = read(f'/sys/module/{driver}/version').strip(); maker = {'0x10de': 'NVIDIA', '0x1002': 'AMD', '0x8086': 'Intel', '0x1af4': 'virtual', '0x15ad': 'VMware', '0x1234': 'virtual'}.get(read(d + '/device/vendor').strip(), '')
        cards.append(' '.join(x for x in (maker, driver if driver != 'driver' and driver != maker.lower() else '', own) if x))
    mesa = package('mesa', 'libgl1-mesa-dri', 'mesa-dri-drivers', 'Mesa-dri')
    mine = subprocess.run([HERE + '/session/shell.sh', 'mine'], stdin=subprocess.DEVNULL, capture_output=True).returncode == 0 or bool(os.environ.get('AVELA_WINDOW'))
    rows = (('Avela', version()), ('Desktop', "Avela's own" if mine else 'on Plasma'), ('System', name + (' ' + v if v and v not in name else '')), ('Plasma', number(out('plasmashell', '--version'))), ('KWin', number(out('kwin_wayland', '--version'))), ('Quickshell', number(out('quickshell', '--version'))),
            ('Kernel', os.uname().release), ('Graphics driver', ', '.join(dict.fromkeys(c for c in cards if c))), ('Mesa', mesa))
    print('\n'.join(f'{k}: {v}' for k, v in rows if v and HOME not in v)); return 0
def picture(name):
    if not name: f = out(ENGINE, 'wallpaper'); m = re.search(r'/avela-([a-z-]+)\.jpg$', f); print(m[1] if m else f.replace(HOME, '~')); return 0
    ours = pictures(); f = ours.get(re.sub(r'^avela-|\.jpg$', '', name.lower()))
    if f: g = f'{HOME}/.local/share/wallpapers/{os.path.basename(f)}'; f = g if os.path.isfile(g) else f
    elif os.path.isfile(name) and name.lower().endswith(('.png', '.jpg', '.jpeg', '.webp', '.jxl', '.avif')): f = os.path.realpath(name)
    else: print('avela wallpaper ' + '|'.join(ours), file=sys.stderr); return 1
    print(f); return 0

if __name__ == '__main__':
    a = sys.argv[1:]
    if a == ['list']: print(json.dumps(catalogue())); sys.exit()
    if a[:1] == ['run'] and len(a) == 2: sys.exit(run(a[1]))
    if a[:1] == ['doctor']: sys.exit(doctor([x for x in a[1:] if x]))
    if a == ['facts']: sys.exit(facts())
    if a[:1] == ['picture'] and len(a) < 3: sys.exit(picture(a[1] if len(a) > 1 else ''))
    sys.exit(__doc__)
