"""Small things that sit in front of folders, on pages and inside program icons. Each is drawn round its own
origin in a box of about 100 and placed with at(); the pen keeps the line weight even at any scale."""
from drawn import *

def sheet(w=84, h=104, lines=4, tones=PAPER, fold=True):
    x, y = -w / 2, -h / 2; c = 22 if fold else 0
    d = rpoly([(x, y), (x + w - c, y, 3), (x + w, y + c, 3), (x + w, y + h), (x, y + h)], 8) if fold else rrect(x, y, w, h, 8)
    s = form(d, tones, s=7, l=0)
    if fold: s += form(rpoly([(x + w - c, y, 2), (x + w, y + c, 2), (x + w - c, y + c, 7)], 4), T(tones[1], tones[2], tones[2]), s=3, l=0, w=D(), heavy=False)
    for i in range(lines):
        yy = y + 30 + i * 17; s += line(f'M{f(x + 14)} {f(yy)}h{f(w - 28 - (22 if i == lines - 1 else 0))}', D(), TXT)
    return s
def pencil(L=96):
    return (form(rrect(-11, -L / 2, 22, L - 22, 3), OCHRE, fill(f'M-3.5 {-L}h7v{2 * L}h-7z', OCHRE[0], .7), s=6, l=0) +
            form(rpoly([(-11, L / 2 - 24, 2), (11, L / 2 - 24, 2), (0, L / 2 + 4, 3)], 3), KRAFT, fill(f'M-5 {L / 2 - 8}h10l-5 13z', INK), s=4, l=0) +
            form(rrect(-11, -L / 2 - 16, 22, 20, 6), TERRA, fill(rrect(-14, -L / 2 - 1, 28, 7, 1), METAL[1]), s=5, l=0))
def picture(w=104, h=84):
    x, y = -w / 2, -h / 2; i = uid()
    scene = (fill(rrect(x + 10, y + 10, w - 20, h - 20, 3), '#dfe6b4') + fill(ell(x + w * .68, y + h * .36, 10), OCHRE[1]) +
             fill(smooth([(x, y + h * .78), (x + w * .28, y + h * .5), (x + w * .5, y + h * .68), (x + w * .74, y + h * .56), (x + w, y + h * .76), (x + w, y + h), (x, y + h)]), DGREEN[0]) +
             fill(smooth([(x, y + h * .9), (x + w * .3, y + h * .72), (x + w * .6, y + h * .84), (x + w, y + h * .8), (x + w, y + h), (x, y + h)]), DGREEN[1]))
    return (form(rrect(x, y, w, h, 9), WOOD, f'<clipPath id="{i}"><path d="{rrect(x + 10, y + 10, w - 20, h - 20, 3)}"/></clipPath><g clip-path="url(#{i})">{scene}</g>', s=6, l=4) +
            line(rrect(x + 10, y + 10, w - 20, h - 20, 3), D()))
def vinyl(r=48):
    return (form(ell(0, 0, r), CHAR, line(ell(0, 0, r * .76), Fn(), CHAR[0], .8) + line(ell(0, 0, r * .58), Fn(), CHAR[0], .8) +
                 fill(f'M0 0L{-r} {-r * .5}A{r * 1.1} {r * 1.1} 0 0 1 {-r * .5} {-r}z', '#fff', .13), s=8, l=0) +
            form(ell(0, 0, r * .32), TERRA, s=3, l=2, w=D(), heavy=False) + fill(ell(0, 0, r * .07), INK))
def note(tones=CREAM):
    return (line('M-12 30V-26l40-10v48', 9 / Pen.k + 2 * D() * .9) + form(ell(-24, 31, 15, 12), tones, s=4, l=0, w=D() * 1.1, heavy=False) +
            form(ell(16, 13, 15, 12), tones, s=4, l=0, w=D() * 1.1, heavy=False) + line('M-12 30V-26l40-10v48', 9 / Pen.k, tones[1]))
def badge(glyph, tones=CREAM, r=40):
    return form(ell(0, 0, r), tones, s=6, l=4) + glyph
def arrow_down(c=DGREEN[1]):
    d = rpoly([(-11, -30), (11, -30), (11, 0), (28, 0, 4), (0, 31, 5), (-28, 0, 4), (-11, 0)], 4)
    return form(d, T(GREEN[0], c, DGREEN[2]), s=5, l=3, w=D() * 1.1, heavy=False)
def clapper():
    stripes = ''.join(fill(rpoly([(x, -50), (x + 18, -50), (x + 4, -18), (x - 14, -18)], 1), CREAM[1]) for x in range(-38, 70, 34))
    return (form(rrect(-48, -14, 96, 60, 8), CHAR, fill(rpoly([(-10, 2), (16, 16), (-10, 30)], 5), CREAM[1]), s=7, l=4) +
            at(form(rrect(-48, -46, 96, 26, 6), CHAR, stripes, s=0, l=0), -48, -18, 1, -9).replace('translate(-48 -18)', 'translate(0 0)') )
def monitor(w=100, h=70, screen=''):
    x, y = -w / 2, -h / 2 - 12; i = uid()
    return (form(rpoly([(-10, y + h - 4), (10, y + h - 4), (13, y + h + 18), (-13, y + h + 18)], 3), T(CREAM[1], CREAM[2], '#bfb086'), s=3, l=0) +
            form(rrect(-28, y + h + 14, 56, 12, 6), CREAM, s=4, l=0) + form(rrect(x, y, w, h, 11), CREAM, s=6, l=4) +
            f'<clipPath id="{i}"><path d="{rrect(x + 9, y + 9, w - 18, h - 20, 5)}"/></clipPath>' + fill(rrect(x + 9, y + 9, w - 18, h - 20, 5), NIGHT) +
            f'<g clip-path="url(#{i})">{screen}</g>' + line(rrect(x + 9, y + 9, w - 18, h - 20, 5), D()))
def gearshape(R=46, r=34, n=8, tw=.42):
    pts = []
    for i in range(n):
        a = math.pi / n + i * 2 * math.pi / n; h = math.pi / n
        for da, rad in ((-h * (1 - tw * .2), r), (-h * tw, R), (h * tw, R), (h * (1 - tw * .2), r)):
            pts.append((rad * math.cos(a + da), rad * math.sin(a + da), 4 if rad == R else 3))
    return rpoly(pts)
def gear(tones=GREEN, R=46, hub=CREAM):
    return (form(gearshape(R, R * .74), tones, line(ell(0, 0, R * .56), D(), tones[2], .7), s=6, l=4) + form(ell(0, 0, R * .4), hub, s=4, l=2, w=D() * 1.15, heavy=False) +
            flat(ell(0, 0, R * .14), TERRA[1], w=D()))
def star(tones=OCHRE, R=44):
    pts = [((R if i % 2 == 0 else R * .48) * math.sin(i * math.pi / 5), -(R if i % 2 == 0 else R * .48) * math.cos(i * math.pi / 5), 6 if i % 2 == 0 else 3) for i in range(10)]
    return form(rpoly(pts), tones, s=6, l=4)
def globe(tones=SLATE, r=42):
    land = (fill(smooth([(-30, -20), (-14, -34), (2, -26), (-2, -10), (-16, -2), (-28, -6)]), GREEN[1]) + fill(smooth([(6, 2), (26, -8), (40, 6), (30, 26), (12, 30), (2, 16)]), GREEN[1]) +
            fill(smooth([(-26, 18), (-10, 14), (-6, 30), (-18, 40)]), GREEN[1]))
    return form(ell(0, 0, r), tones, land, s=8, l=5, over=line(f'M{-r} 0h{2 * r}M0 {-r}c-24 26-24 58 0 {2 * r}M0 {-r}c24 26 24 58 0 {2 * r}', Fn(), INK, .35))
def cloud(tones=CREAM):
    d = 'M-30 26a20 20 0 0 1-4-39a26 26 0 0 1 49-9a22 22 0 0 1 17 48z'
    return form(d, tones, s=7, l=4)
def lock(tones=OCHRE):
    return line('M-16 -6v-14a16 16 0 0 1 32 0v14', 8 / Pen.k + 2 * D()) + line('M-16 -6v-14a16 16 0 0 1 32 0v14', 8 / Pen.k, METAL[1]) + form(rrect(-30, -8, 60, 48, 10), tones, fill(ell(0, 12, 6), INK) + fill('M-3 14h6l2 14h-10z', INK), s=6, l=4)
def gamepad(tones=PLUM):
    d = 'M-30 -22h60a22 22 0 0 1 21 16l8 30a14 14 0 0 1-25 10l-10-14h-48l-10 14a14 14 0 0 1-25-10l8-30a22 22 0 0 1 21-16z'
    return form(d, tones, line('M-28 -4v16M-36 4h16', D() * 1.3, CREAM[1]) + dots([(24, 0), (36, 10)], 5.5, CREAM[1]), s=6, l=4)
def book(tones=TERRA):
    return (form(rrect(-34, -44, 68, 88, 7), tones, fill(rrect(-40, -50, 18, 100, 1), tones[2]) + fill(rrect(-8, -26, 30, 20, 3), CREAM[1]), s=6, l=0) + line('M-22 -44v88', D()) +
            fill(rrect(-18, 38, 50, 5, 1), CREAM[1]))
def code(c=CREAM[1]):
    d = 'M-16 -22l-22 22 22 22M16 -22l22 22-22 22M7 -30l-14 60'
    return line(d, 9 + 2 * D()) + line(d, 9, c)
def heart(tones=BRICK):
    return form('M0 36C-52 4 -40 -40 -14 -34C-6 -32 -2 -26 0 -20C2 -26 6 -32 14 -34C40 -40 52 4 0 36z', tones, s=6, l=4)
def envelope(tones=CREAM):
    return form(rrect(-46, -32, 92, 64, 9), tones, line('M-46 -26L0 8L46 -26', D()) + line('M-46 30L-14 0M46 30L14 0', Fn(), INK, .5), s=6, l=4)
def camera(tones=CHAR):
    return (form(rrect(-22, -40, 36, 20, 6), tones, s=3, l=0) + form(rrect(-48, -28, 96, 64, 11), tones, fill(rrect(-60, -32, 120, 16, 1), CREAM[2]), s=7, l=4) +
            form(ell(0, 6, 22), METAL, s=4, l=2, w=D() * 1.2, heavy=False) + form(ell(0, 6, 12), SLATE, glint('M-6 2a8 8 0 0 1 6-6'), s=3, l=0, w=D(), heavy=False) + dots([(34, -12)], 4.5, OCHRE[1]))
def cube(tones=KRAFT):
    return (form(rpoly([(0, -44), (42, -24), (42, 24), (0, 46), (-42, 24), (-42, -24)], 6), tones, fill('M0 -2L44 -26V30L0 50z', tones[2]) + fill('M0 -2L-44 -26L0 -48L44 -26z', tones[0]), s=0, l=0) +
            line('M-42 -24L0 -2L42 -24M0 -2V46', D()))
def people(tones=TERRA):
    return (form('M4 40a26 26 0 0 1 52 0z', SLATE, s=4, l=0) + form(ell(30, -2, 13), CREAM, s=3, l=0) +
            form('M-46 40a32 32 0 0 1 64 0z', tones, s=5, l=3) + form(ell(-14, -10, 17), CREAM, s=4, l=2))
def clock(tones=CREAM, r=42):
    return form(ell(0, 0, r), tones, s=7, l=4) + line(f'M0 {-r * .58}V0L{r * .4} {r * .26}', D() * 1.5) + fill(ell(0, 0, 4.5), TERRA[1])
def bars(tones=None):
    s = ''
    for i, (h, t) in enumerate(((34, SLATE), (58, GREEN), (46, OCHRE))):
        s += form(rrect(-40 + i * 28, 30 - h, 22, h, 5), t, s=4, l=0)
    return s + line('M-48 32h96', D() * 1.2)
def pen_nib():
    return form('M0 -44C18 -20 26 2 14 26H-14C-26 2 -18 -20 0 -44z', METAL, line('M0 -30V8', D()) + fill(ell(0, 10, 5), INK), s=5, l=3) + form(rrect(-16, 26, 32, 16, 4), TERRA, s=3, l=0)
def bolt(tones=OCHRE):
    return form(rpoly([(8, -46), (-28, 6), (-4, 6), (-12, 46), (28, -10), (2, -10)], 4), tones, s=5, l=3)
def text_label(t, c=CREAM[1], size=30):
    return f'<text x="0" y="{size * .36:.1f}" font-family="Noto Sans, sans-serif" font-weight="800" font-size="{size}" text-anchor="middle" fill="{c}">{t}</text>'
