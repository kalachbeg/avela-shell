#!/usr/bin/env python3
"""Draws flakes.png, the snowflakes for fall.frag. Needed only to change them; takes rsvg-convert and magick.
Four times two crystals: the upper row with fine twigs for the near ones, the lower row with strong arms, which can still be told from a dot when they are small.
Red is the crystal, green its shade, blue where the ice is thick and catches the light."""
import math, os, subprocess
HERE = os.path.dirname(os.path.realpath(__file__)); CELL, R = 128, 54

def arm(twigs, wide, tip=1, plate=()):
    """one of the six, pointing up: twigs as (where on the arm, how long, how wide) on both sides, plates as (where, how large)"""
    l = [(0, 0, 0, -tip, wide)]
    for at, long, w in twigs:
        for side in (-1, 1): l.append((0, -at, side * long * math.sin(math.pi / 3), -at - long * math.cos(math.pi / 3), w))
    return l, [(0, -at, size) for at, size in plate]
def hexagon(x, y, r, turn=0): return ' '.join(f'{x + r * math.sin(math.radians(60 * i + turn)):.3f},{y - r * math.cos(math.radians(60 * i + turn)):.3f}' for i in range(6))

FLAKES = [      # arm, and the plates in the middle: (size, turned, filled)
    # a fern: many twigs, longest below the middle
    (arm([(.2, .16, .04), (.33, .31, .044), (.47, .36, .044), (.61, .29, .042), (.75, .19, .04), (.88, .09, .034)], .066), [(.13, 0, 1)]),
    # a plate with six ribs and small crowns
    (arm([(.62, .24, .058), (.8, .15, .05)], .074, plate=[(.95, .09)]), [(.44, 30, .55), (.27, 30, 0), (.12, 30, 1)]),
    # a star with a few strong twigs
    (arm([(.36, .2, .05), (.56, .34, .054), (.76, .2, .048)], .072), [(.2, 30, 0), (.1, 30, 1)]),
    # plates at the ends of slender arms
    (arm([(.3, .15, .048), (.46, .22, .048)], .062, .8, [(.8, .17), (.56, .06)]), [(.16, 0, 1)]),
    # the strong ones
    (arm([(.5, .34, .1)], .12), [(.14, 30, 1)]),
    (arm([(.36, .24, .09), (.64, .27, .09)], .11), [(.12, 0, 1)]),
    (arm([(.66, .3, .1)], .12), [(.3, 30, .7)]),
    (arm([], .15, .96, [(.9, .13)]), [(.24, 30, 1)]),
]

def drawing(thick):
    s = ''
    for n, ((lines, ends), middle) in enumerate(FLAKES):
        s += f'<g transform="translate({n % 4 * CELL + CELL / 2} {n // 4 * CELL + CELL / 2}) scale({R})">'
        for size, turn, full in middle: s += f'<polygon points="{hexagon(0, 0, size, turn)}" fill="#fff" fill-opacity="{full * (.5 if thick else 1)}" stroke="#fff" stroke-width=".045" stroke-linejoin="round"/>'
        for i in range(6):
            s += f'<g transform="rotate({60 * i})">'
            for x1, y1, x2, y2, w in lines: s += f'<line x1="{x1:.3f}" y1="{y1:.3f}" x2="{x2:.3f}" y2="{y2:.3f}" stroke="#fff" stroke-width="{w * (.5 if thick else 1):.3f}" stroke-linecap="round"/>'
            for x, y, size in ends: s += f'<polygon points="{hexagon(x, y, size)}" fill="#fff" fill-opacity="{.35 if thick else .8}" stroke="#fff" stroke-width=".035" stroke-linejoin="round"/>'
            s += '</g>'
        s += '</g>'
    w, h = 4 * CELL, 2 * CELL
    return subprocess.run(['rsvg-convert', '-w', str(w * 4)], input=f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}"><rect width="{w}" height="{h}"/>{s}</svg>'.encode(), stdout=subprocess.PIPE, check=True).stdout

tmp = os.environ.get('XDG_RUNTIME_DIR', '/tmp'); names = [f'{tmp}/avela-flakes-{n}.png' for n in 'rb']
for f, thick in zip(names, (False, True)):
    with open(f, 'wb') as o: o.write(drawing(thick))
half = ['-colorspace', 'gray', '-resize', '25%']
subprocess.run(['env', 'LC_ALL=C.UTF-8', 'magick', '(', names[0], *half, ')', '(', '-clone', '0', '-blur', '0x4.5', '-evaluate', 'multiply', '1.5', ')', '(', names[1], *half, ')', '-set', 'colorspace', 'sRGB', '-combine', '-strip', '-depth', '8', '-define', 'png:color-type=2', '-define', 'png:exclude-chunks=date,time', HERE + '/flakes.png'], check=True)
for f in names: os.unlink(f)
