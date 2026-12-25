"""The mouse pointers of Avela as an Xcursor theme: cream with a dark outline and a leaf in your colour.
usage: drawn_pointers.py <theme folder> [#accent]      needs rsvg-convert and magick
Everything is drawn anew for each size, with straight edges on whole pixels: at 24 one unit of the drawing is one pixel.
A picture is a third larger than its size, as in other themes, so the signs beside the arrow find room."""
import math, os, shutil, struct, subprocess, sys
sys.dont_write_bytecode = True; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from drawn import INK, CREAM, BRICK, STONE
SIZES = (24, 32, 36, 48, 64, 72, 96); FRAMES, DELAY = 24, 40
BODY, RED, SEED = CREAM[0], BRICK[1], STONE[1]
K = 1.0; LINE = 1; LEAF, SIGN = '#9cb44a', INK      # pixels to a unit, the outline in pixels, your colour and what is written on it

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
def dot(x, y, r): x, y, r = x * K, y * K, r * K; return f'M{n(x - r)} {n(y)}a{n(r)} {n(r)} 0 1 0 {n(2 * r)} 0a{n(r)} {n(r)} 0 1 0 {n(-2 * r)} 0Z'
def free(d):
    """a path in units, not put on pixels"""
    out = []
    for w in d.split(): out.append(w if w.isalpha() else n(float(w) * K))
    return ' '.join(out)
def layer(*forms):
    """a slanting edge gets a slightly wider outline than a straight one, or it looks paler"""
    o = ''
    for d, _ in forms:
        if 'a' in d: o += f'<path d="{d}" stroke="{INK}" stroke-width="{n(2.2 * LINE)}"/>'      # round ones evenly
        else: o += f'<path d="{d}" stroke="{INK}" stroke-width="{2 * LINE}"/>' + ''.join(f'<path d="{d}" transform="translate({n(x * LINE)} {n(y * LINE)})" stroke="{INK}" fill="{INK}" stroke-width="{n(.6 * LINE)}"/>' for x in (-.7, .7) for y in (-.7, .7))
    return o + ''.join(f'<path d="{d}" fill="{c}"/>' for d, c in forms)
def fill(d, c=INK): return f'<path d="{d}" fill="{c}"/>'
def stroke(d, w, c=INK): return f'<path d="{d}" fill="none" stroke="{c}" stroke-width="{n(w * K)}" stroke-linecap="round" stroke-linejoin="round"/>'
def turn(pts, a, c=16): s, t = {0: (0, 1), 90: (1, 0), 180: (0, -1), 270: (-1, 0)}[a]; return [(c + (p[0] - c) * t - (p[1] - c) * s, c + (p[0] - c) * s + (p[1] - c) * t, *p[2:]) for p in pts]

# ---------- the arrow; its stem is the leaf
def arrow():
    vein = stroke(free('M 9.8 16.2 L 12 20.6'), .5) if K >= 2 else ''
    leaf = free('M 8.2 13.4 C 6.8 17.2 9.2 20.6 13.2 22.4 C 14.6 18.4 13.4 15 10.8 12.6 Z')
    return layer((leaf, LEAF)) + vein + layer((poly((4, 4), (4, 18, .6), (8, 14), (14, 14, .6)), BODY))
def mirrored(): return f'<g transform="translate({q(32)} 0) scale(-1 1)">{arrow()}</g>'

# ---------- signs beside the arrow
def badge(c=None): return layer((dot(23.5, 23.5, 5.5), c or LEAF))
def plus(): return arrow() + badge() + fill(rect(20, 23, 7, 1) + rect(23, 20, 1, 7), SIGN)
def link(): return arrow() + badge() + fill(rect(20, 23, 6, 1), SIGN) + stroke(free('M 24 20.8 L 26.7 23.5 L 24 26.2'), 1.1, SIGN)
def ask(): return arrow() + badge() + stroke(free('M 21.7 22.1 C 21.7 19.6 25.4 19.6 25.4 22 C 25.4 23.4 23.5 23.4 23.5 24.7'), 1.3, SIGN) + fill(dot(23.5, 26.7, .8), SIGN)
def nodrop(): return arrow() + badge(RED) + fill(rect(20, 23, 7, 1.4), BODY)
def menu(): return arrow() + layer((rect(18, 17, 10, 12, 1.2), BODY)) + fill(rect(20, 19, 6, 2), LEAF) + fill(rect(20, 23, 6, 1) + rect(20, 26, 6, 1))

# ---------- waiting: two leaves turn around the stone
def blade(x, y, r, thick, start, long=138):
    """a leaf bent along a circle: pointed at both ends, thickest a little before the middle"""
    out, back = [], []
    for j in range(25):
        u = j / 24; a = math.radians(start + long * u); h = thick / 2 * math.sin(math.pi * u ** .8)
        for l, v in ((out, r + h), (back, r - h)): l.append(f'{n((x + v * math.cos(a)) * K)} {n((y + v * math.sin(a)) * K)}')
    return 'M' + 'L'.join(out + back[::-1]) + 'Z'
def leaves(x, y, r, thick, stone, i):
    a = 360 * i / FRAMES - 90; s = stone
    return layer((blade(x, y, r, thick, a), LEAF), (blade(x, y, r, thick, a + 180), BODY)) + (layer((dot(x, y, s), SEED)) + fill(dot(x - s * .3, y - s * .34, s * .3), STONE[0]) if s else '')
def wait(i=0): return leaves(16, 16, 8, 4.6, 2.8, i)
def progress(i=0): return arrow() + leaves(24, 24, 5, 3.4, 0, i)      # no room for the stone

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
def fist_no(): return fist() + badge(RED) + fill(rect(20, 23, 7, 1.4), BODY)

# ---------- exact ones: the pixel right and below of 16 is the middle
def beam(): return layer((rect(16, 7, 1, 19), BODY), (rect(13, 6, 7, 1), BODY), (rect(13, 26, 7, 1), BODY))
def lying(): return f'<g transform="translate({2 * q(16) + max(1, q(1))} 0) rotate(90)">{beam()}</g>'
def cross(): return layer((rect(16, 6, 1, 7), BODY), (rect(16, 20, 1, 7), BODY), (rect(6, 16, 7, 1), BODY), (rect(20, 16, 7, 1), BODY)) + layer((rect(16, 16, 1, 1), LEAF))
def cell(): return layer((poly(*[(x, y) for x, y in ((14, 8), (18, 8), (18, 14), (24, 14), (24, 18), (18, 18), (18, 24), (14, 24), (14, 18), (8, 18), (8, 14), (14, 14))]), BODY))

# ---------- sizes and moving; the accent marks the middle or the edge that moves
HEAD = [(5, 16), (10, 11), (10, 15), (16, 15), (16, 17), (10, 17), (10, 21)]
SKEW = [(8, 8), (15, 8), (12.5, 10.5), (17, 15), (15, 17), (10.5, 12.5), (8, 15)]
def flip(pts): return [(32 - p[0], *p[1:]) for p in pts]
def bead(): return layer((dot(16, 16, 2.5), LEAF))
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
def upright(): return layer((free('M 16 17 C 13 20 13.6 23.4 16 26 C 18.4 23.4 19 20 16 17 Z'), LEAF)) + layer((poly((16, 5), (23, 19, .6), (16, 16.5), (9, 19, .6)), BODY))

# ---------- the rest
def forbidden(): return layer((dot(16, 16, 9.5), RED)) + fill(rect(10, 14, 12, 4, .6), BODY)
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
def colours(accent):
    global LEAF, SIGN
    LEAF = accent; r, g, b = (int(accent[i:i + 2], 16) for i in (1, 3, 5)); SIGN = INK if .3 * r + .59 * g + .11 * b > 105 else BODY
def sheet(size):
    """every picture of one size, drawn at once: name -> [(width, x, y, delay, pixels)]"""
    global K, LINE
    K = size / 24; LINE = max(1, math.floor(K + .4)); w = math.ceil(32 * K); cells = []
    for name, (fn, hot, _) in SET.items():
        for i in range(FRAMES if fn in (wait, progress) else 1): cells.append((name, fn(i) if fn in (wait, progress) else fn(), [min(w - 1, int(v * K + 1e-6)) for v in hot]))
    cols = 10; rows = -(-len(cells) // cols); W, H = cols * w, rows * w
    svg = f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" stroke-linejoin="round">' + ''.join(f'<g transform="translate({i % cols * w} {i // cols * w})">{s}</g>' for i, (_, s, _) in enumerate(cells)) + '</svg>'
    a = subprocess.Popen(['rsvg-convert', '--unlimited'], stdin=subprocess.PIPE, stdout=subprocess.PIPE)
    b = subprocess.Popen(['magick', 'png:-', '(', '+clone', '-background', 'black', '-alpha', 'remove', ')', '+swap', '-compose', 'CopyAlpha', '-composite', '-depth', '8', 'BGRA:-'], stdin=a.stdout, stdout=subprocess.PIPE); a.stdout.close()
    a.stdin.write(svg.encode()); a.stdin.close(); return cells, w, W, H, a, b
def build(folder):
    new = folder + '.new'; shutil.rmtree(new, ignore_errors=True); os.makedirs(new + '/cursors')
    pics = {k: [] for k in SET}; todo = [(s, sheet(s)) for s in SIZES]
    for size, (cells, w, W, H, a, b) in todo:
        px = b.stdout.read()
        if a.wait() or b.wait() or len(px) != W * H * 4: sys.exit('the pointers could not be drawn')
        for i, (name, _, hot) in enumerate(cells):
            o = (i // 10 * w * W + i % 10 * w) * 4
            pics[name].append((size, w, *hot, DELAY if name in ('wait', 'progress') else 0, b''.join(px[o + y * W * 4:o + (y * W + w) * 4] for y in range(w))))
    for name, all_ in pics.items():      # the format of libXcursor: a head, a list of what is inside, the pictures
        pos = 16 + 12 * len(all_); toc = body = b''
        for size, w, x, y, delay, data in all_:
            toc += struct.pack('<III', 0xfffd0002, size, pos + len(body)); body += struct.pack('<9I', 36, 0xfffd0002, size, 1, w, w, x, y, delay) + data
        with open(f'{new}/cursors/{name}', 'wb') as f: f.write(b'Xcur' + struct.pack('<III', 16, 0x10000, len(all_)) + toc + body)
        for x in SET[name][2].split(): os.symlink(name, f'{new}/cursors/{x}')
    with open(new + '/index.theme', 'w') as f: f.write('[Icon Theme]\nName=Avela\nComment=Cream pointers with a leaf in your colour\nComment[da]=Cremefarvede markører med et blad i din farve\nComment[tr]=Senin renginde yapraklı, krem imleçler\nInherits=breeze_cursors,Adwaita\n')
    old = folder + '.old'; shutil.rmtree(old, ignore_errors=True)
    if os.path.isdir(folder): os.rename(folder, old)
    os.rename(new, folder); shutil.rmtree(old, ignore_errors=True)
if __name__ == '__main__':
    if len(sys.argv) < 2 or not sys.argv[1].strip('/'): sys.exit(__doc__)
    if len(sys.argv) > 2: colours(sys.argv[2])
    build(os.path.abspath(sys.argv[1])); print(len(SET), 'pointers,', sum(len(v[2].split()) for v in SET.values()), 'other names')
