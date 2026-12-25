"""Programs by their generic names, and the avocado itself."""
from drawn import *
import drawn_props as P
from drawn_places import folder, desktop_scene
from drawn_mimes import PAGE, page, calendar, zipbox

def big(prop, k=2.0, y=126, sh=84, x=128, *a, **kw): return shadow(128, 230, sh, 9) + at(prop, x, y, k, 0, *a, **kw)
def terminal():
    bar = (fill(rrect(10, 14, 240, 64, 2), A3) + fill(rrect(10, 14, 240, 28, 2), A1, .55) + dots([(54, 56)], 8.5, BRICK[1]) + dots([(80, 56)], 8.5, OCHRE[0]) + dots([(106, 56)], 8.5, CREAM[1]) + line('M24 78h208', D()))
    win = form(rrect(24, 32, 208, 188, 24), T('#565b40', '#40442f', '#2e3122'), bar, s=11, l=0)
    txt = line('M58 114l30 24-30 24', 13, GREEN[0]) + line('M108 164h46', 13, CREAM[1]) + line('M58 192h30M100 192h60', 6, '#6d7350')
    return shadow(128, 228, 104, 9) + win + txt + sprout(206, 214, .62, 8)
def calculator():
    keys = ''.join(form(rrect(74 + c * 38, 110 + r * 30, 30, 23, 7), TERRA if (r, c) == (3, 2) else CREAM, s=3, l=0, w=D(), heavy=False) for r in range(4) for c in range(3))
    return (shadow(128, 234, 76, 8) + form(rrect(56, 22, 144, 210, 22), METAL, s=10, l=6) + flat(rrect(72, 40, 112, 52, 9), NIGHT, at(P.text_label, 150, 68, 1, 0, '42', GREEN[0], 34)) + keys)
def note_sticky():
    d = rpoly([(40, 36), (216, 36), (216, 176), (172, 220), (40, 220)], 10)
    return (shadow(128, 228, 92, 9) + form(d, OCHRE, line('M66 92h124M66 122h124M66 152h84', 6, OCHRE[2]), s=10, l=0) + form(rpoly([(216, 176, 3), (172, 220, 3), (176, 180, 10)], 6), T(OCHRE[0], OCHRE[0], OCHRE[1]), s=0, l=0, heavy=False) +
            form(ell(128, 40, 15), BRICK, glint('M121 34a8 8 0 0 1 6-4'), s=4, l=0) + sprout(72, 196, .6, -12))
def palette():
    d = smooth([(40, 136), (48, 78), (100, 40), (164, 42), (212, 78), (222, 130), (196, 160), (164, 156), (150, 176), (160, 204), (128, 222), (78, 204)])
    dabs = ''.join(form(ell(x, y, 15), t, s=4, l=0, w=D(), heavy=False) for x, y, t in ((86, 104, BRICK), (126, 78, OCHRE), (172, 92, GREEN), (188, 130, SLATE), (84, 152, PLUM)))
    brush = line('M150 150L226 44', 11 + 14) + line('M150 150L226 44', 11, WOOD[1]) + form(smooth([(128, 190), (132, 164), (150, 146), (164, 158), (156, 182)]), BRICK, s=4, l=0)
    return shadow(128, 230, 92, 9) + form(d, KRAFT, s=10, l=6) + flat(ell(118, 176, 15, 13), '#6d7b4a', w=D()).replace('#6d7b4a', NIGHT) + dabs + brush
def magnifier():
    return (shadow(128, 232, 80, 8) + line('M150 150L212 212', 22 + 14) + line('M150 150L212 212', 22, WOOD[1]) + line('M156 150L214 208', 5, WOOD[0]) +
            form(ell(108, 106, 76), METAL, s=8, l=5) + form(ell(108, 106, 56), T('#d9e6dc', SLATE[0], SLATE[1]), glint('M72 96a38 38 0 0 1 30-30', '#fff', .9, 7) + sprout(110, 110, .9, 0, DGREEN, 3), s=8, l=0, w=D() * 1.3, heavy=False))
def lifebuoy():
    seg = ''.join(fill(f'M128 128L{128 + 110 * math.cos(a - .32):.1f} {128 + 110 * math.sin(a - .32):.1f}L{128 + 110 * math.cos(a + .32):.1f} {128 + 110 * math.sin(a + .32):.1f}z', BRICK[1]) for a in (math.pi / 4, 3 * math.pi / 4, 5 * math.pi / 4, 7 * math.pi / 4))
    d = ell(128, 128, 92) + ell(128, 128, 40)
    i = uid()
    return (shadow(128, 232, 84, 8) + f'<clipPath id="{i}"><path d="{d}" clip-rule="evenodd"/></clipPath><path d="{d}" fill="{CREAM[1]}" fill-rule="evenodd"/><g clip-path="url(#{i})">{seg}'
            f'<path d="{ell(128, 128, 92)}" fill="none" stroke="{CREAM[2]}" stroke-width="22" opacity=".5" transform="translate(8 10)"/></g>' + line(ell(128, 128, 92)) + line(ell(128, 128, 40), W() * .9))
def browser():
    cur = form(rpoly([(0, 0, 3), (0, 62, 4), (16, 48, 2), (27, 72, 5), (41, 66, 5), (30, 43, 2), (52, 43, 5)], 4), CREAM, s=4, l=0)
    return big(P.globe, 2.2, 122, 88) + at(cur, 150, 140, 1.0)
def mail():
    return big(P.envelope, 2.25, 132, 100) + form(ell(128, 150, 22), BRICK, sprout(128, 150, .42, 0, T(CREAM[1], CREAM[1], CREAM[1])) , s=5, l=3) + leaf(214, 70, .8, 30)
def software():
    return shadow(128, 230, 92, 9) + at(P.cube, 122, 128, 1.85) + at(P.badge, 190, 186, .95, 0, at(P.arrow_down, 0, 0, .95)) + leaf(60, 60, .8, -30)
def sysmon():
    chart = (line('M-44 20h88M-44 4h88M-44 -12h88', 1.2, '#4a5a30') + line('M-44 16l14-10 12 8 14-26 12 14 12-6 12-16 12 8', 4.6, GREEN[0]) + line('M-44 22l16-4 14 2 14-8 14 6 26-4', 3, TERRA[0]))
    return shadow(128, 228, 84, 9) + at(P.monitor, 128, 128, 2.05, 0, 100, 70, chart)
def player_audio(): return shadow(128, 230, 96, 9) + at(P.vinyl, 116, 130, 2.0) + at(P.note, 192, 176, 1.25, 0, T(*OCHRE))
def player_video():
    return shadow(128, 228, 100, 9) + at(P.clapper, 124, 140, 1.85) + sprout(208, 60, .7, 20)
def viewer(): return shadow(128, 226, 104, 9) + at(P.picture, 124, 126, 1.95, -4) + pot(208, 228, .6)
def editor(): return shadow(128, 234, 78, 8) + page(at(P.pencil, 184, 170, 1.25, 32), lines=5).replace(shadow(128, 234, 78, 8), '', 1)
def cal(): return shadow(128, 230, 96, 9) + at(calendar, 128, 132, 2.25) + leaf(214, 84, .8, 34)
def lockscreen(): return big(P.lock, 2.3, 118, 76) + sprout(204, 216, .62, 10)
def users(): return big(P.people, 1.95, 128, 100, 124)
def clockapp(): return shadow(128, 232, 80, 8) + form(ell(128, 128, 100), ACC, s=10, l=6) + at(P.clock, 128, 128, 1.95)
def filemanager():
    return folder(prop=at(P.magnifier_small, 150, 166, 1.0)) if hasattr(P, 'magnifier_small') else folder(emblem=False, prop=at(avocado, 128 - 46, 104, .92, 0, 'sleep', False, 'smile', True, m=.8))
def camera_app(): return big(P.camera, 2.15, 124, 96)
def weather():
    sun = form(ell(98, 92, 44), OCHRE, s=6, l=4) + line('M98 26v-14M40 50l-10-10M30 104H16M156 50l10-10', W())
    return shadow(128, 226, 92, 8) + sun + at(P.cloud, 138, 150, 2.1)
def gamesapp(): return big(P.gamepad, 1.7, 124, 100) + at(P.star, 204, 62, .55)
def theme(): return palette()
def about(): return shadow(128, 232, 80, 8) + form(ell(128, 128, 100), SLATE, s=10, l=6) + line('M128 116v62', 22 + 14) + line('M128 116v62', 22, CREAM[1]) + form(ell(128, 78, 15), CREAM, s=3, l=0)
def asleep():
    def cap():
        return (form(smooth([(33, 23), (36, 9), (48, -1), (63, -3), (76, 5), (83, 17), (76, 15), (68, 10), (66, 19), (50, 18)]), TERRA, line('M41 2l6 18M55 -6l3 20M69 -2l-1 10', 4.2, CREAM[1]), s=5, l=0) +
                at(form(rrect(30, 15, 39, 9.5, 4.5), CREAM, s=3, l=0), 0, 0, 1, 0).replace('<g transform="translate(0 0)">', '<g transform="rotate(-7 50 20)">') + form(ell(83.5, 19.5, 6), CREAM, s=3, l=0))
    def b(): return avocado('sleep', True, 'o') + cap()
    pil = form(smooth([(30, 222), (26, 196), (50, 184), (128, 190), (206, 184), (230, 196), (226, 222), (128, 230)]), T('#fbeedd', '#efd9c2', '#d9b79c'), line('M70 186v44M108 190v44M148 190v44M186 186v44', 6, TERRA[0], .8), s=8, l=0)
    return shadow(128, 234, 104, 8) + pil + f'<g transform="translate(-2 6) rotate(-6 128 128)">' + at(b, 0, 0, 2.3) + '</g>' + zz(196, 80, 1.0) + zz(222, 44, .7)
def reading():
    def b():
        body = avocado('read', True)
        cover = form(rpoly([(21, 74), (50, 79), (79, 74), (80, 95), (50, 99), (20, 95)], 2.5), TERRA, s=0, l=0)
        pl = form(rpoly([(24, 71), (50, 77), (50, 95), (23.5, 91)], 2), PAPER, s=3, l=0, heavy=False)
        pr = form(rpoly([(76, 71), (50, 77), (50, 95), (76.5, 91)], 2), T(PAPER[1], PAPER[1], PAPER[2]), s=4, l=0, heavy=False)
        txt = line('M29 78l15 3.4M29 83l15 3.4M56 81.4l15-3.4M56 86.4l15-3.4', 1.5, TXT)
        return body + cover + pl + pr + txt + arm('M19.5 66C19 70 20.5 75 24.5 79', 5.6) + arm('M80.5 66C81 70 79.5 75 75.5 79', 5.6)
    return shadow(128, 236, 90, 8) + at(b, 13, 8, 2.3) + pot(226, 232, .5)
def logo():
    return shadow(128, 236, 80, 8) + at(avocado, 8, 10, 2.4, 0, 'sleep', True, 'smile')

AP = {}
AP['utilities-terminal'] = terminal(); AP['preferences-system'] = big(P.gear, 2.25, 126, 90, 128, ACC) + at(P.gear, 204, 196, .8, 0, TERRA, 46, CREAM)
AP['system-file-manager'] = filemanager(); AP['internet-web-browser'] = browser(); AP['accessories-text-editor'] = editor(); AP['accessories-calculator'] = calculator()
AP['multimedia-audio-player'] = player_audio(); AP['multimedia-video-player'] = player_video(); AP['internet-mail'] = mail(); AP['office-calendar'] = cal()
AP['system-software-install'] = software(); AP['utilities-system-monitor'] = sysmon(); AP['applets-screenshooter'] = camera_app(); AP['image-viewer'] = viewer()
AP['applications-graphics'] = palette(); AP['applications-games'] = gamesapp(); AP['help-browser'] = lifebuoy(); AP['system-lock-screen'] = lockscreen(); AP['system-users'] = users()
AP['preferences-system-time'] = clockapp(); AP['knotes'] = note_sticky(); AP['system-search'] = magnifier(); AP['weather-app'] = weather(); AP['ark'] = zipbox()
AP['help-about'] = about(); AP['accessories-dictionary'] = big(P.book, 2.2, 126, 80) + leaf(206, 220, .8, 40)
AP['avela'] = logo(); AP['avela-asleep'] = asleep(); AP['avela-reading'] = reading()
APA = {
 'utilities-terminal': 'konsole org.kde.konsole terminal xterm kitty Alacritty org.gnome.Terminal foot org.wezfurlong.wezterm yakuake gnome-terminal com.mitchellh.ghostty',
 'preferences-system': 'avela-settings systemsettings org.kde.systemsettings preferences-desktop gnome-control-center preferences-other configure applications-system',
 'system-file-manager': 'dolphin org.kde.dolphin org.gnome.Nautilus nautilus thunar nemo file-manager pcmanfm', 'internet-web-browser': 'web-browser browser applications-internet org.kde.falkon konqueror',
 'accessories-text-editor': 'kate org.kde.kate kwrite org.kde.kwrite org.gnome.TextEditor gedit text-editor mousepad', 'accessories-calculator': 'kcalc org.kde.kcalc org.gnome.Calculator calc',
 'multimedia-audio-player': 'elisa org.kde.elisa audacious rhythmbox applications-multimedia amarok strawberry', 'multimedia-video-player': 'haruna org.kde.haruna mpv vlc dragonplayer org.kde.dragonplayer totem celluloid applications-video',
 'internet-mail': 'kmail org.kde.kmail2 thunderbird mail-client evolution geary', 'office-calendar': 'korganizer org.kde.korganizer org.gnome.Calendar calendar merkuro',
 'system-software-install': 'plasmadiscover org.kde.discover octopi pamac-manager org.manjaro.pamac.manager software-store org.gnome.Software system-software-update',
 'utilities-system-monitor': 'org.kde.plasma-systemmonitor ksysguard gnome-system-monitor htop btop org.kde.ksysguard', 'applets-screenshooter': 'spectacle org.kde.spectacle gnome-screenshot flameshot',
 'image-viewer': 'gwenview org.kde.gwenview eog org.gnome.eog org.gnome.Loupe multimedia-photo-viewer', 'applications-graphics': 'krita org.kde.krita gimp org.gimp.GIMP preferences-desktop-theme preferences-desktop-color kolourpaint',
 'applications-games': 'input-gaming-x steam lutris applications-games-x', 'help-browser': 'khelpcenter org.kde.khelpcenter system-help help-contents', 'system-lock-screen': 'preferences-desktop-user-password kwalletmanager kgpg seahorse',
 'system-users': 'preferences-desktop-user user-info', 'preferences-system-time': 'kclock org.kde.kclock org.gnome.clocks clock ktimer', 'knotes': 'org.kde.knotes accessories-notes org.gnome.Notes notes',
 'system-search': 'kfind org.kde.kfind edit-find krunner org.kde.krunner', 'weather-app': 'org.gnome.Weather org.kde.kweather weather', 'ark': 'org.kde.ark file-roller org.gnome.FileRoller archive-manager xarchiver',
 'help-about': 'dialog-information-x org.kde.kinfocenter kinfocenter hwinfo', 'accessories-dictionary': 'okular org.kde.okular org.gnome.Evince evince document-viewer calibre',
 'avela': 'start-here avela-logo',
}
