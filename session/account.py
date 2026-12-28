#!/usr/bin/env python3
"""Your own account: name, picture, password and language. Answers in JSON: {error} is a sentence for the settings app.
account.py info
account.py name NAME            through AccountsService
account.py face FILE | noface   ~/.face for Avela, and AccountsService for login screens
account.py password             the old and the new one, one line each, from standard input
account.py language NAME|""     kept in plasma-localerc, where KDE keeps it too; counts from the next login
account.py back JSON            language and formats as "was" of info told them
"""
import json, os, pty, pwd, re, select, shutil, subprocess, sys, termios, time
sys.dont_write_bytecode = True; sys.path.insert(0, os.path.dirname(os.path.realpath(__file__)))
import programs
HOME = os.path.expanduser('~'); ME = pwd.getpwuid(os.getuid()); LANGUAGE = programs.CONFIG + '/plasma-localerc'; FACES = (HOME + '/.face', HOME + '/.face.icon')
BUS = 'org.freedesktop.Accounts'

class Trouble(Exception): pass
def run(*c, wait=10):
    try: p = subprocess.run(c, capture_output=True, text=True, errors='replace', stdin=subprocess.DEVNULL, env={**os.environ, 'LC_ALL': 'C'}, timeout=wait)
    except (OSError, subprocess.TimeoutExpired): return 1, '', ''
    return p.returncode, p.stdout, p.stderr
def account():
    """your place at AccountsService, or nothing when it is not there"""
    m = re.match(r'o "(/[\w/]+)"', run('busctl', '--system', 'call', BUS, '/org/freedesktop/Accounts', BUS, 'FindUserById', 'x', str(os.getuid()))[1]); return m[1] if m else ''
def tell(what, value):
    """the service asks for a password by itself when it wants one"""
    at = account()
    if not at: raise Trouble('The account service is not there, so this cannot be changed here.')
    code, _, err = run('busctl', '--system', '--timeout=120', 'call', BUS, at, BUS + '.User', what, 's', value, wait=130)
    if code: raise Trouble('You need to be allowed to do this. Nothing was changed.' if re.search('denied|authori', err, re.I) else 'That did not work.')

# offered as well, though they still have to be made ready
MORE = 'tr_TR da_DK en_US en_GB de_DE sv_SE nb_NO nn_NO fi_FI is_IS nl_NL fr_FR es_ES it_IT pt_PT pt_BR pl_PL cs_CZ ru_RU uk_UA el_GR ja_JP ko_KR zh_CN'.split()
NAMES = {'da': 'Dansk', 'tr': 'Türkçe', 'en': 'English', 'de': 'Deutsch', 'sv': 'Svenska', 'nb': 'Norsk bokmål', 'nn': 'Norsk nynorsk', 'fi': 'Suomi', 'is': 'Íslenska', 'nl': 'Nederlands', 'fr': 'Français', 'es': 'Español', 'it': 'Italiano', 'pt': 'Português', 'pl': 'Polski', 'cs': 'Čeština', 'ru': 'Русский', 'uk': 'Українська', 'el': 'Ελληνικά', 'ar': 'العربية', 'ja': '日本語', 'ko': '한국어', 'zh': '中文'}
def languages():
    """[id, its own name] of those the system has made ready"""
    r = {}
    for l in run('locale', '-a')[1].split():
        m = re.fullmatch(r'([a-z]{2,3})_([A-Z]{2})\.utf-?8(@\w+)?', l, re.I)
        if m: r[f'{m[1]}_{m[2]}.UTF-8{m[3] or ""}'] = f'{NAMES.get(m[1], m[1])} ({m[2]}{m[3] or ""})'
    return sorted(([k, v] for k, v in r.items()), key=lambda x: x[1].lower())
def more(ready):
    if not (os.path.exists('/etc/locale.gen') and os.path.exists('/usr/bin/locale-gen')): return []
    return [[l + '.UTF-8', f'{NAMES[l[:2]]} ({l[3:]})', l in ('tr_TR', 'da_DK', 'en_US')] for l in MORE if l + '.UTF-8' not in [x[0] for x in ready]]
KEPT = {'Formats': r'LANG|LC_[A-Z]+', 'Translations': 'LANGUAGE'}      # what counts in plasma-localerc
def was(text):
    g = programs.groups(text); return {n: {k: v for k, v in g.get(n, {}).items() if re.fullmatch(rx, k)} for n, rx in KEPT.items()}
def info():
    code, out, _ = run('getent', 'passwd', str(os.getuid())); full = (out.split(':') + [''] * 5)[4].split(',')[0].strip()
    old = was(programs.read(LANGUAGE)); chosen = old['Formats'].get('LANG', '')
    now = os.environ.get('LC_ALL') or os.environ.get('LC_MESSAGES') or os.environ.get('LANG') or ''
    return {'user': ME.pw_name, 'name': full or ME.pw_name, 'service': bool(account()), 'face': any(os.path.isfile(f) for f in FACES), 'wallet': os.path.exists(HOME + '/.local/share/kwalletd/kdewallet.kwl'), 'languages': (l := languages()), 'more': more(l), 'language': chosen, 'was': old, 'now': re.sub(r'(?i)\.utf-?8', '.UTF-8', now)}

def name(n):
    n = ' '.join(n.split())
    if not n: raise Trouble('Write a name first.')
    if len(n) > 100 or re.search(r'[:,=\\"\x00-\x1f\x7f]', n): raise Trouble('This name holds a sign that is not allowed.')
    tell('SetRealName', n)
def put(path, data):
    tmp = path + '.new'; os.makedirs(os.path.dirname(path), exist_ok=True)      # a link is replaced: the picture it leads to stays as it is
    try:
        with open(tmp, 'wb') as f: f.write(data)
        os.chmod(tmp, 0o644); os.replace(tmp, path)
    finally:
        if os.path.exists(tmp): os.remove(tmp)
def face(f):
    try: data = open(f, 'rb').read(1 << 20)
    except OSError: data = b''
    if not data.startswith((b'\x89PNG', b'\xff\xd8')): raise Trouble('This picture cannot be read.')
    put(FACES[0], data)
    try: tell('SetIconFile', f)      # login screens of others; Avela has its own copy already
    except Trouble: pass
def noface():
    for f in FACES:
        if os.path.lexists(f): os.remove(f)
    try: tell('SetIconFile', '')
    except Trouble: pass

def password(old, new):
    """Lets passwd do it, which asks on a terminal: a made-up one. Nothing it says is passed on, only what it means."""
    if not old or not new: raise Trouble('Write the old password and the new one.')
    if old == new: raise Trouble('The new password is the same as the old one.')
    pid, fd = pty.fork()
    if pid == 0:
        try: os.execve(shutil.which('passwd') or '/usr/bin/passwd', ['passwd'], {'PATH': os.environ.get('PATH', '/usr/bin'), 'LC_ALL': 'C'})
        finally: os._exit(127)
    text = ''; asked = 0; new_asked = 0; end = time.monotonic() + 40; code = None
    def quiet():      # an answer is written only once the terminal no longer shows it
        for _ in range(100):
            if not termios.tcgetattr(fd)[3] & termios.ECHO: return True
            time.sleep(.02)
        return False
    try:
        while time.monotonic() < end:
            if not select.select([fd], [], [], .5)[0]: continue
            try: d = os.read(fd, 4096)
            except OSError: break
            if not d: break
            text += d.decode(errors='replace'); line = re.split(r'[\r\n]', text)[-1].strip().lower()
            if not line.endswith(':'): continue
            if re.search('retype|again|repeat|confirm', line): answer = new
            elif 'new' in line: new_asked += 1; answer = new
            else: asked += 1; answer = old
            if asked > 1 or new_asked > 1 or not quiet(): break      # it was not taken; do not try again
            os.write(fd, answer.encode() + b'\n'); text += '\n'
        else: raise Trouble('That took too long. The password is probably unchanged.')
    finally:
        os.close(fd)      # hangs up, a waiting passwd ends by itself
        for _ in range(50):
            p, st = os.waitpid(pid, os.WNOHANG)
            if p: code = os.waitstatus_to_exitcode(st); break
            time.sleep(.1)
    if code == 0: return
    if not new_asked: raise Trouble('The old password is not right.' if asked else 'The password cannot be changed here.')
    raise Trouble('The new password is too short.' if re.search('short|longer', text, re.I) else 'The new password is too easy to guess.' if re.search('bad password|simpl|dictionary|similar|palindrome|different', text, re.I)
        else 'This password was used before.' if 'already used' in text else 'The new password was not accepted.')
def language(l):
    if l and l not in [x[0] for x in languages()]: raise Trouble('That did not work.')
    short = re.split('[.@]', l)[0]; short = short if short[:2] in ('en', 'pt', 'zh') else short.split('_')[0]      # KDE writes da, but en_US
    def text(t):
        for k in programs.groups(t).get('Formats', {}):
            if k.startswith('LC_'): t = programs.put(t, 'Formats', k, lambda _: None)      # the formats go along
        return programs.put(programs.put(t, 'Formats', 'LANG', lambda _: l or None), 'Translations', 'LANGUAGE', lambda _: short or None)
    programs.keep(LANGUAGE, text)
def back(j):
    try: want = {n: {k: v for k, v in json.loads(j)[n].items() if re.fullmatch(rx, k) and re.fullmatch(r'[\w.@:-]*', v, re.A)} for n, rx in KEPT.items()}
    except (ValueError, KeyError, TypeError, AttributeError): raise Trouble('That did not work.')
    def text(t):
        for n, old in was(t).items():
            for k in {**old, **want[n]}: t = programs.put(t, n, k, lambda _: want[n].get(k))
        return t
    programs.keep(LANGUAGE, text)

if __name__ == '__main__':
    a = sys.argv[1:]; r = {}
    try:
        if a == ['password']: password(*(sys.stdin.readline().rstrip('\n') for _ in range(2)))
        elif a == ['noface']: noface()
        elif len(a) == 2 and a[0] in ('name', 'face', 'language', 'back'): {'name': name, 'face': face, 'language': language, 'back': back}[a[0]](a[1])
        elif a != ['info']: sys.exit(__doc__)
    except Trouble as e: r = {'error': str(e)}
    print(json.dumps({**info(), **r}))
