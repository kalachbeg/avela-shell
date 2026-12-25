#!/usr/bin/env python3
"""A program for Windows was opened: what it says about itself and what can be done with it. The file is only read, never started by itself.
exe.py look FILE         {file, kind, name, maker, version, linux, with, steam, store}
exe.py run FILE ID       opens it with one of the programs named under "with"
"""
import json, os, re, shutil, struct, subprocess, sys
sys.dont_write_bytecode = True; HERE = os.path.dirname(os.path.realpath(__file__)); sys.path.insert(0, HERE)
import programs as P
TYPES = ['application/vnd.microsoft.portable-executable', 'application/x-msi', 'application/x-ms-dos-executable', 'application/x-msdos-program', 'application/x-msdownload', 'application/x-ms-installer']
RUNNERS = re.compile(r'(?i)bottles|wine|proton|lutris|crossover|playonlinux|heroic')
MOST = 4 << 20      # more is never read in one piece
# our own short list: what a Windows program is called there -> its Linux version, or a program that does the same (then it is named).
# [a word in the name, its id on Flathub, what it is called, is it the same program]
LINUX = [[re.compile(r'(?i)(?:(?:the|install|setup|get|mozilla) )?(?:' + a + r')(?!\w)(.*)'), *b] for a, *b in (
    ['firefox', 'org.mozilla.firefox', 'Firefox', 1], ['thunderbird', 'org.mozilla.thunderbird', 'Thunderbird', 1], ['(?:google )?chrome', 'com.google.Chrome', 'Google Chrome', 1], ['brave', 'com.brave.Browser', 'Brave', 1],
    ['microsoft edge', 'com.microsoft.Edge', 'Microsoft Edge', 1], ['opera', 'com.opera.Opera', 'Opera', 1], ['vivaldi', 'com.vivaldi.Vivaldi', 'Vivaldi', 1], ['discord', 'com.discordapp.Discord', 'Discord', 1], ['spotify', 'com.spotify.Client', 'Spotify', 1],
    ['steam', 'com.valvesoftware.Steam', 'Steam', 1], ['vlc', 'org.videolan.VLC', 'VLC', 1], ['libreoffice', 'org.libreoffice.LibreOffice', 'LibreOffice', 1], ['onlyoffice', 'org.onlyoffice.desktopeditors', 'ONLYOFFICE', 1], ['microsoft office|office 365|microsoft 365', 'org.libreoffice.LibreOffice', 'LibreOffice', 0],
    ['obs studio|obs-studio', 'com.obsproject.Studio', 'OBS Studio', 1], ['gimp', 'org.gimp.GIMP', 'GIMP', 1], ['krita', 'org.kde.krita', 'Krita', 1], ['inkscape', 'org.inkscape.Inkscape', 'Inkscape', 1], ['blender', 'org.blender.Blender', 'Blender', 1], ['audacity', 'org.audacityteam.Audacity', 'Audacity', 1],
    ['kdenlive', 'org.kde.kdenlive', 'Kdenlive', 1], ['handbrake', 'fr.handbrake.ghb', 'HandBrake', 1], ['zoom', 'us.zoom.Zoom', 'Zoom', 1], ['microsoft teams|teams installer', 'com.github.IsmaelMartinez.teams_for_linux', 'Teams for Linux', 0], ['slack', 'com.slack.Slack', 'Slack', 1],
    ['telegram', 'org.telegram.desktop', 'Telegram', 1], ['whatsapp', 'com.rtosta.zapzap', 'ZapZap', 0], ['signal', 'org.signal.Signal', 'Signal', 1], ['visual studio code|vscode', 'com.visualstudio.code', 'Visual Studio Code', 1], ['notepad\\+\\+|npp', 'org.kde.kate', 'Kate', 0],
    ['7-zip|7zip|7z\\d*|winrar|winzip', 'org.kde.ark', 'Ark', 0], ['qbittorrent', 'org.qbittorrent.qBittorrent', 'qBittorrent', 1], ['utorrent|bittorrent', 'org.qbittorrent.qBittorrent', 'qBittorrent', 0], ['epic games|epicgames|gog galaxy', 'com.heroicgameslauncher.hgl', 'Heroic', 0], ['minecraft', 'org.prismlauncher.PrismLauncher', 'Prism Launcher', 0],
    ['bitwarden', 'com.bitwarden.desktop', 'Bitwarden', 1], ['1password', 'com.onepassword.OnePassword', '1Password', 1], ['keepass|keepassxc', 'org.keepassxc.KeePassXC', 'KeePassXC', 0], ['nextcloud', 'com.nextcloud.desktopclient.nextcloud', 'Nextcloud', 1], ['dropbox', 'com.dropbox.Client', 'Dropbox', 1],
    ['filezilla', 'org.filezillaproject.Filezilla', 'FileZilla', 1], ['putty', 'uk.org.greenend.chiark.sgtatham.putty', 'PuTTY', 1], ['unity hub', 'com.unity.UnityHub', 'Unity Hub', 1], ['godot', 'org.godotengine.Godot', 'Godot', 1], ['obsidian', 'md.obsidian.Obsidian', 'Obsidian', 1], ['calibre', 'com.calibre_ebook.calibre', 'calibre', 1],
    ['anydesk', 'com.anydesk.Anydesk', 'AnyDesk', 1], ['wireshark', 'org.wireshark.Wireshark', 'Wireshark', 1], ['freecad', 'org.freecad.FreeCAD', 'FreeCAD', 1], ['darktable', 'org.darktable.Darktable', 'darktable', 1])]

PLAIN = {'opera', 'zoom', 'signal', 'slack', 'steam', 'brave', 'blender', 'discord', 'dropbox', 'putty', 'vivaldi', 'obsidian', 'minecraft', 'telegram', 'godot', 'calibre'}      # also ordinary words: a game may begin with one, so little may follow
FILLER = re.compile(r'(?i)(\W|\b(setup|installer|install|update|updater|browser|client|service|bootstrapper|desktop|launcher|messenger|app|application|stable|release|suite|x|x64|x86|win|win32|win64|amd64|arm64|bit|user|full|online|meetings?|workplace|inc|engine|ce|en|us|release)\b)*')
def linux(names):
    for n in names:
        for word, *rest in LINUX:
            if (m := word.match(n)) and (m[0][:len(m[0]) - len(m[1])].split()[-1].lower() not in PLAIN or FILLER.fullmatch(m[1])): return rest
class Broken(Exception): pass
class File:
    def __init__(self, path):
        self.f = open(path, 'rb'); self.size = os.fstat(self.f.fileno()).st_size
    def at(self, pos, n):
        if not (0 <= pos <= self.size and 0 <= n <= MOST and pos + n <= self.size): raise Broken
        self.f.seek(pos); b = self.f.read(n)
        if len(b) != n: raise Broken
        return b
    def get(self, form, pos): return struct.unpack(form, self.at(pos, struct.calcsize(form)))

def clean(t): return ' '.join(re.sub(r'[\x00-\x1f\x7f-\x9f\u200b-\u200f\u2028-\u202e\u2066-\u2069\ufeff\ud800-\udfff]', ' ', t).split())[:120]      # nothing invisible, nothing that turns the direction round

def pe(f):
    """the words in the version data of an .exe; {} when it has none or they cannot be read"""
    head, = f.get('<I', 60)
    if f.at(head, 4) != b'PE\0\0': raise Broken
    count, = f.get('<H', head + 6); size, = f.get('<H', head + 20); opt = head + 24; magic, = f.get('<H', opt)
    if magic not in (0x10b, 0x20b) or count > 96: raise Broken
    try: return version(f, count, size, opt, opt + (92 if magic == 0x10b else 108))
    except (Broken, struct.error): return {}
def version(f, count, size, opt, dirs):
    n, = f.get('<I', dirs)
    if n < 3: return {}
    rva, _ = f.get('<II', dirs + 4 + 16)
    if not rva: return {}
    parts = [f.get('<IIII', opt + size + 40 * i + 8) for i in range(count)]      # size in memory, address, size in the file, place in the file
    def place(a):
        for v, at, raw, pos in parts:
            if at <= a < at + max(v, raw) and a - at < raw: return pos + a - at
        raise Broken
    base = place(rva)
    def entries(at):
        named, ids = f.get('<HH', at + 12)
        if named + ids > 4096: raise Broken
        return [f.get('<II', at + 16 + 8 * i) for i in range(named + ids)]
    at = next((v for k, v in entries(base) if k == 16), 0)      # 16: version data; then the name, then the language
    for _ in range(2):
        if not at & 0x80000000: return {}
        l = entries(base + (at & 0x7fffffff))
        if not l: return {}
        at = l[0][1]
    if at & 0x80000000: raise Broken
    a, n = f.get('<II', base + at); b = f.at(place(a), min(n, 1 << 16)); r = {}
    def text(pos, end):
        e = pos
        while e + 1 < end and b[e:e + 2] != b'\0\0': e += 2
        return b[pos:e].decode('utf-16-le', 'replace'), e + 2
    def walk(pos, end, deep):
        for _ in range(500):
            pos = (pos + 3) & ~3
            if pos + 6 > end: return
            n, vn, kind = struct.unpack_from('<HHH', b, pos)
            if n < 6: return
            stop = min(end, pos + n); key, p = text(pos + 6, stop); p = (p + 3) & ~3
            if deep == 3: r.setdefault(key, clean(text(p, stop)[0]))
            elif deep: walk(p, stop, deep + 1)
            else: walk(p + vn, stop, 1)
            pos += n
    walk(0, len(b), 0); return r

ABOUT = bytes.fromhex('e0859ff2f94f6810ab9108002b27b3d9')      # how the summary of an .msi begins
def msi(f):
    """title, subject and maker out of the summary of an .msi"""
    pos, tail = 0, b''; r = {}
    while pos < min(f.size, 256 << 20):
        b = f.at(pos, min(MOST, f.size - pos)); i = (tail + b).find(ABOUT)
        if i >= 0: at = pos - len(tail) + i; break
        tail = b[-15:]; pos += len(b)
    else: return r
    b = f.at(at + 20, max(0, min(4096, f.size - at - 20))); start = f.get('<I', at + 16)[0] - 48      # counted from the head of the summary, 48 bytes in front of b
    if not 0 <= start < len(b) - 8: return r
    n, = struct.unpack_from('<I', b, start + 4); page = 1252
    for i in range(min(n, 40)):
        if start + 16 + 8 * i > len(b): break
        k, o = struct.unpack_from('<II', b, start + 8 + 8 * i); p = start + o
        if p + 8 > len(b): continue
        kind, v = struct.unpack_from('<II', b, p)
        if k == 1 and kind == 2: page = v & 0xffff
        elif k in (2, 3, 4) and kind == 30 and v <= 1000 and p + 8 + v <= len(b):
            try: t = b[p + 8:p + 8 + v].split(b'\0')[0].decode('utf-8' if page == 65001 else 'cp%d' % page, 'replace')
            except LookupError: t = b[p + 8:p + 8 + v].split(b'\0')[0].decode('latin-1')
            r[k] = clean(t)
    return r

def look(path):
    r = {'file': clean(os.path.basename(path)), 'kind': '', 'name': '', 'maker': '', 'version': '', 'linux': None, 'with': [], 'steam': False, 'store': False, 'broken': False}
    if not os.path.isfile(path): return {**r, 'error': 'This file is no longer there.'}
    try:
        f = File(path); head = f.at(0, min(8, f.size))
        if head[:2] == b'MZ':
            r['kind'] = 'exe'
            v = pe(f); names = [v.get('ProductName', ''), v.get('FileDescription', '')]
            r.update(name=next((x for x in names if x), ''), maker=v.get('CompanyName', ''), version=v.get('ProductVersion') or v.get('FileVersion', ''))
        elif head == bytes.fromhex('d0cf11e0a1b11ae1'):
            r['kind'] = 'msi'; v = msi(f); names = [v.get(3, ''), v.get(2, '')]
            r.update(name=next((x for x in names if x and x != 'Installation Database'), ''), maker=v.get(4, ''))
        else: return r
    except OSError: return {**r, 'error': 'This file cannot be read.'}
    except (Broken, struct.error): r['broken'] = r['kind'] == 'exe'; names = []
    apps = P.programs(); here = {n[:-8].lower(): n for n, e in apps.items() if e['ok']}
    f = re.sub(r'(?i)(?<=\w)(user)?(setup|installer)', ' setup', re.sub(r'(?i)\.(exe|msi)$', '', r['file'])); found = linux([*names, ' '.join(re.sub(r'[_.\d]+|(?<=\d)-|-(?=\d)', ' ', f).split())])
    if found:
        i, name, same = found; got = here.get(i.lower()) or next((n for n, e in apps.items() if e['ok'] and e['shown'] and (e.get('Name') or '').lower() == name.lower()), '')
        r['linux'] = {'id': i, 'name': name, 'same': bool(same), 'here': got, 'icon': apps[got].get('Icon', '') if got else ''}
    r['with'] = runners(apps); r['steam'] = any(k == 'steam' or k == 'com.valvesoftware.steam' for k in here)
    r['store'] = any(e['ok'] and 'x-scheme-handler/appstream' in e['types'] for e in apps.values())
    return r
def runners(apps):
    can = [n for n, e in apps.items() if e['ok'] and set(e['types']) & set(TYPES) and RUNNERS.search(n + ' ' + e.get('Exec', '')) and not n.startswith('avela-')]
    r = [{'id': n, 'name': apps[n]['name'], 'icon': apps[n].get('Icon', '')} for n in sorted(can, key=lambda n: ('bottles' not in n.lower(), n))]
    if not r and shutil.which('wine'): r = [{'id': 'wine', 'name': 'Wine', 'icon': 'wine'}]
    return r
def go(path, n):
    apps = P.programs()
    if n not in [x['id'] for x in runners(apps)] or not os.path.isfile(path): return {'error': 'That did not work.'}
    args = ['wine', 'start', '/unix', path] if n == 'wine' else ['gio', 'launch', f'{apps[n]["at"]}/applications/{n}', path]
    if n != 'wine' and not os.path.isfile(args[2]): return {'error': 'That did not work.'}
    try: p = subprocess.Popen(args, cwd=os.path.dirname(path), stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
    except OSError: return {'error': 'That did not work.'}
    try: return {'error': 'That did not work.'} if p.wait(1.5) else {}
    except subprocess.TimeoutExpired: return {}

if __name__ == '__main__':
    a = sys.argv[1:]
    if a[:1] == ['look'] and len(a) == 2: print(json.dumps(look(os.path.abspath(a[1]))))
    elif a[:1] == ['run'] and len(a) == 3: print(json.dumps(go(os.path.abspath(a[1]), a[2])))
    else: sys.exit(__doc__)
