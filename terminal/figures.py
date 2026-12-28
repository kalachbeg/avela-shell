"""The little figures of the terminal: reads them from text files, gives them colours and turns them into characters.

A figure is a text file, ours in terminal/pets and, for the signs of systems, terminal/signs, your own in ~/.config/avela/pets. It starts with a few lines about it, then come its pictures:
    name Cat | Kat | Kedi        its name, or one for each language: English | Danish | Turkish
    natural a #e6a05c q #cc6677  its own colours, for when it does not follow yours
    move still 900 blink 120     what it does and for how many thousandths of a second, over and over
    [still]  [blink]  [wave]  [sleep]  [1]  [2]      a picture, drawn with letters and signs; only the first is needed
    [still ink]                  the same picture with a letter for the colour of each sign, a space is the main colour
    [blink from 3]               only what is different from [still], from line 3 on
    [points still]               drawn with points instead: each letter is a colour and a dot is nothing, two lines make one line of text
    [large points still]         the large size; without one the small picture is used for both
Colours: a main, h lighter, d darker, f pale, c cream, s its shadow, w white, k black, p pink, q red, o orange, y yellow, b brown, e light brown, u dark brown, l leaf, n its shadow, z quiet
         A to X: signs with soft edges, six shades from light to deep, each a quarter, a half, three quarters and full
Nothing in such a file is run, and signs that could steer a terminal are left out.
"""
import os, re, unicodedata
HOME = os.path.expanduser('~'); HERE = os.path.dirname(os.path.realpath(__file__)); OURS = HERE + '/pets'; SIGNS_AT = HERE + '/signs'; THEIRS = HOME + '/.config/avela/pets'
STATE = HOME + '/.local/state/avela/terminal'; SCHEME = HOME + '/.local/share/konsole/AvelaMat.colorscheme'
FIRST = 'cat rabbit dog fox owl penguin frog hedgehog axolotl duck ghost dragon avocado'.split()
SOFT = 'ABCDEFGHIJKLMNOPQRSTUVWX'; INKS = 'ahdfcswkpqoybeulnz' + SOFT; POSES = ('still', 'blink', 'nod', 'wave', 'sleep', 'sleep2'); LANGS = ('en', 'da', 'tr')
HEAD = re.compile(r'\[((?:small|large|points|letters)(?: (?:small|large|points|letters))* )?(%s|\d{1,2})( ink)?(?: from (\d{1,2}))?\]' % '|'.join(POSES))
WIDE, HIGH, LONG = 60, 40, 64 << 10      # signs across, lines down, bytes in a file

def read(path, most=LONG):
    try:
        with open(path, encoding='utf-8', errors='replace') as f: return f.read(most)
    except OSError: return ''
def language():
    v = next((os.environ[k] for k in ('LANGUAGE', 'LC_ALL', 'LC_MESSAGES', 'LANG') if os.environ.get(k)), 'en'); return v[:2] if v[:2] in LANGS else 'en'
def plain(t):
    """only signs that take exactly one place: nothing that steers a terminal, joins its neighbour or is two wide"""
    t = t.expandtabs(4); return t if t.isascii() and t.isprintable() else ''.join(c if c == ' ' or unicodedata.category(c)[0] not in 'CMZ' and unicodedata.east_asian_width(c) not in 'WF' else '' if unicodedata.category(c)[0] in 'CM' else ' ' for c in t)

# ---- the files
def signs():
    """name -> its file: the signs of the systems, that of this computer first, then Avela's own"""
    here = re.findall(r'(?m)^ID(?:_LIKE)?="?([^"\n]*)', read('/etc/os-release')); here = ' '.join(here).split()
    try: all = sorted(f[:-4] for f in os.listdir(SIGNS_AT) if f.endswith('.txt'))
    except OSError: return {}
    ids = {n: (re.search(r'(?m)^for (.*)', read(f'{SIGNS_AT}/{n}.txt')) or ['', ''])[1].split() for n in all}
    chosen = (re.search(r'"mark": "(\w+)"', read(HOME + '/.config/avela-color.json')) or ['', ''])[1]      # on the start button
    mine = chosen if chosen in all else next((n for i in here for n in all if i in ids[n]), ''); return {n: f'{SIGNS_AT}/{n}.txt' for n in sorted(all, key=lambda n: (n != mine, n != 'avela', n))}
def files():
    """name -> its file; one of your own with the name of ours comes first"""
    r = {n: f'{OURS}/{n}.txt' for n in FIRST if os.path.isfile(f'{OURS}/{n}.txt')}
    try: own = sorted(f for f in os.listdir(THEIRS) if re.fullmatch(r'[\w-]{1,40}\.txt', f))
    except OSError: own = []
    r.update(signs()); r.update({f[:-4]: f'{THEIRS}/{f}' for f in own if os.path.isfile(f'{THEIRS}/{f}')}); return r
def load(name, path=None):
    """{'title', 'own', 'natural', 'move', 'pics': {(size, kind): {pose: picture}}}; a picture is a list of lines, with letters a pair: lines and inks. None: nothing to show"""
    path = path or files().get(name)
    if not path: return None
    title, natural, move, raw, now = [name.replace('-', ' ').replace('_', ' ').capitalize()], {}, [], {}, None
    for ln in read(path).splitlines()[:3000]:
        m = HEAD.fullmatch(ln.strip())
        if m:
            words = (m[1] or '').split(); now = raw.setdefault(('large' if 'large' in words else 'small', 'points' if 'points' in words else 'letters'), {}).setdefault((m[2], bool(m[3])), (int(m[4] or 1), []))[1]; now.clear()
        elif now is not None:
            if len(now) < 2 * HIGH: now.append(plain(ln)[:WIDE].rstrip())
        elif ln.startswith('name '): title = [plain(x).strip()[:24] for x in ln[5:].split('|')] or title
        elif ln.startswith('natural '): natural = {k: v.lower() for k, v in re.findall(r'\b([%s]) (#[0-9a-fA-F]{6})\b' % INKS, ln)}
        elif ln.startswith('move '): move = [(p, max(60, min(20000, int(t)))) for p, t in re.findall(r'(\w+) (\d{1,5})\b', ln)][:60]
    pics = {}
    for (size, kind), frames in raw.items():
        got = {}; key = lambda p, ink=False: frames.get((p, ink))
        first = 'still' if key('still') else next((p for p, ink in frames if not ink), None)
        if not first: continue
        def whole(p, ink, base):
            at, rows = key(p, ink) or (1, None)
            if rows is None: return list(base)
            while rows and not rows[-1].strip(' .' if kind == 'points' else None): rows = rows[:-1]
            return list(rows) if p == first else [*base[:at - 1], *rows, *base[at - 1 + len(rows):]]
        still = whole(first, False, []); inks = whole(first, True, [])
        if not any(r.strip(' .') if kind == 'points' else r.strip() for r in still): continue
        for p in dict.fromkeys([first, *(p for p, _ in frames)]):
            rows = whole(p, False, still)[:HIGH if kind == 'points' else HIGH // 2]
            got[p] = rows if kind == 'points' else (rows, whole(p, True, inks))
        got.setdefault('still', got[first]); pics[size, kind] = even(got, kind)
    if not pics: return None
    lang = LANGS.index(language()); return {'name': name, 'title': (title[lang] if lang < len(title) else '') or title[0] or name, 'own': path.startswith(THEIRS + '/'), 'sign': path.startswith(SIGNS_AT + '/'), 'natural': natural, 'move': move, 'pics': pics}
def even(got, kind):
    """every picture gets the same size"""
    if kind == 'points':
        w = max(len(r) for rows in got.values() for r in rows); h = max(map(len, got.values())); h += h % 2
        return {p: [''.join(c if c in INKS else '.' for c in r).ljust(w, '.') for r in rows + [''] * (h - len(rows))] for p, rows in got.items()}
    w = max(len(r) for rows, _ in got.values() for r in rows); h = max(len(rows) for rows, _ in got.values())
    return {p: ([r.ljust(w) for r in rows + [''] * (h - len(rows))], [''.join(c if c in INKS else 'a' for c in r[:w].ljust(w)) for r in (inks + [''] * h)[:h]]) for p, (rows, inks) in got.items()}
SIGNS = dict(a='#', h='*', d='%', f='=', c=':', s='-', k='@', w='o', p='~', q='+', b='&', e='o', o='=', y='+', l='%', n='#', u='@', z='z'); SIGNS.update({c: ' -+#'[i % 4] for i, c in enumerate(SOFT)}); STRONG = 'kwuqpyobenlzdhasfc' + ''.join(SOFT[3 - i::4] for i in range(4))
def typed(rows):
    """a drawing of points as typewriter art: a sign for each colour"""
    a, b = [], []
    for up, low in zip(rows[::2], rows[1::2]):
        t = i = ''
        for u, d in zip(up, low):
            k = d if u == '.' else u if d == '.' else min(u, d, key=STRONG.find); i += 'a' if k == '.' else k
            t += ' ' if k == '.' else '.' if u == '.' else "'" if d == '.' else SIGNS[k]
        a.append(t); b.append(i)
    return a, b
def pictures(fig, size, kind):
    """(kind, {pose: picture}): what there is for this wish"""
    p = fig['pics']; other = 'small' if size == 'large' else 'large'
    if (size, kind) in p: return kind, p[size, kind]
    if kind == 'letters' and (size, 'points') in p: return kind, {n: typed(r) for n, r in p[size, 'points'].items()}
    for k in ((other, kind), (size, 'points'), (other, 'points'), (size, 'letters'), (other, 'letters')):
        if k in p: return k[1], p[k]
def acts(fig, pics, night=False, long=False):
    """[(pose, ms)]: what it does; every one ends in the picture that stays"""
    m = [(p, t) for p, t in fig['move'] if p in pics]
    if not m and '1' in pics: m = [(p, 400) for p in sorted((p for p in pics if p.isdigit()), key=int)]
    if m: return m
    if night and 'sleep' in pics: return [('sleep', 1500), ('sleep2' if 'sleep2' in pics else 'sleep', 1500)]
    if long: m = 'still 2300 blink 120 still 1500 nod 420 still 2100 blink 110 still 160 blink 110 still 2600 wave 260 still 180 wave 260 still 1700 nod 420 still 900'
    else: m = 'still 380 wave 260 still 200 wave 260 still 200 wave 260 still 800 blink 120 still 500'
    m = m.split(); return [(p, int(t)) for p, t in zip(m[::2], m[1::2]) if p in pics]

# ---- colours
def rgb(h): return tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))
def hx(v): return '#%02x%02x%02x' % tuple(max(0, min(255, round(x))) for x in v)
def mix(a, b, p): return hx([x * (1 - p) + y * p for x, y in zip(rgb(a), rgb(b))])
def lum(h): return sum(w * (x / 12.92 if x <= .04045 else ((x + .055) / 1.055) ** 2.4) for w, x in zip((.2126, .7152, .0722), [q / 255 for q in rgb(h)]))
def contrast(a, b): a, b = sorted((lum(a), lum(b))); return (b + .05) / (a + .05)
def seen(c, ground, need):
    """the colour, as much lighter or darker as it takes to be seen on the ground"""
    to = '#ffffff' if lum(ground) < .18 else '#000000'
    return next((x for x in (mix(c, to, i / 20) for i in range(20)) if contrast(x, ground) >= need), to)
def terminal():
    """(main colour, ground, text) of the terminal as the colour engine painted it"""
    t = read(SCHEME); c = lambda n, d: (lambda m: hx(map(int, m.groups())) if m else d)(re.search(r'(?m)^\[%s\]\nColor=(\d+),(\d+),(\d+)' % n, t))
    m = re.fullmatch(r'#[0-9a-f]{6}', read(STATE + '/colour').strip()); return m[0] if m else c('Color2', '#93b1d6'), c('Background', '#1c1b1a'), c('Foreground', '#f0eae2')
def row(base):
    """the eight dots: the colours of the terminal as they are now; an open Konsole would still show the old ones"""
    t = read(SCHEME); c = lambda n: (lambda m: hx(map(int, m.groups())) if m else base[2])(re.search(r'(?m)^\[Color%s\]\nColor=(\d+),(\d+),(\d+)' % n, t)); return [c(n) for n in '15423687' if n != '8'] + [mix(base[1], base[2], .6)]
FIXED = dict(c='#f0ead2', s='#d5caa8', k='#2a231c', w='#ffffff', p='#f0a39a', q='#d9776c', b='#8a5636', e='#c08a5e', o='#f0a040', y='#f6d55c', u='#6b5340', l='#8fb84a', n='#6f9638')
def palette(fig, wish, kind, base=None):
    """a colour for each letter. wish: follow, natural or one of your own"""
    main, ground, ink = base or terminal(); dark = lum(ground) < .18; own = fig['natural'] if wish == 'natural' else {}
    a = seen(wish if wish[0] == '#' else own.get('a', main), ground, 2.2)
    r = {**FIXED, 'a': a, 'h': mix(a, '#ffffff', .28), 'd': mix(a, '#140c0a', .28), 'f': mix(a, '#faf4d6', .6), 'z': mix(ground, ink, .6), **{k: v for k, v in own.items() if k != 'a'}}
    way = [mix(a, '#ffffff', .24), mix(a, '#ffffff', .12), a, a, mix(a, '#140c0a', .1), mix(a, '#140c0a', .2)]
    for i, c in enumerate(SOFT): r[c] = mix(ground, seen(way[i // 4], ground, 2.2), (i % 4 + 1) / 4)
    if not dark: r.update(c=own.get('c', '#e9dfbd'), s=own.get('s', '#c9bb92'))      # cream would be lost on a light page
    if kind == 'letters':      # thin lines need more; what is black or white in a drawing is the colour of the text here
        r.update(k=ink, w=ink); r.update({c: r[SOFT[i | 3]] for i, c in enumerate(SOFT)}); r = {k: seen(v, ground, 3.4 if k in 'uz' else 4) for k, v in r.items()}
    return r

# ---- characters
def cells(kind, pic, colours):
    """rows of (sign, colour, colour behind it)"""
    if kind == 'letters': return [[(c, colours[i] if c != ' ' else None, None) for c, i in zip(r, ink)] for r, ink in zip(*pic)]
    out = []
    for up, low in zip(pic[::2], pic[1::2]):
        row = []
        for u, d in zip(up, low):
            u, d = colours.get(u), colours.get(d); row.append((' ', None, None) if not u and not d else ('█', u, None) if u == d else ('▄', d, None) if not u else ('▀', u, d))
        out.append(row)
    return out
STEPS = (0, 95, 135, 175, 215, 255)
def near(h):
    """the nearest of the 256 colours"""
    v = rgb(h); far = lambda w: sum((x - y) ** 2 for x, y in zip(v, w)); i = [min(range(6), key=lambda k: abs(STEPS[k] - x)) for x in v]; g = max(0, min(23, round((sum(v) / 3 - 8) / 10)))
    return 16 + 36 * i[0] + 6 * i[1] + i[2] if far([STEPS[k] for k in i]) <= far([8 + 10 * g] * 3) else 232 + g
def paint(fg, bg, depth):
    if not depth: return ''
    one = lambda n, c: f'{n};5;{near(c)}' if depth == 256 else f'{n};2;' + ';'.join(map(str, rgb(c)))
    return '\x1b[' + ';'.join(['0', *([one(38, fg)] if fg else []), *([one(48, bg)] if bg else [])]) + 'm'
def line(row, depth, cut=True):
    """one row as text; depth: 24 (all colours), 256 or 0"""
    if cut:
        while row and row[-1][0] == ' ': row = row[:-1]
    out, now = '', (None, None)
    for c, fg, bg in row:
        if c != ' ' and (fg, bg) != now: out += paint(fg, bg, depth); now = (fg, bg)
        elif c == ' ' and now[1]: out += paint(None, None, depth); now = (None, None)      # nothing behind an empty place
        out += c
    return out + ('\x1b[0m' if depth and now != (None, None) else '')
def change(a, b, depth, x=0, y=0):
    """what turns picture a into b on the screen; its corner is at column x, line y, counted from 1"""
    out = ''
    for r, (p, q) in enumerate(zip(a, b)):
        c = 0
        while c < len(q):
            if p[c] == q[c]: c += 1; continue
            e = c + 1
            while e < len(q) and p[e:e + 3] != q[e:e + 3]: e += 1      # not a new jump for one or two that are the same
            out += f'\x1b[{y + r};{x + c}H' + line(q[c:e], depth, False); c = e
    return out
