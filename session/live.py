#!/usr/bin/env python3
"""A video as wallpaper: can it be played, and its first picture as an ordinary wallpaper. Reads the file, changes nothing about it.
live.py still FILE [KEEP]    {"still": picture} or {"error": "missing" | "unreadable" | "single"}; earlier pictures go, except KEEP
"""
import sys, os, hashlib, json, subprocess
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
    r = run('magick', 'webp:' + f + '[0]', '-quality', '94', 'jpg:' + out)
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
def tidy(d):
    """only our own: a folder with one picture in it"""
    if os.path.islink(d) or not os.path.isdir(d): return
    for x in os.listdir(d):
        if x.endswith('.jpg'): os.unlink(os.path.join(d, x))
    try: os.rmdir(d)
    except OSError: pass

if __name__ == '__main__':
    if len(sys.argv) < 3 or sys.argv[1] != 'still': sys.exit(__doc__)
    print(json.dumps(still(*sys.argv[2:4])))
