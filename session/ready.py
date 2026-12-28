#!/usr/bin/env python3
"""Looks whether the things most people need are there. It only looks: nothing is installed or changed.
ready.py list       {store, arch, items: [{key, there, text, hint, command, do, id}]}
  there: yes, no, or part (it works, but something better is missing); do is the same as command, for session/admin.py; text and hint are English sentences the settings translate
"""
import glob, json, os, re, shutil, subprocess, sys
sys.dont_write_bytecode = True; sys.path.insert(0, os.path.dirname(os.path.realpath(__file__)))
import admin as A, programs as P
def out(*args):
    try: return subprocess.run(args, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True, errors='replace', timeout=15, env={**os.environ, 'LC_ALL': 'C.UTF-8'}).stdout
    except (OSError, subprocess.TimeoutExpired): return ''
def install(*names):
    if A.packer() == 'apt': return 'sudo apt install ' + ' '.join(dict.fromkeys(A.DEB.get(n, n) for n in names))
    return 'sudo pacman -Syu --needed ' + ' '.join(names)      # the whole system goes along: Arch does not allow only a part of it
def service(n):
    try: return subprocess.run(['systemctl', 'is-active', '--quiet', n], timeout=5).returncode == 0
    except (OSError, subprocess.TimeoutExpired): return True
def driver(top='/sys/class/drm'):
    """the drivers of the graphics cards: {(vendor, driver)}"""
    r = []
    for c in sorted(glob.glob(top + '/card[0-9]*')):
        if re.fullmatch(r'card\d+', os.path.basename(c)):
            v = P.read(c + '/device/vendor').strip(); d = os.path.basename(os.path.realpath(c + '/device/driver')) if os.path.exists(c + '/device/driver') else ''
            if (v, d) not in r and (v or d): r.append((v, d))
    return r
def graphics(cards, arch, icd):
    names = {'0x10de': 'NVIDIA', '0x1002': 'AMD', '0x8086': 'Intel'}; r = {'key': 'graphics', 'there': 'yes', 'text': ', '.join(dict.fromkeys(names.get(v, '') + ' (' + d + ')' if names.get(v) and d else d or names.get(v, '') for v, d in cards)), 'hint': '', 'command': '', 'do': []}
    if not cards: r.update(there='no', hint='No graphics card was found.')
    elif any(v == '0x10de' and d in ('nouveau', '') for v, d in cards):
        r.update(there='part', hint="The free driver is in use. NVIDIA's own one is faster in games. Which one fits depends on the card.")
        if shutil.which('chwd'): r['command'] = 'sudo chwd -a'; r['do'] = ['driver']      # the tool of CachyOS picks the right one
        elif shutil.which('ubuntu-drivers'): r['command'] = 'sudo ubuntu-drivers install'; r['do'] = ['driver']
        elif arch: r['command'] = install('nvidia-open'); r['do'] = ['install', 'nvidia-open']; r['hint'] = "The free driver is in use. NVIDIA's own one is faster in games. This command is for cards from the GTX 16 series on; older ones need another package."
    else:
        need = [p for v, p, f in (('0x1002', 'vulkan-radeon', 'radeon'), ('0x8086', 'vulkan-intel', 'intel'), ('0x10de', 'nvidia-utils', 'nvidia')) if any(c[0] == v for c in cards) and not any(f in x for x in icd)]
        if need: r.update(there='part', hint='Pictures work, but the part for 3D games (Vulkan) is missing.', command=install(*need) if arch else '', do=['install', *need] if arch else [])
    return r
def look():
    apps = P.programs(); arch = A.packer() == 'pacman'; can = bool(A.packer()); ids = {n[:-8].lower() for n, e in apps.items() if e['ok']}; r = [graphics(driver(), arch, [os.path.basename(x) for x in glob.glob('/usr/share/vulkan/icd.d/*') + glob.glob('/etc/vulkan/icd.d/*')])]
    def item(key, there, hint, *names, **more): r.append({'key': key, 'there': 'yes' if there else 'no', 'text': '', 'hint': '' if there else hint, 'command': install(*names) if names and can and not there else '', 'do': ['install', *names] if names and can and not there else [], **more})
    lib = lambda n: any(glob.glob(f'{d}/gstreamer-1.0/{n}') for d in ('/usr/lib', '/usr/lib64', '/usr/lib/x86_64-linux-gnu'))
    item('codecs', shutil.which('ffmpeg') and lib('libgstlibav.so'), 'Some films and songs may not play.', 'ffmpeg', 'gst-libav', 'gst-plugins-good', 'gst-plugins-bad', 'gst-plugins-ugly')
    item('steam', 'steam' in ids or 'com.valvesoftware.steam' in ids, 'Needed only if you play games from Steam.', id='com.valvesoftware.Steam')
    item('printing', any(os.path.exists(d + '/cups.service') for d in ('/usr/lib/systemd/system', '/lib/systemd/system', '/etc/systemd/system')), 'Needed only if you have a printer.', 'cups', 'cups-pdf')
    if r[-1]['command']: r[-1]['command'] += ' && sudo systemctl enable --now cups.service'
    elif can and r[-1]['there'] == 'yes' and not service('cups.service') and not service('cups.socket'): r[-1].update(there='part', hint='The print service is installed but turned off.', command='sudo systemctl enable --now cups.service', do=['start', 'cups'])
    item('emoji', out('fc-list', ':charset=1f600', 'family').strip(), 'Small pictures in messages show as empty boxes.', 'noto-fonts-emoji')
    item('cjk', all(out('fc-list', ':lang=' + l, 'family').strip() for l in ('ja', 'zh-cn', 'ko')), 'Chinese, Japanese and Korean show as empty boxes.', 'noto-fonts-cjk')
    flat = bool(shutil.which('flatpak')); hub = any('dl.flathub.org' in l for l in out('flatpak', 'remotes', '--columns=url').splitlines()) if flat else False
    item('flathub', hub, 'Many programs are found only there.', *([] if flat else ['flatpak']))
    if flat and not hub: r[-1].update(command='flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo', do=['hub'])
    return {'store': any(e['ok'] and 'x-scheme-handler/appstream' in e['types'] for e in apps.values()), 'arch': arch, 'items': r}
if __name__ == '__main__':
    if sys.argv[1:] != ['list']: sys.exit(__doc__)
    print(json.dumps(look()))
