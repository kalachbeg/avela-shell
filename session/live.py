#!/usr/bin/env python3
"""A video as wallpaper: can it be played, and its first picture as an ordinary wallpaper. Reads the file, changes nothing about it.
live.py still FILE [KEEP]    {"still": picture} or {"error": "missing" | "unreadable" | "single"}; earlier pictures go, except KEEP
live.py light FILE WxH ...   {"light": copy}, or {"light": ""} when the file itself is the best to play; with "later" before it is made. The copy is as large as the largest of these screens
                             needs it, without sound: moving 4K pictures about costs much, and on a smaller screen nobody sees more. Made once, with what the computer has left over
"""
import sys, os, hashlib, json, subprocess, fcntl, math, re, shutil, signal, time
DATA = os.path.join(os.environ.get('XDG_DATA_HOME') or os.path.expanduser('~/.local/share'), 'avela', 'live')

def run(*a):
    try: return subprocess.run(a, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, timeout=40)
    except (OSError, subprocess.TimeoutExpired): return None
def film(f, out):
    """the first picture; a file that names others is not followed out of the computer"""
    safe = ('-protocol_whitelist', 'file')
    p = run('ffprobe', '-v', 'error', *safe, '-select_streams', 'V:0', '-show_entries', 'stream=codec_name,height,color_space:format=duration,format_name', '-of', 'json', f)
    try: d = json.loads(p.stdout); assert d['streams']
    except (AttributeError, ValueError, KeyError, AssertionError): return 'unreadable'
    names = d['format'].get('format_name', '')
    if names.startswith(('image2', 'png_pipe', 'jpeg_pipe')) or names.endswith('_pipe'): return 'single'
    # a video that does not say how its colours are meant is taken as the player takes it: large ones as BT.709. A JPEG is always BT.601
    v = d['streams'][0]; space = v.get('color_space') or 'unknown'
    fix = ('-vf', 'scale=in_color_matrix=%s:out_color_matrix=bt601:out_range=pc' % ('bt709' if v.get('height', 0) > 576 else 'bt601')) if space in ('unknown', 'unspecified', 'reserved') else ()
    r = run('ffmpeg', '-nostdin', '-v', 'error', *safe, '-i', f, '-map', '0:V:0', '-frames:v', '1', *fix, '-q:v', '2', '-update', '1', '-y', out)
    return '' if r and r.returncode == 0 and os.path.isfile(out) and os.path.getsize(out) else 'unreadable'
def webp(f, out):
    with open(f, 'rb') as x: head = x.read(64)
    if head[:4] != b'RIFF' or head[8:12] != b'WEBP': return 'unreadable'
    if head[12:16] != b'VP8X' or not head[20] & 2: return 'single'
    r = run('env', 'LC_ALL=C.UTF-8', 'magick', 'webp:' + f + '[0]', '-quality', '94', 'jpg:' + out)
    return '' if r and r.returncode == 0 and os.path.isfile(out) else 'unreadable'
def still(f, keep=''):
    f = os.path.abspath(f)
    if not os.path.isfile(f): return {'error': 'missing'}
    name, end = os.path.splitext(os.path.basename(f))
    home = os.path.join(DATA, hashlib.sha256(f'{f}:{os.path.getmtime(f)}'.encode('utf-8', 'surrogateescape')).hexdigest()[:12])
    os.makedirs(DATA, mode=0o700, exist_ok=True); os.makedirs(home, mode=0o700, exist_ok=True)
    out = os.path.join(home, name + '.jpg'); new = os.path.join(home, 'new.jpg')
    error = (webp if end.lower() == '.webp' else film)(f, new)
    if error:
        tidy(home); return {'error': error}
    os.replace(new, out)
    for d in os.listdir(DATA):
        d = os.path.join(DATA, d)
        if d != home and d != os.path.dirname(keep): tidy(d)
    return {'still': out}

LIGHT = os.path.join(os.environ.get('XDG_CACHE_HOME') or os.path.expanduser('~/.cache'), 'avela', 'live'); ROOM = int(os.environ.get('AVELA_LIGHT_ROOM') or 600) * 10**6      # all copies together
def light(f, screens):
    f = os.path.abspath(f); none = {'light': ''}
    try: about = os.stat(f)
    except OSError: return none
    key = os.path.join(LIGHT, hashlib.sha256(f'1:{f}:{about.st_mtime_ns}:{about.st_size}:{sorted(screens)}'.encode('utf-8', 'surrogateescape')).hexdigest()[:16]); out, no = key + '.mp4', key + '.no'
    os.makedirs(LIGHT, mode=0o700, exist_ok=True)
    with open(os.path.join(LIGHT, 'lock'), 'w') as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)      # a shell that was started again waits for the one before
        if os.path.isfile(out): os.utime(out); return {'light': out}
        if os.path.exists(no): return none
        how = recipe(f, screens)
        if not how: open(no, 'w').close(); return none
        print(json.dumps({'light': '', 'later': True}), flush=True); time.sleep(float(os.environ.get('AVELA_LIGHT_WAIT') or 20))      # not in the middle of a login
        clear(out)
        if shutil.disk_usage(LIGHT).free < ROOM + 2 * 10**9: return none      # another time
        new = os.path.join(LIGHT, 'new.mp4')
        if make(f, new, how): os.replace(new, out); clear(out); return {'light': out}
        if os.path.exists(new): os.unlink(new)
        open(no, 'w').close(); return none
def recipe(f, screens):
    """what ffmpeg has to do, or None: small enough already, too long, or of a kind where a copy would lose something"""
    p = run('ffprobe', '-v', 'error', '-protocol_whitelist', 'file', '-select_streams', 'V:0', '-show_entries', 'stream=width,height,pix_fmt,avg_frame_rate,sample_aspect_ratio,color_space,color_transfer,color_primaries,color_range:stream_side_data=rotation:format=duration', '-of', 'json', f)
    try:
        d = json.loads(p.stdout); v = d['streams'][0]; w, h = int(v['width']), int(v['height']); long = float(d['format']['duration']); a, b = v['avg_frame_rate'].split('/'); rate = int(a) / int(b)
    except (AttributeError, ValueError, KeyError, IndexError, ZeroDivisionError): return None
    if any(abs(s.get('rotation', 0)) % 180 == 90 for s in v.get('side_data_list', [])): w, h = h, w
    space = v.get('color_space', 'unknown')
    if v.get('sample_aspect_ratio', '1:1') not in ('1:1', '0:1') or v.get('color_transfer') in ('smpte2084', 'arib-std-b67') or v.get('color_primaries') == 'bt2020' or v.get('pix_fmt', '').startswith(('yuva', 'rgba', 'bgra', 'argb', 'gbrap')): return None
    k = max(max(x / w, y / h) for x, y in screens)      # it covers every screen, nothing is cut off here
    if k > .8 and rate < 62: return None
    k = min(1, k); most = min(60e6, ROOM * 8 * .9 / max(long, 1))      # bits a second
    if most < 8e6: return None
    matrix = {'bt709': 'bt709', 'smpte170m': 'bt601', 'bt470bg': 'bt601'}.get(space, 'bt709' if h > 576 else 'bt601')      # one that says nothing: as the player takes it
    even = lambda x: 2 * math.ceil(round(x * k, 3) / 2)
    vf = f"scale={even(w)}:{even(h)}:flags=lanczos+accurate_rnd+full_chroma_inp+full_chroma_int:sws_dither=ed:in_color_matrix={matrix}:out_color_matrix=bt709:in_range={'pc' if v.get('color_range') == 'pc' or 'yuvj' in v.get('pix_fmt', '') else 'tv'}:out_range=tv,format=yuv420p,setsar=1"
    return long, [*(['-r', '60'] if rate >= 62 else ['-fps_mode', 'passthrough']), '-vf', vf, '-c:v', 'libx264', '-preset', 'medium', '-crf', '6', '-maxrate', str(int(most)), '-bufsize', str(int(2 * most)), '-refs', '3', '-g', '120']
def make(f, new, how):
    long, args = how; child = None
    def end(*_):
        if child: child.kill()
        os._exit(1)      # no waiting in here: the wait below holds its lock
    signal.signal(signal.SIGTERM, end)
    try: os.nice(19); os.sched_setscheduler(0, os.SCHED_IDLE, os.sched_param(0))      # only what nobody else wants
    except OSError: pass
    first = ['ionice', '-c3'] if shutil.which('ionice') else []
    try: child = subprocess.Popen([*first, 'ffmpeg', '-nostdin', '-v', 'error', '-protocol_whitelist', 'file', '-threads', '4', '-i', f, '-map', '0:V:0', '-an', '-sn', '-dn', '-map_metadata', '-1', '-map_chapters', '-1', *args, '-threads', '4', '-colorspace', 'bt709', '-color_primaries', 'bt709', '-color_trc', 'bt709', '-color_range', 'tv',
                                       '-fflags', '+bitexact', '-flags:v', '+bitexact', '-movflags', '+faststart', '-y', new], stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    except OSError: return False
    if child.wait(): return False
    p = run('ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', new)
    try: return abs(float(p.stdout) - long) < max(.5, long * .02)
    except (AttributeError, ValueError): return False
def clear(keep):
    """the copies used longest ago go first"""
    l = sorted((x.stat().st_mtime, x.stat().st_size, x.path) for x in os.scandir(LIGHT) if x.name.endswith('.mp4') and x.is_file(follow_symlinks=False) and x.path != keep)
    left = sum(x[1] for x in l) + (os.path.getsize(keep) if os.path.isfile(keep) else 0)
    for _, size, p in l:
        if left <= ROOM: break
        os.unlink(p); left -= size
def tidy(d):
    """only our own: a folder with one picture in it"""
    if os.path.islink(d) or not os.path.isdir(d): return
    for x in os.listdir(d):
        if x.endswith('.jpg'): os.unlink(os.path.join(d, x))
    try: os.rmdir(d)
    except OSError: pass

if __name__ == '__main__':
    a = sys.argv[1:]
    if len(a) in (2, 3) and a[0] == 'still': print(json.dumps(still(*a[1:])))
    elif len(a) > 2 and a[0] == 'light' and all(re.fullmatch(r'[1-9]\d{1,4}x[1-9]\d{1,4}', x) for x in a[2:]): print(json.dumps(light(a[1], [tuple(map(int, x.split('x'))) for x in a[2:]])))
    else: sys.exit(__doc__)
