#!/usr/bin/env python3
"""What was copied in this session, newest first. Kept in the runtime folder: only you can read it, and it is gone after logging out.
clip.py store        the clipboard changed (called by wl-paste --watch)
clip.py list         JSON: [{id, kind, text, file, more}]
clip.py pick ID      back on the clipboard
clip.py remove ID    forget one
clip.py clear        forget all
"""
import fcntl, hashlib, json, os, re, subprocess, sys, time
D = os.path.join(os.environ.get('XDG_RUNTIME_DIR') or sys.exit('no runtime folder'), 'avela-clip')
MOST, LARGEST, SHOWN = 60, 24 << 20, 1200
SECRET = ('x-kde-passwordManagerHint', 'application/x-nspasteboard-concealed-type')
PICTURES = {'image/png': 'png', 'image/jpeg': 'jpg', 'image/webp': 'webp', 'image/gif': 'gif', 'image/bmp': 'bmp'}
TEXTS = ('text/plain;charset=utf-8', 'UTF8_STRING', 'text/plain', 'STRING')

def names(): return sorted((n for n in os.listdir(D) if re.fullmatch(r'\d{16,}-[0-9a-f]{16}\.(txt|uris|' + '|'.join(PICTURES.values()) + ')', n)), reverse=True)
def paste(*a):
    try: r = subprocess.run(['wl-paste', *a], stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, timeout=8)
    except (OSError, subprocess.TimeoutExpired): return None
    return r.stdout if r.returncode == 0 else None
def give(name):
    kind = {'txt': 'text/plain;charset=utf-8', 'uris': 'text/uri-list'}.get(name.rsplit('.', 1)[1]) or next(k for k, v in PICTURES.items() if v == name.rsplit('.', 1)[1])
    with open(f'{D}/{name}', 'rb') as f: subprocess.run(['wl-copy', '--type', kind], stdin=f, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=8)
def mark(value=None):
    """was the last thing on the clipboard one that we keep?"""
    p = D + '/last'
    if value is None:
        try: return open(p).read()
        except OSError: return ''
    with open(p, 'w') as f: f.write(value)

def store():
    kinds = (paste('--list-types') or b'').decode(errors='replace').split('\n')
    if not any(kinds):      # the program that held it is gone: put its last text or picture back
        last = mark()
        if last in names(): give(last)
        return
    if any(s in kinds for s in SECRET): return mark('-')      # a password: never kept, and nothing comes back after it
    if 'text/uri-list' in kinds: kind, end = 'text/uri-list', 'uris'
    else:
        kind = next((k for k in TEXTS if k in kinds), None); end = 'txt'
        if not kind:
            kind = next((k for k in PICTURES if k in kinds), None); end = PICTURES.get(kind)
    data = paste('--no-newline', '--type', kind) if kind else None
    if not data or len(data) > LARGEST or end == 'txt' and not data.strip(): return mark('-')
    h = hashlib.sha256(data).hexdigest()[:16]
    for n in names():
        if h in n: os.unlink(f'{D}/{n}')      # copied again: moves to the front
    n = f'{time.time_ns() // 1000:016d}-{h}.{end}'
    with open(f'{D}/{n}', 'wb') as f: f.write(data)
    mark(n)
    for old in names()[MOST:]: os.unlink(f'{D}/{old}')

def listed():
    from urllib.parse import unquote
    r = []
    for n in names():
        p = f'{D}/{n}'; end = n.rsplit('.', 1)[1]; e = {'id': n, 'kind': 'text', 'text': '', 'file': '', 'more': 0}
        try:
            if end in ('txt', 'uris'):
                with open(p, 'rb') as f: t = f.read(1 << 18).decode(errors='replace')
                if end == 'uris':
                    files = [unquote(x).removeprefix('file://') for x in t.replace('\r', '').split('\n') if x and x[0] != '#']
                    e.update(kind='files', text='\n'.join(x.rstrip('/').rsplit('/', 1)[-1] for x in files)[:SHOWN], more=len(files))
                else: e['text'] = t.strip()[:SHOWN]; e['more'] = t.strip().count('\n') + 1
            else: e.update(kind='picture', file=p)
        except OSError: continue
        r.append(e)
    return r

def main(a):
    os.makedirs(D, mode=0o700, exist_ok=True); os.umask(0o077)
    with open(D + '/lock', 'w') as lock:
        if a[:1] != ['list']: fcntl.flock(lock, fcntl.LOCK_EX)
        if a == ['store']: store()
        elif a == ['list']: print(json.dumps(listed()))
        elif len(a) == 2 and a[0] in ('pick', 'remove') and a[1] in names():
            if a[0] == 'pick': give(a[1])
            else: os.unlink(f'{D}/{a[1]}')
        elif a == ['clear']:
            for n in names(): os.unlink(f'{D}/{n}')
        else: sys.exit(__doc__)
main(sys.argv[1:])
