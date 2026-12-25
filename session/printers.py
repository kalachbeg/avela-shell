#!/usr/bin/env python3
"""The printers CUPS knows, and the way to change them. Answers in JSON: {error} is a sentence for the settings app.
printers.py list                        {service: "on" | "off" | "missing", arch, printers, jobs}
printers.py found                       the ones that are plugged in or answer on the network, and not added yet
printers.py add URI NAME MODEL          NAME is for people, MODEL is what the printer calls itself
printers.py default | pause | resume | test | remove PRINTER
printers.py cancel JOB
"""
import json, os, re, shutil, subprocess, sys
# the tools of the administrator are not always in the PATH of a user
os.environ['PATH'] = os.environ.get('PATH', '/usr/bin') + ':/usr/sbin:/sbin'
ENV = {**os.environ, 'LC_ALL': 'C'}
NOBODY = 'You need to be allowed to do this. Nothing was changed.'

class Trouble(Exception): pass
def run(*c, wait=15, feed=None):
    """(it worked, what it said, what went wrong); without a terminal it cannot stop to ask for a password"""
    try: p = subprocess.run(c, capture_output=True, input=feed, stdin=None if feed is not None else subprocess.DEVNULL, env=ENV, timeout=wait, start_new_session=True)
    except subprocess.TimeoutExpired: return False, '', 'timeout'
    except OSError: return False, '', 'missing'
    return p.returncode == 0, p.stdout.decode(errors='replace'), p.stderr.decode(errors='replace')
def said(*c): return run(*c)[1]
def do(*c, wait=30):
    """as you; when CUPS wants an administrator, the window for the password of the session asks"""
    ok, out, err = run(*c, wait=wait)
    if not ok and re.search(r'unauthorized|forbidden|not authorized|password for|permission|not-authorized', err, re.I) and shutil.which('pkexec'):
        ok, out, err = run('pkexec', shutil.which(c[0]) or c[0], *c[1:], wait=180)
        if not ok and re.search(r'not authorized|dismissed|authentication', err, re.I): raise Trouble(NOBODY)
    if not ok: raise Trouble(why(err))
    return out
def why(err):
    if re.search(r'unauthorized|forbidden|not authorized|password for|permission|not-authorized', err, re.I): return NOBODY
    if 'missing' == err: return 'A part of the print service is missing.'
    if re.search(r'scheduler|connect|refused|bad file descriptor', err, re.I): return 'The print service does not answer.'
    if re.search(r'driver|ppd|everywhere|ipp attributes', err, re.I): return 'No driver fits this printer. Its maker may offer one.'
    if err == 'timeout' or re.search(r'timed? ?out|unreachable|resolve|no route', err, re.I): return 'The printer does not answer. Is it on?'
    return 'That did not work.'

def service():
    if not shutil.which('lpstat') or not shutil.which('lpadmin'): return 'missing'
    return 'on' if 'is running' in said('lpstat', '-r') else 'off'
def queues():
    """every printer of this computer, with what it is doing"""
    first = re.search(r'(?m)^system default destination: ([^\s/]+)', said('lpstat', '-d')); r = {}
    takes = dict(re.findall(r'(?m)^(\S+) (not accepting|accepting) requests', said('lpstat', '-a')))
    for block in re.split(r'(?m)^(?=printer )', said('lpstat', '-l', '-p')):
        m = re.match(r'printer (\S+) (.*)', block)
        if not m: continue
        n, now = m.groups(); note = lambda k: (re.search(rf'(?m)^\s+{k}: *(.*)$', block) or ['', ''])[1].strip()
        r[n] = {'id': n, 'name': note('Description') or n.replace('_', ' '), 'place': note('Location'), 'default': bool(first) and first[1] == n,
                'state': 'paused' if now.startswith('disabled') or takes.get(n) == 'not accepting' else 'printing' if 'now printing' in now else 'idle'}
        if r[n]['state'] != 'paused' and re.search(r'(?im)^\s+(?:alerts: .*(offline|media-empty|media-needed|media-jam|door-open|toner-empty|marker-supply-empty)|.*(not responding|unable to connect|offline))', block): r[n]['state'] = 'trouble'
    return list(r.values())
def jobs():
    names = {int(i): t for i, t in re.findall(r'(?m)^\w+\s+\S+\s+(\d+)\s+(.*?)\s+\d+ bytes\s*$', said('lpq', '-a'))}; r = []
    for i, num, user, size in re.findall(r'(?m)^((?:\S+)-(\d+))\s+(\S+)\s+(\d+)\s', said('lpstat', '-W', 'not-completed', '-o')):
        r.append({'id': i, 'printer': i[:-len(num) - 1], 'name': names.get(int(num), ''), 'user': user, 'size': int(size)})
    return r
def show():
    s = service(); on = s == 'on'
    return {'service': s, 'arch': bool(shutil.which('pacman')), 'printers': queues() if on else [], 'jobs': jobs() if on else []}

def known(n):
    if n not in [q['id'] for q in queues()]: raise Trouble('This printer is no longer there.')
    return n
def found():
    text = do('lpinfo', '--timeout', '10', '-l', '-v', wait=40); r = {}
    have = re.findall(r'(?m)^device for \S+: (.*)$', said('lpstat', '-v'))
    for b in re.split(r'(?m)^(?=Device:)', text):
        f = dict(re.findall(r'(?m)^\s*(?:Device: )?([\w-]+) = ?(.*)$', b)); uri = f.get('uri', '')
        if not re.match(r'[a-z][a-z0-9+.-]*:/', uri) or uri in have or f.get('class') not in ('direct', 'network'): continue      # the others are only ways to connect
        model = '' if f.get('make-and-model', 'Unknown') == 'Unknown' else f['make-and-model']; name = f.get('info') if f.get('info') not in (None, '', 'Unknown') else model or uri.split('/')[2]
        old = r.get(name)
        if not old or uri.startswith(('ipp', 'dnssd')) and not old['uri'].startswith(('ipp', 'dnssd')): r[name] = {'uri': uri, 'name': name, 'model': model, 'usb': f['class'] == 'direct'}      # the same one may answer in several ways
    return {'found': sorted(r.values(), key=lambda x: x['name'].lower())}
def add(uri, name, model):
    if not re.fullmatch(r'[a-z][a-z0-9+.-]*:/[^\s\x00-\x1f]+', uri): raise Trouble('That did not work.')
    name = re.sub(r'[\x00-\x1f]', ' ', name).strip()[:100]; base = re.sub(r'[^A-Za-z0-9]+', '_', name).strip('_')[:60] or 'Printer'; have = [q['id'].lower() for q in queues()]; n = base; i = 2
    while n.lower() in have: n = f'{base}_{i}'; i += 1
    if re.match(r'ipps?:|dnssd:.*_ipps?\.', uri): kind = 'everywhere'      # speaks for itself, no driver
    else:
        drivers = re.findall(r'(?m)^(\S+) ', said('lpinfo', '--make-and-model', model, '-m')) if model else []; kind = next((d for d in drivers if d not in ('raw', 'everywhere')), '')
        if not kind: raise Trouble('No driver fits this printer. Its maker may offer one.')
    do('lpadmin', '-p', n, '-E', '-v', uri, '-m', kind, '-D', name, wait=60)
    if not have: run('lpoptions', '-d', n)
def test(n):
    share = os.environ.get('CUPS_DATADIR') or '/usr/share/cups'
    page = next((f for f in (share + '/data/default-testpage.pdf', share + '/data/testprint', '/usr/share/cups-filters/data/default-testpage.pdf') if os.path.isfile(f)), None)
    ok, _, err = run('lp', '-d', n, '-t', 'Avela', page) if page else run('lp', '-d', n, '-t', 'Avela', feed=b'\n\n    Avela\n\n    This printer works.\n')
    if not ok: raise Trouble(why(err))
def change(what, n):
    if what == 'cancel':
        if not re.fullmatch(r'[^\s-]\S*-\d+', n): raise Trouble('That did not work.')
        return do('cancel', n)
    known(n)
    if what == 'default': do('lpoptions', '-d', n)      # for you alone, needs no administrator
    elif what == 'pause': do('cupsdisable', n)
    elif what == 'resume': do('cupsenable', n); do('cupsaccept', n)
    elif what == 'remove': do('lpadmin', '-x', n)
    else: test(n)

if __name__ == '__main__':
    a = sys.argv[1:]; r = {}
    try:
        if a == ['found']: r = found()
        elif a[:1] == ['add'] and len(a) == 4: add(*a[1:])
        elif len(a) == 2 and a[0] in ('default', 'pause', 'resume', 'test', 'remove', 'cancel'): change(*a)
        elif a != ['list']: sys.exit(__doc__)
    except Trouble as e: r = {'error': str(e)}
    if a != ['found']: r = {**show(), **r}
    print(json.dumps(r))
