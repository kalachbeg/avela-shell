#!/usr/bin/env python3
"""Which shortcuts the desktop listens to: those people know from Windows, or KDE's as they were.
shortcuts.py              {mode: windows | linux}
shortcuts.py windows      notes what is set now and changes it, at once and for good
shortcuts.py linux        puts back what was noted
shortcuts.py forget       takes Avela's own out of KDE's list, when Avela is removed
What is the same in both stays alone: copy and paste, Alt+Tab, Alt+F4, the Windows key, Windows key with L, D, E, I, V and the arrows to the sides.
"""
import json, os, sys
sys.dont_write_bytecode = True
from gi.repository import Gio, GLib
FILE = (os.environ.get('XDG_STATE_HOME') or os.path.expanduser('~/.local/state')) + '/avela/shortcuts.json'
META, SHIFT, CTRL, ALT = 0x10000000, 0x02000000, 0x04000000, 0x08000000
UP, DOWN, TAB, PRINT, PGUP, PGDOWN = (0x01000000 + n for n in (0x13, 0x15, 1, 9, 0x16, 0x17))
key = lambda mods, k: mods | (ord(k) if isinstance(k, str) else k)
SHOT, RUN = 'org.kde.spectacle.desktop', 'org.kde.krunner.desktop'
WINDOWS = {('kwin', 'Window Maximize'): [key(META, UP), key(META, PGUP)], ('kwin', 'Window Quick Tile Top'): [],
           ('kwin', 'Window Minimize'): [key(META, DOWN), key(META, PGDOWN)], ('kwin', 'Window Quick Tile Bottom'): [],
           ('kwin', 'Walk Through Windows'): [key(ALT, TAB)], ('kwin', 'Overview'): [key(META, TAB)], ('avela', 'system panel'): [key(META, 'W')],
           ('kwin', 'Show Desktop'): [key(META, 'D'), key(META, 'M')],
           (RUN, '_launch'): [key(META, 'R'), key(ALT, ' ')], (SHOT, 'RecordRegion'): [key(META | SHIFT, 'R')],
           (SHOT, 'RectangularRegionScreenShot'): [key(META | SHIFT, 'S')], (SHOT, '_launch'): [PRINT],
           (SHOT, 'FullScreenScreenShot'): [key(META, PRINT)], (SHOT, 'ActiveWindowScreenShot'): [key(ALT, PRINT)]}

bus = Gio.bus_get_sync(Gio.BusType.SESSION)
def call(method, sig, *a): return bus.call_sync('org.kde.kglobalaccel', '/kglobalaccel', 'org.kde.KGlobalAccel', method, GLib.Variant(sig, a) if sig else None, None, 0, 5000, None).unpack()
def everything():
    """{(component, action): (its four names, its keys)}"""
    return {(n[0], n[1]): (n, [k[0][0] for k in call('shortcutKeys', '(as)', n)[0] if k[0][0]]) for c in call('allMainComponents', None)[0] for n in call('allActionsForComponent', '(as)', c)[0]}
def give(names, keys): call('setForeignShortcutKeys', '(asa(ai))', names, [((k, 0, 0, 0),) for k in keys])
def change(want, back=False):
    now = everything(); want = {a: k for a, k in want.items() if a in now}
    others = {k for a, (_, ks) in now.items() if a not in want and not back for k in ks}      # a key somebody chose for something else stays there
    for a in want: give(now[a][0], [])      # two may not have the same key, not even for a moment
    for a, ks in want.items(): give(now[a][0], [k for k in ks if k not in others])
    return now
def noted():
    try:
        with open(FILE, encoding='utf-8') as f: return {tuple(a): k for a, k in json.load(f)}
    except (OSError, ValueError, TypeError): return None

def main(a):
    before = noted()
    if a == ['windows'] and before is None:
        now = everything(); os.makedirs(os.path.dirname(FILE), exist_ok=True)
        with open(FILE + '.new', 'w', encoding='utf-8') as f: json.dump([[list(k), now[k][1]] for k in WINDOWS if k in now], f)
        os.replace(FILE + '.new', FILE); change(WINDOWS)
    elif a == ['linux'] and before is not None: change(before, back=True); os.unlink(FILE)
    elif a == ['forget']:
        for n in call('allActionsForComponent', '(as)', ['avela', '', 'Avela', ''])[0]: call('unregister', '(ss)', n[0], n[1])
    elif a and a not in (['windows'], ['linux']): sys.exit(__doc__)
    return {'mode': 'linux' if noted() is None else 'windows'}
if __name__ == '__main__': print(json.dumps(main(sys.argv[1:])))
