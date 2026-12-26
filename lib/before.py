#!/usr/bin/env python3
"""What this desktop was like before Avela changed it, and the way back.
before.py look            what somebody has made their own here, a line each: word, 1 when it was made by hand, words for people, unit
before.py save WHY        copies all that Avela may change to ~/Avela-backup and says where; WHY is install, update, remove, switch or back
before.py first           the newest copy from before Avela was here; nothing when there is none
before.py differs FOLDER  the files that are not as they were in that copy
before.py back FOLDER     puts all of it back as it was; what is there now is copied first. With "stay" behind it Avela's own settings stay as they are
before.py forget FOLDER   Avela is gone: its own settings go too, as far as they are in that copy just as they are now
Every copy has this program in it as bring-back, so the way back does not need Avela.
"""
import glob, hashlib, json, os, re, shutil, stat, subprocess, sys, time
HOME = os.path.expanduser('~'); PLACE = HOME + '/Avela-backup'; STATE = HOME + '/.local/state/avela'; HERE = os.path.dirname(os.path.dirname(os.path.realpath(__file__)))
KEPT = 6; NAME = r'\d{4}-\d\d-\d\d_\d\d-\d\d-\d\d'
PANELS = '.config/plasma-org.kde.plasma.desktop-appletsrc'; GTK = '/org/gnome/desktop/interface/'
# all that Avela, or KDE because of Avela, may change. Those with a star are only copied and brought back; the others also go away again when they were not there
FILES = ['.config/' + n for n in '''kdeglobals kwinrc kwinrulesrc plasmarc plasmashellrc kcminputrc konsolerc kscreenlockerrc kglobalshortcutsrc kxkbrc ksplashrc powerdevilrc plasma-localerc darklyrc breezerc spectaclerc
  kwriterc katerc mimeapps.list gtkrc gtkrc-2.0 Trolltech.conf kwinoutputconfig.json btop/btop.conf btop/themes/avela.theme fastfetch/config.jsonc xsettingsd/xsettingsd.conf
  kdedefaults/kdeglobals kdedefaults/kwinrc kdedefaults/plasmarc kdedefaults/kcminputrc kdedefaults/ksplashrc kdedefaults/kscreenlockerrc kdedefaults/package'''.split()] + [PANELS] + [
  f'.config/gtk-{v}.0/{n}' for v in (3, 4) for n in ('settings.ini', 'gtk.css', 'gtk-dark.css', 'colors.css', 'window_decorations.css', 'avela.css', 'noctalia.css')] + [
  '.gtkrc-2.0', '.icons/default/index.theme', '.local/bin/avela', '.local/state/kglobalshortcutsstaterc', '.config/autostart/*.desktop', '.local/share/konsole/*', '.local/share/org.kde.syntax-highlighting/themes/avela.theme', '.local/share/color-schemes/*.colors',
  '.config/avelarc', '.config/avela-*.json', '.config/avela/**',      # and what was set up in Avela, for its updates
  '.local/state/avela/motion.tsv', '.local/state/avela/glass.tsv']      # what kwinrc said before the shell that runs now, else its copy could not be put right
OWN = r'\.config/(avelarc$|avela-[^/]*\.json$|avela/)|\.local/bin/avela$'
OURS = OWN + r'|\.local/share/(avela/|konsole/(Avela\.profile|AvelaMat\.colorscheme|avela-terminal)$|org\.kde\.syntax-highlighting/themes/avela\.theme$|color-schemes/AvelaMat2?\.colors$)|\.local/state/avela/'      # not of the old desktop, also when that was copied beside a switched off Avela
# flatpak would make an empty place for programs in a home that has none, just by being asked
LISTS = {'packages.txt': (['pacman', '-Q'], ['dpkg-query', '-W'], ['rpm', '-qa']), 'packages-chosen.txt': (['pacman', '-Qqe'], ['apt-mark', 'showmanual']), 'packages-aur.txt': (['pacman', '-Qqm'],),
         'flatpaks.txt': (['flatpak', 'list', *([] if os.path.exists(HOME + '/.local/share/flatpak/repo') else ['--system']), '--app', '--columns=application,version,origin'],), 'services.txt': (['systemctl', 'list-unit-files', '--state=enabled', '--no-legend', '--plain'],),
         'services-own.txt': (['systemctl', '--user', 'list-unit-files', '--state=enabled', '--no-legend', '--plain'],), 'gtk-settings.txt': (['dconf', 'dump', GTK],)}
# bars, docks and the like that would lie over Avela's, or answer in its place
BARS = set('''latte-dock plank cairo-dock docky polybar waybar eww ags agsv1 tint2 conky nwg-dock nwg-panel ironbar sfwbar yambar quickshell qs noctalia noctalia-shell dms caelestia hyprpanel xfce4-panel lxqt-panel
  mate-panel budgie-panel dunst mako swaync swaybg hyprpaper swww-daemon mpvpaper'''.split())

lang = next((os.environ[v] for v in ('LC_ALL', 'LC_MESSAGES', 'LANG') if os.environ.get(v)), ''); lang = '' if re.match(r'(C|POSIX)?(\.|$)', lang) else os.environ.get('LC_ALL') or os.environ.get('LANGUAGE') or lang
def w(*said): return said[1 if lang[:2] == 'da' else 2 if lang[:2] == 'tr' else 0]
def stop(*said): sys.exit(w(*said) if len(said) == 3 else said[0])
def why(e): return f'{(e.filename or "").replace(HOME, "~")}: {e.strerror}' if isinstance(e, OSError) else str(e)
def run(*a, wait=20):
    try: return subprocess.run(a, stdin=subprocess.DEVNULL, capture_output=True, timeout=wait, env={**os.environ, 'LC_ALL': 'C.UTF-8'})
    except (OSError, subprocess.TimeoutExpired): return None
def text(p):
    try:
        with open(p, encoding='utf-8', errors='replace') as f: return f.read(8 << 20)
    except OSError: return ''
def digest(b): return hashlib.sha256(b).hexdigest()
def off(): return os.path.exists(STATE + '/off')      # it is there, but the old desktop is back (lib/old.sh)
def here(): return not off() and any(os.path.exists(f'{STATE}/{n}') for n in ('installed', 'prepared'))      # Avela is there for this person

# ---- what is on the list
def state(p):
    """how a file is now: [its entry, what is in it]"""
    f = f'{HOME}/{p}'
    try: s = os.lstat(f)
    except (FileNotFoundError, NotADirectoryError): return {'kind': 'none'}, None
    if stat.S_ISLNK(s.st_mode): return {'kind': 'link', 'to': os.readlink(f)}, None
    if not stat.S_ISREG(s.st_mode): return {'kind': 'other'}, None      # a folder or the like: left alone
    with open(f, 'rb') as o: b = o.read()
    return {'kind': 'file', 'mode': stat.S_IMODE(s.st_mode), 'time': s.st_mtime_ns, 'sum': digest(b)}, b
def listed():
    r = []
    for p in FILES: r += sorted(os.path.relpath(x, HOME) for x in glob.glob(f'{HOME}/{p}', recursive=True) if not os.path.isdir(x)) if '*' in p else [p] if p != '.config/avelarc' or os.path.exists(f'{HOME}/{p}') else []
    for p in list(r):      # a link into a folder with dotfiles: what is changed is the file it points to
        f = f'{HOME}/{p}'; t = os.path.realpath(f)
        if os.path.islink(f) and os.path.isfile(t) and t.startswith(HOME + '/'): r.append(os.path.relpath(t, HOME))
    return list(dict.fromkeys(r))
def same(a, b): return a['kind'] == b['kind'] and all(a.get(k) == b.get(k) for k in ('to', 'mode', 'sum'))

# ---- the copies
def copies():
    """from old to new: [(folder, its list)]"""
    r = []
    for n in sorted(os.listdir(PLACE)) if os.path.isdir(PLACE) else []:
        if re.fullmatch(NAME, n):
            try: r.append((f'{PLACE}/{n}', opened(f'{PLACE}/{n}')))
            except (OSError, ValueError): pass
    return r
def opened(folder):
    with open(folder + '/list.json', encoding='utf-8') as f: d = json.load(f)
    if not isinstance(d, dict) or not isinstance(d.get('files'), dict): raise ValueError('list.json')
    for p, e in d['files'].items():
        if p.startswith('/') or '..' in p.split('/') or not isinstance(e, dict) or e.get('kind') not in ('file', 'link', 'none', 'other'): raise ValueError(p)
    return d
def write(path, data, mode=0o600):
    with open(path, 'wb') as f: os.fchmod(f.fileno(), mode); f.write(data); f.flush(); os.fsync(f.fileno())
def lists():
    r = {}
    for n, ways in LISTS.items():
        a = next((x for x in ways if shutil.which(x[0])), None); o = a and run(*a)
        if o and not o.returncode: r[n] = o.stdout
    return r
def save(reason):
    try:
        found = {p: state(p) for p in listed()}; extra = lists()
    except OSError as e: stop(f'This file cannot be copied: {why(e)}', f'Denne fil kan ikke kopieres: {why(e)}', f'Bu dosya kopyalanamıyor: {why(e)}')
    entries = {p: e for p, (e, _) in found.items()}; need = sum(len(b) for _, b in found.values() if b) + sum(map(len, extra.values())); known = copies()
    fresh = reason != 'back' and not here(); sums = {n: digest(b) for n, b in extra.items()}
    if known and [known[-1][1].get(k) for k in ('files', 'lists', 'before')] == [entries, sums, fresh]: return known[-1][0]      # nothing has changed since
    part = ''
    try:
        os.makedirs(PLACE, mode=0o700, exist_ok=True); v = os.statvfs(PLACE); free = v.f_bavail * v.f_frsize
        if free < need + (8 << 20): stop(f'There is too little room for a copy of your settings: {free >> 20} MB are free in {PLACE}, {(need >> 20) + 8} MB are needed.', f'Der er for lidt plads til en kopi af dine indstillinger: {free >> 20} MB er ledige i {PLACE}, der skal bruges {(need >> 20) + 8} MB.', f'Ayarlarının kopyası için yer az: {PLACE} içinde {free >> 20} MB boş, {(need >> 20) + 8} MB gerekir.')
        while True:
            name = time.strftime('%Y-%m-%d_%H-%M-%S')
            if not os.path.lexists(f'{PLACE}/{name}'): break
            time.sleep(.3)
        os.mkdir(f'{PLACE}/.{name}.part', 0o700); part = f'{PLACE}/.{name}.part'; os.mkdir(part + '/lists', 0o700)
        for p, (e, b) in found.items():
            if b is None: continue
            f = f'{part}/files/{p}'; os.makedirs(os.path.dirname(f), mode=0o700, exist_ok=True); write(f, b); os.utime(f, ns=(e['time'], e['time']))
            with open(f, 'rb') as o:
                if digest(o.read()) != e['sum']: raise OSError(5, 'the copy is not the same', f)
        for n, b in extra.items(): write(f'{part}/lists/{n}', b)
        with open(os.path.realpath(__file__), 'rb') as o: write(part + '/bring-back', o.read(), 0o700)
        source = HERE if os.path.isfile(HERE + '/uninstall.sh') else ''
        write(part + '/READ-ME.txt', note(f'{PLACE}/{name}', name, reason, fresh, source, len([1 for _, b in found.values() if b is not None])).encode())
        write(part + '/list.json', json.dumps({'why': reason, 'before': fresh, 'off': off(), 'from': source, 'desktop': re.sub(r'[^\w :.-]', '', os.environ.get('XDG_CURRENT_DESKTOP', ''))[:40], 'files': entries, 'lists': sums}, indent=1).encode())
        os.rename(part, f'{PLACE}/{name}'); part = ''
    except OSError as e:
        if part and re.fullmatch(re.escape(PLACE) + r'/\.' + NAME + r'\.part', part): shutil.rmtree(part, ignore_errors=True)      # half a copy is none
        stop(f'The copy of your settings could not be made: {why(e)}', f'Kopien af dine indstillinger kunne ikke laves: {why(e)}', f'Ayarlarının kopyası yapılamadı: {why(e)}')
    thin(); return f'{PLACE}/{name}'
def thin():
    """the newest few stay, and always the first one, the newest from before Avela and the one that Avela comes back from"""
    all_ = copies(); stay = {all_[0][0], *(f for f, _ in all_[-KEPT:]), *[f for f, d in all_ if d.get('before')][-1:], text(STATE + '/off').split('\n')[0]}
    for f, _ in all_:
        if f not in stay and re.fullmatch(re.escape(PLACE) + '/' + NAME, f): shutil.rmtree(f, ignore_errors=True)
def first(): return next((f for f, d in reversed(copies()) if d.get('before')), '')
def note(folder, name, reason, fresh, source, n):
    day = name[:10] + ' ' + name[11:16].replace('-', ':'); own = [l.split('\t')[2] for l in look()]
    r = [w(f'Your settings, {day}', f'Dine indstillinger, {day}', f'Ayarların, {day}'), '',
         {'install': w('Copied before Avela was installed.', 'Kopieret, før Avela blev installeret.', 'Avela kurulmadan önce kopyalandı.'), 'update': w('Copied before Avela was updated.', 'Kopieret, før Avela blev opdateret.', 'Avela güncellenmeden önce kopyalandı.'),
          'remove': w('Copied before Avela was removed.', 'Kopieret, før Avela blev fjernet.', 'Avela kaldırılmadan önce kopyalandı.'),
          'switch': w('Copied when Avela was switched off or on.', 'Kopieret, da Avela blev slået fra eller til.', 'Avela kapatılırken ya da açılırken kopyalandı.')}.get(reason, w('Copied before an older copy was brought back.', 'Kopieret, før en ældre kopi blev hentet tilbage.', 'Daha eski bir kopya geri getirilmeden önce kopyalandı.')), '']
    if fresh and source: r += [w('To remove Avela and have everything back as it was:', 'Sådan fjerner du Avela og får alt tilbage, som det var:', "Avela'yı kaldırıp her şeyi eski hâline getirmek için:"), f'    {source}/uninstall.sh', '']
    r += [w('To bring back only these settings, also without Avela:', 'Sådan henter du kun disse indstillinger tilbage, også uden Avela:', 'Yalnızca bu ayarları geri getirmek için, Avela olmadan da:'), f'    {folder}/bring-back', '']
    if own: r += [w('What you had made your own:', 'Det, du selv havde indrettet:', 'Kendine göre ayarladıkların:'), *('    ' + x for x in own), '']
    r += [w('In this folder:', 'I denne mappe:', 'Bu klasörde:'), f'    files    {n} ' + w('files, in the same places as in your home folder', 'filer, samme steder som i din hjemmemappe', 'dosya, ev klasöründeki yerleriyle'),
          '    lists    ' + w('installed programs and services that start by themselves', 'installerede programmer og tjenester, der starter af sig selv', 'kurulu programlar ve kendiliğinden başlayan hizmetler'), '',
          w('You may delete this folder when you no longer need the way back.', 'Du må gerne slette mappen, når du ikke længere har brug for vejen tilbage.', 'Geri dönüşe gerek kalmayınca bu klasörü silebilirsin.'), '']
    return '\n'.join(r)

# ---- the way back
def other(e, p):
    try: return not same(e, state(p)[0])
    except OSError: return True
def differs(d): return [p for p, e in d['files'].items() if e['kind'] != 'other' and not (d.get('off') and re.match(OURS, p)) and other(e, p)]
def gtk(folder):
    """the settings of GTK programs, which are not in a file that can be copied: what was there, when it is something else now"""
    if not os.path.isfile(folder + '/lists/gtk-settings.txt') or not shutil.which('dconf'): return None
    was = text(folder + '/lists/gtk-settings.txt'); now = run('dconf', 'dump', GTK); return was if now and not now.returncode and now.stdout.decode('utf-8', 'replace') != was else None
def back(folder, stay=False):
    folder = os.path.realpath(folder)
    try: d = opened(folder)
    except (OSError, ValueError): stop(f'There is no copy in {folder}, or it is damaged.', f'Der er ingen kopi i {folder}, eller den er beskadiget.', f'{folder} içinde bir kopya yok ya da bozuk.')
    if here() and d.get('before'):
        how = d.get('from') or HERE; stop(f'Avela is still installed and would change the settings again. This removes it, and asks about the way back: {how}/uninstall.sh', f'Avela er stadig installeret og ville ændre indstillingerne igen. Dette fjerner den og spørger om vejen tilbage: {how}/uninstall.sh', f"Avela hâlâ kurulu, ayarları yine değiştirir. Bu onu kaldırır ve geri dönüşü sorar: {how}/uninstall.sh")
    data = {}
    for p, e in d['files'].items():
        if e['kind'] != 'file': continue
        try:
            with open(f'{folder}/files/{p}', 'rb') as o: data[p] = o.read()
        except OSError: data[p] = b''
        if digest(data[p]) != e['sum']: stop(f'This copy is damaged, nothing was changed: {p}', f'Denne kopi er beskadiget, intet er ændret: {p}', f'Bu kopya bozuk, hiçbir şey değişmedi: {p}')
    todo = [p for p in differs(d) if not (stay and re.match(OWN, p))]; look_ = gtk(folder)
    if not todo and look_ is None: print(w('Everything is as it was already.', 'Alt er allerede, som det var.', 'Her şey zaten eskisi gibi.')); return
    now = os.environ.get('AVELA_SAVED', ''); now = now if re.fullmatch(re.escape(PLACE) + '/' + NAME, now) and os.path.isdir(now) else save('back')      # so this, too, can be taken back
    plasma = PANELS in todo and run('systemctl', '--user', 'is-active', '-q', 'plasma-plasmashell'); plasma = plasma and not plasma.returncode
    if plasma: run('systemctl', '--user', 'stop', 'plasma-plasmashell')      # it would write its own version over the file
    failed = []
    for p in todo:
        e = d['files'][p]; f = f'{HOME}/{p}'
        try:
            if os.path.isdir(f) and not os.path.islink(f): raise OSError(21, 'a folder is in its place', f)
            if e['kind'] == 'none':
                os.unlink(f); up = os.path.dirname(p)
                while up not in ('', '.config', '.local', '.local/bin', '.local/share', '.local/state', '.icons'):      # only what is empty now
                    try: os.rmdir(f'{HOME}/{up}'); up = os.path.dirname(up)
                    except OSError: break
                continue
            os.makedirs(os.path.dirname(f), mode=0o700, exist_ok=True); t = f'{f}.bring-back'
            if os.path.lexists(t): os.unlink(t)
            if e['kind'] == 'link': os.symlink(e['to'], t)
            else: write(t, data[p], e['mode']); os.utime(t, ns=(e['time'], e['time']))
            os.replace(t, f)
        except OSError as x: failed.append(why(x))
    if look_ is not None: run('dconf', 'reset', '-f', GTK); subprocess.run(['dconf', 'load', GTK], input=look_.encode(), capture_output=True)
    if plasma: run('systemctl', '--user', 'start', 'plasma-plasmashell')
    for a in (['/KGlobalSettings', 'org.kde.KGlobalSettings.notifyChange', 'int32:0', 'int32:0'], ['/KGlobalSettings', 'org.kde.KGlobalSettings.notifyChange', 'int32:5', 'int32:0'], *(['/KIconLoader', 'org.kde.KIconLoader.iconChanged', f'int32:{g}'] for g in range(6))): run('dbus-send', '--session', '--type=signal', *a, wait=5)
    run('qdbus6', 'org.kde.KWin', '/KWin', 'org.kde.KWin.reconfigure', wait=5)
    if failed: stop('\n'.join([w('These could not be brought back:', 'Disse kunne ikke hentes tilbage:', 'Bunlar geri getirilemedi:'), *failed]))
    print(w(f'{len(todo)} files are as they were. Log out and in once, so that every program sees it.', f'{len(todo)} filer er, som de var. Log ud og ind en gang, så alle programmer ser det.', f'{len(todo)} dosya eskisi gibi. Bütün programlar görsün diye bir kez çıkış yapıp yeniden gir.'))
    print(w('What you had until now is kept in', 'Det, du havde indtil nu, er gemt i', 'Şu ana kadar olan şurada saklandı:'), now)

def forget(folder):
    for p, e in opened(folder)['files'].items():
        if not re.match(OWN, p) or e['kind'] != 'file' or not os.path.isfile(f'{folder}/files/{p}') or other(e, p): continue
        os.unlink(f'{HOME}/{p}'); up = os.path.dirname(p)
        while up.startswith('.config/avela'):
            try: os.rmdir(f'{HOME}/{up}'); up = os.path.dirname(up)
            except OSError: break

# ---- what somebody has made their own
def value(file, group, key, base=None):
    m = re.search(rf'(?ms)^\[{re.escape(group)}\]\n(.*?)(?=^\[|\Z)', text(f'{base or HOME + "/.config"}/{file}')); m = m and re.search(rf'(?m)^{re.escape(key)}(?:\[\$\w+\])?=(.*)$', m[1]); return m[1].strip() if m else ''
def chosen(file, group, key, plain):
    """what it is set to, unless it is what KDE or this Linux comes with"""
    v = value(file, group, key); return '' if not v or re.match(plain, v, re.I) or v in [value(file, group, key, b) for b in ('/etc/xdg', '/etc/skel/.config', '/usr/share/kde-settings/kde-profile/default/xdg')] else v
def called(kind, id):
    for d in (HOME + '/.local/share', '/usr/share'):
        for n in ('metadata.json', 'metadata.desktop'):
            t = text(f'{d}/{kind}/{id}/{n}'); m = re.search(r'"Name"\s*:\s*"([^"]+)"', t) or re.search(r'(?m)^Name=(.+)$', t)
            if m: return m[1]
    return id
def unit(name): return 'app-' + re.sub(r'[^A-Za-z0-9:_.]', lambda m: ''.join(f'\\x{b:02x}' for b in m[0].encode()), name) + '@autostart.service'      # the name systemd gives it
def bars():
    r = {}
    for f in sorted(glob.glob(HOME + '/.config/autostart/*.desktop')):
        t = text(f); m = re.search(r'(?m)^Exec=(.*)$', t)
        if not m or re.search(r'(?mi)^Hidden=true', t): continue
        n = next((os.path.basename(x) for x in re.findall(r'[\w./+-]+', m[1]) if os.path.basename(x) in BARS), None)
        if n: r[n] = unit(os.path.basename(f)[:-8])
    for f in sorted(glob.glob(HOME + '/.config/systemd/user/*.wants/*.service')):
        n = os.path.basename(f)[:-8]
        if n in BARS and os.path.realpath(f) != '/dev/null': r[n] = n + '.service'
    return r
def look():
    r = []; add = lambda word, hand, label, what, more='': r.append('\t'.join((word, str(int(bool(hand))), re.sub(r'\s+', ' ', f'{label}: {what}')[:110], more)))
    breeze = r'(breeze|avela|org\.kde\.breeze|default$|hicolor$)'
    v = chosen('kdeglobals', 'KDE', 'LookAndFeelPackage', breeze)
    if v: add('theme', 0, w('Global theme', 'Globalt tema', 'Genel tema'), called('plasma/look-and-feel', v))
    v = chosen('kdeglobals', 'General', 'ColorScheme', breeze)
    if v: add('colours', 0, w('Colours', 'Farver', 'Renkler'), v)
    v = chosen('kdeglobals', 'Icons', 'Theme', breeze)
    if v: add('icons', 0, w('Icons', 'Ikoner', 'Simgeler'), v)
    v = chosen('kcminputrc', 'Mouse', 'cursorTheme', breeze)
    if v: add('pointers', 0, w('Mouse pointer', 'Musemarkør', 'Fare imleci'), v)
    plug = re.findall(r'(?m)^([\w.-]+)Enabled=true$', (re.search(r'(?ms)^\[Plugins\]\n(.*?)(?=^\[|\Z)', text(HOME + '/.config/kwinrc')) or [0, ''])[1])
    frame = chosen('kwinrc', 'org.kde.kdecoration2', 'theme', breeze + r'|darkly|__aurorae__svg__breeze'); style = chosen('kdeglobals', 'KDE', 'widgetStyle', breeze + '|darkly|fusion$')
    v = [re.sub('^__aurorae__svg__', '', frame), style, *(called('kwin/' + k, n) for n in plug for k in ('effects', 'scripts') if n != 'avela_motion' and os.path.isdir(f'{HOME}/.local/share/kwin/{k}/{n}'))]; v = [x for x in v if x]
    if v: add('windows', 0, w('Windows', 'Vinduer', 'Pencereler'), ', '.join(v))
    t = text(f'{HOME}/{PANELS}'); parts = dict(re.findall(r'(?ms)^\[Containments\]\[(\d+)\]\n(.*?)(?=^\[|\Z)', t)); plugin = lambda s: (re.search(r'(?m)^plugin=(.+)$', s) or [0, ''])[1]
    if t and 'plugin=avela.' not in t:
        n = sum(plugin(s) in ('org.kde.panel', 'org.kde.latte.containment') for s in parts.values()); own = list(dict.fromkeys(plugin(s) for _, s in re.findall(r'(?ms)^\[Containments\]\[(\d+)\]\[Applets\]\[\d+\]\n(.*?)(?=^\[|\Z)', t) if not plugin(s).startswith(('org.kde.', 'avela.')))); own = [x for x in own if x]
        free = sum(1 for c, _ in re.findall(r'(?ms)^\[Containments\]\[(\d+)\]\[Applets\]\[\d+\]\n(.*?)(?=^\[|\Z)', t) if plugin(parts.get(c, '')) in ('org.kde.desktopcontainment', 'org.kde.plasma.folder'))
        v = ([w(f'{n} panels', f'{n} paneler', f'{n} panel')] if n > 1 else []) + ([w(f'{free} on the desktop', f'{free} på skrivebordet', f'masaüstünde {free}')] if free else []) + [called('plasma/plasmoids', x) for x in own[:4]]
        if v: add('panels', 1, w('Panels and widgets', 'Paneler og widgets', "Paneller ve widget'lar"), ', '.join(v))
    v = chosen('plasmarc', 'Theme', 'name', breeze)
    if v: add('panels', 0, w('Plasma style', 'Plasma-stil', 'Plasma biçimi'), called('plasma/desktoptheme', v))
    pic = []
    for c, s in parts.items():
        p = (re.search(r'(?m)^wallpaperplugin=(.+)$', s) or [0, ''])[1]
        if not p or plugin(s).startswith(('org.kde.panel', 'org.kde.plasma.private')): continue
        v = value(PANELS[8:], f'Containments][{c}][Wallpaper][{p}][General', 'Image').removeprefix('file://').rstrip('/')
        if p != 'org.kde.image': pic.append(called('plasma/wallpapers', p))
        elif v and not v.startswith(('/usr/share/wallpapers', HOME + '/.local/share/wallpapers/avela-')): pic.append(os.path.basename(v))
    if pic: add('wallpaper', 1, w('Wallpaper', 'Baggrund', 'Duvar kâğıdı'), ', '.join(dict.fromkeys(pic)))
    theme = next((x for x in (chosen(f'gtk-{v}.0/settings.ini', 'Settings', 'gtk-theme-name', breeze + '|adwaita') for v in (3, 4)) if x), ''); hand = 0
    for v in (3, 4):
        f = f'{HOME}/.config/gtk-{v}.0/gtk.css'; rest = re.sub(r'(?s)/\*.*?\*/|@import (?:url\()?[\'"](?:colors|window_decorations|avela|noctalia)\.css[\'"]\)?;', '', text(f)).strip()
        if rest or os.path.islink(f): hand = 1
    if theme or hand: add('gtk', hand, w('Programs made with GTK', 'Programmer lavet med GTK', 'GTK ile yapılan programlar'), ', '.join(x for x in (theme, w('changed by hand', 'ændret i hånden', 'elle değiştirilmiş') if hand else '') if x))
    prof = chosen('konsolerc', 'Desktop Entry', 'DefaultProfile', 'avela'); ff = text(HOME + '/.config/fastfetch/config.jsonc'); mine = ff and ff != text(STATE + '/fastfetch.last')
    if prof or mine: add('terminal', 1, 'Terminal', ', '.join(x for x in (re.sub(r'\.profile$', '', prof), 'fastfetch' if mine else '') if x))
    v = value('kscreenlockerrc', 'Greeter][Wallpaper][org.kde.image][General', 'Image').removeprefix('file://').rstrip('/')
    if v and not v.startswith('/usr/share/wallpapers'): add('lock', 0, w('Lock screen', 'Låseskærm', 'Kilit ekranı'), os.path.basename(v))
    dm = os.path.basename(os.path.realpath('/etc/systemd/system/display-manager.service'))
    if dm == 'sddm.service':
        v = [x for f in ['/etc/sddm.conf', *sorted(glob.glob('/etc/sddm.conf.d/*.conf'))] for x in re.findall(r'(?m)^Current=(.+)$', text(f))]
        if v and not re.match('breeze|maldives|maya|elarun', v[-1]): add('login', 0, w('Login screen', 'Loginskærm', 'Giriş ekranı'), v[-1])
    for n, u in bars().items(): add('bar', 0, w('Starts by itself', 'Starter af sig selv', 'Kendiliğinden başlar'), n, u)
    away = {}
    for p in listed():
        f = f'{HOME}/{p}'; t = os.path.realpath(f)
        if os.path.isfile(f) and t != os.path.realpath(HOME) + '/' + p and t.startswith(os.path.realpath(HOME) + '/'): away['~/' + os.path.relpath(t, os.path.realpath(HOME)).split('/')[0]] = 1
    if away: add('files', 1, w('Your own files, linked from', 'Dine egne filer, linket fra', 'Kendi dosyaların, şuradan bağlı'), ', '.join(away))
    return r

def main(a):
    if os.path.basename(__file__) == 'bring-back' and a in ([], ['--yes']):      # in a copy, for itself
        folder = os.path.dirname(os.path.realpath(__file__))
        if not a:
            if not sys.stdin.isatty(): stop('Run this in a terminal, or with --yes.', 'Kør dette i en terminal eller med --yes.', "Bunu bir terminalde ya da --yes ile çalıştır.")
            try: r = input(w('Put your settings back as they were in this copy? What you have now is kept too. [Y/n] ', 'Skal dine indstillinger tilbage, som de var i denne kopi? Det, du har nu, bliver også gemt. [J/n] ', 'Ayarların bu kopyadaki hâline dönsün mü? Şu anki de saklanır. [E/h] ')).strip().lower()
            except (EOFError, KeyboardInterrupt): r = 'n'
            if r and r[0] not in 'yje': print(w('Nothing was changed.', 'Intet er ændret.', 'Hiçbir şey değişmedi.')); return
        back(folder)
    elif a == ['look']: print('\n'.join(look()))
    elif len(a) == 2 and a[0] == 'save' and a[1] in ('install', 'update', 'remove', 'switch', 'back'): print(save(a[1]))
    elif a == ['first']: print(first())
    elif len(a) == 2 and a[0] == 'differs': print('\n'.join(differs(opened(a[1]))))
    elif len(a) in (2, 3) and a[0] == 'back' and a[2:] in ([], ['stay']): back(a[1], len(a) == 3)
    elif len(a) == 2 and a[0] == 'forget': forget(a[1])
    else: sys.exit(__doc__)
if __name__ == '__main__': os.umask(0o077); main(sys.argv[1:])
