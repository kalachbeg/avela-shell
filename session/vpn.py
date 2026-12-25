#!/usr/bin/env python3
"""The VPN connections of NetworkManager. Answers in JSON: {error} is a sentence for the settings app.
vpn.py list                 [{id, name, kind, state: "on" | "wait" | "off"}]
vpn.py up ID [asked]        with "asked": a user name and a password, one line each, from standard input
vpn.py down | remove ID
vpn.py import FILE          a .conf of WireGuard or a .ovpn/.conf of OpenVPN
"""
import json, os, re, shutil, subprocess, sys, tempfile
ENV = {**os.environ, 'LC_ALL': 'C'}; UUID = r'[0-9a-fA-F-]{36}'

class Trouble(Exception): pass
def run(*c, wait=20, feed=None):
    try: p = subprocess.run(('nmcli', *c), capture_output=True, input=feed, stdin=None if feed is not None else subprocess.DEVNULL, env=ENV, timeout=wait, start_new_session=True)
    except subprocess.TimeoutExpired: return 3, '', 'timeout'
    except OSError: return 127, '', ''
    return p.returncode, p.stdout.decode(errors='replace'), p.stderr.decode(errors='replace')
def why(code, err):
    """what nmcli said, in plain words; its own text may hold names and paths and is not passed on"""
    err = re.sub(r"'[^']*'", '', err)
    if code == 127: return 'The program nmcli is missing. It belongs to NetworkManager.'
    for rx, text in (
        (r'secrets were required|no secrets|no valid secrets|invalid secrets', 'password'),
        (r'not authorized|insufficient privileges|permission|not allowed', 'You need to be allowed to do this. Nothing was changed.'),
        (r'plugin|vpn service failed to start', 'The part of NetworkManager for this kind of VPN is not installed.'),
        (r'networkmanager is not running|could not (connect|create nmclient)', 'The network service is not running'),
        (r'timeout|timed out|expired', 'The VPN does not answer. Check the network and try again.'),
        (r'base connection|no suitable device|no device|not available', 'There is no network to reach the VPN through.'),
        (r'unknown connection|no such connection|not an active', 'This connection is no longer there.')):
        if re.search(rx, err, re.I): return text
    return 'Could not connect'
def fields(line): return [re.sub(r'\\(.)', r'\1', x) for x in re.findall(r'((?:\\.|[^:\\])*)(?::|$)', line)]
def show():
    code, out, err = run('-t', '-f', 'UUID,TYPE,STATE,NAME', 'connection', 'show')
    if code: raise Trouble(why(code, err))
    r = []
    for l in out.splitlines():
        u, kind, state, name = (fields(l) + [''] * 4)[:4]
        if kind not in ('vpn', 'wireguard'): continue
        if kind == 'vpn': kind = run('-g', 'vpn.service-type', 'connection', 'show', u)[1].strip().replace('\\', '').rsplit('.', 1)[-1]
        r.append({'id': u, 'name': name, 'kind': kind, 'state': 'on' if state == 'activated' else 'wait' if state in ('activating', 'deactivating') else 'off'})
    return sorted(r, key=lambda x: x['name'].lower())

def known(u):
    if not re.fullmatch(UUID, u) or u not in [x['id'] for x in show()]: raise Trouble('This connection is no longer there.')
    return u
def hide(s): return s.replace('\\', '\\\\').replace(' ', '\\040').replace('\t', '\\011')      # nmcli takes blanks off the ends
def up(u, asked):
    known(u); more = (); feed = None
    if asked:      # the password goes to nmcli through a pipe, never as an argument or in a file
        user, secret = (sys.stdin.readline().rstrip('\n') for _ in range(2))
        if user:
            code, _, err = run('connection', 'modify', 'uuid', u, 'vpn.user-name', user)
            if code: raise Trouble(why(code, err))
        more = ('passwd-file', '/dev/stdin'); feed = f'vpn.secrets.{"password" if user else "cert-pass"}:{hide(secret)}\n'.encode()
    # where KDE's network service runs, its own window asks for a password; without it the answer is "ask"
    code, _, err = run('--wait', '120', 'connection', 'up', 'uuid', u, *more, wait=130, feed=feed)
    if code:
        text = why(code, err)
        if text == 'password': return {'ask': u, 'user': run('-g', 'vpn.user-name', 'connection', 'show', u)[1].strip().replace('\\', ''), 'error': 'Wrong name or password' if asked else ''}
        raise Trouble(text)
    return {}
def down(u):
    code, _, err = run('--wait', '20', 'connection', 'down', 'uuid', known(u), wait=30)
    if code and 'not an active' not in err: raise Trouble('That did not work.' if why(code, err) == 'Could not connect' else why(code, err))
    return {}
def remove(u):
    code, _, err = run('connection', 'delete', 'uuid', known(u), wait=130)      # it may ask whether you are allowed to
    if code: raise Trouble('That did not work.' if why(code, err) == 'Could not connect' else why(code, err))
    return {}
def bring(f):
    bad = 'This file holds no VPN settings.'
    try:
        if not os.path.isfile(f) or os.path.getsize(f) > 1 << 20: raise Trouble(bad)
        text = open(f, encoding='utf-8', errors='replace').read()
    except OSError: raise Trouble('This file cannot be read.')
    if re.search(r'(?m)^\s*\[Interface\]\s*$', text) and re.search(r'(?mi)^\s*PrivateKey\s*=', text): kind = 'wireguard'
    elif re.search(r'(?m)^\s*(remote\s+\S|client\s*$|<connection>)', text): kind = 'openvpn'
    else: raise Trouble(bad)
    title = os.path.splitext(os.path.basename(f))[0].strip()[:80] or 'VPN'; before = {x['id'] for x in show()}
    # WireGuard names its device after the file, and such a name is short: the file gets a second name that fits, for a moment. It is a link, nothing is copied.
    short = re.sub(r'[^A-Za-z0-9_-]+', '-', title).strip('-')[:15].strip('-') or 'vpn'
    while os.path.exists('/sys/class/net/' + short): short = short[:12] + '-' + str(int.from_bytes(os.urandom(1), 'big') % 90 + 10)
    d = tempfile.mkdtemp(prefix='avela-vpn-', dir=os.environ.get('XDG_RUNTIME_DIR') or None)
    try:
        link = f'{d}/{short if kind == "wireguard" else "vpn"}.' + ('conf' if kind == 'wireguard' else 'ovpn')
        if kind == 'wireguard': os.symlink(os.path.abspath(f), link)
        else: link = os.path.abspath(f)      # its certificates may lie beside it
        code, out, err = run('connection', 'import', 'type', kind, 'file', link, wait=130)
    finally: shutil.rmtree(d, ignore_errors=True)
    if code:
        t = why(code, err); raise Trouble(bad if t == 'Could not connect' else 'The part of NetworkManager for this kind of VPN is not installed.' if t == 'password' else t)
    m = re.search(rf'\(({UUID})\)', out); new = m[1] if m else next((x['id'] for x in show() if x['id'] not in before), '')
    if new:      # it waits until you turn it on: an import alone must not send everything another way
        run('connection', 'modify', 'uuid', new, 'connection.id', title, 'connection.autoconnect', 'no', wait=130)
        if kind == 'wireguard': run('--wait', '10', 'connection', 'down', 'uuid', new)
    return {'new': new}

if __name__ == '__main__':
    a = sys.argv[1:]; r = {}
    try:
        if a[:1] == ['up'] and a[2:] in ([], ['asked']) and len(a) > 1: r = up(a[1], len(a) == 3)
        elif len(a) == 2 and a[0] in ('down', 'remove'): r = {'down': down, 'remove': remove}[a[0]](a[1])
        elif len(a) == 2 and a[0] == 'import': r = bring(a[1])
        elif a != ['list']: sys.exit(__doc__)
    except Trouble as e: r = {'error': str(e)}
    try: r['list'] = show()
    except Trouble as e: r = {'list': [], 'error': str(e)}
    print(json.dumps(r))
