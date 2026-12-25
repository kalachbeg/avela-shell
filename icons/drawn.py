"""Drawing kit of the hand-drawn icon set: palette, pen, three-tone forms, small props, the avocado.
Grid 256. Light comes from the upper left: every form has a light step there, a shade step lower right,
and the outline is a little heavier on the shade side."""
import math, colorsys

# ---------- palette (fixed colours; none of them is in the accent family)
INK = '#2d2a1b'
def T(l, b, s): return (l, b, s)
CREAM = T('#fdf8e6', '#f4ecd0', '#dccf a6'.replace(' ', ''))
PAPER = T('#fffdf2', '#f7f1dc', '#e2d7b4')
GREEN = T('#c3d17c', '#97ad52', '#6c873a')        # matcha
DGREEN = T('#86a045', '#5f7c33', '#435a26')       # leaf
SKIN = T('#8fb347', '#739a36', '#567a2b')
TERRA = T('#e2a47a', '#c67d50', '#9c5a38')
WOOD = T('#c29b68', '#9d7549', '#765433')
KRAFT = T('#e3c595', '#cba56f', '#a88150')
OCHRE = T('#f0cb72', '#dcae4c', '#b4872f')
CHAR = T('#5a5e40', '#3d402c', '#2a2c1e')         # dark screens, vinyl
METAL = T('#d5dabd', '#aeb694', '#858e6e')        # sage grey
SLATE = T('#a9c0c2', '#7d9ea3', '#5b7c82')        # muted blue
PLUM = T('#c9a0b8', '#a8748f', '#83556d')
BRICK = T('#e08e7c', '#c9604f', '#9c4439')
FLESH, FLESH2, RIMC = '#f0e894', '#dcd578', '#c8d166'
STONE = T('#bd8a58', '#96603a', '#784a2a')
FACE, BLUSH, TXT = '#4b351c', '#e8956f', '#a89b6c'
NIGHT = '#262f18'
# accent family: exactly the values the colour engine retints (lightest to deepest)
A0, A1, A2, A3, A4, A5 = '#d3b492', '#c4a27c', '#b28d66', '#a88560', '#86694d', '#5f4a37'
ACC = T(A1, A3, A4); ACC_D = T(A3, A4, A5); ACC_L = T(A0, A1, A2)

# ---------- pen: widths stay even when a prop is drawn scaled
class Pen: k = 1.0; m = 1.0
def W(): return 7 * Pen.m / Pen.k        # silhouette
def D(): return 4.6 * Pen.m / Pen.k      # inner line
def Fn(): return 3 * Pen.m / Pen.k       # fine detail

def f(v):
    s = '%.1f' % v
    return s[:-2] if s.endswith('.0') else s

def at(body_fn, x=0, y=0, k=1.0, rot=0, *a, m=None, **kw):
    """Draw a prop (a function) moved, scaled, turned. m: a lighter pen for very small things (1 = full weight)."""
    old, om = Pen.k, Pen.m; Pen.k = old * k; Pen.m = om if m is None else m
    s = body_fn(*a, **kw) if callable(body_fn) else body_fn
    Pen.k, Pen.m = old, om
    t = f'translate({f(x)} {f(y)})' + (f' rotate({f(rot)})' if rot else '') + (f' scale({f3(k)})' if k != 1 else '')
    return f'<g transform="{t}">{s}</g>'
def f3(v): return ('%.3f' % v).rstrip('0').rstrip('.')

# ---------- paths
def smooth(pts, closed=True, k=1.0):
    n = len(pts)
    gp = (lambda i: pts[i % n]) if closed else (lambda i: pts[max(0, min(n - 1, i))])
    d = f'M{f(pts[0][0])} {f(pts[0][1])}'
    for i in range(n if closed else n - 1):
        p0, p1, p2, p3 = gp(i - 1), gp(i), gp(i + 1), gp(i + 2)
        d += (f'C{f(p1[0] + (p2[0] - p0[0]) / 6 * k)} {f(p1[1] + (p2[1] - p0[1]) / 6 * k)} '
              f'{f(p2[0] - (p3[0] - p1[0]) / 6 * k)} {f(p2[1] - (p3[1] - p1[1]) / 6 * k)} {f(p2[0])} {f(p2[1])}')
    return d + ('z' if closed else '')

def rpoly(pts, r=10, closed=True):
    n = len(pts); d = ''
    for i in range(n):
        p = pts[i]; rr = p[2] if len(p) > 2 else r
        if not closed and i in (0, n - 1):
            d += ('M' if i == 0 else 'L') + f'{f(p[0])} {f(p[1])}'; continue
        a, b = pts[i - 1], pts[(i + 1) % n]
        def toward(q):
            dx, dy = q[0] - p[0], q[1] - p[1]; L = math.hypot(dx, dy) or 1
            t = min(rr, L / 2) / L
            return p[0] + dx * t, p[1] + dy * t
        s, e = toward(a), toward(b)
        d += ('M' if i == 0 else 'L') + f'{f(s[0])} {f(s[1])}Q{f(p[0])} {f(p[1])} {f(e[0])} {f(e[1])}'
    return d + ('z' if closed else '')

def rrect(x, y, w, h, r): return rpoly([(x, y), (x + w, y), (x + w, y + h), (x, y + h)], r)
def ell(cx, cy, rx, ry=None):
    ry = rx if ry is None else ry
    return f'M{f(cx - rx)} {f(cy)}a{f(rx)} {f(ry)} 0 1 0 {f(2 * rx)} 0a{f(rx)} {f(ry)} 0 1 0 {f(-2 * rx)} 0z'

# ---------- marks
_n = [0]
def uid(p='c'):
    _n[0] += 1; return f'{p}{_n[0]}'
def _o(a): return '' if a == 1 else f' opacity="{a}"'
def fill(d, c, a=1, extra=''): return f'<path d="{d}" fill="{c}"{_o(a)}{extra}/>'
def line(d, w=None, c=INK, a=1, cap='round', extra=''):
    return f'<path d="{d}" fill="none" stroke="{c}" stroke-width="{f(W() if w is None else w)}" stroke-linecap="{cap}" stroke-linejoin="round"{_o(a)}{extra}/>'
def g(body, t='', extra=''): return f'<g{" transform=%s" % chr(34) + t + chr(34) if t else ""}{extra}>{body}</g>'

def form(d, tones, inner='', s=9, l=5, w=None, heavy=True, over=''):
    """A solid form in three tones. s: depth of the shade step (lower right), l: of the light step (upper left).
    inner: details clipped inside. heavy: the outline swells on the shade side. over: drawn inside, above the tone steps but under the line."""
    lt, base, sh = tones; w = W() if w is None else w; s /= Pen.k; l /= Pen.k
    i, j = uid(), uid()
    out = ''
    if heavy and w:
        e = 1.5 / Pen.k
        out += f'<path d="{d}" fill="{INK}" stroke="{INK}" stroke-width="{f(w)}" stroke-linejoin="round" transform="translate({f(e)} {f(e * 1.5)})"/>'
    out += f'<clipPath id="{i}"><path d="{d}"/></clipPath><clipPath id="{j}"><path d="{d}" transform="translate({f(-s * .8)} {f(-s)})"/></clipPath>'
    out += fill(d, sh)
    out += (f'<g clip-path="url(#{i})"><path d="{d}" fill="{lt if l else base}" transform="translate({f(-s * .8)} {f(-s)})"/>' +
            (f'<g clip-path="url(#{j})"><path d="{d}" fill="{base}" transform="translate({f(l * .8)} {f(l)})"/></g>' if l else '') + inner + over + '</g>')
    if w: out += line(d, w)
    return out

def flat(d, c, inner='', w=None):
    w = W() if w is None else w
    if not inner: return fill(d, c) + (line(d, w) if w else '')
    i = uid()
    return f'<clipPath id="{i}"><path d="{d}"/></clipPath>' + fill(d, c) + f'<g clip-path="url(#{i})">{inner}</g>' + (line(d, w) if w else '')

def glint(d, c='#fffdf0', a=.85, w=None): return line(d, Fn() * 1.5 if w is None else w, c, a)
def shadow(cx=128, cy=226, rx=92, ry=11): return f'<ellipse cx="{f(cx)}" cy="{f(cy)}" rx="{f(rx)}" ry="{f(ry)}" fill="#14170b" opacity=".2"/>'
def dots(pts, r, c, a=1): return ''.join(f'<circle cx="{f(x)}" cy="{f(y)}" r="{f(r)}" fill="{c}"{_o(a)}/>' for x, y in pts)

def masked(t):
    """Cuts as masks: Qt leaves clip paths out and would show everything that sticks out."""
    import re
    t = re.sub(r'<clipPath id="(\w+)">(.*?)</clipPath>', r'<mask id="\1" maskUnits="userSpaceOnUse" x="-300" y="-300" width="900" height="900"><g fill="#fff">\2</g></mask>', t)
    return t.replace('clip-path="url(', 'mask="url(')
def svg(body, w=256, h=None):
    h = h or w; body = masked(body)
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" width="{w}" height="{h}">{body}</svg>\n'

# ---------- small growth
LEAFD = 'M0 0C-15 -11 -17 -35 0 -52C17 -35 15 -11 0 0z'
def leaf(x, y, k=1.0, rot=0, tones=DGREEN, rib=True):
    """A single leaf, base at (x,y), 52 long at k=1, pointing up before turning."""
    def b():
        s = form(LEAFD, tones, fill('M0 0C15 -11 17 -35 0 -52z', tones[2], .55), s=0, l=0, w=D() * 1.15, heavy=False)
        return s + (line('M0 -5V-40', Fn(), INK, .8) if rib else '')
    return at(b, x, y, k, rot)
def sprout(x, y, k=1.0, rot=0, tones=DGREEN, n=2):
    """Two or three leaves on a short stem."""
    def b():
        s = line('M0 30C-1 16 0 8 0 0', D() * 1.2) + line('M0 30C-1 16 0 8 0 0', D() * .5, tones[1])
        s += leaf(0, 2, .95, -40, tones) + leaf(1, 4, .8, 42, tones)
        if n > 2: s += leaf(0, -2, .9, 2, T(tones[0], tones[0], tones[1]))
        return s
    return at(b, x, y, k, rot)
def pot(x, y, k=1.0, tones=TERRA, plant=True):
    """A little clay pot with a sprout; (x,y) is the middle of its foot."""
    def b():
        s = (sprout(0, -66, 1.0, 0, DGREEN, 3) if plant else '')
        s += form(rpoly([(-24, -40), (24, -40), (18, 0), (-18, 0)], 6), tones, s=7, l=4)
        s += form(rrect(-29, -52, 58, 16, 6), tones, s=5, l=3)
        return s
    return at(b, x, y, k)

# ---------- the avocado
BODY = 'M50 17C54.2 17 56.5 24.3 59.5 29.5 64 37.3 72 47 72 58 72 70 63.5 78 50 78C36.5 78 28 70 28 58 28 47 36 37.3 40.5 29.5 43.5 24.3 45.8 17 50 17z'
def avocado(eyes='sleep', feet=True, mouth='smile', blush=True, face=None, stone=True):
    """The character on a 100 grid (body x18-82, y7-92); draw it through at(avocado, x, y, k).
    eyes: sleep | read | open ; mouth: smile | o | None"""
    o = W(); j = 'stroke-linejoin="round"'; s = ''
    if feet:
        for x in (39.5, 60.5):
            s += f'<ellipse cx="{x}" cy="88.8" rx="6.8" ry="4.2" fill="{SKIN[2]}" stroke="{INK}" stroke-width="{f(o)}"/>'
    e = 1.5 / Pen.k
    s += f'<path d="{BODY}" fill="{INK}" stroke="{INK}" stroke-width="{f(20 + 2 * o)}" {j} transform="translate({f(e * .6)} {f(e)})"/>'
    s += f'<path d="{BODY}" fill="{INK}" stroke="{INK}" stroke-width="{f(20 + 2 * o)}" {j}/>'
    s += f'<path d="{BODY}" fill="{SKIN[2]}" stroke="{SKIN[2]}" stroke-width="20" {j}/>'
    s += f'<path d="{BODY}" fill="{SKIN[1]}" stroke="{SKIN[1]}" stroke-width="15" {j} transform="translate(-1.7 -1.9)"/>'
    s += line('M31 28C27 34 23.5 40 21.5 47', 2.6, SKIN[0], .9)
    s += f'<path d="{BODY}" fill="{FLESH2}" stroke="{RIMC}" stroke-width="8" {j}/>'
    i = uid()
    s += f'<clipPath id="{i}"><path d="{BODY}"/></clipPath><g clip-path="url(#{i})"><path d="{BODY}" fill="{FLESH}" transform="translate(-2.4 -2.8)"/></g>'
    if stone:
        k = uid()
        s += f'<circle cx="51.6" cy="63" r="12.6" fill="{FLESH2}"/>'
        s += (f'<clipPath id="{k}"><circle cx="50" cy="61" r="11.5"/></clipPath><circle cx="50" cy="61" r="11.5" fill="{STONE[2]}"/>'
              f'<g clip-path="url(#{k})"><circle cx="47.6" cy="58.4" r="11.6" fill="{STONE[1]}"/>'
              f'<ellipse cx="45.4" cy="56.2" rx="3.7" ry="2.3" fill="{STONE[0]}" transform="rotate(-38 45.4 56.2)"/></g>'
              f'<circle cx="50" cy="61" r="11.5" fill="none" stroke="{INK}" stroke-width="{f(o * .8)}"/>')
    fw = face or max(1.9, o * .72)
    if eyes == 'sleep': s += line('M39.4 38.9q2.9 3.1 5.8 0M54.8 38.9q2.9 3.1 5.8 0', fw, FACE)
    elif eyes == 'read': s += f'<path d="M39.3 38.6h6a3 3.3 0 0 1-6 0zM54.7 38.6h6a3 3.3 0 0 1-6 0z" fill="{FACE}" stroke="{FACE}" stroke-width=".8" stroke-linejoin="round"/>'
    elif eyes == 'open': s += dots([(42.3, 39.4), (57.7, 39.4)], 2.5, FACE) + dots([(41.5, 38.6), (56.9, 38.6)], .8, '#fff')
    if mouth == 'smile': s += line('M48.2 42.4q1.8 1.7 3.6 0', fw * .9, FACE)
    elif mouth == 'o': s += f'<ellipse cx="50" cy="43.4" rx="1.5" ry="1.8" fill="{FACE}"/>'
    if blush: s += f'<ellipse cx="37.6" cy="44" rx="3.1" ry="2" fill="{BLUSH}" opacity=".6"/><ellipse cx="62.4" cy="44" rx="3.1" ry="2" fill="{BLUSH}" opacity=".6"/>'
    return s
def arm(d, w=6.2): return line(d, w + 2 * W()) + line(d, w, SKIN[1])
def peek(x, y, k=.8, rot=0, eyes='sleep'):
    """The avocado looking over an edge: only the upper half is meant to show; clip or cover the rest."""
    return at(avocado, x - 50 * k, y - 50 * k, k, rot, eyes, False, 'smile')
def zz(x, y, k=1.0, c='#e6ebb0'):
    def b():
        d = 'M0 0h18l-18 22h18'
        return line(d, 5 + W()) + line(d, 5, c)
    return at(b, x, y, k)

# ---------- accent retint, the colour engine's own arithmetic
FAMILY = 'a88560 b28d66 866a4d ad8a65 86694d c4a27c 5f4a37 d3b492 ba9976 d1b08d b08b63 b99773 c3a788 cba781 c0a281'.split()
def rgb(h): h = h.lstrip('#'); return [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
def hx(c): return '#%02x%02x%02x' % tuple(max(0, min(255, round(v * 255))) for v in c)
def retint(text, acc, most=1.75, own=True):
    import re
    h0, l0, s0 = colorsys.rgb_to_hls(*rgb(A0)); h1, l1, s1 = colorsys.rgb_to_hls(*rgb(acc))
    k = min(most, s1 / s0); d = max(-.2, min(.12, (l1 - l0) * .7)) if own else 0
    def fx(m):
        h, l, s = colorsys.rgb_to_hls(*rgb(m.group(0))); return hx(colorsys.hls_to_rgb((h + h1 - h0) % 1, max(.06, min(.94, l + d)), min(1, s * k)))[1:]
    return re.sub('|'.join(FAMILY), fx, text, flags=re.I)
GREEN_ACCENT = '#9cb44a'      # the default the set is shown in
