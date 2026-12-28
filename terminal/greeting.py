#!/usr/bin/env python3
"""The greeting of the terminal, as chosen in the settings.
greeting.py state          JSON for the settings
greeting.py figures        JSON: the figures, drawn as chosen, to show them moving
greeting.py set JSON       changes some of what is chosen, {"figure": "cat"}, and puts it in place
greeting.py before         back to the sign of Avela, which greets when nothing was chosen
greeting.py konsole        Konsole opens with Avela's profile
greeting.py add            a figure of your own to start from; says which file it is
greeting.py prepare        writes everything a new terminal needs, so that it has nothing left to work out
greeting.py machine         finds out what the computer is made of, for the next terminal
greeting.py colour #hex    from the colour engine: the terminal has this colour now
What is behind the text is kept in ~/.config/avela/terminal-ground.json, the colour engine reads it.
Your choice is kept in ~/.config/avela/terminal.json; without that file nothing here is used and the terminal greets with the sign of Avela.
"""
import json, locale, os, re, shlex, subprocess, sys, tempfile
sys.dont_write_bytecode = True; sys.path.insert(0, os.path.dirname(os.path.realpath(__file__)))
import figures as F, news
HOME, STATE = F.HOME, F.STATE; KEPT = HOME + '/.config/avela/terminal.json'; LOOK = HOME + '/.config/avela/terminal-ground.json'
KONSOLE = HOME + '/.local/share/konsole'; PROFILE = KONSOLE + '/Avela.profile'; START = KONSOLE + '/avela-terminal'; TEMPLATES = os.path.dirname(F.HERE) + '/color/templates'
FACTS = 'hello system kernel desktop windows shell terminal icons packages screen processor graphics memory disk uptime battery updates time dots'.split()
SLOW = {'system': 'System', 'kernel': 'Kernel', 'desktop': 'Desktop', 'windows': 'Windows', 'icons': 'Icons', 'packages': 'Packages', 'screen': 'Screen', 'processor': 'Processor', 'graphics': 'Graphics'}      # what fastfetch finds out, and its name in Avela's list
CHOICE = {'greeting': ('pet', 'none'), 'size': ('small', 'large'), 'drawing': ('points', 'letters'), 'movement': ('off', 'once', 'long')}
FRESH = {'greeting': 'pet', 'figure': 'cat', 'size': 'small', 'drawing': 'points', 'colours': 'follow', 'movement': 'once', 'facts': 'hello system uptime memory updates time'.split(), 'hello': '', 'name': True, 'tip': True}
WORDS = {'system': ('System', 'System', 'Sistem'), 'kernel': ('Kernel', 'Kerne', 'Çekirdek'), 'desktop': ('Desktop', 'Skrivebord', 'Masaüstü'), 'windows': ('Windows', 'Vinduer', 'Pencereler'), 'shell': ('Shell', 'Skal', 'Kabuk'), 'terminal': ('Terminal', 'Terminal', 'Terminal'), 'icons': ('Icons', 'Ikoner', 'Simgeler'), 'packages': ('Packages', 'Pakker', 'Paketler'),
    'screen': ('Screen', 'Skærm', 'Ekran'), 'processor': ('Processor', 'Processor', 'İşlemci'), 'graphics': ('Graphics', 'Grafik', 'Ekran kartı'), 'dots': ('Colours', 'Farver', 'Renkler'), 'uptime': ('Running', 'Tændt i', 'Açık'), 'memory': ('Memory', 'Hukommelse', 'Bellek'), 'disk': ('Disk', 'Disk', 'Disk'), 'battery': ('Battery', 'Batteri', 'Pil'),
    'updates': ('Updates', 'Opdateringer', 'Güncelleme'), 'time': ('Time', 'Tid', 'Saat'), 'tip': ('Tip', 'Tip', 'İpucu'), 'left': ('free', 'ledig', 'boş'), 'days': ('d', 'd', 'gün'), 'hours': ('h', 't', 'sa'), 'minutes': ('min', 'min', 'dk'),
    'one update': ('1 is waiting', '1 venter', '1 tane bekliyor'), 'more updates': ('%s are waiting', '%s venter', '%s tane bekliyor'), 'hello1': ('Good morning', 'Godmorgen', 'Günaydın'), 'hello2': ('Good afternoon', 'Goddag', 'İyi günler'), 'hello3': ('Good evening', 'Godaften', 'İyi akşamlar'),
    'date': ('%H:%M, %A %-d %B', '%H:%M, %A den %-d. %B', '%H:%M, %-d %B %A')}
def word(k): return WORDS[k][F.LANGS.index(F.language())]

def put(path, text):
    path = os.path.realpath(path); os.makedirs(os.path.dirname(path), exist_ok=True)      # keeps links into a dotfiles folder
    fd, tmp = tempfile.mkstemp(prefix='.avela-', dir=os.path.dirname(path))
    try:
        with os.fdopen(fd, 'w', encoding='utf-8') as f: f.write(text)
        os.chmod(tmp, os.stat(path).st_mode & 0o777 if os.path.exists(path) else 0o644); os.replace(tmp, path)
    except BaseException: os.unlink(tmp); raise
def chosen(): return os.path.exists(KEPT)
def kept():
    try: d = json.loads(F.read(KEPT))
    except ValueError: d = {}
    return tidy(d if isinstance(d, dict) else {})
def tidy(d, base=FRESH):
    """only what makes sense; the rest stays as it was"""
    r = {**base}
    for k, v in d.items():
        if k in CHOICE and v in CHOICE[k] or k in ('name', 'tip') and isinstance(v, bool): r[k] = v
        elif k == 'figure' and isinstance(v, str) and re.fullmatch(r'[\w-]{1,40}', v): r[k] = v
        elif k == 'colours' and isinstance(v, str) and re.fullmatch(r'follow|natural|#[0-9a-fA-F]{6}', v): r[k] = v.lower()
        elif k == 'facts' and isinstance(v, list): r[k] = [f for f in dict.fromkeys(x for x in v if isinstance(x, str)) if f in FACTS]
        elif k == 'hello' and isinstance(v, str): r[k] = F.plain(v).strip()[:60]
    return r
def machine():
    """what takes too long while a terminal opens: written down for the next one. Your own fastfetch list decides how a line reads, where it has that line"""
    import time
    def ask(*a):
        try: return subprocess.run(a, capture_output=True, text=True, timeout=8, stdin=subprocess.DEVNULL).stdout
        except (OSError, subprocess.TimeoutExpired): return ''
    r = {}; mine = re.sub(r'\x1b\[[\d;?]*[A-Za-z]', '  ', ask('fastfetch', '--pipe', '--logo', 'none'))
    for k, name in SLOW.items():
        if m := re.search(rf'(?m)^{name}(?: {{2,}}|: )(\S.*)$', mine): r[k] = m[1]
    try: found = {m['type']: m.get('result') for m in json.loads(ask('fastfetch', '--format', 'json', '-s', 'de:wm:icons:packages:display:cpu:gpu') or '[]')}
    except (ValueError, TypeError, KeyError): found = {}
    one = lambda k: (lambda v: (v[0] if v else {}) if isinstance(v, list) else v if isinstance(v, dict) else {})(found.get(k)); join = lambda *a: ' '.join(str(x) for x in a if x)
    out = one('Display').get('output') or {}; rate = out.get('refreshRate') or 0; packs = one('Packages')
    rest = {'desktop': join(one('DE').get('prettyName'), one('DE').get('version')), 'windows': one('WM').get('prettyName'), 'icons': re.sub(r' \[.*', '', one('Icons').get('icons1') or ''), 'processor': one('CPU').get('cpu') or (re.search(r'(?m)^model name\s*:\s*(.+)$', F.read('/proc/cpuinfo')) or ['', ''])[1],
        'packages': ', '.join(f'{v} ({k})' for k, v in packs.items() if k != 'all' and isinstance(v, int) and v), 'graphics': one('GPU').get('name'), 'screen': f"{out['width']}x{out['height']}" + (f', {round(rate)} Hz' if rate else '') if out.get('width') and out.get('height') else ''}
    for k, v in rest.items(): r.setdefault(k, v or '')
    sh = os.environ.get('SHELL') or '/bin/sh'; number = lambda t: (re.search(r'\d+(?:\.\d+)+', t) or [''])[0]; name = os.path.basename(sh)
    r['shell'] = join(name, number(ask(sh, '--version')) if name in ('fish', 'bash', 'zsh') else ''); r['terminal'] = join('Konsole', number(ask('konsole', '--version')))
    put(STATE + '/machine', ''.join(f'm_{k}={shlex.quote(F.plain(v).strip()[:80])}\n' for k, v in r.items() if v) + f"m_made={time.strftime('%d%H')} m_release={shlex.quote(os.uname().release)}\n")
def figure(name): return F.load(name) or F.load('cat')
def me():
    import pwd
    u = pwd.getpwuid(os.getuid()); return F.plain(u.pw_gecos.split(',')[0]).split(' ')[0][:24] or u.pw_name
def hellos(st): return [st['hello'] or word(k) + (', ' + me() if st['name'] else '') for k in ('hello1', 'hello2', 'hello3')]
def system(): m = re.search(r'(?m)^PRETTY_NAME="?([^"\n]*)', F.read('/etc/os-release')); return F.plain(m[1])[:40] if m else 'Linux'
def tips(): return [t for t in F.read(f'{F.HERE}/tips/{F.language()}.txt').splitlines() if t.count('|') == 1]

# ---- what a new terminal reads
def plan(fig, pics, kind, colours, depth, night, long):
    """the movement: for each step how long it lasts, what changes on the screen, and what brings the picture that stays back"""
    m = F.acts(fig, pics, night, long); own = bool(fig['move']) or '1' in pics; stay = 'sleep' if night and 'sleep' in pics and not own else 'still'
    if long: m = m * max(1, 25000 // max(1, sum(t for _, t in m)))
    elif sum(t for _, t in m) > 6000:
        t = 0; m = [(p, ms) for p, ms in m if (t := t + ms) <= 6000] or m[:1]
    m.append((stay, 60)); at = {p: F.cells(kind, pics[p], colours) for p, _ in m}; out = []; was = stay
    for p, ms in m: out.append((str(ms), F.change(at[was], at[p], depth, 3, 2), F.change(at[p], at[stay], depth, 3, 2))); was = p      # greet.sh leaves two columns and one line free
    return at[stay], '\x1e'.join('\x1f'.join(s) for s in out)
def prepare():
    if not chosen(): return
    st = kept(); fig = figure(st['figure']); base = F.terminal(); q = shlex.quote; os.makedirs(STATE, exist_ok=True)
    labels = {f: word(f) for f in st['facts'] if f not in ('hello', 'dots')}; far = max(map(len, labels.values()), default=0) + 2
    for name, drawing, depth in (('full', st['drawing'], 24), ('256', st['drawing'], 256), ('letters', 'letters', 256), ('plain', 'letters', 0)):
        kind, pics = F.pictures(fig, st['size'], drawing); c = F.palette(fig, st['colours'], kind, base); out = []
        for part in ('day', 'night'):
            stay, moves = plan(fig, pics, kind, c, depth, part == 'night', st['movement'] == 'long'); put(f'{STATE}/{name}-{part}', moves)
            out.append(f'{part}=' + q('\n'.join(F.line(r, depth, False) for r in stay)))
        strong = F.paint(F.seen(c['a'], base[1], 4.5), None, depth); bold = strong.replace('[0;', '[0;1;'); end = '\x1b[0m' if depth else ''
        out += [f'w={len(stay[0])} h={len(stay)} c0={q(end)} c1={q(strong)} c2={q(bold)}', 'blank=' + q(' ' * len(stay[0])), 'l_hello=', 'l_dots=', 'dots=' + q('  '.join(F.paint(c, None, depth) + '●' for c in F.row(base)) + end), *(f'l_{f}={q(t.ljust(far))}' for f, t in labels.items())]
        put(f'{STATE}/{name}', '\n'.join(out) + '\n')
    put(STATE + '/tips', '\n'.join(tips()) + '\n')
    put(STATE + '/words.json', json.dumps({'one update': word('one update'), 'updates': word('more updates')}, ensure_ascii=False)); news.main()
    try: locale.setlocale(locale.LC_ALL, ''); point = locale.localeconv()['decimal_point']
    except locale.Error: point = '.'
    one = hellos(st); own = fig['own'] and F.files().get(st['figure']) or ''; lang = next((os.environ[k] for k in ('LC_ALL', 'LC_MESSAGES', 'LANG') if os.environ.get(k)), '')
    v = {'dir': F.HERE, 't': STATE, 'greeting': st['greeting'], 'facts': ' '.join(st['facts']), 'move': 'off' if greeters() else st['movement'], 'made': lang, 'own': own, 'system': system(), 'hello1': one[0], 'hello2': one[1], 'hello3': one[2], 'point': point if len(point) == 1 else '.',
        'date': word('date'), 'tips': str(len(tips()) if st['tip'] else 0), **{k: word(k) for k in ('tip', 'left', 'days', 'hours', 'minutes')}}
    put(STATE + '/chosen', '# Written by greeting.py, read by ' + START.replace(HOME, '~') + '\n' + '\n'.join(f'{k}={q(x)}' for k, x in v.items()) + '\n[ ! -r "$dir/greet.sh" ] || . "$dir/greet.sh"\n')

# ---- Konsole
def key(file, group, name, value=None):
    try: return subprocess.run(['kwriteconfig6' if value is not None else 'kreadconfig6', '--file', file, '--group', group, '--key', name, *([value] if value is not None else [])], capture_output=True, text=True, timeout=5).stdout.rstrip('\n')
    except (OSError, subprocess.TimeoutExpired): return ''
def wire():
    """our profile starts the greeting; it stays what it is in everything else"""
    script = F.read(TEMPLATES + '/avela-terminal')
    if script and F.read(START) != script: put(START, script)
    if not os.path.exists(PROFILE): put(PROFILE, F.read(TEMPLATES + '/Avela.profile').replace('AVELA_TERMINAL', START))
    elif not re.search(r'(?m)^Command=.', F.read(PROFILE)): key(PROFILE, 'General', 'Command', START); put(STATE + '/command-added', '')
    os.chmod(START, 0o755)
def konsole():
    was = key('konsolerc', 'Desktop Entry', 'DefaultProfile')
    if was == 'Avela.profile': return
    before = os.path.dirname(STATE) + '/before.tsv'; t = F.read(before)
    if 'konsolerc\tDesktop Entry\tDefaultProfile\t' not in t: put(before, t + f'konsolerc\tDesktop Entry\tDefaultProfile\t{was}\n')      # uninstall puts it back
    wire(); key('konsolerc', 'Desktop Entry', 'DefaultProfile', 'Avela.profile')
def font():
    m = re.search(r'(?m)^Font=([^,\n]+),([\d.]+)', F.read(PROFILE)); return (m[1], round(float(m[2]))) if m else ('monospace', 11)
def look(d=None):
    """what is behind the text: follow (as the desktop), glass, noisy, matte, clear or plain, how much shows through and how strong the grain is"""
    r = {'kind': 'follow', 'clear': .7, 'grain': .5}
    try: old = json.loads(F.read(LOOK))
    except ValueError: old = {}
    for x in (old, d):
        for k, v in (x if isinstance(x, dict) else {}).items():
            if k == 'kind' and v in ('follow', 'glass', 'noisy', 'matte', 'clear', 'plain'): r[k] = v
            elif k in ('clear', 'grain') and isinstance(v, (int, float)) and not isinstance(v, bool) and 0 <= v <= 1: r[k] = round(v, 2)
    return r
def change(d):
    wire(); f, n = font()
    if isinstance(d.get('look'), dict): put(LOOK, json.dumps(look(d['look'])) + '\n'); subprocess.run([os.path.dirname(F.HERE) + '/color/avela-color', 'again', 'terminal'], stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    if set(d) - {'font', 'fontSize', 'look'}: put(KEPT, json.dumps(tidy(d, kept()), ensure_ascii=False, indent=1) + '\n'); prepare()      # another font alone does not call the figure
    if isinstance(d.get('font'), str) and re.fullmatch(r'[^,\n\[\]=]{1,60}', d['font']): f = d['font']
    if isinstance(d.get('fontSize'), int) and 6 <= d['fontSize'] <= 32: n = d['fontSize']
    if (f, n) != font(): key(PROFILE, 'Appearance', 'Font', f'{f},{n},-1,5,400,0,0,0,0,0,0,0,0,0,0,1')
def before():
    if os.path.exists(STATE + '/command-added'): subprocess.run(['kwriteconfig6', '--file', PROFILE, '--group', 'General', '--key', 'Command', '--delete']); os.unlink(STATE + '/command-added')
    for p in (STATE + '/chosen', KEPT):
        if os.path.exists(p): os.unlink(p)
def add():
    n = next(n for n in (f'my-figure{i or ""}' for i in [0, *range(2, 100)]) if not os.path.exists(f'{F.THEIRS}/{n}.txt')); put(f'{F.THEIRS}/{n}.txt', F.read(F.HERE + '/example.txt')); return n

# ---- for the settings
def listed(d):
    try: return os.listdir(d)
    except OSError: return []
def fonts():
    try: t = subprocess.run(['fc-list', ':spacing=100', 'family'], capture_output=True, text=True, timeout=5).stdout
    except (OSError, subprocess.TimeoutExpired): t = ''
    t = re.sub(r'(?m)^.*Nerd Font (?:Mono|Propo)\b.*\n?', '', t)      # the same letters once more
    return sorted({x for l in t.splitlines() if (x := l.split(',')[0].strip()) and not re.search(r'Emoji|SignWriting|Symbols', x)}, key=str.lower)
def greeters():
    """the file of your shell that greets by itself: then there are two, and ours keeps still because it may no longer be at the top"""
    look = re.compile(r'(?m)^\s*(?:command\s+)?(fastfetch|neofetch|screenfetch|pfetch|fortune|cowsay|figlet)\b'); s = os.path.basename(os.environ.get('SHELL', ''))
    f = {'zsh': HOME + '/.zshrc', 'bash': HOME + '/.bashrc', 'fish': HOME + '/.config/fish/config.fish'}.get(s, ''); m = look.search(F.read(f)) if f else None; return [m[1], f.replace(HOME, '~')] if m else []
def now():
    """what the facts say at this moment, for the picture in the settings"""
    import shutil, time
    gb = lambda n: (f'{n:.1f}' if n < 10 else str(round(n))).replace('.', ',' if F.language() != 'en' else '.')
    m = dict(re.findall(r'(?m)^(MemTotal|MemAvailable):\s+(\d+)', F.read('/proc/meminfo'))); u = int(float((F.read('/proc/uptime') or '0').split()[0]) / 60); r = {'system': system(), 'kernel': os.uname().release, 'disk': f"{gb(shutil.disk_usage(HOME).free / 2 ** 30)} / {gb(shutil.disk_usage(HOME).total / 2 ** 30)} GB {word('left')}"}
    if len(m) == 2: r['memory'] = f"{gb((int(m['MemTotal']) - int(m['MemAvailable'])) / 2 ** 20)} / {gb(int(m['MemTotal']) / 2 ** 20)} GB"
    r['uptime'] = f"{u // 60} {word('hours')} {u % 60} {word('minutes')}" if u >= 60 else f"{u} {word('minutes')}"
    try: locale.setlocale(locale.LC_ALL, '')
    except locale.Error: pass
    r['time'] = time.strftime(word('date')); t = F.read(STATE + '/news'); f = lambda k: (lambda m: ' '.join(shlex.split(m[1])) if m else '')(re.search(rf'(?m)^{k}=(.*)$', t))
    for s in listed('/sys/class/power_supply'):
        if s.startswith('BAT'): r['battery'] = F.read(f'/sys/class/power_supply/{s}/capacity').strip() + '%'
    if not os.path.exists(STATE + '/machine'): machine()
    t += '\n' + F.read(STATE + '/machine'); r |= {k: v for k in [*SLOW, 'shell', 'terminal'] if (v := f('m_' + k))}; r['dots'] = '●  ' * 8
    r['updates'] = f('updates'); h = time.localtime().tm_hour; r['hello'] = hellos(kept())[0 if 5 <= h < 12 else 1 if 12 <= h < 18 else 2]; return r
def state():
    st = kept(); f, n = font(); lang = F.LANGS.index(F.language()); got = [(a, F.load(a)) for a in F.files()]
    return {'chosen': chosen(), 'st': st, 'look': look(), 'figures': [{'name': a, 'title': b['title'], 'own': b['own'], 'sign': b['sign']} for a, b in got if b], 'broken': [a for a, b in got if not b],
        'facts': [[x, WORDS[x][lang] if x in WORDS else ''] for x in FACTS if x != 'battery' or any(p.startswith('BAT') for p in listed('/sys/class/power_supply'))], 'now': now(), 'tips': tips(), 'words': {k: word(k) for k in WORDS},
        'fonts': fonts(), 'font': f, 'fontSize': n, **dict(zip(('main', 'ground', 'ink'), F.terminal())), 'konsole': key('konsolerc', 'Desktop Entry', 'DefaultProfile') == 'Avela.profile', 'greeter': greeters(), 'folder': F.THEIRS}
def figures():
    st = kept(); base = F.terminal(); r = {}
    for n in F.files():
        fig = F.load(n)
        if not fig: continue
        e = r[n] = {'title': fig['title'], 'own': fig['own']}
        for size in ('small', 'large'):
            kind, pics = F.pictures(fig, size, st['drawing']); one = pics['still'] if kind == 'points' else pics['still'][0]
            e[size] = {'kind': kind, 'w': len(one[0]), 'h': len(one) // (2 if kind == 'points' else 1), 'pics': pics, 'colours': F.palette(fig, st['colours'], kind, base), 'once': F.acts(fig, pics), 'long': F.acts(fig, pics, False, True), 'night': F.acts(fig, pics, True)}
    return r

def main(a):
    say = lambda d: print(json.dumps(d, ensure_ascii=False))
    if a == ['state']: say(state())
    elif a == ['figures']: say(figures())
    elif len(a) == 2 and a[0] == 'set': change(json.loads(a[1])); say(state())
    elif a == ['before']: before(); say(state())
    elif a == ['konsole']: konsole(); say(state())
    elif a == ['add']: say({'name': add()})
    elif a == ['prepare']: prepare()
    elif a == ['machine']: machine()
    elif len(a) == 2 and a[0] == 'colour' and re.fullmatch(r'#[0-9a-f]{6}', a[1]): put(STATE + '/colour', a[1] + '\n'); prepare()
    else: sys.exit(__doc__)
if __name__ == '__main__': main(sys.argv[1:])
