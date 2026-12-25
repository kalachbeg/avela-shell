"""Pointers on a 32 grid: dark outline, light fill, a thin cream rim so they read on any ground.
usage: drawn_pointers.py <output folder>; writes SVG, PNG at 24/32/48/64, hotspots.json and, if xcursorgen is there, an X cursor theme."""
import os, sys, json, shutil, subprocess
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from drawn import *

RIM = ('<defs><filter id="rim" x="-20%" y="-20%" width="140%" height="140%"><feMorphology in="SourceAlpha" operator="dilate" radius=".7" result="d"/>'
       f'<feGaussianBlur in="d" stdDeviation=".22" result="b"/><feFlood flood-color="{CREAM[0]}"/><feComposite operator="in" in2="b"/>'
       '<feMerge><feMergeNode/><feMergeNode in="SourceGraphic"/></feMerge></filter></defs>')
ARROW = rpoly([(5, 3.2, 1.2), (5, 24.6, 1.6), (10.4, 20, 1), (14.2, 28, 1.8), (19, 25.8, 1.8), (15.2, 18, 1), (22.6, 18, 1.8)], 1.5)
def arrow(): return form(ARROW, GREEN, s=5, l=3) + glint('M7.4 8v10', GREEN[0], .9, 1.1)
def hand():
    pts = [(10.6, 17.5), (10.6, 11), (10.7, 5.6), (13.4, 3.2), (16.1, 5.6), (16.2, 11.6), (18.6, 11), (20.6, 12.6), (22.6, 12.2), (24.4, 14),
           (26.2, 14.2), (27.4, 16.6), (27.2, 21), (25.4, 25), (22, 27), (14.6, 27), (10.6, 25.4), (7.2, 22), (5, 19), (5.4, 16.6), (7.6, 16.6)]
    return (form(smooth(pts, True, .9), CREAM, line('M16.2 12v4.4M20.4 13.4v3.2M24.2 14.8v2.4', 1.2), s=7, l=0) +
            form(rrect(10.2, 25.2, 14.2, 5.2, 2.2), GREEN, s=3, l=0))
def busy(turn=0):
    s = at(avocado, 3.2, 4.6, .225, 0, 'sleep', False, None, False, 3.2)
    for i, r in enumerate((2.5, 2.0, 1.5)):
        a = math.radians(-78 + turn - i * 36 * 0 + i * 36)
        s += f'<circle cx="{f(16 + 13 * math.cos(a))}" cy="{f(16 + 13 * math.sin(a))}" r="{r}" fill="{GREEN[0]}" stroke="{INK}" stroke-width="1.6"/>'
    return s
def text():
    d = 'M11 4.5c3 0 5 1 5 3.5c0-2.500 2-3.500 5-3.500M16 8v16M11 27.500c3 0 5-1 5-3.500c0 2.500 2 3.500 5 3.500M13.200 16h5.600'
    return line(d, 5.2) + line(d, 2, CREAM[1])
def progress(turn=0):
    s = g(arrow(), 'translate(-2 -1) scale(.82)')
    s += at(avocado, 14.2, 13.6, .17, 0, 'sleep', False, None, False, 3.6)
    return s
def cross():
    d = 'M16 4v9M16 19v9M4 16h9M19 16h9'
    return line(d, 5.2) + line(d, 2, CREAM[1]) + f'<circle cx="16" cy="16" r="1.5" fill="{TERRA[1]}" stroke="{INK}" stroke-width="1.2"/>'
def forbidden():
    return form(ell(16, 16, 11.5), BRICK, s=4, l=2) + line('M9 16h14', 6.2) + line('M9 16h14', 3.4, CREAM[1])
def grab():
    pts = [(8, 18), (8, 12.4), (10, 10.6), (12.2, 12), (12.6, 9.4), (15, 8.4), (16.8, 10.2), (18.6, 9.2), (21, 10.2), (21.6, 12.4), (23.6, 12.2), (25.4, 14.4), (25.6, 20), (24, 25), (21, 27), (14, 27), (10.4, 25), (8, 21.6)]
    return form(smooth(pts, True, .9), CREAM, line('M12.6 12.4v3.6M16.8 11v5M21.2 12.6v3.6', 1.2), s=7, l=0) + form(rrect(10.2, 25.2, 14.2, 5.2, 2.2), GREEN, s=3, l=0)

SET = {'default': (arrow, (4, 2), 'left_ptr arrow top_left_arrow'), 'pointer': (hand, (13, 2), 'hand2 hand1 pointing_hand hand'),
       'wait': (busy, (16, 16), 'watch'), 'text': (text, (16, 16), 'xterm ibeam'), 'progress': (progress, (3, 2), 'left_ptr_watch half-busy'),
       'crosshair': (cross, (16, 16), 'cross tcross'), 'not-allowed': (forbidden, (16, 16), 'crossed_circle forbidden no-drop circle'),
       'grabbing': (grab, (16, 12), 'closedhand dnd-move move grab openhand fleur all-scroll')}
SIZES = (24, 32, 48, 64)
def draw(fn, *a):
    Pen.k = 7 / 2.1; s = fn(*a); Pen.k = 1
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32" width="32" height="32">{RIM}<g filter="url(#rim)">{s}</g></svg>\n'
if __name__ == '__main__':
    if len(sys.argv) < 2: sys.exit(__doc__)
    OUT = os.path.abspath(sys.argv[1]) + '/pointers'
    shutil.rmtree(OUT, ignore_errors=True); os.makedirs(OUT + '/png'); os.makedirs(OUT + '/svg'); hot = {}; jobs = []
    for k, (fn, h, _) in SET.items():
        frames = [draw(fn, t) for t in range(0, 360, 30)] if k in ('wait',) else [draw(fn)]
        open(f'{OUT}/svg/{k}.svg', 'w').write(frames[0]); hot[k] = {str(s): [round(h[0] * s / 32), round(h[1] * s / 32)] for s in SIZES}
        for i, fr in enumerate(frames):
            n = k if len(frames) == 1 else f'{k}-{i:02d}'
            if i: open(f'{OUT}/svg/{n}.svg', 'w').write(fr)
            for s in SIZES: jobs.append(subprocess.Popen(['rsvg-convert', '-w', str(s), '-h', str(s), f'{OUT}/svg/{k if not i else n}.svg', '-o', f'{OUT}/png/{n if len(frames) > 1 else k}-{s}.png']))
        hot[k]['frames'] = len(frames)
    [j.wait() for j in jobs]
    json.dump(hot, open(OUT + '/hotspots.json', 'w'), indent=1)
    if shutil.which('xcursorgen'):
        C = OUT + '/Avela-Drawn-cursors'; os.makedirs(C + '/cursors')
        for k, (fn, h, al) in SET.items():
            n = hot[k]['frames']; cfg = ''
            for s in SIZES:
                for i in range(n):
                    cfg += f'{s} {hot[k][str(s)][0]} {hot[k][str(s)][1]} {OUT}/png/{k if n == 1 else "%s-%02d" % (k, i)}-{s}.png' + (' 80' if n > 1 else '') + '\n'
            open(OUT + '/x.cfg', 'w').write(cfg); subprocess.run(['xcursorgen', OUT + '/x.cfg', f'{C}/cursors/{k}'])
            for x in al.split(): os.symlink(k, f'{C}/cursors/{x}')
        os.remove(OUT + '/x.cfg')
        open(C + '/index.theme', 'w').write('[Icon Theme]\nName=Avela Drawn\nComment=Hand-drawn pointers\n')
    print(hot['default'], len(SET), 'pointers')
