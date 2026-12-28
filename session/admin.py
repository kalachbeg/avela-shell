#!/usr/bin/env python3
"""The few things in the settings that need the rights of the administrator. What may be done stands below, nothing else can be
asked for. The system's own window asks for the password; nothing in here ever sees it. Answers in JSON, {} or {error, page}.
admin.py parts               which of Avela's own parts are in place: {name: no | yes | old | package}, and for whom the one for batteries is: [mouse ...]
admin.py add PART            puts one in place, or the newer one; admin.py drop PART takes it away
admin.py install PACKAGES    from the list below, admin.py start SERVICE, admin.py clock, admin.py driver, admin.py language tr_TR.UTF-8
admin.py hub                 adds Flathub, admin.py app ID installs a program from there; Flatpak asks for the password itself
"""
import hashlib, importlib.machinery, importlib.util, io, json, os, re, shutil, stat, subprocess, sys, tarfile, tempfile
sys.dont_write_bytecode = True; HERE = os.path.dirname(os.path.realpath(__file__))
ENV = {**os.environ, 'LC_ALL': 'C.UTF-8'}; BASE = os.environ.get('AVELA_ROOT', '')      # a folder instead of the computer, for tests
PACKAGES = set('cups cups-pdf bluez bluez-utils ffmpeg gst-libav gst-plugins-good gst-plugins-bad gst-plugins-ugly noto-fonts-emoji noto-fonts-cjk flatpak pacman-contrib vulkan-radeon vulkan-intel nvidia-utils nvidia-open accountsservice pipewire pipewire-audio wireplumber'.split())
# what Debian and Ubuntu call them, where the name is another one
DEB = {'cups-pdf': 'printer-driver-cups-pdf', 'bluez-utils': 'bluez', 'gst-libav': 'gstreamer1.0-libav', 'gst-plugins-good': 'gstreamer1.0-plugins-good', 'gst-plugins-bad': 'gstreamer1.0-plugins-bad', 'gst-plugins-ugly': 'gstreamer1.0-plugins-ugly',
       'noto-fonts-emoji': 'fonts-noto-color-emoji', 'noto-fonts-cjk': 'fonts-noto-cjk', 'pipewire-audio': 'libspa-0.2-modules', 'pipewire': 'libspa-0.2-modules'}
ARCH = {'pacman-contrib', 'vulkan-radeon', 'vulkan-intel', 'nvidia-utils', 'nvidia-open'}      # only there
def packer(): return 'pacman' if shutil.which('pacman') else 'apt' if shutil.which('apt-get') and shutil.which('dpkg') else ''
SERVICES = {'cups': 'cups.service', 'bluetooth': 'bluetooth.service', 'network': 'NetworkManager.service'}
LIB = '/usr/local/lib/avela/'; RULES = '/usr/share/polkit-1/actions/'
# the folder in session/ with its setup, and where its files go
PARTS = {'charge': ('charge', {'avela-charge': LIB, 'avela-charge.service': '/etc/systemd/system/', '90-avela-charge.rules': '/etc/udev/rules.d/'}),
         'updates': ('root', {'packages': LIB, 'local.avela.packages.policy': RULES}),
         'scroll': ('scroll', {'60-avela-scroll.lua': '/etc/libinput/plugins/'}),
         'remove': ('remove', {'remove-work': LIB, 'local.avela.remove.policy': RULES})}
# Root never opens a file of ours: it is handed a copy, and takes it only when it is the one that was read before the password was given.
# The copy lies in /run, which is empty after the next start, so nothing has to be cleared away.
UNPACK = '''set -eu; umask 077; d=$(mktemp -d /run/avela-setup.XXXXXXXX); head -c 1000000 > "$d/tar"
[ "$(sha256sum < "$d/tar")" = "$1  -" ] || exit 9; shift; tar -xf "$d/tar" -C "$d" --no-same-owner; umask 022; sh "$d/setup" "$@"'''

class Bad(Exception):
    def __init__(self, text, page=''): super().__init__(text); self.page = page
NO = 'The password was not given, so nothing was changed.'
def tell(*words): print('step:', *words, file=sys.stderr, flush=True)
def comm(pid):
    try:
        with open(f'/proc/{pid}/comm') as f: return f.read().strip()
    except OSError: return ''
def run(args, t=60):
    try: return subprocess.run(args, env=ENV, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True, errors='replace', timeout=t)
    except (OSError, subprocess.TimeoutExpired): return subprocess.CompletedProcess(args, 127, '', '')
def follow(args, data=None):
    """(how it ended, what it said). It writes to a file and not to us: when the settings are closed, it goes on undisturbed"""
    with tempfile.TemporaryFile() as log, tempfile.TemporaryFile() as give:
        if data: give.write(data); give.seek(0)
        try: p = subprocess.Popen(args, env=ENV, stdin=give if data else subprocess.DEVNULL, stdout=log, stderr=log, start_new_session=True)
        except OSError: return 127, ''
        read = lambda: os.pread(log.fileno(), 4000000, 0).decode('utf-8', 'replace'); last = None
        while True:
            try: code = p.wait(.25)
            except subprocess.TimeoutExpired: code = None
            if code is not None: return code, read()
            done = re.findall(r'^\(\s*(\d+)/(\d+)\) (?:installing|upgrading|removing) ', read(), re.M)
            now = ['asking'] if comm(p.pid) == 'pkexec' else ['working', *(done[-1] if done else ())]
            if now != last: last = now; tell(*now)
def root(*args, data=None):
    """(how it ended, what it said): one program as root, with its full path and its words one by one"""
    if not shutil.which('pkexec'): raise Bad('The window for the password is missing on this computer. Use the terminal instead.')
    code, text = follow(['pkexec', *args], data)
    if code == 126 or code == 127 and (not text.strip() or 'Not authorized' in text): raise Bad(NO)
    return code, text

def why(text):
    """the words of pacman and apt, in ours"""
    for sign, said in (('unable to lock database', 'Another program is installing or removing something right now.'), ('Could not get lock', 'Another program is installing or removing something right now.'), ('Unable to fetch', 'The servers did not have it. Install the updates first, then try again.'), ('Unable to locate package', 'The servers did not have it. Install the updates first, then try again.'), ('unmet dependencies', 'It does not fit together with something that is installed. In the terminal you can read what it is and decide.'), ('failed retrieving file', 'The servers did not have it. Install the updates first, then try again.'), ('target not found', 'The servers did not have it. Install the updates first, then try again.'),
                       ('not enough free disk space', 'There is not enough room on the disk'), ('conflict', 'It does not fit together with something that is installed. In the terminal you can read what it is and decide.')):
        if sign in text: return Bad(said, 'updates' if 'updates first' in said else '')
    return Bad('That did not work.')
def install(names):
    if not names or not set(names) <= PACKAGES: raise Bad('That did not work.')
    if packer() == 'apt':
        if set(names) & ARCH: raise Bad('That did not work.')
        code, text = root('/usr/bin/apt-get', '-y', '-q', '--no-remove', '-o', 'Dpkg::Options::=--force-confold', 'install', '--', *dict.fromkeys(DEB.get(n, n) for n in names))
        if code: raise why(text)
        return
    if packer() != 'pacman': raise Bad('Avela does not know how this system installs programs. Use its own store.')
    # the lists are newer than the system: one package alone from them would be half an update
    if [l for l in run(['pacman', '-Qu']).stdout.splitlines() if '[ignored]' not in l]: raise Bad('Updates are waiting. Install them first, so that everything fits together.', 'updates')
    code, text = root('/usr/bin/pacman', '-S', '--needed', '--noconfirm', '--noprogressbar', '--color', 'never', '--', *names)
    if code: raise why(text)

def folder(part): return f'{HERE}/{PARTS[part][0]}'
def content(p):
    try:
        with open(p, 'rb') as f: return f.read(1000000)
    except OSError: return None
def parts():
    r = {}
    for part, (_, files) in PARTS.items():
        has = [(content(BASE + to + n), content(f'{folder(part)}/{n}')) for n, to in files.items()]
        if part == 'scroll' and content(BASE + '/usr/lib/libinput/plugins/60-avela-scroll.lua'): r[part] = 'package'; continue      # it came with the package and goes with it
        r[part] = 'no' if all(a is None for a, _ in has) else 'yes' if all(a == b for a, b in has) else 'old'
    return r
def receivers():
    """the devices here that only this part can ask, as it finds them itself"""
    try: l = importlib.machinery.SourceFileLoader('avela_charge', folder('charge') + '/avela-charge'); m = importlib.util.module_from_spec(importlib.util.spec_from_loader('avela_charge', l)); l.exec_module(m); return [d[0] for _, d in m.receivers()]
    except (OSError, SyntaxError): return []
# one language more: its line in /etc/locale.gen, if the system knows such a language, then the system's own tool
LANGUAGE = '''set -eu; l=$1; grep -qxF "$l UTF-8" /usr/share/i18n/SUPPORTED; f=/etc/locale.gen
grep -qE "^$(printf %s "$l" | sed 's/[.]/[.]/g') UTF-8[[:space:]]*$" $f || { [ -z "$(tail -c1 $f)" ] || echo >> $f; echo "$l UTF-8" >> $f; }
exec /usr/bin/locale-gen'''
def pack(part):
    """the files of a part as one archive; only yours or root's, that not everyone can write to"""
    out = io.BytesIO()
    with tarfile.open(fileobj=out, mode='w') as t:
        for n in ('setup', *PARTS[part][1]):
            with os.fdopen(os.open(f'{folder(part)}/{n}', os.O_RDONLY | os.O_NOFOLLOW | os.O_CLOEXEC), 'rb') as f:
                s = os.fstat(f.fileno())
                if not stat.S_ISREG(s.st_mode) or s.st_uid not in (0, os.getuid()) or s.st_mode & stat.S_IWOTH: raise Bad('Others can write to the files of Avela, so they are not installed.')
                b = f.read(300000)
            i = tarfile.TarInfo(n); i.size = len(b); i.mode = 0o755 if s.st_mode & 0o100 else 0o644; t.addfile(i, io.BytesIO(b))
    return out.getvalue()
def setup(part, *words):
    if part not in PARTS: sys.exit(__doc__)
    try: data = pack(part)
    except OSError: raise Bad('A file of Avela is missing.')
    code, text = root('/usr/bin/sh', '-c', UNPACK, 'avela', hashlib.sha256(data).hexdigest(), *words, data=data)
    if code: raise Bad('Something is being installed already. Try again when it is done.' if 'being installed' in text else 'That did not work.')
    return {'parts': parts()}

def main(a):
    what, rest = a[0] if a else '', a[1:]
    if a == ['parts']: return {'parts': parts(), 'receivers': receivers()}
    if what == 'add' and len(rest) == 1: return setup(rest[0])
    if what == 'drop' and len(rest) == 1: return setup(rest[0], '--remove')
    if what == 'install' and rest: install(rest)
    elif what == 'start' and len(rest) == 1 and rest[0] in SERVICES:
        if root('/usr/bin/systemctl', 'enable', '--now', '--', SERVICES[rest[0]])[0]: raise Bad('That did not work.')
    elif what == 'language' and len(rest) == 1 and re.fullmatch(r'[a-z]{2,3}_[A-Z]{2}\.UTF-8', rest[0]):
        if root('/usr/bin/sh', '-c', LANGUAGE, 'avela', rest[0])[0]: raise Bad('That did not work.')
    elif a == ['clock']:
        if root('/usr/bin/timedatectl', 'set-ntp', 'true')[0]: raise Bad('That did not work.')
    elif a == ['driver']:
        if root(*(['/usr/bin/chwd', '-a'] if shutil.which('chwd') else ['/usr/bin/ubuntu-drivers', 'install']))[0]: raise Bad('That did not work.')
    elif a == ['hub'] or what == 'app' and len(rest) == 1 and re.fullmatch(r'[A-Za-z_][\w-]*(\.[\w-]+)+', rest[0]):
        code, text = follow(['flatpak', 'install', '--noninteractive', 'flathub', rest[0]] if rest else ['flatpak', 'remote-add', '--if-not-exists', 'flathub', 'https://dl.flathub.org/repo/flathub.flatpakrepo'])
        if code: raise Bad(NO if re.search(r'not allowed|not authorized|dismissed', text, re.I) else 'That did not work.')
    else: sys.exit(__doc__)
    return {}
if __name__ == '__main__':
    try: r = main(sys.argv[1:])
    except Bad as b: r = {'error': str(b), 'page': b.page}
    print(json.dumps(r))
