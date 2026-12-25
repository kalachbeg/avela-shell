"""Places: the folder family, home, trash, desktop. The accent parts use only the engine's family colours."""
from drawn import *
import drawn_props as P

def papers(n=2, lines=True):
    s = at(P.sheet, 112, 124, 1.0, -7, 150, 96, 0, T(PAPER[1], PAPER[2], PAPER[2]), False) if n > 1 else ''
    return s + at(P.sheet, 132, 124, 1.0, 3, 152, 100, 2 if lines else 0, PAPER, False)

def folder(peek=None, prop='', plant=True, emblem=False):
    peek = papers() if peek is None else peek
    back = form(rpoly([(28, 24), (106, 24), (124, 47), (228, 47), (228, 200), (28, 200)], 15), ACC_D, fill(rrect(20, 76, 220, 60, 2), A5), s=9, l=5)
    sp = sprout(204, 48, .78, 16, DGREEN, 3) if plant else ''
    stitch = line('M38 108H220', 3.2, A0, .9, 'round', ' stroke-dasharray="10 9"')
    front = form(rpoly([(16, 86), (240, 86), (230, 222), (26, 222)], 18), ACC, stitch + fill(rrect(10, 203, 240, 30, 2), A4, .55), s=12, l=6,
                 over=glint('M37 96h36', A0, .9, 3.4))
    em = ''
    if emblem:
        d = 'M0 0C-15 -11 -17 -35 0 -52C17 -35 15 -11 0 0z'
        def e(c, dx, dy): return (f'<g transform="translate({128 + dx} {188 + dy})">' + fill(d, c, 1, ' transform="rotate(-38)"') + fill(d, c, 1, ' transform="translate(1 4) rotate(40) scale(.82)"') +
                                  line('M0 22C-1 12 0 6 0 0', 7, c) + '</g>')
        em = e(A0, 2.5, 3) + e(A5, 0, 0)
    return shadow(128, 230, 104, 9) + back + sp + g(peek, 'translate(0 -20)') + front + em + prop

def home():
    chim = form(rrect(166, 42, 30, 62, 6), TERRA, s=6, l=0) + form(rrect(160, 36, 42, 16, 6), TERRA, s=4, l=3)
    wall = form(rpoly([(128, 56), (204, 122), (204, 218), (52, 218), (52, 122)], 12), CREAM,
                line('M60 150h26M150 204h40M66 200h14', 3, CREAM[2]), s=12, l=0)
    roof_d = rpoly([(128, 32), (238, 128), (216, 152), (128, 76), (40, 152), (18, 128)], 11)
    roof = form(roof_d, ACC, fill('M128 30L250 136L216 166L128 86z', A4) + line('M150 62l70 62M172 62l56 50', 3, A5, .5) + line('M106 62l-70 62', 3, A0, .6), s=0, l=0) + line('M128 34v40', D())
    door = form('M86 218V176a22 22 0 0 1 44 0v42z', WOOD, line('M108 156v62', 3, WOOD[2]), s=7, l=4) + dots([(121, 190)], 4.5, OCHRE[1])
    win = form(ell(168, 168, 20), T('#fbf3c0', '#f3e08e', '#e0c264'), s=5, l=0) + line('M168 149v38M149 168h38', D())
    bush = form(smooth([(24, 220), (22, 198), (36, 185), (52, 190), (62, 179), (80, 190), (86, 206), (84, 220)]), DGREEN, s=8, l=5)
    step = form(rrect(78, 212, 60, 12, 4), METAL, s=3, l=0)
    smoke = line('M181 30c-6-10 8-14 2-24', 5, '#f4ecd0', .8)
    return shadow(128, 226, 108, 10) + chim + smoke + wall + door + win + step + roof + bush + pot(196, 222, .62) + line('M14 222h228', W())

def bin_(full=False, glyph=True):
    body = form(rpoly([(60, 88), (196, 88), (184, 222), (72, 222)], 18), ACC,
                line('M100 104l5 104M128 104v106M156 104l-5 104', 5, A4, .7) + fill(rrect(50, 200, 160, 30, 2), A4, .6), s=14, l=7)
    inside = form(ell(128, 86, 76, 21), T(A4, A5, A5), fill(ell(128, 99, 68, 17), A4, .6), s=0, l=0, heavy=False)
    rim = line('M52.5 90a76 21 0 0 0 151 0', 10 + 2 * 6.5) + line('M52.5 90a76 21 0 0 0 151 0', 10, A1) + line('M60 97a70 16 0 0 0 60 13', 3, A0, .9)
    lab = form(ell(128, 160, 30), CREAM, s=5, l=3, w=D() * 1.2, heavy=False) + sprout(128, 158, .62, 0, DGREEN, 2) if glyph else ''
    if not full: return shadow(128, 226, 78, 10) + body + inside + rim + lab
    def crumple(pts, creases, tr=''):
        d = smooth(pts)
        return g(form(d, PAPER, line(creases, 4, PAPER[2]), s=9, l=0), tr)
    b1 = crumple([(70, 78), (66, 54), (84, 38), (106, 34), (124, 48), (128, 70), (116, 90), (90, 94)], 'M84 52l14 12 16-8M98 64l-4 18')
    b2 = crumple([(118, 70), (122, 44), (142, 26), (168, 30), (184, 50), (186, 74), (168, 92), (138, 92)], 'M138 46l16 10 18-10M154 56l2 22')
    b3 = crumple([(92, 98), (88, 78), (104, 66), (126, 68), (138, 84), (132, 102), (110, 108)], 'M102 82l12 6 12-8')
    lf = leaf(182, 98, 1.0, 38, TERRA)
    return shadow(128, 226, 78, 10) + body + inside + g(lf + b1 + b2 + b3, 'translate(0 24)') + rim + lab

def desktop_scene():
    return (fill(ell(-22, -22, 9), '#e9dca4') + fill(ell(-18, -25, 8), NIGHT) + dots([(4, -26), (26, -14), (-4, -6), (34, -30)], 1.6, '#f4ecd0', .8) +
            fill(smooth([(-50, 6), (-20, -2), (10, 8), (50, -6), (50, 40), (-50, 40)]), DGREEN[2]) + fill(smooth([(-50, 18), (0, 10), (50, 16), (50, 40), (-50, 40)]), DGREEN[1]))

PL = {}
PL['folder'] = folder(emblem=True)
PL['folder-documents'] = folder(prop=at(P.sheet, 128, 166, .86, -6) + at(P.pencil, 178, 172, .8, 30))
PL['folder-pictures'] = folder(prop=at(P.picture, 136, 166, 1.02, 5))
PL['folder-music'] = folder(prop=at(P.vinyl, 122, 166, 1.0) + at(P.note, 178, 172, .8))
PL['folder-download'] = folder(prop=at(P.badge, 132, 164, 1.12, 0, at(P.arrow_down, 0, 0, 1.0)))
PL['folder-videos'] = folder(prop=at(P.clapper, 132, 170, 1.05))
PL['folder-desktop'] = folder(prop=at(P.monitor, 132, 166, 1.05, 0, 100, 70, desktop_scene()))
PL['folder-templates'] = folder(prop=at(P.sheet, 130, 166, .86, 0, 84, 104, 0) + line('M106 140h48M106 160h48M106 180h28', 4, SLATE[1], 1, 'round', ' stroke-dasharray="7 7"'))
PL['folder-publicshare'] = folder(prop=at(P.people, 132, 160, 1.05))
PL['folder-games'] = folder(prop=at(P.gamepad, 132, 164, 1.05))
PL['folder-development'] = folder(prop=at(P.badge, 132, 164, 1.12, 0, at(P.code, 0, 0, .66, 0, DGREEN[1]), CREAM))
PL['folder-network'] = folder(prop=at(P.globe, 132, 164, 1.1))
PL['folder-favorites'] = folder(prop=at(P.star, 132, 162, 1.05))
PL['folder-cloud'] = folder(prop=at(P.cloud, 130, 166, 1.25))
PL['folder-locked'] = folder(prop=at(P.lock, 132, 160, 1.05))
PL['folder-books'] = folder(prop=at(P.book, 118, 166, .9, -8) + at(P.book, 158, 170, .8, 8, SLATE))
PL['folder-mail'] = folder(prop=at(P.envelope, 132, 166, 1.1, -4))
PL['folder-camera'] = folder(prop=at(P.camera, 132, 166, 1.05))
PL['folder-packages'] = folder(prop=at(P.cube, 132, 164, 1.0))
PL['folder-recent'] = folder(prop=at(P.clock, 132, 164, 1.08))
PL['folder-git'] = folder(prop=at(P.badge, 132, 164, 1.12, 0, line('M-14 -18v36M-14 -4c0 -10 28 -4 28 -16', 7) + dots([(-14, -20), (-14, 20), (14, -22)], 7.5, TERRA[1]), CREAM))
PL['folder-heart'] = folder(prop=at(P.heart, 132, 164, 1.05))
PL['user-home'] = home()
PL['user-trash'] = bin_()
PL['user-trash-full'] = bin_(True)
PL['user-desktop'] = shadow(128, 228, 84, 9) + at(P.monitor, 128, 128, 2.05, 0, 100, 70, desktop_scene() + at(avocado, 4, -24, .36, 0, 'sleep', False, None, False, 2.6, m=.5)) + pot(218, 228, .62)

PLA = {  # other names for the same drawing
 'folder': 'inode-directory folder-open folder-drag-accept stock_folder folder-blue folder-green',
 'folder-documents': 'folder-document folder-text folder-txt', 'folder-pictures': 'folder-image folder-images folder-picture folder-photo',
 'folder-music': 'folder-sound folder-audio library-music', 'folder-download': 'folder-downloads',
 'folder-videos': 'folder-video folder-movies', 'folder-desktop': '', 'folder-templates': 'folder-template',
 'folder-publicshare': 'folder-public folder-image-people folder-users', 'folder-games': 'folder-game folder-steam',
 'folder-development': 'folder-script folder-projects folder-build folder-code', 'folder-network': 'folder-remote folder-html network-workgroup',
 'folder-favorites': 'folder-bookmark folder-important folder-starred', 'folder-cloud': 'folder-owncloud folder-nextcloud folder-dropbox folder-onedrive folder-gdrive',
 'folder-locked': 'folder-encrypted folder-private folder-sign', 'folder-books': 'folder-library folder-book', 'folder-mail': '',
 'folder-camera': 'folder-photos-raw', 'folder-packages': 'folder-appimage folder-flatpak folder-deb folder-rpm folder-snap folder-tar folder-apps',
 'folder-recent': 'folder-temp document-open-recent folder-activities', 'folder-git': 'folder-github folder-gitlab', 'folder-heart': 'folder-love',
 'user-home': 'folder-home go-home user-home-symbolic-x', 'user-trash': 'folder-trash trashcan_empty', 'user-trash-full': 'trashcan_full', 'user-desktop': 'desktop',
}
