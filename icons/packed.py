"""The packs of program icons that are not in use lie in one small file each: brands/<pack>.tar.zst instead of some 20,000 files.
Of such a pack only what others need stays in its folder: the plates and the four pictures the settings show of it.
usage: packed.py <folder with brands> [pack in use] ...      packs all others away; one in use is opened"""
import os, shutil, subprocess, sys
SHOWN = [f'{z}/{n}.svg' for z in (30, 48) for n in ('org.kde.dolphin', 'firefox', 'steam', 'preferences-avela-look')]      # see WelcomeIcons.qml
def swap(new, to):
    old = to + '.old'; shutil.rmtree(old, ignore_errors=True)
    if os.path.exists(to): os.rename(to, old)
    os.rename(new, to); shutil.rmtree(old, ignore_errors=True)
def is_open(b, p): return os.path.isdir(f'{b}/{p}/scalable')
def tar(*a):
    try: return subprocess.run(['tar', '--zstd', *a], capture_output=True, timeout=120).returncode == 0
    except (OSError, subprocess.TimeoutExpired): return False
def unpack(b, p):
    """whether the whole pack is there now"""
    if is_open(b, p): return True
    new = f'{b}/{p}.new'; shutil.rmtree(new, ignore_errors=True); os.makedirs(new)
    if not tar('-C', new, '-xf', f'{b}/{p}.tar.zst') or not os.path.isdir(new + '/scalable'): shutil.rmtree(new, ignore_errors=True); return False
    swap(new, f'{b}/{p}'); return True
def away(b, p):
    """nothing is taken out before the file with all of it is complete"""
    d, f, new = f'{b}/{p}', f'{b}/{p}.tar.zst', f'{b}/{p}.new'
    if not is_open(b, p): return
    if not os.path.isfile(f):
        if not tar('-C', d, '-cf', f + '.new', '.') or not tar('-tf', f + '.new'):
            if os.path.exists(f + '.new'): os.remove(f + '.new')
            return      # without tar or zstd it stays as it is
        os.replace(f + '.new', f)
    shutil.rmtree(new, ignore_errors=True); os.makedirs(new)
    for r in sorted({'plate.png', *(f'{z}/plate.png' for z in os.listdir(d) if z.isdigit()), *SHOWN}):
        if os.path.isfile(f'{d}/{r}'): os.makedirs(os.path.dirname(f'{new}/{r}'), exist_ok=True); shutil.copy(f'{d}/{r}', f'{new}/{r}')
    swap(new, d)
def only(b, *use):
    """these packs open, all others away"""
    ok = all([unpack(b, p) for p in use])
    for p in sorted(os.listdir(b)) if ok else ():
        if os.path.isdir(f'{b}/{p}') and '.' not in p and p not in use: away(b, p)
    return ok
if __name__ == '__main__':
    if len(sys.argv) < 2: sys.exit(__doc__)
    sys.exit(0 if only(os.path.abspath(sys.argv[1]) + '/brands', *sys.argv[2:]) else 1)
