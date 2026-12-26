#!/usr/bin/env python3
"""Programs chosen in the welcome: fetched from Flathub one after the other, for this user alone. So no password is needed and the system stays as it is.
get.py list          {why, there: [ID ...], shared}: why it cannot be done here (empty: it can), what is on this computer already, and whether the parts all of them share are too
get.py add ID ...    notes them and begins; get.py on goes on with what is left, after a restart or when there was no network
How far it is stands in ~/.local/state/avela/get.json {todo, now, part, done, failed, why, ended}. It goes on when the desktop is started again.
"""
import fcntl, json, os, pty, re, shutil, struct, subprocess, sys, termios, time
sys.dont_write_bytecode = True; sys.path.insert(0, os.path.dirname(os.path.realpath(__file__)))
import programs as P
HOME = os.path.expanduser('~'); STATE = HOME + '/.local/state/avela'; FILE = STATE + '/get.json'; HUB = 'https://dl.flathub.org/repo/flathub.flatpakrepo'
ENV = {**os.environ, 'LC_ALL': 'C.UTF-8', 'TERM': 'xterm'}; EMPTY = {'todo': [], 'now': '', 'part': 0, 'done': [], 'failed': [], 'why': '', 'ended': 0}
# what may be asked for, and the names the same program has when it came from somewhere else
KNOWN = {'org.mozilla.firefox': ['firefox'], 'com.google.Chrome': ['google-chrome'], 'com.brave.Browser': ['brave-browser', 'brave-desktop'], 'com.rtosta.zapzap': ['zapzap'], 'com.discordapp.Discord': ['discord'],
         'com.github.IsmaelMartinez.teams_for_linux': ['teams-for-linux'], 'com.spotify.Client': ['spotify', 'spotify-launcher'], 'org.videolan.VLC': ['vlc'], 'org.gimp.GIMP': ['gimp'], 'org.libreoffice.LibreOffice': ['libreoffice-startcenter'],
         'org.onlyoffice.desktopeditors': ['onlyoffice-desktopeditors'], 'org.mozilla.thunderbird': ['thunderbird', 'org.mozilla.Thunderbird'], 'com.valvesoftware.Steam': ['steam'], 'com.heroicgameslauncher.hgl': ['heroic'], 'com.usebottles.bottles': ['bottles'],
         'org.telegram.desktop': ['telegram-desktop'], 'org.signal.Signal': ['signal-desktop', 'signal'], 'us.zoom.Zoom': ['zoom'], 'com.slack.Slack': ['slack'], 'net.lutris.Lutris': ['lutris'], 'org.prismlauncher.PrismLauncher': ['prismlauncher'], 'org.vinegarhq.Sober': [],
         'com.microsoft.Edge': ['microsoft-edge'], 'com.opera.Opera': ['opera'], 'com.vivaldi.Vivaldi': ['vivaldi-stable', 'vivaldi'], 'com.obsproject.Studio': ['obs'], 'org.kde.krita': ['krita'], 'org.kde.kdenlive': ['kdenlive'],
         'md.obsidian.Obsidian': ['obsidian'], 'com.visualstudio.code': ['code', 'visual-studio-code', 'code-oss'], 'org.localsend.localsend_app': ['localsend', 'localsend_app'], 'org.qbittorrent.qBittorrent': ['qbittorrent'], 'com.anydesk.Anydesk': ['anydesk'],
         'org.keepassxc.KeePassXC': ['keepassxc'], 'com.bitwarden.desktop': ['bitwarden'], 'com.dropbox.Client': ['dropbox']}

def state():
    try:
        with open(FILE, encoding='utf-8') as f: d = json.load(f)
    except (OSError, ValueError): d = {}
    return {k: d[k] if isinstance(d, dict) and type(d.get(k)) is type(v) else v for k, v in EMPTY.items()}
def note(change):
    """changes what is noted, one at a time"""
    os.makedirs(STATE, exist_ok=True)
    with open(STATE + '/get.lock', 'w') as l:
        fcntl.flock(l, fcntl.LOCK_EX); s = state(); change(s)
        with open(FILE + '.new', 'w', encoding='utf-8') as f: json.dump(s, f)
        os.replace(FILE + '.new', FILE); return s

def look():
    apps = {n[:-8].lower() for n, e in P.programs().items() if e['ok']}; at = [HOME + '/.local/share/flatpak', '/var/lib/flatpak']
    there = [i for i, more in KNOWN.items() if any(n.lower() in apps for n in (i, *more)) or any(os.path.isdir(f'{d}/app/{i}') for d in at)]
    why = 'trial' if os.environ.get('AVELA_WINDOW') == '1' else '' if shutil.which('flatpak') else 'flatpak'
    return {'why': why, 'there': there, 'shared': any(os.path.isdir(d + '/runtime/org.freedesktop.Platform') for d in at)}

def fetch(i):
    """one program: '' when it is there, else why not. Only on a terminal does flatpak say how far it is"""
    m, s = pty.openpty(); fcntl.ioctl(s, termios.TIOCSWINSZ, struct.pack('HHHH', 24, 100, 0, 0)); said = ''; last = 0
    p = subprocess.Popen(['flatpak', 'install', '--user', '-y', 'flathub', i], env=ENV, stdin=subprocess.DEVNULL, stdout=s, stderr=s, start_new_session=True); os.close(s)
    while True:
        try: b = os.read(m, 4096)
        except OSError: break      # it has ended
        if not b: break
        said = (said + b.decode('utf-8', 'replace'))[-6000:]
        now = re.findall(r'(?:(\d+)/(\d+))?…[^%\n]*?(\d+)%', said)
        if now and time.time() - last > .5:
            a, n, c = (int(x or 1) for x in now[-1]); part = round(min(1, (a - 1 + c / 100) / max(n, 1)), 2); last = time.time(); note(lambda s: s.update(part=part))
    os.close(m); code = p.wait()
    with open(STATE + '/get.log', 'w', encoding='utf-8') as f: f.write(re.sub(r'\x1b\[[\d;?]*[A-Za-z]|\r', '\n', said))
    said = said[said.rfind('error:'):]      # before it stands what the program may use, the network too
    return '' if code == 0 else 'offline' if re.search(r'resolve host|connect to server|connection (timed|refused|reset)|network is unreachable|timeout was reached', said, re.I) else 'space' if re.search(r'space left|free space|min-free', said, re.I) else 'failed'
def work():
    """does what is noted, in the order it was chosen; a second one waits here and then finds nothing to do"""
    with open(STATE + '/get.work', 'w') as l:
        fcntl.flock(l, fcntl.LOCK_EX); os.nice(10)
        if not state()['todo']: return
        note(lambda s: s.update(why='', ended=0)); hub = subprocess.run(['flatpak', 'remote-add', '--user', '--if-not-exists', 'flathub', HUB], env=ENV, stdin=subprocess.DEVNULL, capture_output=True, text=True)
        while True:
            todo = state()['todo']
            if not todo: break
            i = todo[0]; note(lambda s: s.update(now=i, part=0)); why = 'offline' if hub.returncode else fetch(i)
            if why in ('offline', 'space'): note(lambda s: s.update(why=why, now='', part=0, ended=round(time.time()))); return      # the others would end the same way; they stay noted
            if not why: subprocess.run(['dbus-send', '--session', '--type=signal', '/KIconLoader', 'org.kde.KIconLoader.iconChanged', 'int32:0'], stdin=subprocess.DEVNULL, capture_output=True)      # KDE looks for its icon only then
            note(lambda s: (s['todo'].remove(i), s['failed' if why else 'done'].append(i)))
        note(lambda s: s.update(now='', part=0, ended=round(time.time())))
def begin(): subprocess.Popen([sys.executable, '-I', os.path.realpath(__file__), 'work'], stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)

def main(a):
    if a == ['list']: return look()
    if a == ['work']: work(); return {}
    if a[:1] == ['add'] and len(a) > 1 and set(a[1:]) <= set(KNOWN):
        def add(s):
            if not s['todo']: s.update(done=[], failed=[])      # the last ones are over
            s['todo'] += [i for i in dict.fromkeys(a[1:]) if i not in s['todo']]; s.update(why='', ended=0)
        if look()['why']: return {'error': look()['why']}
        note(add)
    elif a != ['on']: sys.exit(__doc__)
    if state()['todo']: begin()
    return {}
if __name__ == '__main__': print(json.dumps(main(sys.argv[1:])))
