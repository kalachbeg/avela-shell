"""The signs of the start button, in the pen of the hand-drawn icons. Writes color/templates/marks/*.svg."""
import os, sys
from drawn import *
sys.dont_write_bytecode = True

def stone(x, y, r):
    """The avocado stone with its light."""
    return form(ell(x, y, r), STONE, fill(ell(x - r * .36, y - r * .42, r * .3, r * .19), '#f0cfa0', .9), s=r * .34, l=0, w=D() * 1.25, heavy=False)
def flesh(d, inner=''):
    return form(d, T(FLESH, FLESH, FLESH2), inner, s=9, l=0, w=D() * 1.1, heavy=False)
def face(x, y, k=1.0):
    e = line(f'M{f(x - 25 * k)} {f(y)}q{f(7 * k)} {f(8 * k)} {f(14 * k)} 0M{f(x + 11 * k)} {f(y)}q{f(7 * k)} {f(8 * k)} {f(14 * k)} 0', 5.4 * k, FACE)
    return e + line(f'M{f(x - 5 * k)} {f(y + 9 * k)}q{f(5 * k)} {f(5 * k)} {f(10 * k)} 0', 4.6 * k, FACE) + fill(ell(x - 29 * k, y + 13 * k, 7 * k, 4.4 * k), BLUSH, .65) + fill(ell(x + 29 * k, y + 13 * k, 7 * k, 4.4 * k), BLUSH, .65)

def pear():
    """An A that is a cut avocado: two feet, flesh, stone as the opening of the letter."""
    a = smooth([(128, 26), (158, 38), (178, 78), (204, 134), (228, 188), (222, 218), (196, 224), (172, 212), (160, 196), (128, 190), (96, 196), (84, 212), (60, 224), (34, 218), (28, 188), (52, 134), (78, 78), (98, 38)])
    i = smooth([(128, 52), (146, 64), (160, 96), (178, 130), (176, 158), (156, 172), (128, 175), (100, 172), (80, 158), (78, 130), (96, 96), (110, 64)])
    return shadow(128, 224, 100, 10) + form(a, ACC, s=13, l=7) + glint('M88 78C80 98 70 118 62 136', A0, .9, 6) + flesh(i) + stone(128, 134, 25) + leaf(134, 32, 1.0, 58, DGREEN)

def block():
    """A round-shouldered capital A with a sleeping face; the stone sits between its feet."""
    a = rpoly([(74, 34, 44), (182, 34, 44), (226, 218, 20), (164, 218, 16), (156, 178, 16), (100, 178, 16), (92, 218, 16), (30, 218, 20)], 20)
    return shadow(128, 224, 104, 10) + form(a, ACC, s=13, l=7) + glint('M72 70C66 92 60 116 56 138', A0, .9, 6) + flesh(ell(128, 108, 45, 47)) + face(128, 100, .98) + stone(128, 202, 21) + sprout(128, 31, .52, 4, DGREEN, 2)

def fold():
    """The A as a ribbon: one leg folded over the other, the stone as its cross bar."""
    r = rpoly([(110, 34, 14), (160, 34, 22), (234, 206, 18), (222, 220, 12), (176, 220, 14), (104, 60, 8)], 14)
    l = rpoly([(104, 34, 20), (152, 34, 14), (152, 66, 10), (82, 220, 14), (34, 220, 14), (22, 206, 16)], 14)
    return shadow(128, 224, 104, 10) + form(r, T(A3, A4, A5), s=11, l=5) + form(l, T(A0, A1, A3), s=11, l=6) + glint('M98 62L60 150', '#fffdf0', .5, 6) + stone(130, 168, 28) + leaf(150, 36, .95, 52, DGREEN)

def leafy():
    """A leaf bent into an A, with the stone in its opening."""
    a = 'M128 22C176 40 214 112 226 196C228 214 216 222 200 220L180 216C172 214 168 208 164 198C156 180 100 180 92 198C88 208 84 214 76 216L56 220C40 222 28 214 30 196C42 112 80 40 128 22z'
    return shadow(128, 224, 100, 10) + form(a, ACC, line('M128 30V92', 5, A4, .8) + line('M128 62C142 70 156 82 164 96M128 62C114 70 100 82 92 96', 4.4, A4, .6), s=13, l=7) + flesh(ell(128, 136, 38, 36)) + stone(128, 138, 22)

MARKS = {'block': block, 'pear': pear, 'fold': fold, 'leaf': leafy}
if __name__ == '__main__':
    out = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../color/templates/marks')
    for n, m in MARKS.items(): open(f'{out}/{n}.svg', 'w').write(svg(m()).replace('viewBox="0 0 256 256"', 'viewBox="8 -6 240 240"', 1))
