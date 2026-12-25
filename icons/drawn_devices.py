"""Devices."""
from drawn import *
import drawn_props as P
from drawn_places import desktop_scene

def big(prop, k=2.1, y=128, sh=84, *a, **kw): return shadow(128, 230, sh, 9) + at(prop, 128, y, k, 0, *a, **kw)
def laptop():
    i = uid(); scr = rrect(52, 50, 152, 100, 8)
    lid = form(rrect(40, 38, 176, 126, 14), CREAM, s=8, l=5)
    scene = at(desktop_scene, 128, 110, 1.75) + at(avocado, 150, 92, .5, 0, 'sleep', False, None, False, 2.6, m=.5)
    base = form(rpoly([(34, 164), (222, 164), (242, 204), (14, 204)], 9), METAL, line('M52 178h152M46 190h164', 4, METAL[2], .8) + fill(rrect(96, 194, 64, 12, 3), METAL[2], .6), s=8, l=5)
    return shadow(128, 212, 116, 10) + lid + f'<clipPath id="{i}"><path d="{scr}"/></clipPath>' + fill(scr, NIGHT) + f'<g clip-path="url(#{i})">{scene}</g>' + line(scr, D()) + base
def phone(w=104, h=196, tablet=False):
    x, y = 128 - w / 2, 128 - h / 2; i = uid(); scr = rrect(x + 10, y + 12, w - 20, h - 30, 8)
    scene = at(desktop_scene, 128, 150, 2.4 if tablet else 1.7) + at(avocado, 128 - 32, 92, .64, 0, 'sleep', True, 'smile', False, 2.4, m=.55)
    return (shadow(128, 232, w * .5, 8) + form(rrect(x, y, w, h, 18), CHAR, s=8, l=5) + f'<clipPath id="{i}"><path d="{scr}"/></clipPath>' + fill(scr, NIGHT) +
            f'<g clip-path="url(#{i})">{scene}</g>' + line(scr, D()) + line(f'M{128 - 12} {y + h - 9}h24', 4, CHAR[0]))
def hdd():
    return (shadow(128, 218, 100, 10) + form(rrect(30, 62, 196, 140, 20), METAL, fill(rrect(20, 160, 220, 60, 2), METAL[2], .55) + line('M30 160h196', D()), s=10, l=6) +
            form(ell(108, 110, 38), CREAM, line(ell(108, 110, 24), Fn(), CREAM[2]), s=5, l=3, w=D() * 1.2, heavy=False) + flat(ell(108, 110, 8), METAL[2], w=D()) +
            line('M150 138L118 112', 9 + 2 * D()) + line('M150 138L118 112', 9, TERRA[1]) + flat(ell(152, 140, 9), TERRA[2], w=D()) +
            dots([(196, 181)], 7, GREEN[0]) + line(ell(196, 181, 7), Fn()) + line('M50 181h70', 6, METAL[2]) + leaf(206, 70, .66, 24))
def usb():
    b = (form(rrect(-22, -100, 44, 44, 5), METAL, fill(rrect(-12, -88, 9, 12, 1), NIGHT) + fill(rrect(4, -88, 9, 12, 1), NIGHT), s=5, l=3) +
         form(rrect(-34, -62, 68, 150, 16), ACC, fill(rrect(-40, 40, 80, 60, 1), A4, .6) , s=9, l=5) + form(ell(0, 58, 11), T(A4, A5, A5), s=0, l=0, w=D(), heavy=False) +
         form(rrect(-20, -40, 40, 60, 7), CREAM, s=4, l=0, w=D() * 1.2, heavy=False) + sprout(0, -8, .5))
    return shadow(128, 226, 70, 9) + at(b, 128, 134, 1.0, 38) if False else shadow(128, 226, 70, 9) + f'<g transform="translate(128 134) rotate(38)">{b}</g>'
def sdcard():
    return (shadow(128, 228, 70, 8) + form(rpoly([(64, 30), (164, 30), (196, 62), (196, 226), (64, 226)], 12), SLATE, fill(rrect(60, 180, 140, 50, 1), SLATE[2], .6), s=10, l=6) +
            ''.join(form(rrect(82 + i * 22, 44, 12, 36, 4), OCHRE, s=3, l=0, w=D(), heavy=False) for i in range(4)) + form(rrect(82, 112, 96, 70, 8), CREAM, line('M96 134h60M96 152h40', 4, TXT), s=5, l=0, w=D() * 1.2, heavy=False))
def printer():
    return (shadow(128, 224, 104, 10) + form(rrect(70, 30, 116, 80, 8), PAPER, line('M90 56h70M90 74h50', 4, TXT), s=6, l=0) +
            form(rrect(28, 92, 200, 96, 20), CREAM, fill(rrect(20, 150, 220, 50, 2), CREAM[2], .7) + line('M28 150h200', D()), s=10, l=6) + dots([(196, 120)], 7, GREEN[1]) + line(ell(196, 120, 7), Fn()) + line('M52 120h44', 6, CREAM[2]) +
            form(rrect(62, 160, 132, 58, 8), PAPER, at(P.picture, 128, 190, .5), s=6, l=0))
def headphones():
    band = 'M52 150V118a76 76 0 0 1 152 0v32'
    return (shadow(128, 228, 96, 9) + line(band, 15 + 14) + line(band, 15, CHAR[1]) + line('M62 100a70 70 0 0 1 40-44', 4, CHAR[0]) +
            form(rrect(30, 132, 46, 86, 20), ACC, s=7, l=4) + form(rrect(180, 132, 46, 86, 20), ACC, s=7, l=4) +
            form(rrect(58, 140, 26, 70, 12), CREAM, s=4, l=0) + form(rrect(172, 140, 26, 70, 12), CREAM, s=4, l=0) +
            line('M46 216c0 14 14 20 34 20', 5 + 2 * D()) + line('M46 216c0 14 14 20 34 20', 5, CHAR[1]) + form(ell(88, 236, 9), TERRA, s=3, l=0, w=D(), heavy=False))
def speaker():
    return (shadow(128, 232, 76, 8) + form(rrect(58, 24, 140, 208, 20), WOOD, line('M70 40c-2 60 2 120 0 176M186 44c2 60-2 120 0 170', 3, WOOD[2], .6), s=10, l=6) +
            form(ell(128, 158, 50), CHAR, line(ell(128, 158, 34), Fn(), CHAR[0]), s=7, l=4) + form(ell(128, 158, 18), METAL, glint('M119 152a10 10 0 0 1 8-6'), s=4, l=0, w=D() * 1.2, heavy=False) +
            form(ell(128, 70, 24), CHAR, s=4, l=3) + form(ell(128, 70, 9), METAL, s=2, l=0, w=D(), heavy=False))
def mic():
    return (shadow(128, 232, 60, 8) + line('M128 190v34M96 228h64', 10 + 14) + line('M128 190v34M96 228h64', 10, METAL[1]) + line('M76 120a52 52 0 0 0 104 0', 9 + 14) + line('M76 120a52 52 0 0 0 104 0', 9, METAL[2]) +
            form(rrect(94, 22, 68, 136, 34), METAL, line('M94 62h68M94 86h68M94 110h68', 4, METAL[2]) + fill(rrect(90, 126, 80, 40, 1), CHAR[1]), s=8, l=5) + line('M94 126h68', D()) + dots([(128, 142)], 5, BRICK[0]))
def mouse():
    return (shadow(128, 230, 74, 9) + line('M128 34c0-20 30-10 26-28', 6 + 2 * D()) + line('M128 34c0-20 30-10 26-28', 6, CHAR[1]) +
            form('M128 34C176 34 196 80 196 136C196 196 168 228 128 228C88 228 60 196 60 136C60 80 80 34 128 34z', CREAM, fill(rrect(50, 150, 160, 90, 2), ACC[1], .0) + line('M60 118c40 12 96 12 136 0M128 34v92', D()), s=11, l=6) +
            form(rrect(118, 58, 20, 40, 10), ACC, s=3, l=0, w=D() * 1.2, heavy=False))
def keyboard():
    keys = ''.join(form(rrect(46 + c * 28 + (r % 2) * 6, 100 + r * 26, 22, 20, 5), CREAM if not (r == 1 and c == 5) else TERRA, s=3, l=0, w=Fn() * 1.2, heavy=False) for r in range(3) for c in range(6))
    keys += form(rrect(74, 178, 108, 20, 6), CREAM, s=3, l=0, w=Fn() * 1.2, heavy=False)
    return shadow(128, 222, 110, 9) + form(rrect(26, 80, 204, 132, 18), METAL, fill(rrect(20, 196, 220, 30, 1), METAL[2], .6), s=9, l=5) + keys + leaf(210, 84, .6, 30)
def router(wifi=True):
    s = shadow(128, 222, 100, 9)
    if wifi:
        for x, r in ((70, -14), (186, 14)): s += f'<g transform="rotate({r} {x} 150)">' + form(rrect(x - 7, 60, 14, 96, 7), CHAR, s=3, l=0) + '</g>'
        for rr, a in ((28, 1), (50, .8), (72, .6)): s += line(f'M{128 - rr * .72} {112 - rr * .7}a{rr} {rr} 0 0 1 {rr * 1.44} 0', 9 + 2 * D()) + line(f'M{128 - rr * .72} {112 - rr * .7}a{rr} {rr} 0 0 1 {rr * 1.44} 0', 9, GREEN[0])
        s += flat(ell(128, 118, 9), GREEN[0], w=D())
    else:
        s += line('M128 144V96M128 96h-50V70M128 96h50V70', 7 + 2 * D()) + line('M128 144V96M128 96h-50V70M128 96h50V70', 7, SLATE[1])
        for x in (78, 128, 178): s += form(rrect(x - 20, 36 if x != 128 else 30, 40, 36, 8), CREAM, fill(rrect(x - 12, 44 if x != 128 else 38, 24, 14, 2), NIGHT), s=4, l=0)
    s += form(rrect(34, 144, 188, 66, 18), CREAM, fill(rrect(20, 186, 220, 40, 1), CREAM[2], .7), s=9, l=5) + dots([(64, 176), (86, 176), (108, 176)], 6, GREEN[1]) + dots([(190, 176)], 6, OCHRE[1]) + line('M130 176h34', 5, CREAM[2])
    return s
def battery():
    return (shadow(128, 226, 60, 8) + form(rrect(104, 22, 48, 26, 8), METAL, s=4, l=0) + form(rrect(72, 40, 112, 186, 22), CREAM, fill(rrect(60, 110, 140, 130, 1), GREEN[1]) + fill(rrect(60, 110, 140, 10, 1), GREEN[0]) + fill(rrect(150, 100, 60, 140, 1), GREEN[2], .5), s=9, l=5) +
            line('M75 110h106', D()) + at(P.bolt, 128, 164, .9))
def webcam():
    return big(P.camera, 2.1, 124, 90) + sprout(210, 214, .6)

DV = {}
DV['computer'] = shadow(128, 228, 84, 9) + at(P.monitor, 122, 128, 2.05, 0, 100, 70, desktop_scene() + at(avocado, 4, -24, .36, 0, 'sleep', False, None, False, 2.6, m=.5)) + pot(220, 228, .62)
DV['computer-laptop'] = laptop(); DV['smartphone'] = phone(); DV['tablet'] = phone(150, 200, True)
DV['drive-harddisk'] = hdd(); DV['drive-removable-media-usb'] = usb(); DV['media-flash-sd-mmc'] = sdcard()
DV['media-optical'] = shadow(128, 226, 80, 9) + at(__import__('drawn_mimes').disc, 128, 126, 2.15)
DV['printer'] = printer(); DV['camera-photo'] = webcam(); DV['audio-headphones'] = headphones(); DV['audio-speakers'] = speaker()
DV['audio-input-microphone'] = mic(); DV['input-mouse'] = mouse(); DV['input-keyboard'] = keyboard(); DV['input-gaming'] = big(P.gamepad, 1.7, 122, 100)
DV['network-wireless'] = router(True); DV['network-wired'] = router(False); DV['battery'] = battery()
DVA = {
 'computer': 'video-display monitor display computer-symbolic-x', 'computer-laptop': 'laptop', 'smartphone': 'phone multimedia-player multimedia-player-apple-ipod-touch', 'tablet': 'input-tablet',
 'drive-harddisk': 'drive-harddisk-solidstate drive-harddisk-root drive-multidisk drive-harddisk-usb drive-partition', 'drive-removable-media-usb': 'drive-removable-media drive-removable-media-usb-pendrive media-removable usb',
 'media-flash-sd-mmc': 'media-flash media-flash-memory-stick media-flash-smart-media', 'media-optical': 'media-optical-audio media-optical-dvd media-optical-blu-ray media-optical-recordable drive-optical media-cdrom',
 'camera-photo': 'camera-web camera camera-video', 'audio-headphones': 'audio-headset audio-headphone', 'audio-speakers': 'audio-card audio-subwoofer', 'audio-input-microphone': 'microphone',
 'input-gaming': 'input-gamepad', 'network-wireless': 'network-wireless-hotspot modem network-modem', 'network-wired': 'network-server network-workgroup-x network-vpn',
 'battery': 'battery-full battery-good',
}
