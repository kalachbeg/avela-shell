#!/usr/bin/env python3
"""The shell's ear on KDE's D-Bus. Quickshell cannot be called over D-Bus itself, so this small program (python-gobject) listens for it.
In, one JSON line each:  {"component", "action", "keys": ["Meta+V"], "title", "group"}     a global shortcut; what the user set in KDE's settings wins over "keys"
Out: {"key": action, "component", "down": true, "screen"}   and   {"osd": method, "args": [...]}   {"call": method, "args": [...]}   {"badge": desktop file, "count": 5}      how much waits in a program; null: it has ended
     {"layouts": [["dk", "Danish"], ...], "at": 0}      the keyboards, when there are several, and the one in use
Actions of the component "plasmashell" are Plasma's own (the start menu on Meta, the clipboard on Meta+V): they are answered here only while Plasma's shell does not run.
"from": a program of KDE that has the key by itself (systemsettings.desktop on Meta+I), with /action when it is not the one that starts it. It is borrowed while the shell runs and given back afterwards; who has chosen other keys keeps them.
The keys are let go when the shell closes the pipe."""
import json, os, signal, sys
from gi.repository import Gio, GLib

KEYS = {k: 0x01000000 + v for k, v in dict(Escape=0, Tab=1, Backtab=2, Backspace=3, Return=4, Enter=5, Insert=6, Delete=7, Pause=8, Print=9, Home=0x10, End=0x11, Left=0x12, Up=0x13, Right=0x14, Down=0x15,
        PageUp=0x16, PageDown=0x17, Menu=0x55).items()} | {f'F{n}': 0x0100002f + n for n in range(1, 36)} | {'Space': 0x20, 'VolumeDown': 0x01000070, 'VolumeMute': 0x01000071, 'VolumeUp': 0x01000072}
MODS = {'Shift': 0x02000000, 'Ctrl': 0x04000000, 'Alt': 0x08000000, 'Meta': 0x10000000}
def code(text):
    """"Meta+Shift+S" as Qt counts it; a key alone may be Meta"""
    if text == 'Meta': return 0x01000022
    *mods, key = text.split('+')
    return sum(MODS[m] for m in mods) + (KEYS[key] if key in KEYS else ord(key.upper()) if len(key) == 1 else int(key, 0))

OSD = '''<node><interface name="org.kde.osdService">
%s
</interface></node>''' % '\n'.join('<method name="%s">%s</method>' % (n, ''.join(f'<arg type="{t}" direction="in"/>' for t in ts)) for n, ts in {
    'brightnessChanged': 'i', 'keyboardBrightnessChanged': 'i', 'volumeChanged': 'i', 'microphoneVolumeChanged': 'i', 'mediaPlayerVolumeChanged': 'iss', 'kbdLayoutChanged': 's', 'virtualDesktopChanged': 's',
    'screenBrightnessChanged': ['i', 's', 's', 'i', '(iiii)'], 'touchpadEnabledChanged': 'b', 'wifiEnabledChanged': 'b', 'bluetoothEnabledChanged': 'b', 'wwanEnabledChanged': 'b', 'virtualKeyboardEnabledChanged': 'b',
    'powerManagementInhibitedChanged': 'b', 'powerProfileChanged': 's', 'showText': 'ss', 'hide': ''}.items())
SHELL = '''<node><interface name="org.kde.PlasmaShell"><method name="activateLauncherMenu"/><method name="toggleDashboard"/>
<method name="setWallpaper"><arg type="s" direction="in"/><arg type="a{sv}" direction="in"/><arg type="u" direction="in"/></method></interface></node>'''

def tell(**d): print(json.dumps(d), flush=True)
bus = Gio.bus_get_sync(Gio.BusType.SESSION); loop = GLib.MainLoop()
def call(path, iface, method, sig=None, *a, to='org.kde.kglobalaccel', done=None):
    v = GLib.Variant(sig, a) if sig else None
    if done: bus.call(to, path, iface, method, v, None, 0, 1500, None, lambda b, r: done(b, r))
    else: return bus.call_sync(to, path, iface, method, v, None, 0, 5000)

wanted, listening, plasma, named = {}, set(), False, {}
ACCEL = '/kglobalaccel', 'org.kde.KGlobalAccel'
def register(d):
    names = [d['component'], d['action'], d.get('group') or d['component'], d.get('title') or d['action']]
    try: keys = [((code(k), 0, 0, 0),) for k in d.get('keys', [])]
    except (KeyError, ValueError): print('unknown key:', d.get('keys'), file=sys.stderr); return
    wanted[d['component'], d['action']] = d
    if d['component'] == 'plasmashell' and not plasma: return      # comes when the name is ours
    try:
        if d['component'] == 'plasmashell':      # it keeps the words Plasma gave it
            if not named: named.update({a[1]: a for a in call(*ACCEL, 'allActionsForComponent', '(as)', ['plasmashell', '', '', '']).unpack()[0]}, _=1)
            old = named.get(d['action']); names = [*names[:2], *old[2:4]] if old else names
        call(*ACCEL, 'doRegister', '(as)', names)
        call(*ACCEL, 'setShortcutKeys', '(asa(ai)u)', names, keys, 8)      # the default
        call(*ACCEL, 'setShortcutKeys', '(asa(ai)u)', names, keys, 2)      # it is here; keys from kglobalshortcutsrc come first
        if d.get('from'): borrow(d, names)
        if d['component'] not in listening:
            path = call(*ACCEL, 'getComponent', '(s)', d['component']).unpack()[0]; listening.add(d['component'])
            for s, down in ('globalShortcutPressed', True), ('globalShortcutReleased', False):
                bus.signal_subscribe('org.kde.kglobalaccel', 'org.kde.kglobalaccel.Component', s, path, None, 0, pressed, down)
    except GLib.Error as e: print('shortcut:', e.message, file=sys.stderr)
LENT = (os.environ.get('XDG_STATE_HOME') or os.path.expanduser('~/.local/state')) + '/avela/keys.json'      # what was borrowed, in case this program is ended harshly
def lent():
    try:
        with open(LENT) as f: return json.load(f)
    except (OSError, ValueError): return {}
def held(names): return [k[0][0] for k in call(*ACCEL, 'shortcutKeys', '(as)', names).unpack()[0]]
def give(names, keys): call(*ACCEL, 'setShortcutKeys', '(asa(ai)u)', names, [((k, 0, 0, 0),) for k in keys], 4)      # 4: these, not those from the file
def holder(name): return [*(name.split('/') + ['_launch'])[:2], '', '']
def borrow(d, names):
    owner = holder(d['from']); key = code(d['keys'][0]); theirs, mine, note = held(owner), held(names), lent()
    if [k for k in mine if k and k != key]: return      # another key was chosen for ours
    if key in theirs:
        note[d['from']] = [d['action'], key, theirs]; os.makedirs(os.path.dirname(LENT), exist_ok=True)
        with open(LENT, 'w') as f: json.dump(note, f)
        give(owner, [k for k in theirs if k != key])
    if key in theirs or d['from'] in note: give(names, [key]); call(*ACCEL, 'setShortcutKeys', '(asa(ai)u)', names, [((key, 0, 0, 0),)], 2)
def give_back():
    for owner, (action, key, theirs) in lent().items():
        names = ['avela', action, 'Avela', action]
        try:
            if held(names) == [key]: give(names, [])
            now = held(holder(owner))
            if now == [k for k in theirs if k != key]: give(holder(owner), theirs)      # nobody changed it meanwhile
        except GLib.Error as e: print('shortcut:', e.message, file=sys.stderr)
    try: os.unlink(LENT)
    except OSError: pass
def pressed(b, sender, path, iface, name, args, down):
    component, action = args.unpack()[:2]
    if (component, action) not in wanted: return
    def out(b, r):
        try: screen = b.call_finish(r).unpack()[0]
        except GLib.Error: screen = ''
        tell(key=action, component=component, down=down, screen=screen)
    if down: call('/KWin', 'org.kde.KWin', 'activeOutputName', to='org.kde.KWin', done=out)
    else: tell(key=action, component=component, down=False, screen='')
def let_go(only=None):
    for c, a in wanted:
        if only is None or c == only:
            try: call(*ACCEL, 'setInactive', '(as)', [c, a, c, a])
            except GLib.Error: pass

# Programs tell docks how much waits in them, each time only what is new about it. Whoever ends takes its number along.
badges, watched = {}, {}
def badge(b, sender, path, iface, name, args):
    if args.get_type_string() != '(sa{sv})': return
    uri, new = args.unpack(); app = uri.removeprefix('application://').removesuffix('.desktop')
    if not 0 < len(app) < 200 or not {'count', 'count-visible'} & set(new): return      # only how far a download is
    if sender not in watched:
        if len(watched) > 200: return
        watched[sender] = b.signal_subscribe('org.freedesktop.DBus', 'org.freedesktop.DBus', 'NameOwnerChanged', '/org/freedesktop/DBus', sender, 0, ended)
    d = badges.setdefault((sender, app), {'count': 0, 'count-visible': True}); d.update((k, new[k]) for k in d if isinstance(new.get(k), int))
    tell(badge=app, count=max(0, d['count']) if d['count-visible'] else 0)
def ended(b, sender, path, iface, name, args):
    who, _, owner = args.unpack()
    if owner or who not in watched: return
    b.signal_unsubscribe(watched.pop(who))
    for k in [k for k in badges if k[0] == who]: del badges[k]; tell(badge=k[1], count=None)
bus.signal_subscribe(None, 'com.canonical.Unity.LauncherEntry', 'Update', None, None, 0, badge)

# The keyboards KWin knows; it has this name only while there are several
BOARDS = '/Layouts', 'org.kde.KeyboardLayouts'
def boards(*_):
    try: names, at = (call(*BOARDS, m, to='org.kde.keyboard').unpack()[0] for m in ('getLayoutsList', 'getLayout'))
    except GLib.Error: return
    tell(layouts=[[own or short, long] for short, own, long in names], at=at)
for s in 'layoutChanged', 'layoutListChanged': bus.signal_subscribe('org.kde.keyboard', BOARDS[1], s, BOARDS[0], None, 0, boards)
Gio.bus_watch_name_on_connection(bus, 'org.kde.keyboard', Gio.BusNameWatcherFlags.NONE, boards, lambda *_: tell(layouts=[], at=0))

def answer(kind):
    def f(c, sender, path, iface, method, args, inv): tell(**{kind: method, 'args': args.unpack()}); inv.return_value(None)
    return f
for path, xml, kind in ('/org/kde/osdService', OSD, 'osd'), ('/PlasmaShell', SHELL, 'call'): bus.register_object(path, Gio.DBusNodeInfo.new_for_xml(xml).interfaces[0], answer(kind), None, None)
def ours(*a):
    global plasma; plasma = True
    for d in list(wanted.values()):
        if d['component'] == 'plasmashell': register(d)
def lost(*a):
    global plasma; plasma = False      # Plasma's shell has it, and its keys
# KDE's services show their signs through this name; it waits in line when Plasma's shell is running
Gio.bus_own_name_on_connection(bus, 'org.kde.plasmashell', Gio.BusNameOwnerFlags.NONE, ours, lost)

rest = b''
def line(fd, cond):
    global rest
    new = os.read(fd, 65536)
    if not new: loop.quit(); return False
    *lines, rest = (rest + new).split(b'\n')
    for s in lines:
        try: register(json.loads(s))
        except (ValueError, KeyError, TypeError) as e: print('not understood:', e, file=sys.stderr)
    return True
signal.signal(signal.SIGTERM, lambda *a: loop.quit())      # at the logout everything is ended at once, the keys still go back
GLib.io_add_watch(0, GLib.PRIORITY_DEFAULT, GLib.IOCondition.IN | GLib.IOCondition.HUP, line)
try: loop.run()
except KeyboardInterrupt: pass
give_back(); let_go()
