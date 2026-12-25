#!/usr/bin/env python3
"""How windows move while Avela's shell runs: open and close by our own effect (session/kwin), minimise by KWin's magic lamp.
motion.py on     writes down what kwinrc says now, then changes it
motion.py off    puts everything back as it was; what you changed yourself meanwhile stays
"""
import sys, os, json, fcntl, subprocess, time
HOME = os.path.expanduser('~')
STATE = HOME + '/.local/state/avela'
KEPT = STATE + '/kwin-before.json'
OURS = os.path.join(os.path.dirname(os.path.realpath(__file__)), 'kwin')
LINK = (os.environ.get('XDG_DATA_HOME') or HOME + '/.local/share') + '/kwin/effects/avela_motion'
RC = (os.environ.get('XDG_CONFIG_HOME') or HOME + '/.config') + '/kwinrc'
# effect: is it on when kwinrc says nothing, and do we want it
EFFECTS = {'scale': (True, False), 'fade': (False, False), 'glide': (False, False), 'squash': (True, False), 'magiclamp': (False, True), 'avela_motion': (False, True)}

def now():
    d, group = {}, ''
    try:
        with open(RC, encoding='utf-8', errors='surrogateescape') as f:
            for l in map(str.strip, f):
                if l.startswith('['): group = l[1:-1]
                elif '=' in l: k, v = l.split('=', 1); d[group, k.strip()] = v.strip()
    except OSError: pass
    return d
def write(group, key, value):
    subprocess.run(['kwriteconfig6', '--file', 'kwinrc', '--group', group, '--key', key, *(['--delete'] if value is None else ['--', value])], check=True, timeout=6, stdin=subprocess.DEVNULL)
def kwin(method, name):
    try: return 'true' in subprocess.run(['busctl', '--user', '--auto-start=no', '--timeout=3', 'call', 'org.kde.KWin', '/Effects', 'org.kde.kwin.Effects', method, 's', name], timeout=4, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True).stdout
    except (OSError, subprocess.TimeoutExpired): return False      # no KWin: it reads the file at its next start
def enabled(d, name):
    v = d.get(('Plugins', name + 'Enabled'))
    return EFFECTS[name][0] if v is None else v.lower() in ('true', '1', 'yes', 'on')
def follow():
    """The running KWin does what the file says. First those that go, two effects must not move the same window. False: ours is not known to KWin yet."""
    d = now(); late = enabled(d, 'avela_motion') and not kwin('isEffectLoaded', 'avela_motion') and not kwin('loadEffect', 'avela_motion')
    for go in (False, True):
        for name in EFFECTS:
            if enabled(d, name) == go and not (late and name in ('scale', 'avela_motion')) and kwin('isEffectLoaded', name) != go: kwin('loadEffect' if go else 'unloadEffect', name)
    if enabled(d, 'magiclamp'): kwin('reconfigureEffect', 'magiclamp')
    return not late

def back():
    try:
        with open(KEPT, encoding='utf-8') as f: kept = json.load(f)
    except (OSError, ValueError): return False
    d = now()
    for group, key, old, new in kept:
        if d.get((group, key)) == new: write(group, key, old)
    if os.path.islink(LINK): os.unlink(LINK)
    for p in LINK.rsplit('/', 1)[0], LINK.rsplit('/', 2)[0]:
        try: os.rmdir(p)
        except OSError: break
    os.unlink(KEPT); return True

def placed():
    try:
        with open(KEPT, encoding='utf-8') as f: kept = json.load(f)
        d = now(); return os.readlink(LINK) == OURS and all(d.get((g, k)) == v for g, k, _, v in kept)
    except (OSError, ValueError): return False
def on():
    if placed(): return
    back()      # a crash left something: start from what was there before
    d, todo = now(), []
    for name, (_, want) in EFFECTS.items():
        if enabled(d, name) != want: todo.append(('Plugins', name + 'Enabled', 'true' if want else 'false'))
    if ('Effect-magiclamp', 'AnimationDuration') not in d: todo.append(('Effect-magiclamp', 'AnimationDuration', '420'))
    # written down first: a crash in between loses nothing
    with open(KEPT + '.new', 'w', encoding='utf-8') as f: json.dump([[g, k, d.get((g, k)), v] for g, k, v in todo], f)
    os.replace(KEPT + '.new', KEPT)
    os.makedirs(os.path.dirname(LINK), exist_ok=True)
    if os.path.islink(LINK): os.unlink(LINK)
    os.symlink(OURS, LINK)
    for t in todo: write(*t)

if __name__ == '__main__':
    what = sys.argv[1] if len(sys.argv) == 2 else ''
    if what not in ('on', 'off'): sys.exit(__doc__)
    os.makedirs(STATE, exist_ok=True)
    with open(STATE + '/motion.lock', 'w') as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        if what == 'on': on(); done = follow()
        else: done = not back() or follow()
        # KWin keeps its list of effects for its first 20 seconds. Until ours is on it, its own one stays
        for _ in range(10):
            if done or what == 'off' or not kwin('isEffectLoaded', 'magiclamp'): break
            fcntl.flock(lock, fcntl.LOCK_UN); time.sleep(2.5); fcntl.flock(lock, fcntl.LOCK_EX)
            done = not os.path.exists(KEPT) or follow()
