"""The mouse pointers of Avela as Xcursor themes. The first is cream with a dark outline and a leaf in your colour;
a black and a white one are plain, with a soft shadow, and one is of clear glass. Two are white with a spider lily or a swirl in your colour. The others are for fun: a bee, a butterfly,
a ladybird, the print of a paw, an avocado or a snowflake sits at the tail of the arrow, and a rocket and a paper plane point with their nose.
usage: drawn_pointers.py <theme folder> [#accent] [set] [few]      needs rsvg-convert and magick
The arrow, the hands and their friends are pictures in pointers/, which take the colours of the set; the rest is drawn here.
Everything is made anew for each size, with straight edges on whole pixels: at 24 one unit of the drawing is one pixel.
A drawing has a third more room than its size, as in other themes, so the signs beside the arrow find room; the file keeps only what is drawn.
With 'few' only what the settings show of a set is drawn: arrow, hand and the one that waits, in two sizes."""
import base64, functools, math, os, shutil, struct, subprocess, sys
sys.dont_write_bytecode = True; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from drawn import INK as DARK, CREAM, BRICK, STONE
SIZES = (24, 32, 36, 48, 64, 72, 96); FEW = (32, 64); SHOWN = ('default', 'pointer', 'wait')
WHOLE = {48: 2, 64: 2, 72: 6, 96: 12}      # a screen that doubles or triples takes these sizes, and its programs want them to divide evenly
SEED = STONE[1]
K = 1.0; LINE = 1; NOW = 'avela'      # pixels to a unit, the outline in pixels, the set that is drawn
BODY, INK, LEAF, RED, SHADE = CREAM[0], DARK, '#93b1d6', BRICK[1], 0      # what a set is made of: body, outline, its colour, the one for no, how dark its shadow is
SIGN, PALE = INK, BODY      # what is written on its colour, and on the one for no
TINTED = ('lily', 'swirl')      # a white arrow beside something in your colour; FLOWER is that colour, never too dark to be seen
FLOWER = '#ff4a5f'
CLEAR = {}; PANES = 0      # glass: how much each of its colours covers; the panes drawn so far

# ---------- the pen: a layer is an outline around all its forms, then the forms themselves
def n(v): return f'{v:.2f}'.rstrip('0').rstrip('.')
def q(v): return math.floor(v * K + .5)          # to a whole pixel
def poly(*pts, snap=True):
    """a closed form through (x, y[, how round the corner is])"""
    p = [((q(a[0]), q(a[1])) if snap else (a[0] * K, a[1] * K)) + ((a[2] if len(a) > 2 else 0) * K,) for a in pts]; d = ''
    for i, (x, y, r) in enumerate(p):
        ends = []
        for ox, oy, _ in (p[i - 1], p[(i + 1) % len(p)]):
            l = math.hypot(ox - x, oy - y) or 1; t = min(r, l / 2) / l; ends.append((x + (ox - x) * t, y + (oy - y) * t))
        (ax, ay), (bx, by) = ends; d += f'{"L" if d else "M"}{n(ax)} {n(ay)}' + (f'Q{n(x)} {n(y)} {n(bx)} {n(by)}' if r else '')
    return d + 'Z'
def rect(x, y, w, h, r=0):
    """a bar never gets thinner than a pixel, and keeps its width wherever it stands"""
    X, Y, Wd, H = q(x), q(y), max(1, q(w)), max(1, q(h)); s = K; a = [(X, Y), (X + Wd, Y), (X + Wd, Y + H), (X, Y + H)]
    return poly(*[(u / s, v / s, r) for u, v in a], snap=False)
def oval(x, y, a, b): x, y, a, b = x * K, y * K, a * K, b * K; return f'M{n(x - a)} {n(y)}a{n(a)} {n(b)} 0 1 0 {n(2 * a)} 0a{n(a)} {n(b)} 0 1 0 {n(-2 * a)} 0Z'
def dot(x, y, r): return oval(x, y, r, r)
def free(d):
    """a path in units, not put on pixels"""
    out = []
    for w in d.split(): out.append(w if w.isalpha() else n(float(w) * K))
    return ' '.join(out)
def at(d, x, y, s=1):
    """a path drawn around nought, laid at x y"""
    out = []; i = 0
    for w in d.split(): out.append(w if w.isalpha() else n(((x, y)[i % 2] + float(w) * s) * K)); i = 0 if w.isalpha() else i + 1
    return ' '.join(out)
def turned(s, a, x, y): return f'<g transform="rotate({n(a)} {n(x * K)} {n(y * K)})">{s}</g>'
def layer(*forms):
    """a slanting edge gets a slightly wider outline than a straight one, or it looks paler"""
    o = ''
    for d, _ in forms:
        if 'a' in d: o += f'<path d="{d}" stroke="{INK}" stroke-width="{n(2.2 * LINE)}"/>'      # round ones evenly
        else: o += f'<path d="{d}" stroke="{INK}" stroke-width="{2 * LINE}"/>' + ''.join(f'<path d="{d}" transform="translate({n(x * LINE)} {n(y * LINE)})" stroke="{INK}" fill="{INK}" stroke-width="{n(.6 * LINE)}"/>' for x in (-.7, .7) for y in (-.7, .7))
    return pane(o, forms) if CLEAR else o + ''.join(f'<path d="{d}" fill="{TINT.get(c, c)}"/>' for d, c in forms)
def pane(edge, forms):
    """glass lets through what lies under it: its bright edge stays outside the forms, with a darker line around it for light grounds, and forms of one colour are one pane"""
    global PANES
    PANES += 1; w = n(40 * K); cut = ''.join(f'<path d="{d}"/>' for d, _ in forms); dark = ''.join(f'<path d="{d}" fill="none" stroke="#000" stroke-width="{n(4.2 * LINE)}"/>' for d, _ in forms)
    o = f'<mask id="p{PANES}" maskUnits="userSpaceOnUse" x="0" y="0" width="{w}" height="{w}"><rect width="{w}" height="{w}" fill="#fff"/>{cut}</mask><g mask="url(#p{PANES})"><g opacity=".5">{dark}</g>{edge}</g>'
    return o + ''.join(f'<g opacity="{CLEAR.get(c, .7)}">' + ''.join(f'<path d="{d}" fill="{c}"/>' for d, k in forms if k == c) + '</g>' for c in dict.fromkeys(c for _, c in forms))
def fill(d, c=None): return (f'<path d="{d}" fill="none" stroke="#000" stroke-opacity=".5" stroke-width="{2 * LINE}"/>' if CLEAR and not c else '') + f'<path d="{d}" fill="{c or INK}"/>'      # on glass a bright sign gets a darker line around it
def stroke(d, w, c=None): return f'<path d="{d}" fill="none" stroke="{c or INK}" stroke-width="{n(w * K)}" stroke-linecap="round" stroke-linejoin="round"/>'
def snug(v): return q(v) / K      # a place in units that lies on a whole pixel
def turn(pts, a, c=16): s, t = {0: (0, 1), 90: (1, 0), 180: (0, -1), 270: (-1, 0)}[a]; return [(c + (p[0] - c) * t - (p[1] - c) * s, c + (p[0] - c) * s + (p[1] - c) * t, *p[2:]) for p in pts]

# ---------- the pictures
TINT = {}      # the forms drawn here are lit from above like the pictures: colour -> its shading
FORM = {'arrow': (189, 290), 'hand': (212, 280), 'open': (237, 280), 'fist': (249, 280), 'lens': (280, 280), 'pencil': (279, 280), 'dropper': (278, 280), 'no': (279, 280), 'skull': (264, 280), 'x': (280, 280),
        'leaf': (259, 280), 'bee': (273, 280), 'bee2': (280, 256), 'butterfly': (280, 216), 'ladybird': (280, 277), 'paw': (280, 256), 'avocado': (205, 280), 'flake': (242, 280), 'rocket': (198, 280), 'flame': (180, 280), 'plane': (280, 247)}
@functools.cache
def picture(name):
    f = f'{os.path.dirname(os.path.abspath(__file__))}/pointers/{name}.webp'; r = subprocess.run(['env', 'LC_ALL=C.UTF-8', 'magick', f, '-strip', 'PNG32:-'], capture_output=True)
    if r.returncode: sys.exit('the pointers could not be drawn')
    return 'data:image/png;base64,' + base64.b64encode(r.stdout).decode()
USED = set()
def art(name, x, y, high, a=0, wide=1, tall=1, by=(.5, .5), how='edge'):
    """a picture so many units high; the place 'by' of it (a share of its width and height) lies at x y, and it turns and stretches around that"""
    w, h = FORM[name]; k = high * K / h; USED.add(name)
    t = f'translate({n(x * K)} {n(y * K)})' + (f' rotate({n(a)})' if a else '') + f' scale({k * wide:.4f} {k * tall:.4f}) translate({n(-w * by[0])} {n(-h * by[1])})'
    return f'<g filter="url(#{how})"><use href="#i-{name}" transform="{t}"/></g>'
def body(name, *p, **o): return art(name, *p, how='body', **o)      # in the colours of the set
def mix(a, b, t): return '#' + ''.join(f'{round(int(a[i:i + 2], 16) * (1 - t) + int(b[i:i + 2], 16) * t):02x}' for i in (1, 3, 5))
def table(*c): return ''.join(f'<feFunc{ch} type="table" tableValues="{" ".join(n(int(v[i:i + 2], 16) / 255) for v in c)}"/>' for ch, i in (('R', 1), ('G', 3), ('B', 5)))
def kit():
    """what the pictures and forms of one size share: the pictures themselves, their outline and the colours"""
    o = ''.join(f'<image id="i-{x}" width="{FORM[x][0]}" height="{FORM[x][1]}" href="{picture(x)}"/>' for x in sorted(USED)); box = 'x="-25%" y="-25%" width="150%" height="150%" color-interpolation-filters="sRGB"'
    grey = '<feColorMatrix values=".3 .59 .11 0 0 .3 .59 .11 0 0 .3 .59 .11 0 0 0 0 0 1 0"/>'; rim = lambda c, w, a=1: f'<feGaussianBlur in="SourceAlpha" stdDeviation="{n(w * .97)}"/><feComponentTransfer result="r"><feFuncA type="linear" slope="{n(max(3.4, 4.3 * w))}" intercept="{n(.5 - .15 * max(3.4, 4.3 * w))}"/></feComponentTransfer><feFlood flood-color="{c}" flood-opacity="{a}"/><feComposite in2="r" operator="in"'      # an even line around, smooth at the edge
    o += f'<filter id="edge" {box}>{rim(INK, LINE)} result="e"/><feMerge><feMergeNode in="e"/><feMergeNode in="SourceGraphic"/></feMerge></filter>'
    if CLEAR:      # glass: dark lines become a bright rim, the inside stays clear, and a darker line around it holds it on a light ground
        o += (f'<filter id="body" {box}>{rim("#10131a", LINE * 1.9, .55)} result="d"/>{rim("#ffffff", LINE)} result="e"/><feMerge result="m"><feMergeNode in="d"/><feMergeNode in="e"/></feMerge><feComposite in="m" in2="SourceAlpha" operator="out" result="e"/>'
              '<feColorMatrix in="SourceGraphic" values="0 0 0 0 1 0 0 0 0 1 0 0 0 0 1 .3 .59 .11 0 0"/><feComponentTransfer><feFuncA type="table" tableValues=".95 .95 .95 .9 .75 .5 .3 .24 .22 .26 .44"/></feComponentTransfer><feComposite in2="SourceAlpha" operator="in" result="g"/><feMerge><feMergeNode in="e"/><feMergeNode in="g"/></feMerge></filter>')
    else:
        dark = light(BODY) < 90; low, high = (mix(BODY, '#ffffff', .02), mix(BODY, '#ffffff', .07)) if dark else (mix(BODY, INK, .34), BODY)
        o += f'<filter id="body" {box}>{grey}<feComponentTransfer>{table(INK, INK, INK, INK, mix(INK, low, .5), low, mix(low, high, .3), mix(low, high, .62), mix(low, high, .88), high, high)}</feComponentTransfer><feComposite in2="SourceAlpha" operator="in" result="b"/>{rim(INK, LINE)} result="e"/><feMerge><feMergeNode in="e"/><feMergeNode in="b"/></feMerge></filter>'
    o += f'<filter id="leaf" {box}>{grey}<feComponentTransfer>{table(mix(LEAF, "#000000", .7), mix(LEAF, "#000000", .55), mix(LEAF, "#000000", .3), mix(LEAF, "#000000", .1), LEAF, mix(LEAF, "#ffffff", .2), mix(LEAF, "#ffffff", .4), mix(LEAF, "#ffffff", .6), "#ffffff")}</feComponentTransfer><feComposite in2="SourceAlpha" operator="in" result="b"/>{rim(INK, LINE)} result="e"/><feMerge><feMergeNode in="e"/><feMergeNode in="b"/></feMerge></filter>'
    for c, v in TINT.items(): o += f'<linearGradient id="{v[5:-1]}" x2=".3" y2="1"><stop offset="0" stop-color="{mix(c, "#ffffff", .34 if light(c) < 200 else 0)}"/><stop offset=".45" stop-color="{c}"/><stop offset="1" stop-color="{mix(c, "#000000" if light(c) < 200 else INK, .16)}"/></linearGradient>'
    return '<defs>' + o + '</defs>'

# ---------- the arrow; Avela's own has a leaf at its stem
def plain():
    """at small sizes the picture's edges fall between the pixels, so there the same arrow is drawn: its long edges stand on whole pixels"""
    if K >= 2: return body('arrow', 4, 4, 18.5, by=(0, .012))
    a, b, c = snug(4), snug(15), snug(19.5)
    return layer((poly((a, a), (a, c, .9), (7.5, 16.2, .3), (10.3, 22, 1.2), (13, 20.8, 1.2), (10.6, b, .3), (b, b, 1), snap=False), BODY))
def leafed(): return art('leaf', 13.4, 14.8, 11, 180 - 8, by=(.95, .97), how='leaf') + plain()
def arrow(sign=False): return plain() if sign else SETS[NOW][2]()      # where a sign stands beside it, a friend makes room
def mirrored(): return f'<g transform="translate({q(32)} 0) scale(-1 1)">{arrow()}</g>'

# ---------- signs beside the arrow
def badge(c=None): return layer((dot(23.5, 23.5, 5.5), c or LEAF))
def plus(): return arrow(True) + badge() + fill(rect(20, 23, 7, 1) + rect(23, 20, 1, 7), SIGN)
def link(): return arrow(True) + badge() + fill(rect(20, 23, 6, 1), SIGN) + stroke(free('M 24 20.8 L 26.7 23.5 L 24 26.2'), 1.1, SIGN)
def ask(): return arrow(True) + badge() + stroke(free('M 21.7 22.1 C 21.7 19.6 25.4 19.6 25.4 22 C 25.4 23.4 23.5 23.4 23.5 24.7'), 1.3, SIGN) + fill(dot(23.5, 26.7, .8), SIGN)
def nodrop(): return arrow(True) + badge(RED) + fill(rect(20, 23, 7, 1.4), PALE)
def menu(): return arrow(True) + layer((rect(18, 17, 10, 12, 1.2), BODY)) + fill(rect(20, 19, 6, 2), LEAF) + fill(rect(20, 23, 6, 1) + rect(20, 26, 6, 1))

# ---------- waiting
def blade(x, y, r, thick, start, long=290):
    """a form bent along a circle, pointed at its tail and round at its head"""
    out, back = [], []
    for j in range(49):
        u = 1 - (1 - j / 48) ** 2; a = math.radians(start + long * u); h = thick / 2 * (u ** .8 * min(1, math.sqrt(max(0, 1 - ((u - .93) / .07) ** 2)) if u > .93 else 1))
        for l, v in ((out, r + h), (back, r - h)): l.append(f'{n((x + v * math.cos(a)) * K)} {n((y + v * math.sin(a)) * K)}')
    return 'M' + 'L'.join(out + back[::-1]) + 'Z'
def wait(i=0): f, of, _ = SETS[NOW][3]; return f(i, of)
def progress(i=0): f, of, _ = SETS[NOW][4]; return f(i, of)
def first(i=0): m = SETS[NOW][5:]; return SETS[NOW][2](i, m[0][0]) if m else SETS[NOW][2]()      # in some sets the arrow's friend is never quite still

# ---------- hands
def hand(): return body('hand', 13.5, 5, 21, by=(.408, .01))
def openhand(): return body('open', 16, 16, 21)
def fist(): return body('fist', 16, 16.4, 17)
def fist_no(): return fist() + badge(RED) + fill(rect(20, 23, 7, 1.4), PALE)

# ---------- exact ones: the pixel right and below of 16 is the middle
def beam(): return layer((rect(16, 7, 1, 19), BODY), (rect(13, 6, 7, 1), BODY), (rect(13, 26, 7, 1), BODY))
def lying(): return f'<g transform="translate({2 * q(16) + max(1, q(1))} 0) rotate(90)">{beam()}</g>'
def cross(): return layer((rect(16, 6, 1, 7), BODY), (rect(16, 20, 1, 7), BODY), (rect(6, 16, 7, 1), BODY), (rect(20, 16, 7, 1), BODY)) + layer((rect(16, 16, 1, 1), LEAF))
def cell(): return layer((poly(*[(x, y) for x, y in ((14, 8), (18, 8), (18, 14), (24, 14), (24, 18), (18, 18), (18, 24), (14, 24), (14, 18), (8, 18), (8, 14), (14, 14))]), BODY))

# ---------- sizes and moving; the accent marks the middle or the edge that moves
HEAD = [(5, 16), (10, 11), (10, 15), (16, 15), (16, 17), (10, 17), (10, 21)]
SKEW = [(8, 8), (15, 8), (12.5, 10.5), (17, 15), (15, 17), (10.5, 12.5), (8, 15)]
def flip(pts): return [(32 - p[0], *p[1:]) for p in pts]
def bead(): return '' if CLEAR else layer((dot(16, 16, 2.5), LEAF))      # under glass the arrows would show through it
def double(a): return layer((poly(*turn(HEAD, a)), BODY), (poly(*turn(HEAD, a + 180)), BODY)) + bead()
def slant(other):
    a, b = SKEW, turn(SKEW, 180)
    if other: a, b = flip(a), flip(b)
    return layer((poly(*a), BODY), (poly(*b), BODY)) + bead()
def four():
    h = [(4, 16), (8, 12), (8, 15), (16, 15), (16, 17), (8, 17), (8, 20)]
    return layer(*[(poly(*turn(h, a)), BODY) for a in (0, 90, 180, 270)]) + bead()
def split(a):
    h = [(5, 16), (10, 11), (10, 15), (13, 15), (13, 17), (10, 17), (10, 21)]; bar = [(15, 7), (17, 7), (17, 25), (15, 25)]
    return layer((poly(*turn(h, a)), BODY), (poly(*turn(h, a + 180)), BODY)) + layer((poly(*turn(bar, a)), LEAF))
def side(a):
    h = [(9, 16), (14, 11), (14, 15), (21, 15), (21, 17), (14, 17), (14, 21)]; bar = [(5, 8), (7, 8), (7, 24), (5, 24)]
    return layer((poly(*turn(bar, a)), LEAF)) + layer((poly(*turn(h, a)), BODY))
def corner(a):
    h = [(11, 11), (18, 11), (15.5, 13.5), (21, 19), (19, 21), (13.5, 15.5), (11, 18)]; bar = [(6, 6), (20, 6), (20, 8), (8, 8), (8, 20), (6, 20)]
    return layer((poly(*turn(bar, a)), LEAF)) + layer((poly(*turn(h, a)), BODY))
def one(a): return layer((poly(*turn([(6, 16), (12, 10), (12, 15), (25, 15), (25, 17), (12, 17), (12, 22)], a)), BODY))
def upright():
    if NOW != 'avela': return layer((poly((16, 5), (23, 18, .6), (17, 16), (17, 26, .8), (15, 26, .8), (15, 16), (9, 18, .6)), BODY))
    return layer((free('M 16 17 C 13 20 13.6 23.4 16 26 C 18.4 23.4 19 20 16 17 Z'), LEAF)) + layer((poly((16, 5), (23, 19, .6), (16, 16.5), (9, 19, .6)), BODY))

# ---------- the rest
def forbidden(): return art('no', 16, 16, 18.6) if not CLEAR else layer((dot(16, 16, 9.5), RED)) + fill(rect(10, 14, 12, 4, .6), PALE)
def lens(more): return body('lens', 13.6, 13.6, 21, by=(.374, .374)) + fill(rect(10.6, 12.6, 6, 2) + (rect(12.6, 10.6, 2, 6) if more else ''), None if CLEAR or light(BODY) > 90 else INK)
def pen_(): return (body if CLEAR or light(BODY) < 90 else art)('pencil', 5, 27, 21, by=(.004, .99))
def dropper(): return (body if CLEAR or light(BODY) < 90 else art)('dropper', 5, 27, 21, by=(.014, .975))
def skull(): return body('skull', 16, 16, 20)
def ex(): return body('x', 16, 16, 18)

# name: drawing, the pixel that points, other names
MID = (16, 16)
SET = {
 'default': (first, (4, 4), 'left_ptr arrow top_left_arrow wayland-cursor dnd-ask'),
 'right_ptr': (mirrored, (27.99, 4), 'draft_large draft_small'),
 'center_ptr': (upright, (16, 5), ''),
 'pointer': (hand, (13.5, 5), 'hand1 hand2 pointing_hand 9d800788f1b08800ae810202380a0822 e29285e634086352946a0e7090d73106'),
 'wait': (wait, MID, 'watch'),
 'progress': (progress, (4, 4), 'left_ptr_watch half-busy 00000000000000020006000e7e9ffc3f 08e8e1c95fe2fc01f976f1e063a24ccd 3ecb610c1bf2410f44200f48c40d3599'),
 'text': (beam, MID, 'xterm ibeam'),
 'vertical-text': (lying, MID, ''),
 'crosshair': (cross, MID, 'cross tcross cross_reverse diamond_cross target'),
 'cell': (cell, MID, 'plus dotbox dot_box_mask draped_box icon'),
 'context-menu': (menu, (4, 4), ''),
 'help': (ask, (4, 4), 'question_arrow left_ptr_help whats_this 5c6cd98b3f3ebcb1f9c7f1c204630408 d9ce0ab605698f320427677b458ad60b'),
 'copy': (plus, (4, 4), 'dnd-copy 1081e37283d90000800003c07f3ef6bf 6407b0e94181790501fd1e167b474872 b66166c04f8c3109214a4fbd64a50fc8'),
 'alias': (link, (4, 4), 'link dnd-link 3085a0e285430894940527032f8b26df 640fb0e74195791501fd1ed57b41487f a2a266d0498c3104214a47bd64ab0fc8'),
 'no-drop': (nodrop, (4, 4), 'forbidden dnd_no_drop'),
 'not-allowed': (forbidden, MID, 'circle crossed_circle 03b6e0fcb3499374a867c041f52298f0'),
 'openhand': (openhand, MID, 'grab'),
 'dnd-move': (fist, MID, 'grabbing closedhand move dnd-none pointer-move 4498f0e0c1937ffe01fd06f973665830 9081237383d90e509aa00f00170e968f fcf21c00b30f7e3f83fe0dfd12e71cff'),
 'dnd-no-drop': (fist_no, MID, ''),
 'fleur': (four, MID, 'all-scroll size_all all-resize'),
 'size_hor': (lambda: double(0), MID, 'size-hor ew-resize e-resize w-resize h_double_arrow sb_h_double_arrow 028006030e0e7ebffc7f7070c0600140 14fef782d02440884392942c11205230'),
 'size_ver': (lambda: double(90), MID, 'size-ver ns-resize n-resize s-resize v_double_arrow sb_v_double_arrow double_arrow 00008160000006810000408080010102 2870a09082c103050810ffdffffe0204'),
 'size_fdiag': (lambda: slant(False), MID, 'size-fdiag nwse-resize nw-resize se-resize bd_double_arrow c7088f0f3e6c8088236ef8e1e3e70000'),
 'size_bdiag': (lambda: slant(True), MID, 'size-bdiag nesw-resize ne-resize sw-resize fd_double_arrow fcf1c3c7cd4491d801f1e1c78f100000'),
 'col-resize': (lambda: split(0), MID, 'split_h'),
 'row-resize': (lambda: split(90), MID, 'split_v'),
 'left_side': (lambda: side(0), (6, 16), 'left_tee'), 'top_side': (lambda: side(90), (16, 6), 'top_tee'),
 'right_side': (lambda: side(180), (25.99, 16), 'right_tee'), 'bottom_side': (lambda: side(270), (16, 25.99), 'bottom_tee'),
 'top_left_corner': (lambda: corner(0), (7, 7), 'ul_angle'), 'top_right_corner': (lambda: corner(90), (24.99, 7), 'ur_angle'),
 'bottom_right_corner': (lambda: corner(180), (24.99, 24.99), 'lr_angle'), 'bottom_left_corner': (lambda: corner(270), (7, 24.99), 'll_angle'),
 'left-arrow': (lambda: one(0), (6, 16), 'sb_left_arrow'), 'up-arrow': (lambda: one(90), (16, 6), 'sb_up_arrow up_arrow'),
 'right-arrow': (lambda: one(180), (25.99, 16), 'sb_right_arrow'), 'down-arrow': (lambda: one(270), (16, 25.99), 'sb_down_arrow'),
 'zoom-in': (lambda: lens(True), (14, 14), ''), 'zoom-out': (lambda: lens(False), (14, 14), ''),
 'pencil': (pen_, (5, 26.99), 'draft'), 'color-picker': (dropper, (5, 26.99), ''),
 'pirate': (skull, MID, ''), 'x-cursor': (ex, MID, 'X_cursor'),
}
# ---------- those that bring something along; it moves a little beside the arrow, and more while one waits
def ring(x, y, r, i, of, back=0): a = math.radians(360 * i / of - 90 - back); return x + r * math.cos(a), y + r * math.sin(a), 360 * i / of - back      # a place on a circle, and which way one faces who walks it
def sway(i, of, v=1): return v * math.sin(2 * math.pi * i / of)
FX, FY = 21.4, 21.6      # where a friend sits
def friend(f): return lambda i=0, of=1: f(FX, FY, 13, i, of) + plain()
def alone(f, high=24): return lambda i, of: f(16, 16, high, i, of)

VIOLET, PAD, PORT = '#a488f2', '#f7a1b6', '#58a9ec'
LADY, FIN = '#e5463c', '#ea5543'
def bee(x, y, h, i, of): return art(('bee', 'bee2')[i % 2], x, y + sway(i, of, h * .045) + (0, h * .035)[i % 2], h * (1, .915)[i % 2], sway(i, of, 4))
def butterfly(x, y, h, i, of): return art('butterfly', x, y - sway(i, of, h * .05), h * .86, wide=.66 + .34 * math.cos(2 * math.pi * i / of))      # its wings fold towards the body
def ladybird(x, y, h, i, of): return art('ladybird', x, y, h, -38 + sway(i, of, 9))
def walking(i, of): x, y, a = ring(16, 16, 5, i, of); return art('ladybird', x, y, 18, a + 90 + (5, -5)[i % 2])
def paw(x, y, h, i, of): k = 1 - .14 * max(0, math.sin(2 * math.pi * i / of)); return art('paw', x, y, h * .92 * k, -14)      # it kneads
def avocado(x, y, h, i, of): return art('avocado', x, y + h * .42, h * 1.06, -14 + sway(i, of, 11), by=(.5, .9))      # it rocks on its round end
def rolling(i, of): return art('avocado', 16, 16.6, 23, 360 * i / of, by=(.5, .58))
def flake(x, y, h, i, of): return art('flake', x, y, h, 60 * i / of)      # six arms: a sixth of a turn brings it back
def flown(x, y, high, a, i, of):
    """the rocket with its nose at x y; its flame flickers"""
    f = (1, 1.22, .82, 1.12, .9, 1.28)[i % 6]; return f'<g transform="rotate({n(a)} {n(x * K)} {n(y * K)})">' + art('flame', x, y + high * .93, high * .44, wide=.86, tall=f, by=(.5, .04)) + art('rocket', x, y, high, by=(.497, 0)) + '</g>'
def launched(i=0, of=1): return flown(4, 4, 18.5, -38, i, of)      # its nose is the tip
def orbiting(i, of): x, y, a = ring(16, 16, 4.6, i, of); return flown(x + 7.4 * math.cos(math.radians(a)), y + 7.4 * math.sin(math.radians(a)), 14.8, a + 90, i, of)
def folded(i=0, of=1): return art('plane', 4, 4, 18.5, sway(i, of, 3.5), by=(.012, .004))      # so is the plane's
def looping(i, of): x, y, a = ring(16, 16, 3.6, i, of); return art('plane', x, y, 16, a + 43)
def turning(i, of):
    """two leaves around the stone"""
    a = 360 * i / of; return ''.join(art('leaf', 16 + 6.3 * math.cos(math.radians(a + t)), 16 + 6.3 * math.sin(math.radians(a + t)), 12.4, a + t + 45, how='leaf') for t in (0, 180)) + layer((dot(16, 16, 3), SEED)) + fill(dot(15, 15, .9), STONE[0])
def beside(i, of): a = 360 * i / of; return ''.join(art('leaf', 23.4 + 3.4 * math.cos(math.radians(a + t)), 23.4 + 3.4 * math.sin(math.radians(a + t)), 7, a + t + 45, how='leaf') for t in (0, 180)) + plain()
def comet(x, y, r, thick, i, of):
    """a ring that thins out behind its head"""
    return layer((blade(x, y, r, thick, 360 * i / of), BODY))
def pair(i, of): return comet(16, 16, 8.4, 5, i, of)
def paired(i, of): return comet(24, 24, 4.6, 3.2, i, of) + plain()

# ---------- the friends drawn as lines, with a darker one under them for light grounds
def lines(*what):
    """(path, how thick)"""
    return '<g opacity=".5">' + ''.join(stroke(d, w + (1.2 if K < 1.5 else 1.8) * LINE / K, '#000') for d, w in what) + '</g>' + ''.join(stroke(d, w, FLOWER) for d, w in what)
def around(x, y, h, a, *p):
    """a path of points given as (how far out, how far aside), in a drawing one unit high, turned by a"""
    s, c = math.sin(math.radians(a)), math.cos(math.radians(a)); at_ = [(x + h * (u * s + v * c), y + h * (v * s - u * c)) for u, v in p]
    return free(f'M {at_[0][0]:.3f} {at_[0][1]:.3f} ' + ' '.join('C ' + ' '.join(f'{q_[0]:.3f} {q_[1]:.3f}' for q_ in at_[i:i + 3]) for i in range(1, len(at_), 3)))
def lily(x, y, h, open_=1):
    """the red spider lily: petals that roll back, long threads that reach up past them, a bare stem"""
    y += h * .1; w = max(.9 / K if K < 1.5 else .75, h * .042); fine = w * .8; o = [(around(x, y, h, 180, (0, 0), (.15, .02), (.3, .03), (.42, -.03)), w)]
    small = h * K < 20      # few lines, or they run together
    for a in ((50, 98) if small else (28, 66, 104)):
        a *= .35 + .65 * open_; r = .36 if a > 90 * open_ else .4
        for s in (1, -1): o.append((around(x, y, h, s * a, (0, 0), (.2, -.09 * s), (r + .04, -.05 * s), (r, .1 * s), (r - .02, .17 * s), (r - .12, .17 * s), (r - .12, .09 * s)), w))
    tips = []
    for a in ((22,) if small else (16, 46, 74)):
        a *= .4 + .6 * open_
        for s in (1, -1):
            o.append((around(x, y, h, s * a, (0, 0), (.24, .1 * s), (.44, .08 * s), (.56, -.06 * s)), fine)); c, z = math.cos(math.radians(s * a)), math.sin(math.radians(s * a)); tips.append(dot(x + h * (.56 * z - .06 * s * c), y + h * (-.06 * s * z - .56 * c), w * .95))
    return lines(*o) + ('' if small else ''.join(f'<path d="{d}" fill="{FLOWER}"/>' for d in tips))
def swirl(x, y, h, a=0):
    """five arms that bend the same way, each with a ring at its end"""
    w = max(1 / K if K < 1.5 else .85, h * .055); o = []
    for i in range(5):
        b = a + 72 * i; s, c = math.sin(math.radians(b + 27)), math.cos(math.radians(b + 27)); r = h * .062
        o += [(around(x, y, h, b, (.1, 0), (.2, -.12), (.36, -.1), (.36, .03), (.36, .1), (.29, .13), (.24, .1)), w), (dot(x + h * .45 * s, y - h * .45 * c, r if h * K >= 20 else .1), w * (.85 if h * K >= 20 else 1.7))]
    return lines(*o)
def breath(i, of): return .5 + .5 * math.cos(2 * math.pi * i / of)
def flowering(i, of): return lily(16, 16, 23, breath(i, of))
def budding(i=0, of=1): return lily(22, 21.6, 16.5, breath(i, of)) + plain()
def spinning(i, of): return swirl(16, 16, 22, 72 * i / of)
def whirling(i=0, of=1): return swirl(22.4, 22.4, 16, 72 * i / of) + plain()

# ---------- the sets. name: what it is called, a few words (also in Danish and Turkish), its arrow, the one that waits and the one beside the arrow (how many pictures, how long each stays), and the same for an arrow that moves
SETS = {
 'avela': ('Avela', ('Cream pointers with a leaf in your colour', 'Cremefarvede markører med et blad i din farve', 'Senin renginde yapraklı, krem imleçler'), leafed, (turning, 24, 40), (beside, 24, 40)),
 'black': ('Black', ('Black pointers with a fine white edge', 'Sorte markører med en fin hvid kant', 'İnce beyaz kenarlı siyah imleçler'), plain, (pair, 24, 36), (paired, 24, 36)),
 'white': ('White', ('White pointers with a fine black edge', 'Hvide markører med en fin sort kant', 'İnce siyah kenarlı beyaz imleçler'), plain, (pair, 24, 36), (paired, 24, 36)),
 'glass': ('Glass', ('Pointers of clear glass with a bright edge', 'Markører af klart glas med en lys kant', 'Parlak kenarlı, saydam cam imleçler'), plain, (pair, 24, 36), (paired, 24, 36)),
 'lily': ('Spider lily', ('White pointers with a spider lily in your colour', 'Hvide markører med en higanbana i din farve', 'Senin renginde higanbana çiçekli beyaz imleçler'), budding, (flowering, 24, 60), (budding, 24, 55)),
 'swirl': ('Swirl', ('White pointers with a swirl of five arms in your colour', 'Hvide markører med en hvirvel af fem arme i din farve', 'Senin renginde beş kollu fırıldaklı beyaz imleçler'), whirling, (spinning, 18, 45), (whirling, 18, 45)),
 'bee': ('Bee', ('An arrow with a bee at its tail', 'En pil med en bi ved halen', 'Kuyruğunda arı olan bir ok'), friend(bee), (alone(bee), 8, 60), (friend(bee), 8, 60), (8, 100)),
 'butterfly': ('Butterfly', ('An arrow with a butterfly at its tail', 'En pil med en sommerfugl ved halen', 'Kuyruğunda kelebek olan bir ok'), friend(butterfly), (alone(butterfly), 12, 55), (friend(butterfly), 12, 55), (12, 110)),
 'ladybird': ('Ladybird', ('An arrow with a ladybird at its tail', 'En pil med en mariehøne ved halen', 'Kuyruğunda uğur böceği olan bir ok'), friend(ladybird), (walking, 24, 55), (friend(ladybird), 8, 60), (8, 130)),
 'paw': ('Paw', ('An arrow that leaves the prints of a cat', 'En pil, der sætter kattepoter', 'Kedi patisi izi bırakan bir ok'), friend(paw), (alone(paw), 10, 70), (friend(paw), 10, 60), (10, 130)),
 'avocado': ('Avocado', ('An arrow with half an avocado', 'En pil med en halv avocado', 'Yarım avokadolu bir ok'), friend(avocado), (rolling, 20, 50), (friend(avocado), 12, 55), (12, 110)),
 'rocket': ('Rocket', ('A rocket that points with its nose', 'En raket, der peger med næsen', 'Burnuyla gösteren bir roket'), launched, (orbiting, 24, 45), (launched, 6, 60), (6, 100)),
 'snow': ('Snowflake', ('An arrow with a snowflake at its tail', 'En pil med et snefnug ved halen', 'Kuyruğunda kar tanesi olan bir ok'), friend(flake), (alone(flake), 12, 60), (friend(flake), 12, 60), (12, 120)),
 'plane': ('Paper plane', ('A paper plane that points with its nose', 'Et papirfly, der peger med næsen', 'Burnuyla gösteren kâğıt bir uçak'), folded, (looping, 24, 45), (folded, 12, 50), (12, 110)),
}
# what each is made of: body, outline, its colour, the one for no, how dark its shadow is
LOOKS = {'avela': (CREAM[0], DARK, '#93b1d6', BRICK[1], 0), 'black': ('#141416', '#ffffff', '#77777c', BRICK[1], .3), 'white': ('#ffffff', '#141416', '#a2a2a8', BRICK[1], .3), 'glass': ('#ffffff', '#fdfeff', '#eef2f7', '#ff7566', .26),
 'lily': ('#ffffff', '#141416', '#ff4a5f', BRICK[1], .3), 'swirl': ('#ffffff', '#141416', '#ff4a5f', BRICK[1], .3),
 'bee': ('#fff6dc', '#2a2016', '#f5b82e', BRICK[1], 0), 'butterfly': ('#faf6ff', '#2a2140', VIOLET, BRICK[1], 0), 'ladybird': ('#fffaf3', '#241c1b', LADY, LADY, 0), 'paw': ('#fff5ea', '#3a2a24', PAD, BRICK[1], 0),
 'avocado': ('#f7f3cf', '#262f18', '#8fb347', BRICK[1], 0), 'rocket': ('#fafbff', '#1b2136', PORT, FIN, 0), 'snow': ('#f2faff', '#1b2d4b', '#8ccbf2', BRICK[1], 0), 'plane': ('#ffffff', '#27303c', '#7db9ea', BRICK[1], 0)}
def light(c): return .3 * int(c[1:3], 16) + .59 * int(c[3:5], 16) + .11 * int(c[5:7], 16)
def wear(name, accent=None):
    """the colours of a set; only the first one takes yours"""
    global NOW, FLOWER, BODY, INK, LEAF, RED, SHADE, SIGN, PALE, CLEAR, TINT
    NOW = name; BODY, INK, LEAF, RED, SHADE = LOOKS[name]; CLEAR = {BODY: .22, LEAF: .6, RED: .9} if name == 'glass' else {}
    if accent and name == 'avela': LEAF = accent
    if name in TINTED:
        LEAF = FLOWER = accent or LEAF
        while light(FLOWER) < 78: FLOWER = mix(FLOWER, '#ffffff', .08)
    dark, PALE = sorted((BODY, INK), key=light); SIGN = dark if light(LEAF) > 105 else PALE
    if CLEAR: SIGN = '#1c1e23'
    TINT = {} if CLEAR else {c: f'url(#t{i})' for i, c in enumerate(dict.fromkeys((BODY, LEAF, RED, SEED)))}
def moving(name): return SETS[NOW][3 if name == 'wait' else 4][1:] if name in ('wait', 'progress') else SETS[NOW][5] if name == 'default' and SETS[NOW][5:] else (1, 0)      # how many pictures, how long each stays
def folder(name): return 'Avela-cursors' + ('' if name == 'avela' else '-' + name)
def about(name):
    title, (en, da, tr) = SETS[name][:2]
    return f'[Icon Theme]\nName={"Avela" if name == "avela" else "Avela " + title}\nComment={en}\nComment[da]={da}\nComment[tr]={tr}\nInherits=breeze_cursors,Adwaita\n'
def mark():
    """changes when the drawings do"""
    import hashlib
    d = os.path.dirname(os.path.abspath(__file__)); return hashlib.sha256(b''.join(open(f'{d}/{f}', 'rb').read() for f in ('drawn_pointers.py', 'drawn.py', *sorted('pointers/' + x for x in os.listdir(d + '/pointers'))))).hexdigest()[:16]

def sheet(size, names):
    """every picture of one size, drawn at once. Shadows and glass cost the more the larger the sheet is, so those are drawn a row at a time"""
    global K, LINE, PANES
    USED.clear(); K = size / 24; LINE = max(1, math.floor(K + .4)); w = math.ceil((36 if SHADE else 32) * K); cells = []; PANES = 0
    for name in names:
        fn, hot, _ = SET[name]; of = moving(name)[0]
        for i in range(of): cells.append((name, fn(i) if of > 1 else fn(), [min(w - 1, int(v * K + 1e-6)) for v in hot]))
    cols = 10; per = cols if SHADE or CLEAR else len(cells); parts = []
    def cell(i, s):
        """each in a frame of its own, so that a shadow never reaches its neighbour"""
        if SHADE: s = f'<use href="#c{i}" filter="url(#soft)"/><g id="c{i}">{s}</g>'
        return f'<svg x="{i % cols * w}" y="{i // cols * w}" width="{w}" height="{w}">{s}</svg>'
    soft = f'<filter id="soft" x="-50%" y="-50%" width="200%" height="200%" color-interpolation-filters="sRGB"><feColorMatrix values="0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 {SHADE} 0"/><feGaussianBlur stdDeviation="{n(.75 * K)}"/><feOffset dx="{n(.3 * K)}" dy="{n(1.1 * K)}"/></filter>' if SHADE else ''
    shared = kit()
    for at in range(0, len(cells), per):
        some = cells[at:at + per]; W, H = cols * w, -(-len(some) // cols) * w
        svg = f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" stroke-linejoin="round">{soft}{shared}' + ''.join(cell(i, s) for i, (_, s, _) in enumerate(some)) + '</svg>'
        a = subprocess.Popen(['rsvg-convert', '--unlimited'], stdin=subprocess.PIPE, stdout=subprocess.PIPE)
        b = subprocess.Popen(['env', 'LC_ALL=C.UTF-8', 'magick', 'png:-', '(', '+clone', '-background', 'black', '-alpha', 'remove', ')', '+swap', '-compose', 'CopyAlpha', '-composite', '-depth', '8', 'BGRA:-'], stdin=a.stdout, stdout=subprocess.PIPE); a.stdout.close()
        a.stdin.write(svg.encode()); a.stdin.close(); parts.append((W, H, a, b))
    return cells, w, per, parts
def seen(al, W, X, Y, w):
    """where something is in one square of a sheet: left, top, right, bottom"""
    rows = [al[(Y + y) * W + X:(Y + y) * W + X + w] for y in range(w)]; ys = [y for y, r in enumerate(rows) if r.count(0) < w]
    return (min(w - len(rows[y].lstrip(b'\0')) for y in ys), ys[0], max(len(rows[y].rstrip(b'\0')) for y in ys), ys[-1] + 1) if ys else None
def build(folder, names=None, sizes=SIZES):
    names = names or list(SET); pics = {k: [] for k in names}; todo = ((s, sheet(s, names)) for s in sizes)
    if not (SHADE or CLEAR): todo = list(todo)      # all sizes at once; a set that is drawn in rows takes one size after the other, or too much would run together
    for size, (cells, w, per, parts) in todo:
        got = []; box = {}; step = WHOLE.get(size, 1)
        for W, H, a, b in parts:
            px = b.stdout.read()
            if a.wait() or b.wait() or len(px) != W * H * 4: sys.exit('the pointers could not be drawn')
            got.append((px, px[3::4], W))
        def where(i): return *got[i // per], i % per % 10 * w, i % per // 10 * w      # the sheet a picture is on, and its corner there
        for i, (name, _, hot) in enumerate(cells):      # the room that every picture of a pointer needs, the pixel that points included
            _, al, W, X, Y = where(i); d = seen(al, W, X, Y, w) or (*hot, hot[0] + 1, hot[1] + 1); o = box.get(name, (hot[0], hot[1], hot[0] + 1, hot[1] + 1))
            box[name] = (min(o[0], d[0]), min(o[1], d[1]), max(o[2], d[2]), max(o[3], d[3]))
        for i, (name, _, hot) in enumerate(cells):
            x0, y0, x1, y1 = box[name]; cw, ch = -(-(x1 - x0) // step) * step, -(-(y1 - y0) // step) * step; px, _, W, X, Y = where(i)
            x0, y0 = max(0, min(x0, w - cw)), max(0, min(y0, w - ch)); have = min(cw, w - x0); pad = bytes(4 * (cw - have))
            rows = [px[((Y + y) * W + X + x0) * 4:((Y + y) * W + X + x0 + have) * 4] + pad for y in range(y0, min(y0 + ch, w))]
            pics[name].append((size, cw, ch, hot[0] - x0, hot[1] - y0, moving(name)[1], b''.join(rows) + bytes(4 * cw * (ch - len(rows)))))
    new = folder + '.new'; shutil.rmtree(new, ignore_errors=True); os.makedirs(new + '/cursors')
    for name, all_ in pics.items():      # the format of libXcursor: a head, a list of what is inside, the pictures
        pos = 16 + 12 * len(all_); toc = body = b''
        for size, w, h, x, y, delay, data in all_:
            toc += struct.pack('<III', 0xfffd0002, size, pos + len(body)); body += struct.pack('<9I', 36, 0xfffd0002, size, 1, w, h, x, y, delay) + data
        with open(f'{new}/cursors/{name}', 'wb') as f: f.write(b'Xcur' + struct.pack('<III', 16, 0x10000, len(all_)) + toc + body)
        for x in SET[name][2].split(): os.symlink(name, f'{new}/cursors/{x}')
    with open(new + '/index.theme', 'w') as f: f.write(about(NOW))
    with open(new + '/drawn', 'w') as f: f.write(mark() + ' ' + LEAF + '\n')      # the settings draw a set again when this is no longer true
    old = folder + '.old'; shutil.rmtree(old, ignore_errors=True)
    if os.path.isdir(folder): os.rename(folder, old)
    os.rename(new, folder); shutil.rmtree(old, ignore_errors=True)
if __name__ == '__main__':
    a = [x for x in sys.argv[1:] if x != 'few']; few = len(a) < len(sys.argv) - 1
    if not a or not a[0].strip('/') or any(x[:1] != '#' and x not in SETS for x in a[1:]): sys.exit(__doc__ + '\nsets: ' + ', '.join(SETS))
    wear(next((x for x in a[1:] if x in SETS), 'avela'), next((x for x in a[1:] if x[:1] == '#'), None))
    build(os.path.abspath(a[0]), SHOWN if few else None, FEW if few else SIZES); print(len(SHOWN if few else SET), 'pointers,', sum(len(v[2].split()) for v in SET.values()), 'other names')
