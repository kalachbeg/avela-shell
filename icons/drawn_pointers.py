"""The mouse pointers of Avela as Xcursor themes. The first is cream with a dark outline and a leaf in your colour;
a black and a white one are plain, with a soft shadow, and one is of clear glass. The others are for fun: a bee, a butterfly,
a ladybird, the print of a paw, an avocado or a snowflake sits at the tail of the arrow, and a rocket and a paper plane point with their nose.
usage: drawn_pointers.py <theme folder> [#accent] [set] [few]      needs rsvg-convert and magick
Everything is drawn anew for each size, with straight edges on whole pixels: at 24 one unit of the drawing is one pixel.
A drawing has a third more room than its size, as in other themes, so the signs beside the arrow find room; the file keeps only what is drawn.
With 'few' only what the settings show of a set is drawn: arrow, hand and the one that waits, in two sizes."""
import math, os, shutil, struct, subprocess, sys
sys.dont_write_bytecode = True; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from drawn import INK as DARK, CREAM, BRICK, STONE
SIZES = (24, 32, 36, 48, 64, 72, 96); FEW = (32, 64); SHOWN = ('default', 'pointer', 'wait')
WHOLE = {48: 2, 64: 2, 72: 6, 96: 12}      # a screen that doubles or triples takes these sizes, and its programs want them to divide evenly
SEED = STONE[1]
K = 1.0; LINE = 1; NOW = 'avela'      # pixels to a unit, the outline in pixels, the set that is drawn
BODY, INK, LEAF, RED, SHADE = CREAM[0], DARK, '#9cb44a', BRICK[1], 0      # what a set is made of: body, outline, its colour, the one for no, how dark its shadow is
SIGN, PALE = INK, BODY      # what is written on its colour, and on the one for no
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
    return pane(o, forms) if CLEAR else o + ''.join(f'<path d="{d}" fill="{c}"/>' for d, c in forms)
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

# ---------- the arrow; its stem is the leaf
def leafed():
    vein = stroke(free('M 9.8 16.2 L 12 20.6'), .5) if K >= 2 else ''
    leaf = free('M 8.2 13.4 C 6.8 17.2 9.2 20.6 13.2 22.4 C 14.6 18.4 13.4 15 10.8 12.6 Z')
    return layer((leaf, LEAF)) + vein + layer((poly((4, 4), (4, 18, .6), (8, 14), (14, 14, .6)), BODY))
def plain():
    """a calm arrow with a stem: the long edges stand on whole pixels, the stem leans freely"""
    a, b, c = snug(4), snug(15), snug(19.5)
    return layer((poly((a, a), (a, c, .9), (7.5, 16.2, .3), (10.3, 22, 1.2), (13, 20.8, 1.2), (10.6, b, .3), (b, b, 1), snap=False), BODY))
def arrow(sign=False): f = SETS[NOW][2]; return head() if sign and f in (beed, flown, crawled, pawed, halved, frosted) else f()      # where a sign stands beside it, a friend at the tail makes room
def mirrored(): return f'<g transform="translate({q(32)} 0) scale(-1 1)">{arrow()}</g>'

# ---------- signs beside the arrow
def badge(c=None): return layer((dot(23.5, 23.5, 5.5), c or LEAF))
def plus(): return arrow(True) + badge() + fill(rect(20, 23, 7, 1) + rect(23, 20, 1, 7), SIGN)
def link(): return arrow(True) + badge() + fill(rect(20, 23, 6, 1), SIGN) + stroke(free('M 24 20.8 L 26.7 23.5 L 24 26.2'), 1.1, SIGN)
def ask(): return arrow(True) + badge() + stroke(free('M 21.7 22.1 C 21.7 19.6 25.4 19.6 25.4 22 C 25.4 23.4 23.5 23.4 23.5 24.7'), 1.3, SIGN) + fill(dot(23.5, 26.7, .8), SIGN)
def nodrop(): return arrow(True) + badge(RED) + fill(rect(20, 23, 7, 1.4), PALE)
def menu(): return arrow(True) + layer((rect(18, 17, 10, 12, 1.2), BODY)) + fill(rect(20, 19, 6, 2), LEAF) + fill(rect(20, 23, 6, 1) + rect(20, 26, 6, 1))

# ---------- waiting: two leaves turn around the stone
def blade(x, y, r, thick, start, long=138):
    """a leaf bent along a circle: pointed at both ends, thickest a little before the middle"""
    out, back = [], []
    for j in range(25):
        u = j / 24; a = math.radians(start + long * u); h = thick / 2 * math.sin(math.pi * u ** .8)
        for l, v in ((out, r + h), (back, r - h)): l.append(f'{n((x + v * math.cos(a)) * K)} {n((y + v * math.sin(a)) * K)}')
    return 'M' + 'L'.join(out + back[::-1]) + 'Z'
def leaves(x, y, r, thick, stone, i, of):
    a = 360 * i / of - 90; s = stone
    return layer((blade(x, y, r, thick, a), LEAF), (blade(x, y, r, thick, a + 180), BODY)) + (layer((dot(x, y, s), SEED)) + fill(dot(x - s * .3, y - s * .34, s * .3), STONE[0]) if s else '')
def turning(i, of): return leaves(16, 16, 8, 4.6, 2.8, i, of)
def beside(i, of): return arrow() + leaves(24, 24, 5, 3.4, 0, i, of)      # no room for the stone
def pair(i, of): return layer(*[(blade(16, 16, 8, 4.6, 180 * i / of - 90 + k), BODY) for k in (0, 180)])      # both alike: half a turn brings them back
def paired(i, of): return arrow() + layer(*[(blade(24, 24, 5, 3.4, 180 * i / of - 90 + k), BODY) for k in (0, 180)])
def wait(i=0): f, of, _ = SETS[NOW][3]; return f(i, of)
def progress(i=0): f, of, _ = SETS[NOW][4]; return f(i, of)

# ---------- hands
CUFF = lambda: layer((rect(13, 23, 10, 3, .6), LEAF))
def lines(top, *xs): return fill(''.join(rect(x, y, LINE / K, top - y) for x, y in xs))
def hand():
    p = poly((12, 5, 1.5), (15, 5, 1.5), (15, 10), (18, 10, 1), (18, 11), (21, 11, 1), (21, 12), (24, 12, 1.4), (24, 19, 2), (22, 23, 1), (13, 23, 1), (8, 17, 1), (8, 14, 1.4), (10, 14, .8), (12, 16.4))
    return CUFF() + layer((p, BODY)) + lines(15, (15, 10), (18, 11), (21, 12))
def openhand():
    p = poly((11, 8, 1.4), (14, 8, 1.2), (14, 7), (14, 6, 1.4), (17, 6, 1.4), (17, 7, 0), (20, 7, 1.4), (20, 9), (23, 9, 1.4), (23, 18, 3), (21, 23, 1), (13, 23, 1), (7, 16, 1), (7, 13.6, 1.3), (9, 13.6, .8), (11, 15.6))
    return CUFF() + layer((p, BODY)) + lines(14, (14, 8), (17, 7), (20, 9))
def fist():
    p = poly((11, 11, 1.4), (14, 11, .8), (14, 10, 1), (17, 10, 1), (20, 10, 1), (20, 11, .8), (23, 11, 1.4), (23, 18, 3), (21, 23, 1), (13, 23, 1), (9, 18.4, 1), (9, 15, 1.2), (11, 14.4))
    return CUFF() + layer((p, BODY)) + lines(15, (14, 10.4), (17, 10.4), (20, 11))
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
def forbidden(): return layer((dot(16, 16, 9.5), RED)) + fill(rect(10, 14, 12, 4, .6), PALE)
def lens(more):
    s = layer((poly((20, 18), (26, 24, 1), (24, 26, 1), (18, 20)), LEAF)) + layer((dot(14, 14, 7), BODY)) + fill(rect(11, 13, 6, 2))
    return s + (fill(rect(13, 11, 2, 6)) if more else '')
def pen_():
    return (layer((poly((5, 27), (7, 21), (20, 8), (24, 12), (11, 25)), BODY), (poly((20, 8), (22, 6, 1), (26, 10, 1), (24, 12)), LEAF)) + fill(poly((5, 27), (6, 24), (8, 26))) + stroke(free('M 20 8 L 24 12'), max(.8, LINE / K * .8)))
def dropper():
    return (layer((poly((5, 27), (6, 23), (15, 14), (18, 17), (9, 26)), BODY)) + layer((poly((18, 11), (22, 7, 2.4), (25, 10, 2.4), (21, 14)), LEAF)) + layer((poly((14, 11), (16, 9, .8), (23, 16, .8), (21, 18)), BODY)))
def skull():
    s = layer((dot(16, 14, 8), BODY), (rect(12, 19, 8, 6, 1), BODY)) + fill(dot(12.8, 14.5, 2.1) + dot(19.2, 14.5, 2.1)) + fill(poly((16, 17), (17, 19), (15, 19), snap=False))
    return s + fill(rect(14, 22, 1, 3) + rect(17, 22, 1, 3))
def ex(): return layer((poly((8, 11), (11, 8), (16, 13), (21, 8), (24, 11), (19, 16), (24, 21), (21, 24), (16, 19), (11, 24), (8, 21), (13, 16)), RED))

# name: drawing, the pixel that points, other names
MID = (16, 16)
SET = {
 'default': (arrow, (4, 4), 'left_ptr arrow top_left_arrow wayland-cursor dnd-ask'),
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
# ---------- those that bring something along. Each is drawn around a middle, in any size; what stands straight keeps to whole pixels
def head(): return layer((poly((4, 4), (4, 18, .6), (8, 14), (14, 14, .6)), BODY))      # the arrow without a stem: its friend sits there
def ring(x, y, r, i, of, back=0): a = math.radians(360 * i / of - 90 - back); return x + r * math.cos(a), y + r * math.sin(a), 360 * i / of - back      # a place on a circle, and which way one faces who walks it

HONEY, WING = '#ffc734', '#ffffff'
def bee(x, y, s=1, up=True):
    """from the side, flying to the right: two wings, a sting, a dark head with an eye, and stripes"""
    wings = layer(*[(oval(x + a * s, y + b * s, 1.7 * s, (2.2 if up else 1.3) * s), WING) for a, b in (((-1.9, -3.5), (1, -3.7)) if up else ((-2.6, -2.9), (.4, -3.1)))])
    ends = layer((poly((x - 3.4 * s, y - .9 * s), (x - 5 * s, y + .1 * s), (x - 3.4 * s, y + 1 * s), snap=False), INK), (dot(x + 2.5 * s, y, 2 * s), INK))
    body = layer((rect(x - 3.8 * s, y - 2.5 * s, 6 * s, 5 * s, 2.3 * s), HONEY))
    return wings + ends + body + fill(rect(x - 2.2 * s, y - 2.5 * s, 1.1 * s, 5 * s) + rect(x - .1 * s, y - 2.5 * s, 1.1 * s, 5 * s)) + fill(rect(x + 2.9 * s, y - 1 * s, s, s), PALE)
def beed(): return head() + bee(12.4, 21.6, 1.1)
def buzzing(i, of): x, y, _ = ring(15.6, 17.4, 2.8, i, of); return bee(x, y, 1.8, i % 2 == 0)
def buzzed(i, of): x, y, _ = ring(21.6, 23.2, 2.2, i, of); return head() + bee(x, y, 1.1, i % 2 == 0)

VIOLET, ROSE = '#a488f2', '#f79cc4'
def butterfly(x, y, s=1, open_=1):
    """from above: two large wings and two small ones, which fold towards the body"""
    W = lambda k, *pts: poly(*[(x + k * a * s * open_, y + b * s, r * s * min(1, open_ + .25)) for a, b, r in pts], snap=False)
    wings = layer(*[(W(k, (.2, .4, 0), (4.3, 1.3, 1.5), (3.3, 4.7, 1.5), (.2, 3, 0)), ROSE) for k in (-1, 1)]) + layer(*[(W(k, (.2, -2.7, 0), (4.5, -4.8, 2), (5.7, -.9, 1.9), (.2, 1, 0)), VIOLET) for k in (-1, 1)])
    feelers = stroke(''.join(f'M{n(x * K)} {n((y - 3 * s) * K)}L{n((x + k * 1.8 * s) * K)} {n((y - 5.6 * s) * K)}' for k in (-1, 1)), .75 * s)
    return feelers + wings + fill(rect(x - .5 * s, y - 3.6 * s, s, 7.8 * s, .5 * s))
def flown(): return head() + butterfly(12.6, 21.4, .96)
FOLD = (1, .82, .55, .3, .55, .82)
def fluttering(i, of): return butterfly(16, 17 - (.8, .4, 0, -.4, 0, .4)[i % 6], 1.9, FOLD[i % 6])
def fluttered(i, of): return head() + butterfly(21.4, 23 - (.6, .3, 0, -.3, 0, .3)[i % 6], .96, FOLD[i % 6])

LADY = '#e5463c'
def ladybird(x, y, s=1):
    """from above, walking upwards: a dark head with two pale cheeks, a red back with a line down the middle and four spots"""
    back = layer((dot(x, y - 2.9 * s, 2.1 * s), INK)) + layer((dot(x, y + .5 * s, 3.6 * s), LADY)) + fill(rect(x - .5 * s, y - 3.1 * s, s, 7.2 * s))
    spots = ''.join(rect(x + a * s, y + b * s, 1.3 * s, 1.3 * s, .65 * s) for a, b in ((-2.6, -1.3), (1.3, -1.3), (-2.2, 1.6), (.9, 1.6)))
    return back + fill(spots) + fill(''.join(dot(x + k * 1.25 * s, y - 3.7 * s, .7 * s) for k in (-1, 1)), PALE)
def crawled(): return head() + ladybird(12.5, 21.4, 1.15)
def walking(i, of): x, y, a = ring(16, 16, 3.6, i, of); return turned(ladybird(x, y, 1.9), a + 90, x, y)
def walked(i, of): x, y, a = ring(22.4, 22.6, 2.4, i, of); return head() + turned(ladybird(x, y, 1.1), a + 90, x, y)

PAD = '#f7a1b6'
def paw(x, y, s=1, toes=4):
    """the print of a cat's paw, toes up"""
    return layer((oval(x, y + 1.5 * s, 2.7 * s, 2.2 * s), PAD), *[(dot(x + a * s, y + b * s, 1.05 * s), PAD) for a, b in ((-3.4, -.5), (-1.2, -2.5), (1.2, -2.5), (3.4, -.5))[:toes]])
def pawed(): return head() + turned(paw(12.6, 21, 1.12), -20, 12.6, 21)
def stepping(i, of): return paw(16, 16.6, 1.9, (4, 0, 1, 2, 3, 4)[i % 6])      # the whole print, then it comes again toe by toe
def stepped(i, of): return head() + (turned(paw(20.6, 24.4, 1), -22, 20.6, 24.4) if i % 2 == 0 else turned(paw(24.6, 20.6, 1), 14, 24.6, 20.6))

RIM, FLESH, PIT = '#b9cf5f', '#f3ea98', '#9a643c'
PEAR = 'M 0 -4.7 C 1.5 -4.7 1.9 -2.7 2.7 -1.2 C 4 .9 3.6 4.5 0 4.5 C -3.6 4.5 -4 .9 -2.7 -1.2 C -1.9 -2.7 -1.5 -4.7 0 -4.7 Z'
def avocado(x, y, s=1):
    """half an avocado, the narrow end up: the green under the skin, the flesh, the stone"""
    return layer((at(PEAR, x, y, s), RIM)) + fill(at(PEAR, x, y + .15 * s, s * .72), FLESH) + fill(dot(x, y + 1.3 * s, 1.6 * s), PIT) + fill(dot(x - .5 * s, y + .8 * s, .5 * s), '#c89468')
def halved(): return head() + turned(avocado(12.6, 20.8, 1.12), -28, 12.6, 20.8)
def rolling(i, of): return turned(avocado(16, 16, 1.9), 360 * i / of, 16, 16.6)
def rolled(i, of): return head() + turned(avocado(22.6, 22.6, 1.12), 360 * i / of, 22.6, 23)

ICE = '#e8f6ff'
def flake(x, y, r, a=0):
    """six arms, the long ones with two twigs each; the upright arm stands on whole pixels. A small one lies on a dark disc, or its line would swallow it on a bright ground"""
    w = max(1, q(r / 5.5)) / K / 2; x = snug(x - w) + w; d = ''
    def bar(x0, y0, x1, y1):
        l = math.hypot(x1 - x0, y1 - y0); u, v = (y0 - y1) / l * w, (x1 - x0) / l * w; return 'M' + 'L'.join(f'{n((p + e) * K)} {n((t + f) * K)}' for p, t, e, f in ((x0, y0, u, v), (x1, y1, u, v), (x1, y1, -u, -v), (x0, y0, -u, -v))) + 'Z'
    for k in range(6):
        t = math.radians(a + 60 * k - 90); c, s_ = math.cos(t), math.sin(t); d += bar(x, y, x + r * c, y + r * s_)
        if r > 6:
            for e in (-1, 1): g = t + e * math.radians(55); d += bar(x + .58 * r * c, y + .58 * r * s_, x + .58 * r * c + .3 * r * math.cos(g), y + .58 * r * s_ + .3 * r * math.sin(g))
    return layer((d, ICE)) if r > 6 else fill(dot(x, y, r + 1.5)) + fill(d, ICE)
def frosted(): return head() + flake(12.6, 21.2, 4.2)
def drifting(i, of): return flake(16, 16, 9.4, 60 * i / of)
def drifted(i, of): return head() + flake(23, 23, 4.6, 60 * i / of)

FIN, FIRE, GLOW, PORT = '#ea5543', '#ff9a2b', '#ffe483', '#58a9ec'
HULL = 'M 0 0 C 1.7 1.7 3.1 4.1 3.1 7.2 L 3.1 12 C 3.1 13.2 2.7 14.1 2.2 14.8 L -2.2 14.8 C -2.7 14.1 -3.1 13.2 -3.1 12 L -3.1 7.2 C -3.1 4.1 -1.7 1.7 0 0 Z'
CONE = 'M 0 0 C 1.4 1.4 2.4 3 2.85 4.7 L -2.85 4.7 C -2.4 3 -1.4 1.4 0 0 Z'
def rocket(x, y, s=1, burn=1):
    """its nose at x y, flying upwards: fins, a flame, the hull with a red nose and a window"""
    fins = layer(*[(at(f'M {k * 2.6} 9.6 L {k * 5.6} 13.8 L {k * 5.3} 16 L {k * 2.4} 14 Z', x, y, s), FIN) for k in (-1, 1)])
    fire = layer((at(f'M -1.9 14.4 L 0 {14.6 + 4.4 * burn} L 1.9 14.4 Z', x, y, s), FIRE)) + fill(at(f'M -.9 14.6 L 0 {14.8 + 2.2 * burn} L .9 14.6 Z', x, y, s), GLOW)
    return fins + fire + layer((at(HULL, x, y, s), BODY)) + fill(at(CONE, x, y, s), FIN) + fill(dot(x, y + 8.2 * s, 1.55 * s), PORT)
def launched(burn=1): return turned(rocket(4, 4, .88, burn), -45, 4, 4)      # its nose is the tip
def orbiting(i, of): x, y, a = ring(16, 16, 3.4, i, of); return turned(rocket(x, y - 7, .8, (1, .6)[i % 2]), a + 90, x, y)
def burning(i, of): return launched((1, 1.3, .75, 1.15)[i % 4])

SHEET, SHADOW, CREASE = '#ffffff', '#e2eaf3', '#b3c2d4'
def plane(x, y, s=1):
    """a paper plane, its nose at x y, flying up and to the left: two wings and the fold between them"""
    P = lambda *pts: poly(*[(x + a * s, y + b * s, .5 * s) for a, b in pts], snap=False)
    return layer((P((0, 0), (17.4, 5.2), (10, 8.4)), SHEET), (P((0, 0), (8.4, 10), (5.2, 17.4)), SHADOW), (P((0, 0), (10, 8.4), (11.8, 11.8), (8.4, 10)), CREASE))
def folded(): return plane(4, 4, .86)      # its nose is the tip
def looping(i, of): x, y, a = ring(16, 16, 4.6, i, of); return turned(plane(x - 4.9, y - 4.9, .8), a - 135, x, y)
def gliding(i, of): return ''.join(layer((dot(15.2 + 3.1 * (k + i / of), 15.2 + 3.1 * (k + i / of), 1.05 - .12 * k), BODY)) for k in (3, 2, 1, 0)) + folded()

# ---------- the sets. name: what it is called, a few words (also in Danish and Turkish), its arrow, the one that waits and the one beside the arrow (how many pictures, how long each stays)
SETS = {
 'avela': ('Avela', ('Cream pointers with a leaf in your colour', 'Cremefarvede markører med et blad i din farve', 'Senin renginde yapraklı, krem imleçler'), leafed, (turning, 24, 40), (beside, 24, 40)),
 'black': ('Black', ('Black pointers with a fine white edge', 'Sorte markører med en fin hvid kant', 'İnce beyaz kenarlı siyah imleçler'), plain, (pair, 12, 40), (paired, 12, 40)),
 'white': ('White', ('White pointers with a fine black edge', 'Hvide markører med en fin sort kant', 'İnce siyah kenarlı beyaz imleçler'), plain, (pair, 12, 40), (paired, 12, 40)),
 'glass': ('Glass', ('Pointers of clear glass with a bright edge', 'Markører af klart glas med en lys kant', 'Parlak kenarlı, saydam cam imleçler'), plain, (pair, 12, 40), (paired, 12, 40)),
 'bee': ('Bee', ('An arrow with a bee at its tail', 'En pil med en bi ved halen', 'Kuyruğunda arı olan bir ok'), beed, (buzzing, 12, 70), (buzzed, 12, 70)),
 'butterfly': ('Butterfly', ('An arrow with a butterfly at its tail', 'En pil med en sommerfugl ved halen', 'Kuyruğunda kelebek olan bir ok'), flown, (fluttering, 6, 85), (fluttered, 6, 85)),
 'ladybird': ('Ladybird', ('An arrow with a ladybird at its tail', 'En pil med en mariehøne ved halen', 'Kuyruğunda uğur böceği olan bir ok'), crawled, (walking, 12, 80), (walked, 12, 80)),
 'paw': ('Paw', ('An arrow that leaves the prints of a cat', 'En pil, der sætter kattepoter', 'Kedi patisi izi bırakan bir ok'), pawed, (stepping, 6, 140), (stepped, 2, 320)),
 'avocado': ('Avocado', ('An arrow with half an avocado', 'En pil med en halv avocado', 'Yarım avokadolu bir ok'), halved, (rolling, 12, 70), (rolled, 12, 70)),
 'rocket': ('Rocket', ('A rocket that points with its nose', 'En raket, der peger med næsen', 'Burnuyla gösteren bir roket'), launched, (orbiting, 12, 70), (burning, 4, 90)),
 'snow': ('Snowflake', ('An arrow with a snowflake at its tail', 'En pil med et snefnug ved halen', 'Kuyruğunda kar tanesi olan bir ok'), frosted, (drifting, 12, 60), (drifted, 12, 60)),
 'plane': ('Paper plane', ('A paper plane that points with its nose', 'Et papirfly, der peger med næsen', 'Burnuyla gösteren kâğıt bir uçak'), folded, (looping, 12, 70), (gliding, 4, 90)),
}
# what each is made of: body, outline, its colour, the one for no, how dark its shadow is
LOOKS = {'avela': (CREAM[0], DARK, '#9cb44a', BRICK[1], 0), 'black': ('#141416', '#ffffff', '#77777c', BRICK[1], .3), 'white': ('#ffffff', '#141416', '#a2a2a8', BRICK[1], .3), 'glass': ('#ffffff', '#fdfeff', '#eef2f7', '#ff7566', .26),
 'bee': ('#fff6dc', '#2a2016', '#f5b82e', BRICK[1], 0), 'butterfly': ('#faf6ff', '#2a2140', VIOLET, BRICK[1], 0), 'ladybird': ('#fffaf3', '#241c1b', LADY, LADY, 0), 'paw': ('#fff5ea', '#3a2a24', PAD, BRICK[1], 0),
 'avocado': ('#f7f3cf', '#262f18', '#8fb347', BRICK[1], 0), 'rocket': ('#fafbff', '#1b2136', PORT, FIN, 0), 'snow': ('#f2faff', '#1b2d4b', '#8ccbf2', BRICK[1], 0), 'plane': (SHEET, '#27303c', '#7db9ea', BRICK[1], 0)}
def light(c): return .3 * int(c[1:3], 16) + .59 * int(c[3:5], 16) + .11 * int(c[5:7], 16)
def wear(name, accent=None):
    """the colours of a set; only the first one takes yours"""
    global NOW, BODY, INK, LEAF, RED, SHADE, SIGN, PALE, CLEAR
    NOW = name; BODY, INK, LEAF, RED, SHADE = LOOKS[name]; CLEAR = {BODY: .22, LEAF: .6, RED: .9} if name == 'glass' else {}
    if accent and name == 'avela': LEAF = accent
    dark, PALE = sorted((BODY, INK), key=light); SIGN = dark if light(LEAF) > 105 else PALE
    if CLEAR: SIGN = '#1c1e23'
def moving(name): return SETS[NOW][3 if name == 'wait' else 4][1:] if name in ('wait', 'progress') else (1, 0)      # how many pictures, how long each stays
def folder(name): return 'Avela-cursors' + ('' if name == 'avela' else '-' + name)
def about(name):
    title, (en, da, tr) = SETS[name][:2]
    return f'[Icon Theme]\nName={"Avela" if name == "avela" else "Avela " + title}\nComment={en}\nComment[da]={da}\nComment[tr]={tr}\nInherits=breeze_cursors,Adwaita\n'
def mark():
    """changes when the drawings do"""
    import hashlib
    d = os.path.dirname(os.path.abspath(__file__)); return hashlib.sha256(b''.join(open(f'{d}/{f}', 'rb').read() for f in ('drawn_pointers.py', 'drawn.py'))).hexdigest()[:16]

def sheet(size, names):
    """every picture of one size, drawn at once. Shadows and glass cost the more the larger the sheet is, so those are drawn a row at a time"""
    global K, LINE, PANES
    K = size / 24; LINE = max(1, math.floor(K + .4)); w = math.ceil((36 if SHADE else 32) * K); cells = []; PANES = 0
    for name in names:
        fn, hot, _ = SET[name]; of = moving(name)[0]
        for i in range(of): cells.append((name, fn(i) if of > 1 else fn(), [min(w - 1, int(v * K + 1e-6)) for v in hot]))
    cols = 10; per = cols if SHADE or CLEAR else len(cells); parts = []
    def cell(i, s):
        """each in a frame of its own, so that a shadow never reaches its neighbour"""
        if SHADE: s = f'<use href="#c{i}" filter="url(#soft)"/><g id="c{i}">{s}</g>'
        return f'<svg x="{i % cols * w}" y="{i // cols * w}" width="{w}" height="{w}">{s}</svg>'
    soft = f'<filter id="soft" x="-50%" y="-50%" width="200%" height="200%" color-interpolation-filters="sRGB"><feColorMatrix values="0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 {SHADE} 0"/><feGaussianBlur stdDeviation="{n(.75 * K)}"/><feOffset dx="{n(.3 * K)}" dy="{n(1.1 * K)}"/></filter>' if SHADE else ''
    for at in range(0, len(cells), per):
        some = cells[at:at + per]; W, H = cols * w, -(-len(some) // cols) * w
        svg = f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" stroke-linejoin="round">{soft}' + ''.join(cell(i, s) for i, (_, s, _) in enumerate(some)) + '</svg>'
        a = subprocess.Popen(['rsvg-convert', '--unlimited'], stdin=subprocess.PIPE, stdout=subprocess.PIPE)
        b = subprocess.Popen(['magick', 'png:-', '(', '+clone', '-background', 'black', '-alpha', 'remove', ')', '+swap', '-compose', 'CopyAlpha', '-composite', '-depth', '8', 'BGRA:-'], stdin=a.stdout, stdout=subprocess.PIPE); a.stdout.close()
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
