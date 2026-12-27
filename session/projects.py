#!/usr/bin/env python3
"""Folders with git in them, for the widgets. Only read, and nothing that a folder brings along is run.
projects.py find              folders with git in your home folder: [path]
projects.py state PATH ...    [{path, name, branch, changed, ahead, behind, last}], or with "error"
projects.py days PATH ...     your commits of the last year in all of them: {"days": {"2026-12-26": 3}}
projects.py github NAME       the public grid of a name on GitHub: the same, with "at", when it was asked; from the cache for four hours"""
import datetime as dt, html.parser, json, os, re, subprocess, sys, tempfile, time, urllib.error, urllib.request
HOME = os.path.expanduser('~'); CACHE = os.environ.get('XDG_CACHE_HOME', HOME + '/.cache') + '/avela'; HOURS = 4
SITE = os.environ.get('AVELA_GITHUB', 'https://github.com')

# ---- git, without the things a strange folder could make it start: hooks, a file watcher, filters, programs for signatures or differences, and the net
ENV = {k: v for k, v in os.environ.items() if not k.startswith('GIT_')} | dict(GIT_OPTIONAL_LOCKS='0', GIT_TERMINAL_PROMPT='0', GIT_NO_LAZY_FETCH='1', GIT_ALLOW_PROTOCOL='', GIT_PAGER='cat', GIT_ATTR_NOSYSTEM='1', LC_ALL='C.UTF-8')
SAFE = [('core.fsmonitor', 'false'), ('core.hooksPath', '/dev/null'), ('core.sshCommand', 'false'), ('core.alternateRefsCommand', 'true'), ('diff.external', ''), ('log.showSignature', 'false'), ('submodule.recurse', 'false'), ('credential.helper', '')]
def git(path, *a, more=(), limit=6):
    c = [*SAFE, *more]; e = dict(ENV, GIT_CONFIG_COUNT=str(len(c)))
    for n, (k, v) in enumerate(c): e[f'GIT_CONFIG_KEY_{n}'] = k; e[f'GIT_CONFIG_VALUE_{n}'] = v
    return subprocess.run(['git', '--no-pager', '-C', path, *a], stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, env=e, timeout=limit, check=True, text=True, errors='replace').stdout
def filters(path):
    """a filter of the folder's own would be run to compare a file: it is turned off by its name"""
    r = []; p = git(path, 'config', '--list', '--show-scope', '--name-only', '-z').split('\0')
    for scope, name in zip(p[::2], p[1::2]):
        m = re.fullmatch(r'filter\.(.*)\.(clean|smudge|process|required)', name, re.S)
        if m and scope in ('local', 'worktree'): r.append((name, 'false' if m[2] == 'required' else ''))
    return r
def folder(p): return os.path.isabs(p) and os.path.exists(p + '/.git')

def find():
    out = []; end = time.monotonic() + 6
    skip = {'node_modules', 'target', 'build', 'dist', 'venv', '__pycache__', 'Steam', 'snap', 'go', 'site-packages'}
    level = [HOME]
    for deep in range(5):
        below = []
        for d in level:
            if time.monotonic() > end or len(out) >= 300: return out
            try: l = [e for e in os.scandir(d) if e.is_dir(follow_symlinks=False)]
            except OSError: continue
            if deep and os.path.exists(d + '/.git'): out.append(d); continue
            below += [e.path for e in l if not e.name.startswith('.') and e.name not in skip]
        level = sorted(below)
    return out
def state(path):
    r = dict(path=path, name=os.path.basename(path.rstrip('/')) or path)
    if not folder(path): return dict(r, error='gone')
    try: out = git(path, 'status', '--porcelain=v2', '--branch', '--ignore-submodules=all', '--untracked-files=normal', more=filters(path))
    except (OSError, subprocess.SubprocessError): return dict(r, error='unread')
    r.update(branch='', changed=0, ahead=0, behind=0, last=0)
    for l in out.split('\n'):
        if l.startswith('# branch.head '): r['branch'] = ''.join(c for c in l[14:] if c.isprintable())[:100]
        elif l.startswith('# branch.oid '): oid = l[13:20]
        elif l.startswith('# branch.ab '): r['ahead'], r['behind'] = (abs(int(n)) for n in l[12:].split()[:2])
        elif l and l[0] in '12u?': r['changed'] += 1
    if r['branch'] == '(detached)': r['branch'] = oid
    try: r['last'] = int(git(path, 'log', '-1', '--format=%ct') or 0)
    except (OSError, ValueError, subprocess.SubprocessError): pass      # no commit yet
    return r
def days(paths):
    seen = set(); r = {}
    for p in paths:
        if not folder(p): continue
        try: who = git(p, 'config', '--get', 'user.email').strip()
        except (OSError, subprocess.SubprocessError): who = ''
        try: out = git(p, 'log', '--all', '--since=54 weeks ago', '--format=%H %ad', '--date=short', *(['--fixed-strings', '--author=<' + who + '>'] if who else []), limit=12)
        except (OSError, subprocess.SubprocessError): continue
        for l in out.split('\n'):
            h, _, d = l.partition(' ')
            if d and h not in seen: seen.add(h); r[d] = r.get(d, 0) + 1
    return {'days': r}

# ---- the page that anyone can see: a table with a day in each cell, and a small text for each that says how many
class Page(html.parser.HTMLParser):
    def __init__(s): super().__init__(); s.cells = {}; s.count = {}; s.of = None
    def handle_starttag(s, tag, a):
        a = dict(a)
        if tag == 'td' and re.fullmatch(r'\d{4}-\d\d-\d\d', a.get('data-date') or ''): s.cells[a.get('id') or a['data-date']] = (a['data-date'], min(4, int(a['data-level'])) if re.fullmatch(r'\d', a.get('data-level') or '') else 0)
        s.of = a.get('for') if tag == 'tool-tip' else None
    def handle_data(s, t):
        m = re.match(r'\s*([\d,]+) contribution', t)
        if s.of and m: s.count[s.of] = int(m[1].replace(',', '')[:7])
def github(name):
    if not re.fullmatch(r'[A-Za-z0-9](?:[A-Za-z0-9-]{0,38})', name): return {'error': 'name'}
    path = f'{CACHE}/commits-{name.lower()}.json'
    try:
        with open(path, encoding='utf-8') as f: old = json.load(f)
        if not isinstance(old['days'], dict) or not isinstance(old['at'], int): old = None
    except (OSError, ValueError, KeyError, TypeError): old = None
    if old and 0 <= time.time() - old['at'] < HOURS * 3600: return old
    try:
        with urllib.request.urlopen(urllib.request.Request(f'{SITE}/users/{name}/contributions', headers={'User-Agent': 'avela', 'Accept-Language': 'en'}), timeout=12) as r: p = Page(); p.feed(r.read(4 << 20).decode('utf-8', 'replace'))
        if not p.cells: raise ValueError
    except urllib.error.HTTPError as e: return {'error': 'nobody'} if e.code == 404 else dict(old or {}, error='net')
    except (OSError, ValueError): return dict(old or {}, error='net')
    new = {'at': int(time.time()), 'days': {d: n for k, (d, v) in sorted(p.cells.items(), key=lambda c: c[1]) if (n := p.count.get(k, v))}}
    os.makedirs(CACHE, exist_ok=True); fd, tmp = tempfile.mkstemp(prefix='.commits-', dir=CACHE)
    with os.fdopen(fd, 'w') as f: json.dump(new, f)
    os.replace(tmp, path); return new
def main():
    what, *a = sys.argv[1:] or ['']
    if what == 'find': r = find()
    elif what == 'state': r = [state(p) for p in a[:8]]
    elif what == 'days': r = days(a[:20])
    elif what == 'github' and a: r = github(a[0])
    else: sys.exit(__doc__)
    print(json.dumps(r, ensure_ascii=False))
if __name__ == '__main__': main()
