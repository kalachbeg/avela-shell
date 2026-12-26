#!/usr/bin/env python3
"""Draws the little animals that walk on the dock and the bar: assets/pets/draw.py writes <name>.png beside itself.

Every animal looks to the right. A sheet is one row of pictures, all of one size and standing on the lower edge:
walk 1-4, sit, sit with closed eyes, sleep, sleep breathing in. A letter is a colour, a dot is nothing; the dark line around it is made here.
"""
import math, os, re
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__)); W, H = 30, 22
COATS = {      # a main, d darker, h lighter, c light parts, p nose and inner ear, o beak and feet, e eye, s stripes
    'cat': dict(a='#eda35a', d='#c97c38', h='#f8bd7c', c='#fff1dc', p='#e88a8f', e='#2c2230', s='#cf7f3a'),
    'british-cat': dict(a='#8593ad', d='#66738e', h='#9caac3', c='#93a1ba', p='#5d6884', e='#f0992e', s='#808ea8'),
    'scottish-cat': dict(a='#cfc4b8', d='#9c8e82', h='#e4dbd0', c='#fbf7f0', p='#e79aa3', e='#c9822b', s='#ab9d90'),
    'tuxedo-cat': dict(a='#3b3a4c', d='#2a2938', h='#4d4c61', c='#fbfbff', p='#e88a9a', e='#a6dc58', s='#3b3a4c'),
    'black-cat': dict(a='#4a4560', d='#35314a', h='#615b7b', c='#5a5473', p='#d98a99', e='#ffd75e', s='#413c56'),
    'grey-cat': dict(a='#a9b0c4', d='#7d859c', h='#c6ccdb', c='#f7f8fc', p='#e79aa3', e='#2c2c3c', s='#8a92a9'),
    'siamese-cat': dict(a='#f1e2cb', d='#6b4c40', h='#fbf1e0', c='#6b4c40', p='#3c2a25', e='#4aa8f0', s='#ead8bd'),
    'calico-cat': dict(a='#fdf6ec', d='#d08a4a', h='#4a4048', c='#ffffff', p='#e88a8f', e='#2c2230', s='#ea9a50'),
    'white-cat': dict(a='#f4f2f7', d='#c4c0d0', h='#ffffff', c='#ffffff', p='#f0a3b5', e='#4a9be8', s='#ebe8f1'),
    'dog': dict(a='#d9a066', d='#8f5b34', h='#ebbb86', c='#fff3e0', p='#33262a', e='#33262a', s='#8f5b34'),
    'husky-dog': dict(a='#6f7a90', d='#4c566b', h='#8894aa', c='#fbfcff', p='#23252f', e='#7fd0ff', s='#5d687e'),
    'black-dog': dict(a='#4b4652', d='#35313c', h='#635d6c', c='#d39a5e', p='#1f1c24', e='#f0c070', s='#403b47'),
    'fox': dict(a='#ef7f3c', d='#b9501f', h='#ff9c5c', c='#fff5ea', p='#33262a', e='#33262a', s='#4a2f2c'),
    'rabbit': dict(a='#f3ecf4', d='#c9bcd2', h='#ffffff', c='#ffffff', p='#f0a3b5', e='#4a3550', s='#d9cde0'),
    'brown-rabbit': dict(a='#b98a63', d='#8a6243', h='#d3a981', c='#fbeedd', p='#e8a0a5', e='#33262a', s='#a5784f'),
    'duck': dict(a='#ffd95a', d='#e0ac2c', h='#ffe88e', c='#fff3bd', p='#ff9a3c', e='#33262a', s='#f0c03c', o='#ff9a3c'),
    'penguin': dict(a='#3d4a68', d='#2b3550', h='#54648a', c='#f7f9ff', p='#ffb03c', e='#1d2233', s='#3d4a68', o='#ffa63c'),
    'hedgehog': dict(a='#8a6a55', d='#5f4638', h='#a98770', c='#f6dfc3', p='#33262a', e='#33262a', s='#6f5344'),
}
# the body without its legs; what is below belongs to the legs
CAT = '''
.dd..............a...a.
daa..............aa.aa.
aa...............aaaaaa
aa..............aaaaaaa
aa..............aaeaaea
.aa.............aaaappa
.aaa.ahhaahhaaaaaacccca
..aaaasaaasaaaaaaaaccaa
...aaaasaaasaaaaaaaaaa.
...aaaaaaaaaaaaaaaa....
...aaaaaaaaaaaaaaaa....
....aaccccccccaaaa.....'''
CATSIT = '''
.......a...a.
.......aa.aa.
.......aaaaaa
......aaaaaaa
......aaeaaea
......aaaappa
.......acccca
......aaaccaa
......aaaaaa.
.....aaaacca.
....aasaaccc.
...aasaaaccc.
...aaaaaaacca
...aasaaaaaca
d..aaaaaaaaca
dd.aaaaaadaaa
.ddaaaaaaccacc'''
CATSLEEP = '''
.............a...a..
....aahhhhaa.aa.aa..
..aaahsahsahaaaaaaa.
.aaasaasaasaaaaaaaaa
.aaaasaasaasaazzazzaa
aaaaaaaaaaaaaaaaappa
daaaaaaaaaaaaacccca.
.dddddddddddaaacccc.'''
DOG = '''
.................ddaaa....
.a...............dddaaaa..
aa...............ddaaeaa..
aa...............ddaaaaaap
.aa..............ddaaccccp
.aaa.............daaaccccc
..aaaaaahhaaaaaaaaaaaccc..
..aaaaaaaaaaaaaaaaaaa.....
..aasssaaaaaaaaaaaaa......
..assssaaaaaaaaaaaaa......
..aasssaaaaaaaaaaaca......
...aaacccccccaaacca.......'''
DOGSIT = '''
.......ddaaa....
.......dddaaaa..
.......ddaaeaa..
.......ddaaaaaap
.......ddaaccccp
........aaaccccc
........aaaaccc.
.......aaaaaa...
......aaaaacc...
.....aassaaccc..
....aasssaaccc..
....aassaaaccc..
....aaaaaaaaca..
a...aaaaaaaaaa..
aa..aaaaaadaaa..
.aaaaaaaaadaaa..
..aaaaaaacccacc.'''
DOGSLEEP = '''
....aahhhhhaaa........
..aaaaaaaaaaaaaddaaa..
.aassssaaaaaaadddaaaa.
.asssssaaaaaaaddddazzap
aaasssaaaaaaaadddaacccp
aaaaaaaaaaaaaaaddaccccc
.ddddddddddccccccaacc.'''
FOX = '''
...................s...s.
...................as.sa.
...................aaaaa.
.ccc..............aaaaaaa
cccaaa...........aaaeaaea
cccaaaa..........caaaaaaa
.caaaaaa..........ccaaappp
..aaaaaaaahhhaaaaaaccccc.
...aaaaaaaaaaaaaaaaaccc..
......aaaaaaaaaaaaaacc...
......aaaaaaaaaaaaaac....
.......aacccccccaaaa.....'''
FOXSIT = '''
........s...s.
........as.sa.
........aaaaa.
.......aaaaaaa
......aaaeaaea
......caaaaaaa
.......ccaaappp
........ccccc.
.......aaaccc.
......aaaaccc.
.....aaaaaccc.
.....aaaaaaccc
.aa..aaaaaaccc
aaaa.aaaaaaaca
caaaaaaaaadaaa
ccaaaaaaaadasa
.cccaaaaasssss'''
FOXSLEEP = '''
.............s...s..
....aahhhhaa.as.sa..
..aaaaaaaaaaaaaaaaa.
.aaaaaaaaaaaaaaaaaaa
aaaaaaaaaaaaaaddaddaa
aaaaaaaaaaaaacaaaappp
aaaaaaaaacccccccccc.
.aaaaaaaaaaccccccc..'''
RABBIT = '''
............aa..aa.
............apa.apa
............apa.apa
............apa.apa
.............aaaaa.
............aaaaaaa
............aaeaaea
...........aaaaappa
....aahaa..aaacccca
...aahhhaaaaaaaacca
.ccaaaaaaaaaaaaaaa.
cccaaaaaaaaaaaaaa..
cccaaaaaaaaaaaaa...
.caaaaaaaaaaaaaa...
...aaaaccccccaa....'''
RABBITSIT = '''
.....aa..aa.
.....apa.apa
.....apa.apa
.....apa.apa
......aaaaa.
.....aaaaaaa
.....aaeaaea
.....aaaappa
......acccca
.....aaaccaa
....aaaaaaa.
...aaaaaccc.
..aaaaaaccca
.aaaaaaaccca
ccaaaaaaacca
ccaaaadaaaca
.caaaaccaacc'''
RABBITSLEEP = '''
....ddddddd.......
...appppppaaaaa...
..aaaaaaaaaaaaaa..
.aahhhhaaaaaaaaaa.
.aaaaaaaaaaazzazzaa
ccaaaaaaaaaaaaappa
ccaaaaaaaaaaaacccca
.cddddddddddacccc.'''
DUCK = '''
............aaaa..
...........aaaaaa.
...........aaaaeaa
...........aaaaaaooo
...........haaaaaoooo
............aaaaa....
aa..........aaaa.....
aaaa..aaaaaaaaaa.....
.aaaaaassssaaaaaa....
.aaaaassssssaaaaa....
..aaaaadsssdaaaaa....
...aaaaadddaaaaa.....
....ccccccccaaa......'''
DUCKSLEEP = '''
.......aaaa..........
......aaaaaa.........
......aaazza.........
......aaaaoo.........
aa....aaaaooo........
aaaaaaaaaaaaaaa......
.aaaaassssssaaaa.....
.aaaaadsssssaaaa.....
..aaaaadddddaaa......
...ccccccccccc.......'''
PENGUIN = '''
.....aaaaa...
....aaaaaaa..
....aaaaaaaa.
....aaaacccca.
....aaaccecca.
....aaaccccooo
....aaaaccccoo
...aaaaacccc..
..aaaaaccccca.
..aaaacccccca.
.aaaaacccccca.
.aadaacccccca.
.adaaaccccccc.
.adaaaccccccc.
..aaaaccccccc.
...aaaacccccc.
....aaaccccc..'''
PENGUINSLEEP = '''
.....aaaaa...
....aaaaaaa..
....aaaaaaaa.
....aaaacccca.
....aaacczzca.
....aaaccccooo
....aaaacccco.
..aaaaaccccca.
.aaaaacccccca.
.aadaaccccccc.
.adaaaccccccc.
.aaaaaccccccc.
..aaaacccccc..
..ooo.ooo.....'''
HEDGEHOG = '''
.....s..s..s..s.......
...s.as.as.as.as......
..asaasaasaasaasas....
.asaasaasaasaasaasa...
sasaasaasaasaasaasaa..
.saasaasaasaasaasacca.
sasaasaasaasaasaacceca..
.saasaasaasaasaaaccccccp
sasaasaasaasaasaccccccc.
..aaaasaasaasaaccccccc..
...ccccccccccccccccc....'''
HEDGESIT = HEDGEHOG
HEDGESLEEP = '''
......s..s..s.......
....s.as.as.as.s....
...asaasaasaasasa...
..saasaasaasaasaas..
.sasaasaasaasaasaca.
.saasaasaasaasaaccca
sasaasaasaasaasaczzca
.saasaasaasaasaccccccp
..aaasaasaasaaaccccc.
...dddddddddddcccc..'''
rows = lambda t: t.strip('\n').split('\n')
# legs: where the four of them begin (hind far, hind near, front far, front near), and how long; the far ones are darker
LEGS = {'cat': ((5, 7, 13, 15), 3), 'dog': ((4, 7, 13, 15), 4), 'fox': ((8, 10, 15, 17), 3), 'rabbit': ((4, 7, 11, 13), 2), 'hedgehog': ((4, 7, 13, 15), 2)}
STEP = ((-2, 1, 2, -1), (0, 0, 0, 0), (2, -1, -2, 1), (0, 0, 0, 0)); LIFT = ((0, 1, 0, 1), (0, 0, 0, 0), (1, 0, 1, 0), (0, 0, 0, 0))

def paint(art, coat, up=0, legs=None, frame=0, closed=False):
    g = {}; art = rows(art); long = legs[1] if legs else 0
    def dot(x, y, c): g[x, y] = c
    if legs:
        for i in (0, 2, 1, 3):      # the far ones first
            for y in range(long + 2 - LIFT[frame][i]):
                lean = round(STEP[frame][i] * y / (long + 1)) if long > 2 else (STEP[frame][i] + (1 if STEP[frame][i] < 0 else 0)) // 1 if y > 1 else 0
                foot = y == long + 1 - LIFT[frame][i]
                for w in range(3 if foot and long > 2 else 2): dot(legs[0][i] + lean + w, H - 2 - long - 1 + y, 'd' if i in (0, 2) else ('c' if foot and 'c' in coat else 'a'))
    base = H - 2 - long - len(art) + 1 - up
    for y, r in enumerate(art):
        for x, c in enumerate(r):
            if c != '.': dot(x, y + base, 'a' if closed and c == 'e' else c)
    if closed:
        for y, r in enumerate(art):
            for x, c in enumerate(r):
                if c == 'e': dot(x, y + base, 'z')      # a closed eye
    return g
def feet(g, frame):
    """two flat feet under a bird"""
    for i, x in enumerate(BIRD):
        dx = ((1, 0, -1, 0), (-1, 0, 1, 0))[i][frame]; lift = ((0, 1, 0, 0), (0, 0, 0, 1))[i][frame]
        for w in range(3): g[x + dx + w, H - 2 - lift] = 'o'
        g.setdefault((x + dx, H - 3 - lift), 'o')
def picture(g, coat):
    im = Image.new('RGBA', (W + 4, H + 2)); px = im.load(); rgb = lambda h: tuple(int(h[i:i + 2], 16) for i in (1, 3, 5)); coat = dict(coat, z='#%02x%02x%02x' % tuple(int(v * .62) for v in rgb(coat['d'])))
    dark = tuple(int(v * .42) for v in rgb(coat['d']))
    left = 2
    for (x, y) in g:
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            q = x + dx, y + dy
            if q not in g and 0 <= q[0] + left < W + 4 and 0 <= q[1] + 1 < H + 2: px[q[0] + left, q[1] + 1] = dark + (255,)
    for (x, y), c in g.items():
        if 0 <= x + left < W + 4 and 0 <= y + 1 < H + 2: px[x + left, y + 1] = rgb(coat.get(c, coat['a'])) + (255,)
    return im
BODY = {'cat': (CAT, CATSIT, CATSLEEP), 'dog': (DOG, DOGSIT, DOGSLEEP), 'fox': (FOX, FOXSIT, FOXSLEEP), 'rabbit': (RABBIT, RABBITSIT, RABBITSLEEP), 'hedgehog': (HEDGEHOG, HEDGESIT, HEDGESLEEP), 'duck': (DUCK, DUCK, DUCKSLEEP), 'penguin': (PENGUIN, PENGUIN, PENGUINSLEEP)}
def own(name, art):
    """what else makes a breed than its colours"""
    r = rows(art); ears = lambda a, b: [r[0].replace('a...a', a), r[1].replace('aa.aa', b), *r[2:]]
    if name == 'scottish-cat': r = ears('.....', 'daaad')      # folded ears
    if name == 'siamese-cat': r = [re.sub('^[.a]{1,3}', lambda m: m[0].replace('a', 'd'), x) if y < 6 and len(r[0]) == 23 else x for y, x in enumerate(ears('d...d', 'dd.dd'))]      # dark ears and tail
    return '\n'.join(r)
def sheet(name):
    global BIRD
    coat = COATS[name]; form = name.split('-')[-1]; walk, sit, sleep = (own(name, t) for t in BODY[form]); out = []
    if form in LEGS:
        for f in range(4): out.append(paint(walk, coat, f % 2 if form != 'rabbit' else (0, 2, 3, 1)[f], LEGS[form], f))
    else:
        BIRD = (6, 10) if form == 'duck' else (4, 8)
        for f in range(4): g = paint(walk, coat, 1 + f % 2); feet(g, f); out.append(g)
    for shut in (False, True):
        g = paint(sit, coat, 1 if form in ('duck', 'penguin') else 0, LEGS['hedgehog'] if form == 'hedgehog' else None, 1, shut)
        if form in ('duck', 'penguin'): feet(g, 1)
        out.append(g)
    g = paint(sleep, coat); out.append(g)
    out.append({(x, y - (1 if y < H - 5 else 0)): c for (x, y), c in g.items()} | {(x, y): c for (x, y), c in g.items() if y >= H - 6})
    im = Image.new('RGBA', ((W + 4) * len(out), H + 2))
    for i, g in enumerate(out): im.paste(picture(g, coat), (i * (W + 4), 0))
    return im
# what they play with, every one 14 by 14: a ball of wool, a ball, a snowball, an apple, a carrot in four bites, a butterfly with its wings up and down, a duckling in three steps
TOYS = [('''
...aaaa...
..ahhada..
.ahaadaaa.
.haadahha.
.adahaada.
.ahaadaad.
..aadaad..
...adda...''', dict(a='#e8698d', d='#b8436a', h='#ff9db8')), ('''
...aaaa...
..ahhaaa..
.ahhaaaac.
.ahaaaccc.
.aaaccccd.
.dccccaad.
..ccaaad..
...addd...''', dict(a='#ef5b4c', d='#b93a34', h='#ff9384', c='#fff6e8')), ('''
...hhhh...
..hhhhaa..
.hhhhaaaa.
.hhhaaaad.
.haaaaadd.
.aaaaaddd.
..aadddd..
...dddd...''', dict(a='#e8f1fb', d='#c2d4e8', h='#ffffff')), ('''
......l...
....bll...
..aabaa...
.ahhaaaaa.
.ahaaaaad.
.ahaaaaad.
.aaaaaaad.
.aaaaaadd.
..aaaadd..
...aa.d...''', dict(a='#e2453c', d='#a92c2c', h='#ff8a78', b='#6b4430', l='#6fb04a'))]
CARROT = '''
.......l.l
........ll
......alll
.....aaal.
....adaa..
...aaaa...
..aada....
.aaaa.....
.daa......
aa........'''
WINGS = ['''
aa.....aa.
aha...aha.
ahha.ahha.
.ahhkhha..
..aakaa...
..dakad...
...dkd....
..........''', '''
..........
..a...a...
.aha.aha..
..ahkha...
..aakaa...
...dkd....
..........
..........''']
DUCKLING = '''
.....aaa.
....aaaaa
....aaeaoo
a...aaaaa.
aaaaaaaa..
.aaddaaa..
.aaaaaaa..
..aaaaa...'''
def toys():
    out = []
    def add(art, coat, up=0):
        art = rows(art); im = Image.new('RGBA', (14, 14)); g = {(x + 1, y + 13 - len(art) - up): c for y, r in enumerate(art) for x, c in enumerate(r) if c != '.'}; rgb = lambda h: tuple(int(h[i:i + 2], 16) for i in (1, 3, 5)); px = im.load()
        for x, y in g:
            for q in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                if q not in g and 0 <= q[0] < 14 and 0 <= q[1] < 14: px[q] = tuple(int(v * .42) for v in rgb(coat['d'])) + (255,)
        for (x, y), c in g.items():
            if 0 <= x < 14 and 0 <= y < 14: px[x, y] = rgb(coat[c]) + (255,)
        out.append(im)
    for art, coat in TOYS: add(art, coat, 1)
    c = dict(a='#ff8f3a', d='#d9651c', l='#69ad45')
    for bite in range(4): add('\n'.join(r if y < 10 - 2 * bite else '..........' for y, r in enumerate(rows(CARROT))), c)
    for w in WINGS: add(w, dict(a='#8f7bff', d='#6a52d9', h='#c9bfff', k='#33262a'), 2)
    d = dict(COATS['duck'])
    for step in range(3):
        add(DUCKLING, d, 1 + step % 2); im = out[-1]; px = im.load()
        for x in ((4, 7), (5, 6), (3, 8))[step]: px[x, 12] = px[x + 1, 12] = (255, 154, 60, 255)
    im = Image.new('RGBA', (14 * len(out), 14))
    for i, t in enumerate(out): im.paste(t, (i * 14, 0))
    return im
# what hangs from the bar. A black widow with her legs wide and drawn in, 24 by 20
WIDOW = ['''
...k................k...
..k...k..........k...k..
.k...k............k...k.
.k..k....aaaaaa....k..k.
.k..k...aahhaaaa...k..k.
..k..kkaahhaaaaaakk..k..
...kk..aahaaaaaaa..kk...
.....k.aaaarrraaa.k.....
......kaaaaarraaak......
.......aaaaaraaaa.......
..kkkk.aaaaarraaa.kkkk..
.k....kkaaarrraakk....k.
k...kk..aaaaaaaa..kk...k
k..k..k..aaaaaa..k..k..k
.k.k...k..bbbb..k...k.k.
..k.k..kkbbbbbbkk..k.k..
....k...bbebbebb...k....
.....k...bbbbbb...k.....
..........f..f..........''', '''
........................
....kk............kk....
...k..k..........k..k...
..k..k...aaaaaa...k..k..
..k..k..aahhaaaa..k..k..
..k...kaahhaaaaaak...k..
...kkk.aahaaaaaaa.kkk...
.....k.aaaarrraaa.k.....
......kaaaaarraaak......
.......aaaaaraaaa.......
...kkk.aaaaarraaa.kkk...
..k...kkaaarrraakk...k..
..k..kk.aaaaaaaa.kk..k..
..k.k..k.aaaaaa.k..k.k..
...k...k..bbbb..k...k...
...k...kkbbbbbbkk...k...
....k...bbebbebb...k....
.........bbbbbb.........
..........f..f..........''']
def widow():
    im = Image.new('RGBA', (48, 20)); px = im.load(); c = dict(a='#2b2834', h='#6a6480', r='#ef3b3b', b='#3a3645', e='#ff8a7a', k='#2b2834', f='#8d86a3'); rgb = lambda h: tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))
    for n, art in enumerate(WIDOW):
        for y, r in enumerate(rows(art)):
            for x, q in enumerate(r):
                if q != '.': px[n * 24 + x, y] = rgb(c[q]) + (255,)
        # a thin light edge, or she would be lost on a dark picture
        g = {(x, y) for x in range(24) for y in range(20) if px[n * 24 + x, y][3] == 255}
        for x, y in g:
            for q in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                if q not in g and 0 <= q[0] < 24 and 0 <= q[1] < 20: px[n * 24 + q[0], q[1]] = (150, 142, 176, 120)
    return im
# a black mamba, hanging down and swaying: eight pictures of 40 by 64, the tongue is out in two of them
def mamba():
    im = Image.new('RGBA', (320, 64)); rgb = lambda h: tuple(int(h[i:i + 2], 16) for i in (1, 3, 5)); back, side, belly, edge = map(rgb, ('#3f4356', '#565b73', '#a9aec4', '#17181f'))
    for n in range(8):
        a = n / 8 * 2 * math.pi; g = {}; last = None
        for i in range(400):
            t = i / 399; y = t * 50; x = 20 + (3 + 7 * t) * math.sin(t * 7.2 + .55 * math.sin(a)) * min(1, t * 5) + 3.2 * t * math.sin(a); wide = 2.9 - 1.1 * t ** 3
            for dx in range(-4, 5):
                q = dx - (x - round(x))
                if abs(q) <= wide: g[round(x) + dx, round(y)] = belly if q > wide * .45 else side if q < -wide * .4 and round(y) % 4 < 2 else back
            last = x, y
        x, y = round(last[0]), round(last[1]); look = 1 if math.sin(a + .6) >= 0 else -1
        for hy, row in enumerate(('..hhhh...', '.hhhhhhh.', 'hhhhhehhh', 'hhhhhhhhh', '.hhhhhhhb', '..bbbbbb.')):
            for hx, q in enumerate(row):
                if q != '.': g[x + look * (hx - 3), y + hy - 2] = {'h': back, 'b': belly, 'e': rgb('#ffd34d')}[q]
        for (px_, py) in list(g):
            for q in ((px_ + 1, py), (px_ - 1, py), (px_, py + 1), (px_, py - 1)):
                if q not in g and q[1] >= 0: g[q] = edge
        if n in (1, 5):
            for hx, hy in ((7, 3), (8, 3), (9, 2), (9, 4)): g[x + look * hx, y + hy - 2] = rgb('#ff4f64')
        for (qx, qy), c in g.items():
            if 0 <= qx < 40 and 0 <= qy < 64: im.putpixel((n * 40 + qx, qy), c + (255,))
    return im
if __name__ == '__main__':
    for n in COATS: sheet(n).save(f'{HERE}/{n}.png', optimize=True)
    toys().save(f'{HERE}/toys.png', optimize=True)
    widow().save(f'{HERE}/widow.png', optimize=True); mamba().save(f'{HERE}/mamba.png', optimize=True)
