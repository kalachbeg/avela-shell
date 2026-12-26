#!/usr/bin/env python3
"""When the screen locks and goes off and the computer sleeps. KDE does it, these are its own settings, the same as in Plasma.
power.py state [PROFILE]          JSON, what counts now, also where nothing was ever chosen; PROFILE is AC, Battery or LowBattery
power.py set PROFILE KEY SECONDS  KEY is lock, dark, darklocked or sleep; 0 means never
"""
import json, os, re, subprocess, sys

def out(*c):
    try: r = subprocess.run(c, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True, timeout=6)
    except (OSError, subprocess.TimeoutExpired): return ''
    return r.stdout.strip() if r.returncode == 0 else ''
def args(file, groups, key): return ['--file', file, *(x for g in groups for x in ('--group', g)), '--key', key]
def get(file, groups, key, default): return out('kreadconfig6', *args(file, groups, key), '--default', str(default)) or str(default)
def put(file, groups, key, value): subprocess.run(['kwriteconfig6', *args(file, groups, key), *(['--type', 'bool'] if value in ('true', 'false') else []), str(value)], check=True, timeout=6)
def yes(v): return v.lower() in ('true', '1', 'yes', 'on')
def number(v, default):
    try: return float(v)
    except ValueError: return default
def call(*c): return out('busctl', '--timeout=3', *c)

# KDE's defaults when nothing was chosen, from its source (powerdevilsettingsdefaults.cpp, kscreenlockersettings.kcfg)
DARK, SLEEP = {'AC': 600, 'Battery': 300, 'LowBattery': 120}, {'AC': 900, 'Battery': 600, 'LowBattery': 300}
LOCK, SCREEN = ('kscreenlockerrc', ['Daemon']), 'Display'
def can_sleep(): return re.search(r'"(yes|challenge)"', call('--system', 'call', 'org.freedesktop.login1', '/org/freedesktop/login1', 'org.freedesktop.login1.Manager', 'CanSuspend')) is not None
def virtual(): return out('systemd-detect-virt', '--vm') not in ('', 'none')
def now(): m = re.search(r'"(\w+)"', call('--user', 'call', 'org.kde.Solid.PowerManagement', '/org/kde/Solid/PowerManagement', 'org.kde.Solid.PowerManagement', 'currentProfile')); return m[1] if m and m[1] in DARK else 'AC'

def action(p, can): return int(number(get('powerdevilrc', [p, 'SuspendAndShutdown'], 'AutoSuspendAction', 1 if can and not virtual() else 0), 0))
def state(p):
    can = can_sleep(); act = action(p, can); d = lambda g, k, v: number(get('powerdevilrc', [p, g], k, v), v)
    after = lambda s: max(0, round(s))
    return {'profile': p, 'now': now(), 'canSleep': can, 'action': act,
        'lock': after(number(get(*LOCK, 'Timeout', 5), 5) * 60) if yes(get(*LOCK, 'Autolock', 'true')) else 0,
        'dark': after(d(SCREEN, 'TurnOffDisplayIdleTimeoutSec', DARK[p])) if yes(get('powerdevilrc', [p, SCREEN], 'TurnOffDisplayWhenIdle', 'true')) else 0,
        'darklocked': int(d(SCREEN, 'TurnOffDisplayIdleTimeoutWhenLockedSec', 60)),
        'sleep': after(d('SuspendAndShutdown', 'AutoSuspendIdleTimeoutSec', SLEEP[p])) if act else 0}
def change(p, key, s):
    if key == 'lock':
        if s: put(*LOCK, 'Timeout', s // 60 if s % 60 == 0 else s / 60)
        put(*LOCK, 'Autolock', 'true' if s else 'false')
        call('--user', 'call', 'org.kde.screensaver', '/ScreenSaver', 'org.kde.screensaver', 'configure'); return
    if key == 'dark':
        if s: put('powerdevilrc', [p, SCREEN], 'TurnOffDisplayIdleTimeoutSec', s)
        put('powerdevilrc', [p, SCREEN], 'TurnOffDisplayWhenIdle', 'true' if s else 'false')
    elif key == 'darklocked': put('powerdevilrc', [p, SCREEN], 'TurnOffDisplayIdleTimeoutWhenLockedSec', s)
    else:
        if s: put('powerdevilrc', [p, 'SuspendAndShutdown'], 'AutoSuspendIdleTimeoutSec', s)
        if not s or not action(p, can_sleep()): put('powerdevilrc', [p, 'SuspendAndShutdown'], 'AutoSuspendAction', 1 if s else 0)      # hibernating instead stays as it was chosen
    call('--user', 'call', 'org.kde.Solid.PowerManagement', '/org/kde/Solid/PowerManagement', 'org.kde.Solid.PowerManagement', 'refreshStatus')

a = sys.argv[1:]
if a[:1] == ['state'] and len(a) < 3 and (len(a) == 1 or a[1] in DARK): print(json.dumps(state(a[1] if len(a) == 2 else now())))
elif len(a) == 4 and a[0] == 'set' and a[1] in DARK and a[2] in ('lock', 'dark', 'darklocked', 'sleep') and re.fullmatch(r'[0-9]{1,6}', a[3]) and (int(a[3]) >= 20 or a[3] == '0'): change(a[1], a[2], int(a[3]))
else: sys.exit(__doc__)
