#!/usr/bin/env python3
"""What game mode changes, for exactly as long as it is on. Needs no rights and ends no program.
game.py hold [effects] [power] [awake]   until the input ends: KWin's blur rests, the power profile is "performance", the screen stays on
game.py mend                             gives back what a crash left behind
game.py sign PID APPID                   "yes" when the window belongs to a game
"""
import sys, os, fcntl, json, re, signal
RUN = os.environ.get('XDG_RUNTIME_DIR') or f'/run/user/{os.getuid()}'
KEPT = RUN + '/avela-game.json'
# those that work on every picture; the others cost something only while a window moves
HEAVY = ['blur', 'better_blur_dx', 'better_blur', 'forceblur', 'contrast', 'wobblywindows', 'translucency']
KWIN = ('org.kde.KWin', '/Effects', 'org.kde.kwin.Effects')
PROPS = 'org.freedesktop.DBus.Properties'

def tell(*a): print(*a, file=sys.stderr, flush=True)
def bus(system=False):
    from gi.repository import Gio
    return Gio.bus_get_sync(Gio.BusType.SYSTEM if system else Gio.BusType.SESSION)
def call(b, at, method, sig='', *args, start=False):
    from gi.repository import Gio, GLib
    return b.call_sync(*at, method, GLib.Variant(f'({sig})', args), None, Gio.DBusCallFlags.NONE if start else Gio.DBusCallFlags.NO_AUTO_START, 3000).unpack()

def gamemode(pid):
    """Did this process ask Feral's gamemode for speed? It answers 0 nobody, 1 another one, 2 this one."""
    try: return call(bus(), ('com.feralinteractive.GameMode', '/com/feralinteractive/GameMode', 'com.feralinteractive.GameMode'), 'QueryStatus', 'i', pid)[0] == 2
    except Exception: return False
def marked(pid):
    """Started by Steam, Lutris or Heroic: they leave a word in the surroundings of the process."""
    marks = (b'SteamGameId=', b'SteamAppId=', b'LUTRIS_GAME_UUID=', b'HEROIC_APP_NAME=')
    try:
        with open(f'/proc/{pid}/environ', 'rb') as f: return any(v.startswith(marks) and v.split(b'=', 1)[1] not in (b'', b'0') for v in f.read().split(b'\0'))
    except OSError: return False
def called(pid):
    try:
        with open(f'/proc/{pid}/comm', encoding='utf-8', errors='replace') as f: return re.sub(r'\.exe$', '', f.read().strip().lower())
    except OSError: return ''
def sign(pid, app):
    if pid > 0: return marked(pid) or gamemode(pid)
    want = re.sub(r'\.exe$', '', app.lower())      # Wine names the window after the program; the kernel keeps 15 letters of a name
    if len(want) < 3: return False
    return any((c := called(p)) and (c == want or len(c) >= 11 and want.startswith(c)) and (marked(p) or gamemode(int(p))) for p in os.listdir('/proc') if p.isdigit())

def loaded(b): return list(call(b, (*KWIN[:2], PROPS), 'Get', 'ss', KWIN[2], 'loadedEffects')[0])
def switched_off(name):
    """Turned off in KDE's settings?"""
    path, group = os.environ.get('XDG_CONFIG_HOME', os.path.expanduser('~/.config')) + '/kwinrc', ''
    try:
        with open(path, encoding='utf-8') as f:
            for l in map(str.strip, f):
                if l.startswith('['): group = l
                elif group == '[Plugins]' and l.replace(' ', '').lower() == f'{name}enabled=false'.lower(): return True
    except (OSError, ValueError): pass
    return False
def left():
    """What an earlier one has not given back: the effects, and which of them were already off in the settings."""
    try:
        with open(KEPT, encoding='utf-8') as f: d = json.load(f)
        return [n for n in d['effects'] if n in HEAVY], [n for n in d['off'] if n in HEAVY]
    except (OSError, ValueError, KeyError, TypeError): return [], []
def give_back(names, off):
    try:
        b = bus(); now = loaded(b)
        for n in names:
            if n not in now and (n in off or not switched_off(n)): call(b, KWIN, 'loadEffect', 's', n)      # what was turned off meanwhile stays off
    except Exception as e: return tell('effects:', e)
    try: os.unlink(KEPT)
    except OSError: pass

def rest_effects(undo):
    names, off = left(); b = bus(); mine = [n for n in loaded(b) if n in HEAVY]
    names += [n for n in mine if n not in names]; off += [n for n in mine if n not in off and switched_off(n)]
    if not names: return
    # written down first: a crash in between loses nothing
    with open(KEPT + '.new', 'w', encoding='utf-8') as f: json.dump({'effects': names, 'off': off}, f)
    os.replace(KEPT + '.new', KEPT); undo.append(lambda: give_back(names, off))
    for n in mine: call(b, KWIN, 'unloadEffect', 's', n)
# these two belong to this process: the system takes them back by itself when it ends
def keep_awake(undo):
    b, at = bus(), ('org.freedesktop.ScreenSaver', '/ScreenSaver', 'org.freedesktop.ScreenSaver')
    c = call(b, at, 'Inhibit', 'ss', 'Avela', 'Game mode')[0]; undo.append(lambda: call(b, at, 'UnInhibit', 'u', c))
def full_power(undo):
    n = 'net.hadess.PowerProfiles'; at = (n, '/net/hadess/PowerProfiles', n); b = bus(True)
    if 'performance' not in [p['Profile'] for p in call(b, (*at[:2], PROPS), 'Get', 'ss', n, 'Profiles', start=True)[0]]: return
    c = call(b, at, 'HoldProfile', 'sss', 'performance', 'Game mode', 'avela')[0]; undo.append(lambda: call(b, at, 'ReleaseProfile', 'u', c))

def hold(wishes):
    signal.signal(signal.SIGTERM, lambda *_: sys.exit(0)); signal.signal(signal.SIGHUP, lambda *_: sys.exit(0)); signal.signal(signal.SIGINT, signal.SIG_IGN)
    undo = []
    if 'effects' not in wishes: give_back(*left())
    try:
        for name, do in (('effects', rest_effects), ('awake', keep_awake), ('power', full_power)):
            if name in wishes:
                try: do(undo)
                except Exception as e: tell(name + ':', e)
        while os.read(0, 4096): pass
    finally:
        signal.signal(signal.SIGTERM, signal.SIG_IGN); signal.signal(signal.SIGHUP, signal.SIG_IGN)
        for u in reversed(undo):
            try: u()
            except Exception as e: tell('back:', e)

if __name__ == '__main__':
    what = sys.argv[1] if len(sys.argv) > 1 else ''
    if what == 'sign' and len(sys.argv) == 4: print('yes' if sign(int(sys.argv[2]) if sys.argv[2].isdigit() else 0, sys.argv[3]) else 'no')
    elif what in ('hold', 'mend'):
        # one at a time: the next one waits until the one before has given everything back
        lock = open(RUN + '/avela-game.lock', 'w'); fcntl.flock(lock, fcntl.LOCK_EX)
        if what == 'hold': hold(sys.argv[2:])
        elif left()[0]: give_back(*left())
    else: sys.exit(__doc__)
